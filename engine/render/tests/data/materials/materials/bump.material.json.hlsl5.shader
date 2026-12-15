{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "4735049bb062cda108f407d64039113bcbd435494fd20e9ba698d3ddf76d1f42",
  "slang": "hlsl5",
  "params": [
    "lift"
  ],
  "textures": [
    "height"
  ],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _182_lift : packoffset(c0);\n    float _182_fa_pad0 : packoffset(c0.y);\n    float _182_fa_pad1 : packoffset(c0.z);\n    float _182_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _144 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_144 >> 16) & 255), float((_144 >> 8) & 255), float(_144 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _218 = cross(model[1].xyz, model[2].xyz);\n    float _222 = (dot(model[0].xyz, _218) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _443 = { mul(float4(position, 1.0f), model).xyz, (((_218 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _222, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _222), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _443;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _182_lift);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _71 = _62_fa_retro.x > 0.0f;\n    bool _78;\n    if (_71)\n    {\n        _78 = p.w > 0.0f;\n    }\n    else\n    {\n        _78 = _71;\n    }\n    if (_78)\n    {\n        float2 _92 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _93 = p;\n        float _96 = p.w;\n        float _107 = p.w;\n        float2 _108 = (floor(((_93.xy / _96.xx) * _92) + 0.5f.xx) / _92) * _107;\n        p.x = _108.x;\n        p.y = _108.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _120;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _120 = uv * p.w;\n    }\n    else\n    {\n        _120 = uv;\n    }\n    return _120;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _306 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _447 = _306.uv;\n    VertexData param_6 = _306;\n    vertex(param_6);\n    _447 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(float4(param_6.world_pos, 1.0f), _62_fa_view_proj);\n    float4 _339 = fa_retro_snap(param_7);\n    float2 param_8 = _447;\n    float4 param_9 = _339;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _339;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _4980[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _708_fa_camera_pos : packoffset(c0);\n    float4 _708_fa_ambient : packoffset(c1);\n    float4 _708_fa_base_color : packoffset(c2);\n    float4 _708_fa_emissive : packoffset(c3);\n    float4 _708_fa_model_emissive : packoffset(c4);\n    float4 _708_fa_pbr : packoffset(c5);\n    float4 _708_fa_maps : packoffset(c6);\n    float4 _708_fa_fog : packoffset(c7);\n    float4 _708_fa_fog_b : packoffset(c8);\n    float4 _708_fa_fog_c : packoffset(c9);\n    float4 _708_fa_counts : packoffset(c10);\n    float4 _708_fa_env_sky : packoffset(c11);\n    float4 _708_fa_env_horizon : packoffset(c12);\n    float4 _708_fa_time : packoffset(c13);\n    float4 _708_fa_cl_vpx : packoffset(c14);\n    float4 _708_fa_cl_vpy : packoffset(c15);\n    float4 _708_fa_cl_vpw : packoffset(c16);\n    float4 _708_fa_cl_fwd : packoffset(c17);\n    float4 _708_fa_cl_grid : packoffset(c18);\n    float4 _708_fa_cl_info : packoffset(c19);\n    float4 _708_fa_layers_a : packoffset(c20);\n    float4 _708_fa_layers_b : packoffset(c21);\n    float4 _708_fa_layers_c : packoffset(c22);\n    float4 _708_fa_layers_d : packoffset(c23);\n    float4 _708_fa_ct_a : packoffset(c24);\n    float4 _708_fa_ct_b : packoffset(c25);\n    float4 _708_fa_ct_vpx : packoffset(c26);\n    float4 _708_fa_ct_vpy : packoffset(c27);\n    float4 _708_fa_ct_vpw : packoffset(c28);\n    float4 _708_fa_ct_fwd : packoffset(c29);\n    float4 _708_fa_tr_a : packoffset(c30);\n    float4 _708_fa_tr_b : packoffset(c31);\n    float4 _708_fa_probe_sh[9] : packoffset(c32);\n    float4 _708_fa_atlas : packoffset(c41);\n    float4 _708_fa_rpa_tile : packoffset(c42);\n    float4 _708_fa_rpa_pos : packoffset(c43);\n    float4 _708_fa_rpa_bx : packoffset(c44);\n    float4 _708_fa_rpa_by : packoffset(c45);\n    float4 _708_fa_rpa_bz : packoffset(c46);\n    float4 _708_fa_rpb_tile : packoffset(c47);\n    float4 _708_fa_rpb_pos : packoffset(c48);\n    float4 _708_fa_rpb_bx : packoffset(c49);\n    float4 _708_fa_rpb_by : packoffset(c50);\n    float4 _708_fa_rpb_bz : packoffset(c51);\n    float4 _708_fa_gi : packoffset(c52);\n    float4 _708_fa_gi_px : packoffset(c53);\n    float4 _708_fa_retro : packoffset(c54);\n    float4 _708_fa_retro_b : packoffset(c55);\n    float4 _708_fa_layers_e : packoffset(c56);\n    float4 _708_fa_layers_f : packoffset(c57);\n    float4 _708_fa_weather : packoffset(c58);\n    float4 _708_fa_weather2 : packoffset(c59);\n    float4 _708_fa_weather3 : packoffset(c60);\n    float4 _708_fa_weather4 : packoffset(c61);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2370_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2370_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2370_fa_shadow_info[4] : packoffset(c20);\n    float4 _2370_fa_shadow_split : packoffset(c24);\n    float4 _2370_fa_shadow_cfg : packoffset(c25);\n    float4 _2370_fa_shadow_bias : packoffset(c26);\n    float4 _2370_fa_shadow_eye : packoffset(c27);\n    float4 _2370_fa_shadow_fwd : packoffset(c28);\n    float4 _2370_fa_shadow_lcfg : packoffset(c29);\n};\n\nTexture2D<float4> fa_light_tex : register(t8);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t9);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t11);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t12);\nTexture2D<float4> fa_probe_atlas : register(t7);\nTexture2D<float4> height : register(t6);\nSamplerState height_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t10);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8127;\n    if (_708_fa_retro_b.z > 0.5f)\n    {\n        _8127 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8127 = uv;\n    }\n    return _8127;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1646 = _708_fa_cl_info.x < 0.0f;\n    bool _1653;\n    if (!_1646)\n    {\n        _1653 = _708_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1653 = _1646;\n    }\n    bool _1661;\n    if (!_1653)\n    {\n        _1661 = _708_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1661 = _1653;\n    }\n    bool _1668;\n    if (!_1661)\n    {\n        _1668 = _708_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1668 = _1661;\n    }\n    bool _1675;\n    if (!_1668)\n    {\n        _1675 = _708_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1675 = _1668;\n    }\n    if (_1675)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1685 = float4(world_pos, 1.0f);\n    float _1691 = dot(_708_fa_cl_vpw, _1685);\n    if (!(_1691 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1713 = float2(dot(_708_fa_cl_vpx, _1685), dot(_708_fa_cl_vpy, _1685)) / _1691.xx;\n    int _1717 = int(_708_fa_cl_grid.x);\n    int _1721 = int(_708_fa_cl_grid.y);\n    int param = (int(_708_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_708_fa_cl_fwd.xyz, world_pos) + _708_fa_cl_fwd.w, _708_fa_cl_grid.w) / _708_fa_cl_grid.w) * _708_fa_cl_grid.z)), 0, int(_708_fa_cl_info.y) - 1) * _1721) + clamp(int(floor(((_1713.y * 0.5f) + 0.5f) * _708_fa_cl_grid.y)), 0, _1721 - 1)) * _1717)) + clamp(int(floor(((_1713.x * 0.5f) + 0.5f) * _708_fa_cl_grid.x)), 0, _1717 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1797 = fa_cluster_texel(param);\n    return int2(int(_1797.x), int(_1797.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _6909 = dot(_708_fa_ct_fwd.xyz, world_pos) + _708_fa_ct_fwd.w;\n    float _6912 = fwidth(_6909);\n    bool _6915 = _708_fa_ct_b.y > 0.5f;\n    bool _6922;\n    if (!_6915)\n    {\n        _6922 = _708_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _6922 = _6915;\n    }\n    if (_6922)\n    {\n        fa_rt_slope = min(1.5f * _6912, 0.100000001490116119384765625f * _6909);\n    }\n    fa_cl_ndir = int(_708_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6938 = fa_cluster_lookup(param);\n    fa_cl_slot = _6938.x;\n    fa_cl_local = _6938.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8111 = fa_linear_to_srgb(param);\n        c = _8111;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8119 = fa_srgb_to_linear(param_1);\n            c = _8119;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _591;\n    if (i.front_facing)\n    {\n        _591 = i.world_normal;\n    }\n    else\n    {\n        _591 = -i.world_normal;\n    }\n    float3 _615 = normalize(i.world_tangent.xyz - (_591 * dot(_591, i.world_tangent.xyz)));\n    float3 _642 = normalize(((_615 * m.x) + ((cross(_591, _615) * i.world_tangent.w) * m.y)) + (_591 * m.z));\n    float3 _645;\n    if (i.front_facing)\n    {\n        _645 = _642;\n    }\n    else\n    {\n        _645 = -_642;\n    }\n    return _645;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _708_fa_env_horizon.w);\n    float param = _708_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8259 = fa_tex_fix(param_2, param_3);\n    float4 _11531 = base_t;\n    _11531.x = _8259.x;\n    _11531.y = _8259.y;\n    _11531.z = _8259.z;\n    base_t = _11531;\n    float4 _8273 = (_11531 * _708_fa_base_color) * i.vertex_color;\n    float3 _11258 = i.world_normal;\n    float2 _11281 = 0.0f.xx;\n    if (_708_fa_maps.z > 0.5f)\n    {\n        float param_4 = _708_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _708_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8308 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8308 * 2.0f) - 1.0f.xxx;\n        bool _8315 = _708_fa_layers_f.w > 0.5f;\n        bool _8322;\n        if (_8315)\n        {\n            _8322 = _708_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8322 = _8315;\n        }\n        if (_8322)\n        {\n            _11281 = m.xy;\n        }\n        else\n        {\n            float3 _8331 = m;\n            float2 _8333 = _8331.xy * _708_fa_maps.x;\n            float3 _11539 = _8331;\n            _11539.x = _8333.x;\n            _11539.y = _8333.y;\n            m = _11539;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _11539;\n            _11258 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _708_fa_env_horizon.w);\n    float param_10 = _708_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8363 = fa_tex_fix(param_12, param_13);\n    float4 _11542 = mrt;\n    _11542.x = _8363.x;\n    _11542.y = _8363.y;\n    _11542.z = _8363.z;\n    mrt = _11542;\n    float4 _8393 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _708_fa_env_horizon.w);\n    float param_14 = _708_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _8393.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8404 = fa_tex_fix(param_16, param_17);\n    float param_18 = _708_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _708_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8436 = fa_tex_fix(param_20, param_21);\n    float _11263 = _708_fa_layers_a.x;\n    float _11264 = _708_fa_layers_a.y;\n    float _11267 = _708_fa_layers_a.z;\n    float _11266 = _708_fa_layers_b.w;\n    float _11269 = _708_fa_layers_c.x;\n    if (_708_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_708_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _11263 *= _8404.y;\n            _11264 *= _8404.z;\n            _11266 *= _8393.w;\n        }\n        if (_708_fa_layers_c.z > 1.5f)\n        {\n            _11267 *= mrt.x;\n            _11269 *= mrt.w;\n        }\n    }\n    Surface _11308 = { _8273.xyz, _8273.w, _11258, clamp(_708_fa_pbr.x * _8363.z, 0.0f, 1.0f), clamp(_708_fa_pbr.y * _8363.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_708_fa_maps.y * (_8404.x - 1.0f)), _708_fa_emissive.xyz + (_708_fa_model_emissive.xyz * _8436), _11263, _11264, _708_fa_layers_b.xyz, _11266, _11267, _708_fa_layers_a.w, _11269, _708_fa_layers_c.y, _708_fa_layers_d.xyz, _708_fa_tr_a.x, _708_fa_tr_a.y, _708_fa_tr_b.xyz, _708_fa_tr_a.z, _708_fa_layers_e.x, _708_fa_layers_e.y, _708_fa_layers_e.z, _708_fa_layers_f.xyz, _708_fa_layers_e.w, _11281 };\n    return _11308;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.albedo *= lerp(0.5f, 1.0f, height.Sample(height_smp, i.uv).x);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1877 = rect.zw - rect.xy;\n    float2 _1881 = _1877 * atlas;\n    float2 _1885 = ddx * _1881;\n    float2 _1889 = ddy * _1881;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1877), clamp(0.5f * log2(max(max(dot(_1885, _1885), dot(_1889, _1889)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1922 = _708_fa_counts.y < 0.5f;\n    bool _1929;\n    if (!_1922)\n    {\n        _1929 = _708_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1929 = _1922;\n    }\n    if (_1929)\n    {\n        return;\n    }\n    float3 _1935 = ddx(world_pos);\n    float3 _1938 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1942 = fa_cluster_texel(param);\n    int _1946 = int(_1942.w);\n    if (_1946 < 1)\n    {\n        return;\n    }\n    int _1956 = int(_708_fa_counts.y + 0.5f);\n    int param_1 = _1956;\n    float4 _1960 = fa_light_texel(param_1);\n    float2 _1963 = _1960.yz;\n    int _1967 = int(_1960.w);\n    int param_2 = _1956 + 1;\n    float4 _1972 = fa_light_texel(param_2);\n    float _1973 = _1972.x;\n    int _1979 = int(_708_fa_counts.w + 0.5f) - 1;\n    int _1983 = int(_1942.z);\n    float3 _2248;\n    for (int k = 0; k < _1946; k++)\n    {\n        int _1996 = _1983 + k;\n        int param_3 = _1967 + (_1996 >> 2);\n        int _2013 = (_1956 + 2) + (int(fa_light_texel(param_3)[_1996 & 3]) * 7);\n        int param_4 = _2013 + 6;\n        float4 _2018 = fa_light_texel(param_4);\n        if (((int(_2018.w + 0.5f) >> _1979) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2013;\n        float4 _2033 = fa_light_texel(param_5);\n        int param_6 = _2013 + 1;\n        float4 _2038 = fa_light_texel(param_6);\n        int param_7 = _2013 + 2;\n        float4 _2043 = fa_light_texel(param_7);\n        float3 _2046 = _2033.xyz;\n        float _2051 = dot(_2046, world_pos) + _2033.w;\n        float3 _2053 = _2038.xyz;\n        float _2058 = dot(_2053, world_pos) + _2038.w;\n        float3 _2060 = _2043.xyz;\n        float _2065 = dot(_2060, world_pos) + _2043.w;\n        bool _2070 = abs(_2051) > 0.5f;\n        bool _2078;\n        if (!_2070)\n        {\n            _2078 = abs(_2058) > 0.5f;\n        }\n        else\n        {\n            _2078 = _2070;\n        }\n        bool _2086;\n        if (!_2078)\n        {\n            _2086 = abs(_2065) > 0.5f;\n        }\n        else\n        {\n            _2086 = _2078;\n        }\n        if (_2086)\n        {\n            continue;\n        }\n        float _2101 = clamp(dot(geo_normal, normalize(_2060)) * _2018.z, 0.0f, 1.0f);\n        if (_2101 <= 0.0f)\n        {\n            continue;\n        }\n        float _2121 = (clamp((0.5f - abs(_2065)) * 10.0f, 0.0f, 1.0f) * _2101) * _2018.x;\n        float2 _2129 = float2(_2051 + 0.5f, 0.5f - _2058);\n        float2 _2139 = float2(dot(_2046, _1935), dot(_2053, _1935));\n        float2 _2149 = float2(dot(_2046, _1938), dot(_2053, _1938));\n        int param_8 = _2013 + 5;\n        float4 _2154 = fa_light_texel(param_8);\n        int param_9 = _2013 + 3;\n        float4 _2159 = fa_light_texel(param_9);\n        int param_10 = _2013 + 4;\n        float4 _2164 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2154.xyz;\n        bool _2174 = _2159.z > _2159.x;\n        if (_2174)\n        {\n            float4 param_11 = _2159;\n            float2 param_12 = _2129;\n            float2 param_13 = _1963;\n            float2 param_14 = _2139;\n            float2 param_15 = _2149;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1973 > 0.5f) && (_1973 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2200 = fa_dc_to_linear(param_16);\n                float4 _11358 = tx;\n                _11358.x = _2200.x;\n                _11358.y = _2200.y;\n                _11358.z = _2200.z;\n                tx = _11358;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2121 * tex_a) * _2154.w, 0.0f, 1.0f).xxx);\n        if (_2164.z > _2164.x)\n        {\n            float4 param_17 = _2164;\n            float2 param_18 = _2129;\n            float2 param_19 = _1963;\n            float2 param_20 = _2139;\n            float2 param_21 = _2149;\n            float4 _2244 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1973 > 1.5f)\n            {\n                float3 param_22 = _2244.xyz;\n                float3 _2254 = fa_dc_to_srgb(param_22);\n                _2248 = _2254;\n            }\n            else\n            {\n                _2248 = _2244.xyz;\n            }\n            float3 _2263 = (_2248 * 2.0f) - 1.0f.xxx;\n            float2 _2268 = _2263.xy * _2018.y;\n            float3 _2290 = (normalize(_2046) * _2268.x) + (normalize(_2053) * _2268.y);\n            float3 _2293 = normalize(normal);\n            normal = normalize(lerp(_2293, normalize((_2293 * max(_2263.z, 0.0500000007450580596923828125f)) + (_2290 - (_2293 * dot(_2293, _2290)))), clamp(_2121 * (_2174 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _8765 = ix < org.x;\n    bool _8774;\n    if (!_8765)\n    {\n        _8774 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8774 = _8765;\n    }\n    bool _8782;\n    if (!_8774)\n    {\n        _8782 = iz < org.y;\n    }\n    else\n    {\n        _8782 = _8774;\n    }\n    bool _8791;\n    if (!_8782)\n    {\n        _8791 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8791 = _8782;\n    }\n    if (_8791)\n    {\n        return 0.0f;\n    }\n    int _8801 = ((ix & 31) * 32) + (iz & 31);\n    int _8806 = base + (_8801 >> 2);\n    float4 _8817 = fa_light_tex.Load(int3(int2(_8806 & 1023, _8806 >> 10), 0));\n    int _8820 = _8801 & 3;\n    float _8824;\n    if (_8820 == 0)\n    {\n        _8824 = _8817.x;\n    }\n    else\n    {\n        float _8832;\n        if (_8820 == 1)\n        {\n            _8832 = _8817.y;\n        }\n        else\n        {\n            float _8840;\n            if (_8820 == 2)\n            {\n                _8840 = _8817.z;\n            }\n            else\n            {\n                _8840 = _8817.w;\n            }\n            _8832 = _8840;\n        }\n        _8824 = _8832;\n    }\n    return float(y < (_8824 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_708_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _8870 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _8875 = _8870.xz - 0.5f.xx;\n    float2 _8878 = floor(_8875);\n    float2 _8882 = _8875 - _8878;\n    int _8886 = int(_8878.x);\n    int _8890 = int(_8878.y);\n    int _8894 = int(_708_fa_weather3.x);\n    int2 _8902 = int2(int(_708_fa_weather3.y), int(_708_fa_weather3.z));\n    int param = _8886;\n    int param_1 = _8890;\n    float _8910 = _8870.y;\n    float param_2 = _8910;\n    int param_3 = _8894;\n    int2 param_4 = _8902;\n    int _8918 = _8886 + 1;\n    int param_5 = _8918;\n    int param_6 = _8890;\n    float param_7 = _8910;\n    int param_8 = _8894;\n    int2 param_9 = _8902;\n    int _8932 = _8890 + 1;\n    int param_10 = _8886;\n    int param_11 = _8932;\n    float param_12 = _8910;\n    int param_13 = _8894;\n    int2 param_14 = _8902;\n    int param_15 = _8918;\n    int param_16 = _8932;\n    float param_17 = _8910;\n    int param_18 = _8894;\n    int2 param_19 = _8902;\n    float _8962 = _8882.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8962), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8962), _8882.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _708_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _8552 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _8562 = _8552 + dot(_8552, _8552.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_8562.x + _8562.y) * _8562.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _8576 = floor(p);\n    float2 _8579 = frac(p);\n    float2 _8587 = (_8579 * _8579) * (3.0f.xx - (_8579 * 2.0f));\n    float2 _8592 = mod(_8576, period.xx);\n    float2 _8599 = mod(_8576 + 1.0f.xx, period.xx);\n    float2 param = _8592;\n    float2 param_1 = float2(_8599.x, _8592.y);\n    float _8611 = _8587.x;\n    float2 param_2 = float2(_8592.x, _8599.y);\n    float2 param_3 = _8599;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _8611), lerp(fa_hash21(param_2), fa_hash21(param_3), _8611), _8587.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _8654 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_8654 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _8662 = xz * 3.0f;\n    float2 _8668 = mod(floor(_8662), 3840.0f.xx);\n    float2 param = _8668 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _8686 = frac(_8662) - 0.5f.xx;\n    float2 param_1 = _8668 + 3.0f.xx;\n    float2 param_2 = _8668 + 29.0f.xx;\n    float2 _8704 = _8686 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _8668 + 17.0f.xx;\n    float _8716 = frac((_708_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _8719 = length(_8704);\n    float _8724 = _8719 - (_8716 * 0.3499999940395355224609375f);\n    return (_8704 / max(_8719, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_8724 * 70.0f) * (((1.0f - _8716) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_8724)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_8686.x), abs(_8686.y))))) * _8654);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _8978 = clamp(_708_fa_weather.x, 0.0f, 1.0f);\n    float wet = _8978;\n    float _8982 = clamp(_708_fa_weather.y, 0.0f, 1.0f);\n    float snow = _8982;\n    float _8986 = clamp(_708_fa_weather.w, 0.0f, 1.0f);\n    float pud = _8986;\n    if (((_8978 <= 0.0f) && (_8982 <= 0.0f)) && (_8986 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9004 = 1.0f - fa_shelter(param);\n    float _9006 = wet;\n    float _9007 = _9006 * _9004;\n    wet = _9007;\n    float _9009 = snow;\n    float _9010 = _9009 * _9004;\n    snow = _9010;\n    float _9012 = pud;\n    float _9013 = _9012 * _9004;\n    pud = _9013;\n    if (((_9007 <= 0.0f) && (_9010 <= 0.0f)) && (_9013 <= 0.0f))\n    {\n        return;\n    }\n    float3 _9028 = s.normal;\n    float _9032 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_9028).y);\n    float _9035 = s.metallic;\n    float _9037 = 1.0f - clamp(_9035, 0.0f, 1.0f);\n    float _9041 = 1.0f - _9032;\n    float _9042 = wet * _9041;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9042) * _9037));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9042);\n    float _9065 = (0.300000011920928955078125f * _9042) * _9037;\n    if (_9065 > s.clearcoat)\n    {\n        s.clearcoat = _9065;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9078;\n    if (pud > 0.0f)\n    {\n        _9078 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9078 = 0.0f;\n    }\n    if (_9078 > 0.0f)\n    {\n        float2 _9096 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _9096 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_9096 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _9129 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _9078) * _9041;\n        if (_9129 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _9129.xxx);\n            float _9144 = clamp(_708_fa_weather2.x, 0.0f, 1.0f);\n            if (_9144 > 0.0f)\n            {\n                float2 param_5 = _9096;\n                float param_6 = _9144;\n                float param_7 = fa_footprint;\n                float2 _9156 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_9156.x, 0.0f, _9156.y) * _9129);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _9129));\n            s.metallic *= (1.0f - _9129);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _9129);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _9129);\n            s.clearcoat = max(s.clearcoat, _9129);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_708_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_9032 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9041;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _9032);\n    s.clearcoat *= _9041;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4905 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _4913 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _4916 = int(_4905);\n    int _4919 = int(_4913);\n    float _4929 = _4913 - float(_4919);\n    int _4984 = (_4916 * 9) + _4919;\n    int _5004 = ((_4916 + 1) * 9) + _4919;\n    return lerp(lerp(_4980[_4984], _4980[_4984 + 1], _4929), lerp(_4980[_5004], _4980[_5004 + 1], _4929), _4905 - float(_4916));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _11167 = false;\n    float _11168 = 1.0f;\n    float _11169 = 1.0f;\n    float _11170 = 1.0f;\n    float _11171 = 0.0f;\n    float _11172 = 0.0f;\n    float _11173 = 0.0f;\n    float _11174 = 0.0f;\n    float _11176 = 1.0f;\n    bool _11177 = false;\n    float3 _11178 = 0.0f.xxx;\n    float _11179 = 1.0f;\n    float _11180 = 1.0f;\n    float _11181 = 1.0f;\n    float _11182 = 0.0f;\n    float _11183 = 0.0f;\n    float3 _11184 = float3(1.0f, 0.0f, 0.0f);\n    float3 _11185 = float3(0.0f, 0.0f, 1.0f);\n    float _11186 = 1.0f;\n    float _11187 = 1.0f;\n    bool _11188 = false;\n    float _11189 = 0.0f;\n    float3 _11190 = float3(1.0f, 0.0f, 0.0f);\n    float _11191 = 0.0f;\n    float _11192 = 0.0f;\n    float3 _11193 = 1.0f.xxx;\n    float _11194 = 0.0f;\n    float _5064 = clamp(s.specular, 0.0f, 1.0f);\n    float _5068 = clamp(s.ior, 1.0f, 3.0f);\n    bool _5073 = (_5064 != 1.0f) || (_5068 != 1.5f);\n    bool _5082;\n    if (!_5073)\n    {\n        _5082 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _5082 = _5073;\n    }\n    if (_5082)\n    {\n        float _5090 = (_5068 - 1.0f) / (_5068 + 1.0f);\n        f0 = lerp(min((_5090 * _5090).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _5064, s.albedo, metallic.xxx);\n        _11168 = lerp(_5064, 1.0f, metallic);\n        _11167 = true;\n    }\n    float _5117 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_5117 > 0.0f)\n    {\n        float _5125 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _11171 = _5117;\n        _11172 = _5125;\n        float _5132 = _5125 * _5125;\n        _11173 = _5132;\n        _11174 = _5132 * _5132;\n        float _5144 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _11176 = _5144;\n        _11169 = 1.0f - (_5117 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5144, 0.0f, 1.0f), 5.0f))));\n        _11167 = true;\n    }\n    float3 _5163 = max(s.sheen_color, 0.0f.xxx);\n    float _5172 = max(_5163.x, max(_5163.y, _5163.z));\n    if (_5172 > 0.0f)\n    {\n        float _5180 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _11177 = true;\n        _11178 = _5163;\n        _11179 = _5180;\n        _11180 = _5180 * _5180;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _5180;\n        float _5197 = fa_sheen_albedo(param, param_1);\n        _11182 = _5197;\n        _11181 = 1.0f - min(_5172 * _5197, 1.0f);\n        _11167 = true;\n    }\n    _11170 = _11169 * _11181;\n    float _5216 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5216 != 0.0f)\n    {\n        float3 _5231 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5231;\n        if (dot(_5231, _5231) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5243 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5243.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5243.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5243.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5247 = t;\n        float3 _5248 = normalize(_5247);\n        t = _5248;\n        float3 _5273 = normalize((_5248 * cos(s.anisotropy_rotation)) + ((cross(n, _5248) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _11184 = _5273;\n        _11185 = cross(n, _5273);\n        float _5283 = roughness * roughness;\n        float _5289 = lerp(_5283, 1.0f, _5216 * _5216);\n        bool _5291 = _5216 > 0.0f;\n        _11186 = _5291 ? _5289 : _5283;\n        _11187 = _5291 ? _5283 : _5289;\n        _11183 = _5216;\n        _11167 = true;\n    }\n    float _5308 = clamp(s.hair, 0.0f, 1.0f);\n    if (_5308 > 0.0f)\n    {\n        float3 _5323 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5323;\n        if (dot(_5323, _5323) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5334 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_5334.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5334.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5334.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5338 = t_1;\n        float3 _5339 = normalize(_5338);\n        t_1 = _5339;\n        float3 _5348 = cross(n, _5339) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _11190 = normalize((t_1 * s.hair_flow.x) + (_5348 * s.hair_flow.y));\n        }\n        else\n        {\n            _11190 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5348 * sin(s.anisotropy_rotation)));\n        }\n        _11188 = true;\n        _11189 = _5308;\n        _11191 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _11192 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _11193 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _11194 = clamp(s.hair_wrap, 0.0f, 1.0f) * _5308;\n        _11167 = true;\n    }\n    FaLayers _11223 = { _11167, _11168, _11169, _11170, _11171, _11172, _11173, _11174, i.world_normal, _11176, _11177, _11178, _11179, _11180, _11181, _11182, _11183, _11184, _11185, _11186, _11187, _11188, _11189, _11190, _11191, _11192, _11193, _11194 };\n    return _11223;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4119_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4119_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_708_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4060 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4060;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_708_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _4716 = (1.0f - _708_fa_rpa_tile.w) - _708_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _4721 = _708_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_4716 > 0.0005000000237487256526947021484375f)\n    {\n        if (_4721)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _708_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4716;\n            }\n        }\n        else\n        {\n            amb = _708_fa_ambient.xyz * _4716;\n        }\n    }\n    bool _4772 = _708_fa_rpa_tile.w > 0.0f;\n    if (_4772)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _708_fa_rpa_tile.xy;\n            float param_4 = _708_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _708_fa_rpa_tile.w);\n        }\n    }\n    bool _4803 = _708_fa_rpb_tile.w > 0.0f;\n    if (_4803)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _708_fa_rpb_tile.xy;\n            float param_7 = _708_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _708_fa_rpb_tile.w);\n        }\n    }\n    if ((_4721 || _4772) || _4803)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _4080 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _4083 = _4080.x;\n    float _4085 = _4080.z;\n    float2 e = float2(_4083, _4085);\n    if (_4080.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_4085)) * ((_4083 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_4083)) * ((_4085 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _9245 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _9250 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _9255 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _9260 = fa_light_texel(param_3);\n    bool _9263 = _9260.z < 0.5f;\n    bool _9271;\n    if (!_9263)\n    {\n        _9271 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _9271 = _9263;\n    }\n    if (_9271)\n    {\n        return 0.0f.xxx;\n    }\n    float _9278 = max(_9245.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9281 = _9250.xyz;\n    float3 _9285 = _9245.xyz;\n    float3 _9289 = (fa_world_pos - _9285) / _9278.xxx;\n    float3 _9298 = min(_9289 + 0.5f.xxx, (_9281 - 0.5f.xxx) - _9289);\n    float _9307 = min(_9298.x, min(_9298.y, _9298.z));\n    if (!(_9307 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9322 = _9281 - 1.0f.xxx;\n    float3 _9323 = clamp(_9289, 0.0f.xxx, _9322);\n    float3 _9331 = min(floor(_9323), max(_9281 - 2.0f.xxx, 0.0f.xxx));\n    float3 _9335 = _9323 - _9331;\n    float3 _9346 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _9278));\n    int _9351 = int(_9255.y + 0.5f);\n    float _9356 = 0.3257350027561187744140625f * n.y;\n    float _9360 = 0.3257350027561187744140625f * n.z;\n    float _9364 = 0.3257350027561187744140625f * n.x;\n    float _9371 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9378 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9387 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9394 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9407 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _9414 = 8 + int(_9260.w);\n    float _9441;\n    float _9454;\n    float _9468;\n    for (int k = 0; k < _9414; k++)\n    {\n        float _9427 = float(k & 1);\n        float _9431 = float((k >> 1) & 1);\n        float _9435 = float((k >> 2) & 1);\n        if (_9427 > 0.5f)\n        {\n            _9441 = _9335.x;\n        }\n        else\n        {\n            _9441 = 1.0f - _9335.x;\n        }\n        if (_9431 > 0.5f)\n        {\n            _9454 = _9335.y;\n        }\n        else\n        {\n            _9454 = 1.0f - _9335.y;\n        }\n        if (_9435 > 0.5f)\n        {\n            _9468 = _9335.z;\n        }\n        else\n        {\n            _9468 = 1.0f - _9335.z;\n        }\n        float _9478 = (_9441 * _9454) * _9468;\n        if (!(_9478 > 0.0f))\n        {\n            continue;\n        }\n        float3 _9491 = min(_9331 + float3(_9427, _9431, _9435), _9322);\n        int _9511 = int(((_9255.x + _9491.x) + (_9250.x * (_9491.y + (_9250.y * _9491.z)))) + 0.5f);\n        float2 _9526 = float2(float(_9511 % _9351) * 10.0f, 1024.0f + (float(_9511 / _9351) * 11.0f));\n        float2 param_4 = _9526 + float2(9.5f, 10.5f);\n        float4 _9534 = fa_gi_fetch(param_4);\n        bool _9537 = _9534.y < 0.5f;\n        bool _9546;\n        if (!_9537)\n        {\n            _9546 = _9534.x > _9260.y;\n        }\n        else\n        {\n            _9546 = _9537;\n        }\n        if (_9546)\n        {\n            continue;\n        }\n        float3 _9558 = _9346 - (_9285 + (_9491 * _9278));\n        float _9561 = length(_9558);\n        float3 _9567 = _9558 / max(_9561, 9.9999997473787516355514526367188e-05f).xxx;\n        float _9577 = max(9.9999997473787516355514526367188e-05f, (dot(-_9567, n) + 1.0f) * 0.5f);\n        float w = _9478 * (_9577 * _9577);\n        float3 param_5 = _9567;\n        float2 param_6 = (_9526 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _9596 = fa_gi_fetch(param_6);\n        float _9603 = _9561 / max(_9255.z, 9.9999997473787516355514526367188e-05f);\n        float _9606 = _9596.x;\n        if (_9603 > _9606)\n        {\n            float _9619 = max(_9596.y - (_9606 * _9606), 0.0f);\n            float _9624 = _9603 - _9606;\n            float _9633 = _9619 / max(_9619 + (_9624 * _9624), 9.9999999600419720025001879548654e-13f);\n            w *= ((_9633 * _9633) * _9633);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _9526 + float2(0.5f, 10.5f);\n        float2 param_8 = _9526 + float2(1.5f, 10.5f);\n        float2 param_9 = _9526 + float2(2.5f, 10.5f);\n        float2 param_10 = _9526 + float2(3.5f, 10.5f);\n        float2 param_11 = _9526 + float2(4.5f, 10.5f);\n        float2 param_12 = _9526 + float2(5.5f, 10.5f);\n        float2 param_13 = _9526 + float2(6.5f, 10.5f);\n        float2 param_14 = _9526 + float2(7.5f, 10.5f);\n        float2 param_15 = _9526 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _9356)) + (fa_gi_fetch(param_9).xyz * _9360)) + (fa_gi_fetch(param_10).xyz * _9364)) + (fa_gi_fetch(param_11).xyz * _9371)) + (fa_gi_fetch(param_12).xyz * _9378)) + (fa_gi_fetch(param_13).xyz * _9387)) + (fa_gi_fetch(param_14).xyz * _9394)) + (fa_gi_fetch(param_15).xyz * _9407)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_9307 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _9757;\n    if (_708_fa_gi.z > 0.5f)\n    {\n        _9757 = _9260.x;\n    }\n    else\n    {\n        _9757 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_9255.w * _9757);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    float3 _9781 = normalize(_708_fa_camera_pos.xyz - fa_world_pos);\n    int _9786 = int(_708_fa_gi.x + 0.5f);\n    int _9791 = int(_708_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _9791) && (k < 8); k++)\n    {\n        int param = _9786 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9781;\n        float3 _9816 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9821 = param_3 * left;\n        acc += (_9816 * _9821);\n        left -= _9821;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_708_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _9850 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9850;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_708_fa_gi_px.x > 0.5f)\n    {\n        float4 _9892 = float4(fa_world_pos, 1.0f);\n        float2 _9911 = float2(dot(_708_fa_ct_vpx, _9892), dot(_708_fa_ct_vpy, _9892)) / max(dot(_708_fa_ct_vpw, _9892), 9.9999997473787516355514526367188e-05f).xx;\n        float _9920;\n        if (_708_fa_ct_a.y > 0.5f)\n        {\n            _9920 = (_9911.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _9920 = 0.5f - (_9911.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_9911.x * 0.5f) + 0.5f, _9920) * _708_fa_ct_a.zw), int2(0, 0), int2(_708_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_708_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _708_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_708_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_708_fa_cl_info.x) + int(_708_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_708_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6879;\n    if (fa_lm.z > 0.5f)\n    {\n        _6879 = 0.0f;\n    }\n    else\n    {\n        _6879 = 1.0f - clamp(_708_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _6890 = _6879 < 1.0f;\n    bool _6896;\n    if (_6890)\n    {\n        int param = li;\n        _6896 = fa_light_baked(param);\n    }\n    else\n    {\n        _6896 = _6890;\n    }\n    return _6896 ? _6879 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _776_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _776_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _895 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _908 = (c - (ru * hx)) - p;\n        float3 _914 = ru * (2.0f * hx);\n        float _920 = max(dot(_914, _914), 9.9999999392252902907785028219223e-09f);\n        float _924 = dot(_908, _914);\n        float t = clamp((-_924) / _920, 0.0f, 1.0f);\n        if (_895)\n        {\n            float _939 = dot(r, _914);\n            float _945 = _920 - (_939 * _939);\n            if (abs(_945) > (9.9999997473787516355514526367188e-06f * _920))\n            {\n                t = clamp(((dot(r, _908) * _939) - _924) / _945, 0.0f, 1.0f);\n            }\n        }\n        return (p + _908) + (_914 * t);\n    }\n    float3 q = p;\n    float _977 = dot(r, axis);\n    bool _985;\n    if (_895)\n    {\n        _985 = abs(_977) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _985 = _895;\n    }\n    if (_985)\n    {\n        float _995 = dot(c - p, axis) / _977;\n        if (_995 > 0.0f)\n        {\n            q = p + (r * _995);\n        }\n    }\n    float3 _1008 = q - c;\n    float2 xy = float2(dot(_1008, ru), dot(_1008, uu));\n    if (shape > 0.5f)\n    {\n        float _1023 = length(xy);\n        if (_1023 > hx)\n        {\n            xy *= (hx / _1023);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _657 = abs(d);\n    float _659 = _657.x;\n    float _661 = _657.y;\n    bool _662 = _659 >= _661;\n    bool _670;\n    if (_662)\n    {\n        _670 = _659 >= _657.z;\n    }\n    else\n    {\n        _670 = _662;\n    }\n    int _671;\n    if (_670)\n    {\n        _671 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _685;\n        if (_661 >= _657.z)\n        {\n            _685 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _685 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _671 = _685;\n    }\n    return _671;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _815 = dot(d, right);\n    float _819 = dot(d, up);\n    float _830;\n    if (((_815 * _815) + (_819 * _819)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _830 = atan2(_819, _815) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _830 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_830 - floor(_830)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1061 = fa_light_base(param);\n    bool _1065 = _708_fa_ambient.w > 4.5f;\n    int param_1 = _1061;\n    float4 _1069 = fa_light_texel(param_1);\n    int param_2 = _1061 + 1;\n    float4 _1074 = fa_light_texel(param_2);\n    float _1077 = _1074.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1089 = _1065 && (_1077 > 2.5f);\n    fa_light_is_area = _1089;\n    bool _1091 = _1077 < 0.5f;\n    float3 l;\n    if (_1091)\n    {\n        l = normalize(_1069.xyz);\n        if (_1065)\n        {\n            int param_3 = _1061 + 6;\n            float4 _1105 = fa_light_texel(param_3);\n            if (_1105.z > 0.5f)\n            {\n                int param_4 = _1061 + 4;\n                float4 _1115 = fa_light_texel(param_4);\n                int param_5 = _1061 + 5;\n                float4 _1120 = fa_light_texel(param_5);\n                float2 param_6 = _1105.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1115.xyz) * _1115.w, (-dot(world_pos, _1120.xyz)) * _1120.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1150 = _1069.xyz;\n        float3 _1152 = _1150 - world_pos;\n        float3 to_light = _1152;\n        float _1155 = length(_1152);\n        float reach = _1155;\n        bool front = true;\n        if (_1089)\n        {\n            int param_8 = _1061 + 7;\n            reach = max(_1155 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1061 + 4;\n            float4 _1179 = fa_light_texel(param_9);\n            int param_10 = _1061 + 5;\n            float4 _1184 = fa_light_texel(param_10);\n            int param_11 = _1061 + 6;\n            float4 _1189 = fa_light_texel(param_11);\n            float _1190 = _1189.w;\n            int param_12 = _1061 + 2;\n            float3 _1197 = normalize(fa_light_texel(param_12).xyz);\n            bool _1199 = _1190 > 1.5f;\n            bool _1207;\n            if (!_1199)\n            {\n                _1207 = dot(_1197, to_light) < 0.0f;\n            }\n            else\n            {\n                _1207 = _1199;\n            }\n            front = _1207;\n            float3 r = 0.0f.xxx;\n            float3 _1216 = _708_fa_camera_pos.xyz - world_pos;\n            bool _1220 = dot(n, n) > 0.5f;\n            bool _1228;\n            if (_1220)\n            {\n                _1228 = dot(_1216, _1216) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1228 = _1220;\n            }\n            if (_1228)\n            {\n                r = reflect(-normalize(_1216), normalize(n));\n            }\n            float3 param_13 = _1150;\n            float3 param_14 = _1197;\n            float3 param_15 = _1179.xyz;\n            float3 param_16 = _1184.xyz;\n            float param_17 = _1179.w;\n            float param_18 = _1184.w;\n            float param_19 = _1190;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1264 = length(to_light);\n        dist = _1264;\n        l = to_light / max(_1264, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1278 = reach / max(_1069.w, 0.001000000047497451305389404296875f);\n        float _1284 = clamp(1.0f - (_1278 * _1278), 0.0f, 1.0f);\n        float _1286;\n        if (front)\n        {\n            _1286 = _1284 * _1284;\n        }\n        else\n        {\n            _1286 = 0.0f;\n        }\n        atten = _1286;\n        bool _1297 = _1077 < 2.5f;\n        if ((_1077 > 1.5f) && _1297)\n        {\n            int param_22 = _1061 + 2;\n            float4 _1305 = fa_light_texel(param_22);\n            float _1315 = _1305.w;\n            int param_23 = _1061 + 3;\n            float4 _1320 = fa_light_texel(param_23);\n            float _1321 = _1320.x;\n            float cos_inner = _1321;\n            if (_1321 > 1.5f)\n            {\n                cos_inner = lerp(_1315, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1315, cos_inner, dot(-l, normalize(_1305.xyz)));\n        }\n        if (_1065 && (_1077 < 1.5f))\n        {\n            int param_24 = _1061 + 6;\n            float4 _1345 = fa_light_texel(param_24);\n            if (_1345.z > 0.5f)\n            {\n                float3 _1353 = -to_light;\n                int param_25 = _1061 + 4;\n                int param_26 = _1061 + 5;\n                float3 _1367 = fa_light_texel(param_25).xyz;\n                float3 _1371 = fa_light_texel(param_26).xyz;\n                float3 _1380 = float3(dot(_1353, _1367), dot(_1353, _1371), dot(_1353, cross(_1367, _1371)));\n                float3 param_27 = _1380;\n                int _1384 = fa_cube_face(param_27);\n                int param_28 = _1384;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1411 = float2(dot(_1380, cross(param_29, param_30)), dot(_1380, param_30)) / max(dot(_1380, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1415 = _1384 / 3;\n                float2 param_31 = _1345.xy + (float2(float(_1384 - (_1415 * 3)), float(_1415)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1411.x), 0.5f - (0.5f * _1411.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1061 + 7;\n            float4 _1445 = fa_light_texel(param_33);\n            if (_1445.z > 0.5f)\n            {\n                int param_34 = _1061 + 2;\n                int param_35 = _1061 + 4;\n                int param_36 = _1061 + 5;\n                float2 param_37 = _1445.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1065 && _1297)\n            {\n                int param_42 = _1061 + 6;\n                float4 _1492 = fa_light_texel(param_42);\n                int param_43 = _1061 + 7;\n                float4 _1497 = fa_light_texel(param_43);\n                bool _1500 = _1492.z > 0.5f;\n                bool _1507;\n                if (!_1500)\n                {\n                    _1507 = _1497.z > 0.5f;\n                }\n                else\n                {\n                    _1507 = _1500;\n                }\n                if (_1507)\n                {\n                    int param_44 = _1061 + 2;\n                    float4 _1514 = fa_light_texel(param_44);\n                    float3 _1518 = normalize(_1514.xyz);\n                    int param_45 = _1061 + 4;\n                    float4 _1523 = fa_light_texel(param_45);\n                    int param_46 = _1061 + 5;\n                    float4 _1528 = fa_light_texel(param_46);\n                    if (_1500)\n                    {\n                        float3 _1536 = -to_light;\n                        float _1543 = _1514.w;\n                        float _1559 = 0.5f / max(dot(_1536, _1518) * (sqrt(max(1.0f - (_1543 * _1543), 0.0f)) / max(_1543, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1492.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1536, _1523.xyz) * _1559), 0.5f - (dot(_1536, _1528.xyz) * _1559));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1497.z > 0.5f)\n                    {\n                        float2 param_49 = _1497.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1518;\n                        float3 param_52 = _1523.xyz;\n                        float3 param_53 = _1528.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11155 = _1074.xyz * atten;\n    if (_1065)\n    {\n        _11155 *= fa_light_tint;\n    }\n    int _1628;\n    if (_1091)\n    {\n        _1628 = 0;\n    }\n    else\n    {\n        _1628 = ((_1077 > 1.5f) && (_1077 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _11166 = { l, _11155, atten, 1.0f, dist, _1628 };\n    return _11166;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2360;\n    if (i == 0)\n    {\n        _2360 = _2370_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2376;\n        if (i == 1)\n        {\n            _2376 = _2370_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2384;\n            if (i == 2)\n            {\n                _2384 = _2370_fa_shadow_split.z;\n            }\n            else\n            {\n                _2384 = _2370_fa_shadow_split.w;\n            }\n            _2376 = _2384;\n        }\n        _2360 = _2376;\n    }\n    return _2360;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2417 = fa_shadow_depth(param, param_1);\n    float _2421;\n    if (conv.x < 0.5f)\n    {\n        _2421 = _2417;\n    }\n    else\n    {\n        _2421 = (conv.y * conv.z) / (conv.z - (_2417 * (conv.z - conv.y)));\n    }\n    return _2421;\n}\n\nfloat fa_shadow_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2467 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2473 = float2(cos(_2467), sin(_2467));\n    float2 dir = _2473;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2482;\n        if (k < 0.0f)\n        {\n            _2482 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2482 = k;\n        }\n        float _2501 = clamp((_2482 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2520 = sqrt((float(i) + 0.5f) * 0.0625f) * _2501;\n            float2 param_3 = uv + (dir * (_2370_fa_shadow_bias.zw * _2520));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2534 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2534 < (zr - (_2520 * plane)))\n            {\n                sum += _2534;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2562 = sum / cnt;\n        float _2572;\n        if (k < 0.0f)\n        {\n            _2572 = (-k) / max(_2562, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2572 = k;\n        }\n        radius = clamp(((max(zr - _2562, 0.0f) * unit) * _2572) / texel_m, 1.5f, 16.0f);\n        dir = _2473;\n    }\n    float lit = 0.0f;\n    int _2598 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2598; i_1++)\n    {\n        float _2617 = sqrt((float(i_1) + 0.5f) / float(_2598)) * radius;\n        float2 param_7 = uv + (dir * (_2370_fa_shadow_bias.zw * _2617));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2617 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2598);\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2663 = max(_2370_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2668 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2674 = sqrt(1.0f - (_2668 * _2668));\n    float _2682 = min(_2674 / max(_2668, 0.20000000298023223876953125f), 4.0f);\n    float _2687;\n    if (_2370_fa_shadow_bias.y > 0.0f)\n    {\n        _2687 = _2370_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2687 = 1.5f * _2370_fa_shadow_info[ci].x;\n    }\n    float4 _2712 = mul(float4(world + (n * (_2687 * _2674)), 1.0f), _2370_fa_shadow_mat[ci]);\n    float _2719 = _2712.x;\n    bool _2722 = _2719 < _2370_fa_shadow_rect[ci].x;\n    bool _2731;\n    if (!_2722)\n    {\n        _2731 = _2719 > _2370_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2731 = _2722;\n    }\n    bool _2740;\n    if (!_2731)\n    {\n        _2740 = _2712.y < _2370_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2740 = _2731;\n    }\n    bool _2749;\n    if (!_2740)\n    {\n        _2749 = _2712.y > _2370_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2749 = _2740;\n    }\n    bool _2756;\n    if (!_2749)\n    {\n        _2756 = _2712.z > 1.0f;\n    }\n    else\n    {\n        _2756 = _2749;\n    }\n    if (_2756)\n    {\n        return -1.0f;\n    }\n    float _2764;\n    if (_2370_fa_shadow_bias.x > 0.0f)\n    {\n        _2764 = _2370_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2764 = 1.5f * _2370_fa_shadow_info[ci].x;\n    }\n    float2 param = _2712.xy;\n    float4 param_1 = _2370_fa_shadow_rect[ci];\n    float param_2 = _2712.z - ((_2764 * (1.0f + (0.5f * _2682))) / _2663);\n    float param_3 = _2370_fa_shadow_info[ci].x;\n    float param_4 = _2663;\n    float param_5 = _2663 * 0.25f;\n    float param_6 = ((_2370_fa_shadow_info[ci].x * min(_2682, 3.0f)) * 0.5f) / _2663;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2370_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2370_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_708_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3142 = int(_2370_fa_shadow_cfg.x + 0.5f);\n    if (_3142 < 1)\n    {\n        return 1.0f;\n    }\n    float _3157 = dot(world - _2370_fa_shadow_eye.xyz, _2370_fa_shadow_fwd.xyz);\n    int param = _3142 - 1;\n    if (_3157 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _3169 = _3142 > 1;\n    bool _3176;\n    if (_3169)\n    {\n        _3176 = _3157 > _2370_fa_shadow_split.x;\n    }\n    else\n    {\n        _3176 = _3169;\n    }\n    if (_3176)\n    {\n        ci = 1;\n    }\n    bool _3180 = _3142 > 2;\n    bool _3187;\n    if (_3180)\n    {\n        _3187 = _3157 > _2370_fa_shadow_split.y;\n    }\n    else\n    {\n        _3187 = _3180;\n    }\n    if (_3187)\n    {\n        ci = 2;\n    }\n    bool _3191 = _3142 > 3;\n    bool _3198;\n    if (_3191)\n    {\n        _3198 = _3157 > _2370_fa_shadow_split.z;\n    }\n    else\n    {\n        _3198 = _3191;\n    }\n    if (_3198)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3209 = min(_3142, 4);\n    float _3250;\n    for (int c = ci; c < _3209; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3229 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3229;\n            break;\n        }\n        if (_3229 < 0.0f)\n        {\n            continue;\n        }\n        s = _3229;\n        ci = c;\n        if (_2370_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3250 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3250 = _2370_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3269 = _2370_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3250, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_3157 - (fa_shadow_split_at(param_7) - _3269)) / _3269, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3301;\n        if ((ci + 1) < _3142)\n        {\n            _3301 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3301 = 1.0f;\n        }\n        s = lerp(s, _3301, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _3409 = _708_fa_ct_b.y > 0.5f;\n    bool _3415;\n    if (_3409)\n    {\n        _3415 = _708_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3415 = _3409;\n    }\n    if (_3415)\n    {\n        float _3429 = dot(_708_fa_ct_fwd.xyz, fa_world_pos) + _708_fa_ct_fwd.w;\n        float4 _3437 = float4(fa_world_pos, 1.0f);\n        float _3443 = dot(_708_fa_ct_vpw, _3437);\n        if (_3443 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3462 = float2(dot(_708_fa_ct_vpx, _3437), dot(_708_fa_ct_vpy, _3437)) / _3443.xx;\n            float _3467 = (_3462.x * 0.5f) + 0.5f;\n            float _3471;\n            if (_708_fa_ct_a.y > 0.5f)\n            {\n                _3471 = (_3462.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3471 = 0.5f - (_3462.y * 0.5f);\n            }\n            bool _3487 = _3467 >= 0.0f;\n            bool _3493;\n            if (_3487)\n            {\n                _3493 = _3467 < 1.0f;\n            }\n            else\n            {\n                _3493 = _3487;\n            }\n            bool _3499;\n            if (_3493)\n            {\n                _3499 = _3471 >= 0.0f;\n            }\n            else\n            {\n                _3499 = _3493;\n            }\n            bool _3505;\n            if (_3499)\n            {\n                _3505 = _3471 < 1.0f;\n            }\n            else\n            {\n                _3505 = _3499;\n            }\n            if (_3505)\n            {\n                float4 _3530 = fa_screen_tex.Load(int3(clamp(int2(float2(_3467, _3471) * _708_fa_ct_a.zw), int2(0, 0), int2(_708_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3533 = _3530.w > 0.5f;\n                bool _3549;\n                if (_3533)\n                {\n                    _3549 = abs(_3429 - _3530.x) <= (((0.00200000009499490261077880859375f * _3429) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3549 = _3533;\n                }\n                if (_3549)\n                {\n                    rt_hit = true;\n                    rt_vis = _3530.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3556 = !rt_hit;\n    bool _3563;\n    if (!_3556)\n    {\n        _3563 = _708_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3563 = _3556;\n    }\n    if (_3563)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3579;\n        if (_708_fa_ct_b.z > 0.5f)\n        {\n            _3579 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3579 = rt_vis;\n        }\n        return _3579;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _3602 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _3605 = _3602.w > 0.5f;\n    bool _3615;\n    if (_3605)\n    {\n        _3615 = abs(d - _3602.x) <= tol;\n    }\n    else\n    {\n        _3615 = _3605;\n    }\n    if (_3615)\n    {\n        best = min(best, mod(floor(_3602.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2822 = _708_fa_pbr.z < 0.5f;\n    bool _2829;\n    if (!_2822)\n    {\n        _2829 = _2370_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2829 = _2822;\n    }\n    if (_2829)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2370_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2842 = fa_light_texel(param);\n    float _2843 = _2842.x;\n    if (_2843 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2852 = int(_2843 + 0.5f);\n    int param_1 = _2852;\n    float4 _2856 = fa_light_texel(param_1);\n    int param_2 = _2852 + 1;\n    float4 _2861 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2864 = _2856.y;\n    if (_2864 > 0.0f)\n    {\n        float _2881 = 1.0f - smoothstep(0.75f * _2864, _2864, length(world - _2370_fa_shadow_eye.xyz));\n        fade = _2881;\n        if (_2881 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2856.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2905 = (_2852 + 2) + (face * 6);\n    int param_4 = _2905;\n    int param_5 = _2905 + 1;\n    int param_6 = _2905 + 3;\n    float4 _2919 = fa_light_texel(param_6);\n    int param_7 = _2905 + 4;\n    float4 _2924 = fa_light_texel(param_7);\n    int param_8 = _2905 + 5;\n    float4 _2929 = fa_light_texel(param_8);\n    float _2941 = _2929.x * max(dot(_2919, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2946 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2969 = clamp(dot(n, _2919.xyz), -1.0f, 1.0f);\n    float _2988 = min(sqrt(1.0f - (_2969 * _2969)) / max(abs(dot(n, world - lpos)) / max(dot(_2919, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _2991 = _2861.y;\n    float _2993;\n    if (_2991 > 0.0f)\n    {\n        _2993 = _2991;\n    }\n    else\n    {\n        _2993 = 1.5f * _2941;\n    }\n    float4 _3013 = float4(world + (n * (_2993 * sqrt(1.0f - (_2946 * _2946)))), 1.0f);\n    float _3017 = dot(_2919, _3013);\n    float _3020 = _2929.y;\n    if (_3017 < _3020)\n    {\n        return 1.0f;\n    }\n    float2 _3035 = float2(dot(fa_light_texel(param_4), _3013), dot(fa_light_texel(param_5), _3013)) / _3017.xx;\n    float _3037 = _3035.x;\n    bool _3040 = _3037 < _2924.x;\n    bool _3049;\n    if (!_3040)\n    {\n        _3049 = _3037 > _2924.z;\n    }\n    else\n    {\n        _3049 = _3040;\n    }\n    bool _3058;\n    if (!_3049)\n    {\n        _3058 = _3035.y < _2924.y;\n    }\n    else\n    {\n        _3058 = _3049;\n    }\n    bool _3067;\n    if (!_3058)\n    {\n        _3067 = _3035.y > _2924.w;\n    }\n    else\n    {\n        _3067 = _3058;\n    }\n    if (_3067)\n    {\n        return 1.0f;\n    }\n    float _3073 = _2861.x;\n    float _3075;\n    if (_3073 > 0.0f)\n    {\n        _3075 = _3073;\n    }\n    else\n    {\n        _3075 = 1.5f * _2941;\n    }\n    float2 param_9 = _3035;\n    float4 param_10 = _2924;\n    float param_11 = _3017 - (_3075 * (1.0f + (0.5f * _2988)));\n    float param_12 = _2941;\n    float param_13 = 1.0f;\n    float param_14 = _2929.z * 0.25f;\n    float param_15 = (_2941 * min(_2988, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _3020, _2929.z);\n    int param_17 = int(_2856.z + 0.5f);\n    float param_18 = _2856.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _3635 = _708_fa_ct_b.w > 0.5f;\n    bool _3641;\n    if (_3635)\n    {\n        _3641 = _708_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3641 = _3635;\n    }\n    bool _3647;\n    if (_3641)\n    {\n        _3647 = _2370_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3647 = _3641;\n    }\n    if (_3647)\n    {\n        int param = (int(_2370_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3659 = fa_light_texel(param);\n        float _3660 = _3659.z;\n        if (_3660 > 0.5f)\n        {\n            traced = true;\n            float _3673 = dot(_708_fa_ct_fwd.xyz, world) + _708_fa_ct_fwd.w;\n            float _3679 = ((0.00200000009499490261077880859375f * _3673) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _3685 = float4(world, 1.0f);\n            float _3690 = dot(_708_fa_ct_vpw, _3685);\n            if (_3690 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3707 = float2(dot(_708_fa_ct_vpx, _3685), dot(_708_fa_ct_vpy, _3685)) / _3690.xx;\n                float _3712 = (_3707.x * 0.5f) + 0.5f;\n                float _3716;\n                if (_708_fa_ct_a.y > 0.5f)\n                {\n                    _3716 = (_3707.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3716 = 0.5f - (_3707.y * 0.5f);\n                }\n                bool _3732 = _3712 >= 0.0f;\n                bool _3738;\n                if (_3732)\n                {\n                    _3738 = _3712 < 1.0f;\n                }\n                else\n                {\n                    _3738 = _3732;\n                }\n                bool _3744;\n                if (_3738)\n                {\n                    _3744 = _3716 >= 0.0f;\n                }\n                else\n                {\n                    _3744 = _3738;\n                }\n                bool _3750;\n                if (_3744)\n                {\n                    _3750 = _3716 < 1.0f;\n                }\n                else\n                {\n                    _3750 = _3744;\n                }\n                if (_3750)\n                {\n                    int2 _3757 = int2(_708_fa_ct_a.zw);\n                    int2 _3768 = clamp(int2(float2(_3712, _3716) * _708_fa_ct_a.zw), int2(0, 0), _3757 - int2(1, 1));\n                    float _3772;\n                    if (_3660 < 1.5f)\n                    {\n                        _3772 = 1.0f;\n                    }\n                    else\n                    {\n                        _3772 = (_3660 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3787 = fa_screen_tex.Load(int3(_3768, 0));\n                    bool _3790 = _3787.w > 0.5f;\n                    bool _3800;\n                    if (_3790)\n                    {\n                        _3800 = abs(_3673 - _3787.x) <= _3679;\n                    }\n                    else\n                    {\n                        _3800 = _3790;\n                    }\n                    if (_3800)\n                    {\n                        best = mod(floor(_3787.z / _3772), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3768 + int2(-1, -1);\n                        int2 param_2 = _3757;\n                        float param_3 = _3673;\n                        float param_4 = _3679;\n                        float param_5 = _3772;\n                        float param_6 = best;\n                        float _3826 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3826;\n                        int2 param_7 = _3768 + int2(0, -1);\n                        int2 param_8 = _3757;\n                        float param_9 = _3673;\n                        float param_10 = _3679;\n                        float param_11 = _3772;\n                        float param_12 = _3826;\n                        float _3841 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3841;\n                        int2 param_13 = _3768 + int2(1, -1);\n                        int2 param_14 = _3757;\n                        float param_15 = _3673;\n                        float param_16 = _3679;\n                        float param_17 = _3772;\n                        float param_18 = _3841;\n                        float _3856 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3856;\n                        int2 param_19 = _3768 + int2(-1, 0);\n                        int2 param_20 = _3757;\n                        float param_21 = _3673;\n                        float param_22 = _3679;\n                        float param_23 = _3772;\n                        float param_24 = _3856;\n                        float _3871 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3871;\n                        int2 param_25 = _3768 + int2(1, 0);\n                        int2 param_26 = _3757;\n                        float param_27 = _3673;\n                        float param_28 = _3679;\n                        float param_29 = _3772;\n                        float param_30 = _3871;\n                        float _3886 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3886;\n                        int2 param_31 = _3768 + int2(-1, 1);\n                        int2 param_32 = _3757;\n                        float param_33 = _3673;\n                        float param_34 = _3679;\n                        float param_35 = _3772;\n                        float param_36 = _3886;\n                        float _3901 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3901;\n                        int2 param_37 = _3768 + int2(0, 1);\n                        int2 param_38 = _3757;\n                        float param_39 = _3673;\n                        float param_40 = _3679;\n                        float param_41 = _3772;\n                        float param_42 = _3901;\n                        float _3916 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3916;\n                        int2 param_43 = _3768 + int2(1, 1);\n                        int2 param_44 = _3757;\n                        float param_45 = _3673;\n                        float param_46 = _3679;\n                        float param_47 = _3772;\n                        float param_48 = _3916;\n                        float _3931 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3931;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _3934 = !traced;\n    bool _3941;\n    if (!_3934)\n    {\n        _3941 = _708_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3941 = _3934;\n    }\n    if (_3941)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6093 = _708_fa_ct_a.x < 0.5f;\n    bool _6100;\n    if (!_6093)\n    {\n        _6100 = _2370_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6100 = _6093;\n    }\n    if (_6100)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2370_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6113 = fa_light_texel(param);\n    float _6114 = _6113.y;\n    float len = _6114;\n    if (_6114 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6126 = length(world - _708_fa_camera_pos.xyz);\n    float _6135 = 1.0f - smoothstep(0.5f * _708_fa_ct_b.x, _708_fa_ct_b.x, _6126);\n    if (_6135 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6141 = len;\n    float _6144 = min(_6141, 0.89999997615814208984375f * dist);\n    len = _6144;\n    float _6149 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6126);\n    float _6154 = _6149 + (0.5f * _6144);\n    float3 _6160 = world + (gn * _6149);\n    float _6162 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6223;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6177 = (float(k) + _6162) * 0.083333335816860198974609375f;\n        float3 _6185 = _6160 + (l * (_6177 * len));\n        float4 _6191 = float4(_6185, 1.0f);\n        float _6196 = dot(_708_fa_ct_vpw, _6191);\n        if (_6196 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6214 = float2(dot(_708_fa_ct_vpx, _6191), dot(_708_fa_ct_vpy, _6191)) / _6196.xx;\n        float _6218 = _6214.x * 0.5f;\n        float _6219 = _6218 + 0.5f;\n        if (_708_fa_ct_a.y > 0.5f)\n        {\n            _6223 = (_6214.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6223 = 0.5f - (_6214.y * 0.5f);\n        }\n        bool _6239 = _6219 < 0.0f;\n        bool _6246;\n        if (!_6239)\n        {\n            _6246 = _6219 >= 1.0f;\n        }\n        else\n        {\n            _6246 = _6239;\n        }\n        bool _6253;\n        if (!_6246)\n        {\n            _6253 = _6223 < 0.0f;\n        }\n        else\n        {\n            _6253 = _6246;\n        }\n        bool _6260;\n        if (!_6253)\n        {\n            _6260 = _6223 >= 1.0f;\n        }\n        else\n        {\n            _6260 = _6253;\n        }\n        if (_6260)\n        {\n            break;\n        }\n        float4 _6284 = fa_screen_tex.Load(int3(clamp(int2(float2(_6219, _6223) * _708_fa_ct_a.zw), int2(0, 0), int2(_708_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6284.w < 0.5f)\n        {\n            continue;\n        }\n        float _6302 = (dot(_708_fa_ct_fwd.xyz, _6185) + _708_fa_ct_fwd.w) - _6284.x;\n        if ((_6302 > _6149) && (_6302 < _6154))\n        {\n            occ = max(occ, (1.0f - (_6177 * _6177)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6219, 0.5f - _6218), min(_6223, 1.0f - _6223))));\n        }\n    }\n    return 1.0f - (occ * _6135);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _6964 = fa_baked_keep(param);\n    if (_6964 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _11236 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _11236;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6990 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _11238 = _6990.color;\n    float _11239 = _6990.attenuation;\n    float _11240 = _6990.shadow;\n    bool _6993 = _6990.type == 0;\n    if (_6993 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6990.direction;\n        float _7004 = fa_shadow_factor(param_5, param_6);\n        _11240 = _7004;\n        _11238 *= _7004;\n    }\n    else\n    {\n        bool _7015 = _6990.type != 0;\n        bool _7021;\n        if (_7015)\n        {\n            _7021 = _11239 > 0.0f;\n        }\n        else\n        {\n            _7021 = _7015;\n        }\n        if (_7021)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6990.direction;\n            float _7040 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11240 = _7040;\n            _11238 *= _7040;\n        }\n    }\n    bool _7050 = _708_fa_ct_a.x > 0.5f;\n    bool _7056;\n    if (_7050)\n    {\n        _7056 = _11239 > 0.0f;\n    }\n    else\n    {\n        _7056 = _7050;\n    }\n    if (_7056)\n    {\n        float _7063;\n        if (_6993)\n        {\n            _7063 = 1000000000.0f;\n        }\n        else\n        {\n            _7063 = _6990._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6990.direction;\n        float param_18 = _7063;\n        float _7081 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11240 *= _7081;\n        _11238 *= _7081;\n    }\n    float _7094 = _11239;\n    float _7095 = _7094 * _6964;\n    _11239 = _7095;\n    float3 _7099 = _11238;\n    float3 _7100 = _7099 * _6964;\n    _11238 = _7100;\n    LightSample _11255 = { _6990.direction, _7100, _7095, _11240, _6990._distance, _6990.type };\n    return _11255;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _7134 = v - (n * dot(v, n));\n    float3 t = _7134;\n    float _7138 = dot(_7134, _7134);\n    float l2 = _7138;\n    if (_7138 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _7148;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _7148 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _7148 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _7148;\n        l2 = dot(_7148, _7148);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _7535;\n    if ((j == 0) || (j == 7))\n    {\n        _7535 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7545;\n        if ((j == 3) || (j == 4))\n        {\n            _7545 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7545 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7535 = _7545;\n    }\n    float _7566;\n    if ((j == 1) || (j == 2))\n    {\n        _7566 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7575;\n        if ((j == 5) || (j == 6))\n        {\n            _7575 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7575 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7566 = _7575;\n    }\n    return (pc + (ex * _7535)) + (ey * _7566);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _7183 = dot(a, a);\n    float _7187 = dot(b, b);\n    if ((_7183 < 1.0000000195414813782625560981111e-24f) || (_7187 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7201 = a * rsqrt(_7183);\n    float3 _7206 = b * rsqrt(_7187);\n    float _7210 = dot(_7201, _7206);\n    float _7213 = abs(_7210);\n    float g = (((((((((((0.0416471660137176513671875f * _7213) - 0.1924748718738555908203125f) * _7213) + 0.4179156124591827392578125f) * _7213) - 0.616057217121124267578125f) * _7213) + 0.777722418308258056640625f) * _7213) - 0.999542415142059326171875f) * _7213) + 1.570791721343994140625f;\n    if (_7210 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_7210 * _7210), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_7201, _7206) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _7270 = a.z > 0.0f;\n    bool _7274 = b.z > 0.0f;\n    if (_7270 && _7274)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7270 != _7274)\n        {\n            float3 _7309 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7309.z = 0.0f;\n            if (_7270)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7309;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7309;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _7309;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7309;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _7358 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7384 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7410 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7436 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _7358;\n    float3 param_1 = _7384;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7384;\n    float3 param_7 = _7410;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7410;\n    float3 param_13 = _7436;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7436;\n    float3 param_19 = _7358;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _7604 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _7622;\n    for (int k = 0; k < (2 * _7604); k++)\n    {\n        bool _7619 = k >= _7604;\n        if (_7619)\n        {\n            _7622 = k - _7604;\n        }\n        else\n        {\n            _7622 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7604 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7668 = 2 * _7622;\n            int param_4 = _7668 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7668 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7668 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _7705 = _7619.xxxx;\n        float4 param_16 = float4(_7705.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _7705.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _7705.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _7705.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7716 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7619)\n        {\n            float2 _11508 = sum;\n            _11508.y = _11508.y + _7716;\n            sum = _11508;\n        }\n        else\n        {\n            float2 _11511 = sum;\n            _11511.x = _11511.x + _7716;\n            sum = _11511;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7740 = fa_light_base(param);\n    int param_1 = _7740;\n    int param_2 = _7740 + 1;\n    int param_3 = _7740 + 2;\n    int param_4 = _7740 + 4;\n    float4 _7762 = fa_light_texel(param_4);\n    int param_5 = _7740 + 5;\n    float4 _7767 = fa_light_texel(param_5);\n    int param_6 = _7740 + 6;\n    float4 _7772 = fa_light_texel(param_6);\n    float _7773 = _7772.w;\n    float3 _7778 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7780 = _7773 < 1.5f;\n    bool _7787;\n    if (_7780)\n    {\n        _7787 = dot(normalize(fa_light_texel(param_3).xyz), _7778) >= 0.0f;\n    }\n    else\n    {\n        _7787 = _7780;\n    }\n    if (_7787)\n    {\n        return 0.0f.xxx;\n    }\n    bool _7796 = (_7773 > 0.5f) && _7780;\n    float _7800 = _7796 ? 1.0539000034332275390625f : 1.0f;\n    float3 _7803 = _7762.xyz;\n    float _7805 = _7762.w;\n    float3 _7811 = _7767.xyz;\n    float _7813 = _7767.w;\n    float3 up = _7811 * (_7813 * _7800);\n    float _7819;\n    if (_7796)\n    {\n        _7819 = (3.1415927410125732421875f * _7805) * _7805;\n    }\n    else\n    {\n        _7819 = (4.0f * _7805) * _7813;\n    }\n    if (_7773 > 1.5f)\n    {\n        float3 _7845 = cross(_7803, -_7778);\n        float3 perp = _7845;\n        float _7849 = dot(_7845, _7845);\n        float3 _7852;\n        if (_7849 > 1.0000000133514319600180897396058e-10f)\n        {\n            _7852 = perp * rsqrt(_7849);\n        }\n        else\n        {\n            _7852 = _7811;\n        }\n        perp = _7852;\n        up = _7852 * _7813;\n    }\n    float _7873 = max(_7819, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _7883 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _7883;\n    float3 param_10 = n;\n    float3 param_11 = _7778;\n    float3 param_12 = _7883;\n    float3 param_13 = n;\n    float3 param_14 = _7803 * (_7805 * _7800);\n    float3 param_15 = _7883;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _7914 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _7914;\n    float2 param_21 = _7914 + float2(64.0f, 0.0f);\n    float4 _7924 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7773;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _7936 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7936.x) + (((f0 * _7924.x) + ((f90.xxx - f0) * _7924.y)) * _7936.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_7778, _7778)) + _7873) / _7873) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5704 = 1.0f / alpha;\n    return ((2.0f + _5704) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _5704)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _5739 = max(dot(L.nc, l), 0.0f);\n    float _5745 = max(dot(L.nc, h), 0.0f);\n    float _5754 = ((_5745 * _5745) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _5754) * _5754)) * (0.5f / max(lerp((2.0f * _5739) * L.coat_ndv, _5739 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _5739)) * _5739;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _7973;\n    if (L.sheen_on)\n    {\n        _7973 = L.sheen_scale;\n    }\n    else\n    {\n        _7973 = 1.0f;\n    }\n    float3 result = base * (L.keep * _7973);\n    float3 _7986 = normalize(l + v);\n    int param = li;\n    float3 _7997 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8006 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7986), 0.0f);\n        float param_3 = _8006;\n        float param_4 = ndv;\n        result += ((L.sheen * _7997) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _8006)) * _8006) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _7986;\n        float param_8 = max(dot(v, _7986), 0.0f);\n        result += (_7997 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5607 = tdh / at;\n    float _5611 = bdh / ab;\n    float _5623 = ((_5607 * _5607) + (_5611 * _5611)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _5623) * _5623);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _5807 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _5811 = max(_5807 * 0.25f, 1.0f);\n    float _5833 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5837 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _5833) * pow(sqrt(max(1.0f - (_5833 * _5833), 0.0f)), _5807)) * (_5807 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _5837) * pow(sqrt(max(1.0f - (_5837 * _5837), 0.0f)), _5811)) * (_5811 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5884 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _5897 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5963 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _5963) * _5963);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_5897 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5884);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _5897;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_5897 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5884, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _5884));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _4869 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _4872 = _4869.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_4872 * _4872, exp2((-9.27999973297119140625f) * ndv)) * _4872) + _4869.y)) + _4869.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _4300 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4307 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4314 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4320 = dot(bx.xyz, d);\n    float _4324 = dot(by.xyz, d);\n    float _4328 = dot(bz.xyz, d);\n    float _4334;\n    if (_4320 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4334 = (1.0f - _4300) / _4320;\n    }\n    else\n    {\n        float _4348;\n        if (_4320 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4348 = ((-1.0f) - _4300) / _4320;\n        }\n        else\n        {\n            _4348 = 1000000015047466219876688855040.0f;\n        }\n        _4334 = _4348;\n    }\n    float tx = _4334;\n    float _4365;\n    if (_4324 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4365 = (1.0f - _4307) / _4324;\n    }\n    else\n    {\n        float _4378;\n        if (_4324 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4378 = ((-1.0f) - _4307) / _4324;\n        }\n        else\n        {\n            _4378 = 1000000015047466219876688855040.0f;\n        }\n        _4365 = _4378;\n    }\n    float ty = _4365;\n    float _4394;\n    if (_4328 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4394 = (1.0f - _4314) / _4328;\n    }\n    else\n    {\n        float _4407;\n        if (_4328 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4407 = ((-1.0f) - _4314) / _4328;\n        }\n        else\n        {\n            _4407 = 1000000015047466219876688855040.0f;\n        }\n        _4394 = _4407;\n    }\n    float _4419 = tx;\n    float _4422 = (_4419 > 0.0f) ? _4419 : 1000000015047466219876688855040.0f;\n    tx = _4422;\n    float _4423 = ty;\n    float _4426 = (_4423 > 0.0f) ? _4423 : 1000000015047466219876688855040.0f;\n    ty = _4426;\n    float _4436 = min(_4422, min(_4426, (_4394 > 0.0f) ? _4394 : 1000000015047466219876688855040.0f));\n    if (_4436 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _4452 = (fa_world_pos + (d * _4436)) - posw.xyz;\n    float3 _4457;\n    if (dot(_4452, _4452) > 1.0000000133514319600180897396058e-10f)\n    {\n        _4457 = normalize(_4452);\n    }\n    else\n    {\n        _4457 = d;\n    }\n    return _4457;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _4132;\n    if (lv == 0)\n    {\n        _4132 = 0.0f;\n    }\n    else\n    {\n        _4132 = res + 2.0f;\n    }\n    float _4142;\n    if (lv == 0)\n    {\n        _4142 = 0.0f;\n    }\n    else\n    {\n        _4142 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_4132, _4142)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _4188;\n    if (res > 64.5f)\n    {\n        _4188 = 5.0f;\n    }\n    else\n    {\n        _4188 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4203 = clamp(rough, 0.0f, 1.0f) * (_4188 - 1.0f);\n    int _4210 = int(min(floor(_4203), _4188 - 2.0f));\n    float _4215 = _4203 - float(_4210);\n    float3 param = d;\n    float2 _4219 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4210;\n    float2 param_4 = _4219;\n    float3 _4229 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4215 < 0.00200000009499490261077880859375f)\n    {\n        return _4229;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4210 + 1;\n    float2 param_8 = _4219;\n    return lerp(_4229, fa_probe_level(param_5, param_6, param_7, param_8), _4215.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _4483 = (1.0f - _708_fa_rpa_tile.w) - _708_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _4487 = _4483 > 0.0005000000237487256526947021484375f;\n    bool _4494;\n    if (_4487)\n    {\n        _4494 = _708_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _4494 = _4487;\n    }\n    if (_4494)\n    {\n        float _4500 = rough * rough;\n        float _4531 = 0.60000002384185791015625f * _4500;\n        outc = lerp(lerp(_708_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_708_fa_env_horizon.xyz, _708_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _4500)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _4531, 0.0500000007450580596923828125f + _4531, d.y).xxx), ((_708_fa_env_sky.xyz + _708_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_4500 * 0.60000002384185791015625f).xxx) * _4483;\n    }\n    float4 _4595;\n    float4 _4616;\n    float4 _4630;\n    float4 _4644;\n    float4 _4658;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _708_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _4483;\n        bool _4585;\n        if (_4487)\n        {\n            _4585 = _708_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _4585 = _4487;\n        }\n        bool run = _4585;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4595 = _708_fa_rpa_tile;\n            }\n            else\n            {\n                _4595 = _708_fa_rpb_tile;\n            }\n            origin = _4595.xy;\n            res = _4595.z;\n            wgt = _4595.w;\n            run = _4595.w > 0.0f;\n            if (t == 1)\n            {\n                _4616 = _708_fa_rpa_pos;\n            }\n            else\n            {\n                _4616 = _708_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4630 = _708_fa_rpa_bx;\n            }\n            else\n            {\n                _4630 = _708_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4644 = _708_fa_rpa_by;\n            }\n            else\n            {\n                _4644 = _708_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4658 = _708_fa_rpa_bz;\n            }\n            else\n            {\n                _4658 = _708_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4616;\n                float4 param_2 = _4630;\n                float4 param_3 = _4644;\n                float4 param_4 = _4658;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _5427 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5427, _5427) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_5427), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _5455;\n            if (L.aniso >= 0.0f)\n            {\n                _5455 = L.b;\n            }\n            else\n            {\n                _5455 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_5455, v), _5455), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _5486 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5486.x) + (L.f90.xxx * _5486.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5556 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _5556.x) + _5556.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_708_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_708_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _6406 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _6410 = fa_xm_origin(param_1);\n    float2 _6416 = (uv * _6406) - 0.5f.xx;\n    float2 _6419 = frac(_6416);\n    float2 _6422 = floor(_6416);\n    float2 param_2 = _6406;\n    float2 param_3 = _6410;\n    float2 param_4 = _6422;\n    float2 param_5 = _6406;\n    float2 param_6 = _6410;\n    float2 param_7 = _6422 + float2(1.0f, 0.0f);\n    float2 param_8 = _6406;\n    float2 param_9 = _6410;\n    float2 param_10 = _6422 + float2(0.0f, 1.0f);\n    float2 param_11 = _6406;\n    float2 param_12 = _6410;\n    float2 param_13 = _6422 + 1.0f.xx;\n    float3 _6464 = _6419.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6464), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6464), _6419.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _6483 = max(_708_fa_tr_b.w - 1.0f, 0.0f);\n    float _6487 = clamp(lod, 0.0f, _6483);\n    int _6491 = int(floor(_6487));\n    int param = _6491;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _6501 = float(_6491);\n    float _6502 = _6487 - _6501;\n    bool _6504 = _6502 > 0.001000000047497451305389404296875f;\n    bool _6511;\n    if (_6504)\n    {\n        _6511 = _6501 < _6483;\n    }\n    else\n    {\n        _6511 = _6504;\n    }\n    if (_6511)\n    {\n        int param_2 = _6491 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _6502.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6537 = fa_env_brdf(param, param_1);\n    float3 _6561 = ((1.0f.xxx - clamp((f0 * _6537.x) + (f90.xxx * _6537.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _6561;\n    float _6567 = max(s.thickness, 0.0f);\n    bool _6572 = _6567 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _6572)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _6567);\n    }\n    bool _6597 = _708_fa_tr_a.w > 1.5f;\n    bool _6603;\n    if (_6597)\n    {\n        _6603 = _708_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _6603 = _6597;\n    }\n    bool _6610;\n    if (!_6603)\n    {\n        _6610 = _708_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _6610 = _6603;\n    }\n    if (_6610)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _6625 = float4(fa_world_pos, 1.0f);\n    float _6630 = dot(_708_fa_ct_vpw, _6625);\n    float2 uv0 = 0.5f.xx;\n    if (_6630 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _6648 = float2(dot(_708_fa_ct_vpx, _6625), dot(_708_fa_ct_vpy, _6625)) / _6630.xx;\n        float _6656;\n        if (_708_fa_ct_a.y > 0.5f)\n        {\n            _6656 = (_6648.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6656 = 0.5f - (_6648.y * 0.5f);\n        }\n        uv0 = float2((_6648.x * 0.5f) + 0.5f, _6656);\n    }\n    if (_708_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _6677 = fa_xm_size(param_2);\n        float2 _6685 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _6677);\n        if (fa_screen_tex.Load(int3(int2(_6685), 0)).w > 0.5f)\n        {\n            int _6705 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6728 = abs(dx) > _6705;\n                    bool _6736;\n                    if (!_6728)\n                    {\n                        _6736 = abs(dy) > _6705;\n                    }\n                    else\n                    {\n                        _6736 = _6728;\n                    }\n                    if (_6736)\n                    {\n                        continue;\n                    }\n                    float4 _6757 = fa_screen_tex.Load(int3(int2(clamp(_6685 + float2(float(dx), float(dy)), 0.0f.xx, _6677 - 1.0f.xx)), 0));\n                    if (_6757.w > 0.5f)\n                    {\n                        acc += _6757.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _6561 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_6572)\n    {\n        float4 _6805 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _6567), 1.0f);\n        float _6810 = dot(_708_fa_ct_vpw, _6805);\n        uv = 0.5f.xx;\n        if (_6810 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _6827 = float2(dot(_708_fa_ct_vpx, _6805), dot(_708_fa_ct_vpy, _6805)) / _6810.xx;\n            float _6835;\n            if (_708_fa_ct_a.y > 0.5f)\n            {\n                _6835 = (_6827.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _6835 = 0.5f - (_6827.y * 0.5f);\n            }\n            uv = float2((_6827.x * 0.5f) + 0.5f, _6835);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_708_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2370_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3329 = int(_2370_fa_shadow_cfg.x + 0.5f);\n    float _3339 = dot(world - _2370_fa_shadow_eye.xyz, _2370_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3344 = _3329 > 0;\n    bool _3353;\n    if (_3344)\n    {\n        int param = _3329 - 1;\n        _3353 = _3339 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3353 = _3344;\n    }\n    if (_3353)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3359 = _3329 > 1;\n        bool _3366;\n        if (_3359)\n        {\n            _3366 = _3339 > _2370_fa_shadow_split.x;\n        }\n        else\n        {\n            _3366 = _3359;\n        }\n        if (_3366)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3372 = _3329 > 2;\n        bool _3379;\n        if (_3372)\n        {\n            _3379 = _3339 > _2370_fa_shadow_split.y;\n        }\n        else\n        {\n            _3379 = _3372;\n        }\n        if (_3379)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3385 = _3329 > 3;\n        bool _3392;\n        if (_3385)\n        {\n            _3392 = _3339 > _2370_fa_shadow_split.z;\n        }\n        else\n        {\n            _3392 = _3385;\n        }\n        if (_3392)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8143 = int2(frag) & int2(3, 3);\n    int _8146 = _8143.x;\n    int _8149 = _8143.y;\n    int _8150 = _8149 & 1;\n    int _8163 = _8149 >> 1;\n    return (float((4 * ((2 * ((_8146 & 1) ^ _8150)) + _8150)) + ((2 * ((_8146 >> 1) ^ _8163)) + _8163)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8186 = _708_fa_retro.z > 0.5f;\n    if (_8186)\n    {\n        float3 param = c;\n        float3 _8191 = fa_linear_to_srgb(param);\n        c = _8191;\n    }\n    float _8196 = exp2(_708_fa_retro.x) - 1.0f;\n    float _8201;\n    if (_708_fa_retro.y > 0.5f)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _8201 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8201 = 0.5f;\n    }\n    c = floor((c * _8196) + _8201.xxx) / _8196.xxx;\n    if (_8186)\n    {\n        float3 param_2 = c;\n        float3 _8227 = fa_srgb_to_linear(param_2);\n        c = _8227;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _10759 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10759 = -_10759;\n    }\n    float2 param = fa_uv;\n    float2 _10026 = fa_retro_uv(param);\n    float3 _10036 = normalize(_708_fa_camera_pos.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _10772 = { fa_world_pos, _10759, fa_world_tangent, _10026, fa_vertex_color, _10036, gl_FrontFacing };\n    SurfaceInput param_2 = _10772;\n    Surface _10044 = fa_standard_surface(param_2);\n    float3 _10790 = _10044.albedo;\n    float _10791 = _10044.alpha;\n    float3 _10792 = _10044.normal;\n    float _10793 = _10044.metallic;\n    float _10794 = _10044.roughness;\n    float _10795 = _10044.occlusion;\n    float3 _10796 = _10044.emission;\n    float _10797 = _10044.clearcoat;\n    float _10798 = _10044.clearcoat_roughness;\n    float3 _10799 = _10044.sheen_color;\n    float _10800 = _10044.sheen_roughness;\n    float _10801 = _10044.anisotropy;\n    float _10802 = _10044.anisotropy_rotation;\n    float _10803 = _10044.specular;\n    float _10804 = _10044.ior;\n    float3 _10805 = _10044.specular_color;\n    float _10806 = _10044.transmission;\n    float _10807 = _10044.thickness;\n    float3 _10808 = _10044.attenuation_color;\n    float _10809 = _10044.attenuation_distance;\n    float _10810 = _10044.hair;\n    float _10811 = _10044.hair_shift;\n    float _10812 = _10044.hair_secondary_shift;\n    float3 _10813 = _10044.hair_secondary_color;\n    float _10814 = _10044.hair_wrap;\n    float2 _10815 = _10044.hair_flow;\n    SurfaceInput _10780 = { fa_world_pos, _10759, fa_world_tangent, _10026, fa_vertex_color, _10036, gl_FrontFacing };\n    SurfaceInput param_3 = _10780;\n    Surface param_4 = _10044;\n    surface(param_3, param_4);\n    _10790 = param_4.albedo;\n    _10791 = param_4.alpha;\n    _10792 = param_4.normal;\n    _10793 = param_4.metallic;\n    _10794 = param_4.roughness;\n    _10795 = param_4.occlusion;\n    _10796 = param_4.emission;\n    _10797 = param_4.clearcoat;\n    _10798 = param_4.clearcoat_roughness;\n    _10799 = param_4.sheen_color;\n    _10800 = param_4.sheen_roughness;\n    _10801 = param_4.anisotropy;\n    _10802 = param_4.anisotropy_rotation;\n    _10803 = param_4.specular;\n    _10804 = param_4.ior;\n    _10805 = param_4.specular_color;\n    _10806 = param_4.transmission;\n    _10807 = param_4.thickness;\n    _10808 = param_4.attenuation_color;\n    _10809 = param_4.attenuation_distance;\n    _10810 = param_4.hair;\n    _10811 = param_4.hair_shift;\n    _10812 = param_4.hair_secondary_shift;\n    _10813 = param_4.hair_secondary_color;\n    _10814 = param_4.hair_wrap;\n    _10815 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _10759;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10790 = param_7;\n    _10792 = param_8;\n    if (_708_fa_emissive.w < 0.5f)\n    {\n        Surface _10921 = { _10790, _10791, _10792, _10793, _10794, _10795, _10796, _10797, _10798, _10799, _10800, _10801, _10802, _10803, _10804, _10805, _10806, _10807, _10808, _10809, _10810, _10811, _10812, _10813, _10814, _10815 };\n        Surface param_9 = _10921;\n        float3 param_10 = _10759;\n        fa_apply_weather(param_9, param_10);\n        _10790 = param_9.albedo;\n        _10791 = param_9.alpha;\n        _10792 = param_9.normal;\n        _10793 = param_9.metallic;\n        _10794 = param_9.roughness;\n        _10795 = param_9.occlusion;\n        _10796 = param_9.emission;\n        _10797 = param_9.clearcoat;\n        _10798 = param_9.clearcoat_roughness;\n        _10799 = param_9.sheen_color;\n        _10800 = param_9.sheen_roughness;\n        _10801 = param_9.anisotropy;\n        _10802 = param_9.anisotropy_rotation;\n        _10803 = param_9.specular;\n        _10804 = param_9.ior;\n        _10805 = param_9.specular_color;\n        _10806 = param_9.transmission;\n        _10807 = param_9.thickness;\n        _10808 = param_9.attenuation_color;\n        _10809 = param_9.attenuation_distance;\n        _10810 = param_9.hair;\n        _10811 = param_9.hair_shift;\n        _10812 = param_9.hair_secondary_shift;\n        _10813 = param_9.hair_secondary_color;\n        _10814 = param_9.hair_wrap;\n        _10815 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_708_fa_emissive.w > 0.5f)\n    {\n        result = _10790;\n    }\n    else\n    {\n        float3 _10096 = normalize(_10792);\n        float _10103 = clamp(_10793, 0.0f, 1.0f);\n        float _10107 = clamp(_10794, 0.0500000007450580596923828125f, 1.0f);\n        float _10111 = _10107 * _10107;\n        float _10115 = _10111 * _10111;\n        float _10120 = max(dot(_10096, _10036), 9.9999997473787516355514526367188e-05f);\n        float _10126 = 1.0f - _10103;\n        float _10127 = clamp(_10806, 0.0f, 1.0f) * _10126;\n        float3 _10136 = (_10790 * _10126) * (1.0f - _10127);\n        float3 _10143 = lerp(0.039999999105930328369140625f.xxx, _10790, _10103.xxx);\n        float3 f0 = _10143;\n        SurfaceInput _10788 = { fa_world_pos, _10759, fa_world_tangent, _10026, fa_vertex_color, _10036, gl_FrontFacing };\n        SurfaceInput param_11 = _10788;\n        Surface _10974 = { _10790, _10791, _10792, _10793, _10794, _10795, _10796, _10797, _10798, _10799, _10800, _10801, _10802, _10803, _10804, _10805, _10806, _10807, _10808, _10809, _10810, _10811, _10812, _10813, _10814, _10815 };\n        Surface param_12 = _10974;\n        float3 param_13 = _10096;\n        float3 param_14 = _10036;\n        float param_15 = _10103;\n        float param_16 = _10107;\n        float3 param_17 = _10143;\n        FaLayers _10159 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _10096;\n        float3 lit = (fa_indirect_diffuse(param_18) * _10136) * _10795;\n        if (_10159.on)\n        {\n            lit *= _10159.base_scale;\n        }\n        int _10181 = fa_cl_ndir + fa_cl_local;\n        float _10246;\n        for (int ln = 0; ln < _10181; ln++)\n        {\n            int param_19 = ln;\n            int _10194 = fa_cl_light(param_19);\n            int param_20 = _10194;\n            if (fa_baked_keep(param_20) <= 0.0f)\n            {\n                continue;\n            }\n            int param_21 = _10194;\n            float3 param_22 = fa_world_pos;\n            float3 param_23 = _10759;\n            LightSample _10210 = fa_light_shadowed(param_21, param_22, param_23);\n            float _10218 = max(dot(_10096, _10210.direction), 0.0f);\n            float _10224 = _10210.attenuation * _10210.shadow;\n            float3 _10229 = normalize(_10210.direction + _10036);\n            float _10234 = max(dot(_10096, _10229), 0.0f);\n            float _10239 = max(dot(_10036, _10229), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_10159.on)\n                {\n                    _10246 = _10159.f90;\n                }\n                else\n                {\n                    _10246 = 1.0f;\n                }\n                int param_24 = _10194;\n                float3 param_25 = fa_world_pos;\n                float3 param_26 = _10096;\n                float3 param_27 = _10036;\n                float3 param_28 = _10136;\n                float3 param_29 = f0;\n                float param_30 = _10246;\n                float param_31 = _10107;\n                float param_32 = _10120;\n                float param_33 = _10224;\n                float3 area = fa_area_shade(param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31, param_32, param_33);\n                if (_10159.on)\n                {\n                    FaLayers param_34 = _10159;\n                    float3 param_35 = area;\n                    int param_36 = _10194;\n                    float3 param_37 = _10096;\n                    float3 param_38 = _10036;\n                    float3 param_39 = _10210.direction;\n                    float param_40 = _10120;\n                    float param_41 = _10224;\n                    area = fa_area_layers(param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10159.on)\n                {\n                    FaLayers param_42 = _10159;\n                    float3 param_43 = _10136;\n                    float3 param_44 = f0;\n                    float3 param_45 = _10096;\n                    float3 param_46 = _10036;\n                    float3 param_47 = _10210.direction;\n                    float3 param_48 = _10229;\n                    float param_49 = _10218;\n                    float param_50 = _10120;\n                    float param_51 = _10234;\n                    float param_52 = _10239;\n                    float param_53 = _10111;\n                    float param_54 = _10115;\n                    int param_55 = _10194;\n                    lit += (fa_layers_light(param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54) * ((fa_light_rgb(param_55) * fa_light_tint) * _10224));\n                }\n                else\n                {\n                    float _10348 = ((_10234 * _10234) * (_10115 - 1.0f)) + 1.0f;\n                    int param_56 = _10194;\n                    lit += (((_10136 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _10239, 5.0f))) * (((_10115 / ((3.1415927410125732421875f * _10348) * _10348)) * (0.5f / max(lerp((2.0f * _10218) * _10120, _10218 + _10120, _10111), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _10218))) * (fa_light_rgb(param_56) * fa_light_tint)) * (_10218 * _10224));\n                }\n            }\n        }\n        FaLayers param_57 = _10159;\n        float3 param_58 = _10096;\n        float3 param_59 = _10036;\n        float3 param_60 = f0;\n        float param_61 = _10107;\n        float param_62 = _10795;\n        lit += fa_layers_ibl(param_57, param_58, param_59, param_60, param_61, param_62);\n        if (_10127 > 0.0f)\n        {\n            float _10427;\n            if (_10159.on)\n            {\n                _10427 = _10159.f90;\n            }\n            else\n            {\n                _10427 = 1.0f;\n            }\n            float _10435;\n            if (_10159.on)\n            {\n                _10435 = _10159.base_scale;\n            }\n            else\n            {\n                _10435 = 1.0f;\n            }\n            Surface _11001 = { _10790, _10791, _10792, _10793, _10794, _10795, _10796, _10797, _10798, _10799, _10800, _10801, _10802, _10803, _10804, _10805, _10806, _10807, _10808, _10809, _10810, _10811, _10812, _10813, _10814, _10815 };\n            Surface param_63 = _11001;\n            float3 param_64 = _10096;\n            float3 param_65 = _10036;\n            float param_66 = _10107;\n            float3 param_67 = f0;\n            float param_68 = _10427;\n            float param_69 = _10435;\n            float param_70 = _10127;\n            float param_71 = fa_tr_blend;\n            float3 _10459 = fa_transmitted(param_63, param_64, param_65, param_66, param_67, param_68, param_69, param_70, param_71);\n            fa_tr_blend = param_71;\n            lit += _10459;\n        }\n        result = lit;\n    }\n    float3 _10466 = result;\n    float3 _10467 = _10466 + _10796;\n    result = _10467;\n    float3 param_72 = _10467;\n    float3 param_73 = fa_world_pos;\n    result = fa_shadow_debug(param_72, param_73);\n    bool _10476 = _708_fa_fog.w > 0.0f;\n    bool _10483;\n    if (!_10476)\n    {\n        _10483 = _708_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _10483 = _10476;\n    }\n    if (_10483)\n    {\n        float3 _10492 = fa_world_pos - _708_fa_camera_pos.xyz;\n        float _10498 = dot(_10492, _708_fa_fog_c.xyz);\n        bool _10502 = _708_fa_fog_c.w > 0.5f;\n        float _10503;\n        if (_10502)\n        {\n            _10503 = _10498;\n        }\n        else\n        {\n            _10503 = length(_10492);\n        }\n        float _10515 = _10503 - _708_fa_fog_b.x;\n        if (_10515 > 0.0f)\n        {\n            float _10524 = _708_fa_fog.w * _10515;\n            float tau = _10524 * _10524;\n            if (_708_fa_fog_b.y > 0.0f)\n            {\n                float _10540;\n                if (_10502)\n                {\n                    _10540 = fa_world_pos.y - (_708_fa_fog_c.y * _10498);\n                }\n                else\n                {\n                    _10540 = _708_fa_camera_pos.y;\n                }\n                float _10561 = lerp(_10540, fa_world_pos.y, clamp(_708_fa_fog_b.x / _10503, 0.0f, 1.0f));\n                float _10565 = fa_world_pos.y - _10561;\n                float _10570 = _10561 - _708_fa_fog_b.z;\n                float _10575 = fa_world_pos.y - _708_fa_fog_b.z;\n                bool _10578 = _10570 <= 0.0f;\n                bool _10579 = !_10578;\n                bool _10585;\n                if (_10579)\n                {\n                    _10585 = _708_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10585 = _10578;\n                }\n                float _10586;\n                if (_10585)\n                {\n                    _10586 = _708_fa_fog_b.y;\n                }\n                else\n                {\n                    _10586 = _708_fa_fog_b.y * exp(-min(_708_fa_fog_b.w * _10570, 80.0f));\n                }\n                bool _10613;\n                if (_10579)\n                {\n                    _10613 = _708_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10613 = _10578;\n                }\n                float _10614;\n                if (_10613)\n                {\n                    _10614 = _708_fa_fog_b.y * _10570;\n                }\n                else\n                {\n                    _10614 = (_708_fa_fog_b.y * (1.0f - exp(-min(_708_fa_fog_b.w * _10570, 80.0f)))) / _708_fa_fog_b.w;\n                }\n                bool _10639 = _10575 <= 0.0f;\n                bool _10646;\n                if (!_10639)\n                {\n                    _10646 = _708_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10646 = _10639;\n                }\n                float _10647;\n                if (_10646)\n                {\n                    _10647 = _708_fa_fog_b.y * _10575;\n                }\n                else\n                {\n                    _10647 = (_708_fa_fog_b.y * (1.0f - exp(-min(_708_fa_fog_b.w * _10575, 80.0f)))) / _708_fa_fog_b.w;\n                }\n                float _10674;\n                if (abs(_10565) < 0.001000000047497451305389404296875f)\n                {\n                    _10674 = _10586;\n                }\n                else\n                {\n                    _10674 = (_10647 - _10614) / _10565;\n                }\n                tau += (_10515 * max(_10674, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_708_fa_retro.w > 0.5f)\n            {\n                f = clamp((_10503 - _708_fa_retro_b.x) / max(_708_fa_retro_b.y - _708_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _708_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _10727 = 1.0f - fa_tr_blend;\n        result /= _10727.xxx;\n        _10791 *= _10727;\n    }\n    if (_708_fa_retro.x > 0.0f)\n    {\n        float3 param_74 = result;\n        float3 _10744 = fa_retro_depth(param_74);\n        result = _10744;\n    }\n    fa_frag_color = float4(result, _10791);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_62",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_182",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_708",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2370",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 6
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 0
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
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
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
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
      }
    },
    "mesh_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _87_fa_view_proj : packoffset(c0);\n    row_major float4x4 _87_fa_light_vp : packoffset(c4);\n    float4 _87_fa_uv_scale : packoffset(c8);\n    float4 _87_fa_time : packoffset(c9);\n    float4 _87_fa_lm_so : packoffset(c10);\n    float4 _87_fa_retro : packoffset(c11);\n    float4 _87_fa_weather : packoffset(c12);\n    float4 _87_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _205_lift : packoffset(c0);\n    float _205_fa_pad0 : packoffset(c0.y);\n    float _205_fa_pad1 : packoffset(c0.z);\n    float _205_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _351_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _167 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_167 >> 16) & 255), float((_167 >> 8) & 255), float(_167 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _354 = int(_351_fa_skin_info.y);\n    if (_354 < 0)\n    {\n        return;\n    }\n    int param = _354;\n    float4 _363 = fa_pal_texel(param);\n    int _369 = min(int(_363.x), 64);\n    int _373 = int(_363.y);\n    int _378 = max(int(_363.z), 1);\n    int _382 = int(_363.w);\n    int _385 = _382 & 1;\n    int _386 = 1 + _385;\n    int _390 = _386 + ((_382 >> 1) & 1);\n    if (gl_VertexIndex >= _373)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _430;\n    for (int i = 0; i < _369; i++)\n    {\n        int param_1 = (_354 + 1) + (i >> 1);\n        float4 _425 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _430 = _425.xy;\n        }\n        else\n        {\n            _430 = _425.zw;\n        }\n        int _448 = ((int(_430.x) * _373) + gl_VertexIndex) * _390;\n        int param_2 = _448;\n        int param_3 = _378;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _430.y);\n        if (shading)\n        {\n            if (_385 != 0)\n            {\n                int param_4 = _448 + 1;\n                int param_5 = _378;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _430.y);\n            }\n            if ((_382 & 2) != 0)\n            {\n                int param_6 = _448 + _386;\n                int param_7 = _378;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _430.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _507 = tangent;\n    float3 _509 = _507.xyz + dt;\n    tangent.x = _509.x;\n    tangent.y = _509.y;\n    tangent.z = _509.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _693 = { mul(float4(position, 1.0f), model).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _87_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _693;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _205_lift);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _95 = _87_fa_retro.x > 0.0f;\n    bool _102;\n    if (_95)\n    {\n        _102 = p.w > 0.0f;\n    }\n    else\n    {\n        _102 = _95;\n    }\n    if (_102)\n    {\n        float2 _116 = float2(_87_fa_retro.x * _87_fa_retro.y, _87_fa_retro.x) * 0.5f;\n        float4 _117 = p;\n        float _120 = p.w;\n        float _131 = p.w;\n        float2 _132 = (floor(((_117.xy / _120.xx) * _116) + 0.5f.xx) / _116) * _131;\n        p.x = _132.x;\n        p.y = _132.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _144;\n    if (_87_fa_retro.z > 0.5f)\n    {\n        _144 = uv * p.w;\n    }\n    else\n    {\n        _144 = uv;\n    }\n    return _144;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _541 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _697 = _541.uv;\n    VertexData param_6 = _541;\n    vertex(param_6);\n    _697 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(float4(param_6.world_pos, 1.0f), _87_fa_view_proj);\n    float4 _574 = fa_retro_snap(param_7);\n    float2 param_8 = _697;\n    float4 param_9 = _574;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _574;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_87",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_205",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_351",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_708",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2370",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 6
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 0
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
          },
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
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 15,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _74_fa_view_proj : packoffset(c0);\n    row_major float4x4 _74_fa_light_vp : packoffset(c4);\n    float4 _74_fa_uv_scale : packoffset(c8);\n    float4 _74_fa_time : packoffset(c9);\n    float4 _74_fa_lm_so : packoffset(c10);\n    float4 _74_fa_retro : packoffset(c11);\n    float4 _74_fa_weather : packoffset(c12);\n    float4 _74_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _192_lift : packoffset(c0);\n    float _192_fa_pad0 : packoffset(c0.y);\n    float _192_fa_pad1 : packoffset(c0.z);\n    float _192_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _332_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _154 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_154 >> 16) & 255), float((_154 >> 8) & 255), float(_154 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_332_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _361 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _361;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _361 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _361 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _228 = cross(model[1].xyz, model[2].xyz);\n    float _232 = (dot(model[0].xyz, _228) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _604 = { mul(float4(position, 1.0f), model).xyz, (((_228 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _232, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _232), texcoord0 * _74_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _604;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _192_lift);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _82 = _74_fa_retro.x > 0.0f;\n    bool _89;\n    if (_82)\n    {\n        _89 = p.w > 0.0f;\n    }\n    else\n    {\n        _89 = _82;\n    }\n    if (_89)\n    {\n        float2 _103 = float2(_74_fa_retro.x * _74_fa_retro.y, _74_fa_retro.x) * 0.5f;\n        float4 _104 = p;\n        float _107 = p.w;\n        float _118 = p.w;\n        float2 _119 = (floor(((_104.xy / _107.xx) * _103) + 0.5f.xx) / _103) * _118;\n        p.x = _119.x;\n        p.y = _119.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _131;\n    if (_74_fa_retro.z > 0.5f)\n    {\n        _131 = uv * p.w;\n    }\n    else\n    {\n        _131 = uv;\n    }\n    return _131;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _455 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _608 = _455.uv;\n    VertexData param_6 = _455;\n    vertex(param_6);\n    _608 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(float4(param_6.world_pos, 1.0f), _74_fa_view_proj);\n    float4 _488 = fa_retro_snap(param_7);\n    float2 param_8 = _608;\n    float4 param_9 = _488;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _488;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _569 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_569, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_74",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_192",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_332",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_708",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2370",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 6
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 0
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
              "hlsl_register_t_n": 1
            }
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
          },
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
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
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
    "mesh_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _93_fa_view_proj : packoffset(c0);\n    row_major float4x4 _93_fa_light_vp : packoffset(c4);\n    float4 _93_fa_uv_scale : packoffset(c8);\n    float4 _93_fa_time : packoffset(c9);\n    float4 _93_fa_lm_so : packoffset(c10);\n    float4 _93_fa_retro : packoffset(c11);\n    float4 _93_fa_weather : packoffset(c12);\n    float4 _93_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _211_lift : packoffset(c0);\n    float _211_fa_pad0 : packoffset(c0.y);\n    float _211_fa_pad1 : packoffset(c0.z);\n    float _211_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _351_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _173 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_173 >> 16) & 255), float((_173 >> 8) & 255), float(_173 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _479 = int(_351_fa_skin_info.y);\n    if (_479 < 0)\n    {\n        return;\n    }\n    int param = _479;\n    float4 _488 = fa_pal_texel(param);\n    int _494 = min(int(_488.x), 64);\n    int _498 = int(_488.y);\n    int _503 = max(int(_488.z), 1);\n    int _507 = int(_488.w);\n    int _510 = _507 & 1;\n    int _511 = 1 + _510;\n    int _515 = _511 + ((_507 >> 1) & 1);\n    if (gl_VertexIndex >= _498)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _555;\n    for (int i = 0; i < _494; i++)\n    {\n        int param_1 = (_479 + 1) + (i >> 1);\n        float4 _550 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _555 = _550.xy;\n        }\n        else\n        {\n            _555 = _550.zw;\n        }\n        int _573 = ((int(_555.x) * _498) + gl_VertexIndex) * _515;\n        int param_2 = _573;\n        int param_3 = _503;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _555.y);\n        if (shading)\n        {\n            if (_510 != 0)\n            {\n                int param_4 = _573 + 1;\n                int param_5 = _503;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _555.y);\n            }\n            if ((_507 & 2) != 0)\n            {\n                int param_6 = _573 + _511;\n                int param_7 = _503;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _555.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _632 = tangent;\n    float3 _634 = _632.xyz + dt;\n    tangent.x = _634.x;\n    tangent.y = _634.y;\n    tangent.z = _634.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_351_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _380 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _380;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _380 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _380 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _247 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _247) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _830 = { mul(float4(position, 1.0f), model).xyz, (((_247 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * _93_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _830;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _211_lift);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _101 = _93_fa_retro.x > 0.0f;\n    bool _108;\n    if (_101)\n    {\n        _108 = p.w > 0.0f;\n    }\n    else\n    {\n        _108 = _101;\n    }\n    if (_108)\n    {\n        float2 _122 = float2(_93_fa_retro.x * _93_fa_retro.y, _93_fa_retro.x) * 0.5f;\n        float4 _123 = p;\n        float _126 = p.w;\n        float _137 = p.w;\n        float2 _138 = (floor(((_123.xy / _126.xx) * _122) + 0.5f.xx) / _122) * _137;\n        p.x = _138.x;\n        p.y = _138.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _150;\n    if (_93_fa_retro.z > 0.5f)\n    {\n        _150 = uv * p.w;\n    }\n    else\n    {\n        _150 = uv;\n    }\n    return _150;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _666 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _834 = _666.uv;\n    VertexData param_6 = _666;\n    vertex(param_6);\n    _834 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(float4(param_6.world_pos, 1.0f), _93_fa_view_proj);\n    float4 _699 = fa_retro_snap(param_7);\n    float2 param_8 = _834;\n    float4 param_9 = _699;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _699;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _800 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_800, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_93",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_211",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_351",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_708",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2370",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 6
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 0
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
          },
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
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 15,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _80_fa_view_proj : packoffset(c0);\n    row_major float4x4 _80_fa_light_vp : packoffset(c4);\n    float4 _80_fa_uv_scale : packoffset(c8);\n    float4 _80_fa_time : packoffset(c9);\n    float4 _80_fa_lm_so : packoffset(c10);\n    float4 _80_fa_retro : packoffset(c11);\n    float4 _80_fa_weather : packoffset(c12);\n    float4 _80_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _204_lift : packoffset(c0);\n    float _204_fa_pad0 : packoffset(c0.y);\n    float _204_fa_pad1 : packoffset(c0.z);\n    float _204_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _371_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _371_fa_vel_prev_vp : packoffset(c4);\n    float4 _371_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _161 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_161 >> 16) & 255), float((_161 >> 8) & 255), float(_161 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _80_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _240 = cross(model[1].xyz, model[2].xyz);\n    float _244 = (dot(model[0].xyz, _240) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _635 = { mul(float4(position, 1.0f), model).xyz, (((_240 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _244, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _244), texcoord0 * _80_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _635;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _204_lift);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _88 = _80_fa_retro.x > 0.0f;\n    bool _95;\n    if (_88)\n    {\n        _95 = p.w > 0.0f;\n    }\n    else\n    {\n        _95 = _88;\n    }\n    if (_95)\n    {\n        float2 _109 = float2(_80_fa_retro.x * _80_fa_retro.y, _80_fa_retro.x) * 0.5f;\n        float4 _110 = p;\n        float _113 = p.w;\n        float _124 = p.w;\n        float2 _125 = (floor(((_110.xy / _113.xx) * _109) + 0.5f.xx) / _109) * _124;\n        p.x = _125.x;\n        p.y = _125.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _137;\n    if (_80_fa_retro.z > 0.5f)\n    {\n        _137 = uv * p.w;\n    }\n    else\n    {\n        _137 = uv;\n    }\n    return _137;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _375;\n    if (has_prev)\n    {\n        _375 = _371_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _375 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _390 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _639 = _390.uv;\n    VertexData param_6 = _390;\n    vertex(param_6);\n    _639 = param_6.uv;\n    float4 _405 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(_405, _80_fa_view_proj);\n    float4 _426 = fa_retro_snap(param_7);\n    float2 param_8 = _639;\n    float4 param_9 = _426;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(_405, _80_fa_light_vp).z;\n    fa_pre_r0 = float3(_80_fa_light_vp[0].x, _80_fa_light_vp[1].x, _80_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_80_fa_light_vp[0].y, _80_fa_light_vp[1].y, _80_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_80_fa_light_vp[0].z, _80_fa_light_vp[1].z, _80_fa_light_vp[2].z);\n    gl_Position = _426;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_375)\n    {\n        fa_vtime.x = _371_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_405, _371_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _371_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _221_fa_camera_pos : packoffset(c0);\n    float4 _221_fa_ambient : packoffset(c1);\n    float4 _221_fa_base_color : packoffset(c2);\n    float4 _221_fa_emissive : packoffset(c3);\n    float4 _221_fa_model_emissive : packoffset(c4);\n    float4 _221_fa_pbr : packoffset(c5);\n    float4 _221_fa_maps : packoffset(c6);\n    float4 _221_fa_fog : packoffset(c7);\n    float4 _221_fa_fog_b : packoffset(c8);\n    float4 _221_fa_fog_c : packoffset(c9);\n    float4 _221_fa_counts : packoffset(c10);\n    float4 _221_fa_env_sky : packoffset(c11);\n    float4 _221_fa_env_horizon : packoffset(c12);\n    float4 _221_fa_time : packoffset(c13);\n    float4 _221_fa_cl_vpx : packoffset(c14);\n    float4 _221_fa_cl_vpy : packoffset(c15);\n    float4 _221_fa_cl_vpw : packoffset(c16);\n    float4 _221_fa_cl_fwd : packoffset(c17);\n    float4 _221_fa_cl_grid : packoffset(c18);\n    float4 _221_fa_cl_info : packoffset(c19);\n    float4 _221_fa_layers_a : packoffset(c20);\n    float4 _221_fa_layers_b : packoffset(c21);\n    float4 _221_fa_layers_c : packoffset(c22);\n    float4 _221_fa_layers_d : packoffset(c23);\n    float4 _221_fa_ct_a : packoffset(c24);\n    float4 _221_fa_ct_b : packoffset(c25);\n    float4 _221_fa_ct_vpx : packoffset(c26);\n    float4 _221_fa_ct_vpy : packoffset(c27);\n    float4 _221_fa_ct_vpw : packoffset(c28);\n    float4 _221_fa_ct_fwd : packoffset(c29);\n    float4 _221_fa_tr_a : packoffset(c30);\n    float4 _221_fa_tr_b : packoffset(c31);\n    float4 _221_fa_probe_sh[9] : packoffset(c32);\n    float4 _221_fa_atlas : packoffset(c41);\n    float4 _221_fa_rpa_tile : packoffset(c42);\n    float4 _221_fa_rpa_pos : packoffset(c43);\n    float4 _221_fa_rpa_bx : packoffset(c44);\n    float4 _221_fa_rpa_by : packoffset(c45);\n    float4 _221_fa_rpa_bz : packoffset(c46);\n    float4 _221_fa_rpb_tile : packoffset(c47);\n    float4 _221_fa_rpb_pos : packoffset(c48);\n    float4 _221_fa_rpb_bx : packoffset(c49);\n    float4 _221_fa_rpb_by : packoffset(c50);\n    float4 _221_fa_rpb_bz : packoffset(c51);\n    float4 _221_fa_gi : packoffset(c52);\n    float4 _221_fa_gi_px : packoffset(c53);\n    float4 _221_fa_retro : packoffset(c54);\n    float4 _221_fa_retro_b : packoffset(c55);\n    float4 _221_fa_layers_e : packoffset(c56);\n    float4 _221_fa_layers_f : packoffset(c57);\n    float4 _221_fa_weather : packoffset(c58);\n    float4 _221_fa_weather2 : packoffset(c59);\n    float4 _221_fa_weather3 : packoffset(c60);\n    float4 _221_fa_weather4 : packoffset(c61);\n};\n\nTexture2D<float4> height : register(t5);\nSamplerState height_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _227;\n    if (_221_fa_retro_b.z > 0.5f)\n    {\n        _227 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _227 = uv;\n    }\n    return _227;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _205 = fa_linear_to_srgb(param);\n        c = _205;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _213 = fa_srgb_to_linear(param_1);\n            c = _213;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    float3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    float3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    float3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _221_fa_env_horizon.w);\n    float param = _221_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _273 = fa_tex_fix(param_2, param_3);\n    float4 _967 = base_t;\n    _967.x = _273.x;\n    _967.y = _273.y;\n    _967.z = _273.z;\n    base_t = _967;\n    float4 _289 = (_967 * _221_fa_base_color) * i.vertex_color;\n    float3 _910 = i.world_normal;\n    float2 _933 = 0.0f.xx;\n    if (_221_fa_maps.z > 0.5f)\n    {\n        float param_4 = _221_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _221_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _327 = fa_tex_fix(param_6, param_7);\n        float3 m = (_327 * 2.0f) - 1.0f.xxx;\n        bool _335 = _221_fa_layers_f.w > 0.5f;\n        bool _342;\n        if (_335)\n        {\n            _342 = _221_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _342 = _335;\n        }\n        if (_342)\n        {\n            _933 = m.xy;\n        }\n        else\n        {\n            float3 _351 = m;\n            float2 _353 = _351.xy * _221_fa_maps.x;\n            float3 _975 = _351;\n            _975.x = _353.x;\n            _975.y = _353.y;\n            m = _975;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _975;\n            _910 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _221_fa_env_horizon.w);\n    float param_10 = _221_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _384 = fa_tex_fix(param_12, param_13);\n    float4 _978 = mrt;\n    _978.x = _384.x;\n    _978.y = _384.y;\n    _978.z = _384.z;\n    mrt = _978;\n    float4 _416 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _221_fa_env_horizon.w);\n    float param_14 = _221_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _416.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _428 = fa_tex_fix(param_16, param_17);\n    float param_18 = _221_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _221_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _460 = fa_tex_fix(param_20, param_21);\n    float _915 = _221_fa_layers_a.x;\n    float _916 = _221_fa_layers_a.y;\n    float _919 = _221_fa_layers_a.z;\n    float _918 = _221_fa_layers_b.w;\n    float _921 = _221_fa_layers_c.x;\n    if (_221_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_221_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _915 *= _428.y;\n            _916 *= _428.z;\n            _918 *= _416.w;\n        }\n        if (_221_fa_layers_c.z > 1.5f)\n        {\n            _919 *= mrt.x;\n            _921 *= mrt.w;\n        }\n    }\n    Surface _960 = { _289.xyz, _289.w, _910, clamp(_221_fa_pbr.x * _384.z, 0.0f, 1.0f), clamp(_221_fa_pbr.y * _384.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_221_fa_maps.y * (_428.x - 1.0f)), _221_fa_emissive.xyz + (_221_fa_model_emissive.xyz * _460), _915, _916, _221_fa_layers_b.xyz, _918, _919, _221_fa_layers_a.w, _921, _221_fa_layers_c.y, _221_fa_layers_d.xyz, _221_fa_tr_a.x, _221_fa_tr_a.y, _221_fa_tr_b.xyz, _221_fa_tr_a.z, _221_fa_layers_e.x, _221_fa_layers_e.y, _221_fa_layers_e.z, _221_fa_layers_f.xyz, _221_fa_layers_e.w, _933 };\n    return _960;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.albedo *= lerp(0.5f, 1.0f, height.Sample(height_smp, i.uv).x);\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _781 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _781 = -_781;\n    }\n    float2 param = fa_uv;\n    float2 _630 = fa_retro_uv(param);\n    float3 _640 = normalize(_221_fa_camera_pos.xyz - fa_world_pos);\n    SurfaceInput _794 = { fa_world_pos, _781, fa_world_tangent, _630, fa_vertex_color, _640, gl_FrontFacing };\n    SurfaceInput param_1 = _794;\n    SurfaceInput _802 = { fa_world_pos, _781, fa_world_tangent, _630, fa_vertex_color, _640, gl_FrontFacing };\n    SurfaceInput param_2 = _802;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _655 = normalize(param_3.normal);\n    float3 _670 = normalize(float3(dot(fa_pre_r0, _655), dot(fa_pre_r1, _655), dot(fa_pre_r2, _655)));\n    float _682 = _670.z;\n    float2 e = _670.xy / ((abs(_670.x) + abs(_670.y)) + abs(_682)).xx;\n    if (_682 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _725 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _732;\n    if (_725)\n    {\n        _732 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _732 = _725;\n    }\n    if (_732)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_80",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_204",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_371",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_221",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 0
            }
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _110_fa_view_proj : packoffset(c0);\n    row_major float4x4 _110_fa_light_vp : packoffset(c4);\n    float4 _110_fa_uv_scale : packoffset(c8);\n    float4 _110_fa_time : packoffset(c9);\n    float4 _110_fa_lm_so : packoffset(c10);\n    float4 _110_fa_retro : packoffset(c11);\n    float4 _110_fa_weather : packoffset(c12);\n    float4 _110_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _232_lift : packoffset(c0);\n    float _232_fa_pad0 : packoffset(c0.y);\n    float _232_fa_pad1 : packoffset(c0.z);\n    float _232_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _377_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _761_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _761_fa_vel_prev_vp : packoffset(c4);\n    float4 _761_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _189 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_189 >> 16) & 255), float((_189 >> 8) & 255), float(_189 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _380 = int(_377_fa_skin_info.y);\n    if (_380 < 0)\n    {\n        return;\n    }\n    int param = _380;\n    float4 _389 = fa_pal_texel(param);\n    int _395 = min(int(_389.x), 64);\n    int _399 = int(_389.y);\n    int _404 = max(int(_389.z), 1);\n    int _408 = int(_389.w);\n    int _411 = _408 & 1;\n    int _412 = 1 + _411;\n    int _416 = _412 + ((_408 >> 1) & 1);\n    if (gl_VertexIndex >= _399)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _456;\n    for (int i = 0; i < _395; i++)\n    {\n        int param_1 = (_380 + 1) + (i >> 1);\n        float4 _451 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _456 = _451.xy;\n        }\n        else\n        {\n            _456 = _451.zw;\n        }\n        int _474 = ((int(_456.x) * _399) + gl_VertexIndex) * _416;\n        int param_2 = _474;\n        int param_3 = _404;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _456.y);\n        if (shading)\n        {\n            if (_411 != 0)\n            {\n                int param_4 = _474 + 1;\n                int param_5 = _404;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _456.y);\n            }\n            if ((_408 & 2) != 0)\n            {\n                int param_6 = _474 + _412;\n                int param_7 = _404;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _456.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _533 = tangent;\n    float3 _535 = _533.xyz + dt;\n    tangent.x = _535.x;\n    tangent.y = _535.y;\n    tangent.z = _535.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _110_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1041 = { mul(float4(position, 1.0f), model).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _110_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1041;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _232_lift);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _117 = _110_fa_retro.x > 0.0f;\n    bool _124;\n    if (_117)\n    {\n        _124 = p.w > 0.0f;\n    }\n    else\n    {\n        _124 = _117;\n    }\n    if (_124)\n    {\n        float2 _138 = float2(_110_fa_retro.x * _110_fa_retro.y, _110_fa_retro.x) * 0.5f;\n        float4 _139 = p;\n        float _142 = p.w;\n        float _153 = p.w;\n        float2 _154 = (floor(((_139.xy / _142.xx) * _138) + 0.5f.xx) / _138) * _153;\n        p.x = _154.x;\n        p.y = _154.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _166;\n    if (_110_fa_retro.z > 0.5f)\n    {\n        _166 = uv * p.w;\n    }\n    else\n    {\n        _166 = uv;\n    }\n    return _166;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _562 = fa_pal_texel(param);\n    int _567 = min(int(_562.x), 64);\n    int _571 = int(_562.y);\n    int _576 = max(int(_562.z), 1);\n    int _580 = int(_562.w);\n    int _588 = (1 + (_580 & 1)) + ((_580 >> 1) & 1);\n    if (gl_VertexIndex >= _571)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _619;\n    for (int i = 0; i < _567; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _614 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _619 = _614.xy;\n        }\n        else\n        {\n            _619 = _614.zw;\n        }\n        int param_2 = ((int(_619.x) * _571) + gl_VertexIndex) * _588;\n        int param_3 = _576;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _619.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _655 = int(_377_fa_skin_info.z);\n    if (_655 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = _655;\n    int param_1 = int(_377_fa_skin_info.y);\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _765;\n    if (has_prev)\n    {\n        _765 = _761_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _765 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _780 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _1045 = _780.uv;\n    VertexData param_6 = _780;\n    vertex(param_6);\n    _1045 = param_6.uv;\n    float4 _795 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(_795, _110_fa_view_proj);\n    float4 _816 = fa_retro_snap(param_7);\n    float2 param_8 = _1045;\n    float4 param_9 = _816;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(_795, _110_fa_light_vp).z;\n    fa_pre_r0 = float3(_110_fa_light_vp[0].x, _110_fa_light_vp[1].x, _110_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_110_fa_light_vp[0].y, _110_fa_light_vp[1].y, _110_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_110_fa_light_vp[0].z, _110_fa_light_vp[1].z, _110_fa_light_vp[2].z);\n    gl_Position = _816;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_765)\n    {\n        fa_vtime.x = _761_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_795, _761_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _761_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_110",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_232",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_377",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_761",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_221",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
          },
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
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _100_fa_view_proj : packoffset(c0);\n    row_major float4x4 _100_fa_light_vp : packoffset(c4);\n    float4 _100_fa_uv_scale : packoffset(c8);\n    float4 _100_fa_time : packoffset(c9);\n    float4 _100_fa_lm_so : packoffset(c10);\n    float4 _100_fa_retro : packoffset(c11);\n    float4 _100_fa_weather : packoffset(c12);\n    float4 _100_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _222_lift : packoffset(c0);\n    float _222_fa_pad0 : packoffset(c0.y);\n    float _222_fa_pad1 : packoffset(c0.z);\n    float _222_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _361_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _647_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _647_fa_vel_prev_vp : packoffset(c4);\n    float4 _647_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _179 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_179 >> 16) & 255), float((_179 >> 8) & 255), float(_179 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_361_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _389 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _389;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _389 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _389 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _100_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _258 = cross(model[1].xyz, model[2].xyz);\n    float _262 = (dot(model[0].xyz, _258) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _936 = { mul(float4(position, 1.0f), model).xyz, (((_258 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _262, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _262), texcoord0 * _100_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _936;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _222_lift);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _107 = _100_fa_retro.x > 0.0f;\n    bool _114;\n    if (_107)\n    {\n        _114 = p.w > 0.0f;\n    }\n    else\n    {\n        _114 = _107;\n    }\n    if (_114)\n    {\n        float2 _128 = float2(_100_fa_retro.x * _100_fa_retro.y, _100_fa_retro.x) * 0.5f;\n        float4 _129 = p;\n        float _132 = p.w;\n        float _143 = p.w;\n        float2 _144 = (floor(((_129.xy / _132.xx) * _128) + 0.5f.xx) / _128) * _143;\n        p.x = _144.x;\n        p.y = _144.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _156;\n    if (_100_fa_retro.z > 0.5f)\n    {\n        _156 = uv * p.w;\n    }\n    else\n    {\n        _156 = uv;\n    }\n    return _156;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    base += int(_361_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _509 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _509;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _509 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _509 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _838 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(_838, fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _651;\n    if (has_prev)\n    {\n        _651 = _647_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _651 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _666 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _940 = _666.uv;\n    VertexData param_6 = _666;\n    vertex(param_6);\n    _940 = param_6.uv;\n    float4 _681 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(_681, _100_fa_view_proj);\n    float4 _702 = fa_retro_snap(param_7);\n    float2 param_8 = _940;\n    float4 param_9 = _702;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(_681, _100_fa_light_vp).z;\n    fa_pre_r0 = float3(_100_fa_light_vp[0].x, _100_fa_light_vp[1].x, _100_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_100_fa_light_vp[0].y, _100_fa_light_vp[1].y, _100_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_100_fa_light_vp[0].z, _100_fa_light_vp[1].z, _100_fa_light_vp[2].z);\n    gl_Position = _702;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_651)\n    {\n        fa_vtime.x = _647_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_681, _647_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _647_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _898 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_898, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_100",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_222",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_361",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_647",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_221",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 0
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
              "hlsl_register_t_n": 1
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
              "hlsl_register_t_n": 2
            }
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
          },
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
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _124_fa_view_proj : packoffset(c0);\n    row_major float4x4 _124_fa_light_vp : packoffset(c4);\n    float4 _124_fa_uv_scale : packoffset(c8);\n    float4 _124_fa_time : packoffset(c9);\n    float4 _124_fa_lm_so : packoffset(c10);\n    float4 _124_fa_retro : packoffset(c11);\n    float4 _124_fa_weather : packoffset(c12);\n    float4 _124_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _246_lift : packoffset(c0);\n    float _246_fa_pad0 : packoffset(c0.y);\n    float _246_fa_pad1 : packoffset(c0.z);\n    float _246_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _385_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1008_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1008_fa_vel_prev_vp : packoffset(c4);\n    float4 _1008_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t1);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _203 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_203 >> 16) & 255), float((_203 >> 8) & 255), float(_203 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _632 = int(_385_fa_skin_info.y);\n    if (_632 < 0)\n    {\n        return;\n    }\n    int param = _632;\n    float4 _641 = fa_pal_texel(param);\n    int _647 = min(int(_641.x), 64);\n    int _651 = int(_641.y);\n    int _656 = max(int(_641.z), 1);\n    int _660 = int(_641.w);\n    int _663 = _660 & 1;\n    int _664 = 1 + _663;\n    int _668 = _664 + ((_660 >> 1) & 1);\n    if (gl_VertexIndex >= _651)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _708;\n    for (int i = 0; i < _647; i++)\n    {\n        int param_1 = (_632 + 1) + (i >> 1);\n        float4 _703 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _708 = _703.xy;\n        }\n        else\n        {\n            _708 = _703.zw;\n        }\n        int _726 = ((int(_708.x) * _651) + gl_VertexIndex) * _668;\n        int param_2 = _726;\n        int param_3 = _656;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _708.y);\n        if (shading)\n        {\n            if (_663 != 0)\n            {\n                int param_4 = _726 + 1;\n                int param_5 = _656;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _708.y);\n            }\n            if ((_660 & 2) != 0)\n            {\n                int param_6 = _726 + _664;\n                int param_7 = _656;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _708.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _785 = tangent;\n    float3 _787 = _785.xyz + dt;\n    tangent.x = _787.x;\n    tangent.y = _787.y;\n    tangent.z = _787.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_385_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _413 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _413;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _413 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _413 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _124_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _282 = cross(model[1].xyz, model[2].xyz);\n    float _286 = (dot(model[0].xyz, _282) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1314 = { mul(float4(position, 1.0f), model).xyz, (((_282 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _286, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _286), texcoord0 * _124_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1314;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _246_lift);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _131 = _124_fa_retro.x > 0.0f;\n    bool _138;\n    if (_131)\n    {\n        _138 = p.w > 0.0f;\n    }\n    else\n    {\n        _138 = _131;\n    }\n    if (_138)\n    {\n        float2 _152 = float2(_124_fa_retro.x * _124_fa_retro.y, _124_fa_retro.x) * 0.5f;\n        float4 _153 = p;\n        float _156 = p.w;\n        float _167 = p.w;\n        float2 _168 = (floor(((_153.xy / _156.xx) * _152) + 0.5f.xx) / _152) * _167;\n        p.x = _168.x;\n        p.y = _168.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _180;\n    if (_124_fa_retro.z > 0.5f)\n    {\n        _180 = uv * p.w;\n    }\n    else\n    {\n        _180 = uv;\n    }\n    return _180;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    base += int(_385_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _533 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _533;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _533 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _533 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _814 = fa_pal_texel(param);\n    int _819 = min(int(_814.x), 64);\n    int _823 = int(_814.y);\n    int _828 = max(int(_814.z), 1);\n    int _832 = int(_814.w);\n    int _840 = (1 + (_832 & 1)) + ((_832 >> 1) & 1);\n    if (gl_VertexIndex >= _823)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _871;\n    for (int i = 0; i < _819; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _866 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _871 = _866.xy;\n        }\n        else\n        {\n            _871 = _866.zw;\n        }\n        int param_2 = ((int(_871.x) * _823) + gl_VertexIndex) * _840;\n        int param_3 = _828;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _871.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _907 = int(_385_fa_skin_info.z);\n    if (_907 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = _907;\n    int param_1 = int(_385_fa_skin_info.y);\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1198 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1198, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1012;\n    if (has_prev)\n    {\n        _1012 = _1008_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1012 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1027 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _1318 = _1027.uv;\n    VertexData param_6 = _1027;\n    vertex(param_6);\n    _1318 = param_6.uv;\n    float4 _1042 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(_1042, _124_fa_view_proj);\n    float4 _1063 = fa_retro_snap(param_7);\n    float2 param_8 = _1318;\n    float4 param_9 = _1063;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(_1042, _124_fa_light_vp).z;\n    fa_pre_r0 = float3(_124_fa_light_vp[0].x, _124_fa_light_vp[1].x, _124_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_124_fa_light_vp[0].y, _124_fa_light_vp[1].y, _124_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_124_fa_light_vp[0].z, _124_fa_light_vp[1].z, _124_fa_light_vp[2].z);\n    gl_Position = _1063;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1012)\n    {\n        fa_vtime.x = _1008_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_1042, _1008_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _1008_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1280 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1280, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_124",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_246",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_385",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1008",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_221",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 0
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
              "hlsl_register_t_n": 1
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
              "hlsl_register_t_n": 2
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
              "hlsl_register_t_n": 3
            }
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
          },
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
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
          },
          {
            "slot": 3,
            "stage": "vertex",
            "name": "fa_prev_pal_tex_fa_pal_smp",
            "view_name": "fa_prev_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 29,
            "sampler_slot": 11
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
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "shadow": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _97_lift : packoffset(c0);\n    float _97_fa_pad0 : packoffset(c0.y);\n    float _97_fa_pad1 : packoffset(c0.z);\n    float _97_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _191_fa_view_proj : packoffset(c0);\n    row_major float4x4 _191_fa_light_vp : packoffset(c4);\n    float4 _191_fa_uv_scale : packoffset(c8);\n    float4 _191_fa_time : packoffset(c9);\n    float4 _191_fa_lm_so : packoffset(c10);\n    float4 _191_fa_retro : packoffset(c11);\n    float4 _191_fa_weather : packoffset(c12);\n    float4 _191_fa_weather2 : packoffset(c13);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _56 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_56 >> 16) & 255), float((_56 >> 8) & 255), float(_56 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _135 = cross(model[1].xyz, model[2].xyz);\n    float _139 = (dot(model[0].xyz, _135) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _351 = { mul(float4(position, 1.0f), model).xyz, (((_135 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _139, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _139), texcoord0 * _191_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _351;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _97_lift);\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mul(float4(param_6.world_pos, 1.0f), _191_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
      "fs": "static float4 gl_FragCoord;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nvoid frag_main()\n{\n    fa_frag_color = float4(gl_FragCoord.z, 0.0f, 0.0f, 1.0f);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_97",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_191",
            "hlsl_register_b_n": 0
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 0
            }
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _120_lift : packoffset(c0);\n    float _120_fa_pad0 : packoffset(c0.y);\n    float _120_fa_pad1 : packoffset(c0.z);\n    float _120_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _214_fa_view_proj : packoffset(c0);\n    row_major float4x4 _214_fa_light_vp : packoffset(c4);\n    float4 _214_fa_uv_scale : packoffset(c8);\n    float4 _214_fa_time : packoffset(c9);\n    float4 _214_fa_lm_so : packoffset(c10);\n    float4 _214_fa_retro : packoffset(c11);\n    float4 _214_fa_weather : packoffset(c12);\n    float4 _214_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _274_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _79 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_79 >> 16) & 255), float((_79 >> 8) & 255), float(_79 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _277 = int(_274_fa_skin_info.y);\n    if (_277 < 0)\n    {\n        return;\n    }\n    int param = _277;\n    float4 _286 = fa_pal_texel(param);\n    int _292 = min(int(_286.x), 64);\n    int _296 = int(_286.y);\n    int _301 = max(int(_286.z), 1);\n    int _305 = int(_286.w);\n    int _308 = _305 & 1;\n    int _309 = 1 + _308;\n    int _313 = _309 + ((_305 >> 1) & 1);\n    if (gl_VertexIndex >= _296)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _353;\n    for (int i = 0; i < _292; i++)\n    {\n        int param_1 = (_277 + 1) + (i >> 1);\n        float4 _348 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _353 = _348.xy;\n        }\n        else\n        {\n            _353 = _348.zw;\n        }\n        int _371 = ((int(_353.x) * _296) + gl_VertexIndex) * _313;\n        int param_2 = _371;\n        int param_3 = _301;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _353.y);\n        if (shading)\n        {\n            if (_308 != 0)\n            {\n                int param_4 = _371 + 1;\n                int param_5 = _301;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _353.y);\n            }\n            if ((_305 & 2) != 0)\n            {\n                int param_6 = _371 + _309;\n                int param_7 = _301;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _353.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _430 = tangent;\n    float3 _432 = _430.xyz + dt;\n    tangent.x = _432.x;\n    tangent.y = _432.y;\n    tangent.z = _432.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _158 = cross(model[1].xyz, model[2].xyz);\n    float _162 = (dot(model[0].xyz, _158) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _602 = { mul(float4(position, 1.0f), model).xyz, (((_158 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _162, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _162), texcoord0 * _214_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _602;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _120_lift);\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param = p;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _214_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_120",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_214",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_274",
            "hlsl_register_b_n": 3
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
          },
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 11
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _107_lift : packoffset(c0);\n    float _107_fa_pad0 : packoffset(c0.y);\n    float _107_fa_pad1 : packoffset(c0.z);\n    float _107_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _201_fa_view_proj : packoffset(c0);\n    row_major float4x4 _201_fa_light_vp : packoffset(c4);\n    float4 _201_fa_uv_scale : packoffset(c8);\n    float4 _201_fa_time : packoffset(c9);\n    float4 _201_fa_lm_so : packoffset(c10);\n    float4 _201_fa_retro : packoffset(c11);\n    float4 _201_fa_weather : packoffset(c12);\n    float4 _201_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _255_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float4 fa_joints : TEXCOORD5;\n    float4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_255_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _284 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _284;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _284 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _284 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _66 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_66 >> 16) & 255), float((_66 >> 8) & 255), float(_66 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _145 = cross(model[1].xyz, model[2].xyz);\n    float _149 = (dot(model[0].xyz, _145) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _512 = { mul(float4(position, 1.0f), model).xyz, (((_145 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _149, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _149), texcoord0 * _201_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _512;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _107_lift);\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _431 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    float4x4 param_3 = mul(_431, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _201_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_107",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_201",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_255",
            "hlsl_register_b_n": 3
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
          },
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 11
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _126_lift : packoffset(c0);\n    float _126_fa_pad0 : packoffset(c0.y);\n    float _126_fa_pad1 : packoffset(c0.z);\n    float _126_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _220_fa_view_proj : packoffset(c0);\n    row_major float4x4 _220_fa_light_vp : packoffset(c4);\n    float4 _220_fa_uv_scale : packoffset(c8);\n    float4 _220_fa_time : packoffset(c9);\n    float4 _220_fa_lm_so : packoffset(c10);\n    float4 _220_fa_retro : packoffset(c11);\n    float4 _220_fa_weather : packoffset(c12);\n    float4 _220_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _274_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float4 fa_joints : TEXCOORD5;\n    float4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_274_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _303 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _303;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _303 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _303 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _85 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_85 >> 16) & 255), float((_85 >> 8) & 255), float(_85 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _402 = int(_274_fa_skin_info.y);\n    if (_402 < 0)\n    {\n        return;\n    }\n    int param = _402;\n    float4 _411 = fa_pal_texel(param);\n    int _417 = min(int(_411.x), 64);\n    int _421 = int(_411.y);\n    int _426 = max(int(_411.z), 1);\n    int _430 = int(_411.w);\n    int _433 = _430 & 1;\n    int _434 = 1 + _433;\n    int _438 = _434 + ((_430 >> 1) & 1);\n    if (gl_VertexIndex >= _421)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _478;\n    for (int i = 0; i < _417; i++)\n    {\n        int param_1 = (_402 + 1) + (i >> 1);\n        float4 _473 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _478 = _473.xy;\n        }\n        else\n        {\n            _478 = _473.zw;\n        }\n        int _496 = ((int(_478.x) * _421) + gl_VertexIndex) * _438;\n        int param_2 = _496;\n        int param_3 = _426;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _478.y);\n        if (shading)\n        {\n            if (_433 != 0)\n            {\n                int param_4 = _496 + 1;\n                int param_5 = _426;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _478.y);\n            }\n            if ((_430 & 2) != 0)\n            {\n                int param_6 = _496 + _434;\n                int param_7 = _426;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _478.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _555 = tangent;\n    float3 _557 = _555.xyz + dt;\n    tangent.x = _557.x;\n    tangent.y = _557.y;\n    tangent.z = _557.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _164 = cross(model[1].xyz, model[2].xyz);\n    float _168 = (dot(model[0].xyz, _164) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _739 = { mul(float4(position, 1.0f), model).xyz, (((_164 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _168, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _168), texcoord0 * _220_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _739;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _126_lift);\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _642 = fa_skin_matrix(param, param_1, param_2);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param_3 = p;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    float4x4 param_6 = mul(_642, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mul(float4(param_12.world_pos, 1.0f), _220_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_126",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_220",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_274",
            "hlsl_register_b_n": 3
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
          },
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 11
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
          }
        ]
      },
      "fsFrom": "shadow"
    }
  }
}
