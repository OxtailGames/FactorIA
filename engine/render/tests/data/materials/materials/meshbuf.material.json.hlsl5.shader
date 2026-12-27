{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "9824fa8f210a408f25a2c63768e190f9eae3ffcf5670ed42c235fb5055640b49",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "buffers": [
    {
      "name": "points",
      "binding": 0,
      "stride": 32,
      "access": "read",
      "fields": [
        {
          "name": "pos",
          "type": "vec4",
          "offset": 0
        },
        {
          "name": "tint",
          "type": "vec4",
          "offset": 16
        }
      ]
    }
  ],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\nByteAddressBuffer fa_vs_points : register(t0);\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _407_fa_base_model : packoffset(c0);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _448 = { mul(float4(position, 1.0f), model).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _448;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _169 = _62_fa_stereo.x > 0.5f;\n    int _171;\n    if (_169)\n    {\n        _171 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _171 = gl_InstanceIndex;\n    }\n    if (asfloat(fa_vs_points.Load4(_171 * 32 + 0)).w < 0.5f)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_171 * 32 + 0)).xyz;\n    int _201;\n    if (_169)\n    {\n        _201 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _201 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_201 * 32 + 16));\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _108;\n    if (_100)\n    {\n        _108 = p.w > 0.0f;\n    }\n    else\n    {\n        _108 = _100;\n    }\n    if (_108)\n    {\n        float2 _121 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _122 = p;\n        float _125 = p.w;\n        float _136 = p.w;\n        float2 _137 = (floor(((_122.xy / _125.xx) * _121) + 0.5f.xx) / _121) * _136;\n        p.x = _137.x;\n        p.y = _137.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _149;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _149 = uv * p.w;\n    }\n    else\n    {\n        _149 = uv;\n    }\n    return _149;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _326 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _452 = _326.uv;\n    VertexData param_6 = _326;\n    vertex(param_6);\n    _452 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _355 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _355;\n    float4 param_7 = _355;\n    float4 _358 = fa_retro_snap(param_7);\n    clip = _358;\n    float2 param_8 = _452;\n    float4 param_9 = _358;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _377 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _475 = clip;\n        inside = _475.w + (_377 * _475.x);\n        _475.x = (0.5f * _475.x) + ((0.5f * _377) * _475.w);\n        clip = _475;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = _407_fa_base_model;\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstatic const float _5117[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _725_fa_camera_pos : packoffset(c0);\n    float4 _725_fa_ambient : packoffset(c1);\n    float4 _725_fa_base_color : packoffset(c2);\n    float4 _725_fa_emissive : packoffset(c3);\n    float4 _725_fa_model_emissive : packoffset(c4);\n    float4 _725_fa_pbr : packoffset(c5);\n    float4 _725_fa_maps : packoffset(c6);\n    float4 _725_fa_fog : packoffset(c7);\n    float4 _725_fa_fog_b : packoffset(c8);\n    float4 _725_fa_fog_c : packoffset(c9);\n    float4 _725_fa_counts : packoffset(c10);\n    float4 _725_fa_env_sky : packoffset(c11);\n    float4 _725_fa_env_horizon : packoffset(c12);\n    float4 _725_fa_time : packoffset(c13);\n    float4 _725_fa_cl_vpx : packoffset(c14);\n    float4 _725_fa_cl_vpy : packoffset(c15);\n    float4 _725_fa_cl_vpw : packoffset(c16);\n    float4 _725_fa_cl_fwd : packoffset(c17);\n    float4 _725_fa_cl_grid : packoffset(c18);\n    float4 _725_fa_cl_info : packoffset(c19);\n    float4 _725_fa_layers_a : packoffset(c20);\n    float4 _725_fa_layers_b : packoffset(c21);\n    float4 _725_fa_layers_c : packoffset(c22);\n    float4 _725_fa_layers_d : packoffset(c23);\n    float4 _725_fa_ct_a : packoffset(c24);\n    float4 _725_fa_ct_b : packoffset(c25);\n    float4 _725_fa_ct_vpx : packoffset(c26);\n    float4 _725_fa_ct_vpy : packoffset(c27);\n    float4 _725_fa_ct_vpw : packoffset(c28);\n    float4 _725_fa_ct_fwd : packoffset(c29);\n    float4 _725_fa_tr_a : packoffset(c30);\n    float4 _725_fa_tr_b : packoffset(c31);\n    float4 _725_fa_probe_sh[9] : packoffset(c32);\n    float4 _725_fa_atlas : packoffset(c41);\n    float4 _725_fa_rpa_tile : packoffset(c42);\n    float4 _725_fa_rpa_pos : packoffset(c43);\n    float4 _725_fa_rpa_bx : packoffset(c44);\n    float4 _725_fa_rpa_by : packoffset(c45);\n    float4 _725_fa_rpa_bz : packoffset(c46);\n    float4 _725_fa_rpb_tile : packoffset(c47);\n    float4 _725_fa_rpb_pos : packoffset(c48);\n    float4 _725_fa_rpb_bx : packoffset(c49);\n    float4 _725_fa_rpb_by : packoffset(c50);\n    float4 _725_fa_rpb_bz : packoffset(c51);\n    float4 _725_fa_gi : packoffset(c52);\n    float4 _725_fa_gi_px : packoffset(c53);\n    float4 _725_fa_retro : packoffset(c54);\n    float4 _725_fa_retro_b : packoffset(c55);\n    float4 _725_fa_layers_e : packoffset(c56);\n    float4 _725_fa_layers_f : packoffset(c57);\n    float4 _725_fa_leaf_a : packoffset(c58);\n    float4 _725_fa_leaf_b : packoffset(c59);\n    float4 _725_fa_weather : packoffset(c60);\n    float4 _725_fa_weather2 : packoffset(c61);\n    float4 _725_fa_weather3 : packoffset(c62);\n    float4 _725_fa_weather4 : packoffset(c63);\n    float4 _725_fa_camera_pos_r : packoffset(c64);\n    float4 _725_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2419_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2419_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2419_fa_shadow_info[4] : packoffset(c20);\n    float4 _2419_fa_shadow_split : packoffset(c24);\n    float4 _2419_fa_shadow_cfg : packoffset(c25);\n    float4 _2419_fa_shadow_bias : packoffset(c26);\n    float4 _2419_fa_shadow_eye : packoffset(c27);\n    float4 _2419_fa_shadow_fwd : packoffset(c28);\n    float4 _2419_fa_shadow_lcfg : packoffset(c29);\n};\n\nByteAddressBuffer points : register(t7);\nTexture2D<float4> fa_light_tex : register(t8);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t9);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t11);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t12);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t10);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8326;\n    if (_725_fa_retro_b.z > 0.5f)\n    {\n        _8326 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8326 = uv;\n    }\n    return _8326;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1683 = _725_fa_cl_info.x < 0.0f;\n    bool _1690;\n    if (!_1683)\n    {\n        _1690 = _725_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1690 = _1683;\n    }\n    bool _1698;\n    if (!_1690)\n    {\n        _1698 = _725_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1698 = _1690;\n    }\n    bool _1705;\n    if (!_1698)\n    {\n        _1705 = _725_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1705 = _1698;\n    }\n    bool _1712;\n    if (!_1705)\n    {\n        _1712 = _725_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1712 = _1705;\n    }\n    if (_1712)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1722 = float4(world_pos, 1.0f);\n    float _1728 = dot(_725_fa_cl_vpw, _1722);\n    if (!(_1728 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1750 = float2(dot(_725_fa_cl_vpx, _1722), dot(_725_fa_cl_vpy, _1722)) / _1728.xx;\n    int _1754 = int(_725_fa_cl_grid.x);\n    int _1758 = int(_725_fa_cl_grid.y);\n    int param = (int(_725_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_725_fa_cl_fwd.xyz, world_pos) + _725_fa_cl_fwd.w, _725_fa_cl_grid.w) / _725_fa_cl_grid.w) * _725_fa_cl_grid.z)), 0, int(_725_fa_cl_info.y) - 1) * _1758) + clamp(int(floor(((_1750.y * 0.5f) + 0.5f) * _725_fa_cl_grid.y)), 0, _1758 - 1)) * _1754)) + clamp(int(floor(((_1750.x * 0.5f) + 0.5f) * _725_fa_cl_grid.x)), 0, _1754 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1834 = fa_cluster_texel(param);\n    return int2(int(_1834.x), int(_1834.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _7063 = dot(_725_fa_ct_fwd.xyz, world_pos) + _725_fa_ct_fwd.w;\n    float _7066 = fwidth(_7063);\n    bool _7069 = _725_fa_ct_b.y > 0.5f;\n    bool _7076;\n    if (!_7069)\n    {\n        _7076 = _725_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7076 = _7069;\n    }\n    if (_7076)\n    {\n        fa_rt_slope = min(1.5f * _7066, 0.100000001490116119384765625f * _7063);\n    }\n    fa_cl_ndir = int(_725_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7092 = fa_cluster_lookup(param);\n    fa_cl_slot = _7092.x;\n    fa_cl_local = _7092.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8310 = fa_linear_to_srgb(param);\n        c = _8310;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8318 = fa_srgb_to_linear(param_1);\n            c = _8318;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _609;\n    if (i.front_facing)\n    {\n        _609 = i.world_normal;\n    }\n    else\n    {\n        _609 = -i.world_normal;\n    }\n    float3 _633 = normalize(i.world_tangent.xyz - (_609 * dot(_609, i.world_tangent.xyz)));\n    float3 _660 = normalize(((_633 * m.x) + ((cross(_609, _633) * i.world_tangent.w) * m.y)) + (_609 * m.z));\n    float3 _663;\n    if (i.front_facing)\n    {\n        _663 = _660;\n    }\n    else\n    {\n        _663 = -_660;\n    }\n    return _663;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _725_fa_env_horizon.w);\n    float param = _725_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8472 = fa_tex_fix(param_2, param_3);\n    float4 _11894 = base_t;\n    _11894.x = _8472.x;\n    _11894.y = _8472.y;\n    _11894.z = _8472.z;\n    base_t = _11894;\n    float4 _8486 = (_11894 * _725_fa_base_color) * i.vertex_color;\n    float3 _11616 = i.world_normal;\n    float2 _11639 = 0.0f.xx;\n    if (_725_fa_maps.z > 0.5f)\n    {\n        float param_4 = _725_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _725_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8521 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8521 * 2.0f) - 1.0f.xxx;\n        bool _8528 = _725_fa_layers_f.w > 0.5f;\n        bool _8535;\n        if (_8528)\n        {\n            _8535 = _725_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8535 = _8528;\n        }\n        if (_8535)\n        {\n            _11639 = m.xy;\n        }\n        else\n        {\n            float3 _8544 = m;\n            float2 _8546 = _8544.xy * _725_fa_maps.x;\n            float3 _11902 = _8544;\n            _11902.x = _8546.x;\n            _11902.y = _8546.y;\n            m = _11902;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _11902;\n            _11616 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _725_fa_env_horizon.w);\n    float param_10 = _725_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8576 = fa_tex_fix(param_12, param_13);\n    float4 _11905 = mrt;\n    _11905.x = _8576.x;\n    _11905.y = _8576.y;\n    _11905.z = _8576.z;\n    mrt = _11905;\n    float4 _8606 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _725_fa_env_horizon.w);\n    float param_14 = _725_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _8606.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8617 = fa_tex_fix(param_16, param_17);\n    float param_18 = _725_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _725_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8649 = fa_tex_fix(param_20, param_21);\n    float _11621 = _725_fa_layers_a.x;\n    float _11622 = _725_fa_layers_a.y;\n    float _11625 = _725_fa_layers_a.z;\n    float _11624 = _725_fa_layers_b.w;\n    float _11627 = _725_fa_layers_c.x;\n    if (_725_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_725_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _11621 *= _8617.y;\n            _11622 *= _8617.z;\n            _11624 *= _8606.w;\n        }\n        if (_725_fa_layers_c.z > 1.5f)\n        {\n            _11625 *= mrt.x;\n            _11627 *= mrt.w;\n        }\n    }\n    Surface _11666 = { _8486.xyz, _8486.w, _11616, clamp(_725_fa_pbr.x * _8576.z, 0.0f, 1.0f), clamp(_725_fa_pbr.y * _8576.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_725_fa_maps.y * (_8617.x - 1.0f)), _725_fa_emissive.xyz + (_725_fa_model_emissive.xyz * _8649), _11621, _11622, _725_fa_layers_b.xyz, _11624, _11625, _725_fa_layers_a.w, _11627, _725_fa_layers_c.y, _725_fa_layers_d.xyz, _725_fa_tr_a.x, _725_fa_tr_a.y, _725_fa_tr_b.xyz, _725_fa_tr_a.z, _725_fa_layers_e.x, _725_fa_layers_e.y, _725_fa_layers_e.z, _725_fa_layers_f.xyz, _725_fa_layers_e.w, _11639 };\n    return _11666;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * asfloat(points.Load(28)));\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1914 = rect.zw - rect.xy;\n    float2 _1918 = _1914 * atlas;\n    float2 _1922 = ddx * _1918;\n    float2 _1926 = ddy * _1918;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1914), clamp(0.5f * log2(max(max(dot(_1922, _1922), dot(_1926, _1926)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1959 = _725_fa_counts.y < 0.5f;\n    bool _1966;\n    if (!_1959)\n    {\n        _1966 = _725_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1966 = _1959;\n    }\n    if (_1966)\n    {\n        return;\n    }\n    float3 _1972 = ddx(world_pos);\n    float3 _1975 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1979 = fa_cluster_texel(param);\n    int _1983 = int(_1979.w);\n    if (_1983 < 1)\n    {\n        return;\n    }\n    int _1993 = int(_725_fa_counts.y + 0.5f);\n    int param_1 = _1993;\n    float4 _1997 = fa_light_texel(param_1);\n    float2 _2000 = _1997.yz;\n    int _2004 = int(_1997.w);\n    int param_2 = _1993 + 1;\n    float4 _2009 = fa_light_texel(param_2);\n    float _2010 = _2009.x;\n    int _2016 = int(_725_fa_counts.w + 0.5f) - 1;\n    int _2020 = int(_1979.z);\n    float3 _2285;\n    for (int k = 0; k < _1983; k++)\n    {\n        int _2033 = _2020 + k;\n        int param_3 = _2004 + (_2033 >> 2);\n        int _2050 = (_1993 + 2) + (int(fa_light_texel(param_3)[_2033 & 3]) * 7);\n        int param_4 = _2050 + 6;\n        float4 _2055 = fa_light_texel(param_4);\n        if (((int(_2055.w + 0.5f) >> _2016) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2050;\n        float4 _2070 = fa_light_texel(param_5);\n        int param_6 = _2050 + 1;\n        float4 _2075 = fa_light_texel(param_6);\n        int param_7 = _2050 + 2;\n        float4 _2080 = fa_light_texel(param_7);\n        float3 _2083 = _2070.xyz;\n        float _2088 = dot(_2083, world_pos) + _2070.w;\n        float3 _2090 = _2075.xyz;\n        float _2095 = dot(_2090, world_pos) + _2075.w;\n        float3 _2097 = _2080.xyz;\n        float _2102 = dot(_2097, world_pos) + _2080.w;\n        bool _2107 = abs(_2088) > 0.5f;\n        bool _2115;\n        if (!_2107)\n        {\n            _2115 = abs(_2095) > 0.5f;\n        }\n        else\n        {\n            _2115 = _2107;\n        }\n        bool _2123;\n        if (!_2115)\n        {\n            _2123 = abs(_2102) > 0.5f;\n        }\n        else\n        {\n            _2123 = _2115;\n        }\n        if (_2123)\n        {\n            continue;\n        }\n        float _2138 = clamp(dot(geo_normal, normalize(_2097)) * _2055.z, 0.0f, 1.0f);\n        if (_2138 <= 0.0f)\n        {\n            continue;\n        }\n        float _2158 = (clamp((0.5f - abs(_2102)) * 10.0f, 0.0f, 1.0f) * _2138) * _2055.x;\n        float2 _2166 = float2(_2088 + 0.5f, 0.5f - _2095);\n        float2 _2176 = float2(dot(_2083, _1972), dot(_2090, _1972));\n        float2 _2186 = float2(dot(_2083, _1975), dot(_2090, _1975));\n        int param_8 = _2050 + 5;\n        float4 _2191 = fa_light_texel(param_8);\n        int param_9 = _2050 + 3;\n        float4 _2196 = fa_light_texel(param_9);\n        int param_10 = _2050 + 4;\n        float4 _2201 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2191.xyz;\n        bool _2211 = _2196.z > _2196.x;\n        if (_2211)\n        {\n            float4 param_11 = _2196;\n            float2 param_12 = _2166;\n            float2 param_13 = _2000;\n            float2 param_14 = _2176;\n            float2 param_15 = _2186;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2010 > 0.5f) && (_2010 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2237 = fa_dc_to_linear(param_16);\n                float4 _11717 = tx;\n                _11717.x = _2237.x;\n                _11717.y = _2237.y;\n                _11717.z = _2237.z;\n                tx = _11717;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2158 * tex_a) * _2191.w, 0.0f, 1.0f).xxx);\n        if (_2201.z > _2201.x)\n        {\n            float4 param_17 = _2201;\n            float2 param_18 = _2166;\n            float2 param_19 = _2000;\n            float2 param_20 = _2176;\n            float2 param_21 = _2186;\n            float4 _2281 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2010 > 1.5f)\n            {\n                float3 param_22 = _2281.xyz;\n                float3 _2291 = fa_dc_to_srgb(param_22);\n                _2285 = _2291;\n            }\n            else\n            {\n                _2285 = _2281.xyz;\n            }\n            float3 _2300 = (_2285 * 2.0f) - 1.0f.xxx;\n            float2 _2305 = _2300.xy * _2055.y;\n            float3 _2327 = (normalize(_2083) * _2305.x) + (normalize(_2090) * _2305.y);\n            float3 _2330 = normalize(normal);\n            normal = normalize(lerp(_2330, normalize((_2330 * max(_2300.z, 0.0500000007450580596923828125f)) + (_2327 - (_2330 * dot(_2330, _2327)))), clamp(_2158 * (_2211 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _8978 = ix < org.x;\n    bool _8987;\n    if (!_8978)\n    {\n        _8987 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8987 = _8978;\n    }\n    bool _8995;\n    if (!_8987)\n    {\n        _8995 = iz < org.y;\n    }\n    else\n    {\n        _8995 = _8987;\n    }\n    bool _9004;\n    if (!_8995)\n    {\n        _9004 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9004 = _8995;\n    }\n    if (_9004)\n    {\n        return 0.0f;\n    }\n    int _9014 = ((ix & 31) * 32) + (iz & 31);\n    int _9019 = base + (_9014 >> 2);\n    float4 _9030 = fa_light_tex.Load(int3(int2(_9019 & 1023, _9019 >> 10), 0));\n    int _9033 = _9014 & 3;\n    float _9037;\n    if (_9033 == 0)\n    {\n        _9037 = _9030.x;\n    }\n    else\n    {\n        float _9045;\n        if (_9033 == 1)\n        {\n            _9045 = _9030.y;\n        }\n        else\n        {\n            float _9053;\n            if (_9033 == 2)\n            {\n                _9053 = _9030.z;\n            }\n            else\n            {\n                _9053 = _9030.w;\n            }\n            _9045 = _9053;\n        }\n        _9037 = _9045;\n    }\n    return float(y < (_9037 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_725_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _9083 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _9088 = _9083.xz - 0.5f.xx;\n    float2 _9091 = floor(_9088);\n    float2 _9095 = _9088 - _9091;\n    int _9099 = int(_9091.x);\n    int _9103 = int(_9091.y);\n    int _9107 = int(_725_fa_weather3.x);\n    int2 _9115 = int2(int(_725_fa_weather3.y), int(_725_fa_weather3.z));\n    int param = _9099;\n    int param_1 = _9103;\n    float _9123 = _9083.y;\n    float param_2 = _9123;\n    int param_3 = _9107;\n    int2 param_4 = _9115;\n    int _9131 = _9099 + 1;\n    int param_5 = _9131;\n    int param_6 = _9103;\n    float param_7 = _9123;\n    int param_8 = _9107;\n    int2 param_9 = _9115;\n    int _9145 = _9103 + 1;\n    int param_10 = _9099;\n    int param_11 = _9145;\n    float param_12 = _9123;\n    int param_13 = _9107;\n    int2 param_14 = _9115;\n    int param_15 = _9131;\n    int param_16 = _9145;\n    float param_17 = _9123;\n    int param_18 = _9107;\n    int2 param_19 = _9115;\n    float _9175 = _9095.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9175), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9175), _9095.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _725_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _8765 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _8775 = _8765 + dot(_8765, _8765.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_8775.x + _8775.y) * _8775.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _8789 = floor(p);\n    float2 _8792 = frac(p);\n    float2 _8800 = (_8792 * _8792) * (3.0f.xx - (_8792 * 2.0f));\n    float2 _8805 = mod(_8789, period.xx);\n    float2 _8812 = mod(_8789 + 1.0f.xx, period.xx);\n    float2 param = _8805;\n    float2 param_1 = float2(_8812.x, _8805.y);\n    float _8824 = _8800.x;\n    float2 param_2 = float2(_8805.x, _8812.y);\n    float2 param_3 = _8812;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _8824), lerp(fa_hash21(param_2), fa_hash21(param_3), _8824), _8800.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _8867 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_8867 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _8875 = xz * 3.0f;\n    float2 _8881 = mod(floor(_8875), 3840.0f.xx);\n    float2 param = _8881 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _8899 = frac(_8875) - 0.5f.xx;\n    float2 param_1 = _8881 + 3.0f.xx;\n    float2 param_2 = _8881 + 29.0f.xx;\n    float2 _8917 = _8899 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _8881 + 17.0f.xx;\n    float _8929 = frac((_725_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _8932 = length(_8917);\n    float _8937 = _8932 - (_8929 * 0.3499999940395355224609375f);\n    return (_8917 / max(_8932, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_8937 * 70.0f) * (((1.0f - _8929) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_8937)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_8899.x), abs(_8899.y))))) * _8867);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _9191 = clamp(_725_fa_weather.x, 0.0f, 1.0f);\n    float wet = _9191;\n    float _9195 = clamp(_725_fa_weather.y, 0.0f, 1.0f);\n    float snow = _9195;\n    float _9199 = clamp(_725_fa_weather.w, 0.0f, 1.0f);\n    float pud = _9199;\n    if (((_9191 <= 0.0f) && (_9195 <= 0.0f)) && (_9199 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9217 = 1.0f - fa_shelter(param);\n    float _9219 = wet;\n    float _9220 = _9219 * _9217;\n    wet = _9220;\n    float _9222 = snow;\n    float _9223 = _9222 * _9217;\n    snow = _9223;\n    float _9225 = pud;\n    float _9226 = _9225 * _9217;\n    pud = _9226;\n    if (((_9220 <= 0.0f) && (_9223 <= 0.0f)) && (_9226 <= 0.0f))\n    {\n        return;\n    }\n    float3 _9241 = s.normal;\n    float _9245 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_9241).y);\n    float _9248 = s.metallic;\n    float _9250 = 1.0f - clamp(_9248, 0.0f, 1.0f);\n    float _9254 = 1.0f - _9245;\n    float _9255 = wet * _9254;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9255) * _9250));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9255);\n    float _9278 = (0.300000011920928955078125f * _9255) * _9250;\n    if (_9278 > s.clearcoat)\n    {\n        s.clearcoat = _9278;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9291;\n    if (pud > 0.0f)\n    {\n        _9291 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9291 = 0.0f;\n    }\n    if (_9291 > 0.0f)\n    {\n        float2 _9309 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _9309 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_9309 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _9342 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _9291) * _9254;\n        if (_9342 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _9342.xxx);\n            float _9357 = clamp(_725_fa_weather2.x, 0.0f, 1.0f);\n            if (_9357 > 0.0f)\n            {\n                float2 param_5 = _9309;\n                float param_6 = _9357;\n                float param_7 = fa_footprint;\n                float2 _9369 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_9369.x, 0.0f, _9369.y) * _9342);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _9342));\n            s.metallic *= (1.0f - _9342);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _9342);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _9342);\n            s.clearcoat = max(s.clearcoat, _9342);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_725_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_9245 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9254;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _9245);\n    s.clearcoat *= _9254;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5042 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _5050 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _5053 = int(_5042);\n    int _5056 = int(_5050);\n    float _5066 = _5050 - float(_5056);\n    int _5121 = (_5053 * 9) + _5056;\n    int _5141 = ((_5053 + 1) * 9) + _5056;\n    return lerp(lerp(_5117[_5121], _5117[_5121 + 1], _5066), lerp(_5117[_5141], _5117[_5141 + 1], _5066), _5042 - float(_5053));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _11525 = false;\n    float _11526 = 1.0f;\n    float _11527 = 1.0f;\n    float _11528 = 1.0f;\n    float _11529 = 0.0f;\n    float _11530 = 0.0f;\n    float _11531 = 0.0f;\n    float _11532 = 0.0f;\n    float _11534 = 1.0f;\n    bool _11535 = false;\n    float3 _11536 = 0.0f.xxx;\n    float _11537 = 1.0f;\n    float _11538 = 1.0f;\n    float _11539 = 1.0f;\n    float _11540 = 0.0f;\n    float _11541 = 0.0f;\n    float3 _11542 = float3(1.0f, 0.0f, 0.0f);\n    float3 _11543 = float3(0.0f, 0.0f, 1.0f);\n    float _11544 = 1.0f;\n    float _11545 = 1.0f;\n    bool _11546 = false;\n    float _11547 = 0.0f;\n    float3 _11548 = float3(1.0f, 0.0f, 0.0f);\n    float _11549 = 0.0f;\n    float _11550 = 0.0f;\n    float3 _11551 = 1.0f.xxx;\n    float _11552 = 0.0f;\n    float _5201 = clamp(s.specular, 0.0f, 1.0f);\n    float _5205 = clamp(s.ior, 1.0f, 3.0f);\n    bool _5210 = (_5201 != 1.0f) || (_5205 != 1.5f);\n    bool _5219;\n    if (!_5210)\n    {\n        _5219 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _5219 = _5210;\n    }\n    if (_5219)\n    {\n        float _5227 = (_5205 - 1.0f) / (_5205 + 1.0f);\n        f0 = lerp(min((_5227 * _5227).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _5201, s.albedo, metallic.xxx);\n        _11526 = lerp(_5201, 1.0f, metallic);\n        _11525 = true;\n    }\n    float _5254 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_5254 > 0.0f)\n    {\n        float _5262 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _11529 = _5254;\n        _11530 = _5262;\n        float _5269 = _5262 * _5262;\n        _11531 = _5269;\n        _11532 = _5269 * _5269;\n        float _5281 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _11534 = _5281;\n        _11527 = 1.0f - (_5254 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5281, 0.0f, 1.0f), 5.0f))));\n        _11525 = true;\n    }\n    float3 _5300 = max(s.sheen_color, 0.0f.xxx);\n    float _5309 = max(_5300.x, max(_5300.y, _5300.z));\n    if (_5309 > 0.0f)\n    {\n        float _5317 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _11535 = true;\n        _11536 = _5300;\n        _11537 = _5317;\n        _11538 = _5317 * _5317;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _5317;\n        float _5334 = fa_sheen_albedo(param, param_1);\n        _11540 = _5334;\n        _11539 = 1.0f - min(_5309 * _5334, 1.0f);\n        _11525 = true;\n    }\n    _11528 = _11527 * _11539;\n    float _5353 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5353 != 0.0f)\n    {\n        float3 _5368 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5368;\n        if (dot(_5368, _5368) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5380 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5380.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5380.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5380.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5384 = t;\n        float3 _5385 = normalize(_5384);\n        t = _5385;\n        float3 _5410 = normalize((_5385 * cos(s.anisotropy_rotation)) + ((cross(n, _5385) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _11542 = _5410;\n        _11543 = cross(n, _5410);\n        float _5420 = roughness * roughness;\n        float _5426 = lerp(_5420, 1.0f, _5353 * _5353);\n        bool _5428 = _5353 > 0.0f;\n        _11544 = _5428 ? _5426 : _5420;\n        _11545 = _5428 ? _5420 : _5426;\n        _11541 = _5353;\n        _11525 = true;\n    }\n    float _5445 = clamp(s.hair, 0.0f, 1.0f);\n    if (_5445 > 0.0f)\n    {\n        float3 _5460 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5460;\n        if (dot(_5460, _5460) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5471 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_5471.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5471.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5471.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5475 = t_1;\n        float3 _5476 = normalize(_5475);\n        t_1 = _5476;\n        float3 _5485 = cross(n, _5476) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _11548 = normalize((t_1 * s.hair_flow.x) + (_5485 * s.hair_flow.y));\n        }\n        else\n        {\n            _11548 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5485 * sin(s.anisotropy_rotation)));\n        }\n        _11546 = true;\n        _11547 = _5445;\n        _11549 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _11550 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _11551 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _11552 = clamp(s.hair_wrap, 0.0f, 1.0f) * _5445;\n        _11525 = true;\n    }\n    FaLayers _11581 = { _11525, _11526, _11527, _11528, _11529, _11530, _11531, _11532, i.world_normal, _11534, _11535, _11536, _11537, _11538, _11539, _11540, _11541, _11542, _11543, _11544, _11545, _11546, _11547, _11548, _11549, _11550, _11551, _11552 };\n    return _11581;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4256_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4256_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_725_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4197 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4197;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_725_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _4853 = (1.0f - _725_fa_rpa_tile.w) - _725_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _4858 = _725_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_4853 > 0.0005000000237487256526947021484375f)\n    {\n        if (_4858)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _725_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4853;\n            }\n        }\n        else\n        {\n            amb = _725_fa_ambient.xyz * _4853;\n        }\n    }\n    bool _4909 = _725_fa_rpa_tile.w > 0.0f;\n    if (_4909)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _725_fa_rpa_tile.xy;\n            float param_4 = _725_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _725_fa_rpa_tile.w);\n        }\n    }\n    bool _4940 = _725_fa_rpb_tile.w > 0.0f;\n    if (_4940)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _725_fa_rpb_tile.xy;\n            float param_7 = _725_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _725_fa_rpb_tile.w);\n        }\n    }\n    if ((_4858 || _4909) || _4940)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _4217 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _4220 = _4217.x;\n    float _4222 = _4217.z;\n    float2 e = float2(_4220, _4222);\n    if (_4217.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_4222)) * ((_4220 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_4220)) * ((_4222 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _9458 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _9463 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _9468 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _9473 = fa_light_texel(param_3);\n    bool _9476 = _9473.z < 0.5f;\n    bool _9484;\n    if (!_9476)\n    {\n        _9484 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _9484 = _9476;\n    }\n    if (_9484)\n    {\n        return 0.0f.xxx;\n    }\n    float _9491 = max(_9458.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9494 = _9463.xyz;\n    float3 _9498 = _9458.xyz;\n    float3 _9502 = (fa_world_pos - _9498) / _9491.xxx;\n    float3 _9511 = min(_9502 + 0.5f.xxx, (_9494 - 0.5f.xxx) - _9502);\n    float _9520 = min(_9511.x, min(_9511.y, _9511.z));\n    if (!(_9520 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9535 = _9494 - 1.0f.xxx;\n    float3 _9536 = clamp(_9502, 0.0f.xxx, _9535);\n    float3 _9544 = min(floor(_9536), max(_9494 - 2.0f.xxx, 0.0f.xxx));\n    float3 _9548 = _9536 - _9544;\n    float3 _9559 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _9491));\n    int _9564 = int(_9468.y + 0.5f);\n    float _9569 = 0.3257350027561187744140625f * n.y;\n    float _9573 = 0.3257350027561187744140625f * n.z;\n    float _9577 = 0.3257350027561187744140625f * n.x;\n    float _9584 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9591 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9600 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9607 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9620 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _9627 = 8 + int(_9473.w);\n    float _9654;\n    float _9667;\n    float _9681;\n    for (int k = 0; k < _9627; k++)\n    {\n        float _9640 = float(k & 1);\n        float _9644 = float((k >> 1) & 1);\n        float _9648 = float((k >> 2) & 1);\n        if (_9640 > 0.5f)\n        {\n            _9654 = _9548.x;\n        }\n        else\n        {\n            _9654 = 1.0f - _9548.x;\n        }\n        if (_9644 > 0.5f)\n        {\n            _9667 = _9548.y;\n        }\n        else\n        {\n            _9667 = 1.0f - _9548.y;\n        }\n        if (_9648 > 0.5f)\n        {\n            _9681 = _9548.z;\n        }\n        else\n        {\n            _9681 = 1.0f - _9548.z;\n        }\n        float _9691 = (_9654 * _9667) * _9681;\n        if (!(_9691 > 0.0f))\n        {\n            continue;\n        }\n        float3 _9704 = min(_9544 + float3(_9640, _9644, _9648), _9535);\n        int _9724 = int(((_9468.x + _9704.x) + (_9463.x * (_9704.y + (_9463.y * _9704.z)))) + 0.5f);\n        float2 _9739 = float2(float(_9724 % _9564) * 10.0f, 1024.0f + (float(_9724 / _9564) * 11.0f));\n        float2 param_4 = _9739 + float2(9.5f, 10.5f);\n        float4 _9747 = fa_gi_fetch(param_4);\n        bool _9750 = _9747.y < 0.5f;\n        bool _9759;\n        if (!_9750)\n        {\n            _9759 = _9747.x > _9473.y;\n        }\n        else\n        {\n            _9759 = _9750;\n        }\n        if (_9759)\n        {\n            continue;\n        }\n        float3 _9771 = _9559 - (_9498 + (_9704 * _9491));\n        float _9774 = length(_9771);\n        float3 _9780 = _9771 / max(_9774, 9.9999997473787516355514526367188e-05f).xxx;\n        float _9790 = max(9.9999997473787516355514526367188e-05f, (dot(-_9780, n) + 1.0f) * 0.5f);\n        float w = _9691 * (_9790 * _9790);\n        float3 param_5 = _9780;\n        float2 param_6 = (_9739 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _9809 = fa_gi_fetch(param_6);\n        float _9816 = _9774 / max(_9468.z, 9.9999997473787516355514526367188e-05f);\n        float _9819 = _9809.x;\n        if (_9816 > _9819)\n        {\n            float _9832 = max(_9809.y - (_9819 * _9819), 0.0f);\n            float _9837 = _9816 - _9819;\n            float _9846 = _9832 / max(_9832 + (_9837 * _9837), 9.9999999600419720025001879548654e-13f);\n            w *= ((_9846 * _9846) * _9846);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _9739 + float2(0.5f, 10.5f);\n        float2 param_8 = _9739 + float2(1.5f, 10.5f);\n        float2 param_9 = _9739 + float2(2.5f, 10.5f);\n        float2 param_10 = _9739 + float2(3.5f, 10.5f);\n        float2 param_11 = _9739 + float2(4.5f, 10.5f);\n        float2 param_12 = _9739 + float2(5.5f, 10.5f);\n        float2 param_13 = _9739 + float2(6.5f, 10.5f);\n        float2 param_14 = _9739 + float2(7.5f, 10.5f);\n        float2 param_15 = _9739 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _9569)) + (fa_gi_fetch(param_9).xyz * _9573)) + (fa_gi_fetch(param_10).xyz * _9577)) + (fa_gi_fetch(param_11).xyz * _9584)) + (fa_gi_fetch(param_12).xyz * _9591)) + (fa_gi_fetch(param_13).xyz * _9600)) + (fa_gi_fetch(param_14).xyz * _9607)) + (fa_gi_fetch(param_15).xyz * _9620)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_9520 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _9970;\n    if (_725_fa_gi.z > 0.5f)\n    {\n        _9970 = _9473.x;\n    }\n    else\n    {\n        _9970 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_9468.w * _9970);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _9991 = _725_fa_stereo_px.x > 0.0f;\n    bool _9999;\n    if (_9991)\n    {\n        _9999 = gl_FragCoord.x >= _725_fa_stereo_px.x;\n    }\n    else\n    {\n        _9999 = _9991;\n    }\n    float4 _10000;\n    if (_9999)\n    {\n        _10000 = _725_fa_camera_pos_r;\n    }\n    else\n    {\n        _10000 = _725_fa_camera_pos;\n    }\n    float3 _10012 = normalize(_10000.xyz - fa_world_pos);\n    int _10017 = int(_725_fa_gi.x + 0.5f);\n    int _10022 = int(_725_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _10022) && (k < 8); k++)\n    {\n        int param = _10017 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _10012;\n        float3 _10047 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10052 = param_3 * left;\n        acc += (_10047 * _10052);\n        left -= _10052;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_725_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _10081 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _10081;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_725_fa_gi_px.x > 0.5f)\n    {\n        float4 _10123 = float4(fa_world_pos, 1.0f);\n        float2 _10142 = float2(dot(_725_fa_ct_vpx, _10123), dot(_725_fa_ct_vpy, _10123)) / max(dot(_725_fa_ct_vpw, _10123), 9.9999997473787516355514526367188e-05f).xx;\n        float _10151;\n        if (_725_fa_ct_a.y > 0.5f)\n        {\n            _10151 = (_10142.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _10151 = 0.5f - (_10142.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_10142.x * 0.5f) + 0.5f, _10151) * _725_fa_ct_a.zw), int2(0, 0), int2(_725_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_725_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _725_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_725_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_725_fa_cl_info.x) + int(_725_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_725_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7033;\n    if (fa_lm.z > 0.5f)\n    {\n        _7033 = 0.0f;\n    }\n    else\n    {\n        _7033 = 1.0f - clamp(_725_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _7044 = _7033 < 1.0f;\n    bool _7050;\n    if (_7044)\n    {\n        int param = li;\n        _7050 = fa_light_baked(param);\n    }\n    else\n    {\n        _7050 = _7044;\n    }\n    return _7050 ? _7033 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _7272 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _7278;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _7278 = normalize(_7272);\n    }\n    else\n    {\n        _7278 = normalize(_7272 - world_pos);\n    }\n    float3 _7293;\n    if (dot(gn, _7278) < 0.0f)\n    {\n        _7293 = -gn;\n    }\n    else\n    {\n        _7293 = gn;\n    }\n    return _7293;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _793_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _793_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _911 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _924 = (c - (ru * hx)) - p;\n        float3 _930 = ru * (2.0f * hx);\n        float _936 = max(dot(_930, _930), 9.9999999392252902907785028219223e-09f);\n        float _940 = dot(_924, _930);\n        float t = clamp((-_940) / _936, 0.0f, 1.0f);\n        if (_911)\n        {\n            float _955 = dot(r, _930);\n            float _961 = _936 - (_955 * _955);\n            if (abs(_961) > (9.9999997473787516355514526367188e-06f * _936))\n            {\n                t = clamp(((dot(r, _924) * _955) - _940) / _961, 0.0f, 1.0f);\n            }\n        }\n        return (p + _924) + (_930 * t);\n    }\n    float3 q = p;\n    float _993 = dot(r, axis);\n    bool _1001;\n    if (_911)\n    {\n        _1001 = abs(_993) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1001 = _911;\n    }\n    if (_1001)\n    {\n        float _1011 = dot(c - p, axis) / _993;\n        if (_1011 > 0.0f)\n        {\n            q = p + (r * _1011);\n        }\n    }\n    float3 _1024 = q - c;\n    float2 xy = float2(dot(_1024, ru), dot(_1024, uu));\n    if (shape > 0.5f)\n    {\n        float _1039 = length(xy);\n        if (_1039 > hx)\n        {\n            xy *= (hx / _1039);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _675 = abs(d);\n    float _677 = _675.x;\n    float _679 = _675.y;\n    bool _680 = _677 >= _679;\n    bool _688;\n    if (_680)\n    {\n        _688 = _677 >= _675.z;\n    }\n    else\n    {\n        _688 = _680;\n    }\n    int _689;\n    if (_688)\n    {\n        _689 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _702;\n        if (_679 >= _675.z)\n        {\n            _702 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _702 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _689 = _702;\n    }\n    return _689;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _831 = dot(d, right);\n    float _835 = dot(d, up);\n    float _846;\n    if (((_831 * _831) + (_835 * _835)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _846 = atan2(_835, _831) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _846 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_846 - floor(_846)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1077 = fa_light_base(param);\n    bool _1081 = _725_fa_ambient.w > 4.5f;\n    int param_1 = _1077;\n    float4 _1085 = fa_light_texel(param_1);\n    int param_2 = _1077 + 1;\n    float4 _1090 = fa_light_texel(param_2);\n    float _1093 = _1090.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1103 = _1081 && (_1093 > 2.5f);\n    fa_light_is_area = _1103;\n    bool _1105 = _1093 < 0.5f;\n    float3 l;\n    if (_1105)\n    {\n        l = normalize(_1085.xyz);\n        if (_1081)\n        {\n            int param_3 = _1077 + 6;\n            float4 _1119 = fa_light_texel(param_3);\n            if (_1119.z > 0.5f)\n            {\n                int param_4 = _1077 + 4;\n                float4 _1129 = fa_light_texel(param_4);\n                int param_5 = _1077 + 5;\n                float4 _1134 = fa_light_texel(param_5);\n                float2 param_6 = _1119.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1129.xyz) * _1129.w, (-dot(world_pos, _1134.xyz)) * _1134.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1164 = _1085.xyz;\n        float3 _1166 = _1164 - world_pos;\n        float3 to_light = _1166;\n        float _1169 = length(_1166);\n        float reach = _1169;\n        bool front = true;\n        if (_1103)\n        {\n            int param_8 = _1077 + 7;\n            reach = max(_1169 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1077 + 4;\n            float4 _1193 = fa_light_texel(param_9);\n            int param_10 = _1077 + 5;\n            float4 _1198 = fa_light_texel(param_10);\n            int param_11 = _1077 + 6;\n            float4 _1203 = fa_light_texel(param_11);\n            float _1204 = _1203.w;\n            int param_12 = _1077 + 2;\n            float3 _1211 = normalize(fa_light_texel(param_12).xyz);\n            bool _1213 = _1204 > 1.5f;\n            bool _1221;\n            if (!_1213)\n            {\n                _1221 = dot(_1211, to_light) < 0.0f;\n            }\n            else\n            {\n                _1221 = _1213;\n            }\n            front = _1221;\n            float3 r = 0.0f.xxx;\n            bool _1228 = _725_fa_stereo_px.x > 0.0f;\n            bool _1239;\n            if (_1228)\n            {\n                _1239 = gl_FragCoord.x >= _725_fa_stereo_px.x;\n            }\n            else\n            {\n                _1239 = _1228;\n            }\n            float4 _1240;\n            if (_1239)\n            {\n                _1240 = _725_fa_camera_pos_r;\n            }\n            else\n            {\n                _1240 = _725_fa_camera_pos;\n            }\n            float3 _1253 = _1240.xyz - world_pos;\n            bool _1257 = dot(n, n) > 0.5f;\n            bool _1265;\n            if (_1257)\n            {\n                _1265 = dot(_1253, _1253) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1265 = _1257;\n            }\n            if (_1265)\n            {\n                r = reflect(-normalize(_1253), normalize(n));\n            }\n            float3 param_13 = _1164;\n            float3 param_14 = _1211;\n            float3 param_15 = _1193.xyz;\n            float3 param_16 = _1198.xyz;\n            float param_17 = _1193.w;\n            float param_18 = _1198.w;\n            float param_19 = _1204;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1301 = length(to_light);\n        dist = _1301;\n        l = to_light / max(_1301, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1315 = reach / max(_1085.w, 0.001000000047497451305389404296875f);\n        float _1321 = clamp(1.0f - (_1315 * _1315), 0.0f, 1.0f);\n        float _1323;\n        if (front)\n        {\n            _1323 = _1321 * _1321;\n        }\n        else\n        {\n            _1323 = 0.0f;\n        }\n        atten = _1323;\n        bool _1334 = _1093 < 2.5f;\n        if ((_1093 > 1.5f) && _1334)\n        {\n            int param_22 = _1077 + 2;\n            float4 _1342 = fa_light_texel(param_22);\n            float _1352 = _1342.w;\n            int param_23 = _1077 + 3;\n            float4 _1357 = fa_light_texel(param_23);\n            float _1358 = _1357.x;\n            float cos_inner = _1358;\n            if (_1358 > 1.5f)\n            {\n                cos_inner = lerp(_1352, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1352, cos_inner, dot(-l, normalize(_1342.xyz)));\n        }\n        if (_1081 && (_1093 < 1.5f))\n        {\n            int param_24 = _1077 + 6;\n            float4 _1382 = fa_light_texel(param_24);\n            if (_1382.z > 0.5f)\n            {\n                float3 _1390 = -to_light;\n                int param_25 = _1077 + 4;\n                int param_26 = _1077 + 5;\n                float3 _1404 = fa_light_texel(param_25).xyz;\n                float3 _1408 = fa_light_texel(param_26).xyz;\n                float3 _1417 = float3(dot(_1390, _1404), dot(_1390, _1408), dot(_1390, cross(_1404, _1408)));\n                float3 param_27 = _1417;\n                int _1421 = fa_cube_face(param_27);\n                int param_28 = _1421;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1448 = float2(dot(_1417, cross(param_29, param_30)), dot(_1417, param_30)) / max(dot(_1417, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1452 = _1421 / 3;\n                float2 param_31 = _1382.xy + (float2(float(_1421 - (_1452 * 3)), float(_1452)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1448.x), 0.5f - (0.5f * _1448.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1077 + 7;\n            float4 _1482 = fa_light_texel(param_33);\n            if (_1482.z > 0.5f)\n            {\n                int param_34 = _1077 + 2;\n                int param_35 = _1077 + 4;\n                int param_36 = _1077 + 5;\n                float2 param_37 = _1482.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1081 && _1334)\n            {\n                int param_42 = _1077 + 6;\n                float4 _1529 = fa_light_texel(param_42);\n                int param_43 = _1077 + 7;\n                float4 _1534 = fa_light_texel(param_43);\n                bool _1537 = _1529.z > 0.5f;\n                bool _1544;\n                if (!_1537)\n                {\n                    _1544 = _1534.z > 0.5f;\n                }\n                else\n                {\n                    _1544 = _1537;\n                }\n                if (_1544)\n                {\n                    int param_44 = _1077 + 2;\n                    float4 _1551 = fa_light_texel(param_44);\n                    float3 _1555 = normalize(_1551.xyz);\n                    int param_45 = _1077 + 4;\n                    float4 _1560 = fa_light_texel(param_45);\n                    int param_46 = _1077 + 5;\n                    float4 _1565 = fa_light_texel(param_46);\n                    if (_1537)\n                    {\n                        float3 _1573 = -to_light;\n                        float _1580 = _1551.w;\n                        float _1596 = 0.5f / max(dot(_1573, _1555) * (sqrt(max(1.0f - (_1580 * _1580), 0.0f)) / max(_1580, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1529.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1573, _1560.xyz) * _1596), 0.5f - (dot(_1573, _1565.xyz) * _1596));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1534.z > 0.5f)\n                    {\n                        float2 param_49 = _1534.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1555;\n                        float3 param_52 = _1560.xyz;\n                        float3 param_53 = _1565.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11513 = _1090.xyz * atten;\n    if (_1081)\n    {\n        _11513 *= fa_light_tint;\n    }\n    int _1665;\n    if (_1105)\n    {\n        _1665 = 0;\n    }\n    else\n    {\n        _1665 = ((_1093 > 1.5f) && (_1093 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _11524 = { l, _11513, atten, 1.0f, dist, _1665 };\n    return _11524;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2409;\n    if (i == 0)\n    {\n        _2409 = _2419_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2425;\n        if (i == 1)\n        {\n            _2425 = _2419_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2433;\n            if (i == 2)\n            {\n                _2433 = _2419_fa_shadow_split.z;\n            }\n            else\n            {\n                _2433 = _2419_fa_shadow_split.w;\n            }\n            _2425 = _2433;\n        }\n        _2409 = _2425;\n    }\n    return _2409;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2466 = fa_shadow_depth(param, param_1);\n    float _2470;\n    if (conv.x < 0.5f)\n    {\n        _2470 = _2466;\n    }\n    else\n    {\n        _2470 = (conv.y * conv.z) / (conv.z - (_2466 * (conv.z - conv.y)));\n    }\n    return _2470;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2370;\n    if (gl_FragCoord.x >= _725_fa_stereo_px.x)\n    {\n        _2370 = _725_fa_stereo_px.x;\n    }\n    else\n    {\n        _2370 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2370, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2516 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2522 = float2(cos(_2516), sin(_2516));\n    float2 dir = _2522;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2531;\n        if (k < 0.0f)\n        {\n            _2531 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2531 = k;\n        }\n        float _2550 = clamp((_2531 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2569 = sqrt((float(i) + 0.5f) * 0.0625f) * _2550;\n            float2 param_3 = uv + (dir * (_2419_fa_shadow_bias.zw * _2569));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2583 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2583 < (zr - (_2569 * plane)))\n            {\n                sum += _2583;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2611 = sum / cnt;\n        float _2621;\n        if (k < 0.0f)\n        {\n            _2621 = (-k) / max(_2611, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2621 = k;\n        }\n        radius = clamp(((max(zr - _2611, 0.0f) * unit) * _2621) / texel_m, 1.5f, 16.0f);\n        dir = _2522;\n    }\n    float lit = 0.0f;\n    int _2647 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2647; i_1++)\n    {\n        float _2666 = sqrt((float(i_1) + 0.5f) / float(_2647)) * radius;\n        float2 param_7 = uv + (dir * (_2419_fa_shadow_bias.zw * _2666));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2666 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2647);\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2712 = max(_2419_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2717 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2723 = sqrt(1.0f - (_2717 * _2717));\n    float _2731 = min(_2723 / max(_2717, 0.20000000298023223876953125f), 4.0f);\n    float _2736;\n    if (_2419_fa_shadow_bias.y > 0.0f)\n    {\n        _2736 = _2419_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2736 = 1.5f * _2419_fa_shadow_info[ci].x;\n    }\n    float4 _2761 = mul(float4(world + (n * (_2736 * _2723)), 1.0f), _2419_fa_shadow_mat[ci]);\n    float _2768 = _2761.x;\n    bool _2771 = _2768 < _2419_fa_shadow_rect[ci].x;\n    bool _2780;\n    if (!_2771)\n    {\n        _2780 = _2768 > _2419_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2780 = _2771;\n    }\n    bool _2789;\n    if (!_2780)\n    {\n        _2789 = _2761.y < _2419_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2789 = _2780;\n    }\n    bool _2798;\n    if (!_2789)\n    {\n        _2798 = _2761.y > _2419_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2798 = _2789;\n    }\n    bool _2805;\n    if (!_2798)\n    {\n        _2805 = _2761.z > 1.0f;\n    }\n    else\n    {\n        _2805 = _2798;\n    }\n    if (_2805)\n    {\n        return -1.0f;\n    }\n    float _2813;\n    if (_2419_fa_shadow_bias.x > 0.0f)\n    {\n        _2813 = _2419_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2813 = 1.5f * _2419_fa_shadow_info[ci].x;\n    }\n    float2 param = _2761.xy;\n    float4 param_1 = _2419_fa_shadow_rect[ci];\n    float param_2 = _2761.z - ((_2813 * (1.0f + (0.5f * _2731))) / _2712);\n    float param_3 = _2419_fa_shadow_info[ci].x;\n    float param_4 = _2712;\n    float param_5 = _2712 * 0.25f;\n    float param_6 = ((_2419_fa_shadow_info[ci].x * min(_2731, 3.0f)) * 0.5f) / _2712;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2419_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2419_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_725_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3191 = int(_2419_fa_shadow_cfg.x + 0.5f);\n    if (_3191 < 1)\n    {\n        return 1.0f;\n    }\n    float _3206 = dot(world - _2419_fa_shadow_eye.xyz, _2419_fa_shadow_fwd.xyz);\n    int param = _3191 - 1;\n    if (_3206 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _3218 = _3191 > 1;\n    bool _3225;\n    if (_3218)\n    {\n        _3225 = _3206 > _2419_fa_shadow_split.x;\n    }\n    else\n    {\n        _3225 = _3218;\n    }\n    if (_3225)\n    {\n        ci = 1;\n    }\n    bool _3229 = _3191 > 2;\n    bool _3236;\n    if (_3229)\n    {\n        _3236 = _3206 > _2419_fa_shadow_split.y;\n    }\n    else\n    {\n        _3236 = _3229;\n    }\n    if (_3236)\n    {\n        ci = 2;\n    }\n    bool _3240 = _3191 > 3;\n    bool _3247;\n    if (_3240)\n    {\n        _3247 = _3206 > _2419_fa_shadow_split.z;\n    }\n    else\n    {\n        _3247 = _3240;\n    }\n    if (_3247)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3258 = min(_3191, 4);\n    float _3299;\n    for (int c = ci; c < _3258; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3278 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3278;\n            break;\n        }\n        if (_3278 < 0.0f)\n        {\n            continue;\n        }\n        s = _3278;\n        ci = c;\n        if (_2419_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3299 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3299 = _2419_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3318 = _2419_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3299, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_3206 - (fa_shadow_split_at(param_7) - _3318)) / _3318, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3350;\n        if ((ci + 1) < _3191)\n        {\n            _3350 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3350 = 1.0f;\n        }\n        s = lerp(s, _3350, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _3476 = _725_fa_ct_b.y > 0.5f;\n    bool _3482;\n    if (_3476)\n    {\n        _3482 = _725_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3482 = _3476;\n    }\n    if (_3482)\n    {\n        float _3496 = dot(_725_fa_ct_fwd.xyz, fa_world_pos) + _725_fa_ct_fwd.w;\n        float4 _3504 = float4(fa_world_pos, 1.0f);\n        float _3510 = dot(_725_fa_ct_vpw, _3504);\n        if (_3510 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3529 = float2(dot(_725_fa_ct_vpx, _3504), dot(_725_fa_ct_vpy, _3504)) / _3510.xx;\n            float _3534 = (_3529.x * 0.5f) + 0.5f;\n            float _3538;\n            if (_725_fa_ct_a.y > 0.5f)\n            {\n                _3538 = (_3529.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3538 = 0.5f - (_3529.y * 0.5f);\n            }\n            bool _3554 = _3534 >= 0.0f;\n            bool _3560;\n            if (_3554)\n            {\n                _3560 = _3534 < 1.0f;\n            }\n            else\n            {\n                _3560 = _3554;\n            }\n            bool _3566;\n            if (_3560)\n            {\n                _3566 = _3538 >= 0.0f;\n            }\n            else\n            {\n                _3566 = _3560;\n            }\n            bool _3572;\n            if (_3566)\n            {\n                _3572 = _3538 < 1.0f;\n            }\n            else\n            {\n                _3572 = _3566;\n            }\n            if (_3572)\n            {\n                int2 _3588 = clamp(int2(float2(_3534, _3538) * _725_fa_ct_a.zw), int2(0, 0), int2(_725_fa_ct_a.zw) - int2(1, 1));\n                float4 _3596 = fa_screen_tex.Load(int3(_3588, 0));\n                bool _3599 = _3596.w > 0.5f;\n                bool _3615;\n                if (_3599)\n                {\n                    _3615 = abs(_3496 - _3596.x) <= (((0.00200000009499490261077880859375f * _3496) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3615 = _3599;\n                }\n                if (_3615)\n                {\n                    rt_hit = true;\n                    rt_vis = _3596.y;\n                    if (_725_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _3635 = fa_screen_tex.Load(int3(_3588 + int2(int(_725_fa_ct_a.z), 0), 0));\n                        float _3636 = _3635.x;\n                        if (_3636 < 16777214.0f)\n                        {\n                            float param = _3636;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3649 = _725_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _3649)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        sun = fa_shadow_sun(param_1, param_2, param_3);\n    }\n    if (rt_hit)\n    {\n        float _3667;\n        if (_3649)\n        {\n            _3667 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3667 = rt_vis;\n        }\n        return _3667;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _3685 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _3692 = fa_screen_tex.Load(int3(_3685, 0));\n    bool _3695 = _3692.w > 0.5f;\n    bool _3705;\n    if (_3695)\n    {\n        _3705 = abs(d - _3692.x) <= tol;\n    }\n    else\n    {\n        _3705 = _3695;\n    }\n    if (_3705)\n    {\n        best = min(best, mod(floor(_3692.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _3685;\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2871 = _725_fa_pbr.z < 0.5f;\n    bool _2878;\n    if (!_2871)\n    {\n        _2878 = _2419_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2878 = _2871;\n    }\n    if (_2878)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2419_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2891 = fa_light_texel(param);\n    float _2892 = _2891.x;\n    if (_2892 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2901 = int(_2892 + 0.5f);\n    int param_1 = _2901;\n    float4 _2905 = fa_light_texel(param_1);\n    int param_2 = _2901 + 1;\n    float4 _2910 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2913 = _2905.y;\n    if (_2913 > 0.0f)\n    {\n        float _2930 = 1.0f - smoothstep(0.75f * _2913, _2913, length(world - _2419_fa_shadow_eye.xyz));\n        fade = _2930;\n        if (_2930 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2905.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2954 = (_2901 + 2) + (face * 6);\n    int param_4 = _2954;\n    int param_5 = _2954 + 1;\n    int param_6 = _2954 + 3;\n    float4 _2968 = fa_light_texel(param_6);\n    int param_7 = _2954 + 4;\n    float4 _2973 = fa_light_texel(param_7);\n    int param_8 = _2954 + 5;\n    float4 _2978 = fa_light_texel(param_8);\n    float _2990 = _2978.x * max(dot(_2968, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2995 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3018 = clamp(dot(n, _2968.xyz), -1.0f, 1.0f);\n    float _3037 = min(sqrt(1.0f - (_3018 * _3018)) / max(abs(dot(n, world - lpos)) / max(dot(_2968, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _3040 = _2910.y;\n    float _3042;\n    if (_3040 > 0.0f)\n    {\n        _3042 = _3040;\n    }\n    else\n    {\n        _3042 = 1.5f * _2990;\n    }\n    float4 _3062 = float4(world + (n * (_3042 * sqrt(1.0f - (_2995 * _2995)))), 1.0f);\n    float _3066 = dot(_2968, _3062);\n    float _3069 = _2978.y;\n    if (_3066 < _3069)\n    {\n        return 1.0f;\n    }\n    float2 _3084 = float2(dot(fa_light_texel(param_4), _3062), dot(fa_light_texel(param_5), _3062)) / _3066.xx;\n    float _3086 = _3084.x;\n    bool _3089 = _3086 < _2973.x;\n    bool _3098;\n    if (!_3089)\n    {\n        _3098 = _3086 > _2973.z;\n    }\n    else\n    {\n        _3098 = _3089;\n    }\n    bool _3107;\n    if (!_3098)\n    {\n        _3107 = _3084.y < _2973.y;\n    }\n    else\n    {\n        _3107 = _3098;\n    }\n    bool _3116;\n    if (!_3107)\n    {\n        _3116 = _3084.y > _2973.w;\n    }\n    else\n    {\n        _3116 = _3107;\n    }\n    if (_3116)\n    {\n        return 1.0f;\n    }\n    float _3122 = _2910.x;\n    float _3124;\n    if (_3122 > 0.0f)\n    {\n        _3124 = _3122;\n    }\n    else\n    {\n        _3124 = 1.5f * _2990;\n    }\n    float2 param_9 = _3084;\n    float4 param_10 = _2973;\n    float param_11 = _3066 - (_3124 * (1.0f + (0.5f * _3037)));\n    float param_12 = _2990;\n    float param_13 = 1.0f;\n    float param_14 = _2978.z * 0.25f;\n    float param_15 = (_2990 * min(_3037, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _3069, _2978.z);\n    int param_17 = int(_2905.z + 0.5f);\n    float param_18 = _2905.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _3725 = _725_fa_ct_b.w > 0.5f;\n    bool _3731;\n    if (_3725)\n    {\n        _3731 = _725_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3731 = _3725;\n    }\n    bool _3737;\n    if (_3731)\n    {\n        _3737 = _2419_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3737 = _3731;\n    }\n    if (_3737)\n    {\n        int param = (int(_2419_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3749 = fa_light_texel(param);\n        float _3750 = _3749.z;\n        if (_3750 > 0.5f)\n        {\n            traced = true;\n            float _3763 = dot(_725_fa_ct_fwd.xyz, world) + _725_fa_ct_fwd.w;\n            float _3768 = fa_rt_slope;\n            float _3769 = ((0.00200000009499490261077880859375f * _3763) + 0.00999999977648258209228515625f) + _3768;\n            float4 _3775 = float4(world, 1.0f);\n            float _3780 = dot(_725_fa_ct_vpw, _3775);\n            if (_3780 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3797 = float2(dot(_725_fa_ct_vpx, _3775), dot(_725_fa_ct_vpy, _3775)) / _3780.xx;\n                float _3802 = (_3797.x * 0.5f) + 0.5f;\n                float _3806;\n                if (_725_fa_ct_a.y > 0.5f)\n                {\n                    _3806 = (_3797.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3806 = 0.5f - (_3797.y * 0.5f);\n                }\n                bool _3822 = _3802 >= 0.0f;\n                bool _3828;\n                if (_3822)\n                {\n                    _3828 = _3802 < 1.0f;\n                }\n                else\n                {\n                    _3828 = _3822;\n                }\n                bool _3834;\n                if (_3828)\n                {\n                    _3834 = _3806 >= 0.0f;\n                }\n                else\n                {\n                    _3834 = _3828;\n                }\n                bool _3840;\n                if (_3834)\n                {\n                    _3840 = _3806 < 1.0f;\n                }\n                else\n                {\n                    _3840 = _3834;\n                }\n                if (_3840)\n                {\n                    int2 _3847 = int2(_725_fa_ct_a.zw);\n                    int2 _3858 = clamp(int2(float2(_3802, _3806) * _725_fa_ct_a.zw), int2(0, 0), _3847 - int2(1, 1));\n                    bool _3861 = _3750 < 1.5f;\n                    float _3862;\n                    if (_3861)\n                    {\n                        _3862 = 1.0f;\n                    }\n                    else\n                    {\n                        _3862 = (_3750 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3876 = fa_screen_tex.Load(int3(_3858, 0));\n                    bool _3879 = _3876.w > 0.5f;\n                    bool _3889;\n                    if (_3879)\n                    {\n                        _3889 = abs(_3763 - _3876.x) <= _3769;\n                    }\n                    else\n                    {\n                        _3889 = _3879;\n                    }\n                    if (_3889)\n                    {\n                        best = mod(floor(_3876.z / _3862), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _3858;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3858 + int2(-1, -1);\n                        int2 param_2 = _3847;\n                        float param_3 = _3763;\n                        float param_4 = _3769;\n                        float param_5 = _3862;\n                        float param_6 = best;\n                        float _3916 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3916;\n                        int2 param_7 = _3858 + int2(0, -1);\n                        int2 param_8 = _3847;\n                        float param_9 = _3763;\n                        float param_10 = _3769;\n                        float param_11 = _3862;\n                        float param_12 = _3916;\n                        float _3931 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3931;\n                        int2 param_13 = _3858 + int2(1, -1);\n                        int2 param_14 = _3847;\n                        float param_15 = _3763;\n                        float param_16 = _3769;\n                        float param_17 = _3862;\n                        float param_18 = _3931;\n                        float _3946 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3946;\n                        int2 param_19 = _3858 + int2(-1, 0);\n                        int2 param_20 = _3847;\n                        float param_21 = _3763;\n                        float param_22 = _3769;\n                        float param_23 = _3862;\n                        float param_24 = _3946;\n                        float _3961 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3961;\n                        int2 param_25 = _3858 + int2(1, 0);\n                        int2 param_26 = _3847;\n                        float param_27 = _3763;\n                        float param_28 = _3769;\n                        float param_29 = _3862;\n                        float param_30 = _3961;\n                        float _3976 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3976;\n                        int2 param_31 = _3858 + int2(-1, 1);\n                        int2 param_32 = _3847;\n                        float param_33 = _3763;\n                        float param_34 = _3769;\n                        float param_35 = _3862;\n                        float param_36 = _3976;\n                        float _3991 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3991;\n                        int2 param_37 = _3858 + int2(0, 1);\n                        int2 param_38 = _3847;\n                        float param_39 = _3763;\n                        float param_40 = _3769;\n                        float param_41 = _3862;\n                        float param_42 = _3991;\n                        float _4006 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _4006;\n                        int2 param_43 = _3858 + int2(1, 1);\n                        int2 param_44 = _3847;\n                        float param_45 = _3763;\n                        float param_46 = _3769;\n                        float param_47 = _3862;\n                        float param_48 = _4006;\n                        float _4021 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _4021;\n                    }\n                    if ((_725_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _4040 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_3847.x, 0), 0));\n                        float _4044;\n                        if (_3861)\n                        {\n                            _4044 = _4040.y;\n                        }\n                        else\n                        {\n                            float _4052;\n                            if (_3750 < 2.5f)\n                            {\n                                _4052 = _4040.z;\n                            }\n                            else\n                            {\n                                _4052 = _4040.w;\n                            }\n                            _4044 = _4052;\n                        }\n                        if (_4044 < 16777214.0f)\n                        {\n                            float param_49 = _4044;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _4071 = !traced;\n    bool _4078;\n    if (!_4071)\n    {\n        _4078 = _725_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4078 = _4071;\n    }\n    if (_4078)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        m = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6230 = _725_fa_ct_a.x < 0.5f;\n    bool _6237;\n    if (!_6230)\n    {\n        _6237 = _2419_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6237 = _6230;\n    }\n    if (_6237)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2419_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6250 = fa_light_texel(param);\n    float _6251 = _6250.y;\n    float len = _6251;\n    if (_6251 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _6261 = _725_fa_stereo_px.x > 0.0f;\n    bool _6269;\n    if (_6261)\n    {\n        _6269 = gl_FragCoord.x >= _725_fa_stereo_px.x;\n    }\n    else\n    {\n        _6269 = _6261;\n    }\n    float4 _6270;\n    if (_6269)\n    {\n        _6270 = _725_fa_camera_pos_r;\n    }\n    else\n    {\n        _6270 = _725_fa_camera_pos;\n    }\n    float _6281 = length(world - _6270.xyz);\n    float _6290 = 1.0f - smoothstep(0.5f * _725_fa_ct_b.x, _725_fa_ct_b.x, _6281);\n    if (_6290 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6296 = len;\n    float _6299 = min(_6296, 0.89999997615814208984375f * dist);\n    len = _6299;\n    float _6304 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6281);\n    float _6309 = _6304 + (0.5f * _6299);\n    float3 _6315 = world + (gn * _6304);\n    float _6317 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6378;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6332 = (float(k) + _6317) * 0.083333335816860198974609375f;\n        float3 _6340 = _6315 + (l * (_6332 * len));\n        float4 _6346 = float4(_6340, 1.0f);\n        float _6351 = dot(_725_fa_ct_vpw, _6346);\n        if (_6351 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6369 = float2(dot(_725_fa_ct_vpx, _6346), dot(_725_fa_ct_vpy, _6346)) / _6351.xx;\n        float _6373 = _6369.x * 0.5f;\n        float _6374 = _6373 + 0.5f;\n        if (_725_fa_ct_a.y > 0.5f)\n        {\n            _6378 = (_6369.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6378 = 0.5f - (_6369.y * 0.5f);\n        }\n        bool _6394 = _6374 < 0.0f;\n        bool _6401;\n        if (!_6394)\n        {\n            _6401 = _6374 >= 1.0f;\n        }\n        else\n        {\n            _6401 = _6394;\n        }\n        bool _6408;\n        if (!_6401)\n        {\n            _6408 = _6378 < 0.0f;\n        }\n        else\n        {\n            _6408 = _6401;\n        }\n        bool _6415;\n        if (!_6408)\n        {\n            _6415 = _6378 >= 1.0f;\n        }\n        else\n        {\n            _6415 = _6408;\n        }\n        if (_6415)\n        {\n            break;\n        }\n        float4 _6439 = fa_screen_tex.Load(int3(clamp(int2(float2(_6374, _6378) * _725_fa_ct_a.zw), int2(0, 0), int2(_725_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6439.w < 0.5f)\n        {\n            continue;\n        }\n        float _6457 = (dot(_725_fa_ct_fwd.xyz, _6340) + _725_fa_ct_fwd.w) - _6439.x;\n        if ((_6457 > _6304) && (_6457 < _6309))\n        {\n            occ = max(occ, (1.0f - (_6332 * _6332)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6374, 0.5f - _6373), min(_6378, 1.0f - _6378))));\n        }\n    }\n    return 1.0f - (occ * _6290);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _7118 = fa_baked_keep(param);\n    if (_7118 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _11594 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _11594;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7144 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _11596 = _7144.color;\n    float _11597 = _7144.attenuation;\n    float _11598 = _7144.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _7147 = _7144.type == 0;\n    if (_7147 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7144.direction;\n        float _7158 = fa_shadow_factor(param_5, param_6);\n        _11598 = _7158;\n        _11596 = (_11596 * _7158) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7171 = _7144.type != 0;\n        bool _7177;\n        if (_7171)\n        {\n            _7177 = _11597 > 0.0f;\n        }\n        else\n        {\n            _7177 = _7171;\n        }\n        if (_7177)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7144.direction;\n            float _7196 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11598 = _7196;\n            _11596 = (_11596 * _7196) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7211 = _725_fa_ct_a.x > 0.5f;\n    bool _7217;\n    if (_7211)\n    {\n        _7217 = _11597 > 0.0f;\n    }\n    else\n    {\n        _7217 = _7211;\n    }\n    if (_7217)\n    {\n        float _7224;\n        if (_7147)\n        {\n            _7224 = 1000000000.0f;\n        }\n        else\n        {\n            _7224 = _7144._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7144.direction;\n        float param_18 = _7224;\n        float _7242 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11598 *= _7242;\n        _11596 *= _7242;\n    }\n    float _7255 = _11597;\n    float _7256 = _7255 * _7118;\n    _11597 = _7256;\n    float3 _7260 = _11596;\n    float3 _7261 = _7260 * _7118;\n    _11596 = _7261;\n    LightSample _11613 = { _7144.direction, _7261, _7256, _11598, _7144._distance, _7144.type };\n    return _11613;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _7332 = v - (n * dot(v, n));\n    float3 t = _7332;\n    float _7336 = dot(_7332, _7332);\n    float l2 = _7336;\n    if (_7336 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _7346;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _7346 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _7346 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _7346;\n        l2 = dot(_7346, _7346);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _7733;\n    if ((j == 0) || (j == 7))\n    {\n        _7733 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7743;\n        if ((j == 3) || (j == 4))\n        {\n            _7743 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7743 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7733 = _7743;\n    }\n    float _7764;\n    if ((j == 1) || (j == 2))\n    {\n        _7764 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7773;\n        if ((j == 5) || (j == 6))\n        {\n            _7773 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7773 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7764 = _7773;\n    }\n    return (pc + (ex * _7733)) + (ey * _7764);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _7381 = dot(a, a);\n    float _7385 = dot(b, b);\n    if ((_7381 < 1.0000000195414813782625560981111e-24f) || (_7385 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7399 = a * rsqrt(_7381);\n    float3 _7404 = b * rsqrt(_7385);\n    float _7408 = dot(_7399, _7404);\n    float _7411 = abs(_7408);\n    float g = (((((((((((0.0416471660137176513671875f * _7411) - 0.1924748718738555908203125f) * _7411) + 0.4179156124591827392578125f) * _7411) - 0.616057217121124267578125f) * _7411) + 0.777722418308258056640625f) * _7411) - 0.999542415142059326171875f) * _7411) + 1.570791721343994140625f;\n    if (_7408 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_7408 * _7408), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_7399, _7404) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _7468 = a.z > 0.0f;\n    bool _7472 = b.z > 0.0f;\n    if (_7468 && _7472)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7468 != _7472)\n        {\n            float3 _7507 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7507.z = 0.0f;\n            if (_7468)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7507;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7507;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _7507;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7507;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _7556 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7582 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7608 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7634 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _7556;\n    float3 param_1 = _7582;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7582;\n    float3 param_7 = _7608;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7608;\n    float3 param_13 = _7634;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7634;\n    float3 param_19 = _7556;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _7802 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _7820;\n    for (int k = 0; k < (2 * _7802); k++)\n    {\n        bool _7817 = k >= _7802;\n        if (_7817)\n        {\n            _7820 = k - _7802;\n        }\n        else\n        {\n            _7820 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7802 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7866 = 2 * _7820;\n            int param_4 = _7866 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7866 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7866 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _7903 = _7817.xxxx;\n        float4 param_16 = float4(_7903.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _7903.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _7903.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _7903.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7914 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7817)\n        {\n            float2 _11871 = sum;\n            _11871.y = _11871.y + _7914;\n            sum = _11871;\n        }\n        else\n        {\n            float2 _11874 = sum;\n            _11874.x = _11874.x + _7914;\n            sum = _11874;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7938 = fa_light_base(param);\n    int param_1 = _7938;\n    int param_2 = _7938 + 1;\n    int param_3 = _7938 + 2;\n    int param_4 = _7938 + 4;\n    float4 _7960 = fa_light_texel(param_4);\n    int param_5 = _7938 + 5;\n    float4 _7965 = fa_light_texel(param_5);\n    int param_6 = _7938 + 6;\n    float4 _7970 = fa_light_texel(param_6);\n    float _7971 = _7970.w;\n    float3 _7976 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7978 = _7971 < 1.5f;\n    bool _7985;\n    if (_7978)\n    {\n        _7985 = dot(normalize(fa_light_texel(param_3).xyz), _7976) >= 0.0f;\n    }\n    else\n    {\n        _7985 = _7978;\n    }\n    if (_7985)\n    {\n        return 0.0f.xxx;\n    }\n    bool _7994 = (_7971 > 0.5f) && _7978;\n    float _7998 = _7994 ? 1.0539000034332275390625f : 1.0f;\n    float3 _8001 = _7960.xyz;\n    float _8003 = _7960.w;\n    float3 _8009 = _7965.xyz;\n    float _8011 = _7965.w;\n    float3 up = _8009 * (_8011 * _7998);\n    float _8017;\n    if (_7994)\n    {\n        _8017 = (3.1415927410125732421875f * _8003) * _8003;\n    }\n    else\n    {\n        _8017 = (4.0f * _8003) * _8011;\n    }\n    if (_7971 > 1.5f)\n    {\n        float3 _8043 = cross(_8001, -_7976);\n        float3 perp = _8043;\n        float _8047 = dot(_8043, _8043);\n        float3 _8050;\n        if (_8047 > 1.0000000133514319600180897396058e-10f)\n        {\n            _8050 = perp * rsqrt(_8047);\n        }\n        else\n        {\n            _8050 = _8009;\n        }\n        perp = _8050;\n        up = _8050 * _8011;\n    }\n    float _8071 = max(_8017, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _8081 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _8081;\n    float3 param_10 = n;\n    float3 param_11 = _7976;\n    float3 param_12 = _8081;\n    float3 param_13 = n;\n    float3 param_14 = _8001 * (_8003 * _7998);\n    float3 param_15 = _8081;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _8112 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _8112;\n    float2 param_21 = _8112 + float2(64.0f, 0.0f);\n    float4 _8122 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7971;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _8134 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8134.x) + (((f0 * _8122.x) + ((f90.xxx - f0) * _8122.y)) * _8134.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_7976, _7976)) + _8071) / _8071) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5841 = 1.0f / alpha;\n    return ((2.0f + _5841) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _5841)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _5876 = max(dot(L.nc, l), 0.0f);\n    float _5882 = max(dot(L.nc, h), 0.0f);\n    float _5891 = ((_5882 * _5882) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _5891) * _5891)) * (0.5f / max(lerp((2.0f * _5876) * L.coat_ndv, _5876 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _5876)) * _5876;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _8171;\n    if (L.sheen_on)\n    {\n        _8171 = L.sheen_scale;\n    }\n    else\n    {\n        _8171 = 1.0f;\n    }\n    float3 result = base * (L.keep * _8171);\n    float3 _8184 = normalize(l + v);\n    int param = li;\n    float3 _8195 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8204 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8184), 0.0f);\n        float param_3 = _8204;\n        float param_4 = ndv;\n        result += ((L.sheen * _8195) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _8204)) * _8204) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _8184;\n        float param_8 = max(dot(v, _8184), 0.0f);\n        result += (_8195 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5744 = tdh / at;\n    float _5748 = bdh / ab;\n    float _5760 = ((_5744 * _5744) + (_5748 * _5748)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _5760) * _5760);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _5944 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _5948 = max(_5944 * 0.25f, 1.0f);\n    float _5970 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5974 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _5970) * pow(sqrt(max(1.0f - (_5970 * _5970), 0.0f)), _5944)) * (_5944 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _5974) * pow(sqrt(max(1.0f - (_5974 * _5974), 0.0f)), _5948)) * (_5948 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _6021 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _6034 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6100 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _6100) * _6100);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_6034 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _6021);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _6034;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_6034 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _6021, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _6021));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _5006 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _5009 = _5006.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_5009 * _5009, exp2((-9.27999973297119140625f) * ndv)) * _5009) + _5006.y)) + _5006.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _4437 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4444 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4451 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4457 = dot(bx.xyz, d);\n    float _4461 = dot(by.xyz, d);\n    float _4465 = dot(bz.xyz, d);\n    float _4471;\n    if (_4457 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4471 = (1.0f - _4437) / _4457;\n    }\n    else\n    {\n        float _4485;\n        if (_4457 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4485 = ((-1.0f) - _4437) / _4457;\n        }\n        else\n        {\n            _4485 = 1000000015047466219876688855040.0f;\n        }\n        _4471 = _4485;\n    }\n    float tx = _4471;\n    float _4502;\n    if (_4461 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4502 = (1.0f - _4444) / _4461;\n    }\n    else\n    {\n        float _4515;\n        if (_4461 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4515 = ((-1.0f) - _4444) / _4461;\n        }\n        else\n        {\n            _4515 = 1000000015047466219876688855040.0f;\n        }\n        _4502 = _4515;\n    }\n    float ty = _4502;\n    float _4531;\n    if (_4465 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4531 = (1.0f - _4451) / _4465;\n    }\n    else\n    {\n        float _4544;\n        if (_4465 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4544 = ((-1.0f) - _4451) / _4465;\n        }\n        else\n        {\n            _4544 = 1000000015047466219876688855040.0f;\n        }\n        _4531 = _4544;\n    }\n    float _4556 = tx;\n    float _4559 = (_4556 > 0.0f) ? _4556 : 1000000015047466219876688855040.0f;\n    tx = _4559;\n    float _4560 = ty;\n    float _4563 = (_4560 > 0.0f) ? _4560 : 1000000015047466219876688855040.0f;\n    ty = _4563;\n    float _4573 = min(_4559, min(_4563, (_4531 > 0.0f) ? _4531 : 1000000015047466219876688855040.0f));\n    if (_4573 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _4589 = (fa_world_pos + (d * _4573)) - posw.xyz;\n    float3 _4594;\n    if (dot(_4589, _4589) > 1.0000000133514319600180897396058e-10f)\n    {\n        _4594 = normalize(_4589);\n    }\n    else\n    {\n        _4594 = d;\n    }\n    return _4594;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _4269;\n    if (lv == 0)\n    {\n        _4269 = 0.0f;\n    }\n    else\n    {\n        _4269 = res + 2.0f;\n    }\n    float _4279;\n    if (lv == 0)\n    {\n        _4279 = 0.0f;\n    }\n    else\n    {\n        _4279 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_4269, _4279)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _4325;\n    if (res > 64.5f)\n    {\n        _4325 = 5.0f;\n    }\n    else\n    {\n        _4325 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4340 = clamp(rough, 0.0f, 1.0f) * (_4325 - 1.0f);\n    int _4347 = int(min(floor(_4340), _4325 - 2.0f));\n    float _4352 = _4340 - float(_4347);\n    float3 param = d;\n    float2 _4356 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4347;\n    float2 param_4 = _4356;\n    float3 _4366 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4352 < 0.00200000009499490261077880859375f)\n    {\n        return _4366;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4347 + 1;\n    float2 param_8 = _4356;\n    return lerp(_4366, fa_probe_level(param_5, param_6, param_7, param_8), _4352.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _4620 = (1.0f - _725_fa_rpa_tile.w) - _725_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _4624 = _4620 > 0.0005000000237487256526947021484375f;\n    bool _4631;\n    if (_4624)\n    {\n        _4631 = _725_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _4631 = _4624;\n    }\n    if (_4631)\n    {\n        float _4637 = rough * rough;\n        float _4668 = 0.60000002384185791015625f * _4637;\n        outc = lerp(lerp(_725_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_725_fa_env_horizon.xyz, _725_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _4637)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _4668, 0.0500000007450580596923828125f + _4668, d.y).xxx), ((_725_fa_env_sky.xyz + _725_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_4637 * 0.60000002384185791015625f).xxx) * _4620;\n    }\n    float4 _4732;\n    float4 _4753;\n    float4 _4767;\n    float4 _4781;\n    float4 _4795;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _725_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _4620;\n        bool _4722;\n        if (_4624)\n        {\n            _4722 = _725_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _4722 = _4624;\n        }\n        bool run = _4722;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4732 = _725_fa_rpa_tile;\n            }\n            else\n            {\n                _4732 = _725_fa_rpb_tile;\n            }\n            origin = _4732.xy;\n            res = _4732.z;\n            wgt = _4732.w;\n            run = _4732.w > 0.0f;\n            if (t == 1)\n            {\n                _4753 = _725_fa_rpa_pos;\n            }\n            else\n            {\n                _4753 = _725_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4767 = _725_fa_rpa_bx;\n            }\n            else\n            {\n                _4767 = _725_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4781 = _725_fa_rpa_by;\n            }\n            else\n            {\n                _4781 = _725_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4795 = _725_fa_rpa_bz;\n            }\n            else\n            {\n                _4795 = _725_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4753;\n                float4 param_2 = _4767;\n                float4 param_3 = _4781;\n                float4 param_4 = _4795;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _5564 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5564, _5564) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_5564), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _5592;\n            if (L.aniso >= 0.0f)\n            {\n                _5592 = L.b;\n            }\n            else\n            {\n                _5592 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_5592, v), _5592), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _5623 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5623.x) + (L.f90.xxx * _5623.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5693 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _5693.x) + _5693.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_725_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_725_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _6561 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _6565 = fa_xm_origin(param_1);\n    float2 _6571 = (uv * _6561) - 0.5f.xx;\n    float2 _6574 = frac(_6571);\n    float2 _6577 = floor(_6571);\n    float2 param_2 = _6561;\n    float2 param_3 = _6565;\n    float2 param_4 = _6577;\n    float2 param_5 = _6561;\n    float2 param_6 = _6565;\n    float2 param_7 = _6577 + float2(1.0f, 0.0f);\n    float2 param_8 = _6561;\n    float2 param_9 = _6565;\n    float2 param_10 = _6577 + float2(0.0f, 1.0f);\n    float2 param_11 = _6561;\n    float2 param_12 = _6565;\n    float2 param_13 = _6577 + 1.0f.xx;\n    float3 _6619 = _6574.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6619), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6619), _6574.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _6638 = max(_725_fa_tr_b.w - 1.0f, 0.0f);\n    float _6642 = clamp(lod, 0.0f, _6638);\n    int _6646 = int(floor(_6642));\n    int param = _6646;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _6656 = float(_6646);\n    float _6657 = _6642 - _6656;\n    bool _6659 = _6657 > 0.001000000047497451305389404296875f;\n    bool _6666;\n    if (_6659)\n    {\n        _6666 = _6656 < _6638;\n    }\n    else\n    {\n        _6666 = _6659;\n    }\n    if (_6666)\n    {\n        int param_2 = _6646 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _6657.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6692 = fa_env_brdf(param, param_1);\n    float3 _6716 = ((1.0f.xxx - clamp((f0 * _6692.x) + (f90.xxx * _6692.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _6716;\n    float _6722 = max(s.thickness, 0.0f);\n    bool _6727 = _6722 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _6727)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _6722);\n    }\n    bool _6752 = _725_fa_tr_a.w > 1.5f;\n    bool _6758;\n    if (_6752)\n    {\n        _6758 = _725_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _6758 = _6752;\n    }\n    bool _6765;\n    if (!_6758)\n    {\n        _6765 = _725_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _6765 = _6758;\n    }\n    if (_6765)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _6780 = float4(fa_world_pos, 1.0f);\n    float _6785 = dot(_725_fa_ct_vpw, _6780);\n    float2 uv0 = 0.5f.xx;\n    if (_6785 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _6803 = float2(dot(_725_fa_ct_vpx, _6780), dot(_725_fa_ct_vpy, _6780)) / _6785.xx;\n        float _6811;\n        if (_725_fa_ct_a.y > 0.5f)\n        {\n            _6811 = (_6803.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6811 = 0.5f - (_6803.y * 0.5f);\n        }\n        uv0 = float2((_6803.x * 0.5f) + 0.5f, _6811);\n    }\n    if (_725_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _6832 = fa_xm_size(param_2);\n        float2 _6840 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _6832);\n        if (fa_screen_tex.Load(int3(int2(_6840), 0)).w > 0.5f)\n        {\n            int _6860 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6883 = abs(dx) > _6860;\n                    bool _6891;\n                    if (!_6883)\n                    {\n                        _6891 = abs(dy) > _6860;\n                    }\n                    else\n                    {\n                        _6891 = _6883;\n                    }\n                    if (_6891)\n                    {\n                        continue;\n                    }\n                    float4 _6912 = fa_screen_tex.Load(int3(int2(clamp(_6840 + float2(float(dx), float(dy)), 0.0f.xx, _6832 - 1.0f.xx)), 0));\n                    if (_6912.w > 0.5f)\n                    {\n                        acc += _6912.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _6716 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_6727)\n    {\n        float4 _6960 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _6722), 1.0f);\n        float _6965 = dot(_725_fa_ct_vpw, _6960);\n        uv = 0.5f.xx;\n        if (_6965 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _6982 = float2(dot(_725_fa_ct_vpx, _6960), dot(_725_fa_ct_vpy, _6960)) / _6965.xx;\n            float _6990;\n            if (_725_fa_ct_a.y > 0.5f)\n            {\n                _6990 = (_6982.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _6990 = 0.5f - (_6982.y * 0.5f);\n            }\n            uv = float2((_6982.x * 0.5f) + 0.5f, _6990);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_725_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2419_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3378 = int(_2419_fa_shadow_cfg.x + 0.5f);\n    float _3388 = dot(world - _2419_fa_shadow_eye.xyz, _2419_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3393 = _3378 > 0;\n    bool _3402;\n    if (_3393)\n    {\n        int param = _3378 - 1;\n        _3402 = _3388 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3402 = _3393;\n    }\n    if (_3402)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3408 = _3378 > 1;\n        bool _3415;\n        if (_3408)\n        {\n            _3415 = _3388 > _2419_fa_shadow_split.x;\n        }\n        else\n        {\n            _3415 = _3408;\n        }\n        if (_3415)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3421 = _3378 > 2;\n        bool _3428;\n        if (_3421)\n        {\n            _3428 = _3388 > _2419_fa_shadow_split.y;\n        }\n        else\n        {\n            _3428 = _3421;\n        }\n        if (_3428)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3434 = _3378 > 3;\n        bool _3441;\n        if (_3434)\n        {\n            _3441 = _3388 > _2419_fa_shadow_split.z;\n        }\n        else\n        {\n            _3441 = _3434;\n        }\n        if (_3441)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8342 = int2(frag) & int2(3, 3);\n    int _8345 = _8342.x;\n    int _8348 = _8342.y;\n    int _8349 = _8348 & 1;\n    int _8362 = _8348 >> 1;\n    return (float((4 * ((2 * ((_8345 & 1) ^ _8349)) + _8349)) + ((2 * ((_8345 >> 1) ^ _8362)) + _8362)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8385 = _725_fa_retro.z > 0.5f;\n    if (_8385)\n    {\n        float3 param = c;\n        float3 _8390 = fa_linear_to_srgb(param);\n        c = _8390;\n    }\n    float _8395 = exp2(_725_fa_retro.x) - 1.0f;\n    float _8400;\n    if (_725_fa_retro.y > 0.5f)\n    {\n        float _8410;\n        if (gl_FragCoord.x >= _725_fa_stereo_px.x)\n        {\n            _8410 = _725_fa_stereo_px.x;\n        }\n        else\n        {\n            _8410 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8410, 0.0f);\n        _8400 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8400 = 0.5f;\n    }\n    c = floor((c * _8395) + _8400.xxx) / _8395.xxx;\n    if (_8385)\n    {\n        float3 param_2 = c;\n        float3 _8440 = fa_srgb_to_linear(param_2);\n        c = _8440;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _11117 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11117 = -_11117;\n    }\n    float2 param = fa_uv;\n    float2 _10257 = fa_retro_uv(param);\n    bool _10264 = _725_fa_stereo_px.x > 0.0f;\n    bool _10272;\n    if (_10264)\n    {\n        _10272 = gl_FragCoord.x >= _725_fa_stereo_px.x;\n    }\n    else\n    {\n        _10272 = _10264;\n    }\n    float4 _10273;\n    if (_10272)\n    {\n        _10273 = _725_fa_camera_pos_r;\n    }\n    else\n    {\n        _10273 = _725_fa_camera_pos;\n    }\n    float3 _10285 = normalize(_10273.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _11130 = { fa_world_pos, _11117, fa_world_tangent, _10257, fa_vertex_color, _10285, gl_FrontFacing };\n    SurfaceInput param_2 = _11130;\n    Surface _10293 = fa_standard_surface(param_2);\n    float3 _11148 = _10293.albedo;\n    float _11149 = _10293.alpha;\n    float3 _11150 = _10293.normal;\n    float _11151 = _10293.metallic;\n    float _11152 = _10293.roughness;\n    float _11153 = _10293.occlusion;\n    float3 _11154 = _10293.emission;\n    float _11155 = _10293.clearcoat;\n    float _11156 = _10293.clearcoat_roughness;\n    float3 _11157 = _10293.sheen_color;\n    float _11158 = _10293.sheen_roughness;\n    float _11159 = _10293.anisotropy;\n    float _11160 = _10293.anisotropy_rotation;\n    float _11161 = _10293.specular;\n    float _11162 = _10293.ior;\n    float3 _11163 = _10293.specular_color;\n    float _11164 = _10293.transmission;\n    float _11165 = _10293.thickness;\n    float3 _11166 = _10293.attenuation_color;\n    float _11167 = _10293.attenuation_distance;\n    float _11168 = _10293.hair;\n    float _11169 = _10293.hair_shift;\n    float _11170 = _10293.hair_secondary_shift;\n    float3 _11171 = _10293.hair_secondary_color;\n    float _11172 = _10293.hair_wrap;\n    float2 _11173 = _10293.hair_flow;\n    SurfaceInput _11138 = { fa_world_pos, _11117, fa_world_tangent, _10257, fa_vertex_color, _10285, gl_FrontFacing };\n    SurfaceInput param_3 = _11138;\n    Surface param_4 = _10293;\n    surface(param_3, param_4);\n    _11148 = param_4.albedo;\n    _11149 = param_4.alpha;\n    _11150 = param_4.normal;\n    _11151 = param_4.metallic;\n    _11152 = param_4.roughness;\n    _11153 = param_4.occlusion;\n    _11154 = param_4.emission;\n    _11155 = param_4.clearcoat;\n    _11156 = param_4.clearcoat_roughness;\n    _11157 = param_4.sheen_color;\n    _11158 = param_4.sheen_roughness;\n    _11159 = param_4.anisotropy;\n    _11160 = param_4.anisotropy_rotation;\n    _11161 = param_4.specular;\n    _11162 = param_4.ior;\n    _11163 = param_4.specular_color;\n    _11164 = param_4.transmission;\n    _11165 = param_4.thickness;\n    _11166 = param_4.attenuation_color;\n    _11167 = param_4.attenuation_distance;\n    _11168 = param_4.hair;\n    _11169 = param_4.hair_shift;\n    _11170 = param_4.hair_secondary_shift;\n    _11171 = param_4.hair_secondary_color;\n    _11172 = param_4.hair_wrap;\n    _11173 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _11117;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11148 = param_7;\n    _11150 = param_8;\n    if (_725_fa_emissive.w < 0.5f)\n    {\n        Surface _11279 = { _11148, _11149, _11150, _11151, _11152, _11153, _11154, _11155, _11156, _11157, _11158, _11159, _11160, _11161, _11162, _11163, _11164, _11165, _11166, _11167, _11168, _11169, _11170, _11171, _11172, _11173 };\n        Surface param_9 = _11279;\n        float3 param_10 = _11117;\n        fa_apply_weather(param_9, param_10);\n        _11148 = param_9.albedo;\n        _11149 = param_9.alpha;\n        _11150 = param_9.normal;\n        _11151 = param_9.metallic;\n        _11152 = param_9.roughness;\n        _11153 = param_9.occlusion;\n        _11154 = param_9.emission;\n        _11155 = param_9.clearcoat;\n        _11156 = param_9.clearcoat_roughness;\n        _11157 = param_9.sheen_color;\n        _11158 = param_9.sheen_roughness;\n        _11159 = param_9.anisotropy;\n        _11160 = param_9.anisotropy_rotation;\n        _11161 = param_9.specular;\n        _11162 = param_9.ior;\n        _11163 = param_9.specular_color;\n        _11164 = param_9.transmission;\n        _11165 = param_9.thickness;\n        _11166 = param_9.attenuation_color;\n        _11167 = param_9.attenuation_distance;\n        _11168 = param_9.hair;\n        _11169 = param_9.hair_shift;\n        _11170 = param_9.hair_secondary_shift;\n        _11171 = param_9.hair_secondary_color;\n        _11172 = param_9.hair_wrap;\n        _11173 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_725_fa_emissive.w > 0.5f)\n    {\n        result = _11148;\n    }\n    else\n    {\n        float3 _10345 = normalize(_11150);\n        float _10352 = clamp(_11151, 0.0f, 1.0f);\n        float _10356 = clamp(_11152, 0.0500000007450580596923828125f, 1.0f);\n        float _10360 = _10356 * _10356;\n        float _10364 = _10360 * _10360;\n        float _10369 = max(dot(_10345, _10285), 9.9999997473787516355514526367188e-05f);\n        float _10375 = 1.0f - _10352;\n        float _10376 = clamp(_11164, 0.0f, 1.0f) * _10375;\n        float3 _10385 = (_11148 * _10375) * (1.0f - _10376);\n        float3 _10392 = lerp(0.039999999105930328369140625f.xxx, _11148, _10352.xxx);\n        float3 f0 = _10392;\n        SurfaceInput _11146 = { fa_world_pos, _11117, fa_world_tangent, _10257, fa_vertex_color, _10285, gl_FrontFacing };\n        SurfaceInput param_11 = _11146;\n        Surface _11332 = { _11148, _11149, _11150, _11151, _11152, _11153, _11154, _11155, _11156, _11157, _11158, _11159, _11160, _11161, _11162, _11163, _11164, _11165, _11166, _11167, _11168, _11169, _11170, _11171, _11172, _11173 };\n        Surface param_12 = _11332;\n        float3 param_13 = _10345;\n        float3 param_14 = _10285;\n        float param_15 = _10352;\n        float param_16 = _10356;\n        float3 param_17 = _10392;\n        FaLayers _10408 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _10345;\n        float3 lit = (fa_indirect_diffuse(param_18) * _10385) * _11153;\n        if (_10408.on)\n        {\n            lit *= _10408.base_scale;\n        }\n        int _10430 = fa_cl_ndir + fa_cl_local;\n        float _10518;\n        for (int ln = 0; ln < _10430; ln++)\n        {\n            int param_19 = ln;\n            int _10443 = fa_cl_light(param_19);\n            int param_20 = _10443;\n            if (fa_baked_keep(param_20) <= 0.0f)\n            {\n                continue;\n            }\n            float3 sgn = _11117;\n            bool _10456 = _725_fa_leaf_a.x > 0.0f;\n            bool _10463;\n            if (_10456)\n            {\n                int param_21 = _10443;\n                _10463 = fa_light_type(param_21) < 2.5f;\n            }\n            else\n            {\n                _10463 = _10456;\n            }\n            if (_10463)\n            {\n                int param_22 = _10443;\n                float3 param_23 = fa_world_pos;\n                float3 param_24 = _11117;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24);\n            }\n            int param_25 = _10443;\n            float3 param_26 = fa_world_pos;\n            float3 param_27 = sgn;\n            LightSample _10482 = fa_light_shadowed(param_25, param_26, param_27);\n            float _10489 = dot(_10345, _10482.direction);\n            float _10490 = max(_10489, 0.0f);\n            float _10496 = _10482.attenuation * _10482.shadow;\n            float3 _10501 = normalize(_10482.direction + _10285);\n            float _10506 = max(dot(_10345, _10501), 0.0f);\n            float _10511 = max(dot(_10285, _10501), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_10408.on)\n                {\n                    _10518 = _10408.f90;\n                }\n                else\n                {\n                    _10518 = 1.0f;\n                }\n                int param_28 = _10443;\n                float3 param_29 = fa_world_pos;\n                float3 param_30 = _10345;\n                float3 param_31 = _10285;\n                float3 param_32 = _10385;\n                float3 param_33 = f0;\n                float param_34 = _10518;\n                float param_35 = _10356;\n                float param_36 = _10369;\n                float param_37 = _10496;\n                float3 area = fa_area_shade(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37);\n                if (_10408.on)\n                {\n                    FaLayers param_38 = _10408;\n                    float3 param_39 = area;\n                    int param_40 = _10443;\n                    float3 param_41 = _10345;\n                    float3 param_42 = _10285;\n                    float3 param_43 = _10482.direction;\n                    float param_44 = _10369;\n                    float param_45 = _10496;\n                    area = fa_area_layers(param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_10408.on)\n                {\n                    FaLayers param_46 = _10408;\n                    float3 param_47 = _10385;\n                    float3 param_48 = f0;\n                    float3 param_49 = _10345;\n                    float3 param_50 = _10285;\n                    float3 param_51 = _10482.direction;\n                    float3 param_52 = _10501;\n                    float param_53 = _10490;\n                    float param_54 = _10369;\n                    float param_55 = _10506;\n                    float param_56 = _10511;\n                    float param_57 = _10360;\n                    float param_58 = _10364;\n                    int param_59 = _10443;\n                    lit += (fa_layers_light(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58) * ((fa_light_rgb(param_59) * fa_light_tint) * _10496));\n                }\n                else\n                {\n                    float _10622 = ((_10506 * _10506) * (_10364 - 1.0f)) + 1.0f;\n                    int param_60 = _10443;\n                    lit += (((_10385 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _10511, 5.0f))) * (((_10364 / ((3.1415927410125732421875f * _10622) * _10622)) * (0.5f / max(lerp((2.0f * _10490) * _10369, _10490 + _10369, _10360), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _10490))) * (fa_light_rgb(param_60) * fa_light_tint)) * (_10490 * _10496));\n                }\n            }\n            if (_10456 && (!fa_light_is_area))\n            {\n                float _10690 = clamp(-_10489, 0.0f, 1.0f);\n                if (_10690 > 0.0f)\n                {\n                    int param_61 = _10443;\n                    lit += (((_10385 * _725_fa_leaf_b.xyz) * (fa_light_rgb(param_61) * fa_light_tint)) * (((_10496 * _10690) * pow(clamp(dot(_10285, -_10482.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _725_fa_leaf_a.y)) * _725_fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_62 = _10408;\n        float3 param_63 = _10345;\n        float3 param_64 = _10285;\n        float3 param_65 = f0;\n        float param_66 = _10356;\n        float param_67 = _11153;\n        lit += fa_layers_ibl(param_62, param_63, param_64, param_65, param_66, param_67);\n        if (_10376 > 0.0f)\n        {\n            float _10751;\n            if (_10408.on)\n            {\n                _10751 = _10408.f90;\n            }\n            else\n            {\n                _10751 = 1.0f;\n            }\n            float _10759;\n            if (_10408.on)\n            {\n                _10759 = _10408.base_scale;\n            }\n            else\n            {\n                _10759 = 1.0f;\n            }\n            Surface _11359 = { _11148, _11149, _11150, _11151, _11152, _11153, _11154, _11155, _11156, _11157, _11158, _11159, _11160, _11161, _11162, _11163, _11164, _11165, _11166, _11167, _11168, _11169, _11170, _11171, _11172, _11173 };\n            Surface param_68 = _11359;\n            float3 param_69 = _10345;\n            float3 param_70 = _10285;\n            float param_71 = _10356;\n            float3 param_72 = f0;\n            float param_73 = _10751;\n            float param_74 = _10759;\n            float param_75 = _10376;\n            float param_76 = fa_tr_blend;\n            float3 _10783 = fa_transmitted(param_68, param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76);\n            fa_tr_blend = param_76;\n            lit += _10783;\n        }\n        result = lit;\n    }\n    float3 _10790 = result;\n    float3 _10791 = _10790 + _11154;\n    result = _10791;\n    float3 param_77 = _10791;\n    float3 param_78 = fa_world_pos;\n    result = fa_shadow_debug(param_77, param_78);\n    bool _10800 = _725_fa_fog.w > 0.0f;\n    bool _10807;\n    if (!_10800)\n    {\n        _10807 = _725_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _10807 = _10800;\n    }\n    if (_10807)\n    {\n        bool _10823;\n        if (_10264)\n        {\n            _10823 = gl_FragCoord.x >= _725_fa_stereo_px.x;\n        }\n        else\n        {\n            _10823 = _10264;\n        }\n        float4 _10824;\n        if (_10823)\n        {\n            _10824 = _725_fa_camera_pos_r;\n        }\n        else\n        {\n            _10824 = _725_fa_camera_pos;\n        }\n        float3 _10834 = fa_world_pos - _10824.xyz;\n        float _10840 = dot(_10834, _725_fa_fog_c.xyz);\n        bool _10844 = _725_fa_fog_c.w > 0.5f;\n        float _10845;\n        if (_10844)\n        {\n            _10845 = _10840;\n        }\n        else\n        {\n            _10845 = length(_10834);\n        }\n        float _10857 = _10845 - _725_fa_fog_b.x;\n        if (_10857 > 0.0f)\n        {\n            float _10866 = _725_fa_fog.w * _10857;\n            float tau = _10866 * _10866;\n            if (_725_fa_fog_b.y > 0.0f)\n            {\n                float _10882;\n                if (_10844)\n                {\n                    _10882 = fa_world_pos.y - (_725_fa_fog_c.y * _10840);\n                }\n                else\n                {\n                    bool _10902;\n                    if (_10264)\n                    {\n                        _10902 = gl_FragCoord.x >= _725_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _10902 = _10264;\n                    }\n                    float4 _10903;\n                    if (_10902)\n                    {\n                        _10903 = _725_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _10903 = _725_fa_camera_pos;\n                    }\n                    _10882 = _10903.y;\n                }\n                float _10922 = lerp(_10882, fa_world_pos.y, clamp(_725_fa_fog_b.x / _10845, 0.0f, 1.0f));\n                float _10926 = fa_world_pos.y - _10922;\n                float _10931 = _10922 - _725_fa_fog_b.z;\n                float _10936 = fa_world_pos.y - _725_fa_fog_b.z;\n                bool _10939 = _10931 <= 0.0f;\n                bool _10940 = !_10939;\n                bool _10946;\n                if (_10940)\n                {\n                    _10946 = _725_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10946 = _10939;\n                }\n                float _10947;\n                if (_10946)\n                {\n                    _10947 = _725_fa_fog_b.y;\n                }\n                else\n                {\n                    _10947 = _725_fa_fog_b.y * exp(-min(_725_fa_fog_b.w * _10931, 80.0f));\n                }\n                bool _10974;\n                if (_10940)\n                {\n                    _10974 = _725_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10974 = _10939;\n                }\n                float _10975;\n                if (_10974)\n                {\n                    _10975 = _725_fa_fog_b.y * _10931;\n                }\n                else\n                {\n                    _10975 = (_725_fa_fog_b.y * (1.0f - exp(-min(_725_fa_fog_b.w * _10931, 80.0f)))) / _725_fa_fog_b.w;\n                }\n                bool _11000 = _10936 <= 0.0f;\n                bool _11007;\n                if (!_11000)\n                {\n                    _11007 = _725_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11007 = _11000;\n                }\n                float _11008;\n                if (_11007)\n                {\n                    _11008 = _725_fa_fog_b.y * _10936;\n                }\n                else\n                {\n                    _11008 = (_725_fa_fog_b.y * (1.0f - exp(-min(_725_fa_fog_b.w * _10936, 80.0f)))) / _725_fa_fog_b.w;\n                }\n                float _11035;\n                if (abs(_10926) < 0.001000000047497451305389404296875f)\n                {\n                    _11035 = _10947;\n                }\n                else\n                {\n                    _11035 = (_11008 - _10975) / _10926;\n                }\n                tau += (_10857 * max(_11035, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_725_fa_retro.w > 0.5f)\n            {\n                f = clamp((_10845 - _725_fa_retro_b.x) / max(_725_fa_retro_b.y - _725_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _725_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _11088 = 1.0f - fa_tr_blend;\n        result /= _11088.xxx;\n        _11149 *= _11088;\n    }\n    if (_725_fa_retro.x > 0.0f)\n    {\n        float3 param_79 = result;\n        float3 _11105 = fa_retro_depth(param_79);\n        result = _11105;\n    }\n    fa_frag_color = float4(result, _11149);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_350",
            "hlsl_register_b_n": 6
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
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _93_fa_view_proj : packoffset(c0);\n    row_major float4x4 _93_fa_light_vp : packoffset(c4);\n    float4 _93_fa_uv_scale : packoffset(c8);\n    float4 _93_fa_time : packoffset(c9);\n    float4 _93_fa_lm_so : packoffset(c10);\n    float4 _93_fa_retro : packoffset(c11);\n    float4 _93_fa_weather : packoffset(c12);\n    float4 _93_fa_weather2 : packoffset(c13);\n    float4 _93_fa_wind_a : packoffset(c14);\n    float4 _93_fa_wind_b : packoffset(c15);\n    row_major float4x4 _93_fa_view_proj_r : packoffset(c16);\n    float4 _93_fa_stereo : packoffset(c20);\n};\n\nByteAddressBuffer fa_vs_points : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _381_fa_skin_info : packoffset(c0);\n    float4 _381_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _724_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nint fa_morph_header()\n{\n    int _384 = int(_381_fa_skin_info.y);\n    return (_384 == (-2)) ? fa_anim_header : _384;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _394 = fa_morph_header();\n    if (_394 < 0)\n    {\n        return;\n    }\n    int param = _394;\n    float4 _403 = fa_pal_texel(param);\n    int _409 = min(int(_403.x), 64);\n    int _413 = int(_403.y);\n    int _418 = max(int(_403.z), 1);\n    int _422 = int(_403.w);\n    int _425 = _422 & 1;\n    int _426 = 1 + _425;\n    int _430 = _426 + ((_422 >> 1) & 1);\n    if (gl_VertexIndex >= _413)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _469;\n    for (int i = 0; i < _409; i++)\n    {\n        int param_1 = (_394 + 1) + (i >> 1);\n        float4 _464 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _469 = _464.xy;\n        }\n        else\n        {\n            _469 = _464.zw;\n        }\n        int _487 = ((int(_469.x) * _413) + gl_VertexIndex) * _430;\n        int param_2 = _487;\n        int param_3 = _418;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _469.y);\n        if (shading)\n        {\n            if (_425 != 0)\n            {\n                int param_4 = _487 + 1;\n                int param_5 = _418;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _469.y);\n            }\n            if ((_422 & 2) != 0)\n            {\n                int param_6 = _487 + _426;\n                int param_7 = _418;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _469.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _546 = tangent;\n    float3 _548 = _546.xyz + dt;\n    tangent.x = _548.x;\n    tangent.y = _548.y;\n    tangent.z = _548.z;\n    bool _562;\n    if (shading)\n    {\n        _562 = int(_381_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _562 = shading;\n    }\n    if (_562)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_422 & 2) != 0)\n        {\n            float4 _578 = tangent;\n            float4 _580 = tangent;\n            float4 _585 = tangent;\n            float3 _587 = _585.xyz * rsqrt(max(dot(_578.xyz, _580.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _587.x;\n            tangent.y = _587.y;\n            tangent.z = _587.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _759 = { mul(float4(position, 1.0f), model).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _93_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _759;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _199 = _93_fa_stereo.x > 0.5f;\n    int _200;\n    if (_199)\n    {\n        _200 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _200 = gl_InstanceIndex;\n    }\n    if (asfloat(fa_vs_points.Load4(_200 * 32 + 0)).w < 0.5f)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_200 * 32 + 0)).xyz;\n    int _230;\n    if (_199)\n    {\n        _230 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _230 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_230 * 32 + 16));\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _101 = _93_fa_stereo.x > 0.5f;\n    bool _111;\n    if (_101)\n    {\n        _111 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _111 = _101;\n    }\n    float4x4 _113;\n    if (_111)\n    {\n        _113 = _93_fa_view_proj_r;\n    }\n    else\n    {\n        _113 = _93_fa_view_proj;\n    }\n    return _113;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _130 = _93_fa_retro.x > 0.0f;\n    bool _138;\n    if (_130)\n    {\n        _138 = p.w > 0.0f;\n    }\n    else\n    {\n        _138 = _130;\n    }\n    if (_138)\n    {\n        float2 _151 = float2(_93_fa_retro.x * _93_fa_retro.y, _93_fa_retro.x) * 0.5f;\n        float4 _152 = p;\n        float _155 = p.w;\n        float _166 = p.w;\n        float2 _167 = (floor(((_152.xy / _155.xx) * _151) + 0.5f.xx) / _151) * _166;\n        p.x = _167.x;\n        p.y = _167.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _179;\n    if (_93_fa_retro.z > 0.5f)\n    {\n        _179 = uv * p.w;\n    }\n    else\n    {\n        _179 = uv;\n    }\n    return _179;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _619 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _763 = _619.uv;\n    VertexData param_6 = _619;\n    vertex(param_6);\n    _763 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _648 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _648;\n    float4 param_7 = _648;\n    float4 _651 = fa_retro_snap(param_7);\n    clip = _651;\n    float2 param_8 = _763;\n    float4 param_9 = _651;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_93_fa_stereo.x > 0.5f)\n    {\n        float _670 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _794 = clip;\n        inside = _794.w + (_670 * _794.x);\n        _794.x = (0.5f * _794.x) + ((0.5f * _670) * _794.w);\n        clip = _794;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(_381_fa_skin_info.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = _724_fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_355",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_669",
            "hlsl_register_b_n": 6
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
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _84_fa_view_proj : packoffset(c0);\n    row_major float4x4 _84_fa_light_vp : packoffset(c4);\n    float4 _84_fa_uv_scale : packoffset(c8);\n    float4 _84_fa_time : packoffset(c9);\n    float4 _84_fa_lm_so : packoffset(c10);\n    float4 _84_fa_retro : packoffset(c11);\n    float4 _84_fa_weather : packoffset(c12);\n    float4 _84_fa_weather2 : packoffset(c13);\n    float4 _84_fa_wind_a : packoffset(c14);\n    float4 _84_fa_wind_b : packoffset(c15);\n    row_major float4x4 _84_fa_view_proj_r : packoffset(c16);\n    float4 _84_fa_stereo : packoffset(c20);\n};\n\nByteAddressBuffer fa_vs_points : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _393_fa_skin_info : packoffset(c0);\n    float4 _393_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _695_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _359 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _359) & 65535u);\n    return float((weights[i >> 1] >> _359) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_393_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _406 = int(_393_fa_skin_layout.x);\n    if (_406 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _423 = asfloat(weights[i]);\n            int _436 = base + ((int(joints[i]) + ((_423 < 0.0f) ? 256 : 0)) * 3);\n            float _439 = abs(_423);\n            int param = _436;\n            r0 += (fa_pal_texel(param) * _439);\n            int param_1 = _436 + 1;\n            r1 += (fa_pal_texel(param_1) * _439);\n            int param_2 = _436 + 2;\n            r2 += (fa_pal_texel(param_2) * _439);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _406)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _491 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_491 == 0.0f)\n            {\n                break;\n            }\n            int _502 = base + (param_6 * 3);\n            total += _491;\n            int param_7 = _502;\n            r0 += (fa_pal_texel(param_7) * _491);\n            int param_8 = _502 + 1;\n            r1 += (fa_pal_texel(param_8) * _491);\n            int param_9 = _502 + 2;\n            r2 += (fa_pal_texel(param_9) * _491);\n        }\n        if ((_406 < 8) && (total > 0.0f))\n        {\n            float4 _540 = total.xxxx;\n            r0 /= _540;\n            r1 /= _540;\n            r2 /= _540;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _258 = cross(model[1].xyz, model[2].xyz);\n    float _262 = (dot(model[0].xyz, _258) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _749 = { mul(float4(position, 1.0f), model).xyz, (((_258 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _262, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _262), texcoord0 * _84_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _749;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _189 = _84_fa_stereo.x > 0.5f;\n    int _190;\n    if (_189)\n    {\n        _190 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _190 = gl_InstanceIndex;\n    }\n    if (asfloat(fa_vs_points.Load4(_190 * 32 + 0)).w < 0.5f)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_190 * 32 + 0)).xyz;\n    int _220;\n    if (_189)\n    {\n        _220 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _220 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_220 * 32 + 16));\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _91 = _84_fa_stereo.x > 0.5f;\n    bool _101;\n    if (_91)\n    {\n        _101 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _101 = _91;\n    }\n    float4x4 _103;\n    if (_101)\n    {\n        _103 = _84_fa_view_proj_r;\n    }\n    else\n    {\n        _103 = _84_fa_view_proj;\n    }\n    return _103;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _120 = _84_fa_retro.x > 0.0f;\n    bool _128;\n    if (_120)\n    {\n        _128 = p.w > 0.0f;\n    }\n    else\n    {\n        _128 = _120;\n    }\n    if (_128)\n    {\n        float2 _141 = float2(_84_fa_retro.x * _84_fa_retro.y, _84_fa_retro.x) * 0.5f;\n        float4 _142 = p;\n        float _145 = p.w;\n        float _156 = p.w;\n        float2 _157 = (floor(((_142.xy / _145.xx) * _141) + 0.5f.xx) / _141) * _156;\n        p.x = _157.x;\n        p.y = _157.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _169;\n    if (_84_fa_retro.z > 0.5f)\n    {\n        _169 = uv * p.w;\n    }\n    else\n    {\n        _169 = uv;\n    }\n    return _169;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _614 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _753 = _614.uv;\n    VertexData param_6 = _614;\n    vertex(param_6);\n    _753 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _643 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _643;\n    float4 param_7 = _643;\n    float4 _646 = fa_retro_snap(param_7);\n    clip = _646;\n    float2 param_8 = _753;\n    float4 param_9 = _646;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_84_fa_stereo.x > 0.5f)\n    {\n        float _665 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _788 = clip;\n        inside = _788.w + (_665 * _788.x);\n        _788.x = (0.5f * _788.x) + ((0.5f * _665) * _788.w);\n        clip = _788;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(_393_fa_skin_info.w);\n    float4x4 _709 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_709, _695_fa_base_model);\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_366",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_639",
            "hlsl_register_b_n": 6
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
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _109_fa_view_proj : packoffset(c0);\n    row_major float4x4 _109_fa_light_vp : packoffset(c4);\n    float4 _109_fa_uv_scale : packoffset(c8);\n    float4 _109_fa_time : packoffset(c9);\n    float4 _109_fa_lm_so : packoffset(c10);\n    float4 _109_fa_retro : packoffset(c11);\n    float4 _109_fa_weather : packoffset(c12);\n    float4 _109_fa_weather2 : packoffset(c13);\n    float4 _109_fa_wind_a : packoffset(c14);\n    float4 _109_fa_wind_b : packoffset(c15);\n    row_major float4x4 _109_fa_view_proj_r : packoffset(c16);\n    float4 _109_fa_stereo : packoffset(c20);\n};\n\nByteAddressBuffer fa_vs_points : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _418_fa_skin_info : packoffset(c0);\n    float4 _418_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _981_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nint fa_morph_header()\n{\n    int _644 = int(_418_fa_skin_info.y);\n    return (_644 == (-2)) ? fa_anim_header : _644;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _654 = fa_morph_header();\n    if (_654 < 0)\n    {\n        return;\n    }\n    int param = _654;\n    float4 _663 = fa_pal_texel(param);\n    int _669 = min(int(_663.x), 64);\n    int _673 = int(_663.y);\n    int _678 = max(int(_663.z), 1);\n    int _682 = int(_663.w);\n    int _685 = _682 & 1;\n    int _686 = 1 + _685;\n    int _690 = _686 + ((_682 >> 1) & 1);\n    if (gl_VertexIndex >= _673)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _729;\n    for (int i = 0; i < _669; i++)\n    {\n        int param_1 = (_654 + 1) + (i >> 1);\n        float4 _724 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _729 = _724.xy;\n        }\n        else\n        {\n            _729 = _724.zw;\n        }\n        int _747 = ((int(_729.x) * _673) + gl_VertexIndex) * _690;\n        int param_2 = _747;\n        int param_3 = _678;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _729.y);\n        if (shading)\n        {\n            if (_685 != 0)\n            {\n                int param_4 = _747 + 1;\n                int param_5 = _678;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _729.y);\n            }\n            if ((_682 & 2) != 0)\n            {\n                int param_6 = _747 + _686;\n                int param_7 = _678;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _729.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _806 = tangent;\n    float3 _808 = _806.xyz + dt;\n    tangent.x = _808.x;\n    tangent.y = _808.y;\n    tangent.z = _808.z;\n    bool _822;\n    if (shading)\n    {\n        _822 = int(_418_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _822 = shading;\n    }\n    if (_822)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_682 & 2) != 0)\n        {\n            float4 _838 = tangent;\n            float4 _840 = tangent;\n            float4 _845 = tangent;\n            float3 _847 = _845.xyz * rsqrt(max(dot(_838.xyz, _840.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _847.x;\n            tangent.y = _847.y;\n            tangent.z = _847.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _384 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _384) & 65535u);\n    return float((weights[i >> 1] >> _384) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_418_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _431 = int(_418_fa_skin_layout.x);\n    if (_431 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _448 = asfloat(weights[i]);\n            int _461 = base + ((int(joints[i]) + ((_448 < 0.0f) ? 256 : 0)) * 3);\n            float _464 = abs(_448);\n            int param = _461;\n            r0 += (fa_pal_texel(param) * _464);\n            int param_1 = _461 + 1;\n            r1 += (fa_pal_texel(param_1) * _464);\n            int param_2 = _461 + 2;\n            r2 += (fa_pal_texel(param_2) * _464);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _431)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _516 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_516 == 0.0f)\n            {\n                break;\n            }\n            int _527 = base + (param_6 * 3);\n            total += _516;\n            int param_7 = _527;\n            r0 += (fa_pal_texel(param_7) * _516);\n            int param_8 = _527 + 1;\n            r1 += (fa_pal_texel(param_8) * _516);\n            int param_9 = _527 + 2;\n            r2 += (fa_pal_texel(param_9) * _516);\n        }\n        if ((_431 < 8) && (total > 0.0f))\n        {\n            float4 _565 = total.xxxx;\n            r0 /= _565;\n            r1 /= _565;\n            r2 /= _565;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _283 = cross(model[1].xyz, model[2].xyz);\n    float _287 = (dot(model[0].xyz, _283) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1029 = { mul(float4(position, 1.0f), model).xyz, (((_283 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _287, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _287), texcoord0 * _109_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1029;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _214 = _109_fa_stereo.x > 0.5f;\n    int _215;\n    if (_214)\n    {\n        _215 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _215 = gl_InstanceIndex;\n    }\n    if (asfloat(fa_vs_points.Load4(_215 * 32 + 0)).w < 0.5f)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_215 * 32 + 0)).xyz;\n    int _245;\n    if (_214)\n    {\n        _245 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _245 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_245 * 32 + 16));\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _116 = _109_fa_stereo.x > 0.5f;\n    bool _126;\n    if (_116)\n    {\n        _126 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _126 = _116;\n    }\n    float4x4 _128;\n    if (_126)\n    {\n        _128 = _109_fa_view_proj_r;\n    }\n    else\n    {\n        _128 = _109_fa_view_proj;\n    }\n    return _128;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _145 = _109_fa_retro.x > 0.0f;\n    bool _153;\n    if (_145)\n    {\n        _153 = p.w > 0.0f;\n    }\n    else\n    {\n        _153 = _145;\n    }\n    if (_153)\n    {\n        float2 _166 = float2(_109_fa_retro.x * _109_fa_retro.y, _109_fa_retro.x) * 0.5f;\n        float4 _167 = p;\n        float _170 = p.w;\n        float _181 = p.w;\n        float2 _182 = (floor(((_167.xy / _170.xx) * _166) + 0.5f.xx) / _166) * _181;\n        p.x = _182.x;\n        p.y = _182.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _194;\n    if (_109_fa_retro.z > 0.5f)\n    {\n        _194 = uv * p.w;\n    }\n    else\n    {\n        _194 = uv;\n    }\n    return _194;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _879 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _1033 = _879.uv;\n    VertexData param_6 = _879;\n    vertex(param_6);\n    _1033 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _908 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _908;\n    float4 param_7 = _908;\n    float4 _911 = fa_retro_snap(param_7);\n    clip = _911;\n    float2 param_8 = _1033;\n    float4 param_9 = _911;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_109_fa_stereo.x > 0.5f)\n    {\n        float _930 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _1076 = clip;\n        inside = _1076.w + (_930 * _1076.x);\n        _1076.x = (0.5f * _1076.x) + ((0.5f * _930) * _1076.w);\n        clip = _1076;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(_418_fa_skin_info.w);\n    float4x4 _995 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_995, _981_fa_base_model);\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_392",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_926",
            "hlsl_register_b_n": 6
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
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _72_fa_view_proj : packoffset(c0);\n    row_major float4x4 _72_fa_light_vp : packoffset(c4);\n    float4 _72_fa_uv_scale : packoffset(c8);\n    float4 _72_fa_time : packoffset(c9);\n    float4 _72_fa_lm_so : packoffset(c10);\n    float4 _72_fa_retro : packoffset(c11);\n    float4 _72_fa_weather : packoffset(c12);\n    float4 _72_fa_weather2 : packoffset(c13);\n    float4 _72_fa_wind_a : packoffset(c14);\n    float4 _72_fa_wind_b : packoffset(c15);\n    row_major float4x4 _72_fa_view_proj_r : packoffset(c16);\n    float4 _72_fa_stereo : packoffset(c20);\n};\n\nByteAddressBuffer fa_vs_points : register(t0);\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _332_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _332_fa_vel_prev_vp : packoffset(c4);\n    float4 _332_fa_vel_on : packoffset(c8);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _511_fa_base_model : packoffset(c0);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_time_now()\n{\n    return _72_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _253 = cross(model[1].xyz, model[2].xyz);\n    float _257 = (dot(model[0].xyz, _253) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _552 = { mul(float4(position, 1.0f), model).xyz, (((_253 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _257, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _257), texcoord0 * _72_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _552;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _184 = _72_fa_stereo.x > 0.5f;\n    int _186;\n    if (_184)\n    {\n        _186 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _186 = gl_InstanceIndex;\n    }\n    if (asfloat(fa_vs_points.Load4(_186 * 32 + 0)).w < 0.5f)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_186 * 32 + 0)).xyz;\n    int _215;\n    if (_184)\n    {\n        _215 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _215 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_215 * 32 + 16));\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _81 = _72_fa_stereo.x > 0.5f;\n    bool _91;\n    if (_81)\n    {\n        _91 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _91 = _81;\n    }\n    float4x4 _93;\n    if (_91)\n    {\n        _93 = _72_fa_view_proj_r;\n    }\n    else\n    {\n        _93 = _72_fa_view_proj;\n    }\n    return _93;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _109 = _72_fa_retro.x > 0.0f;\n    bool _117;\n    if (_109)\n    {\n        _117 = p.w > 0.0f;\n    }\n    else\n    {\n        _117 = _109;\n    }\n    if (_117)\n    {\n        float2 _130 = float2(_72_fa_retro.x * _72_fa_retro.y, _72_fa_retro.x) * 0.5f;\n        float4 _131 = p;\n        float _134 = p.w;\n        float _145 = p.w;\n        float2 _146 = (floor(((_131.xy / _134.xx) * _130) + 0.5f.xx) / _130) * _145;\n        p.x = _146.x;\n        p.y = _146.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _158;\n    if (_72_fa_retro.z > 0.5f)\n    {\n        _158 = uv * p.w;\n    }\n    else\n    {\n        _158 = uv;\n    }\n    return _158;\n}\n\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _336;\n    if (has_prev)\n    {\n        _336 = _332_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _336 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _351 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _553 = _351.world_pos;\n    float2 _556 = _351.uv;\n    VertexData param_6 = _351;\n    vertex(param_6);\n    _553 = param_6.world_pos;\n    _556 = param_6.uv;\n    float4 _365 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _383 = mul(_365, fa_view_proj_eye());\n    float4 clip = _383;\n    float4 param_7 = _383;\n    float4 _389 = fa_retro_snap(param_7);\n    clip = _389;\n    float2 param_8 = _556;\n    float4 param_9 = _389;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_553, 1.0f), _72_fa_light_vp).z;\n    fa_pre_r0 = float3(_72_fa_light_vp[0].x, _72_fa_light_vp[1].x, _72_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_72_fa_light_vp[0].y, _72_fa_light_vp[1].y, _72_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_72_fa_light_vp[0].z, _72_fa_light_vp[1].z, _72_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_336)\n    {\n        fa_vtime.x = _332_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_365, _332_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _332_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = _511_fa_base_model;\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = false;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer points : register(t5);\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _217_fa_camera_pos : packoffset(c0);\n    float4 _217_fa_ambient : packoffset(c1);\n    float4 _217_fa_base_color : packoffset(c2);\n    float4 _217_fa_emissive : packoffset(c3);\n    float4 _217_fa_model_emissive : packoffset(c4);\n    float4 _217_fa_pbr : packoffset(c5);\n    float4 _217_fa_maps : packoffset(c6);\n    float4 _217_fa_fog : packoffset(c7);\n    float4 _217_fa_fog_b : packoffset(c8);\n    float4 _217_fa_fog_c : packoffset(c9);\n    float4 _217_fa_counts : packoffset(c10);\n    float4 _217_fa_env_sky : packoffset(c11);\n    float4 _217_fa_env_horizon : packoffset(c12);\n    float4 _217_fa_time : packoffset(c13);\n    float4 _217_fa_cl_vpx : packoffset(c14);\n    float4 _217_fa_cl_vpy : packoffset(c15);\n    float4 _217_fa_cl_vpw : packoffset(c16);\n    float4 _217_fa_cl_fwd : packoffset(c17);\n    float4 _217_fa_cl_grid : packoffset(c18);\n    float4 _217_fa_cl_info : packoffset(c19);\n    float4 _217_fa_layers_a : packoffset(c20);\n    float4 _217_fa_layers_b : packoffset(c21);\n    float4 _217_fa_layers_c : packoffset(c22);\n    float4 _217_fa_layers_d : packoffset(c23);\n    float4 _217_fa_ct_a : packoffset(c24);\n    float4 _217_fa_ct_b : packoffset(c25);\n    float4 _217_fa_ct_vpx : packoffset(c26);\n    float4 _217_fa_ct_vpy : packoffset(c27);\n    float4 _217_fa_ct_vpw : packoffset(c28);\n    float4 _217_fa_ct_fwd : packoffset(c29);\n    float4 _217_fa_tr_a : packoffset(c30);\n    float4 _217_fa_tr_b : packoffset(c31);\n    float4 _217_fa_probe_sh[9] : packoffset(c32);\n    float4 _217_fa_atlas : packoffset(c41);\n    float4 _217_fa_rpa_tile : packoffset(c42);\n    float4 _217_fa_rpa_pos : packoffset(c43);\n    float4 _217_fa_rpa_bx : packoffset(c44);\n    float4 _217_fa_rpa_by : packoffset(c45);\n    float4 _217_fa_rpa_bz : packoffset(c46);\n    float4 _217_fa_rpb_tile : packoffset(c47);\n    float4 _217_fa_rpb_pos : packoffset(c48);\n    float4 _217_fa_rpb_bx : packoffset(c49);\n    float4 _217_fa_rpb_by : packoffset(c50);\n    float4 _217_fa_rpb_bz : packoffset(c51);\n    float4 _217_fa_gi : packoffset(c52);\n    float4 _217_fa_gi_px : packoffset(c53);\n    float4 _217_fa_retro : packoffset(c54);\n    float4 _217_fa_retro_b : packoffset(c55);\n    float4 _217_fa_layers_e : packoffset(c56);\n    float4 _217_fa_layers_f : packoffset(c57);\n    float4 _217_fa_leaf_a : packoffset(c58);\n    float4 _217_fa_leaf_b : packoffset(c59);\n    float4 _217_fa_weather : packoffset(c60);\n    float4 _217_fa_weather2 : packoffset(c61);\n    float4 _217_fa_weather3 : packoffset(c62);\n    float4 _217_fa_weather4 : packoffset(c63);\n    float4 _217_fa_camera_pos_r : packoffset(c64);\n    float4 _217_fa_stereo_px : packoffset(c65);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _222;\n    if (_217_fa_retro_b.z > 0.5f)\n    {\n        _222 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _222 = uv;\n    }\n    return _222;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _200 = fa_linear_to_srgb(param);\n        c = _200;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _209 = fa_srgb_to_linear(param_1);\n            c = _209;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    float3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    float3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    float3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _217_fa_env_horizon.w);\n    float param = _217_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _275 = fa_tex_fix(param_2, param_3);\n    float4 _985 = base_t;\n    _985.x = _275.x;\n    _985.y = _275.y;\n    _985.z = _275.z;\n    base_t = _985;\n    float4 _290 = (_985 * _217_fa_base_color) * i.vertex_color;\n    float3 _928 = i.world_normal;\n    float2 _951 = 0.0f.xx;\n    if (_217_fa_maps.z > 0.5f)\n    {\n        float param_4 = _217_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _217_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _328 = fa_tex_fix(param_6, param_7);\n        float3 m = (_328 * 2.0f) - 1.0f.xxx;\n        bool _336 = _217_fa_layers_f.w > 0.5f;\n        bool _343;\n        if (_336)\n        {\n            _343 = _217_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _343 = _336;\n        }\n        if (_343)\n        {\n            _951 = m.xy;\n        }\n        else\n        {\n            float3 _352 = m;\n            float2 _354 = _352.xy * _217_fa_maps.x;\n            float3 _993 = _352;\n            _993.x = _354.x;\n            _993.y = _354.y;\n            m = _993;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _993;\n            _928 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _217_fa_env_horizon.w);\n    float param_10 = _217_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _385 = fa_tex_fix(param_12, param_13);\n    float4 _996 = mrt;\n    _996.x = _385.x;\n    _996.y = _385.y;\n    _996.z = _385.z;\n    mrt = _996;\n    float4 _417 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _217_fa_env_horizon.w);\n    float param_14 = _217_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _417.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _429 = fa_tex_fix(param_16, param_17);\n    float param_18 = _217_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _217_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _461 = fa_tex_fix(param_20, param_21);\n    float _933 = _217_fa_layers_a.x;\n    float _934 = _217_fa_layers_a.y;\n    float _937 = _217_fa_layers_a.z;\n    float _936 = _217_fa_layers_b.w;\n    float _939 = _217_fa_layers_c.x;\n    if (_217_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_217_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _933 *= _429.y;\n            _934 *= _429.z;\n            _936 *= _417.w;\n        }\n        if (_217_fa_layers_c.z > 1.5f)\n        {\n            _937 *= mrt.x;\n            _939 *= mrt.w;\n        }\n    }\n    Surface _978 = { _290.xyz, _290.w, _928, clamp(_217_fa_pbr.x * _385.z, 0.0f, 1.0f), clamp(_217_fa_pbr.y * _385.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_217_fa_maps.y * (_429.x - 1.0f)), _217_fa_emissive.xyz + (_217_fa_model_emissive.xyz * _461), _933, _934, _217_fa_layers_b.xyz, _936, _937, _217_fa_layers_a.w, _939, _217_fa_layers_c.y, _217_fa_layers_d.xyz, _217_fa_tr_a.x, _217_fa_tr_a.y, _217_fa_tr_b.xyz, _217_fa_tr_a.z, _217_fa_layers_e.x, _217_fa_layers_e.y, _217_fa_layers_e.z, _217_fa_layers_f.xyz, _217_fa_layers_e.w, _951 };\n    return _978;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * asfloat(points.Load(28)));\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _799 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _799 = -_799;\n    }\n    float2 param = fa_uv;\n    float2 _631 = fa_retro_uv(param);\n    bool _639 = _217_fa_stereo_px.x > 0.0f;\n    bool _647;\n    if (_639)\n    {\n        _647 = gl_FragCoord.x >= _217_fa_stereo_px.x;\n    }\n    else\n    {\n        _647 = _639;\n    }\n    float4 _648;\n    if (_647)\n    {\n        _648 = _217_fa_camera_pos_r;\n    }\n    else\n    {\n        _648 = _217_fa_camera_pos;\n    }\n    float3 _661 = normalize(_648.xyz - fa_world_pos);\n    SurfaceInput _812 = { fa_world_pos, _799, fa_world_tangent, _631, fa_vertex_color, _661, gl_FrontFacing };\n    SurfaceInput param_1 = _812;\n    SurfaceInput _820 = { fa_world_pos, _799, fa_world_tangent, _631, fa_vertex_color, _661, gl_FrontFacing };\n    SurfaceInput param_2 = _820;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _676 = normalize(param_3.normal);\n    float3 _691 = normalize(float3(dot(fa_pre_r0, _676), dot(fa_pre_r1, _676), dot(fa_pre_r2, _676)));\n    float _703 = _691.z;\n    float2 e = _691.xy / ((abs(_691.x) + abs(_691.y)) + abs(_703)).xx;\n    if (_703 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _746 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _753;\n    if (_746)\n    {\n        _753 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _753 = _746;\n    }\n    if (_753)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_69",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_306",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_487",
            "hlsl_register_b_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_217",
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
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 5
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _103_fa_view_proj : packoffset(c0);\n    row_major float4x4 _103_fa_light_vp : packoffset(c4);\n    float4 _103_fa_uv_scale : packoffset(c8);\n    float4 _103_fa_time : packoffset(c9);\n    float4 _103_fa_lm_so : packoffset(c10);\n    float4 _103_fa_retro : packoffset(c11);\n    float4 _103_fa_weather : packoffset(c12);\n    float4 _103_fa_weather2 : packoffset(c13);\n    float4 _103_fa_wind_a : packoffset(c14);\n    float4 _103_fa_wind_b : packoffset(c15);\n    row_major float4x4 _103_fa_view_proj_r : packoffset(c16);\n    float4 _103_fa_stereo : packoffset(c20);\n};\n\nByteAddressBuffer fa_vs_points : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _394_fa_skin_info : packoffset(c0);\n    float4 _394_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _625_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _625_fa_vel_prev_vp : packoffset(c4);\n    float4 _625_fa_vel_on : packoffset(c8);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _827_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nint fa_morph_header()\n{\n    int _397 = int(_394_fa_skin_info.y);\n    return (_397 == (-2)) ? fa_anim_header : _397;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _407 = fa_morph_header();\n    if (_407 < 0)\n    {\n        return;\n    }\n    int param = _407;\n    float4 _416 = fa_pal_texel(param);\n    int _422 = min(int(_416.x), 64);\n    int _426 = int(_416.y);\n    int _431 = max(int(_416.z), 1);\n    int _435 = int(_416.w);\n    int _438 = _435 & 1;\n    int _439 = 1 + _438;\n    int _443 = _439 + ((_435 >> 1) & 1);\n    if (gl_VertexIndex >= _426)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _482;\n    for (int i = 0; i < _422; i++)\n    {\n        int param_1 = (_407 + 1) + (i >> 1);\n        float4 _477 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _482 = _477.xy;\n        }\n        else\n        {\n            _482 = _477.zw;\n        }\n        int _500 = ((int(_482.x) * _426) + gl_VertexIndex) * _443;\n        int param_2 = _500;\n        int param_3 = _431;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _482.y);\n        if (shading)\n        {\n            if (_438 != 0)\n            {\n                int param_4 = _500 + 1;\n                int param_5 = _431;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _482.y);\n            }\n            if ((_435 & 2) != 0)\n            {\n                int param_6 = _500 + _439;\n                int param_7 = _431;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _482.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _559 = tangent;\n    float3 _561 = _559.xyz + dt;\n    tangent.x = _561.x;\n    tangent.y = _561.y;\n    tangent.z = _561.z;\n    bool _575;\n    if (shading)\n    {\n        _575 = int(_394_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _575 = shading;\n    }\n    if (_575)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_435 & 2) != 0)\n        {\n            float4 _591 = tangent;\n            float4 _593 = tangent;\n            float4 _598 = tangent;\n            float3 _600 = _598.xyz * rsqrt(max(dot(_591.xyz, _593.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _600.x;\n            tangent.y = _600.y;\n            tangent.z = _600.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _103_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _282 = cross(model[1].xyz, model[2].xyz);\n    float _286 = (dot(model[0].xyz, _282) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _863 = { mul(float4(position, 1.0f), model).xyz, (((_282 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _286, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _286), texcoord0 * _103_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _863;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _214 = _103_fa_stereo.x > 0.5f;\n    int _215;\n    if (_214)\n    {\n        _215 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _215 = gl_InstanceIndex;\n    }\n    if (asfloat(fa_vs_points.Load4(_215 * 32 + 0)).w < 0.5f)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_215 * 32 + 0)).xyz;\n    int _244;\n    if (_214)\n    {\n        _244 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _244 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_244 * 32 + 16));\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _111 = _103_fa_stereo.x > 0.5f;\n    bool _121;\n    if (_111)\n    {\n        _121 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _121 = _111;\n    }\n    float4x4 _123;\n    if (_121)\n    {\n        _123 = _103_fa_view_proj_r;\n    }\n    else\n    {\n        _123 = _103_fa_view_proj;\n    }\n    return _123;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _139 = _103_fa_retro.x > 0.0f;\n    bool _147;\n    if (_139)\n    {\n        _147 = p.w > 0.0f;\n    }\n    else\n    {\n        _147 = _139;\n    }\n    if (_147)\n    {\n        float2 _160 = float2(_103_fa_retro.x * _103_fa_retro.y, _103_fa_retro.x) * 0.5f;\n        float4 _161 = p;\n        float _164 = p.w;\n        float _175 = p.w;\n        float2 _176 = (floor(((_161.xy / _164.xx) * _160) + 0.5f.xx) / _160) * _175;\n        p.x = _176.x;\n        p.y = _176.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _188;\n    if (_103_fa_retro.z > 0.5f)\n    {\n        _188 = uv * p.w;\n    }\n    else\n    {\n        _188 = uv;\n    }\n    return _188;\n}\n\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _629;\n    if (has_prev)\n    {\n        _629 = _625_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _629 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _644 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _864 = _644.world_pos;\n    float2 _867 = _644.uv;\n    VertexData param_6 = _644;\n    vertex(param_6);\n    _864 = param_6.world_pos;\n    _867 = param_6.uv;\n    float4 _658 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _676 = mul(_658, fa_view_proj_eye());\n    float4 clip = _676;\n    float4 param_7 = _676;\n    float4 _682 = fa_retro_snap(param_7);\n    clip = _682;\n    float2 param_8 = _867;\n    float4 param_9 = _682;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_864, 1.0f), _103_fa_light_vp).z;\n    fa_pre_r0 = float3(_103_fa_light_vp[0].x, _103_fa_light_vp[1].x, _103_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_103_fa_light_vp[0].y, _103_fa_light_vp[1].y, _103_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_103_fa_light_vp[0].z, _103_fa_light_vp[1].z, _103_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_629)\n    {\n        fa_vtime.x = _625_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_658, _625_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _625_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(_394_fa_skin_info.w);\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = _827_fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = false;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_100",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_369",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_600",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_804",
            "hlsl_register_b_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_217",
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
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _94_fa_view_proj : packoffset(c0);\n    row_major float4x4 _94_fa_light_vp : packoffset(c4);\n    float4 _94_fa_uv_scale : packoffset(c8);\n    float4 _94_fa_time : packoffset(c9);\n    float4 _94_fa_lm_so : packoffset(c10);\n    float4 _94_fa_retro : packoffset(c11);\n    float4 _94_fa_weather : packoffset(c12);\n    float4 _94_fa_weather2 : packoffset(c13);\n    float4 _94_fa_wind_a : packoffset(c14);\n    float4 _94_fa_wind_b : packoffset(c15);\n    row_major float4x4 _94_fa_view_proj_r : packoffset(c16);\n    float4 _94_fa_stereo : packoffset(c20);\n};\n\nByteAddressBuffer fa_vs_points : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _406_fa_skin_info : packoffset(c0);\n    float4 _406_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _619_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _619_fa_vel_prev_vp : packoffset(c4);\n    float4 _619_fa_vel_on : packoffset(c8);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _793_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _372 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _372) & 65535u);\n    return float((weights[i >> 1] >> _372) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_406_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _418 = int(_406_fa_skin_layout.x);\n    if (_418 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _435 = asfloat(weights[i]);\n            int _448 = base + ((int(joints[i]) + ((_435 < 0.0f) ? 256 : 0)) * 3);\n            float _451 = abs(_435);\n            int param = _448;\n            r0 += (fa_pal_texel(param) * _451);\n            int param_1 = _448 + 1;\n            r1 += (fa_pal_texel(param_1) * _451);\n            int param_2 = _448 + 2;\n            r2 += (fa_pal_texel(param_2) * _451);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _418)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _503 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_503 == 0.0f)\n            {\n                break;\n            }\n            int _514 = base + (param_6 * 3);\n            total += _503;\n            int param_7 = _514;\n            r0 += (fa_pal_texel(param_7) * _503);\n            int param_8 = _514 + 1;\n            r1 += (fa_pal_texel(param_8) * _503);\n            int param_9 = _514 + 2;\n            r2 += (fa_pal_texel(param_9) * _503);\n        }\n        if ((_418 < 8) && (total > 0.0f))\n        {\n            float4 _552 = total.xxxx;\n            r0 /= _552;\n            r1 /= _552;\n            r2 /= _552;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _94_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _272 = cross(model[1].xyz, model[2].xyz);\n    float _276 = (dot(model[0].xyz, _272) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _848 = { mul(float4(position, 1.0f), model).xyz, (((_272 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _276, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _276), texcoord0 * _94_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _848;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _204 = _94_fa_stereo.x > 0.5f;\n    int _205;\n    if (_204)\n    {\n        _205 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _205 = gl_InstanceIndex;\n    }\n    if (asfloat(fa_vs_points.Load4(_205 * 32 + 0)).w < 0.5f)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_205 * 32 + 0)).xyz;\n    int _234;\n    if (_204)\n    {\n        _234 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _234 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_234 * 32 + 16));\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _101 = _94_fa_stereo.x > 0.5f;\n    bool _111;\n    if (_101)\n    {\n        _111 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _111 = _101;\n    }\n    float4x4 _113;\n    if (_111)\n    {\n        _113 = _94_fa_view_proj_r;\n    }\n    else\n    {\n        _113 = _94_fa_view_proj;\n    }\n    return _113;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _129 = _94_fa_retro.x > 0.0f;\n    bool _137;\n    if (_129)\n    {\n        _137 = p.w > 0.0f;\n    }\n    else\n    {\n        _137 = _129;\n    }\n    if (_137)\n    {\n        float2 _150 = float2(_94_fa_retro.x * _94_fa_retro.y, _94_fa_retro.x) * 0.5f;\n        float4 _151 = p;\n        float _154 = p.w;\n        float _165 = p.w;\n        float2 _166 = (floor(((_151.xy / _154.xx) * _150) + 0.5f.xx) / _150) * _165;\n        p.x = _166.x;\n        p.y = _166.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _178;\n    if (_94_fa_retro.z > 0.5f)\n    {\n        _178 = uv * p.w;\n    }\n    else\n    {\n        _178 = uv;\n    }\n    return _178;\n}\n\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _623;\n    if (has_prev)\n    {\n        _623 = _619_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _623 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _638 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _849 = _638.world_pos;\n    float2 _852 = _638.uv;\n    VertexData param_6 = _638;\n    vertex(param_6);\n    _849 = param_6.world_pos;\n    _852 = param_6.uv;\n    float4 _652 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _670 = mul(_652, fa_view_proj_eye());\n    float4 clip = _670;\n    float4 param_7 = _670;\n    float4 _676 = fa_retro_snap(param_7);\n    clip = _676;\n    float2 param_8 = _852;\n    float4 param_9 = _676;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_849, 1.0f), _94_fa_light_vp).z;\n    fa_pre_r0 = float3(_94_fa_light_vp[0].x, _94_fa_light_vp[1].x, _94_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_94_fa_light_vp[0].y, _94_fa_light_vp[1].y, _94_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_94_fa_light_vp[0].z, _94_fa_light_vp[1].z, _94_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_623)\n    {\n        fa_vtime.x = _619_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_652, _619_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _619_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(_406_fa_skin_info.w);\n    float4x4 _807 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_807, _793_fa_base_model);\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = false;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_91",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_381",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_594",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_770",
            "hlsl_register_b_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_217",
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
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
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
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _119_fa_view_proj : packoffset(c0);\n    row_major float4x4 _119_fa_light_vp : packoffset(c4);\n    float4 _119_fa_uv_scale : packoffset(c8);\n    float4 _119_fa_time : packoffset(c9);\n    float4 _119_fa_lm_so : packoffset(c10);\n    float4 _119_fa_retro : packoffset(c11);\n    float4 _119_fa_weather : packoffset(c12);\n    float4 _119_fa_weather2 : packoffset(c13);\n    float4 _119_fa_wind_a : packoffset(c14);\n    float4 _119_fa_wind_b : packoffset(c15);\n    row_major float4x4 _119_fa_view_proj_r : packoffset(c16);\n    float4 _119_fa_stereo : packoffset(c20);\n};\n\nByteAddressBuffer fa_vs_points : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _431_fa_skin_info : packoffset(c0);\n    float4 _431_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _884_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _884_fa_vel_prev_vp : packoffset(c4);\n    float4 _884_fa_vel_on : packoffset(c8);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _1078_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nint fa_morph_header()\n{\n    int _656 = int(_431_fa_skin_info.y);\n    return (_656 == (-2)) ? fa_anim_header : _656;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _666 = fa_morph_header();\n    if (_666 < 0)\n    {\n        return;\n    }\n    int param = _666;\n    float4 _675 = fa_pal_texel(param);\n    int _681 = min(int(_675.x), 64);\n    int _685 = int(_675.y);\n    int _690 = max(int(_675.z), 1);\n    int _694 = int(_675.w);\n    int _697 = _694 & 1;\n    int _698 = 1 + _697;\n    int _702 = _698 + ((_694 >> 1) & 1);\n    if (gl_VertexIndex >= _685)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _741;\n    for (int i = 0; i < _681; i++)\n    {\n        int param_1 = (_666 + 1) + (i >> 1);\n        float4 _736 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _741 = _736.xy;\n        }\n        else\n        {\n            _741 = _736.zw;\n        }\n        int _759 = ((int(_741.x) * _685) + gl_VertexIndex) * _702;\n        int param_2 = _759;\n        int param_3 = _690;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _741.y);\n        if (shading)\n        {\n            if (_697 != 0)\n            {\n                int param_4 = _759 + 1;\n                int param_5 = _690;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _741.y);\n            }\n            if ((_694 & 2) != 0)\n            {\n                int param_6 = _759 + _698;\n                int param_7 = _690;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _741.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _818 = tangent;\n    float3 _820 = _818.xyz + dt;\n    tangent.x = _820.x;\n    tangent.y = _820.y;\n    tangent.z = _820.z;\n    bool _834;\n    if (shading)\n    {\n        _834 = int(_431_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _834 = shading;\n    }\n    if (_834)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_694 & 2) != 0)\n        {\n            float4 _850 = tangent;\n            float4 _852 = tangent;\n            float4 _857 = tangent;\n            float3 _859 = _857.xyz * rsqrt(max(dot(_850.xyz, _852.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _859.x;\n            tangent.y = _859.y;\n            tangent.z = _859.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _397 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _397) & 65535u);\n    return float((weights[i >> 1] >> _397) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_431_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _443 = int(_431_fa_skin_layout.x);\n    if (_443 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _460 = asfloat(weights[i]);\n            int _473 = base + ((int(joints[i]) + ((_460 < 0.0f) ? 256 : 0)) * 3);\n            float _476 = abs(_460);\n            int param = _473;\n            r0 += (fa_pal_texel(param) * _476);\n            int param_1 = _473 + 1;\n            r1 += (fa_pal_texel(param_1) * _476);\n            int param_2 = _473 + 2;\n            r2 += (fa_pal_texel(param_2) * _476);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _443)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _528 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_528 == 0.0f)\n            {\n                break;\n            }\n            int _539 = base + (param_6 * 3);\n            total += _528;\n            int param_7 = _539;\n            r0 += (fa_pal_texel(param_7) * _528);\n            int param_8 = _539 + 1;\n            r1 += (fa_pal_texel(param_8) * _528);\n            int param_9 = _539 + 2;\n            r2 += (fa_pal_texel(param_9) * _528);\n        }\n        if ((_443 < 8) && (total > 0.0f))\n        {\n            float4 _577 = total.xxxx;\n            r0 /= _577;\n            r1 /= _577;\n            r2 /= _577;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _119_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _297 = cross(model[1].xyz, model[2].xyz);\n    float _301 = (dot(model[0].xyz, _297) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1128 = { mul(float4(position, 1.0f), model).xyz, (((_297 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _301, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _301), texcoord0 * _119_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1128;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _229 = _119_fa_stereo.x > 0.5f;\n    int _230;\n    if (_229)\n    {\n        _230 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _230 = gl_InstanceIndex;\n    }\n    if (asfloat(fa_vs_points.Load4(_230 * 32 + 0)).w < 0.5f)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_230 * 32 + 0)).xyz;\n    int _259;\n    if (_229)\n    {\n        _259 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _259 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_259 * 32 + 16));\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _126 = _119_fa_stereo.x > 0.5f;\n    bool _136;\n    if (_126)\n    {\n        _136 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _136 = _126;\n    }\n    float4x4 _138;\n    if (_136)\n    {\n        _138 = _119_fa_view_proj_r;\n    }\n    else\n    {\n        _138 = _119_fa_view_proj;\n    }\n    return _138;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _154 = _119_fa_retro.x > 0.0f;\n    bool _162;\n    if (_154)\n    {\n        _162 = p.w > 0.0f;\n    }\n    else\n    {\n        _162 = _154;\n    }\n    if (_162)\n    {\n        float2 _175 = float2(_119_fa_retro.x * _119_fa_retro.y, _119_fa_retro.x) * 0.5f;\n        float4 _176 = p;\n        float _179 = p.w;\n        float _190 = p.w;\n        float2 _191 = (floor(((_176.xy / _179.xx) * _175) + 0.5f.xx) / _175) * _190;\n        p.x = _191.x;\n        p.y = _191.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _203;\n    if (_119_fa_retro.z > 0.5f)\n    {\n        _203 = uv * p.w;\n    }\n    else\n    {\n        _203 = uv;\n    }\n    return _203;\n}\n\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _888;\n    if (has_prev)\n    {\n        _888 = _884_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _888 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _903 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1129 = _903.world_pos;\n    float2 _1132 = _903.uv;\n    VertexData param_6 = _903;\n    vertex(param_6);\n    _1129 = param_6.world_pos;\n    _1132 = param_6.uv;\n    float4 _917 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _935 = mul(_917, fa_view_proj_eye());\n    float4 clip = _935;\n    float4 param_7 = _935;\n    float4 _941 = fa_retro_snap(param_7);\n    clip = _941;\n    float2 param_8 = _1132;\n    float4 param_9 = _941;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_1129, 1.0f), _119_fa_light_vp).z;\n    fa_pre_r0 = float3(_119_fa_light_vp[0].x, _119_fa_light_vp[1].x, _119_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_119_fa_light_vp[0].y, _119_fa_light_vp[1].y, _119_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_119_fa_light_vp[0].z, _119_fa_light_vp[1].z, _119_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_888)\n    {\n        fa_vtime.x = _884_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_917, _884_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _884_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(_431_fa_skin_info.w);\n    float4x4 _1092 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1092, _1078_fa_base_model);\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = false;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_116",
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
            "inst_name": "_859",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_1055",
            "hlsl_register_b_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_217",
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
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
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
    "shadow": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer fa_vs_points : register(t0);\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _46_fa_view_proj : packoffset(c0);\n    row_major float4x4 _46_fa_light_vp : packoffset(c4);\n    float4 _46_fa_uv_scale : packoffset(c8);\n    float4 _46_fa_time : packoffset(c9);\n    float4 _46_fa_lm_so : packoffset(c10);\n    float4 _46_fa_retro : packoffset(c11);\n    float4 _46_fa_weather : packoffset(c12);\n    float4 _46_fa_weather2 : packoffset(c13);\n    float4 _46_fa_wind_a : packoffset(c14);\n    float4 _46_fa_wind_b : packoffset(c15);\n    row_major float4x4 _46_fa_view_proj_r : packoffset(c16);\n    float4 _46_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _211_fa_base_model : packoffset(c0);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _130 = cross(model[1].xyz, model[2].xyz);\n    float _135 = (dot(model[0].xyz, _130) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _298 = { mul(float4(position, 1.0f), model).xyz, (((_130 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _135, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _135), texcoord0 * _46_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _298;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _55 = _46_fa_stereo.x > 0.5f;\n    int _57;\n    if (_55)\n    {\n        _57 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _57 = gl_InstanceIndex;\n    }\n    if (asfloat(fa_vs_points.Load4(_57 * 32 + 0)).w < 0.5f)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_57 * 32 + 0)).xyz;\n    int _92;\n    if (_55)\n    {\n        _92 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _92 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_92 * 32 + 16));\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = _211_fa_base_model;\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mul(float4(param_6.world_pos, 1.0f), _46_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_46",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_211",
            "hlsl_register_b_n": 6
          }
        ],
        "views": [
          {
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer fa_vs_points : register(t0);\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _78_fa_view_proj : packoffset(c0);\n    row_major float4x4 _78_fa_light_vp : packoffset(c4);\n    float4 _78_fa_uv_scale : packoffset(c8);\n    float4 _78_fa_time : packoffset(c9);\n    float4 _78_fa_lm_so : packoffset(c10);\n    float4 _78_fa_retro : packoffset(c11);\n    float4 _78_fa_weather : packoffset(c12);\n    float4 _78_fa_weather2 : packoffset(c13);\n    float4 _78_fa_wind_a : packoffset(c14);\n    float4 _78_fa_wind_b : packoffset(c15);\n    row_major float4x4 _78_fa_view_proj_r : packoffset(c16);\n    float4 _78_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _278_fa_skin_info : packoffset(c0);\n    float4 _278_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _509_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nint fa_morph_header()\n{\n    int _281 = int(_278_fa_skin_info.y);\n    return (_281 == (-2)) ? fa_anim_header : _281;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _291 = fa_morph_header();\n    if (_291 < 0)\n    {\n        return;\n    }\n    int param = _291;\n    float4 _300 = fa_pal_texel(param);\n    int _306 = min(int(_300.x), 64);\n    int _310 = int(_300.y);\n    int _315 = max(int(_300.z), 1);\n    int _319 = int(_300.w);\n    int _322 = _319 & 1;\n    int _323 = 1 + _322;\n    int _327 = _323 + ((_319 >> 1) & 1);\n    if (gl_VertexIndex >= _310)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _366;\n    for (int i = 0; i < _306; i++)\n    {\n        int param_1 = (_291 + 1) + (i >> 1);\n        float4 _361 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _366 = _361.xy;\n        }\n        else\n        {\n            _366 = _361.zw;\n        }\n        int _384 = ((int(_366.x) * _310) + gl_VertexIndex) * _327;\n        int param_2 = _384;\n        int param_3 = _315;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _366.y);\n        if (shading)\n        {\n            if (_322 != 0)\n            {\n                int param_4 = _384 + 1;\n                int param_5 = _315;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _366.y);\n            }\n            if ((_319 & 2) != 0)\n            {\n                int param_6 = _384 + _323;\n                int param_7 = _315;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _366.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _443 = tangent;\n    float3 _445 = _443.xyz + dt;\n    tangent.x = _445.x;\n    tangent.y = _445.y;\n    tangent.z = _445.z;\n    bool _459;\n    if (shading)\n    {\n        _459 = int(_278_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _459 = shading;\n    }\n    if (_459)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_319 & 2) != 0)\n        {\n            float4 _475 = tangent;\n            float4 _477 = tangent;\n            float4 _482 = tangent;\n            float3 _484 = _482.xyz * rsqrt(max(dot(_475.xyz, _477.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _484.x;\n            tangent.y = _484.y;\n            tangent.z = _484.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _160 = cross(model[1].xyz, model[2].xyz);\n    float _165 = (dot(model[0].xyz, _160) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _612 = { mul(float4(position, 1.0f), model).xyz, (((_160 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _165, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _165), texcoord0 * _78_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _612;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _86 = _78_fa_stereo.x > 0.5f;\n    int _87;\n    if (_86)\n    {\n        _87 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _87 = gl_InstanceIndex;\n    }\n    if (asfloat(fa_vs_points.Load4(_87 * 32 + 0)).w < 0.5f)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_87 * 32 + 0)).xyz;\n    int _122;\n    if (_86)\n    {\n        _122 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _122 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_122 * 32 + 16));\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(_278_fa_skin_info.w);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param = p;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    float4x4 param_3 = _509_fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _78_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "inst_name": "_78",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_278",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_509",
            "hlsl_register_b_n": 6
          }
        ],
        "views": [
          {
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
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
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer fa_vs_points : register(t0);\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _67_fa_view_proj : packoffset(c0);\n    row_major float4x4 _67_fa_light_vp : packoffset(c4);\n    float4 _67_fa_uv_scale : packoffset(c8);\n    float4 _67_fa_time : packoffset(c9);\n    float4 _67_fa_lm_so : packoffset(c10);\n    float4 _67_fa_retro : packoffset(c11);\n    float4 _67_fa_weather : packoffset(c12);\n    float4 _67_fa_weather2 : packoffset(c13);\n    float4 _67_fa_wind_a : packoffset(c14);\n    float4 _67_fa_wind_b : packoffset(c15);\n    row_major float4x4 _67_fa_view_proj_r : packoffset(c16);\n    float4 _67_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _289_fa_skin_info : packoffset(c0);\n    float4 _289_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _500_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _255 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _255) & 65535u);\n    return float((weights[i >> 1] >> _255) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_289_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _302 = int(_289_fa_skin_layout.x);\n    if (_302 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _319 = asfloat(weights[i]);\n            int _332 = base + ((int(joints[i]) + ((_319 < 0.0f) ? 256 : 0)) * 3);\n            float _335 = abs(_319);\n            int param = _332;\n            r0 += (fa_pal_texel(param) * _335);\n            int param_1 = _332 + 1;\n            r1 += (fa_pal_texel(param_1) * _335);\n            int param_2 = _332 + 2;\n            r2 += (fa_pal_texel(param_2) * _335);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _302)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _387 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_387 == 0.0f)\n            {\n                break;\n            }\n            int _398 = base + (param_6 * 3);\n            total += _387;\n            int param_7 = _398;\n            r0 += (fa_pal_texel(param_7) * _387);\n            int param_8 = _398 + 1;\n            r1 += (fa_pal_texel(param_8) * _387);\n            int param_9 = _398 + 2;\n            r2 += (fa_pal_texel(param_9) * _387);\n        }\n        if ((_302 < 8) && (total > 0.0f))\n        {\n            float4 _436 = total.xxxx;\n            r0 /= _436;\n            r1 /= _436;\n            r2 /= _436;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _149 = cross(model[1].xyz, model[2].xyz);\n    float _154 = (dot(model[0].xyz, _149) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _600 = { mul(float4(position, 1.0f), model).xyz, (((_149 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _154, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _154), texcoord0 * _67_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _600;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _75 = _67_fa_stereo.x > 0.5f;\n    int _76;\n    if (_75)\n    {\n        _76 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _76 = gl_InstanceIndex;\n    }\n    if (asfloat(fa_vs_points.Load4(_76 * 32 + 0)).w < 0.5f)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_76 * 32 + 0)).xyz;\n    int _111;\n    if (_75)\n    {\n        _111 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _111 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_111 * 32 + 16));\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(_289_fa_skin_info.w);\n    float4x4 _515 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    float4x4 param_3 = mul(_515, _500_fa_base_model);\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _67_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "inst_name": "_67",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_289",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_500",
            "hlsl_register_b_n": 6
          }
        ],
        "views": [
          {
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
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
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer fa_vs_points : register(t0);\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _94_fa_view_proj : packoffset(c0);\n    row_major float4x4 _94_fa_light_vp : packoffset(c4);\n    float4 _94_fa_uv_scale : packoffset(c8);\n    float4 _94_fa_time : packoffset(c9);\n    float4 _94_fa_lm_so : packoffset(c10);\n    float4 _94_fa_retro : packoffset(c11);\n    float4 _94_fa_weather : packoffset(c12);\n    float4 _94_fa_weather2 : packoffset(c13);\n    float4 _94_fa_wind_a : packoffset(c14);\n    float4 _94_fa_wind_b : packoffset(c15);\n    row_major float4x4 _94_fa_view_proj_r : packoffset(c16);\n    float4 _94_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _315_fa_skin_info : packoffset(c0);\n    float4 _315_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _766_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _281 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _281) & 65535u);\n    return float((weights[i >> 1] >> _281) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_315_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _328 = int(_315_fa_skin_layout.x);\n    if (_328 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _345 = asfloat(weights[i]);\n            int _358 = base + ((int(joints[i]) + ((_345 < 0.0f) ? 256 : 0)) * 3);\n            float _361 = abs(_345);\n            int param = _358;\n            r0 += (fa_pal_texel(param) * _361);\n            int param_1 = _358 + 1;\n            r1 += (fa_pal_texel(param_1) * _361);\n            int param_2 = _358 + 2;\n            r2 += (fa_pal_texel(param_2) * _361);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _328)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _413 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_413 == 0.0f)\n            {\n                break;\n            }\n            int _424 = base + (param_6 * 3);\n            total += _413;\n            int param_7 = _424;\n            r0 += (fa_pal_texel(param_7) * _413);\n            int param_8 = _424 + 1;\n            r1 += (fa_pal_texel(param_8) * _413);\n            int param_9 = _424 + 2;\n            r2 += (fa_pal_texel(param_9) * _413);\n        }\n        if ((_328 < 8) && (total > 0.0f))\n        {\n            float4 _462 = total.xxxx;\n            r0 /= _462;\n            r1 /= _462;\n            r2 /= _462;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nint fa_morph_header()\n{\n    int _541 = int(_315_fa_skin_info.y);\n    return (_541 == (-2)) ? fa_anim_header : _541;\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _551 = fa_morph_header();\n    if (_551 < 0)\n    {\n        return;\n    }\n    int param = _551;\n    float4 _560 = fa_pal_texel(param);\n    int _566 = min(int(_560.x), 64);\n    int _570 = int(_560.y);\n    int _575 = max(int(_560.z), 1);\n    int _579 = int(_560.w);\n    int _582 = _579 & 1;\n    int _583 = 1 + _582;\n    int _587 = _583 + ((_579 >> 1) & 1);\n    if (gl_VertexIndex >= _570)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _626;\n    for (int i = 0; i < _566; i++)\n    {\n        int param_1 = (_551 + 1) + (i >> 1);\n        float4 _621 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _626 = _621.xy;\n        }\n        else\n        {\n            _626 = _621.zw;\n        }\n        int _644 = ((int(_626.x) * _570) + gl_VertexIndex) * _587;\n        int param_2 = _644;\n        int param_3 = _575;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _626.y);\n        if (shading)\n        {\n            if (_582 != 0)\n            {\n                int param_4 = _644 + 1;\n                int param_5 = _575;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _626.y);\n            }\n            if ((_579 & 2) != 0)\n            {\n                int param_6 = _644 + _583;\n                int param_7 = _575;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _626.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _703 = tangent;\n    float3 _705 = _703.xyz + dt;\n    tangent.x = _705.x;\n    tangent.y = _705.y;\n    tangent.z = _705.z;\n    bool _719;\n    if (shading)\n    {\n        _719 = int(_315_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _719 = shading;\n    }\n    if (_719)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_579 & 2) != 0)\n        {\n            float4 _735 = tangent;\n            float4 _737 = tangent;\n            float4 _742 = tangent;\n            float3 _744 = _742.xyz * rsqrt(max(dot(_735.xyz, _737.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _744.x;\n            tangent.y = _744.y;\n            tangent.z = _744.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _175 = cross(model[1].xyz, model[2].xyz);\n    float _180 = (dot(model[0].xyz, _175) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _882 = { mul(float4(position, 1.0f), model).xyz, (((_175 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _180, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _180), texcoord0 * _94_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _882;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _101 = _94_fa_stereo.x > 0.5f;\n    int _102;\n    if (_101)\n    {\n        _102 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _102 = gl_InstanceIndex;\n    }\n    if (asfloat(fa_vs_points.Load4(_102 * 32 + 0)).w < 0.5f)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_102 * 32 + 0)).xyz;\n    int _137;\n    if (_101)\n    {\n        _137 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _137 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_137 * 32 + 16));\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(_315_fa_skin_info.w);\n    float4x4 _781 = fa_skin_matrix(param, param_1, param_2);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param_3 = p;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    float4x4 param_6 = mul(_781, _766_fa_base_model);\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mul(float4(param_12.world_pos, 1.0f), _94_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "inst_name": "_94",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_315",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_766",
            "hlsl_register_b_n": 6
          }
        ],
        "views": [
          {
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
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
          }
        ]
      },
      "fsFrom": "shadow"
    }
  }
}
