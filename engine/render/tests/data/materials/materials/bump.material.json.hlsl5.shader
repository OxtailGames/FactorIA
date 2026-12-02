{
  "format": "factoria.shader/1",
  "engine": "0.42.1",
  "template": "be65d94785e7b88e420a6681c0731cf2a704ae732b7e81d255f567111d9d6d75",
  "slang": "hlsl5",
  "params": [
    "lift"
  ],
  "textures": [
    "height"
  ],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _63_lift : packoffset(c0);\n    float _63_fa_pad0 : packoffset(c0.y);\n    float _63_fa_pad1 : packoffset(c0.z);\n    float _63_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _160_fa_view_proj : packoffset(c0);\n    row_major float4x4 _160_fa_light_vp : packoffset(c4);\n    float4 _160_fa_uv_scale : packoffset(c8);\n    float4 _160_fa_time : packoffset(c9);\n    float4 _160_fa_lm_so : packoffset(c10);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nvoid fa_inst_begin()\n{\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _103 = cross(model[1].xyz, model[2].xyz);\n    float _108 = (dot(model[0].xyz, _103) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _293 = { mul(float4(position, 1.0f), model).xyz, (((_103 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _108, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _108), texcoord0 * _160_fa_uv_scale.xy, color, position };\n    return _293;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _63_lift);\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_uv = param_6.uv;\n    fa_vertex_color = param_6.color;\n    gl_Position = mul(float4(param_6.world_pos, 1.0f), _160_fa_view_proj);\n}\n\nvoid vert_main()\n{\n    fa_inst_begin();\n    float4x4 param = float4x4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n};\n\nstatic const float _4912[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _652_fa_camera_pos : packoffset(c0);\n    float4 _652_fa_ambient : packoffset(c1);\n    float4 _652_fa_base_color : packoffset(c2);\n    float4 _652_fa_emissive : packoffset(c3);\n    float4 _652_fa_model_emissive : packoffset(c4);\n    float4 _652_fa_pbr : packoffset(c5);\n    float4 _652_fa_maps : packoffset(c6);\n    float4 _652_fa_fog : packoffset(c7);\n    float4 _652_fa_fog_b : packoffset(c8);\n    float4 _652_fa_fog_c : packoffset(c9);\n    float4 _652_fa_counts : packoffset(c10);\n    float4 _652_fa_env_sky : packoffset(c11);\n    float4 _652_fa_env_horizon : packoffset(c12);\n    float4 _652_fa_time : packoffset(c13);\n    float4 _652_fa_cl_vpx : packoffset(c14);\n    float4 _652_fa_cl_vpy : packoffset(c15);\n    float4 _652_fa_cl_vpw : packoffset(c16);\n    float4 _652_fa_cl_fwd : packoffset(c17);\n    float4 _652_fa_cl_grid : packoffset(c18);\n    float4 _652_fa_cl_info : packoffset(c19);\n    float4 _652_fa_layers_a : packoffset(c20);\n    float4 _652_fa_layers_b : packoffset(c21);\n    float4 _652_fa_layers_c : packoffset(c22);\n    float4 _652_fa_layers_d : packoffset(c23);\n    float4 _652_fa_ct_a : packoffset(c24);\n    float4 _652_fa_ct_b : packoffset(c25);\n    float4 _652_fa_ct_vpx : packoffset(c26);\n    float4 _652_fa_ct_vpy : packoffset(c27);\n    float4 _652_fa_ct_vpw : packoffset(c28);\n    float4 _652_fa_ct_fwd : packoffset(c29);\n    float4 _652_fa_tr_a : packoffset(c30);\n    float4 _652_fa_tr_b : packoffset(c31);\n    float4 _652_fa_probe_sh[9] : packoffset(c32);\n    float4 _652_fa_atlas : packoffset(c41);\n    float4 _652_fa_rpa_tile : packoffset(c42);\n    float4 _652_fa_rpa_pos : packoffset(c43);\n    float4 _652_fa_rpa_bx : packoffset(c44);\n    float4 _652_fa_rpa_by : packoffset(c45);\n    float4 _652_fa_rpa_bz : packoffset(c46);\n    float4 _652_fa_rpb_tile : packoffset(c47);\n    float4 _652_fa_rpb_pos : packoffset(c48);\n    float4 _652_fa_rpb_bx : packoffset(c49);\n    float4 _652_fa_rpb_by : packoffset(c50);\n    float4 _652_fa_rpb_bz : packoffset(c51);\n    float4 _652_fa_gi : packoffset(c52);\n    float4 _652_fa_gi_px : packoffset(c53);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2314_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2314_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2314_fa_shadow_info[4] : packoffset(c20);\n    float4 _2314_fa_shadow_split : packoffset(c24);\n    float4 _2314_fa_shadow_cfg : packoffset(c25);\n    float4 _2314_fa_shadow_bias : packoffset(c26);\n    float4 _2314_fa_shadow_eye : packoffset(c27);\n    float4 _2314_fa_shadow_fwd : packoffset(c28);\n    float4 _2314_fa_shadow_lcfg : packoffset(c29);\n};\n\nTexture2D<float4> fa_light_tex : register(t8);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t9);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t11);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t12);\nTexture2D<float4> fa_probe_atlas : register(t7);\nTexture2D<float4> height : register(t6);\nSamplerState height_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t10);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1590 = _652_fa_cl_info.x < 0.0f;\n    bool _1597;\n    if (!_1590)\n    {\n        _1597 = _652_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1597 = _1590;\n    }\n    bool _1605;\n    if (!_1597)\n    {\n        _1605 = _652_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1605 = _1597;\n    }\n    bool _1612;\n    if (!_1605)\n    {\n        _1612 = _652_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1612 = _1605;\n    }\n    bool _1619;\n    if (!_1612)\n    {\n        _1619 = _652_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1619 = _1612;\n    }\n    if (_1619)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1629 = float4(world_pos, 1.0f);\n    float _1635 = dot(_652_fa_cl_vpw, _1629);\n    if (!(_1635 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1657 = float2(dot(_652_fa_cl_vpx, _1629), dot(_652_fa_cl_vpy, _1629)) / _1635.xx;\n    int _1661 = int(_652_fa_cl_grid.x);\n    int _1665 = int(_652_fa_cl_grid.y);\n    int param = (int(_652_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_652_fa_cl_fwd.xyz, world_pos) + _652_fa_cl_fwd.w, _652_fa_cl_grid.w) / _652_fa_cl_grid.w) * _652_fa_cl_grid.z)), 0, int(_652_fa_cl_info.y) - 1) * _1665) + clamp(int(floor(((_1657.y * 0.5f) + 0.5f) * _652_fa_cl_grid.y)), 0, _1665 - 1)) * _1661)) + clamp(int(floor(((_1657.x * 0.5f) + 0.5f) * _652_fa_cl_grid.x)), 0, _1661 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1741 = fa_cluster_texel(param);\n    return int2(int(_1741.x), int(_1741.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _6574 = dot(_652_fa_ct_fwd.xyz, world_pos) + _652_fa_ct_fwd.w;\n    float _6577 = fwidth(_6574);\n    bool _6580 = _652_fa_ct_b.y > 0.5f;\n    bool _6587;\n    if (!_6580)\n    {\n        _6587 = _652_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _6587 = _6580;\n    }\n    if (_6587)\n    {\n        fa_rt_slope = min(1.5f * _6577, 0.100000001490116119384765625f * _6574);\n    }\n    fa_cl_ndir = int(_652_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6603 = fa_cluster_lookup(param);\n    fa_cl_slot = _6603.x;\n    fa_cl_local = _6603.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _7776 = fa_linear_to_srgb(param);\n        c = _7776;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _7784 = fa_srgb_to_linear(param_1);\n            c = _7784;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _535;\n    if (i.front_facing)\n    {\n        _535 = i.world_normal;\n    }\n    else\n    {\n        _535 = -i.world_normal;\n    }\n    float3 _559 = normalize(i.world_tangent.xyz - (_535 * dot(_535, i.world_tangent.xyz)));\n    float3 _586 = normalize(((_559 * m.x) + ((cross(_535, _559) * i.world_tangent.w) * m.y)) + (_535 * m.z));\n    float3 _589;\n    if (i.front_facing)\n    {\n        _589 = _586;\n    }\n    else\n    {\n        _589 = -_586;\n    }\n    return _589;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _652_fa_env_horizon.w);\n    float param = _652_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _7816 = fa_tex_fix(param_2, param_3);\n    float4 _10174 = base_t;\n    _10174.x = _7816.x;\n    _10174.y = _7816.y;\n    _10174.z = _7816.z;\n    base_t = _10174;\n    float4 _7830 = (_10174 * _652_fa_base_color) * i.vertex_color;\n    float3 _9921 = i.world_normal;\n    if (_652_fa_maps.z > 0.5f)\n    {\n        float param_4 = _652_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _652_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _7864 = fa_tex_fix(param_6, param_7);\n        float3 _7867 = (_7864 * 2.0f) - 1.0f.xxx;\n        float2 _7872 = _7867.xy * _652_fa_maps.x;\n        float3 _10182 = _7867;\n        _10182.x = _7872.x;\n        _10182.y = _7872.y;\n        SurfaceInput param_8 = i;\n        float3 param_9 = _10182;\n        _9921 = fa_tangent_normal(param_8, param_9);\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _652_fa_env_horizon.w);\n    float param_10 = _652_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _7902 = fa_tex_fix(param_12, param_13);\n    float4 _10185 = mrt;\n    _10185.x = _7902.x;\n    _10185.y = _7902.y;\n    _10185.z = _7902.z;\n    mrt = _10185;\n    float4 _7932 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _652_fa_env_horizon.w);\n    float param_14 = _652_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _7932.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _7943 = fa_tex_fix(param_16, param_17);\n    float param_18 = _652_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _652_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _7975 = fa_tex_fix(param_20, param_21);\n    float _9926 = _652_fa_layers_a.x;\n    float _9927 = _652_fa_layers_a.y;\n    float _9930 = _652_fa_layers_a.z;\n    float _9929 = _652_fa_layers_b.w;\n    float _9932 = _652_fa_layers_c.x;\n    if (_652_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_652_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _9926 *= _7943.y;\n            _9927 *= _7943.z;\n            _9929 *= _7932.w;\n        }\n        if (_652_fa_layers_c.z > 1.5f)\n        {\n            _9930 *= mrt.x;\n            _9932 *= mrt.w;\n        }\n    }\n    Surface _9959 = { _7830.xyz, _7830.w, _9921, clamp(_652_fa_pbr.x * _7902.z, 0.0f, 1.0f), clamp(_652_fa_pbr.y * _7902.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_652_fa_maps.y * (_7943.x - 1.0f)), _652_fa_emissive.xyz + (_652_fa_model_emissive.xyz * _7975), _9926, _9927, _652_fa_layers_b.xyz, _9929, _9930, _652_fa_layers_a.w, _9932, _652_fa_layers_c.y, _652_fa_layers_d.xyz, _652_fa_tr_a.x, _652_fa_tr_a.y, _652_fa_tr_b.xyz, _652_fa_tr_a.z };\n    return _9959;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.albedo *= lerp(0.5f, 1.0f, height.Sample(height_smp, i.uv).x);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1821 = rect.zw - rect.xy;\n    float2 _1825 = _1821 * atlas;\n    float2 _1829 = ddx * _1825;\n    float2 _1833 = ddy * _1825;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1821), clamp(0.5f * log2(max(max(dot(_1829, _1829), dot(_1833, _1833)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1866 = _652_fa_counts.y < 0.5f;\n    bool _1873;\n    if (!_1866)\n    {\n        _1873 = _652_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1873 = _1866;\n    }\n    if (_1873)\n    {\n        return;\n    }\n    float3 _1879 = ddx(world_pos);\n    float3 _1882 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1886 = fa_cluster_texel(param);\n    int _1890 = int(_1886.w);\n    if (_1890 < 1)\n    {\n        return;\n    }\n    int _1900 = int(_652_fa_counts.y + 0.5f);\n    int param_1 = _1900;\n    float4 _1904 = fa_light_texel(param_1);\n    float2 _1907 = _1904.yz;\n    int _1911 = int(_1904.w);\n    int param_2 = _1900 + 1;\n    float4 _1916 = fa_light_texel(param_2);\n    float _1917 = _1916.x;\n    int _1923 = int(_652_fa_counts.w + 0.5f) - 1;\n    int _1927 = int(_1886.z);\n    float3 _2192;\n    for (int k = 0; k < _1890; k++)\n    {\n        int _1940 = _1927 + k;\n        int param_3 = _1911 + (_1940 >> 2);\n        int _1957 = (_1900 + 2) + (int(fa_light_texel(param_3)[_1940 & 3]) * 7);\n        int param_4 = _1957 + 6;\n        float4 _1962 = fa_light_texel(param_4);\n        if (((int(_1962.w + 0.5f) >> _1923) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1957;\n        float4 _1977 = fa_light_texel(param_5);\n        int param_6 = _1957 + 1;\n        float4 _1982 = fa_light_texel(param_6);\n        int param_7 = _1957 + 2;\n        float4 _1987 = fa_light_texel(param_7);\n        float3 _1990 = _1977.xyz;\n        float _1995 = dot(_1990, world_pos) + _1977.w;\n        float3 _1997 = _1982.xyz;\n        float _2002 = dot(_1997, world_pos) + _1982.w;\n        float3 _2004 = _1987.xyz;\n        float _2009 = dot(_2004, world_pos) + _1987.w;\n        bool _2014 = abs(_1995) > 0.5f;\n        bool _2022;\n        if (!_2014)\n        {\n            _2022 = abs(_2002) > 0.5f;\n        }\n        else\n        {\n            _2022 = _2014;\n        }\n        bool _2030;\n        if (!_2022)\n        {\n            _2030 = abs(_2009) > 0.5f;\n        }\n        else\n        {\n            _2030 = _2022;\n        }\n        if (_2030)\n        {\n            continue;\n        }\n        float _2045 = clamp(dot(geo_normal, normalize(_2004)) * _1962.z, 0.0f, 1.0f);\n        if (_2045 <= 0.0f)\n        {\n            continue;\n        }\n        float _2065 = (clamp((0.5f - abs(_2009)) * 10.0f, 0.0f, 1.0f) * _2045) * _1962.x;\n        float2 _2073 = float2(_1995 + 0.5f, 0.5f - _2002);\n        float2 _2083 = float2(dot(_1990, _1879), dot(_1997, _1879));\n        float2 _2093 = float2(dot(_1990, _1882), dot(_1997, _1882));\n        int param_8 = _1957 + 5;\n        float4 _2098 = fa_light_texel(param_8);\n        int param_9 = _1957 + 3;\n        float4 _2103 = fa_light_texel(param_9);\n        int param_10 = _1957 + 4;\n        float4 _2108 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2098.xyz;\n        bool _2118 = _2103.z > _2103.x;\n        if (_2118)\n        {\n            float4 param_11 = _2103;\n            float2 param_12 = _2073;\n            float2 param_13 = _1907;\n            float2 param_14 = _2083;\n            float2 param_15 = _2093;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1917 > 0.5f) && (_1917 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2144 = fa_dc_to_linear(param_16);\n                float4 _10009 = tx;\n                _10009.x = _2144.x;\n                _10009.y = _2144.y;\n                _10009.z = _2144.z;\n                tx = _10009;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2065 * tex_a) * _2098.w, 0.0f, 1.0f).xxx);\n        if (_2108.z > _2108.x)\n        {\n            float4 param_17 = _2108;\n            float2 param_18 = _2073;\n            float2 param_19 = _1907;\n            float2 param_20 = _2083;\n            float2 param_21 = _2093;\n            float4 _2188 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1917 > 1.5f)\n            {\n                float3 param_22 = _2188.xyz;\n                float3 _2198 = fa_dc_to_srgb(param_22);\n                _2192 = _2198;\n            }\n            else\n            {\n                _2192 = _2188.xyz;\n            }\n            float3 _2207 = (_2192 * 2.0f) - 1.0f.xxx;\n            float2 _2212 = _2207.xy * _1962.y;\n            float3 _2234 = (normalize(_1990) * _2212.x) + (normalize(_1997) * _2212.y);\n            float3 _2237 = normalize(normal);\n            normal = normalize(lerp(_2237, normalize((_2237 * max(_2207.z, 0.0500000007450580596923828125f)) + (_2234 - (_2237 * dot(_2237, _2234)))), clamp(_2065 * (_2118 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4837 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _4845 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _4848 = int(_4837);\n    int _4851 = int(_4845);\n    float _4861 = _4845 - float(_4851);\n    int _4916 = (_4848 * 9) + _4851;\n    int _4936 = ((_4848 + 1) * 9) + _4851;\n    return lerp(lerp(_4912[_4916], _4912[_4916 + 1], _4861), lerp(_4912[_4936], _4912[_4936 + 1], _4861), _4837 - float(_4848));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _9844 = false;\n    float _9845 = 1.0f;\n    float _9846 = 1.0f;\n    float _9847 = 1.0f;\n    float _9848 = 0.0f;\n    float _9849 = 0.0f;\n    float _9850 = 0.0f;\n    float _9851 = 0.0f;\n    float _9853 = 1.0f;\n    bool _9854 = false;\n    float3 _9855 = 0.0f.xxx;\n    float _9856 = 1.0f;\n    float _9857 = 1.0f;\n    float _9858 = 1.0f;\n    float _9859 = 0.0f;\n    float _9860 = 0.0f;\n    float3 _9861 = float3(1.0f, 0.0f, 0.0f);\n    float3 _9862 = float3(0.0f, 0.0f, 1.0f);\n    float _9863 = 1.0f;\n    float _9864 = 1.0f;\n    float _4986 = clamp(s.specular, 0.0f, 1.0f);\n    float _4990 = clamp(s.ior, 1.0f, 3.0f);\n    bool _4995 = (_4986 != 1.0f) || (_4990 != 1.5f);\n    bool _5004;\n    if (!_4995)\n    {\n        _5004 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _5004 = _4995;\n    }\n    if (_5004)\n    {\n        float _5012 = (_4990 - 1.0f) / (_4990 + 1.0f);\n        f0 = lerp(min((_5012 * _5012).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _4986, s.albedo, metallic.xxx);\n        _9845 = lerp(_4986, 1.0f, metallic);\n        _9844 = true;\n    }\n    float _5039 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_5039 > 0.0f)\n    {\n        float _5047 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _9848 = _5039;\n        _9849 = _5047;\n        float _5054 = _5047 * _5047;\n        _9850 = _5054;\n        _9851 = _5054 * _5054;\n        float _5066 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _9853 = _5066;\n        _9846 = 1.0f - (_5039 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5066, 0.0f, 1.0f), 5.0f))));\n        _9844 = true;\n    }\n    float3 _5085 = max(s.sheen_color, 0.0f.xxx);\n    float _5094 = max(_5085.x, max(_5085.y, _5085.z));\n    if (_5094 > 0.0f)\n    {\n        float _5102 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _9854 = true;\n        _9855 = _5085;\n        _9856 = _5102;\n        _9857 = _5102 * _5102;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _5102;\n        float _5119 = fa_sheen_albedo(param, param_1);\n        _9859 = _5119;\n        _9858 = 1.0f - min(_5094 * _5119, 1.0f);\n        _9844 = true;\n    }\n    _9847 = _9846 * _9858;\n    float _5138 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5138 != 0.0f)\n    {\n        float3 _5153 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5153;\n        if (dot(_5153, _5153) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5165 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5165.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5165.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5165.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5169 = t;\n        float3 _5170 = normalize(_5169);\n        t = _5170;\n        float3 _5195 = normalize((_5170 * cos(s.anisotropy_rotation)) + ((cross(n, _5170) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _9861 = _5195;\n        _9862 = cross(n, _5195);\n        float _5205 = roughness * roughness;\n        float _5211 = lerp(_5205, 1.0f, _5138 * _5138);\n        bool _5213 = _5138 > 0.0f;\n        _9863 = _5213 ? _5211 : _5205;\n        _9864 = _5213 ? _5205 : _5211;\n        _9860 = _5138;\n        _9844 = true;\n    }\n    FaLayers _9886 = { _9844, _9845, _9846, _9847, _9848, _9849, _9850, _9851, i.world_normal, _9853, _9854, _9855, _9856, _9857, _9858, _9859, _9860, _9861, _9862, _9863, _9864 };\n    return _9886;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4063_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4063_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_652_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4004 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4004;\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _4650 = (1.0f - _652_fa_rpa_tile.w) - _652_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _4655 = _652_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_4650 > 0.0005000000237487256526947021484375f)\n    {\n        if (_4655)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _652_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4650;\n            }\n        }\n        else\n        {\n            amb = _652_fa_ambient.xyz * _4650;\n        }\n    }\n    bool _4706 = _652_fa_rpa_tile.w > 0.0f;\n    if (_4706)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _652_fa_rpa_tile.xy;\n            float param_4 = _652_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _652_fa_rpa_tile.w);\n        }\n    }\n    bool _4737 = _652_fa_rpb_tile.w > 0.0f;\n    if (_4737)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _652_fa_rpb_tile.xy;\n            float param_7 = _652_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _652_fa_rpb_tile.w);\n        }\n    }\n    if ((_4655 || _4706) || _4737)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _4024 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _4027 = _4024.x;\n    float _4029 = _4024.z;\n    float2 e = float2(_4027, _4029);\n    if (_4024.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_4029)) * ((_4027 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_4027)) * ((_4029 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _8085 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _8090 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _8095 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _8100 = fa_light_texel(param_3);\n    bool _8103 = _8100.z < 0.5f;\n    bool _8111;\n    if (!_8103)\n    {\n        _8111 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _8111 = _8103;\n    }\n    if (_8111)\n    {\n        return 0.0f.xxx;\n    }\n    float _8118 = max(_8085.w, 9.9999997473787516355514526367188e-05f);\n    float3 _8121 = _8090.xyz;\n    float3 _8125 = _8085.xyz;\n    float3 _8129 = (fa_world_pos - _8125) / _8118.xxx;\n    float3 _8138 = min(_8129 + 0.5f.xxx, (_8121 - 0.5f.xxx) - _8129);\n    float _8147 = min(_8138.x, min(_8138.y, _8138.z));\n    if (!(_8147 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8162 = _8121 - 1.0f.xxx;\n    float3 _8163 = clamp(_8129, 0.0f.xxx, _8162);\n    float3 _8171 = min(floor(_8163), max(_8121 - 2.0f.xxx, 0.0f.xxx));\n    float3 _8175 = _8163 - _8171;\n    float3 _8186 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _8118));\n    int _8191 = int(_8095.y + 0.5f);\n    float _8196 = 0.3257350027561187744140625f * n.y;\n    float _8200 = 0.3257350027561187744140625f * n.z;\n    float _8204 = 0.3257350027561187744140625f * n.x;\n    float _8211 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _8218 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _8227 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _8234 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _8247 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _8254 = 8 + int(_8100.w);\n    float _8281;\n    float _8294;\n    float _8308;\n    for (int k = 0; k < _8254; k++)\n    {\n        float _8267 = float(k & 1);\n        float _8271 = float((k >> 1) & 1);\n        float _8275 = float((k >> 2) & 1);\n        if (_8267 > 0.5f)\n        {\n            _8281 = _8175.x;\n        }\n        else\n        {\n            _8281 = 1.0f - _8175.x;\n        }\n        if (_8271 > 0.5f)\n        {\n            _8294 = _8175.y;\n        }\n        else\n        {\n            _8294 = 1.0f - _8175.y;\n        }\n        if (_8275 > 0.5f)\n        {\n            _8308 = _8175.z;\n        }\n        else\n        {\n            _8308 = 1.0f - _8175.z;\n        }\n        float _8318 = (_8281 * _8294) * _8308;\n        if (!(_8318 > 0.0f))\n        {\n            continue;\n        }\n        float3 _8331 = min(_8171 + float3(_8267, _8271, _8275), _8162);\n        int _8351 = int(((_8095.x + _8331.x) + (_8090.x * (_8331.y + (_8090.y * _8331.z)))) + 0.5f);\n        float2 _8366 = float2(float(_8351 % _8191) * 10.0f, 1024.0f + (float(_8351 / _8191) * 11.0f));\n        float2 param_4 = _8366 + float2(9.5f, 10.5f);\n        float4 _8374 = fa_gi_fetch(param_4);\n        bool _8377 = _8374.y < 0.5f;\n        bool _8386;\n        if (!_8377)\n        {\n            _8386 = _8374.x > _8100.y;\n        }\n        else\n        {\n            _8386 = _8377;\n        }\n        if (_8386)\n        {\n            continue;\n        }\n        float3 _8398 = _8186 - (_8125 + (_8331 * _8118));\n        float _8401 = length(_8398);\n        float3 _8407 = _8398 / max(_8401, 9.9999997473787516355514526367188e-05f).xxx;\n        float _8417 = max(9.9999997473787516355514526367188e-05f, (dot(-_8407, n) + 1.0f) * 0.5f);\n        float w = _8318 * (_8417 * _8417);\n        float3 param_5 = _8407;\n        float2 param_6 = (_8366 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _8436 = fa_gi_fetch(param_6);\n        float _8443 = _8401 / max(_8095.z, 9.9999997473787516355514526367188e-05f);\n        float _8446 = _8436.x;\n        if (_8443 > _8446)\n        {\n            float _8459 = max(_8436.y - (_8446 * _8446), 0.0f);\n            float _8464 = _8443 - _8446;\n            float _8473 = _8459 / max(_8459 + (_8464 * _8464), 9.9999999600419720025001879548654e-13f);\n            w *= ((_8473 * _8473) * _8473);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _8366 + float2(0.5f, 10.5f);\n        float2 param_8 = _8366 + float2(1.5f, 10.5f);\n        float2 param_9 = _8366 + float2(2.5f, 10.5f);\n        float2 param_10 = _8366 + float2(3.5f, 10.5f);\n        float2 param_11 = _8366 + float2(4.5f, 10.5f);\n        float2 param_12 = _8366 + float2(5.5f, 10.5f);\n        float2 param_13 = _8366 + float2(6.5f, 10.5f);\n        float2 param_14 = _8366 + float2(7.5f, 10.5f);\n        float2 param_15 = _8366 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _8196)) + (fa_gi_fetch(param_9).xyz * _8200)) + (fa_gi_fetch(param_10).xyz * _8204)) + (fa_gi_fetch(param_11).xyz * _8211)) + (fa_gi_fetch(param_12).xyz * _8218)) + (fa_gi_fetch(param_13).xyz * _8227)) + (fa_gi_fetch(param_14).xyz * _8234)) + (fa_gi_fetch(param_15).xyz * _8247)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_8147 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _8598;\n    if (_652_fa_gi.z > 0.5f)\n    {\n        _8598 = _8100.x;\n    }\n    else\n    {\n        _8598 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_8095.w * _8598);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    float3 _8622 = normalize(_652_fa_camera_pos.xyz - fa_world_pos);\n    int _8627 = int(_652_fa_gi.x + 0.5f);\n    int _8632 = int(_652_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _8632) && (k < 8); k++)\n    {\n        int param = _8627 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _8622;\n        float3 _8657 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _8662 = param_3 * left;\n        acc += (_8657 * _8662);\n        left -= _8662;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_652_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _8691 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _8691;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_652_fa_gi_px.x > 0.5f)\n    {\n        float4 _8733 = float4(fa_world_pos, 1.0f);\n        float2 _8752 = float2(dot(_652_fa_ct_vpx, _8733), dot(_652_fa_ct_vpy, _8733)) / max(dot(_652_fa_ct_vpw, _8733), 9.9999997473787516355514526367188e-05f).xx;\n        float _8761;\n        if (_652_fa_ct_a.y > 0.5f)\n        {\n            _8761 = (_8752.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8761 = 0.5f - (_8752.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_8752.x * 0.5f) + 0.5f, _8761) * _652_fa_ct_a.zw), int2(0, 0), int2(_652_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_652_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _652_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_652_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_652_fa_cl_info.x) + int(_652_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_652_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6544;\n    if (fa_lm.z > 0.5f)\n    {\n        _6544 = 0.0f;\n    }\n    else\n    {\n        _6544 = 1.0f - clamp(_652_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _6555 = _6544 < 1.0f;\n    bool _6561;\n    if (_6555)\n    {\n        int param = li;\n        _6561 = fa_light_baked(param);\n    }\n    else\n    {\n        _6561 = _6555;\n    }\n    return _6561 ? _6544 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _720_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _720_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _839 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _852 = (c - (ru * hx)) - p;\n        float3 _858 = ru * (2.0f * hx);\n        float _864 = max(dot(_858, _858), 9.9999999392252902907785028219223e-09f);\n        float _868 = dot(_852, _858);\n        float t = clamp((-_868) / _864, 0.0f, 1.0f);\n        if (_839)\n        {\n            float _883 = dot(r, _858);\n            float _889 = _864 - (_883 * _883);\n            if (abs(_889) > (9.9999997473787516355514526367188e-06f * _864))\n            {\n                t = clamp(((dot(r, _852) * _883) - _868) / _889, 0.0f, 1.0f);\n            }\n        }\n        return (p + _852) + (_858 * t);\n    }\n    float3 q = p;\n    float _921 = dot(r, axis);\n    bool _929;\n    if (_839)\n    {\n        _929 = abs(_921) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _929 = _839;\n    }\n    if (_929)\n    {\n        float _939 = dot(c - p, axis) / _921;\n        if (_939 > 0.0f)\n        {\n            q = p + (r * _939);\n        }\n    }\n    float3 _952 = q - c;\n    float2 xy = float2(dot(_952, ru), dot(_952, uu));\n    if (shape > 0.5f)\n    {\n        float _967 = length(xy);\n        if (_967 > hx)\n        {\n            xy *= (hx / _967);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _601 = abs(d);\n    float _603 = _601.x;\n    float _605 = _601.y;\n    bool _606 = _603 >= _605;\n    bool _614;\n    if (_606)\n    {\n        _614 = _603 >= _601.z;\n    }\n    else\n    {\n        _614 = _606;\n    }\n    int _615;\n    if (_614)\n    {\n        _615 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _629;\n        if (_605 >= _601.z)\n        {\n            _629 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _629 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _615 = _629;\n    }\n    return _615;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _759 = dot(d, right);\n    float _763 = dot(d, up);\n    float _774;\n    if (((_759 * _759) + (_763 * _763)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _774 = atan2(_763, _759) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _774 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_774 - floor(_774)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1005 = fa_light_base(param);\n    bool _1009 = _652_fa_ambient.w > 4.5f;\n    int param_1 = _1005;\n    float4 _1013 = fa_light_texel(param_1);\n    int param_2 = _1005 + 1;\n    float4 _1018 = fa_light_texel(param_2);\n    float _1021 = _1018.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1033 = _1009 && (_1021 > 2.5f);\n    fa_light_is_area = _1033;\n    bool _1035 = _1021 < 0.5f;\n    float3 l;\n    if (_1035)\n    {\n        l = normalize(_1013.xyz);\n        if (_1009)\n        {\n            int param_3 = _1005 + 6;\n            float4 _1049 = fa_light_texel(param_3);\n            if (_1049.z > 0.5f)\n            {\n                int param_4 = _1005 + 4;\n                float4 _1059 = fa_light_texel(param_4);\n                int param_5 = _1005 + 5;\n                float4 _1064 = fa_light_texel(param_5);\n                float2 param_6 = _1049.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1059.xyz) * _1059.w, (-dot(world_pos, _1064.xyz)) * _1064.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1094 = _1013.xyz;\n        float3 _1096 = _1094 - world_pos;\n        float3 to_light = _1096;\n        float _1099 = length(_1096);\n        float reach = _1099;\n        bool front = true;\n        if (_1033)\n        {\n            int param_8 = _1005 + 7;\n            reach = max(_1099 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1005 + 4;\n            float4 _1123 = fa_light_texel(param_9);\n            int param_10 = _1005 + 5;\n            float4 _1128 = fa_light_texel(param_10);\n            int param_11 = _1005 + 6;\n            float4 _1133 = fa_light_texel(param_11);\n            float _1134 = _1133.w;\n            int param_12 = _1005 + 2;\n            float3 _1141 = normalize(fa_light_texel(param_12).xyz);\n            bool _1143 = _1134 > 1.5f;\n            bool _1151;\n            if (!_1143)\n            {\n                _1151 = dot(_1141, to_light) < 0.0f;\n            }\n            else\n            {\n                _1151 = _1143;\n            }\n            front = _1151;\n            float3 r = 0.0f.xxx;\n            float3 _1160 = _652_fa_camera_pos.xyz - world_pos;\n            bool _1164 = dot(n, n) > 0.5f;\n            bool _1172;\n            if (_1164)\n            {\n                _1172 = dot(_1160, _1160) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1172 = _1164;\n            }\n            if (_1172)\n            {\n                r = reflect(-normalize(_1160), normalize(n));\n            }\n            float3 param_13 = _1094;\n            float3 param_14 = _1141;\n            float3 param_15 = _1123.xyz;\n            float3 param_16 = _1128.xyz;\n            float param_17 = _1123.w;\n            float param_18 = _1128.w;\n            float param_19 = _1134;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1208 = length(to_light);\n        dist = _1208;\n        l = to_light / max(_1208, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1222 = reach / max(_1013.w, 0.001000000047497451305389404296875f);\n        float _1228 = clamp(1.0f - (_1222 * _1222), 0.0f, 1.0f);\n        float _1230;\n        if (front)\n        {\n            _1230 = _1228 * _1228;\n        }\n        else\n        {\n            _1230 = 0.0f;\n        }\n        atten = _1230;\n        bool _1241 = _1021 < 2.5f;\n        if ((_1021 > 1.5f) && _1241)\n        {\n            int param_22 = _1005 + 2;\n            float4 _1249 = fa_light_texel(param_22);\n            float _1259 = _1249.w;\n            int param_23 = _1005 + 3;\n            float4 _1264 = fa_light_texel(param_23);\n            float _1265 = _1264.x;\n            float cos_inner = _1265;\n            if (_1265 > 1.5f)\n            {\n                cos_inner = lerp(_1259, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1259, cos_inner, dot(-l, normalize(_1249.xyz)));\n        }\n        if (_1009 && (_1021 < 1.5f))\n        {\n            int param_24 = _1005 + 6;\n            float4 _1289 = fa_light_texel(param_24);\n            if (_1289.z > 0.5f)\n            {\n                float3 _1297 = -to_light;\n                int param_25 = _1005 + 4;\n                int param_26 = _1005 + 5;\n                float3 _1311 = fa_light_texel(param_25).xyz;\n                float3 _1315 = fa_light_texel(param_26).xyz;\n                float3 _1324 = float3(dot(_1297, _1311), dot(_1297, _1315), dot(_1297, cross(_1311, _1315)));\n                float3 param_27 = _1324;\n                int _1328 = fa_cube_face(param_27);\n                int param_28 = _1328;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1355 = float2(dot(_1324, cross(param_29, param_30)), dot(_1324, param_30)) / max(dot(_1324, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1359 = _1328 / 3;\n                float2 param_31 = _1289.xy + (float2(float(_1328 - (_1359 * 3)), float(_1359)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1355.x), 0.5f - (0.5f * _1355.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1005 + 7;\n            float4 _1389 = fa_light_texel(param_33);\n            if (_1389.z > 0.5f)\n            {\n                int param_34 = _1005 + 2;\n                int param_35 = _1005 + 4;\n                int param_36 = _1005 + 5;\n                float2 param_37 = _1389.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1009 && _1241)\n            {\n                int param_42 = _1005 + 6;\n                float4 _1436 = fa_light_texel(param_42);\n                int param_43 = _1005 + 7;\n                float4 _1441 = fa_light_texel(param_43);\n                bool _1444 = _1436.z > 0.5f;\n                bool _1451;\n                if (!_1444)\n                {\n                    _1451 = _1441.z > 0.5f;\n                }\n                else\n                {\n                    _1451 = _1444;\n                }\n                if (_1451)\n                {\n                    int param_44 = _1005 + 2;\n                    float4 _1458 = fa_light_texel(param_44);\n                    float3 _1462 = normalize(_1458.xyz);\n                    int param_45 = _1005 + 4;\n                    float4 _1467 = fa_light_texel(param_45);\n                    int param_46 = _1005 + 5;\n                    float4 _1472 = fa_light_texel(param_46);\n                    if (_1444)\n                    {\n                        float3 _1480 = -to_light;\n                        float _1487 = _1458.w;\n                        float _1503 = 0.5f / max(dot(_1480, _1462) * (sqrt(max(1.0f - (_1487 * _1487), 0.0f)) / max(_1487, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1436.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1480, _1467.xyz) * _1503), 0.5f - (dot(_1480, _1472.xyz) * _1503));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1441.z > 0.5f)\n                    {\n                        float2 param_49 = _1441.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1462;\n                        float3 param_52 = _1467.xyz;\n                        float3 param_53 = _1472.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _9832 = _1018.xyz * atten;\n    if (_1009)\n    {\n        _9832 *= fa_light_tint;\n    }\n    int _1572;\n    if (_1035)\n    {\n        _1572 = 0;\n    }\n    else\n    {\n        _1572 = ((_1021 > 1.5f) && (_1021 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _9843 = { l, _9832, atten, 1.0f, dist, _1572 };\n    return _9843;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2304;\n    if (i == 0)\n    {\n        _2304 = _2314_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2320;\n        if (i == 1)\n        {\n            _2320 = _2314_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2328;\n            if (i == 2)\n            {\n                _2328 = _2314_fa_shadow_split.z;\n            }\n            else\n            {\n                _2328 = _2314_fa_shadow_split.w;\n            }\n            _2320 = _2328;\n        }\n        _2304 = _2320;\n    }\n    return _2304;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2361 = fa_shadow_depth(param, param_1);\n    float _2365;\n    if (conv.x < 0.5f)\n    {\n        _2365 = _2361;\n    }\n    else\n    {\n        _2365 = (conv.y * conv.z) / (conv.z - (_2361 * (conv.z - conv.y)));\n    }\n    return _2365;\n}\n\nfloat fa_shadow_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2411 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2417 = float2(cos(_2411), sin(_2411));\n    float2 dir = _2417;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2426;\n        if (k < 0.0f)\n        {\n            _2426 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2426 = k;\n        }\n        float _2445 = clamp((_2426 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2464 = sqrt((float(i) + 0.5f) * 0.0625f) * _2445;\n            float2 param_3 = uv + (dir * (_2314_fa_shadow_bias.zw * _2464));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2478 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2478 < (zr - (_2464 * plane)))\n            {\n                sum += _2478;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2506 = sum / cnt;\n        float _2516;\n        if (k < 0.0f)\n        {\n            _2516 = (-k) / max(_2506, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2516 = k;\n        }\n        radius = clamp(((max(zr - _2506, 0.0f) * unit) * _2516) / texel_m, 1.5f, 16.0f);\n        dir = _2417;\n    }\n    float lit = 0.0f;\n    int _2542 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2542; i_1++)\n    {\n        float _2561 = sqrt((float(i_1) + 0.5f) / float(_2542)) * radius;\n        float2 param_7 = uv + (dir * (_2314_fa_shadow_bias.zw * _2561));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2561 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2542);\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2607 = max(_2314_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2612 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2618 = sqrt(1.0f - (_2612 * _2612));\n    float _2626 = min(_2618 / max(_2612, 0.20000000298023223876953125f), 4.0f);\n    float _2631;\n    if (_2314_fa_shadow_bias.y > 0.0f)\n    {\n        _2631 = _2314_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2631 = 1.5f * _2314_fa_shadow_info[ci].x;\n    }\n    float4 _2656 = mul(float4(world + (n * (_2631 * _2618)), 1.0f), _2314_fa_shadow_mat[ci]);\n    float _2663 = _2656.x;\n    bool _2666 = _2663 < _2314_fa_shadow_rect[ci].x;\n    bool _2675;\n    if (!_2666)\n    {\n        _2675 = _2663 > _2314_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2675 = _2666;\n    }\n    bool _2684;\n    if (!_2675)\n    {\n        _2684 = _2656.y < _2314_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2684 = _2675;\n    }\n    bool _2693;\n    if (!_2684)\n    {\n        _2693 = _2656.y > _2314_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2693 = _2684;\n    }\n    bool _2700;\n    if (!_2693)\n    {\n        _2700 = _2656.z > 1.0f;\n    }\n    else\n    {\n        _2700 = _2693;\n    }\n    if (_2700)\n    {\n        return -1.0f;\n    }\n    float _2708;\n    if (_2314_fa_shadow_bias.x > 0.0f)\n    {\n        _2708 = _2314_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2708 = 1.5f * _2314_fa_shadow_info[ci].x;\n    }\n    float2 param = _2656.xy;\n    float4 param_1 = _2314_fa_shadow_rect[ci];\n    float param_2 = _2656.z - ((_2708 * (1.0f + (0.5f * _2626))) / _2607);\n    float param_3 = _2314_fa_shadow_info[ci].x;\n    float param_4 = _2607;\n    float param_5 = _2607 * 0.25f;\n    float param_6 = ((_2314_fa_shadow_info[ci].x * min(_2626, 3.0f)) * 0.5f) / _2607;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2314_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2314_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_652_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3086 = int(_2314_fa_shadow_cfg.x + 0.5f);\n    if (_3086 < 1)\n    {\n        return 1.0f;\n    }\n    float _3101 = dot(world - _2314_fa_shadow_eye.xyz, _2314_fa_shadow_fwd.xyz);\n    int param = _3086 - 1;\n    if (_3101 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _3113 = _3086 > 1;\n    bool _3120;\n    if (_3113)\n    {\n        _3120 = _3101 > _2314_fa_shadow_split.x;\n    }\n    else\n    {\n        _3120 = _3113;\n    }\n    if (_3120)\n    {\n        ci = 1;\n    }\n    bool _3124 = _3086 > 2;\n    bool _3131;\n    if (_3124)\n    {\n        _3131 = _3101 > _2314_fa_shadow_split.y;\n    }\n    else\n    {\n        _3131 = _3124;\n    }\n    if (_3131)\n    {\n        ci = 2;\n    }\n    bool _3135 = _3086 > 3;\n    bool _3142;\n    if (_3135)\n    {\n        _3142 = _3101 > _2314_fa_shadow_split.z;\n    }\n    else\n    {\n        _3142 = _3135;\n    }\n    if (_3142)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3153 = min(_3086, 4);\n    float _3194;\n    for (int c = ci; c < _3153; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3173 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3173;\n            break;\n        }\n        if (_3173 < 0.0f)\n        {\n            continue;\n        }\n        s = _3173;\n        ci = c;\n        if (_2314_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3194 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3194 = _2314_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3213 = _2314_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3194, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_3101 - (fa_shadow_split_at(param_7) - _3213)) / _3213, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3245;\n        if ((ci + 1) < _3086)\n        {\n            _3245 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3245 = 1.0f;\n        }\n        s = lerp(s, _3245, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _3353 = _652_fa_ct_b.y > 0.5f;\n    bool _3359;\n    if (_3353)\n    {\n        _3359 = _652_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3359 = _3353;\n    }\n    if (_3359)\n    {\n        float _3373 = dot(_652_fa_ct_fwd.xyz, fa_world_pos) + _652_fa_ct_fwd.w;\n        float4 _3381 = float4(fa_world_pos, 1.0f);\n        float _3387 = dot(_652_fa_ct_vpw, _3381);\n        if (_3387 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3406 = float2(dot(_652_fa_ct_vpx, _3381), dot(_652_fa_ct_vpy, _3381)) / _3387.xx;\n            float _3411 = (_3406.x * 0.5f) + 0.5f;\n            float _3415;\n            if (_652_fa_ct_a.y > 0.5f)\n            {\n                _3415 = (_3406.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3415 = 0.5f - (_3406.y * 0.5f);\n            }\n            bool _3431 = _3411 >= 0.0f;\n            bool _3437;\n            if (_3431)\n            {\n                _3437 = _3411 < 1.0f;\n            }\n            else\n            {\n                _3437 = _3431;\n            }\n            bool _3443;\n            if (_3437)\n            {\n                _3443 = _3415 >= 0.0f;\n            }\n            else\n            {\n                _3443 = _3437;\n            }\n            bool _3449;\n            if (_3443)\n            {\n                _3449 = _3415 < 1.0f;\n            }\n            else\n            {\n                _3449 = _3443;\n            }\n            if (_3449)\n            {\n                float4 _3474 = fa_screen_tex.Load(int3(clamp(int2(float2(_3411, _3415) * _652_fa_ct_a.zw), int2(0, 0), int2(_652_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3477 = _3474.w > 0.5f;\n                bool _3493;\n                if (_3477)\n                {\n                    _3493 = abs(_3373 - _3474.x) <= (((0.00200000009499490261077880859375f * _3373) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3493 = _3477;\n                }\n                if (_3493)\n                {\n                    rt_hit = true;\n                    rt_vis = _3474.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3500 = !rt_hit;\n    bool _3507;\n    if (!_3500)\n    {\n        _3507 = _652_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3507 = _3500;\n    }\n    if (_3507)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3523;\n        if (_652_fa_ct_b.z > 0.5f)\n        {\n            _3523 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3523 = rt_vis;\n        }\n        return _3523;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _3546 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _3549 = _3546.w > 0.5f;\n    bool _3559;\n    if (_3549)\n    {\n        _3559 = abs(d - _3546.x) <= tol;\n    }\n    else\n    {\n        _3559 = _3549;\n    }\n    if (_3559)\n    {\n        best = min(best, mod(floor(_3546.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2766 = _652_fa_pbr.z < 0.5f;\n    bool _2773;\n    if (!_2766)\n    {\n        _2773 = _2314_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2773 = _2766;\n    }\n    if (_2773)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2314_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2786 = fa_light_texel(param);\n    float _2787 = _2786.x;\n    if (_2787 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2796 = int(_2787 + 0.5f);\n    int param_1 = _2796;\n    float4 _2800 = fa_light_texel(param_1);\n    int param_2 = _2796 + 1;\n    float4 _2805 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2808 = _2800.y;\n    if (_2808 > 0.0f)\n    {\n        float _2825 = 1.0f - smoothstep(0.75f * _2808, _2808, length(world - _2314_fa_shadow_eye.xyz));\n        fade = _2825;\n        if (_2825 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2800.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2849 = (_2796 + 2) + (face * 6);\n    int param_4 = _2849;\n    int param_5 = _2849 + 1;\n    int param_6 = _2849 + 3;\n    float4 _2863 = fa_light_texel(param_6);\n    int param_7 = _2849 + 4;\n    float4 _2868 = fa_light_texel(param_7);\n    int param_8 = _2849 + 5;\n    float4 _2873 = fa_light_texel(param_8);\n    float _2885 = _2873.x * max(dot(_2863, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2890 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2913 = clamp(dot(n, _2863.xyz), -1.0f, 1.0f);\n    float _2932 = min(sqrt(1.0f - (_2913 * _2913)) / max(abs(dot(n, world - lpos)) / max(dot(_2863, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _2935 = _2805.y;\n    float _2937;\n    if (_2935 > 0.0f)\n    {\n        _2937 = _2935;\n    }\n    else\n    {\n        _2937 = 1.5f * _2885;\n    }\n    float4 _2957 = float4(world + (n * (_2937 * sqrt(1.0f - (_2890 * _2890)))), 1.0f);\n    float _2961 = dot(_2863, _2957);\n    float _2964 = _2873.y;\n    if (_2961 < _2964)\n    {\n        return 1.0f;\n    }\n    float2 _2979 = float2(dot(fa_light_texel(param_4), _2957), dot(fa_light_texel(param_5), _2957)) / _2961.xx;\n    float _2981 = _2979.x;\n    bool _2984 = _2981 < _2868.x;\n    bool _2993;\n    if (!_2984)\n    {\n        _2993 = _2981 > _2868.z;\n    }\n    else\n    {\n        _2993 = _2984;\n    }\n    bool _3002;\n    if (!_2993)\n    {\n        _3002 = _2979.y < _2868.y;\n    }\n    else\n    {\n        _3002 = _2993;\n    }\n    bool _3011;\n    if (!_3002)\n    {\n        _3011 = _2979.y > _2868.w;\n    }\n    else\n    {\n        _3011 = _3002;\n    }\n    if (_3011)\n    {\n        return 1.0f;\n    }\n    float _3017 = _2805.x;\n    float _3019;\n    if (_3017 > 0.0f)\n    {\n        _3019 = _3017;\n    }\n    else\n    {\n        _3019 = 1.5f * _2885;\n    }\n    float2 param_9 = _2979;\n    float4 param_10 = _2868;\n    float param_11 = _2961 - (_3019 * (1.0f + (0.5f * _2932)));\n    float param_12 = _2885;\n    float param_13 = 1.0f;\n    float param_14 = _2873.z * 0.25f;\n    float param_15 = (_2885 * min(_2932, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _2964, _2873.z);\n    int param_17 = int(_2800.z + 0.5f);\n    float param_18 = _2800.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _3579 = _652_fa_ct_b.w > 0.5f;\n    bool _3585;\n    if (_3579)\n    {\n        _3585 = _652_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3585 = _3579;\n    }\n    bool _3591;\n    if (_3585)\n    {\n        _3591 = _2314_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3591 = _3585;\n    }\n    if (_3591)\n    {\n        int param = (int(_2314_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3603 = fa_light_texel(param);\n        float _3604 = _3603.z;\n        if (_3604 > 0.5f)\n        {\n            traced = true;\n            float _3617 = dot(_652_fa_ct_fwd.xyz, world) + _652_fa_ct_fwd.w;\n            float _3623 = ((0.00200000009499490261077880859375f * _3617) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _3629 = float4(world, 1.0f);\n            float _3634 = dot(_652_fa_ct_vpw, _3629);\n            if (_3634 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3651 = float2(dot(_652_fa_ct_vpx, _3629), dot(_652_fa_ct_vpy, _3629)) / _3634.xx;\n                float _3656 = (_3651.x * 0.5f) + 0.5f;\n                float _3660;\n                if (_652_fa_ct_a.y > 0.5f)\n                {\n                    _3660 = (_3651.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3660 = 0.5f - (_3651.y * 0.5f);\n                }\n                bool _3676 = _3656 >= 0.0f;\n                bool _3682;\n                if (_3676)\n                {\n                    _3682 = _3656 < 1.0f;\n                }\n                else\n                {\n                    _3682 = _3676;\n                }\n                bool _3688;\n                if (_3682)\n                {\n                    _3688 = _3660 >= 0.0f;\n                }\n                else\n                {\n                    _3688 = _3682;\n                }\n                bool _3694;\n                if (_3688)\n                {\n                    _3694 = _3660 < 1.0f;\n                }\n                else\n                {\n                    _3694 = _3688;\n                }\n                if (_3694)\n                {\n                    int2 _3701 = int2(_652_fa_ct_a.zw);\n                    int2 _3712 = clamp(int2(float2(_3656, _3660) * _652_fa_ct_a.zw), int2(0, 0), _3701 - int2(1, 1));\n                    float _3716;\n                    if (_3604 < 1.5f)\n                    {\n                        _3716 = 1.0f;\n                    }\n                    else\n                    {\n                        _3716 = (_3604 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3731 = fa_screen_tex.Load(int3(_3712, 0));\n                    bool _3734 = _3731.w > 0.5f;\n                    bool _3744;\n                    if (_3734)\n                    {\n                        _3744 = abs(_3617 - _3731.x) <= _3623;\n                    }\n                    else\n                    {\n                        _3744 = _3734;\n                    }\n                    if (_3744)\n                    {\n                        best = mod(floor(_3731.z / _3716), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3712 + int2(-1, -1);\n                        int2 param_2 = _3701;\n                        float param_3 = _3617;\n                        float param_4 = _3623;\n                        float param_5 = _3716;\n                        float param_6 = best;\n                        float _3770 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3770;\n                        int2 param_7 = _3712 + int2(0, -1);\n                        int2 param_8 = _3701;\n                        float param_9 = _3617;\n                        float param_10 = _3623;\n                        float param_11 = _3716;\n                        float param_12 = _3770;\n                        float _3785 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3785;\n                        int2 param_13 = _3712 + int2(1, -1);\n                        int2 param_14 = _3701;\n                        float param_15 = _3617;\n                        float param_16 = _3623;\n                        float param_17 = _3716;\n                        float param_18 = _3785;\n                        float _3800 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3800;\n                        int2 param_19 = _3712 + int2(-1, 0);\n                        int2 param_20 = _3701;\n                        float param_21 = _3617;\n                        float param_22 = _3623;\n                        float param_23 = _3716;\n                        float param_24 = _3800;\n                        float _3815 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3815;\n                        int2 param_25 = _3712 + int2(1, 0);\n                        int2 param_26 = _3701;\n                        float param_27 = _3617;\n                        float param_28 = _3623;\n                        float param_29 = _3716;\n                        float param_30 = _3815;\n                        float _3830 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3830;\n                        int2 param_31 = _3712 + int2(-1, 1);\n                        int2 param_32 = _3701;\n                        float param_33 = _3617;\n                        float param_34 = _3623;\n                        float param_35 = _3716;\n                        float param_36 = _3830;\n                        float _3845 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3845;\n                        int2 param_37 = _3712 + int2(0, 1);\n                        int2 param_38 = _3701;\n                        float param_39 = _3617;\n                        float param_40 = _3623;\n                        float param_41 = _3716;\n                        float param_42 = _3845;\n                        float _3860 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3860;\n                        int2 param_43 = _3712 + int2(1, 1);\n                        int2 param_44 = _3701;\n                        float param_45 = _3617;\n                        float param_46 = _3623;\n                        float param_47 = _3716;\n                        float param_48 = _3860;\n                        float _3875 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3875;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _3878 = !traced;\n    bool _3885;\n    if (!_3878)\n    {\n        _3885 = _652_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3885 = _3878;\n    }\n    if (_3885)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _5758 = _652_fa_ct_a.x < 0.5f;\n    bool _5765;\n    if (!_5758)\n    {\n        _5765 = _2314_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _5765 = _5758;\n    }\n    if (_5765)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2314_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _5778 = fa_light_texel(param);\n    float _5779 = _5778.y;\n    float len = _5779;\n    if (_5779 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _5791 = length(world - _652_fa_camera_pos.xyz);\n    float _5800 = 1.0f - smoothstep(0.5f * _652_fa_ct_b.x, _652_fa_ct_b.x, _5791);\n    if (_5800 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _5806 = len;\n    float _5809 = min(_5806, 0.89999997615814208984375f * dist);\n    len = _5809;\n    float _5814 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _5791);\n    float _5819 = _5814 + (0.5f * _5809);\n    float3 _5825 = world + (gn * _5814);\n    float _5827 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _5888;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5842 = (float(k) + _5827) * 0.083333335816860198974609375f;\n        float3 _5850 = _5825 + (l * (_5842 * len));\n        float4 _5856 = float4(_5850, 1.0f);\n        float _5861 = dot(_652_fa_ct_vpw, _5856);\n        if (_5861 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _5879 = float2(dot(_652_fa_ct_vpx, _5856), dot(_652_fa_ct_vpy, _5856)) / _5861.xx;\n        float _5883 = _5879.x * 0.5f;\n        float _5884 = _5883 + 0.5f;\n        if (_652_fa_ct_a.y > 0.5f)\n        {\n            _5888 = (_5879.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _5888 = 0.5f - (_5879.y * 0.5f);\n        }\n        bool _5904 = _5884 < 0.0f;\n        bool _5911;\n        if (!_5904)\n        {\n            _5911 = _5884 >= 1.0f;\n        }\n        else\n        {\n            _5911 = _5904;\n        }\n        bool _5918;\n        if (!_5911)\n        {\n            _5918 = _5888 < 0.0f;\n        }\n        else\n        {\n            _5918 = _5911;\n        }\n        bool _5925;\n        if (!_5918)\n        {\n            _5925 = _5888 >= 1.0f;\n        }\n        else\n        {\n            _5925 = _5918;\n        }\n        if (_5925)\n        {\n            break;\n        }\n        float4 _5949 = fa_screen_tex.Load(int3(clamp(int2(float2(_5884, _5888) * _652_fa_ct_a.zw), int2(0, 0), int2(_652_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_5949.w < 0.5f)\n        {\n            continue;\n        }\n        float _5967 = (dot(_652_fa_ct_fwd.xyz, _5850) + _652_fa_ct_fwd.w) - _5949.x;\n        if ((_5967 > _5814) && (_5967 < _5819))\n        {\n            occ = max(occ, (1.0f - (_5842 * _5842)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_5884, 0.5f - _5883), min(_5888, 1.0f - _5888))));\n        }\n    }\n    return 1.0f - (occ * _5800);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _6629 = fa_baked_keep(param);\n    if (_6629 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _9899 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _9899;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6655 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _9901 = _6655.color;\n    float _9902 = _6655.attenuation;\n    float _9903 = _6655.shadow;\n    bool _6658 = _6655.type == 0;\n    if (_6658 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6655.direction;\n        float _6669 = fa_shadow_factor(param_5, param_6);\n        _9903 = _6669;\n        _9901 *= _6669;\n    }\n    else\n    {\n        bool _6680 = _6655.type != 0;\n        bool _6686;\n        if (_6680)\n        {\n            _6686 = _9902 > 0.0f;\n        }\n        else\n        {\n            _6686 = _6680;\n        }\n        if (_6686)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6655.direction;\n            float _6705 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _9903 = _6705;\n            _9901 *= _6705;\n        }\n    }\n    bool _6715 = _652_fa_ct_a.x > 0.5f;\n    bool _6721;\n    if (_6715)\n    {\n        _6721 = _9902 > 0.0f;\n    }\n    else\n    {\n        _6721 = _6715;\n    }\n    if (_6721)\n    {\n        float _6728;\n        if (_6658)\n        {\n            _6728 = 1000000000.0f;\n        }\n        else\n        {\n            _6728 = _6655._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6655.direction;\n        float param_18 = _6728;\n        float _6746 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _9903 *= _6746;\n        _9901 *= _6746;\n    }\n    float _6759 = _9902;\n    float _6760 = _6759 * _6629;\n    _9902 = _6760;\n    float3 _6764 = _9901;\n    float3 _6765 = _6764 * _6629;\n    _9901 = _6765;\n    LightSample _9918 = { _6655.direction, _6765, _6760, _9903, _6655._distance, _6655.type };\n    return _9918;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _6799 = v - (n * dot(v, n));\n    float3 t = _6799;\n    float _6803 = dot(_6799, _6799);\n    float l2 = _6803;\n    if (_6803 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _6813;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _6813 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _6813 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _6813;\n        l2 = dot(_6813, _6813);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _7200;\n    if ((j == 0) || (j == 7))\n    {\n        _7200 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7210;\n        if ((j == 3) || (j == 4))\n        {\n            _7210 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7210 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7200 = _7210;\n    }\n    float _7231;\n    if ((j == 1) || (j == 2))\n    {\n        _7231 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7240;\n        if ((j == 5) || (j == 6))\n        {\n            _7240 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7240 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7231 = _7240;\n    }\n    return (pc + (ex * _7200)) + (ey * _7231);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _6848 = dot(a, a);\n    float _6852 = dot(b, b);\n    if ((_6848 < 1.0000000195414813782625560981111e-24f) || (_6852 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _6866 = a * rsqrt(_6848);\n    float3 _6871 = b * rsqrt(_6852);\n    float _6875 = dot(_6866, _6871);\n    float _6878 = abs(_6875);\n    float g = (((((((((((0.0416471660137176513671875f * _6878) - 0.1924748718738555908203125f) * _6878) + 0.4179156124591827392578125f) * _6878) - 0.616057217121124267578125f) * _6878) + 0.777722418308258056640625f) * _6878) - 0.999542415142059326171875f) * _6878) + 1.570791721343994140625f;\n    if (_6875 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_6875 * _6875), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_6866, _6871) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _6935 = a.z > 0.0f;\n    bool _6939 = b.z > 0.0f;\n    if (_6935 && _6939)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_6935 != _6939)\n        {\n            float3 _6974 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _6974.z = 0.0f;\n            if (_6935)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _6974;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _6974;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _6974;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _6974;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _7023 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7049 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7075 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7101 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _7023;\n    float3 param_1 = _7049;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7049;\n    float3 param_7 = _7075;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7075;\n    float3 param_13 = _7101;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7101;\n    float3 param_19 = _7023;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _7269 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _7287;\n    for (int k = 0; k < (2 * _7269); k++)\n    {\n        bool _7284 = k >= _7269;\n        if (_7284)\n        {\n            _7287 = k - _7269;\n        }\n        else\n        {\n            _7287 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7269 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7333 = 2 * _7287;\n            int param_4 = _7333 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7333 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7333 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _7370 = _7284.xxxx;\n        float4 param_16 = float4(_7370.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _7370.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _7370.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _7370.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7381 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7284)\n        {\n            float2 _10157 = sum;\n            _10157.y = _10157.y + _7381;\n            sum = _10157;\n        }\n        else\n        {\n            float2 _10160 = sum;\n            _10160.x = _10160.x + _7381;\n            sum = _10160;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7405 = fa_light_base(param);\n    int param_1 = _7405;\n    int param_2 = _7405 + 1;\n    int param_3 = _7405 + 2;\n    int param_4 = _7405 + 4;\n    float4 _7427 = fa_light_texel(param_4);\n    int param_5 = _7405 + 5;\n    float4 _7432 = fa_light_texel(param_5);\n    int param_6 = _7405 + 6;\n    float4 _7437 = fa_light_texel(param_6);\n    float _7438 = _7437.w;\n    float3 _7443 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7445 = _7438 < 1.5f;\n    bool _7452;\n    if (_7445)\n    {\n        _7452 = dot(normalize(fa_light_texel(param_3).xyz), _7443) >= 0.0f;\n    }\n    else\n    {\n        _7452 = _7445;\n    }\n    if (_7452)\n    {\n        return 0.0f.xxx;\n    }\n    bool _7461 = (_7438 > 0.5f) && _7445;\n    float _7465 = _7461 ? 1.0539000034332275390625f : 1.0f;\n    float3 _7468 = _7427.xyz;\n    float _7470 = _7427.w;\n    float3 _7476 = _7432.xyz;\n    float _7478 = _7432.w;\n    float3 up = _7476 * (_7478 * _7465);\n    float _7484;\n    if (_7461)\n    {\n        _7484 = (3.1415927410125732421875f * _7470) * _7470;\n    }\n    else\n    {\n        _7484 = (4.0f * _7470) * _7478;\n    }\n    if (_7438 > 1.5f)\n    {\n        float3 _7510 = cross(_7468, -_7443);\n        float3 perp = _7510;\n        float _7514 = dot(_7510, _7510);\n        float3 _7517;\n        if (_7514 > 1.0000000133514319600180897396058e-10f)\n        {\n            _7517 = perp * rsqrt(_7514);\n        }\n        else\n        {\n            _7517 = _7476;\n        }\n        perp = _7517;\n        up = _7517 * _7478;\n    }\n    float _7538 = max(_7484, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _7548 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _7548;\n    float3 param_10 = n;\n    float3 param_11 = _7443;\n    float3 param_12 = _7548;\n    float3 param_13 = n;\n    float3 param_14 = _7468 * (_7470 * _7465);\n    float3 param_15 = _7548;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _7579 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _7579;\n    float2 param_21 = _7579 + float2(64.0f, 0.0f);\n    float4 _7589 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7438;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _7601 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7601.x) + (((f0 * _7589.x) + ((f90.xxx - f0) * _7589.y)) * _7601.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_7443, _7443)) + _7538) / _7538) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5495 = 1.0f / alpha;\n    return ((2.0f + _5495) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _5495)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _5530 = max(dot(L.nc, l), 0.0f);\n    float _5536 = max(dot(L.nc, h), 0.0f);\n    float _5545 = ((_5536 * _5536) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _5545) * _5545)) * (0.5f / max(lerp((2.0f * _5530) * L.coat_ndv, _5530 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _5530)) * _5530;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _7638;\n    if (L.sheen_on)\n    {\n        _7638 = L.sheen_scale;\n    }\n    else\n    {\n        _7638 = 1.0f;\n    }\n    float3 result = base * (L.keep * _7638);\n    float3 _7651 = normalize(l + v);\n    int param = li;\n    float3 _7662 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _7671 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7651), 0.0f);\n        float param_3 = _7671;\n        float param_4 = ndv;\n        result += ((L.sheen * _7662) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _7671)) * _7671) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _7651;\n        float param_8 = max(dot(v, _7651), 0.0f);\n        result += (_7662 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5398 = tdh / at;\n    float _5402 = bdh / ab;\n    float _5414 = ((_5398 * _5398) + (_5402 * _5402)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _5414) * _5414);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5594 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5673 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _5673) * _5673);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + (((f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f))) * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5594);\n    if (L.sheen_on)\n    {\n        float param_13 = L.sheen_alpha;\n        float param_14 = ndh;\n        float param_15 = ndl;\n        float param_16 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_13, param_14) * fa_v_ashikhmin(param_15, param_16)) * 3.1415927410125732421875f) * _5594));\n    }\n    float3 result = base * (L.keep * ndl);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_17 = L;\n        float3 param_18 = l;\n        float3 param_19 = h;\n        float param_20 = vdh;\n        result += fa_layers_coat(param_17, param_18, param_19, param_20).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _4801 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _4804 = _4801.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_4804 * _4804, exp2((-9.27999973297119140625f) * ndv)) * _4804) + _4801.y)) + _4801.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _4244 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4251 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4258 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4264 = dot(bx.xyz, d);\n    float _4268 = dot(by.xyz, d);\n    float _4272 = dot(bz.xyz, d);\n    float _4278;\n    if (_4264 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4278 = (1.0f - _4244) / _4264;\n    }\n    else\n    {\n        float _4292;\n        if (_4264 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4292 = ((-1.0f) - _4244) / _4264;\n        }\n        else\n        {\n            _4292 = 1000000015047466219876688855040.0f;\n        }\n        _4278 = _4292;\n    }\n    float tx = _4278;\n    float _4309;\n    if (_4268 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4309 = (1.0f - _4251) / _4268;\n    }\n    else\n    {\n        float _4322;\n        if (_4268 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4322 = ((-1.0f) - _4251) / _4268;\n        }\n        else\n        {\n            _4322 = 1000000015047466219876688855040.0f;\n        }\n        _4309 = _4322;\n    }\n    float ty = _4309;\n    float _4338;\n    if (_4272 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4338 = (1.0f - _4258) / _4272;\n    }\n    else\n    {\n        float _4351;\n        if (_4272 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4351 = ((-1.0f) - _4258) / _4272;\n        }\n        else\n        {\n            _4351 = 1000000015047466219876688855040.0f;\n        }\n        _4338 = _4351;\n    }\n    float _4363 = tx;\n    float _4366 = (_4363 > 0.0f) ? _4363 : 1000000015047466219876688855040.0f;\n    tx = _4366;\n    float _4367 = ty;\n    float _4370 = (_4367 > 0.0f) ? _4367 : 1000000015047466219876688855040.0f;\n    ty = _4370;\n    float _4380 = min(_4366, min(_4370, (_4338 > 0.0f) ? _4338 : 1000000015047466219876688855040.0f));\n    if (_4380 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _4396 = (fa_world_pos + (d * _4380)) - posw.xyz;\n    float3 _4401;\n    if (dot(_4396, _4396) > 1.0000000133514319600180897396058e-10f)\n    {\n        _4401 = normalize(_4396);\n    }\n    else\n    {\n        _4401 = d;\n    }\n    return _4401;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _4076;\n    if (lv == 0)\n    {\n        _4076 = 0.0f;\n    }\n    else\n    {\n        _4076 = res + 2.0f;\n    }\n    float _4086;\n    if (lv == 0)\n    {\n        _4086 = 0.0f;\n    }\n    else\n    {\n        _4086 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_4076, _4086)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _4132;\n    if (res > 64.5f)\n    {\n        _4132 = 5.0f;\n    }\n    else\n    {\n        _4132 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4147 = clamp(rough, 0.0f, 1.0f) * (_4132 - 1.0f);\n    int _4154 = int(min(floor(_4147), _4132 - 2.0f));\n    float _4159 = _4147 - float(_4154);\n    float3 param = d;\n    float2 _4163 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4154;\n    float2 param_4 = _4163;\n    float3 _4173 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4159 < 0.00200000009499490261077880859375f)\n    {\n        return _4173;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4154 + 1;\n    float2 param_8 = _4163;\n    return lerp(_4173, fa_probe_level(param_5, param_6, param_7, param_8), _4159.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _4419 = (1.0f - _652_fa_rpa_tile.w) - _652_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _4423 = _4419 > 0.0005000000237487256526947021484375f;\n    bool _4430;\n    if (_4423)\n    {\n        _4430 = _652_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _4430 = _4423;\n    }\n    if (_4430)\n    {\n        float _4436 = rough * rough;\n        float _4467 = 0.60000002384185791015625f * _4436;\n        outc = lerp(lerp(_652_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_652_fa_env_horizon.xyz, _652_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _4436)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _4467, 0.0500000007450580596923828125f + _4467, d.y).xxx), ((_652_fa_env_sky.xyz + _652_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_4436 * 0.60000002384185791015625f).xxx) * _4419;\n    }\n    float4 _4531;\n    float4 _4552;\n    float4 _4566;\n    float4 _4580;\n    float4 _4594;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _652_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _4419;\n        bool _4521;\n        if (_4423)\n        {\n            _4521 = _652_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _4521 = _4423;\n        }\n        bool run = _4521;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4531 = _652_fa_rpa_tile;\n            }\n            else\n            {\n                _4531 = _652_fa_rpb_tile;\n            }\n            origin = _4531.xy;\n            res = _4531.z;\n            wgt = _4531.w;\n            run = _4531.w > 0.0f;\n            if (t == 1)\n            {\n                _4552 = _652_fa_rpa_pos;\n            }\n            else\n            {\n                _4552 = _652_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4566 = _652_fa_rpa_bx;\n            }\n            else\n            {\n                _4566 = _652_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4580 = _652_fa_rpa_by;\n            }\n            else\n            {\n                _4580 = _652_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4594 = _652_fa_rpa_bz;\n            }\n            else\n            {\n                _4594 = _652_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4552;\n                float4 param_2 = _4566;\n                float4 param_3 = _4580;\n                float4 param_4 = _4594;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.aniso != 0.0f)\n    {\n        float3 _5246;\n        if (L.aniso >= 0.0f)\n        {\n            _5246 = L.b;\n        }\n        else\n        {\n            _5246 = L.t;\n        }\n        rn = normalize(lerp(n, cross(cross(_5246, v), _5246), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _5277 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5277.x) + (L.f90.xxx * _5277.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5347 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _5347.x) + _5347.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_652_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_652_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _6071 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _6075 = fa_xm_origin(param_1);\n    float2 _6081 = (uv * _6071) - 0.5f.xx;\n    float2 _6084 = frac(_6081);\n    float2 _6087 = floor(_6081);\n    float2 param_2 = _6071;\n    float2 param_3 = _6075;\n    float2 param_4 = _6087;\n    float2 param_5 = _6071;\n    float2 param_6 = _6075;\n    float2 param_7 = _6087 + float2(1.0f, 0.0f);\n    float2 param_8 = _6071;\n    float2 param_9 = _6075;\n    float2 param_10 = _6087 + float2(0.0f, 1.0f);\n    float2 param_11 = _6071;\n    float2 param_12 = _6075;\n    float2 param_13 = _6087 + 1.0f.xx;\n    float3 _6129 = _6084.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6129), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6129), _6084.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _6148 = max(_652_fa_tr_b.w - 1.0f, 0.0f);\n    float _6152 = clamp(lod, 0.0f, _6148);\n    int _6156 = int(floor(_6152));\n    int param = _6156;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _6166 = float(_6156);\n    float _6167 = _6152 - _6166;\n    bool _6169 = _6167 > 0.001000000047497451305389404296875f;\n    bool _6176;\n    if (_6169)\n    {\n        _6176 = _6166 < _6148;\n    }\n    else\n    {\n        _6176 = _6169;\n    }\n    if (_6176)\n    {\n        int param_2 = _6156 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _6167.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6202 = fa_env_brdf(param, param_1);\n    float3 _6226 = ((1.0f.xxx - clamp((f0 * _6202.x) + (f90.xxx * _6202.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _6226;\n    float _6232 = max(s.thickness, 0.0f);\n    bool _6237 = _6232 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _6237)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _6232);\n    }\n    bool _6262 = _652_fa_tr_a.w > 1.5f;\n    bool _6268;\n    if (_6262)\n    {\n        _6268 = _652_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _6268 = _6262;\n    }\n    bool _6275;\n    if (!_6268)\n    {\n        _6275 = _652_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _6275 = _6268;\n    }\n    if (_6275)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _6290 = float4(fa_world_pos, 1.0f);\n    float _6295 = dot(_652_fa_ct_vpw, _6290);\n    float2 uv0 = 0.5f.xx;\n    if (_6295 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _6313 = float2(dot(_652_fa_ct_vpx, _6290), dot(_652_fa_ct_vpy, _6290)) / _6295.xx;\n        float _6321;\n        if (_652_fa_ct_a.y > 0.5f)\n        {\n            _6321 = (_6313.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6321 = 0.5f - (_6313.y * 0.5f);\n        }\n        uv0 = float2((_6313.x * 0.5f) + 0.5f, _6321);\n    }\n    if (_652_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _6342 = fa_xm_size(param_2);\n        float2 _6350 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _6342);\n        if (fa_screen_tex.Load(int3(int2(_6350), 0)).w > 0.5f)\n        {\n            int _6370 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6393 = abs(dx) > _6370;\n                    bool _6401;\n                    if (!_6393)\n                    {\n                        _6401 = abs(dy) > _6370;\n                    }\n                    else\n                    {\n                        _6401 = _6393;\n                    }\n                    if (_6401)\n                    {\n                        continue;\n                    }\n                    float4 _6422 = fa_screen_tex.Load(int3(int2(clamp(_6350 + float2(float(dx), float(dy)), 0.0f.xx, _6342 - 1.0f.xx)), 0));\n                    if (_6422.w > 0.5f)\n                    {\n                        acc += _6422.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _6226 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_6237)\n    {\n        float4 _6470 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _6232), 1.0f);\n        float _6475 = dot(_652_fa_ct_vpw, _6470);\n        uv = 0.5f.xx;\n        if (_6475 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _6492 = float2(dot(_652_fa_ct_vpx, _6470), dot(_652_fa_ct_vpy, _6470)) / _6475.xx;\n            float _6500;\n            if (_652_fa_ct_a.y > 0.5f)\n            {\n                _6500 = (_6492.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _6500 = 0.5f - (_6492.y * 0.5f);\n            }\n            uv = float2((_6492.x * 0.5f) + 0.5f, _6500);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_652_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2314_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3273 = int(_2314_fa_shadow_cfg.x + 0.5f);\n    float _3283 = dot(world - _2314_fa_shadow_eye.xyz, _2314_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3288 = _3273 > 0;\n    bool _3297;\n    if (_3288)\n    {\n        int param = _3273 - 1;\n        _3297 = _3283 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3297 = _3288;\n    }\n    if (_3297)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3303 = _3273 > 1;\n        bool _3310;\n        if (_3303)\n        {\n            _3310 = _3283 > _2314_fa_shadow_split.x;\n        }\n        else\n        {\n            _3310 = _3303;\n        }\n        if (_3310)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3316 = _3273 > 2;\n        bool _3323;\n        if (_3316)\n        {\n            _3323 = _3283 > _2314_fa_shadow_split.y;\n        }\n        else\n        {\n            _3323 = _3316;\n        }\n        if (_3323)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3329 = _3273 > 3;\n        bool _3336;\n        if (_3329)\n        {\n            _3336 = _3283 > _2314_fa_shadow_split.z;\n        }\n        else\n        {\n            _3336 = _3329;\n        }\n        if (_3336)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    fa_inst_load();\n    float3 _9560 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _9560 = -_9560;\n    }\n    float3 _8874 = normalize(_652_fa_camera_pos.xyz - fa_world_pos);\n    float3 param = fa_world_pos;\n    fa_cluster_begin(param);\n    SurfaceInput _9573 = { fa_world_pos, _9560, fa_world_tangent, fa_uv, fa_vertex_color, _8874, gl_FrontFacing };\n    SurfaceInput param_1 = _9573;\n    Surface _8882 = fa_standard_surface(param_1);\n    float3 _9591 = _8882.albedo;\n    float _9592 = _8882.alpha;\n    float3 _9593 = _8882.normal;\n    float _9594 = _8882.metallic;\n    float _9595 = _8882.roughness;\n    float _9596 = _8882.occlusion;\n    float3 _9597 = _8882.emission;\n    float _9598 = _8882.clearcoat;\n    float _9599 = _8882.clearcoat_roughness;\n    float3 _9600 = _8882.sheen_color;\n    float _9601 = _8882.sheen_roughness;\n    float _9602 = _8882.anisotropy;\n    float _9603 = _8882.anisotropy_rotation;\n    float _9604 = _8882.specular;\n    float _9605 = _8882.ior;\n    float3 _9606 = _8882.specular_color;\n    float _9607 = _8882.transmission;\n    float _9608 = _8882.thickness;\n    float3 _9609 = _8882.attenuation_color;\n    float _9610 = _8882.attenuation_distance;\n    SurfaceInput _9581 = { fa_world_pos, _9560, fa_world_tangent, fa_uv, fa_vertex_color, _8874, gl_FrontFacing };\n    SurfaceInput param_2 = _9581;\n    Surface param_3 = _8882;\n    surface(param_2, param_3);\n    _9591 = param_3.albedo;\n    _9592 = param_3.alpha;\n    _9593 = param_3.normal;\n    _9594 = param_3.metallic;\n    _9595 = param_3.roughness;\n    _9596 = param_3.occlusion;\n    _9597 = param_3.emission;\n    _9598 = param_3.clearcoat;\n    _9599 = param_3.clearcoat_roughness;\n    _9600 = param_3.sheen_color;\n    _9601 = param_3.sheen_roughness;\n    _9602 = param_3.anisotropy;\n    _9603 = param_3.anisotropy_rotation;\n    _9604 = param_3.specular;\n    _9605 = param_3.ior;\n    _9606 = param_3.specular_color;\n    _9607 = param_3.transmission;\n    _9608 = param_3.thickness;\n    _9609 = param_3.attenuation_color;\n    _9610 = param_3.attenuation_distance;\n    float3 param_4 = fa_world_pos;\n    float3 param_5 = _9560;\n    float3 param_6 = param_3.albedo;\n    float3 param_7 = param_3.normal;\n    fa_apply_decals(param_4, param_5, param_6, param_7);\n    _9591 = param_6;\n    _9593 = param_7;\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_652_fa_emissive.w > 0.5f)\n    {\n        result = _9591;\n    }\n    else\n    {\n        float3 _8922 = normalize(_9593);\n        float _8929 = clamp(_9594, 0.0f, 1.0f);\n        float _8933 = clamp(_9595, 0.0500000007450580596923828125f, 1.0f);\n        float _8937 = _8933 * _8933;\n        float _8941 = _8937 * _8937;\n        float _8946 = max(dot(_8922, _8874), 9.9999997473787516355514526367188e-05f);\n        float _8952 = 1.0f - _8929;\n        float _8953 = clamp(_9607, 0.0f, 1.0f) * _8952;\n        float3 _8962 = (_9591 * _8952) * (1.0f - _8953);\n        float3 _8969 = lerp(0.039999999105930328369140625f.xxx, _9591, _8929.xxx);\n        float3 f0 = _8969;\n        SurfaceInput _9589 = { fa_world_pos, _9560, fa_world_tangent, fa_uv, fa_vertex_color, _8874, gl_FrontFacing };\n        SurfaceInput param_8 = _9589;\n        Surface _9692 = { _9591, _9592, _9593, _9594, _9595, _9596, _9597, _9598, _9599, _9600, _9601, _9602, _9603, _9604, _9605, _9606, _9607, _9608, _9609, _9610 };\n        Surface param_9 = _9692;\n        float3 param_10 = _8922;\n        float3 param_11 = _8874;\n        float param_12 = _8929;\n        float param_13 = _8933;\n        float3 param_14 = _8969;\n        FaLayers _8985 = fa_layers_setup(param_8, param_9, param_10, param_11, param_12, param_13, param_14);\n        f0 = param_14;\n        float3 param_15 = _8922;\n        float3 lit = (fa_indirect_diffuse(param_15) * _8962) * _9596;\n        if (_8985.on)\n        {\n            lit *= _8985.base_scale;\n        }\n        int _9007 = fa_cl_ndir + fa_cl_local;\n        float _9072;\n        for (int ln = 0; ln < _9007; ln++)\n        {\n            int param_16 = ln;\n            int _9020 = fa_cl_light(param_16);\n            int param_17 = _9020;\n            if (fa_baked_keep(param_17) <= 0.0f)\n            {\n                continue;\n            }\n            int param_18 = _9020;\n            float3 param_19 = fa_world_pos;\n            float3 param_20 = _9560;\n            LightSample _9036 = fa_light_shadowed(param_18, param_19, param_20);\n            float _9044 = max(dot(_8922, _9036.direction), 0.0f);\n            float _9050 = _9036.attenuation * _9036.shadow;\n            float3 _9055 = normalize(_9036.direction + _8874);\n            float _9060 = max(dot(_8922, _9055), 0.0f);\n            float _9065 = max(dot(_8874, _9055), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_8985.on)\n                {\n                    _9072 = _8985.f90;\n                }\n                else\n                {\n                    _9072 = 1.0f;\n                }\n                int param_21 = _9020;\n                float3 param_22 = fa_world_pos;\n                float3 param_23 = _8922;\n                float3 param_24 = _8874;\n                float3 param_25 = _8962;\n                float3 param_26 = f0;\n                float param_27 = _9072;\n                float param_28 = _8933;\n                float param_29 = _8946;\n                float param_30 = _9050;\n                float3 area = fa_area_shade(param_21, param_22, param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n                if (_8985.on)\n                {\n                    FaLayers param_31 = _8985;\n                    float3 param_32 = area;\n                    int param_33 = _9020;\n                    float3 param_34 = _8922;\n                    float3 param_35 = _8874;\n                    float3 param_36 = _9036.direction;\n                    float param_37 = _8946;\n                    float param_38 = _9050;\n                    area = fa_area_layers(param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_8985.on)\n                {\n                    FaLayers param_39 = _8985;\n                    float3 param_40 = _8962;\n                    float3 param_41 = f0;\n                    float3 param_42 = _8922;\n                    float3 param_43 = _8874;\n                    float3 param_44 = _9036.direction;\n                    float3 param_45 = _9055;\n                    float param_46 = _9044;\n                    float param_47 = _8946;\n                    float param_48 = _9060;\n                    float param_49 = _9065;\n                    float param_50 = _8937;\n                    float param_51 = _8941;\n                    int param_52 = _9020;\n                    lit += (fa_layers_light(param_39, param_40, param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51) * ((fa_light_rgb(param_52) * fa_light_tint) * _9050));\n                }\n                else\n                {\n                    float _9174 = ((_9060 * _9060) * (_8941 - 1.0f)) + 1.0f;\n                    int param_53 = _9020;\n                    lit += (((_8962 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _9065, 5.0f))) * (((_8941 / ((3.1415927410125732421875f * _9174) * _9174)) * (0.5f / max(lerp((2.0f * _9044) * _8946, _9044 + _8946, _8937), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _9044))) * (fa_light_rgb(param_53) * fa_light_tint)) * (_9044 * _9050));\n                }\n            }\n        }\n        FaLayers param_54 = _8985;\n        float3 param_55 = _8922;\n        float3 param_56 = _8874;\n        float3 param_57 = f0;\n        float param_58 = _8933;\n        float param_59 = _9596;\n        lit += fa_layers_ibl(param_54, param_55, param_56, param_57, param_58, param_59);\n        if (_8953 > 0.0f)\n        {\n            float _9253;\n            if (_8985.on)\n            {\n                _9253 = _8985.f90;\n            }\n            else\n            {\n                _9253 = 1.0f;\n            }\n            float _9261;\n            if (_8985.on)\n            {\n                _9261 = _8985.base_scale;\n            }\n            else\n            {\n                _9261 = 1.0f;\n            }\n            Surface _9713 = { _9591, _9592, _9593, _9594, _9595, _9596, _9597, _9598, _9599, _9600, _9601, _9602, _9603, _9604, _9605, _9606, _9607, _9608, _9609, _9610 };\n            Surface param_60 = _9713;\n            float3 param_61 = _8922;\n            float3 param_62 = _8874;\n            float param_63 = _8933;\n            float3 param_64 = f0;\n            float param_65 = _9253;\n            float param_66 = _9261;\n            float param_67 = _8953;\n            float param_68 = fa_tr_blend;\n            float3 _9285 = fa_transmitted(param_60, param_61, param_62, param_63, param_64, param_65, param_66, param_67, param_68);\n            fa_tr_blend = param_68;\n            lit += _9285;\n        }\n        result = lit;\n    }\n    float3 _9292 = result;\n    float3 _9293 = _9292 + _9597;\n    result = _9293;\n    float3 param_69 = _9293;\n    float3 param_70 = fa_world_pos;\n    result = fa_shadow_debug(param_69, param_70);\n    bool _9302 = _652_fa_fog.w > 0.0f;\n    bool _9309;\n    if (!_9302)\n    {\n        _9309 = _652_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _9309 = _9302;\n    }\n    if (_9309)\n    {\n        float3 _9318 = fa_world_pos - _652_fa_camera_pos.xyz;\n        float _9324 = dot(_9318, _652_fa_fog_c.xyz);\n        bool _9328 = _652_fa_fog_c.w > 0.5f;\n        float _9329;\n        if (_9328)\n        {\n            _9329 = _9324;\n        }\n        else\n        {\n            _9329 = length(_9318);\n        }\n        float _9341 = _9329 - _652_fa_fog_b.x;\n        if (_9341 > 0.0f)\n        {\n            float _9350 = _652_fa_fog.w * _9341;\n            float tau = _9350 * _9350;\n            if (_652_fa_fog_b.y > 0.0f)\n            {\n                float _9366;\n                if (_9328)\n                {\n                    _9366 = fa_world_pos.y - (_652_fa_fog_c.y * _9324);\n                }\n                else\n                {\n                    _9366 = _652_fa_camera_pos.y;\n                }\n                float _9387 = lerp(_9366, fa_world_pos.y, clamp(_652_fa_fog_b.x / _9329, 0.0f, 1.0f));\n                float _9391 = fa_world_pos.y - _9387;\n                float _9396 = _9387 - _652_fa_fog_b.z;\n                float _9401 = fa_world_pos.y - _652_fa_fog_b.z;\n                bool _9404 = _9396 <= 0.0f;\n                bool _9405 = !_9404;\n                bool _9411;\n                if (_9405)\n                {\n                    _9411 = _652_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9411 = _9404;\n                }\n                float _9412;\n                if (_9411)\n                {\n                    _9412 = _652_fa_fog_b.y;\n                }\n                else\n                {\n                    _9412 = _652_fa_fog_b.y * exp(-min(_652_fa_fog_b.w * _9396, 80.0f));\n                }\n                bool _9439;\n                if (_9405)\n                {\n                    _9439 = _652_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9439 = _9404;\n                }\n                float _9440;\n                if (_9439)\n                {\n                    _9440 = _652_fa_fog_b.y * _9396;\n                }\n                else\n                {\n                    _9440 = (_652_fa_fog_b.y * (1.0f - exp(-min(_652_fa_fog_b.w * _9396, 80.0f)))) / _652_fa_fog_b.w;\n                }\n                bool _9465 = _9401 <= 0.0f;\n                bool _9472;\n                if (!_9465)\n                {\n                    _9472 = _652_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9472 = _9465;\n                }\n                float _9473;\n                if (_9472)\n                {\n                    _9473 = _652_fa_fog_b.y * _9401;\n                }\n                else\n                {\n                    _9473 = (_652_fa_fog_b.y * (1.0f - exp(-min(_652_fa_fog_b.w * _9401, 80.0f)))) / _652_fa_fog_b.w;\n                }\n                float _9500;\n                if (abs(_9391) < 0.001000000047497451305389404296875f)\n                {\n                    _9500 = _9412;\n                }\n                else\n                {\n                    _9500 = (_9473 - _9440) / _9391;\n                }\n                tau += (_9341 * max(_9500, 0.0f));\n            }\n            result = lerp(result, _652_fa_fog.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _9536 = 1.0f - fa_tr_blend;\n        result /= _9536.xxx;\n        _9592 *= _9536;\n    }\n    fa_frag_color = float4(result, _9592);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_63",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 176,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_160",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 864,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_652",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2314",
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
    "mesh_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _68_lift : packoffset(c0);\n    float _68_fa_pad0 : packoffset(c0.y);\n    float _68_fa_pad1 : packoffset(c0.z);\n    float _68_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _165_fa_view_proj : packoffset(c0);\n    row_major float4x4 _165_fa_light_vp : packoffset(c4);\n    float4 _165_fa_uv_scale : packoffset(c8);\n    float4 _165_fa_time : packoffset(c9);\n    float4 _165_fa_lm_so : packoffset(c10);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _212_fa_joint_rows[192] : packoffset(c0);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nvoid fa_inst_begin()\n{\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights)\n{\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _203 = int((joints[i] * 255.0f) + 0.5f) * 3;\n        r0 += (_212_fa_joint_rows[_203] * weights[i]);\n        r1 += (_212_fa_joint_rows[_203 + 1] * weights[i]);\n        r2 += (_212_fa_joint_rows[_203 + 2] * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _108 = cross(model[1].xyz, model[2].xyz);\n    float _113 = (dot(model[0].xyz, _108) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _414 = { mul(float4(position, 1.0f), model).xyz, (((_108 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _113, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _113), texcoord0 * _165_fa_uv_scale.xy, color, position };\n    return _414;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _68_lift);\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_uv = param_6.uv;\n    fa_vertex_color = param_6.color;\n    gl_Position = mul(float4(param_6.world_pos, 1.0f), _165_fa_view_proj);\n}\n\nvoid vert_main()\n{\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    float4x4 param_2 = mul(fa_skin_matrix(param, param_1), float4x4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3));\n    float3 param_3 = fa_position;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    float2 param_6 = fa_texcoord0;\n    float4 param_7 = fa_color;\n    fa_shade_vertex(param_2, param_3, param_4, param_5, param_6, param_7);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n};\n\nstatic const float _4912[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _652_fa_camera_pos : packoffset(c0);\n    float4 _652_fa_ambient : packoffset(c1);\n    float4 _652_fa_base_color : packoffset(c2);\n    float4 _652_fa_emissive : packoffset(c3);\n    float4 _652_fa_model_emissive : packoffset(c4);\n    float4 _652_fa_pbr : packoffset(c5);\n    float4 _652_fa_maps : packoffset(c6);\n    float4 _652_fa_fog : packoffset(c7);\n    float4 _652_fa_fog_b : packoffset(c8);\n    float4 _652_fa_fog_c : packoffset(c9);\n    float4 _652_fa_counts : packoffset(c10);\n    float4 _652_fa_env_sky : packoffset(c11);\n    float4 _652_fa_env_horizon : packoffset(c12);\n    float4 _652_fa_time : packoffset(c13);\n    float4 _652_fa_cl_vpx : packoffset(c14);\n    float4 _652_fa_cl_vpy : packoffset(c15);\n    float4 _652_fa_cl_vpw : packoffset(c16);\n    float4 _652_fa_cl_fwd : packoffset(c17);\n    float4 _652_fa_cl_grid : packoffset(c18);\n    float4 _652_fa_cl_info : packoffset(c19);\n    float4 _652_fa_layers_a : packoffset(c20);\n    float4 _652_fa_layers_b : packoffset(c21);\n    float4 _652_fa_layers_c : packoffset(c22);\n    float4 _652_fa_layers_d : packoffset(c23);\n    float4 _652_fa_ct_a : packoffset(c24);\n    float4 _652_fa_ct_b : packoffset(c25);\n    float4 _652_fa_ct_vpx : packoffset(c26);\n    float4 _652_fa_ct_vpy : packoffset(c27);\n    float4 _652_fa_ct_vpw : packoffset(c28);\n    float4 _652_fa_ct_fwd : packoffset(c29);\n    float4 _652_fa_tr_a : packoffset(c30);\n    float4 _652_fa_tr_b : packoffset(c31);\n    float4 _652_fa_probe_sh[9] : packoffset(c32);\n    float4 _652_fa_atlas : packoffset(c41);\n    float4 _652_fa_rpa_tile : packoffset(c42);\n    float4 _652_fa_rpa_pos : packoffset(c43);\n    float4 _652_fa_rpa_bx : packoffset(c44);\n    float4 _652_fa_rpa_by : packoffset(c45);\n    float4 _652_fa_rpa_bz : packoffset(c46);\n    float4 _652_fa_rpb_tile : packoffset(c47);\n    float4 _652_fa_rpb_pos : packoffset(c48);\n    float4 _652_fa_rpb_bx : packoffset(c49);\n    float4 _652_fa_rpb_by : packoffset(c50);\n    float4 _652_fa_rpb_bz : packoffset(c51);\n    float4 _652_fa_gi : packoffset(c52);\n    float4 _652_fa_gi_px : packoffset(c53);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2314_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2314_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2314_fa_shadow_info[4] : packoffset(c20);\n    float4 _2314_fa_shadow_split : packoffset(c24);\n    float4 _2314_fa_shadow_cfg : packoffset(c25);\n    float4 _2314_fa_shadow_bias : packoffset(c26);\n    float4 _2314_fa_shadow_eye : packoffset(c27);\n    float4 _2314_fa_shadow_fwd : packoffset(c28);\n    float4 _2314_fa_shadow_lcfg : packoffset(c29);\n};\n\nTexture2D<float4> fa_light_tex : register(t8);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t9);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t11);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t12);\nTexture2D<float4> fa_probe_atlas : register(t7);\nTexture2D<float4> height : register(t6);\nSamplerState height_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t10);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1590 = _652_fa_cl_info.x < 0.0f;\n    bool _1597;\n    if (!_1590)\n    {\n        _1597 = _652_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1597 = _1590;\n    }\n    bool _1605;\n    if (!_1597)\n    {\n        _1605 = _652_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1605 = _1597;\n    }\n    bool _1612;\n    if (!_1605)\n    {\n        _1612 = _652_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1612 = _1605;\n    }\n    bool _1619;\n    if (!_1612)\n    {\n        _1619 = _652_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1619 = _1612;\n    }\n    if (_1619)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1629 = float4(world_pos, 1.0f);\n    float _1635 = dot(_652_fa_cl_vpw, _1629);\n    if (!(_1635 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1657 = float2(dot(_652_fa_cl_vpx, _1629), dot(_652_fa_cl_vpy, _1629)) / _1635.xx;\n    int _1661 = int(_652_fa_cl_grid.x);\n    int _1665 = int(_652_fa_cl_grid.y);\n    int param = (int(_652_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_652_fa_cl_fwd.xyz, world_pos) + _652_fa_cl_fwd.w, _652_fa_cl_grid.w) / _652_fa_cl_grid.w) * _652_fa_cl_grid.z)), 0, int(_652_fa_cl_info.y) - 1) * _1665) + clamp(int(floor(((_1657.y * 0.5f) + 0.5f) * _652_fa_cl_grid.y)), 0, _1665 - 1)) * _1661)) + clamp(int(floor(((_1657.x * 0.5f) + 0.5f) * _652_fa_cl_grid.x)), 0, _1661 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1741 = fa_cluster_texel(param);\n    return int2(int(_1741.x), int(_1741.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _6574 = dot(_652_fa_ct_fwd.xyz, world_pos) + _652_fa_ct_fwd.w;\n    float _6577 = fwidth(_6574);\n    bool _6580 = _652_fa_ct_b.y > 0.5f;\n    bool _6587;\n    if (!_6580)\n    {\n        _6587 = _652_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _6587 = _6580;\n    }\n    if (_6587)\n    {\n        fa_rt_slope = min(1.5f * _6577, 0.100000001490116119384765625f * _6574);\n    }\n    fa_cl_ndir = int(_652_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6603 = fa_cluster_lookup(param);\n    fa_cl_slot = _6603.x;\n    fa_cl_local = _6603.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _7776 = fa_linear_to_srgb(param);\n        c = _7776;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _7784 = fa_srgb_to_linear(param_1);\n            c = _7784;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _535;\n    if (i.front_facing)\n    {\n        _535 = i.world_normal;\n    }\n    else\n    {\n        _535 = -i.world_normal;\n    }\n    float3 _559 = normalize(i.world_tangent.xyz - (_535 * dot(_535, i.world_tangent.xyz)));\n    float3 _586 = normalize(((_559 * m.x) + ((cross(_535, _559) * i.world_tangent.w) * m.y)) + (_535 * m.z));\n    float3 _589;\n    if (i.front_facing)\n    {\n        _589 = _586;\n    }\n    else\n    {\n        _589 = -_586;\n    }\n    return _589;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _652_fa_env_horizon.w);\n    float param = _652_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _7816 = fa_tex_fix(param_2, param_3);\n    float4 _10174 = base_t;\n    _10174.x = _7816.x;\n    _10174.y = _7816.y;\n    _10174.z = _7816.z;\n    base_t = _10174;\n    float4 _7830 = (_10174 * _652_fa_base_color) * i.vertex_color;\n    float3 _9921 = i.world_normal;\n    if (_652_fa_maps.z > 0.5f)\n    {\n        float param_4 = _652_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _652_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _7864 = fa_tex_fix(param_6, param_7);\n        float3 _7867 = (_7864 * 2.0f) - 1.0f.xxx;\n        float2 _7872 = _7867.xy * _652_fa_maps.x;\n        float3 _10182 = _7867;\n        _10182.x = _7872.x;\n        _10182.y = _7872.y;\n        SurfaceInput param_8 = i;\n        float3 param_9 = _10182;\n        _9921 = fa_tangent_normal(param_8, param_9);\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _652_fa_env_horizon.w);\n    float param_10 = _652_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _7902 = fa_tex_fix(param_12, param_13);\n    float4 _10185 = mrt;\n    _10185.x = _7902.x;\n    _10185.y = _7902.y;\n    _10185.z = _7902.z;\n    mrt = _10185;\n    float4 _7932 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _652_fa_env_horizon.w);\n    float param_14 = _652_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _7932.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _7943 = fa_tex_fix(param_16, param_17);\n    float param_18 = _652_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _652_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _7975 = fa_tex_fix(param_20, param_21);\n    float _9926 = _652_fa_layers_a.x;\n    float _9927 = _652_fa_layers_a.y;\n    float _9930 = _652_fa_layers_a.z;\n    float _9929 = _652_fa_layers_b.w;\n    float _9932 = _652_fa_layers_c.x;\n    if (_652_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_652_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _9926 *= _7943.y;\n            _9927 *= _7943.z;\n            _9929 *= _7932.w;\n        }\n        if (_652_fa_layers_c.z > 1.5f)\n        {\n            _9930 *= mrt.x;\n            _9932 *= mrt.w;\n        }\n    }\n    Surface _9959 = { _7830.xyz, _7830.w, _9921, clamp(_652_fa_pbr.x * _7902.z, 0.0f, 1.0f), clamp(_652_fa_pbr.y * _7902.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_652_fa_maps.y * (_7943.x - 1.0f)), _652_fa_emissive.xyz + (_652_fa_model_emissive.xyz * _7975), _9926, _9927, _652_fa_layers_b.xyz, _9929, _9930, _652_fa_layers_a.w, _9932, _652_fa_layers_c.y, _652_fa_layers_d.xyz, _652_fa_tr_a.x, _652_fa_tr_a.y, _652_fa_tr_b.xyz, _652_fa_tr_a.z };\n    return _9959;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.albedo *= lerp(0.5f, 1.0f, height.Sample(height_smp, i.uv).x);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1821 = rect.zw - rect.xy;\n    float2 _1825 = _1821 * atlas;\n    float2 _1829 = ddx * _1825;\n    float2 _1833 = ddy * _1825;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1821), clamp(0.5f * log2(max(max(dot(_1829, _1829), dot(_1833, _1833)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1866 = _652_fa_counts.y < 0.5f;\n    bool _1873;\n    if (!_1866)\n    {\n        _1873 = _652_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1873 = _1866;\n    }\n    if (_1873)\n    {\n        return;\n    }\n    float3 _1879 = ddx(world_pos);\n    float3 _1882 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1886 = fa_cluster_texel(param);\n    int _1890 = int(_1886.w);\n    if (_1890 < 1)\n    {\n        return;\n    }\n    int _1900 = int(_652_fa_counts.y + 0.5f);\n    int param_1 = _1900;\n    float4 _1904 = fa_light_texel(param_1);\n    float2 _1907 = _1904.yz;\n    int _1911 = int(_1904.w);\n    int param_2 = _1900 + 1;\n    float4 _1916 = fa_light_texel(param_2);\n    float _1917 = _1916.x;\n    int _1923 = int(_652_fa_counts.w + 0.5f) - 1;\n    int _1927 = int(_1886.z);\n    float3 _2192;\n    for (int k = 0; k < _1890; k++)\n    {\n        int _1940 = _1927 + k;\n        int param_3 = _1911 + (_1940 >> 2);\n        int _1957 = (_1900 + 2) + (int(fa_light_texel(param_3)[_1940 & 3]) * 7);\n        int param_4 = _1957 + 6;\n        float4 _1962 = fa_light_texel(param_4);\n        if (((int(_1962.w + 0.5f) >> _1923) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1957;\n        float4 _1977 = fa_light_texel(param_5);\n        int param_6 = _1957 + 1;\n        float4 _1982 = fa_light_texel(param_6);\n        int param_7 = _1957 + 2;\n        float4 _1987 = fa_light_texel(param_7);\n        float3 _1990 = _1977.xyz;\n        float _1995 = dot(_1990, world_pos) + _1977.w;\n        float3 _1997 = _1982.xyz;\n        float _2002 = dot(_1997, world_pos) + _1982.w;\n        float3 _2004 = _1987.xyz;\n        float _2009 = dot(_2004, world_pos) + _1987.w;\n        bool _2014 = abs(_1995) > 0.5f;\n        bool _2022;\n        if (!_2014)\n        {\n            _2022 = abs(_2002) > 0.5f;\n        }\n        else\n        {\n            _2022 = _2014;\n        }\n        bool _2030;\n        if (!_2022)\n        {\n            _2030 = abs(_2009) > 0.5f;\n        }\n        else\n        {\n            _2030 = _2022;\n        }\n        if (_2030)\n        {\n            continue;\n        }\n        float _2045 = clamp(dot(geo_normal, normalize(_2004)) * _1962.z, 0.0f, 1.0f);\n        if (_2045 <= 0.0f)\n        {\n            continue;\n        }\n        float _2065 = (clamp((0.5f - abs(_2009)) * 10.0f, 0.0f, 1.0f) * _2045) * _1962.x;\n        float2 _2073 = float2(_1995 + 0.5f, 0.5f - _2002);\n        float2 _2083 = float2(dot(_1990, _1879), dot(_1997, _1879));\n        float2 _2093 = float2(dot(_1990, _1882), dot(_1997, _1882));\n        int param_8 = _1957 + 5;\n        float4 _2098 = fa_light_texel(param_8);\n        int param_9 = _1957 + 3;\n        float4 _2103 = fa_light_texel(param_9);\n        int param_10 = _1957 + 4;\n        float4 _2108 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2098.xyz;\n        bool _2118 = _2103.z > _2103.x;\n        if (_2118)\n        {\n            float4 param_11 = _2103;\n            float2 param_12 = _2073;\n            float2 param_13 = _1907;\n            float2 param_14 = _2083;\n            float2 param_15 = _2093;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1917 > 0.5f) && (_1917 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2144 = fa_dc_to_linear(param_16);\n                float4 _10009 = tx;\n                _10009.x = _2144.x;\n                _10009.y = _2144.y;\n                _10009.z = _2144.z;\n                tx = _10009;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2065 * tex_a) * _2098.w, 0.0f, 1.0f).xxx);\n        if (_2108.z > _2108.x)\n        {\n            float4 param_17 = _2108;\n            float2 param_18 = _2073;\n            float2 param_19 = _1907;\n            float2 param_20 = _2083;\n            float2 param_21 = _2093;\n            float4 _2188 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1917 > 1.5f)\n            {\n                float3 param_22 = _2188.xyz;\n                float3 _2198 = fa_dc_to_srgb(param_22);\n                _2192 = _2198;\n            }\n            else\n            {\n                _2192 = _2188.xyz;\n            }\n            float3 _2207 = (_2192 * 2.0f) - 1.0f.xxx;\n            float2 _2212 = _2207.xy * _1962.y;\n            float3 _2234 = (normalize(_1990) * _2212.x) + (normalize(_1997) * _2212.y);\n            float3 _2237 = normalize(normal);\n            normal = normalize(lerp(_2237, normalize((_2237 * max(_2207.z, 0.0500000007450580596923828125f)) + (_2234 - (_2237 * dot(_2237, _2234)))), clamp(_2065 * (_2118 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4837 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _4845 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _4848 = int(_4837);\n    int _4851 = int(_4845);\n    float _4861 = _4845 - float(_4851);\n    int _4916 = (_4848 * 9) + _4851;\n    int _4936 = ((_4848 + 1) * 9) + _4851;\n    return lerp(lerp(_4912[_4916], _4912[_4916 + 1], _4861), lerp(_4912[_4936], _4912[_4936 + 1], _4861), _4837 - float(_4848));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _9844 = false;\n    float _9845 = 1.0f;\n    float _9846 = 1.0f;\n    float _9847 = 1.0f;\n    float _9848 = 0.0f;\n    float _9849 = 0.0f;\n    float _9850 = 0.0f;\n    float _9851 = 0.0f;\n    float _9853 = 1.0f;\n    bool _9854 = false;\n    float3 _9855 = 0.0f.xxx;\n    float _9856 = 1.0f;\n    float _9857 = 1.0f;\n    float _9858 = 1.0f;\n    float _9859 = 0.0f;\n    float _9860 = 0.0f;\n    float3 _9861 = float3(1.0f, 0.0f, 0.0f);\n    float3 _9862 = float3(0.0f, 0.0f, 1.0f);\n    float _9863 = 1.0f;\n    float _9864 = 1.0f;\n    float _4986 = clamp(s.specular, 0.0f, 1.0f);\n    float _4990 = clamp(s.ior, 1.0f, 3.0f);\n    bool _4995 = (_4986 != 1.0f) || (_4990 != 1.5f);\n    bool _5004;\n    if (!_4995)\n    {\n        _5004 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _5004 = _4995;\n    }\n    if (_5004)\n    {\n        float _5012 = (_4990 - 1.0f) / (_4990 + 1.0f);\n        f0 = lerp(min((_5012 * _5012).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _4986, s.albedo, metallic.xxx);\n        _9845 = lerp(_4986, 1.0f, metallic);\n        _9844 = true;\n    }\n    float _5039 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_5039 > 0.0f)\n    {\n        float _5047 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _9848 = _5039;\n        _9849 = _5047;\n        float _5054 = _5047 * _5047;\n        _9850 = _5054;\n        _9851 = _5054 * _5054;\n        float _5066 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _9853 = _5066;\n        _9846 = 1.0f - (_5039 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5066, 0.0f, 1.0f), 5.0f))));\n        _9844 = true;\n    }\n    float3 _5085 = max(s.sheen_color, 0.0f.xxx);\n    float _5094 = max(_5085.x, max(_5085.y, _5085.z));\n    if (_5094 > 0.0f)\n    {\n        float _5102 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _9854 = true;\n        _9855 = _5085;\n        _9856 = _5102;\n        _9857 = _5102 * _5102;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _5102;\n        float _5119 = fa_sheen_albedo(param, param_1);\n        _9859 = _5119;\n        _9858 = 1.0f - min(_5094 * _5119, 1.0f);\n        _9844 = true;\n    }\n    _9847 = _9846 * _9858;\n    float _5138 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5138 != 0.0f)\n    {\n        float3 _5153 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5153;\n        if (dot(_5153, _5153) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5165 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5165.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5165.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5165.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5169 = t;\n        float3 _5170 = normalize(_5169);\n        t = _5170;\n        float3 _5195 = normalize((_5170 * cos(s.anisotropy_rotation)) + ((cross(n, _5170) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _9861 = _5195;\n        _9862 = cross(n, _5195);\n        float _5205 = roughness * roughness;\n        float _5211 = lerp(_5205, 1.0f, _5138 * _5138);\n        bool _5213 = _5138 > 0.0f;\n        _9863 = _5213 ? _5211 : _5205;\n        _9864 = _5213 ? _5205 : _5211;\n        _9860 = _5138;\n        _9844 = true;\n    }\n    FaLayers _9886 = { _9844, _9845, _9846, _9847, _9848, _9849, _9850, _9851, i.world_normal, _9853, _9854, _9855, _9856, _9857, _9858, _9859, _9860, _9861, _9862, _9863, _9864 };\n    return _9886;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4063_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4063_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_652_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4004 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4004;\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _4650 = (1.0f - _652_fa_rpa_tile.w) - _652_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _4655 = _652_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_4650 > 0.0005000000237487256526947021484375f)\n    {\n        if (_4655)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _652_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4650;\n            }\n        }\n        else\n        {\n            amb = _652_fa_ambient.xyz * _4650;\n        }\n    }\n    bool _4706 = _652_fa_rpa_tile.w > 0.0f;\n    if (_4706)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _652_fa_rpa_tile.xy;\n            float param_4 = _652_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _652_fa_rpa_tile.w);\n        }\n    }\n    bool _4737 = _652_fa_rpb_tile.w > 0.0f;\n    if (_4737)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _652_fa_rpb_tile.xy;\n            float param_7 = _652_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _652_fa_rpb_tile.w);\n        }\n    }\n    if ((_4655 || _4706) || _4737)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _4024 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _4027 = _4024.x;\n    float _4029 = _4024.z;\n    float2 e = float2(_4027, _4029);\n    if (_4024.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_4029)) * ((_4027 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_4027)) * ((_4029 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _8085 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _8090 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _8095 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _8100 = fa_light_texel(param_3);\n    bool _8103 = _8100.z < 0.5f;\n    bool _8111;\n    if (!_8103)\n    {\n        _8111 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _8111 = _8103;\n    }\n    if (_8111)\n    {\n        return 0.0f.xxx;\n    }\n    float _8118 = max(_8085.w, 9.9999997473787516355514526367188e-05f);\n    float3 _8121 = _8090.xyz;\n    float3 _8125 = _8085.xyz;\n    float3 _8129 = (fa_world_pos - _8125) / _8118.xxx;\n    float3 _8138 = min(_8129 + 0.5f.xxx, (_8121 - 0.5f.xxx) - _8129);\n    float _8147 = min(_8138.x, min(_8138.y, _8138.z));\n    if (!(_8147 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8162 = _8121 - 1.0f.xxx;\n    float3 _8163 = clamp(_8129, 0.0f.xxx, _8162);\n    float3 _8171 = min(floor(_8163), max(_8121 - 2.0f.xxx, 0.0f.xxx));\n    float3 _8175 = _8163 - _8171;\n    float3 _8186 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _8118));\n    int _8191 = int(_8095.y + 0.5f);\n    float _8196 = 0.3257350027561187744140625f * n.y;\n    float _8200 = 0.3257350027561187744140625f * n.z;\n    float _8204 = 0.3257350027561187744140625f * n.x;\n    float _8211 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _8218 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _8227 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _8234 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _8247 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _8254 = 8 + int(_8100.w);\n    float _8281;\n    float _8294;\n    float _8308;\n    for (int k = 0; k < _8254; k++)\n    {\n        float _8267 = float(k & 1);\n        float _8271 = float((k >> 1) & 1);\n        float _8275 = float((k >> 2) & 1);\n        if (_8267 > 0.5f)\n        {\n            _8281 = _8175.x;\n        }\n        else\n        {\n            _8281 = 1.0f - _8175.x;\n        }\n        if (_8271 > 0.5f)\n        {\n            _8294 = _8175.y;\n        }\n        else\n        {\n            _8294 = 1.0f - _8175.y;\n        }\n        if (_8275 > 0.5f)\n        {\n            _8308 = _8175.z;\n        }\n        else\n        {\n            _8308 = 1.0f - _8175.z;\n        }\n        float _8318 = (_8281 * _8294) * _8308;\n        if (!(_8318 > 0.0f))\n        {\n            continue;\n        }\n        float3 _8331 = min(_8171 + float3(_8267, _8271, _8275), _8162);\n        int _8351 = int(((_8095.x + _8331.x) + (_8090.x * (_8331.y + (_8090.y * _8331.z)))) + 0.5f);\n        float2 _8366 = float2(float(_8351 % _8191) * 10.0f, 1024.0f + (float(_8351 / _8191) * 11.0f));\n        float2 param_4 = _8366 + float2(9.5f, 10.5f);\n        float4 _8374 = fa_gi_fetch(param_4);\n        bool _8377 = _8374.y < 0.5f;\n        bool _8386;\n        if (!_8377)\n        {\n            _8386 = _8374.x > _8100.y;\n        }\n        else\n        {\n            _8386 = _8377;\n        }\n        if (_8386)\n        {\n            continue;\n        }\n        float3 _8398 = _8186 - (_8125 + (_8331 * _8118));\n        float _8401 = length(_8398);\n        float3 _8407 = _8398 / max(_8401, 9.9999997473787516355514526367188e-05f).xxx;\n        float _8417 = max(9.9999997473787516355514526367188e-05f, (dot(-_8407, n) + 1.0f) * 0.5f);\n        float w = _8318 * (_8417 * _8417);\n        float3 param_5 = _8407;\n        float2 param_6 = (_8366 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _8436 = fa_gi_fetch(param_6);\n        float _8443 = _8401 / max(_8095.z, 9.9999997473787516355514526367188e-05f);\n        float _8446 = _8436.x;\n        if (_8443 > _8446)\n        {\n            float _8459 = max(_8436.y - (_8446 * _8446), 0.0f);\n            float _8464 = _8443 - _8446;\n            float _8473 = _8459 / max(_8459 + (_8464 * _8464), 9.9999999600419720025001879548654e-13f);\n            w *= ((_8473 * _8473) * _8473);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _8366 + float2(0.5f, 10.5f);\n        float2 param_8 = _8366 + float2(1.5f, 10.5f);\n        float2 param_9 = _8366 + float2(2.5f, 10.5f);\n        float2 param_10 = _8366 + float2(3.5f, 10.5f);\n        float2 param_11 = _8366 + float2(4.5f, 10.5f);\n        float2 param_12 = _8366 + float2(5.5f, 10.5f);\n        float2 param_13 = _8366 + float2(6.5f, 10.5f);\n        float2 param_14 = _8366 + float2(7.5f, 10.5f);\n        float2 param_15 = _8366 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _8196)) + (fa_gi_fetch(param_9).xyz * _8200)) + (fa_gi_fetch(param_10).xyz * _8204)) + (fa_gi_fetch(param_11).xyz * _8211)) + (fa_gi_fetch(param_12).xyz * _8218)) + (fa_gi_fetch(param_13).xyz * _8227)) + (fa_gi_fetch(param_14).xyz * _8234)) + (fa_gi_fetch(param_15).xyz * _8247)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_8147 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _8598;\n    if (_652_fa_gi.z > 0.5f)\n    {\n        _8598 = _8100.x;\n    }\n    else\n    {\n        _8598 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_8095.w * _8598);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    float3 _8622 = normalize(_652_fa_camera_pos.xyz - fa_world_pos);\n    int _8627 = int(_652_fa_gi.x + 0.5f);\n    int _8632 = int(_652_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _8632) && (k < 8); k++)\n    {\n        int param = _8627 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _8622;\n        float3 _8657 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _8662 = param_3 * left;\n        acc += (_8657 * _8662);\n        left -= _8662;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_652_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _8691 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _8691;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_652_fa_gi_px.x > 0.5f)\n    {\n        float4 _8733 = float4(fa_world_pos, 1.0f);\n        float2 _8752 = float2(dot(_652_fa_ct_vpx, _8733), dot(_652_fa_ct_vpy, _8733)) / max(dot(_652_fa_ct_vpw, _8733), 9.9999997473787516355514526367188e-05f).xx;\n        float _8761;\n        if (_652_fa_ct_a.y > 0.5f)\n        {\n            _8761 = (_8752.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8761 = 0.5f - (_8752.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_8752.x * 0.5f) + 0.5f, _8761) * _652_fa_ct_a.zw), int2(0, 0), int2(_652_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_652_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _652_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_652_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_652_fa_cl_info.x) + int(_652_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_652_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6544;\n    if (fa_lm.z > 0.5f)\n    {\n        _6544 = 0.0f;\n    }\n    else\n    {\n        _6544 = 1.0f - clamp(_652_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _6555 = _6544 < 1.0f;\n    bool _6561;\n    if (_6555)\n    {\n        int param = li;\n        _6561 = fa_light_baked(param);\n    }\n    else\n    {\n        _6561 = _6555;\n    }\n    return _6561 ? _6544 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _720_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _720_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _839 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _852 = (c - (ru * hx)) - p;\n        float3 _858 = ru * (2.0f * hx);\n        float _864 = max(dot(_858, _858), 9.9999999392252902907785028219223e-09f);\n        float _868 = dot(_852, _858);\n        float t = clamp((-_868) / _864, 0.0f, 1.0f);\n        if (_839)\n        {\n            float _883 = dot(r, _858);\n            float _889 = _864 - (_883 * _883);\n            if (abs(_889) > (9.9999997473787516355514526367188e-06f * _864))\n            {\n                t = clamp(((dot(r, _852) * _883) - _868) / _889, 0.0f, 1.0f);\n            }\n        }\n        return (p + _852) + (_858 * t);\n    }\n    float3 q = p;\n    float _921 = dot(r, axis);\n    bool _929;\n    if (_839)\n    {\n        _929 = abs(_921) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _929 = _839;\n    }\n    if (_929)\n    {\n        float _939 = dot(c - p, axis) / _921;\n        if (_939 > 0.0f)\n        {\n            q = p + (r * _939);\n        }\n    }\n    float3 _952 = q - c;\n    float2 xy = float2(dot(_952, ru), dot(_952, uu));\n    if (shape > 0.5f)\n    {\n        float _967 = length(xy);\n        if (_967 > hx)\n        {\n            xy *= (hx / _967);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _601 = abs(d);\n    float _603 = _601.x;\n    float _605 = _601.y;\n    bool _606 = _603 >= _605;\n    bool _614;\n    if (_606)\n    {\n        _614 = _603 >= _601.z;\n    }\n    else\n    {\n        _614 = _606;\n    }\n    int _615;\n    if (_614)\n    {\n        _615 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _629;\n        if (_605 >= _601.z)\n        {\n            _629 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _629 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _615 = _629;\n    }\n    return _615;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _759 = dot(d, right);\n    float _763 = dot(d, up);\n    float _774;\n    if (((_759 * _759) + (_763 * _763)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _774 = atan2(_763, _759) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _774 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_774 - floor(_774)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1005 = fa_light_base(param);\n    bool _1009 = _652_fa_ambient.w > 4.5f;\n    int param_1 = _1005;\n    float4 _1013 = fa_light_texel(param_1);\n    int param_2 = _1005 + 1;\n    float4 _1018 = fa_light_texel(param_2);\n    float _1021 = _1018.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1033 = _1009 && (_1021 > 2.5f);\n    fa_light_is_area = _1033;\n    bool _1035 = _1021 < 0.5f;\n    float3 l;\n    if (_1035)\n    {\n        l = normalize(_1013.xyz);\n        if (_1009)\n        {\n            int param_3 = _1005 + 6;\n            float4 _1049 = fa_light_texel(param_3);\n            if (_1049.z > 0.5f)\n            {\n                int param_4 = _1005 + 4;\n                float4 _1059 = fa_light_texel(param_4);\n                int param_5 = _1005 + 5;\n                float4 _1064 = fa_light_texel(param_5);\n                float2 param_6 = _1049.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1059.xyz) * _1059.w, (-dot(world_pos, _1064.xyz)) * _1064.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1094 = _1013.xyz;\n        float3 _1096 = _1094 - world_pos;\n        float3 to_light = _1096;\n        float _1099 = length(_1096);\n        float reach = _1099;\n        bool front = true;\n        if (_1033)\n        {\n            int param_8 = _1005 + 7;\n            reach = max(_1099 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1005 + 4;\n            float4 _1123 = fa_light_texel(param_9);\n            int param_10 = _1005 + 5;\n            float4 _1128 = fa_light_texel(param_10);\n            int param_11 = _1005 + 6;\n            float4 _1133 = fa_light_texel(param_11);\n            float _1134 = _1133.w;\n            int param_12 = _1005 + 2;\n            float3 _1141 = normalize(fa_light_texel(param_12).xyz);\n            bool _1143 = _1134 > 1.5f;\n            bool _1151;\n            if (!_1143)\n            {\n                _1151 = dot(_1141, to_light) < 0.0f;\n            }\n            else\n            {\n                _1151 = _1143;\n            }\n            front = _1151;\n            float3 r = 0.0f.xxx;\n            float3 _1160 = _652_fa_camera_pos.xyz - world_pos;\n            bool _1164 = dot(n, n) > 0.5f;\n            bool _1172;\n            if (_1164)\n            {\n                _1172 = dot(_1160, _1160) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1172 = _1164;\n            }\n            if (_1172)\n            {\n                r = reflect(-normalize(_1160), normalize(n));\n            }\n            float3 param_13 = _1094;\n            float3 param_14 = _1141;\n            float3 param_15 = _1123.xyz;\n            float3 param_16 = _1128.xyz;\n            float param_17 = _1123.w;\n            float param_18 = _1128.w;\n            float param_19 = _1134;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1208 = length(to_light);\n        dist = _1208;\n        l = to_light / max(_1208, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1222 = reach / max(_1013.w, 0.001000000047497451305389404296875f);\n        float _1228 = clamp(1.0f - (_1222 * _1222), 0.0f, 1.0f);\n        float _1230;\n        if (front)\n        {\n            _1230 = _1228 * _1228;\n        }\n        else\n        {\n            _1230 = 0.0f;\n        }\n        atten = _1230;\n        bool _1241 = _1021 < 2.5f;\n        if ((_1021 > 1.5f) && _1241)\n        {\n            int param_22 = _1005 + 2;\n            float4 _1249 = fa_light_texel(param_22);\n            float _1259 = _1249.w;\n            int param_23 = _1005 + 3;\n            float4 _1264 = fa_light_texel(param_23);\n            float _1265 = _1264.x;\n            float cos_inner = _1265;\n            if (_1265 > 1.5f)\n            {\n                cos_inner = lerp(_1259, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1259, cos_inner, dot(-l, normalize(_1249.xyz)));\n        }\n        if (_1009 && (_1021 < 1.5f))\n        {\n            int param_24 = _1005 + 6;\n            float4 _1289 = fa_light_texel(param_24);\n            if (_1289.z > 0.5f)\n            {\n                float3 _1297 = -to_light;\n                int param_25 = _1005 + 4;\n                int param_26 = _1005 + 5;\n                float3 _1311 = fa_light_texel(param_25).xyz;\n                float3 _1315 = fa_light_texel(param_26).xyz;\n                float3 _1324 = float3(dot(_1297, _1311), dot(_1297, _1315), dot(_1297, cross(_1311, _1315)));\n                float3 param_27 = _1324;\n                int _1328 = fa_cube_face(param_27);\n                int param_28 = _1328;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1355 = float2(dot(_1324, cross(param_29, param_30)), dot(_1324, param_30)) / max(dot(_1324, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1359 = _1328 / 3;\n                float2 param_31 = _1289.xy + (float2(float(_1328 - (_1359 * 3)), float(_1359)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1355.x), 0.5f - (0.5f * _1355.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1005 + 7;\n            float4 _1389 = fa_light_texel(param_33);\n            if (_1389.z > 0.5f)\n            {\n                int param_34 = _1005 + 2;\n                int param_35 = _1005 + 4;\n                int param_36 = _1005 + 5;\n                float2 param_37 = _1389.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1009 && _1241)\n            {\n                int param_42 = _1005 + 6;\n                float4 _1436 = fa_light_texel(param_42);\n                int param_43 = _1005 + 7;\n                float4 _1441 = fa_light_texel(param_43);\n                bool _1444 = _1436.z > 0.5f;\n                bool _1451;\n                if (!_1444)\n                {\n                    _1451 = _1441.z > 0.5f;\n                }\n                else\n                {\n                    _1451 = _1444;\n                }\n                if (_1451)\n                {\n                    int param_44 = _1005 + 2;\n                    float4 _1458 = fa_light_texel(param_44);\n                    float3 _1462 = normalize(_1458.xyz);\n                    int param_45 = _1005 + 4;\n                    float4 _1467 = fa_light_texel(param_45);\n                    int param_46 = _1005 + 5;\n                    float4 _1472 = fa_light_texel(param_46);\n                    if (_1444)\n                    {\n                        float3 _1480 = -to_light;\n                        float _1487 = _1458.w;\n                        float _1503 = 0.5f / max(dot(_1480, _1462) * (sqrt(max(1.0f - (_1487 * _1487), 0.0f)) / max(_1487, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1436.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1480, _1467.xyz) * _1503), 0.5f - (dot(_1480, _1472.xyz) * _1503));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1441.z > 0.5f)\n                    {\n                        float2 param_49 = _1441.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1462;\n                        float3 param_52 = _1467.xyz;\n                        float3 param_53 = _1472.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _9832 = _1018.xyz * atten;\n    if (_1009)\n    {\n        _9832 *= fa_light_tint;\n    }\n    int _1572;\n    if (_1035)\n    {\n        _1572 = 0;\n    }\n    else\n    {\n        _1572 = ((_1021 > 1.5f) && (_1021 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _9843 = { l, _9832, atten, 1.0f, dist, _1572 };\n    return _9843;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2304;\n    if (i == 0)\n    {\n        _2304 = _2314_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2320;\n        if (i == 1)\n        {\n            _2320 = _2314_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2328;\n            if (i == 2)\n            {\n                _2328 = _2314_fa_shadow_split.z;\n            }\n            else\n            {\n                _2328 = _2314_fa_shadow_split.w;\n            }\n            _2320 = _2328;\n        }\n        _2304 = _2320;\n    }\n    return _2304;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2361 = fa_shadow_depth(param, param_1);\n    float _2365;\n    if (conv.x < 0.5f)\n    {\n        _2365 = _2361;\n    }\n    else\n    {\n        _2365 = (conv.y * conv.z) / (conv.z - (_2361 * (conv.z - conv.y)));\n    }\n    return _2365;\n}\n\nfloat fa_shadow_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2411 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2417 = float2(cos(_2411), sin(_2411));\n    float2 dir = _2417;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2426;\n        if (k < 0.0f)\n        {\n            _2426 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2426 = k;\n        }\n        float _2445 = clamp((_2426 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2464 = sqrt((float(i) + 0.5f) * 0.0625f) * _2445;\n            float2 param_3 = uv + (dir * (_2314_fa_shadow_bias.zw * _2464));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2478 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2478 < (zr - (_2464 * plane)))\n            {\n                sum += _2478;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2506 = sum / cnt;\n        float _2516;\n        if (k < 0.0f)\n        {\n            _2516 = (-k) / max(_2506, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2516 = k;\n        }\n        radius = clamp(((max(zr - _2506, 0.0f) * unit) * _2516) / texel_m, 1.5f, 16.0f);\n        dir = _2417;\n    }\n    float lit = 0.0f;\n    int _2542 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2542; i_1++)\n    {\n        float _2561 = sqrt((float(i_1) + 0.5f) / float(_2542)) * radius;\n        float2 param_7 = uv + (dir * (_2314_fa_shadow_bias.zw * _2561));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2561 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2542);\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2607 = max(_2314_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2612 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2618 = sqrt(1.0f - (_2612 * _2612));\n    float _2626 = min(_2618 / max(_2612, 0.20000000298023223876953125f), 4.0f);\n    float _2631;\n    if (_2314_fa_shadow_bias.y > 0.0f)\n    {\n        _2631 = _2314_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2631 = 1.5f * _2314_fa_shadow_info[ci].x;\n    }\n    float4 _2656 = mul(float4(world + (n * (_2631 * _2618)), 1.0f), _2314_fa_shadow_mat[ci]);\n    float _2663 = _2656.x;\n    bool _2666 = _2663 < _2314_fa_shadow_rect[ci].x;\n    bool _2675;\n    if (!_2666)\n    {\n        _2675 = _2663 > _2314_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2675 = _2666;\n    }\n    bool _2684;\n    if (!_2675)\n    {\n        _2684 = _2656.y < _2314_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2684 = _2675;\n    }\n    bool _2693;\n    if (!_2684)\n    {\n        _2693 = _2656.y > _2314_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2693 = _2684;\n    }\n    bool _2700;\n    if (!_2693)\n    {\n        _2700 = _2656.z > 1.0f;\n    }\n    else\n    {\n        _2700 = _2693;\n    }\n    if (_2700)\n    {\n        return -1.0f;\n    }\n    float _2708;\n    if (_2314_fa_shadow_bias.x > 0.0f)\n    {\n        _2708 = _2314_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2708 = 1.5f * _2314_fa_shadow_info[ci].x;\n    }\n    float2 param = _2656.xy;\n    float4 param_1 = _2314_fa_shadow_rect[ci];\n    float param_2 = _2656.z - ((_2708 * (1.0f + (0.5f * _2626))) / _2607);\n    float param_3 = _2314_fa_shadow_info[ci].x;\n    float param_4 = _2607;\n    float param_5 = _2607 * 0.25f;\n    float param_6 = ((_2314_fa_shadow_info[ci].x * min(_2626, 3.0f)) * 0.5f) / _2607;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2314_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2314_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_652_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3086 = int(_2314_fa_shadow_cfg.x + 0.5f);\n    if (_3086 < 1)\n    {\n        return 1.0f;\n    }\n    float _3101 = dot(world - _2314_fa_shadow_eye.xyz, _2314_fa_shadow_fwd.xyz);\n    int param = _3086 - 1;\n    if (_3101 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _3113 = _3086 > 1;\n    bool _3120;\n    if (_3113)\n    {\n        _3120 = _3101 > _2314_fa_shadow_split.x;\n    }\n    else\n    {\n        _3120 = _3113;\n    }\n    if (_3120)\n    {\n        ci = 1;\n    }\n    bool _3124 = _3086 > 2;\n    bool _3131;\n    if (_3124)\n    {\n        _3131 = _3101 > _2314_fa_shadow_split.y;\n    }\n    else\n    {\n        _3131 = _3124;\n    }\n    if (_3131)\n    {\n        ci = 2;\n    }\n    bool _3135 = _3086 > 3;\n    bool _3142;\n    if (_3135)\n    {\n        _3142 = _3101 > _2314_fa_shadow_split.z;\n    }\n    else\n    {\n        _3142 = _3135;\n    }\n    if (_3142)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3153 = min(_3086, 4);\n    float _3194;\n    for (int c = ci; c < _3153; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3173 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3173;\n            break;\n        }\n        if (_3173 < 0.0f)\n        {\n            continue;\n        }\n        s = _3173;\n        ci = c;\n        if (_2314_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3194 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3194 = _2314_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3213 = _2314_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3194, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_3101 - (fa_shadow_split_at(param_7) - _3213)) / _3213, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3245;\n        if ((ci + 1) < _3086)\n        {\n            _3245 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3245 = 1.0f;\n        }\n        s = lerp(s, _3245, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _3353 = _652_fa_ct_b.y > 0.5f;\n    bool _3359;\n    if (_3353)\n    {\n        _3359 = _652_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3359 = _3353;\n    }\n    if (_3359)\n    {\n        float _3373 = dot(_652_fa_ct_fwd.xyz, fa_world_pos) + _652_fa_ct_fwd.w;\n        float4 _3381 = float4(fa_world_pos, 1.0f);\n        float _3387 = dot(_652_fa_ct_vpw, _3381);\n        if (_3387 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3406 = float2(dot(_652_fa_ct_vpx, _3381), dot(_652_fa_ct_vpy, _3381)) / _3387.xx;\n            float _3411 = (_3406.x * 0.5f) + 0.5f;\n            float _3415;\n            if (_652_fa_ct_a.y > 0.5f)\n            {\n                _3415 = (_3406.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3415 = 0.5f - (_3406.y * 0.5f);\n            }\n            bool _3431 = _3411 >= 0.0f;\n            bool _3437;\n            if (_3431)\n            {\n                _3437 = _3411 < 1.0f;\n            }\n            else\n            {\n                _3437 = _3431;\n            }\n            bool _3443;\n            if (_3437)\n            {\n                _3443 = _3415 >= 0.0f;\n            }\n            else\n            {\n                _3443 = _3437;\n            }\n            bool _3449;\n            if (_3443)\n            {\n                _3449 = _3415 < 1.0f;\n            }\n            else\n            {\n                _3449 = _3443;\n            }\n            if (_3449)\n            {\n                float4 _3474 = fa_screen_tex.Load(int3(clamp(int2(float2(_3411, _3415) * _652_fa_ct_a.zw), int2(0, 0), int2(_652_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3477 = _3474.w > 0.5f;\n                bool _3493;\n                if (_3477)\n                {\n                    _3493 = abs(_3373 - _3474.x) <= (((0.00200000009499490261077880859375f * _3373) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3493 = _3477;\n                }\n                if (_3493)\n                {\n                    rt_hit = true;\n                    rt_vis = _3474.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3500 = !rt_hit;\n    bool _3507;\n    if (!_3500)\n    {\n        _3507 = _652_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3507 = _3500;\n    }\n    if (_3507)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3523;\n        if (_652_fa_ct_b.z > 0.5f)\n        {\n            _3523 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3523 = rt_vis;\n        }\n        return _3523;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _3546 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _3549 = _3546.w > 0.5f;\n    bool _3559;\n    if (_3549)\n    {\n        _3559 = abs(d - _3546.x) <= tol;\n    }\n    else\n    {\n        _3559 = _3549;\n    }\n    if (_3559)\n    {\n        best = min(best, mod(floor(_3546.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2766 = _652_fa_pbr.z < 0.5f;\n    bool _2773;\n    if (!_2766)\n    {\n        _2773 = _2314_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2773 = _2766;\n    }\n    if (_2773)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2314_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2786 = fa_light_texel(param);\n    float _2787 = _2786.x;\n    if (_2787 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2796 = int(_2787 + 0.5f);\n    int param_1 = _2796;\n    float4 _2800 = fa_light_texel(param_1);\n    int param_2 = _2796 + 1;\n    float4 _2805 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2808 = _2800.y;\n    if (_2808 > 0.0f)\n    {\n        float _2825 = 1.0f - smoothstep(0.75f * _2808, _2808, length(world - _2314_fa_shadow_eye.xyz));\n        fade = _2825;\n        if (_2825 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2800.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2849 = (_2796 + 2) + (face * 6);\n    int param_4 = _2849;\n    int param_5 = _2849 + 1;\n    int param_6 = _2849 + 3;\n    float4 _2863 = fa_light_texel(param_6);\n    int param_7 = _2849 + 4;\n    float4 _2868 = fa_light_texel(param_7);\n    int param_8 = _2849 + 5;\n    float4 _2873 = fa_light_texel(param_8);\n    float _2885 = _2873.x * max(dot(_2863, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2890 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2913 = clamp(dot(n, _2863.xyz), -1.0f, 1.0f);\n    float _2932 = min(sqrt(1.0f - (_2913 * _2913)) / max(abs(dot(n, world - lpos)) / max(dot(_2863, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _2935 = _2805.y;\n    float _2937;\n    if (_2935 > 0.0f)\n    {\n        _2937 = _2935;\n    }\n    else\n    {\n        _2937 = 1.5f * _2885;\n    }\n    float4 _2957 = float4(world + (n * (_2937 * sqrt(1.0f - (_2890 * _2890)))), 1.0f);\n    float _2961 = dot(_2863, _2957);\n    float _2964 = _2873.y;\n    if (_2961 < _2964)\n    {\n        return 1.0f;\n    }\n    float2 _2979 = float2(dot(fa_light_texel(param_4), _2957), dot(fa_light_texel(param_5), _2957)) / _2961.xx;\n    float _2981 = _2979.x;\n    bool _2984 = _2981 < _2868.x;\n    bool _2993;\n    if (!_2984)\n    {\n        _2993 = _2981 > _2868.z;\n    }\n    else\n    {\n        _2993 = _2984;\n    }\n    bool _3002;\n    if (!_2993)\n    {\n        _3002 = _2979.y < _2868.y;\n    }\n    else\n    {\n        _3002 = _2993;\n    }\n    bool _3011;\n    if (!_3002)\n    {\n        _3011 = _2979.y > _2868.w;\n    }\n    else\n    {\n        _3011 = _3002;\n    }\n    if (_3011)\n    {\n        return 1.0f;\n    }\n    float _3017 = _2805.x;\n    float _3019;\n    if (_3017 > 0.0f)\n    {\n        _3019 = _3017;\n    }\n    else\n    {\n        _3019 = 1.5f * _2885;\n    }\n    float2 param_9 = _2979;\n    float4 param_10 = _2868;\n    float param_11 = _2961 - (_3019 * (1.0f + (0.5f * _2932)));\n    float param_12 = _2885;\n    float param_13 = 1.0f;\n    float param_14 = _2873.z * 0.25f;\n    float param_15 = (_2885 * min(_2932, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _2964, _2873.z);\n    int param_17 = int(_2800.z + 0.5f);\n    float param_18 = _2800.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _3579 = _652_fa_ct_b.w > 0.5f;\n    bool _3585;\n    if (_3579)\n    {\n        _3585 = _652_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3585 = _3579;\n    }\n    bool _3591;\n    if (_3585)\n    {\n        _3591 = _2314_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3591 = _3585;\n    }\n    if (_3591)\n    {\n        int param = (int(_2314_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3603 = fa_light_texel(param);\n        float _3604 = _3603.z;\n        if (_3604 > 0.5f)\n        {\n            traced = true;\n            float _3617 = dot(_652_fa_ct_fwd.xyz, world) + _652_fa_ct_fwd.w;\n            float _3623 = ((0.00200000009499490261077880859375f * _3617) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _3629 = float4(world, 1.0f);\n            float _3634 = dot(_652_fa_ct_vpw, _3629);\n            if (_3634 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3651 = float2(dot(_652_fa_ct_vpx, _3629), dot(_652_fa_ct_vpy, _3629)) / _3634.xx;\n                float _3656 = (_3651.x * 0.5f) + 0.5f;\n                float _3660;\n                if (_652_fa_ct_a.y > 0.5f)\n                {\n                    _3660 = (_3651.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3660 = 0.5f - (_3651.y * 0.5f);\n                }\n                bool _3676 = _3656 >= 0.0f;\n                bool _3682;\n                if (_3676)\n                {\n                    _3682 = _3656 < 1.0f;\n                }\n                else\n                {\n                    _3682 = _3676;\n                }\n                bool _3688;\n                if (_3682)\n                {\n                    _3688 = _3660 >= 0.0f;\n                }\n                else\n                {\n                    _3688 = _3682;\n                }\n                bool _3694;\n                if (_3688)\n                {\n                    _3694 = _3660 < 1.0f;\n                }\n                else\n                {\n                    _3694 = _3688;\n                }\n                if (_3694)\n                {\n                    int2 _3701 = int2(_652_fa_ct_a.zw);\n                    int2 _3712 = clamp(int2(float2(_3656, _3660) * _652_fa_ct_a.zw), int2(0, 0), _3701 - int2(1, 1));\n                    float _3716;\n                    if (_3604 < 1.5f)\n                    {\n                        _3716 = 1.0f;\n                    }\n                    else\n                    {\n                        _3716 = (_3604 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3731 = fa_screen_tex.Load(int3(_3712, 0));\n                    bool _3734 = _3731.w > 0.5f;\n                    bool _3744;\n                    if (_3734)\n                    {\n                        _3744 = abs(_3617 - _3731.x) <= _3623;\n                    }\n                    else\n                    {\n                        _3744 = _3734;\n                    }\n                    if (_3744)\n                    {\n                        best = mod(floor(_3731.z / _3716), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3712 + int2(-1, -1);\n                        int2 param_2 = _3701;\n                        float param_3 = _3617;\n                        float param_4 = _3623;\n                        float param_5 = _3716;\n                        float param_6 = best;\n                        float _3770 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3770;\n                        int2 param_7 = _3712 + int2(0, -1);\n                        int2 param_8 = _3701;\n                        float param_9 = _3617;\n                        float param_10 = _3623;\n                        float param_11 = _3716;\n                        float param_12 = _3770;\n                        float _3785 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3785;\n                        int2 param_13 = _3712 + int2(1, -1);\n                        int2 param_14 = _3701;\n                        float param_15 = _3617;\n                        float param_16 = _3623;\n                        float param_17 = _3716;\n                        float param_18 = _3785;\n                        float _3800 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3800;\n                        int2 param_19 = _3712 + int2(-1, 0);\n                        int2 param_20 = _3701;\n                        float param_21 = _3617;\n                        float param_22 = _3623;\n                        float param_23 = _3716;\n                        float param_24 = _3800;\n                        float _3815 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3815;\n                        int2 param_25 = _3712 + int2(1, 0);\n                        int2 param_26 = _3701;\n                        float param_27 = _3617;\n                        float param_28 = _3623;\n                        float param_29 = _3716;\n                        float param_30 = _3815;\n                        float _3830 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3830;\n                        int2 param_31 = _3712 + int2(-1, 1);\n                        int2 param_32 = _3701;\n                        float param_33 = _3617;\n                        float param_34 = _3623;\n                        float param_35 = _3716;\n                        float param_36 = _3830;\n                        float _3845 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3845;\n                        int2 param_37 = _3712 + int2(0, 1);\n                        int2 param_38 = _3701;\n                        float param_39 = _3617;\n                        float param_40 = _3623;\n                        float param_41 = _3716;\n                        float param_42 = _3845;\n                        float _3860 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3860;\n                        int2 param_43 = _3712 + int2(1, 1);\n                        int2 param_44 = _3701;\n                        float param_45 = _3617;\n                        float param_46 = _3623;\n                        float param_47 = _3716;\n                        float param_48 = _3860;\n                        float _3875 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3875;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _3878 = !traced;\n    bool _3885;\n    if (!_3878)\n    {\n        _3885 = _652_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3885 = _3878;\n    }\n    if (_3885)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _5758 = _652_fa_ct_a.x < 0.5f;\n    bool _5765;\n    if (!_5758)\n    {\n        _5765 = _2314_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _5765 = _5758;\n    }\n    if (_5765)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2314_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _5778 = fa_light_texel(param);\n    float _5779 = _5778.y;\n    float len = _5779;\n    if (_5779 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _5791 = length(world - _652_fa_camera_pos.xyz);\n    float _5800 = 1.0f - smoothstep(0.5f * _652_fa_ct_b.x, _652_fa_ct_b.x, _5791);\n    if (_5800 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _5806 = len;\n    float _5809 = min(_5806, 0.89999997615814208984375f * dist);\n    len = _5809;\n    float _5814 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _5791);\n    float _5819 = _5814 + (0.5f * _5809);\n    float3 _5825 = world + (gn * _5814);\n    float _5827 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _5888;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5842 = (float(k) + _5827) * 0.083333335816860198974609375f;\n        float3 _5850 = _5825 + (l * (_5842 * len));\n        float4 _5856 = float4(_5850, 1.0f);\n        float _5861 = dot(_652_fa_ct_vpw, _5856);\n        if (_5861 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _5879 = float2(dot(_652_fa_ct_vpx, _5856), dot(_652_fa_ct_vpy, _5856)) / _5861.xx;\n        float _5883 = _5879.x * 0.5f;\n        float _5884 = _5883 + 0.5f;\n        if (_652_fa_ct_a.y > 0.5f)\n        {\n            _5888 = (_5879.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _5888 = 0.5f - (_5879.y * 0.5f);\n        }\n        bool _5904 = _5884 < 0.0f;\n        bool _5911;\n        if (!_5904)\n        {\n            _5911 = _5884 >= 1.0f;\n        }\n        else\n        {\n            _5911 = _5904;\n        }\n        bool _5918;\n        if (!_5911)\n        {\n            _5918 = _5888 < 0.0f;\n        }\n        else\n        {\n            _5918 = _5911;\n        }\n        bool _5925;\n        if (!_5918)\n        {\n            _5925 = _5888 >= 1.0f;\n        }\n        else\n        {\n            _5925 = _5918;\n        }\n        if (_5925)\n        {\n            break;\n        }\n        float4 _5949 = fa_screen_tex.Load(int3(clamp(int2(float2(_5884, _5888) * _652_fa_ct_a.zw), int2(0, 0), int2(_652_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_5949.w < 0.5f)\n        {\n            continue;\n        }\n        float _5967 = (dot(_652_fa_ct_fwd.xyz, _5850) + _652_fa_ct_fwd.w) - _5949.x;\n        if ((_5967 > _5814) && (_5967 < _5819))\n        {\n            occ = max(occ, (1.0f - (_5842 * _5842)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_5884, 0.5f - _5883), min(_5888, 1.0f - _5888))));\n        }\n    }\n    return 1.0f - (occ * _5800);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _6629 = fa_baked_keep(param);\n    if (_6629 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _9899 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _9899;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6655 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _9901 = _6655.color;\n    float _9902 = _6655.attenuation;\n    float _9903 = _6655.shadow;\n    bool _6658 = _6655.type == 0;\n    if (_6658 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6655.direction;\n        float _6669 = fa_shadow_factor(param_5, param_6);\n        _9903 = _6669;\n        _9901 *= _6669;\n    }\n    else\n    {\n        bool _6680 = _6655.type != 0;\n        bool _6686;\n        if (_6680)\n        {\n            _6686 = _9902 > 0.0f;\n        }\n        else\n        {\n            _6686 = _6680;\n        }\n        if (_6686)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6655.direction;\n            float _6705 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _9903 = _6705;\n            _9901 *= _6705;\n        }\n    }\n    bool _6715 = _652_fa_ct_a.x > 0.5f;\n    bool _6721;\n    if (_6715)\n    {\n        _6721 = _9902 > 0.0f;\n    }\n    else\n    {\n        _6721 = _6715;\n    }\n    if (_6721)\n    {\n        float _6728;\n        if (_6658)\n        {\n            _6728 = 1000000000.0f;\n        }\n        else\n        {\n            _6728 = _6655._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6655.direction;\n        float param_18 = _6728;\n        float _6746 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _9903 *= _6746;\n        _9901 *= _6746;\n    }\n    float _6759 = _9902;\n    float _6760 = _6759 * _6629;\n    _9902 = _6760;\n    float3 _6764 = _9901;\n    float3 _6765 = _6764 * _6629;\n    _9901 = _6765;\n    LightSample _9918 = { _6655.direction, _6765, _6760, _9903, _6655._distance, _6655.type };\n    return _9918;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _6799 = v - (n * dot(v, n));\n    float3 t = _6799;\n    float _6803 = dot(_6799, _6799);\n    float l2 = _6803;\n    if (_6803 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _6813;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _6813 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _6813 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _6813;\n        l2 = dot(_6813, _6813);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _7200;\n    if ((j == 0) || (j == 7))\n    {\n        _7200 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7210;\n        if ((j == 3) || (j == 4))\n        {\n            _7210 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7210 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7200 = _7210;\n    }\n    float _7231;\n    if ((j == 1) || (j == 2))\n    {\n        _7231 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7240;\n        if ((j == 5) || (j == 6))\n        {\n            _7240 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7240 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7231 = _7240;\n    }\n    return (pc + (ex * _7200)) + (ey * _7231);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _6848 = dot(a, a);\n    float _6852 = dot(b, b);\n    if ((_6848 < 1.0000000195414813782625560981111e-24f) || (_6852 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _6866 = a * rsqrt(_6848);\n    float3 _6871 = b * rsqrt(_6852);\n    float _6875 = dot(_6866, _6871);\n    float _6878 = abs(_6875);\n    float g = (((((((((((0.0416471660137176513671875f * _6878) - 0.1924748718738555908203125f) * _6878) + 0.4179156124591827392578125f) * _6878) - 0.616057217121124267578125f) * _6878) + 0.777722418308258056640625f) * _6878) - 0.999542415142059326171875f) * _6878) + 1.570791721343994140625f;\n    if (_6875 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_6875 * _6875), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_6866, _6871) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _6935 = a.z > 0.0f;\n    bool _6939 = b.z > 0.0f;\n    if (_6935 && _6939)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_6935 != _6939)\n        {\n            float3 _6974 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _6974.z = 0.0f;\n            if (_6935)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _6974;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _6974;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _6974;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _6974;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _7023 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7049 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7075 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7101 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _7023;\n    float3 param_1 = _7049;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7049;\n    float3 param_7 = _7075;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7075;\n    float3 param_13 = _7101;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7101;\n    float3 param_19 = _7023;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _7269 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _7287;\n    for (int k = 0; k < (2 * _7269); k++)\n    {\n        bool _7284 = k >= _7269;\n        if (_7284)\n        {\n            _7287 = k - _7269;\n        }\n        else\n        {\n            _7287 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7269 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7333 = 2 * _7287;\n            int param_4 = _7333 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7333 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7333 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _7370 = _7284.xxxx;\n        float4 param_16 = float4(_7370.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _7370.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _7370.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _7370.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7381 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7284)\n        {\n            float2 _10157 = sum;\n            _10157.y = _10157.y + _7381;\n            sum = _10157;\n        }\n        else\n        {\n            float2 _10160 = sum;\n            _10160.x = _10160.x + _7381;\n            sum = _10160;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7405 = fa_light_base(param);\n    int param_1 = _7405;\n    int param_2 = _7405 + 1;\n    int param_3 = _7405 + 2;\n    int param_4 = _7405 + 4;\n    float4 _7427 = fa_light_texel(param_4);\n    int param_5 = _7405 + 5;\n    float4 _7432 = fa_light_texel(param_5);\n    int param_6 = _7405 + 6;\n    float4 _7437 = fa_light_texel(param_6);\n    float _7438 = _7437.w;\n    float3 _7443 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7445 = _7438 < 1.5f;\n    bool _7452;\n    if (_7445)\n    {\n        _7452 = dot(normalize(fa_light_texel(param_3).xyz), _7443) >= 0.0f;\n    }\n    else\n    {\n        _7452 = _7445;\n    }\n    if (_7452)\n    {\n        return 0.0f.xxx;\n    }\n    bool _7461 = (_7438 > 0.5f) && _7445;\n    float _7465 = _7461 ? 1.0539000034332275390625f : 1.0f;\n    float3 _7468 = _7427.xyz;\n    float _7470 = _7427.w;\n    float3 _7476 = _7432.xyz;\n    float _7478 = _7432.w;\n    float3 up = _7476 * (_7478 * _7465);\n    float _7484;\n    if (_7461)\n    {\n        _7484 = (3.1415927410125732421875f * _7470) * _7470;\n    }\n    else\n    {\n        _7484 = (4.0f * _7470) * _7478;\n    }\n    if (_7438 > 1.5f)\n    {\n        float3 _7510 = cross(_7468, -_7443);\n        float3 perp = _7510;\n        float _7514 = dot(_7510, _7510);\n        float3 _7517;\n        if (_7514 > 1.0000000133514319600180897396058e-10f)\n        {\n            _7517 = perp * rsqrt(_7514);\n        }\n        else\n        {\n            _7517 = _7476;\n        }\n        perp = _7517;\n        up = _7517 * _7478;\n    }\n    float _7538 = max(_7484, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _7548 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _7548;\n    float3 param_10 = n;\n    float3 param_11 = _7443;\n    float3 param_12 = _7548;\n    float3 param_13 = n;\n    float3 param_14 = _7468 * (_7470 * _7465);\n    float3 param_15 = _7548;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _7579 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _7579;\n    float2 param_21 = _7579 + float2(64.0f, 0.0f);\n    float4 _7589 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7438;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _7601 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7601.x) + (((f0 * _7589.x) + ((f90.xxx - f0) * _7589.y)) * _7601.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_7443, _7443)) + _7538) / _7538) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5495 = 1.0f / alpha;\n    return ((2.0f + _5495) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _5495)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _5530 = max(dot(L.nc, l), 0.0f);\n    float _5536 = max(dot(L.nc, h), 0.0f);\n    float _5545 = ((_5536 * _5536) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _5545) * _5545)) * (0.5f / max(lerp((2.0f * _5530) * L.coat_ndv, _5530 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _5530)) * _5530;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _7638;\n    if (L.sheen_on)\n    {\n        _7638 = L.sheen_scale;\n    }\n    else\n    {\n        _7638 = 1.0f;\n    }\n    float3 result = base * (L.keep * _7638);\n    float3 _7651 = normalize(l + v);\n    int param = li;\n    float3 _7662 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _7671 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7651), 0.0f);\n        float param_3 = _7671;\n        float param_4 = ndv;\n        result += ((L.sheen * _7662) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _7671)) * _7671) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _7651;\n        float param_8 = max(dot(v, _7651), 0.0f);\n        result += (_7662 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5398 = tdh / at;\n    float _5402 = bdh / ab;\n    float _5414 = ((_5398 * _5398) + (_5402 * _5402)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _5414) * _5414);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5594 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5673 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _5673) * _5673);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + (((f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f))) * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5594);\n    if (L.sheen_on)\n    {\n        float param_13 = L.sheen_alpha;\n        float param_14 = ndh;\n        float param_15 = ndl;\n        float param_16 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_13, param_14) * fa_v_ashikhmin(param_15, param_16)) * 3.1415927410125732421875f) * _5594));\n    }\n    float3 result = base * (L.keep * ndl);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_17 = L;\n        float3 param_18 = l;\n        float3 param_19 = h;\n        float param_20 = vdh;\n        result += fa_layers_coat(param_17, param_18, param_19, param_20).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _4801 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _4804 = _4801.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_4804 * _4804, exp2((-9.27999973297119140625f) * ndv)) * _4804) + _4801.y)) + _4801.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _4244 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4251 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4258 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4264 = dot(bx.xyz, d);\n    float _4268 = dot(by.xyz, d);\n    float _4272 = dot(bz.xyz, d);\n    float _4278;\n    if (_4264 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4278 = (1.0f - _4244) / _4264;\n    }\n    else\n    {\n        float _4292;\n        if (_4264 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4292 = ((-1.0f) - _4244) / _4264;\n        }\n        else\n        {\n            _4292 = 1000000015047466219876688855040.0f;\n        }\n        _4278 = _4292;\n    }\n    float tx = _4278;\n    float _4309;\n    if (_4268 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4309 = (1.0f - _4251) / _4268;\n    }\n    else\n    {\n        float _4322;\n        if (_4268 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4322 = ((-1.0f) - _4251) / _4268;\n        }\n        else\n        {\n            _4322 = 1000000015047466219876688855040.0f;\n        }\n        _4309 = _4322;\n    }\n    float ty = _4309;\n    float _4338;\n    if (_4272 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4338 = (1.0f - _4258) / _4272;\n    }\n    else\n    {\n        float _4351;\n        if (_4272 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4351 = ((-1.0f) - _4258) / _4272;\n        }\n        else\n        {\n            _4351 = 1000000015047466219876688855040.0f;\n        }\n        _4338 = _4351;\n    }\n    float _4363 = tx;\n    float _4366 = (_4363 > 0.0f) ? _4363 : 1000000015047466219876688855040.0f;\n    tx = _4366;\n    float _4367 = ty;\n    float _4370 = (_4367 > 0.0f) ? _4367 : 1000000015047466219876688855040.0f;\n    ty = _4370;\n    float _4380 = min(_4366, min(_4370, (_4338 > 0.0f) ? _4338 : 1000000015047466219876688855040.0f));\n    if (_4380 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _4396 = (fa_world_pos + (d * _4380)) - posw.xyz;\n    float3 _4401;\n    if (dot(_4396, _4396) > 1.0000000133514319600180897396058e-10f)\n    {\n        _4401 = normalize(_4396);\n    }\n    else\n    {\n        _4401 = d;\n    }\n    return _4401;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _4076;\n    if (lv == 0)\n    {\n        _4076 = 0.0f;\n    }\n    else\n    {\n        _4076 = res + 2.0f;\n    }\n    float _4086;\n    if (lv == 0)\n    {\n        _4086 = 0.0f;\n    }\n    else\n    {\n        _4086 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_4076, _4086)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _4132;\n    if (res > 64.5f)\n    {\n        _4132 = 5.0f;\n    }\n    else\n    {\n        _4132 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4147 = clamp(rough, 0.0f, 1.0f) * (_4132 - 1.0f);\n    int _4154 = int(min(floor(_4147), _4132 - 2.0f));\n    float _4159 = _4147 - float(_4154);\n    float3 param = d;\n    float2 _4163 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4154;\n    float2 param_4 = _4163;\n    float3 _4173 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4159 < 0.00200000009499490261077880859375f)\n    {\n        return _4173;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4154 + 1;\n    float2 param_8 = _4163;\n    return lerp(_4173, fa_probe_level(param_5, param_6, param_7, param_8), _4159.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _4419 = (1.0f - _652_fa_rpa_tile.w) - _652_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _4423 = _4419 > 0.0005000000237487256526947021484375f;\n    bool _4430;\n    if (_4423)\n    {\n        _4430 = _652_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _4430 = _4423;\n    }\n    if (_4430)\n    {\n        float _4436 = rough * rough;\n        float _4467 = 0.60000002384185791015625f * _4436;\n        outc = lerp(lerp(_652_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_652_fa_env_horizon.xyz, _652_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _4436)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _4467, 0.0500000007450580596923828125f + _4467, d.y).xxx), ((_652_fa_env_sky.xyz + _652_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_4436 * 0.60000002384185791015625f).xxx) * _4419;\n    }\n    float4 _4531;\n    float4 _4552;\n    float4 _4566;\n    float4 _4580;\n    float4 _4594;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _652_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _4419;\n        bool _4521;\n        if (_4423)\n        {\n            _4521 = _652_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _4521 = _4423;\n        }\n        bool run = _4521;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4531 = _652_fa_rpa_tile;\n            }\n            else\n            {\n                _4531 = _652_fa_rpb_tile;\n            }\n            origin = _4531.xy;\n            res = _4531.z;\n            wgt = _4531.w;\n            run = _4531.w > 0.0f;\n            if (t == 1)\n            {\n                _4552 = _652_fa_rpa_pos;\n            }\n            else\n            {\n                _4552 = _652_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4566 = _652_fa_rpa_bx;\n            }\n            else\n            {\n                _4566 = _652_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4580 = _652_fa_rpa_by;\n            }\n            else\n            {\n                _4580 = _652_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4594 = _652_fa_rpa_bz;\n            }\n            else\n            {\n                _4594 = _652_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4552;\n                float4 param_2 = _4566;\n                float4 param_3 = _4580;\n                float4 param_4 = _4594;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.aniso != 0.0f)\n    {\n        float3 _5246;\n        if (L.aniso >= 0.0f)\n        {\n            _5246 = L.b;\n        }\n        else\n        {\n            _5246 = L.t;\n        }\n        rn = normalize(lerp(n, cross(cross(_5246, v), _5246), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _5277 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5277.x) + (L.f90.xxx * _5277.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5347 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _5347.x) + _5347.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_652_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_652_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _6071 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _6075 = fa_xm_origin(param_1);\n    float2 _6081 = (uv * _6071) - 0.5f.xx;\n    float2 _6084 = frac(_6081);\n    float2 _6087 = floor(_6081);\n    float2 param_2 = _6071;\n    float2 param_3 = _6075;\n    float2 param_4 = _6087;\n    float2 param_5 = _6071;\n    float2 param_6 = _6075;\n    float2 param_7 = _6087 + float2(1.0f, 0.0f);\n    float2 param_8 = _6071;\n    float2 param_9 = _6075;\n    float2 param_10 = _6087 + float2(0.0f, 1.0f);\n    float2 param_11 = _6071;\n    float2 param_12 = _6075;\n    float2 param_13 = _6087 + 1.0f.xx;\n    float3 _6129 = _6084.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6129), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6129), _6084.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _6148 = max(_652_fa_tr_b.w - 1.0f, 0.0f);\n    float _6152 = clamp(lod, 0.0f, _6148);\n    int _6156 = int(floor(_6152));\n    int param = _6156;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _6166 = float(_6156);\n    float _6167 = _6152 - _6166;\n    bool _6169 = _6167 > 0.001000000047497451305389404296875f;\n    bool _6176;\n    if (_6169)\n    {\n        _6176 = _6166 < _6148;\n    }\n    else\n    {\n        _6176 = _6169;\n    }\n    if (_6176)\n    {\n        int param_2 = _6156 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _6167.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6202 = fa_env_brdf(param, param_1);\n    float3 _6226 = ((1.0f.xxx - clamp((f0 * _6202.x) + (f90.xxx * _6202.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _6226;\n    float _6232 = max(s.thickness, 0.0f);\n    bool _6237 = _6232 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _6237)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _6232);\n    }\n    bool _6262 = _652_fa_tr_a.w > 1.5f;\n    bool _6268;\n    if (_6262)\n    {\n        _6268 = _652_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _6268 = _6262;\n    }\n    bool _6275;\n    if (!_6268)\n    {\n        _6275 = _652_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _6275 = _6268;\n    }\n    if (_6275)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _6290 = float4(fa_world_pos, 1.0f);\n    float _6295 = dot(_652_fa_ct_vpw, _6290);\n    float2 uv0 = 0.5f.xx;\n    if (_6295 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _6313 = float2(dot(_652_fa_ct_vpx, _6290), dot(_652_fa_ct_vpy, _6290)) / _6295.xx;\n        float _6321;\n        if (_652_fa_ct_a.y > 0.5f)\n        {\n            _6321 = (_6313.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6321 = 0.5f - (_6313.y * 0.5f);\n        }\n        uv0 = float2((_6313.x * 0.5f) + 0.5f, _6321);\n    }\n    if (_652_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _6342 = fa_xm_size(param_2);\n        float2 _6350 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _6342);\n        if (fa_screen_tex.Load(int3(int2(_6350), 0)).w > 0.5f)\n        {\n            int _6370 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6393 = abs(dx) > _6370;\n                    bool _6401;\n                    if (!_6393)\n                    {\n                        _6401 = abs(dy) > _6370;\n                    }\n                    else\n                    {\n                        _6401 = _6393;\n                    }\n                    if (_6401)\n                    {\n                        continue;\n                    }\n                    float4 _6422 = fa_screen_tex.Load(int3(int2(clamp(_6350 + float2(float(dx), float(dy)), 0.0f.xx, _6342 - 1.0f.xx)), 0));\n                    if (_6422.w > 0.5f)\n                    {\n                        acc += _6422.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _6226 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_6237)\n    {\n        float4 _6470 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _6232), 1.0f);\n        float _6475 = dot(_652_fa_ct_vpw, _6470);\n        uv = 0.5f.xx;\n        if (_6475 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _6492 = float2(dot(_652_fa_ct_vpx, _6470), dot(_652_fa_ct_vpy, _6470)) / _6475.xx;\n            float _6500;\n            if (_652_fa_ct_a.y > 0.5f)\n            {\n                _6500 = (_6492.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _6500 = 0.5f - (_6492.y * 0.5f);\n            }\n            uv = float2((_6492.x * 0.5f) + 0.5f, _6500);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_652_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2314_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3273 = int(_2314_fa_shadow_cfg.x + 0.5f);\n    float _3283 = dot(world - _2314_fa_shadow_eye.xyz, _2314_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3288 = _3273 > 0;\n    bool _3297;\n    if (_3288)\n    {\n        int param = _3273 - 1;\n        _3297 = _3283 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3297 = _3288;\n    }\n    if (_3297)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3303 = _3273 > 1;\n        bool _3310;\n        if (_3303)\n        {\n            _3310 = _3283 > _2314_fa_shadow_split.x;\n        }\n        else\n        {\n            _3310 = _3303;\n        }\n        if (_3310)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3316 = _3273 > 2;\n        bool _3323;\n        if (_3316)\n        {\n            _3323 = _3283 > _2314_fa_shadow_split.y;\n        }\n        else\n        {\n            _3323 = _3316;\n        }\n        if (_3323)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3329 = _3273 > 3;\n        bool _3336;\n        if (_3329)\n        {\n            _3336 = _3283 > _2314_fa_shadow_split.z;\n        }\n        else\n        {\n            _3336 = _3329;\n        }\n        if (_3336)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    fa_inst_load();\n    float3 _9560 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _9560 = -_9560;\n    }\n    float3 _8874 = normalize(_652_fa_camera_pos.xyz - fa_world_pos);\n    float3 param = fa_world_pos;\n    fa_cluster_begin(param);\n    SurfaceInput _9573 = { fa_world_pos, _9560, fa_world_tangent, fa_uv, fa_vertex_color, _8874, gl_FrontFacing };\n    SurfaceInput param_1 = _9573;\n    Surface _8882 = fa_standard_surface(param_1);\n    float3 _9591 = _8882.albedo;\n    float _9592 = _8882.alpha;\n    float3 _9593 = _8882.normal;\n    float _9594 = _8882.metallic;\n    float _9595 = _8882.roughness;\n    float _9596 = _8882.occlusion;\n    float3 _9597 = _8882.emission;\n    float _9598 = _8882.clearcoat;\n    float _9599 = _8882.clearcoat_roughness;\n    float3 _9600 = _8882.sheen_color;\n    float _9601 = _8882.sheen_roughness;\n    float _9602 = _8882.anisotropy;\n    float _9603 = _8882.anisotropy_rotation;\n    float _9604 = _8882.specular;\n    float _9605 = _8882.ior;\n    float3 _9606 = _8882.specular_color;\n    float _9607 = _8882.transmission;\n    float _9608 = _8882.thickness;\n    float3 _9609 = _8882.attenuation_color;\n    float _9610 = _8882.attenuation_distance;\n    SurfaceInput _9581 = { fa_world_pos, _9560, fa_world_tangent, fa_uv, fa_vertex_color, _8874, gl_FrontFacing };\n    SurfaceInput param_2 = _9581;\n    Surface param_3 = _8882;\n    surface(param_2, param_3);\n    _9591 = param_3.albedo;\n    _9592 = param_3.alpha;\n    _9593 = param_3.normal;\n    _9594 = param_3.metallic;\n    _9595 = param_3.roughness;\n    _9596 = param_3.occlusion;\n    _9597 = param_3.emission;\n    _9598 = param_3.clearcoat;\n    _9599 = param_3.clearcoat_roughness;\n    _9600 = param_3.sheen_color;\n    _9601 = param_3.sheen_roughness;\n    _9602 = param_3.anisotropy;\n    _9603 = param_3.anisotropy_rotation;\n    _9604 = param_3.specular;\n    _9605 = param_3.ior;\n    _9606 = param_3.specular_color;\n    _9607 = param_3.transmission;\n    _9608 = param_3.thickness;\n    _9609 = param_3.attenuation_color;\n    _9610 = param_3.attenuation_distance;\n    float3 param_4 = fa_world_pos;\n    float3 param_5 = _9560;\n    float3 param_6 = param_3.albedo;\n    float3 param_7 = param_3.normal;\n    fa_apply_decals(param_4, param_5, param_6, param_7);\n    _9591 = param_6;\n    _9593 = param_7;\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_652_fa_emissive.w > 0.5f)\n    {\n        result = _9591;\n    }\n    else\n    {\n        float3 _8922 = normalize(_9593);\n        float _8929 = clamp(_9594, 0.0f, 1.0f);\n        float _8933 = clamp(_9595, 0.0500000007450580596923828125f, 1.0f);\n        float _8937 = _8933 * _8933;\n        float _8941 = _8937 * _8937;\n        float _8946 = max(dot(_8922, _8874), 9.9999997473787516355514526367188e-05f);\n        float _8952 = 1.0f - _8929;\n        float _8953 = clamp(_9607, 0.0f, 1.0f) * _8952;\n        float3 _8962 = (_9591 * _8952) * (1.0f - _8953);\n        float3 _8969 = lerp(0.039999999105930328369140625f.xxx, _9591, _8929.xxx);\n        float3 f0 = _8969;\n        SurfaceInput _9589 = { fa_world_pos, _9560, fa_world_tangent, fa_uv, fa_vertex_color, _8874, gl_FrontFacing };\n        SurfaceInput param_8 = _9589;\n        Surface _9692 = { _9591, _9592, _9593, _9594, _9595, _9596, _9597, _9598, _9599, _9600, _9601, _9602, _9603, _9604, _9605, _9606, _9607, _9608, _9609, _9610 };\n        Surface param_9 = _9692;\n        float3 param_10 = _8922;\n        float3 param_11 = _8874;\n        float param_12 = _8929;\n        float param_13 = _8933;\n        float3 param_14 = _8969;\n        FaLayers _8985 = fa_layers_setup(param_8, param_9, param_10, param_11, param_12, param_13, param_14);\n        f0 = param_14;\n        float3 param_15 = _8922;\n        float3 lit = (fa_indirect_diffuse(param_15) * _8962) * _9596;\n        if (_8985.on)\n        {\n            lit *= _8985.base_scale;\n        }\n        int _9007 = fa_cl_ndir + fa_cl_local;\n        float _9072;\n        for (int ln = 0; ln < _9007; ln++)\n        {\n            int param_16 = ln;\n            int _9020 = fa_cl_light(param_16);\n            int param_17 = _9020;\n            if (fa_baked_keep(param_17) <= 0.0f)\n            {\n                continue;\n            }\n            int param_18 = _9020;\n            float3 param_19 = fa_world_pos;\n            float3 param_20 = _9560;\n            LightSample _9036 = fa_light_shadowed(param_18, param_19, param_20);\n            float _9044 = max(dot(_8922, _9036.direction), 0.0f);\n            float _9050 = _9036.attenuation * _9036.shadow;\n            float3 _9055 = normalize(_9036.direction + _8874);\n            float _9060 = max(dot(_8922, _9055), 0.0f);\n            float _9065 = max(dot(_8874, _9055), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_8985.on)\n                {\n                    _9072 = _8985.f90;\n                }\n                else\n                {\n                    _9072 = 1.0f;\n                }\n                int param_21 = _9020;\n                float3 param_22 = fa_world_pos;\n                float3 param_23 = _8922;\n                float3 param_24 = _8874;\n                float3 param_25 = _8962;\n                float3 param_26 = f0;\n                float param_27 = _9072;\n                float param_28 = _8933;\n                float param_29 = _8946;\n                float param_30 = _9050;\n                float3 area = fa_area_shade(param_21, param_22, param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n                if (_8985.on)\n                {\n                    FaLayers param_31 = _8985;\n                    float3 param_32 = area;\n                    int param_33 = _9020;\n                    float3 param_34 = _8922;\n                    float3 param_35 = _8874;\n                    float3 param_36 = _9036.direction;\n                    float param_37 = _8946;\n                    float param_38 = _9050;\n                    area = fa_area_layers(param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_8985.on)\n                {\n                    FaLayers param_39 = _8985;\n                    float3 param_40 = _8962;\n                    float3 param_41 = f0;\n                    float3 param_42 = _8922;\n                    float3 param_43 = _8874;\n                    float3 param_44 = _9036.direction;\n                    float3 param_45 = _9055;\n                    float param_46 = _9044;\n                    float param_47 = _8946;\n                    float param_48 = _9060;\n                    float param_49 = _9065;\n                    float param_50 = _8937;\n                    float param_51 = _8941;\n                    int param_52 = _9020;\n                    lit += (fa_layers_light(param_39, param_40, param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51) * ((fa_light_rgb(param_52) * fa_light_tint) * _9050));\n                }\n                else\n                {\n                    float _9174 = ((_9060 * _9060) * (_8941 - 1.0f)) + 1.0f;\n                    int param_53 = _9020;\n                    lit += (((_8962 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _9065, 5.0f))) * (((_8941 / ((3.1415927410125732421875f * _9174) * _9174)) * (0.5f / max(lerp((2.0f * _9044) * _8946, _9044 + _8946, _8937), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _9044))) * (fa_light_rgb(param_53) * fa_light_tint)) * (_9044 * _9050));\n                }\n            }\n        }\n        FaLayers param_54 = _8985;\n        float3 param_55 = _8922;\n        float3 param_56 = _8874;\n        float3 param_57 = f0;\n        float param_58 = _8933;\n        float param_59 = _9596;\n        lit += fa_layers_ibl(param_54, param_55, param_56, param_57, param_58, param_59);\n        if (_8953 > 0.0f)\n        {\n            float _9253;\n            if (_8985.on)\n            {\n                _9253 = _8985.f90;\n            }\n            else\n            {\n                _9253 = 1.0f;\n            }\n            float _9261;\n            if (_8985.on)\n            {\n                _9261 = _8985.base_scale;\n            }\n            else\n            {\n                _9261 = 1.0f;\n            }\n            Surface _9713 = { _9591, _9592, _9593, _9594, _9595, _9596, _9597, _9598, _9599, _9600, _9601, _9602, _9603, _9604, _9605, _9606, _9607, _9608, _9609, _9610 };\n            Surface param_60 = _9713;\n            float3 param_61 = _8922;\n            float3 param_62 = _8874;\n            float param_63 = _8933;\n            float3 param_64 = f0;\n            float param_65 = _9253;\n            float param_66 = _9261;\n            float param_67 = _8953;\n            float param_68 = fa_tr_blend;\n            float3 _9285 = fa_transmitted(param_60, param_61, param_62, param_63, param_64, param_65, param_66, param_67, param_68);\n            fa_tr_blend = param_68;\n            lit += _9285;\n        }\n        result = lit;\n    }\n    float3 _9292 = result;\n    float3 _9293 = _9292 + _9597;\n    result = _9293;\n    float3 param_69 = _9293;\n    float3 param_70 = fa_world_pos;\n    result = fa_shadow_debug(param_69, param_70);\n    bool _9302 = _652_fa_fog.w > 0.0f;\n    bool _9309;\n    if (!_9302)\n    {\n        _9309 = _652_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _9309 = _9302;\n    }\n    if (_9309)\n    {\n        float3 _9318 = fa_world_pos - _652_fa_camera_pos.xyz;\n        float _9324 = dot(_9318, _652_fa_fog_c.xyz);\n        bool _9328 = _652_fa_fog_c.w > 0.5f;\n        float _9329;\n        if (_9328)\n        {\n            _9329 = _9324;\n        }\n        else\n        {\n            _9329 = length(_9318);\n        }\n        float _9341 = _9329 - _652_fa_fog_b.x;\n        if (_9341 > 0.0f)\n        {\n            float _9350 = _652_fa_fog.w * _9341;\n            float tau = _9350 * _9350;\n            if (_652_fa_fog_b.y > 0.0f)\n            {\n                float _9366;\n                if (_9328)\n                {\n                    _9366 = fa_world_pos.y - (_652_fa_fog_c.y * _9324);\n                }\n                else\n                {\n                    _9366 = _652_fa_camera_pos.y;\n                }\n                float _9387 = lerp(_9366, fa_world_pos.y, clamp(_652_fa_fog_b.x / _9329, 0.0f, 1.0f));\n                float _9391 = fa_world_pos.y - _9387;\n                float _9396 = _9387 - _652_fa_fog_b.z;\n                float _9401 = fa_world_pos.y - _652_fa_fog_b.z;\n                bool _9404 = _9396 <= 0.0f;\n                bool _9405 = !_9404;\n                bool _9411;\n                if (_9405)\n                {\n                    _9411 = _652_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9411 = _9404;\n                }\n                float _9412;\n                if (_9411)\n                {\n                    _9412 = _652_fa_fog_b.y;\n                }\n                else\n                {\n                    _9412 = _652_fa_fog_b.y * exp(-min(_652_fa_fog_b.w * _9396, 80.0f));\n                }\n                bool _9439;\n                if (_9405)\n                {\n                    _9439 = _652_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9439 = _9404;\n                }\n                float _9440;\n                if (_9439)\n                {\n                    _9440 = _652_fa_fog_b.y * _9396;\n                }\n                else\n                {\n                    _9440 = (_652_fa_fog_b.y * (1.0f - exp(-min(_652_fa_fog_b.w * _9396, 80.0f)))) / _652_fa_fog_b.w;\n                }\n                bool _9465 = _9401 <= 0.0f;\n                bool _9472;\n                if (!_9465)\n                {\n                    _9472 = _652_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9472 = _9465;\n                }\n                float _9473;\n                if (_9472)\n                {\n                    _9473 = _652_fa_fog_b.y * _9401;\n                }\n                else\n                {\n                    _9473 = (_652_fa_fog_b.y * (1.0f - exp(-min(_652_fa_fog_b.w * _9401, 80.0f)))) / _652_fa_fog_b.w;\n                }\n                float _9500;\n                if (abs(_9391) < 0.001000000047497451305389404296875f)\n                {\n                    _9500 = _9412;\n                }\n                else\n                {\n                    _9500 = (_9473 - _9440) / _9391;\n                }\n                tau += (_9341 * max(_9500, 0.0f));\n            }\n            result = lerp(result, _652_fa_fog.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _9536 = 1.0f - fa_tr_blend;\n        result /= _9536.xxx;\n        _9592 *= _9536;\n    }\n    fa_frag_color = float4(result, _9592);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_68",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 176,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_165",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 3072,
            "struct_name": "fa_skin",
            "inst_name": "_212",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 864,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_652",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2314",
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
    "prepass": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _89_lift : packoffset(c0);\n    float _89_fa_pad0 : packoffset(c0.y);\n    float _89_fa_pad1 : packoffset(c0.z);\n    float _89_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _254_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _254_fa_vel_prev_vp : packoffset(c4);\n    float4 _254_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nfloat4 fa_time_now()\n{\n    return _62_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _129 = cross(model[1].xyz, model[2].xyz);\n    float _133 = (dot(model[0].xyz, _129) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _486 = { mul(float4(position, 1.0f), model).xyz, (((_129 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _133, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _133), texcoord0 * _62_fa_uv_scale.xy, color, position };\n    return _486;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _89_lift);\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _259;\n    if (has_prev)\n    {\n        _259 = _254_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _259 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    float4 _289 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_uv = param_6.uv;\n    fa_vertex_color = param_6.color;\n    fa_pre_depth = -mul(_289, _62_fa_light_vp).z;\n    fa_pre_r0 = float3(_62_fa_light_vp[0].x, _62_fa_light_vp[1].x, _62_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_62_fa_light_vp[0].y, _62_fa_light_vp[1].y, _62_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_62_fa_light_vp[0].z, _62_fa_light_vp[1].z, _62_fa_light_vp[2].z);\n    gl_Position = mul(_289, _62_fa_view_proj);\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_259)\n    {\n        fa_vtime.x = _254_fa_vel_on.y;\n        float4x4 param_7 = fa_prev_model();\n        float3 param_8 = position;\n        float3 param_9 = normal;\n        float4 param_10 = tangent;\n        float2 param_11 = texcoord0;\n        float4 param_12 = color;\n        VertexData param_13 = fa_vertex_data(param_7, param_8, param_9, param_10, param_11, param_12);\n        vertex(param_13);\n        fa_vel_cur = float3(mul(_289, _254_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_13.world_pos, 1.0f), _254_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _230_fa_camera_pos : packoffset(c0);\n    float4 _230_fa_ambient : packoffset(c1);\n    float4 _230_fa_base_color : packoffset(c2);\n    float4 _230_fa_emissive : packoffset(c3);\n    float4 _230_fa_model_emissive : packoffset(c4);\n    float4 _230_fa_pbr : packoffset(c5);\n    float4 _230_fa_maps : packoffset(c6);\n    float4 _230_fa_fog : packoffset(c7);\n    float4 _230_fa_fog_b : packoffset(c8);\n    float4 _230_fa_fog_c : packoffset(c9);\n    float4 _230_fa_counts : packoffset(c10);\n    float4 _230_fa_env_sky : packoffset(c11);\n    float4 _230_fa_env_horizon : packoffset(c12);\n    float4 _230_fa_time : packoffset(c13);\n    float4 _230_fa_cl_vpx : packoffset(c14);\n    float4 _230_fa_cl_vpy : packoffset(c15);\n    float4 _230_fa_cl_vpw : packoffset(c16);\n    float4 _230_fa_cl_fwd : packoffset(c17);\n    float4 _230_fa_cl_grid : packoffset(c18);\n    float4 _230_fa_cl_info : packoffset(c19);\n    float4 _230_fa_layers_a : packoffset(c20);\n    float4 _230_fa_layers_b : packoffset(c21);\n    float4 _230_fa_layers_c : packoffset(c22);\n    float4 _230_fa_layers_d : packoffset(c23);\n    float4 _230_fa_ct_a : packoffset(c24);\n    float4 _230_fa_ct_b : packoffset(c25);\n    float4 _230_fa_ct_vpx : packoffset(c26);\n    float4 _230_fa_ct_vpy : packoffset(c27);\n    float4 _230_fa_ct_vpw : packoffset(c28);\n    float4 _230_fa_ct_fwd : packoffset(c29);\n    float4 _230_fa_tr_a : packoffset(c30);\n    float4 _230_fa_tr_b : packoffset(c31);\n    float4 _230_fa_probe_sh[9] : packoffset(c32);\n    float4 _230_fa_atlas : packoffset(c41);\n    float4 _230_fa_rpa_tile : packoffset(c42);\n    float4 _230_fa_rpa_pos : packoffset(c43);\n    float4 _230_fa_rpa_bx : packoffset(c44);\n    float4 _230_fa_rpa_by : packoffset(c45);\n    float4 _230_fa_rpa_bz : packoffset(c46);\n    float4 _230_fa_rpb_tile : packoffset(c47);\n    float4 _230_fa_rpb_pos : packoffset(c48);\n    float4 _230_fa_rpb_bx : packoffset(c49);\n    float4 _230_fa_rpb_by : packoffset(c50);\n    float4 _230_fa_rpb_bz : packoffset(c51);\n    float4 _230_fa_gi : packoffset(c52);\n    float4 _230_fa_gi_px : packoffset(c53);\n};\n\nTexture2D<float4> height : register(t5);\nSamplerState height_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _196 = fa_linear_to_srgb(param);\n        c = _196;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _204 = fa_srgb_to_linear(param_1);\n            c = _204;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _56;\n    if (i.front_facing)\n    {\n        _56 = i.world_normal;\n    }\n    else\n    {\n        _56 = -i.world_normal;\n    }\n    float3 _81 = normalize(i.world_tangent.xyz - (_56 * dot(_56, i.world_tangent.xyz)));\n    float3 _109 = normalize(((_81 * m.x) + ((cross(_56, _81) * i.world_tangent.w) * m.y)) + (_56 * m.z));\n    float3 _112;\n    if (i.front_facing)\n    {\n        _112 = _109;\n    }\n    else\n    {\n        _112 = -_109;\n    }\n    return _112;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _230_fa_env_horizon.w);\n    float param = _230_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _245 = fa_tex_fix(param_2, param_3);\n    float4 _856 = base_t;\n    _856.x = _245.x;\n    _856.y = _245.y;\n    _856.z = _245.z;\n    base_t = _856;\n    float4 _261 = (_856 * _230_fa_base_color) * i.vertex_color;\n    float3 _811 = i.world_normal;\n    if (_230_fa_maps.z > 0.5f)\n    {\n        float param_4 = _230_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _230_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _296 = fa_tex_fix(param_6, param_7);\n        float3 _300 = (_296 * 2.0f) - 1.0f.xxx;\n        float2 _305 = _300.xy * _230_fa_maps.x;\n        float3 _864 = _300;\n        _864.x = _305.x;\n        _864.y = _305.y;\n        SurfaceInput param_8 = i;\n        float3 param_9 = _864;\n        _811 = fa_tangent_normal(param_8, param_9);\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _230_fa_env_horizon.w);\n    float param_10 = _230_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _336 = fa_tex_fix(param_12, param_13);\n    float4 _867 = mrt;\n    _867.x = _336.x;\n    _867.y = _336.y;\n    _867.z = _336.z;\n    mrt = _867;\n    float4 _368 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _230_fa_env_horizon.w);\n    float param_14 = _230_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _368.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _380 = fa_tex_fix(param_16, param_17);\n    float param_18 = _230_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _230_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _412 = fa_tex_fix(param_20, param_21);\n    float _816 = _230_fa_layers_a.x;\n    float _817 = _230_fa_layers_a.y;\n    float _820 = _230_fa_layers_a.z;\n    float _819 = _230_fa_layers_b.w;\n    float _822 = _230_fa_layers_c.x;\n    if (_230_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_230_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _816 *= _380.y;\n            _817 *= _380.z;\n            _819 *= _368.w;\n        }\n        if (_230_fa_layers_c.z > 1.5f)\n        {\n            _820 *= mrt.x;\n            _822 *= mrt.w;\n        }\n    }\n    Surface _849 = { _261.xyz, _261.w, _811, clamp(_230_fa_pbr.x * _336.z, 0.0f, 1.0f), clamp(_230_fa_pbr.y * _336.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_230_fa_maps.y * (_380.x - 1.0f)), _230_fa_emissive.xyz + (_230_fa_model_emissive.xyz * _412), _816, _817, _230_fa_layers_b.xyz, _819, _820, _230_fa_layers_a.w, _822, _230_fa_layers_c.y, _230_fa_layers_d.xyz, _230_fa_tr_a.x, _230_fa_tr_a.y, _230_fa_tr_b.xyz, _230_fa_tr_a.z };\n    return _849;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.albedo *= lerp(0.5f, 1.0f, height.Sample(height_smp, i.uv).x);\n}\n\nvoid frag_main()\n{\n    fa_inst_load();\n    float3 _706 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _706 = -_706;\n    }\n    float3 _564 = normalize(_230_fa_camera_pos.xyz - fa_world_pos);\n    SurfaceInput _719 = { fa_world_pos, _706, fa_world_tangent, fa_uv, fa_vertex_color, _564, gl_FrontFacing };\n    SurfaceInput param = _719;\n    SurfaceInput _727 = { fa_world_pos, _706, fa_world_tangent, fa_uv, fa_vertex_color, _564, gl_FrontFacing };\n    SurfaceInput param_1 = _727;\n    Surface param_2 = fa_standard_surface(param);\n    surface(param_1, param_2);\n    float3 _579 = normalize(param_2.normal);\n    float3 _594 = normalize(float3(dot(fa_pre_r0, _579), dot(fa_pre_r1, _579), dot(fa_pre_r2, _579)));\n    float _606 = _594.z;\n    float2 e = _594.xy / ((abs(_594.x) + abs(_594.y)) + abs(_606)).xx;\n    if (_606 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _650 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _657;\n    if (_650)\n    {\n        _657 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _657 = _650;\n    }\n    if (_657)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 176,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_62",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_89",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_254",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 864,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_230",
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
    "prepass_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _79_fa_view_proj : packoffset(c0);\n    row_major float4x4 _79_fa_light_vp : packoffset(c4);\n    float4 _79_fa_uv_scale : packoffset(c8);\n    float4 _79_fa_time : packoffset(c9);\n    float4 _79_fa_lm_so : packoffset(c10);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _105_lift : packoffset(c0);\n    float _105_fa_pad0 : packoffset(c0.y);\n    float _105_fa_pad1 : packoffset(c0.z);\n    float _105_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _242_fa_joint_rows[192] : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _494_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _494_fa_vel_prev_vp : packoffset(c4);\n    float4 _494_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\nTexture2D<float4> fa_prev_pal_tex : register(t1);\nSamplerState fa_prev_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights)\n{\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _233 = int((joints[i] * 255.0f) + 0.5f) * 3;\n        r0 += (_242_fa_joint_rows[_233] * weights[i]);\n        r1 += (_242_fa_joint_rows[_233 + 1] * weights[i]);\n        r2 += (_242_fa_joint_rows[_233 + 2] * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _79_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _145 = cross(model[1].xyz, model[2].xyz);\n    float _149 = (dot(model[0].xyz, _145) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _746 = { mul(float4(position, 1.0f), model).xyz, (((_145 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _149, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _149), texcoord0 * _79_fa_uv_scale.xy, color, position };\n    return _746;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _105_lift);\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(float4 joints, float4 weights, int base)\n{\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _356 = base + (int((joints[i] * 255.0f) + 0.5f) * 3);\n        int param = _356;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _356 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _356 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(_494_fa_vel_on.w + 0.5f);\n    return mul(fa_prev_skin_matrix(param_3, param_4, param_5), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _498;\n    if (has_prev)\n    {\n        _498 = _494_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _498 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    float4 _528 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_uv = param_6.uv;\n    fa_vertex_color = param_6.color;\n    fa_pre_depth = -mul(_528, _79_fa_light_vp).z;\n    fa_pre_r0 = float3(_79_fa_light_vp[0].x, _79_fa_light_vp[1].x, _79_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_79_fa_light_vp[0].y, _79_fa_light_vp[1].y, _79_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_79_fa_light_vp[0].z, _79_fa_light_vp[1].z, _79_fa_light_vp[2].z);\n    gl_Position = mul(_528, _79_fa_view_proj);\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_498)\n    {\n        fa_vtime.x = _494_fa_vel_on.y;\n        float4x4 param_7 = fa_prev_model();\n        float3 param_8 = position;\n        float3 param_9 = normal;\n        float4 param_10 = tangent;\n        float2 param_11 = texcoord0;\n        float4 param_12 = color;\n        VertexData param_13 = fa_vertex_data(param_7, param_8, param_9, param_10, param_11, param_12);\n        vertex(param_13);\n        fa_vel_cur = float3(mul(_528, _494_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_13.world_pos, 1.0f), _494_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    float4x4 param_2 = mul(fa_skin_matrix(param, param_1), float4x4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3));\n    float3 param_3 = fa_position;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    float2 param_6 = fa_texcoord0;\n    float4 param_7 = fa_color;\n    bool param_8 = _494_fa_vel_on.z > 0.5f;\n    fa_prepass_vertex(param_2, param_3, param_4, param_5, param_6, param_7, param_8);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _230_fa_camera_pos : packoffset(c0);\n    float4 _230_fa_ambient : packoffset(c1);\n    float4 _230_fa_base_color : packoffset(c2);\n    float4 _230_fa_emissive : packoffset(c3);\n    float4 _230_fa_model_emissive : packoffset(c4);\n    float4 _230_fa_pbr : packoffset(c5);\n    float4 _230_fa_maps : packoffset(c6);\n    float4 _230_fa_fog : packoffset(c7);\n    float4 _230_fa_fog_b : packoffset(c8);\n    float4 _230_fa_fog_c : packoffset(c9);\n    float4 _230_fa_counts : packoffset(c10);\n    float4 _230_fa_env_sky : packoffset(c11);\n    float4 _230_fa_env_horizon : packoffset(c12);\n    float4 _230_fa_time : packoffset(c13);\n    float4 _230_fa_cl_vpx : packoffset(c14);\n    float4 _230_fa_cl_vpy : packoffset(c15);\n    float4 _230_fa_cl_vpw : packoffset(c16);\n    float4 _230_fa_cl_fwd : packoffset(c17);\n    float4 _230_fa_cl_grid : packoffset(c18);\n    float4 _230_fa_cl_info : packoffset(c19);\n    float4 _230_fa_layers_a : packoffset(c20);\n    float4 _230_fa_layers_b : packoffset(c21);\n    float4 _230_fa_layers_c : packoffset(c22);\n    float4 _230_fa_layers_d : packoffset(c23);\n    float4 _230_fa_ct_a : packoffset(c24);\n    float4 _230_fa_ct_b : packoffset(c25);\n    float4 _230_fa_ct_vpx : packoffset(c26);\n    float4 _230_fa_ct_vpy : packoffset(c27);\n    float4 _230_fa_ct_vpw : packoffset(c28);\n    float4 _230_fa_ct_fwd : packoffset(c29);\n    float4 _230_fa_tr_a : packoffset(c30);\n    float4 _230_fa_tr_b : packoffset(c31);\n    float4 _230_fa_probe_sh[9] : packoffset(c32);\n    float4 _230_fa_atlas : packoffset(c41);\n    float4 _230_fa_rpa_tile : packoffset(c42);\n    float4 _230_fa_rpa_pos : packoffset(c43);\n    float4 _230_fa_rpa_bx : packoffset(c44);\n    float4 _230_fa_rpa_by : packoffset(c45);\n    float4 _230_fa_rpa_bz : packoffset(c46);\n    float4 _230_fa_rpb_tile : packoffset(c47);\n    float4 _230_fa_rpb_pos : packoffset(c48);\n    float4 _230_fa_rpb_bx : packoffset(c49);\n    float4 _230_fa_rpb_by : packoffset(c50);\n    float4 _230_fa_rpb_bz : packoffset(c51);\n    float4 _230_fa_gi : packoffset(c52);\n    float4 _230_fa_gi_px : packoffset(c53);\n};\n\nTexture2D<float4> height : register(t5);\nSamplerState height_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _196 = fa_linear_to_srgb(param);\n        c = _196;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _204 = fa_srgb_to_linear(param_1);\n            c = _204;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _56;\n    if (i.front_facing)\n    {\n        _56 = i.world_normal;\n    }\n    else\n    {\n        _56 = -i.world_normal;\n    }\n    float3 _81 = normalize(i.world_tangent.xyz - (_56 * dot(_56, i.world_tangent.xyz)));\n    float3 _109 = normalize(((_81 * m.x) + ((cross(_56, _81) * i.world_tangent.w) * m.y)) + (_56 * m.z));\n    float3 _112;\n    if (i.front_facing)\n    {\n        _112 = _109;\n    }\n    else\n    {\n        _112 = -_109;\n    }\n    return _112;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _230_fa_env_horizon.w);\n    float param = _230_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _245 = fa_tex_fix(param_2, param_3);\n    float4 _856 = base_t;\n    _856.x = _245.x;\n    _856.y = _245.y;\n    _856.z = _245.z;\n    base_t = _856;\n    float4 _261 = (_856 * _230_fa_base_color) * i.vertex_color;\n    float3 _811 = i.world_normal;\n    if (_230_fa_maps.z > 0.5f)\n    {\n        float param_4 = _230_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _230_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _296 = fa_tex_fix(param_6, param_7);\n        float3 _300 = (_296 * 2.0f) - 1.0f.xxx;\n        float2 _305 = _300.xy * _230_fa_maps.x;\n        float3 _864 = _300;\n        _864.x = _305.x;\n        _864.y = _305.y;\n        SurfaceInput param_8 = i;\n        float3 param_9 = _864;\n        _811 = fa_tangent_normal(param_8, param_9);\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _230_fa_env_horizon.w);\n    float param_10 = _230_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _336 = fa_tex_fix(param_12, param_13);\n    float4 _867 = mrt;\n    _867.x = _336.x;\n    _867.y = _336.y;\n    _867.z = _336.z;\n    mrt = _867;\n    float4 _368 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _230_fa_env_horizon.w);\n    float param_14 = _230_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _368.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _380 = fa_tex_fix(param_16, param_17);\n    float param_18 = _230_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _230_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _412 = fa_tex_fix(param_20, param_21);\n    float _816 = _230_fa_layers_a.x;\n    float _817 = _230_fa_layers_a.y;\n    float _820 = _230_fa_layers_a.z;\n    float _819 = _230_fa_layers_b.w;\n    float _822 = _230_fa_layers_c.x;\n    if (_230_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_230_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _816 *= _380.y;\n            _817 *= _380.z;\n            _819 *= _368.w;\n        }\n        if (_230_fa_layers_c.z > 1.5f)\n        {\n            _820 *= mrt.x;\n            _822 *= mrt.w;\n        }\n    }\n    Surface _849 = { _261.xyz, _261.w, _811, clamp(_230_fa_pbr.x * _336.z, 0.0f, 1.0f), clamp(_230_fa_pbr.y * _336.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_230_fa_maps.y * (_380.x - 1.0f)), _230_fa_emissive.xyz + (_230_fa_model_emissive.xyz * _412), _816, _817, _230_fa_layers_b.xyz, _819, _820, _230_fa_layers_a.w, _822, _230_fa_layers_c.y, _230_fa_layers_d.xyz, _230_fa_tr_a.x, _230_fa_tr_a.y, _230_fa_tr_b.xyz, _230_fa_tr_a.z };\n    return _849;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.albedo *= lerp(0.5f, 1.0f, height.Sample(height_smp, i.uv).x);\n}\n\nvoid frag_main()\n{\n    fa_inst_load();\n    float3 _706 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _706 = -_706;\n    }\n    float3 _564 = normalize(_230_fa_camera_pos.xyz - fa_world_pos);\n    SurfaceInput _719 = { fa_world_pos, _706, fa_world_tangent, fa_uv, fa_vertex_color, _564, gl_FrontFacing };\n    SurfaceInput param = _719;\n    SurfaceInput _727 = { fa_world_pos, _706, fa_world_tangent, fa_uv, fa_vertex_color, _564, gl_FrontFacing };\n    SurfaceInput param_1 = _727;\n    Surface param_2 = fa_standard_surface(param);\n    surface(param_1, param_2);\n    float3 _579 = normalize(param_2.normal);\n    float3 _594 = normalize(float3(dot(fa_pre_r0, _579), dot(fa_pre_r1, _579), dot(fa_pre_r2, _579)));\n    float _606 = _594.z;\n    float2 e = _594.xy / ((abs(_594.x) + abs(_594.y)) + abs(_606)).xx;\n    if (_606 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _650 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _657;\n    if (_650)\n    {\n        _657 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _657 = _650;\n    }\n    if (_657)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 176,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_79",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_105",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 3072,
            "struct_name": "fa_skin",
            "inst_name": "_242",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_494",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 864,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_230",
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
            "name": "fa_prev_pal_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
          },
          {
            "slot": 1,
            "stage": "vertex",
            "name": "fa_prev_pal_tex_fa_prev_pal_smp",
            "view_name": "fa_prev_pal_tex",
            "sampler_name": "fa_prev_pal_smp",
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      }
    },
    "shadow": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _54_lift : packoffset(c0);\n    float _54_fa_pad0 : packoffset(c0.y);\n    float _54_fa_pad1 : packoffset(c0.z);\n    float _54_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _151_fa_view_proj : packoffset(c0);\n    row_major float4x4 _151_fa_light_vp : packoffset(c4);\n    float4 _151_fa_uv_scale : packoffset(c8);\n    float4 _151_fa_time : packoffset(c9);\n    float4 _151_fa_lm_so : packoffset(c10);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nvoid fa_inst_begin()\n{\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _94 = cross(model[1].xyz, model[2].xyz);\n    float _99 = (dot(model[0].xyz, _94) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _277 = { mul(float4(position, 1.0f), model).xyz, (((_94 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _99, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _99), texcoord0 * _151_fa_uv_scale.xy, color, position };\n    return _277;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _54_lift);\n}\n\nvoid vert_main()\n{\n    fa_inst_begin();\n    float4x4 param = float4x4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mul(float4(param_6.world_pos, 1.0f), _151_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "inst_name": "_54",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 176,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_151",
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
    "shadow_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _59_lift : packoffset(c0);\n    float _59_fa_pad0 : packoffset(c0.y);\n    float _59_fa_pad1 : packoffset(c0.z);\n    float _59_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _156_fa_view_proj : packoffset(c0);\n    row_major float4x4 _156_fa_light_vp : packoffset(c4);\n    float4 _156_fa_uv_scale : packoffset(c8);\n    float4 _156_fa_time : packoffset(c9);\n    float4 _156_fa_lm_so : packoffset(c10);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _203_fa_joint_rows[192] : packoffset(c0);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float4 fa_joints : TEXCOORD5;\n    float4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights)\n{\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _194 = int((joints[i] * 255.0f) + 0.5f) * 3;\n        r0 += (_203_fa_joint_rows[_194] * weights[i]);\n        r1 += (_203_fa_joint_rows[_194 + 1] * weights[i]);\n        r2 += (_203_fa_joint_rows[_194 + 2] * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nvoid fa_inst_begin()\n{\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _99 = cross(model[1].xyz, model[2].xyz);\n    float _104 = (dot(model[0].xyz, _99) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _398 = { mul(float4(position, 1.0f), model).xyz, (((_99 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _104, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _104), texcoord0 * _156_fa_uv_scale.xy, color, position };\n    return _398;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _59_lift);\n}\n\nvoid vert_main()\n{\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    fa_inst_begin();\n    float4x4 param_2 = mul(fa_skin_matrix(param, param_1), float4x4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3));\n    float3 param_3 = fa_position;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    float2 param_6 = fa_texcoord0;\n    float4 param_7 = fa_color;\n    VertexData param_8 = fa_vertex_data(param_2, param_3, param_4, param_5, param_6, param_7);\n    vertex(param_8);\n    gl_Position = mul(float4(param_8.world_pos, 1.0f), _156_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "inst_name": "_59",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 176,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_156",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 3072,
            "struct_name": "fa_skin",
            "inst_name": "_203",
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
    }
  }
}
