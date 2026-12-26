{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "fff3c1a404939e4bd2f8a7eb979b0b865a7db7fc20790ec4b25e88771ec9579e",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstatic const float _5814[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _752_fa_camera_pos : packoffset(c0);\n    float4 _752_fa_ambient : packoffset(c1);\n    float4 _752_fa_base_color : packoffset(c2);\n    float4 _752_fa_emissive : packoffset(c3);\n    float4 _752_fa_model_emissive : packoffset(c4);\n    float4 _752_fa_pbr : packoffset(c5);\n    float4 _752_fa_maps : packoffset(c6);\n    float4 _752_fa_fog : packoffset(c7);\n    float4 _752_fa_fog_b : packoffset(c8);\n    float4 _752_fa_fog_c : packoffset(c9);\n    float4 _752_fa_counts : packoffset(c10);\n    float4 _752_fa_env_sky : packoffset(c11);\n    float4 _752_fa_env_horizon : packoffset(c12);\n    float4 _752_fa_time : packoffset(c13);\n    float4 _752_fa_cl_vpx : packoffset(c14);\n    float4 _752_fa_cl_vpy : packoffset(c15);\n    float4 _752_fa_cl_vpw : packoffset(c16);\n    float4 _752_fa_cl_fwd : packoffset(c17);\n    float4 _752_fa_cl_grid : packoffset(c18);\n    float4 _752_fa_cl_info : packoffset(c19);\n    float4 _752_fa_layers_a : packoffset(c20);\n    float4 _752_fa_layers_b : packoffset(c21);\n    float4 _752_fa_layers_c : packoffset(c22);\n    float4 _752_fa_layers_d : packoffset(c23);\n    float4 _752_fa_ct_a : packoffset(c24);\n    float4 _752_fa_ct_b : packoffset(c25);\n    float4 _752_fa_ct_vpx : packoffset(c26);\n    float4 _752_fa_ct_vpy : packoffset(c27);\n    float4 _752_fa_ct_vpw : packoffset(c28);\n    float4 _752_fa_ct_fwd : packoffset(c29);\n    float4 _752_fa_tr_a : packoffset(c30);\n    float4 _752_fa_tr_b : packoffset(c31);\n    float4 _752_fa_probe_sh[9] : packoffset(c32);\n    float4 _752_fa_atlas : packoffset(c41);\n    float4 _752_fa_rpa_tile : packoffset(c42);\n    float4 _752_fa_rpa_pos : packoffset(c43);\n    float4 _752_fa_rpa_bx : packoffset(c44);\n    float4 _752_fa_rpa_by : packoffset(c45);\n    float4 _752_fa_rpa_bz : packoffset(c46);\n    float4 _752_fa_rpb_tile : packoffset(c47);\n    float4 _752_fa_rpb_pos : packoffset(c48);\n    float4 _752_fa_rpb_bx : packoffset(c49);\n    float4 _752_fa_rpb_by : packoffset(c50);\n    float4 _752_fa_rpb_bz : packoffset(c51);\n    float4 _752_fa_gi : packoffset(c52);\n    float4 _752_fa_gi_px : packoffset(c53);\n    float4 _752_fa_retro : packoffset(c54);\n    float4 _752_fa_retro_b : packoffset(c55);\n    float4 _752_fa_layers_e : packoffset(c56);\n    float4 _752_fa_layers_f : packoffset(c57);\n    float4 _752_fa_leaf_a : packoffset(c58);\n    float4 _752_fa_leaf_b : packoffset(c59);\n    float4 _752_fa_weather : packoffset(c60);\n    float4 _752_fa_weather2 : packoffset(c61);\n    float4 _752_fa_weather3 : packoffset(c62);\n    float4 _752_fa_weather4 : packoffset(c63);\n    float4 _752_fa_camera_pos_r : packoffset(c64);\n    float4 _752_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2451_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2451_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2451_fa_shadow_info[4] : packoffset(c20);\n    float4 _2451_fa_shadow_split : packoffset(c24);\n    float4 _2451_fa_shadow_cfg : packoffset(c25);\n    float4 _2451_fa_shadow_bias : packoffset(c26);\n    float4 _2451_fa_shadow_eye : packoffset(c27);\n    float4 _2451_fa_shadow_fwd : packoffset(c28);\n    float4 _2451_fa_shadow_lcfg : packoffset(c29);\n    float4 _2451_fa_vsm_win[12] : packoffset(c30);\n    float4 _2451_fa_vsm_ax : packoffset(c42);\n    float4 _2451_fa_vsm_ay : packoffset(c43);\n    float4 _2451_fa_vsm_az : packoffset(c44);\n    float4 _2451_fa_vsm_sel : packoffset(c45);\n    float4 _2451_fa_vsm_atlas : packoffset(c46);\n};\n\nByteAddressBuffer points : register(t7);\nTexture2D<float4> fa_light_tex : register(t8);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t9);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t11);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t12);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t10);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _9012;\n    if (_752_fa_retro_b.z > 0.5f)\n    {\n        _9012 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9012 = uv;\n    }\n    return _9012;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1713 = _752_fa_cl_info.x < 0.0f;\n    bool _1720;\n    if (!_1713)\n    {\n        _1720 = _752_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1720 = _1713;\n    }\n    bool _1728;\n    if (!_1720)\n    {\n        _1728 = _752_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1728 = _1720;\n    }\n    bool _1735;\n    if (!_1728)\n    {\n        _1735 = _752_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1735 = _1728;\n    }\n    bool _1742;\n    if (!_1735)\n    {\n        _1742 = _752_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1742 = _1735;\n    }\n    if (_1742)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1752 = float4(world_pos, 1.0f);\n    float _1758 = dot(_752_fa_cl_vpw, _1752);\n    if (!(_1758 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1780 = float2(dot(_752_fa_cl_vpx, _1752), dot(_752_fa_cl_vpy, _1752)) / _1758.xx;\n    int _1784 = int(_752_fa_cl_grid.x);\n    int _1788 = int(_752_fa_cl_grid.y);\n    int param = (int(_752_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_752_fa_cl_fwd.xyz, world_pos) + _752_fa_cl_fwd.w, _752_fa_cl_grid.w) / _752_fa_cl_grid.w) * _752_fa_cl_grid.z)), 0, int(_752_fa_cl_info.y) - 1) * _1788) + clamp(int(floor(((_1780.y * 0.5f) + 0.5f) * _752_fa_cl_grid.y)), 0, _1788 - 1)) * _1784)) + clamp(int(floor(((_1780.x * 0.5f) + 0.5f) * _752_fa_cl_grid.x)), 0, _1784 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1864 = fa_cluster_texel(param);\n    return int2(int(_1864.x), int(_1864.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _7757 = dot(_752_fa_ct_fwd.xyz, world_pos) + _752_fa_ct_fwd.w;\n    float _7760 = fwidth(_7757);\n    bool _7763 = _752_fa_ct_b.y > 0.5f;\n    bool _7770;\n    if (!_7763)\n    {\n        _7770 = _752_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7770 = _7763;\n    }\n    if (_7770)\n    {\n        fa_rt_slope = min(1.5f * _7760, 0.100000001490116119384765625f * _7757);\n    }\n    fa_cl_ndir = int(_752_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7785 = fa_cluster_lookup(param);\n    fa_cl_slot = _7785.x;\n    fa_cl_local = _7785.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8996 = fa_linear_to_srgb(param);\n        c = _8996;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _9004 = fa_srgb_to_linear(param_1);\n            c = _9004;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _635;\n    if (i.front_facing)\n    {\n        _635 = i.world_normal;\n    }\n    else\n    {\n        _635 = -i.world_normal;\n    }\n    float3 _659 = normalize(i.world_tangent.xyz - (_635 * dot(_635, i.world_tangent.xyz)));\n    float3 _686 = normalize(((_659 * m.x) + ((cross(_635, _659) * i.world_tangent.w) * m.y)) + (_635 * m.z));\n    float3 _689;\n    if (i.front_facing)\n    {\n        _689 = _686;\n    }\n    else\n    {\n        _689 = -_686;\n    }\n    return _689;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _752_fa_env_horizon.w);\n    float param = _752_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _9158 = fa_tex_fix(param_2, param_3);\n    float4 _12589 = base_t;\n    _12589.x = _9158.x;\n    _12589.y = _9158.y;\n    _12589.z = _9158.z;\n    base_t = _12589;\n    float4 _9172 = (_12589 * _752_fa_base_color) * i.vertex_color;\n    float3 _12298 = i.world_normal;\n    float2 _12321 = 0.0f.xx;\n    if (_752_fa_maps.z > 0.5f)\n    {\n        float param_4 = _752_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _752_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _9207 = fa_tex_fix(param_6, param_7);\n        float3 m = (_9207 * 2.0f) - 1.0f.xxx;\n        bool _9214 = _752_fa_layers_f.w > 0.5f;\n        bool _9221;\n        if (_9214)\n        {\n            _9221 = _752_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _9221 = _9214;\n        }\n        if (_9221)\n        {\n            _12321 = m.xy;\n        }\n        else\n        {\n            float3 _9230 = m;\n            float2 _9232 = _9230.xy * _752_fa_maps.x;\n            float3 _12597 = _9230;\n            _12597.x = _9232.x;\n            _12597.y = _9232.y;\n            m = _12597;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _12597;\n            _12298 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _752_fa_env_horizon.w);\n    float param_10 = _752_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _9262 = fa_tex_fix(param_12, param_13);\n    float4 _12600 = mrt;\n    _12600.x = _9262.x;\n    _12600.y = _9262.y;\n    _12600.z = _9262.z;\n    mrt = _12600;\n    float4 _9292 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _752_fa_env_horizon.w);\n    float param_14 = _752_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _9292.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _9303 = fa_tex_fix(param_16, param_17);\n    float param_18 = _752_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _752_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _9335 = fa_tex_fix(param_20, param_21);\n    float _12303 = _752_fa_layers_a.x;\n    float _12304 = _752_fa_layers_a.y;\n    float _12307 = _752_fa_layers_a.z;\n    float _12306 = _752_fa_layers_b.w;\n    float _12309 = _752_fa_layers_c.x;\n    if (_752_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_752_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _12303 *= _9303.y;\n            _12304 *= _9303.z;\n            _12306 *= _9292.w;\n        }\n        if (_752_fa_layers_c.z > 1.5f)\n        {\n            _12307 *= mrt.x;\n            _12309 *= mrt.w;\n        }\n    }\n    Surface _12348 = { _9172.xyz, _9172.w, _12298, clamp(_752_fa_pbr.x * _9262.z, 0.0f, 1.0f), clamp(_752_fa_pbr.y * _9262.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_752_fa_maps.y * (_9303.x - 1.0f)), _752_fa_emissive.xyz + (_752_fa_model_emissive.xyz * _9335), _12303, _12304, _752_fa_layers_b.xyz, _12306, _12307, _752_fa_layers_a.w, _12309, _752_fa_layers_c.y, _752_fa_layers_d.xyz, _752_fa_tr_a.x, _752_fa_tr_a.y, _752_fa_tr_b.xyz, _752_fa_tr_a.z, _752_fa_layers_e.x, _752_fa_layers_e.y, _752_fa_layers_e.z, _752_fa_layers_f.xyz, _752_fa_layers_e.w, _12321 };\n    return _12348;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * asfloat(points.Load(28)));\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1944 = rect.zw - rect.xy;\n    float2 _1948 = _1944 * atlas;\n    float2 _1952 = ddx * _1948;\n    float2 _1956 = ddy * _1948;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1944), clamp(0.5f * log2(max(max(dot(_1952, _1952), dot(_1956, _1956)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1989 = _752_fa_counts.y < 0.5f;\n    bool _1996;\n    if (!_1989)\n    {\n        _1996 = _752_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1996 = _1989;\n    }\n    if (_1996)\n    {\n        return;\n    }\n    float3 _2002 = ddx(world_pos);\n    float3 _2005 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2009 = fa_cluster_texel(param);\n    int _2013 = int(_2009.w);\n    if (_2013 < 1)\n    {\n        return;\n    }\n    int _2023 = int(_752_fa_counts.y + 0.5f);\n    int param_1 = _2023;\n    float4 _2027 = fa_light_texel(param_1);\n    float2 _2030 = _2027.yz;\n    int _2034 = int(_2027.w);\n    int param_2 = _2023 + 1;\n    float4 _2039 = fa_light_texel(param_2);\n    float _2040 = _2039.x;\n    int _2046 = int(_752_fa_counts.w + 0.5f) - 1;\n    int _2050 = int(_2009.z);\n    float3 _2315;\n    for (int k = 0; k < _2013; k++)\n    {\n        int _2063 = _2050 + k;\n        int param_3 = _2034 + (_2063 >> 2);\n        int _2080 = (_2023 + 2) + (int(fa_light_texel(param_3)[_2063 & 3]) * 7);\n        int param_4 = _2080 + 6;\n        float4 _2085 = fa_light_texel(param_4);\n        if (((int(_2085.w + 0.5f) >> _2046) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2080;\n        float4 _2100 = fa_light_texel(param_5);\n        int param_6 = _2080 + 1;\n        float4 _2105 = fa_light_texel(param_6);\n        int param_7 = _2080 + 2;\n        float4 _2110 = fa_light_texel(param_7);\n        float3 _2113 = _2100.xyz;\n        float _2118 = dot(_2113, world_pos) + _2100.w;\n        float3 _2120 = _2105.xyz;\n        float _2125 = dot(_2120, world_pos) + _2105.w;\n        float3 _2127 = _2110.xyz;\n        float _2132 = dot(_2127, world_pos) + _2110.w;\n        bool _2137 = abs(_2118) > 0.5f;\n        bool _2145;\n        if (!_2137)\n        {\n            _2145 = abs(_2125) > 0.5f;\n        }\n        else\n        {\n            _2145 = _2137;\n        }\n        bool _2153;\n        if (!_2145)\n        {\n            _2153 = abs(_2132) > 0.5f;\n        }\n        else\n        {\n            _2153 = _2145;\n        }\n        if (_2153)\n        {\n            continue;\n        }\n        float _2168 = clamp(dot(geo_normal, normalize(_2127)) * _2085.z, 0.0f, 1.0f);\n        if (_2168 <= 0.0f)\n        {\n            continue;\n        }\n        float _2188 = (clamp((0.5f - abs(_2132)) * 10.0f, 0.0f, 1.0f) * _2168) * _2085.x;\n        float2 _2196 = float2(_2118 + 0.5f, 0.5f - _2125);\n        float2 _2206 = float2(dot(_2113, _2002), dot(_2120, _2002));\n        float2 _2216 = float2(dot(_2113, _2005), dot(_2120, _2005));\n        int param_8 = _2080 + 5;\n        float4 _2221 = fa_light_texel(param_8);\n        int param_9 = _2080 + 3;\n        float4 _2226 = fa_light_texel(param_9);\n        int param_10 = _2080 + 4;\n        float4 _2231 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2221.xyz;\n        bool _2241 = _2226.z > _2226.x;\n        if (_2241)\n        {\n            float4 param_11 = _2226;\n            float2 param_12 = _2196;\n            float2 param_13 = _2030;\n            float2 param_14 = _2206;\n            float2 param_15 = _2216;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2040 > 0.5f) && (_2040 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2267 = fa_dc_to_linear(param_16);\n                float4 _12399 = tx;\n                _12399.x = _2267.x;\n                _12399.y = _2267.y;\n                _12399.z = _2267.z;\n                tx = _12399;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2188 * tex_a) * _2221.w, 0.0f, 1.0f).xxx);\n        if (_2231.z > _2231.x)\n        {\n            float4 param_17 = _2231;\n            float2 param_18 = _2196;\n            float2 param_19 = _2030;\n            float2 param_20 = _2206;\n            float2 param_21 = _2216;\n            float4 _2311 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2040 > 1.5f)\n            {\n                float3 param_22 = _2311.xyz;\n                float3 _2321 = fa_dc_to_srgb(param_22);\n                _2315 = _2321;\n            }\n            else\n            {\n                _2315 = _2311.xyz;\n            }\n            float3 _2330 = (_2315 * 2.0f) - 1.0f.xxx;\n            float2 _2335 = _2330.xy * _2085.y;\n            float3 _2357 = (normalize(_2113) * _2335.x) + (normalize(_2120) * _2335.y);\n            float3 _2360 = normalize(normal);\n            normal = normalize(lerp(_2360, normalize((_2360 * max(_2330.z, 0.0500000007450580596923828125f)) + (_2357 - (_2360 * dot(_2360, _2357)))), clamp(_2188 * (_2241 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _9664 = ix < org.x;\n    bool _9673;\n    if (!_9664)\n    {\n        _9673 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9673 = _9664;\n    }\n    bool _9681;\n    if (!_9673)\n    {\n        _9681 = iz < org.y;\n    }\n    else\n    {\n        _9681 = _9673;\n    }\n    bool _9690;\n    if (!_9681)\n    {\n        _9690 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9690 = _9681;\n    }\n    if (_9690)\n    {\n        return 0.0f;\n    }\n    int _9700 = ((ix & 31) * 32) + (iz & 31);\n    int _9705 = base + (_9700 >> 2);\n    float4 _9716 = fa_light_tex.Load(int3(int2(_9705 & 1023, _9705 >> 10), 0));\n    int _9719 = _9700 & 3;\n    float _9723;\n    if (_9719 == 0)\n    {\n        _9723 = _9716.x;\n    }\n    else\n    {\n        float _9731;\n        if (_9719 == 1)\n        {\n            _9731 = _9716.y;\n        }\n        else\n        {\n            float _9739;\n            if (_9719 == 2)\n            {\n                _9739 = _9716.z;\n            }\n            else\n            {\n                _9739 = _9716.w;\n            }\n            _9731 = _9739;\n        }\n        _9723 = _9731;\n    }\n    return float(y < (_9723 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_752_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _9769 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _9774 = _9769.xz - 0.5f.xx;\n    float2 _9777 = floor(_9774);\n    float2 _9781 = _9774 - _9777;\n    int _9785 = int(_9777.x);\n    int _9789 = int(_9777.y);\n    int _9793 = int(_752_fa_weather3.x);\n    int2 _9801 = int2(int(_752_fa_weather3.y), int(_752_fa_weather3.z));\n    int param = _9785;\n    int param_1 = _9789;\n    float _9809 = _9769.y;\n    float param_2 = _9809;\n    int param_3 = _9793;\n    int2 param_4 = _9801;\n    int _9817 = _9785 + 1;\n    int param_5 = _9817;\n    int param_6 = _9789;\n    float param_7 = _9809;\n    int param_8 = _9793;\n    int2 param_9 = _9801;\n    int _9831 = _9789 + 1;\n    int param_10 = _9785;\n    int param_11 = _9831;\n    float param_12 = _9809;\n    int param_13 = _9793;\n    int2 param_14 = _9801;\n    int param_15 = _9817;\n    int param_16 = _9831;\n    float param_17 = _9809;\n    int param_18 = _9793;\n    int2 param_19 = _9801;\n    float _9861 = _9781.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9861), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9861), _9781.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _752_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _9451 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _9461 = _9451 + dot(_9451, _9451.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_9461.x + _9461.y) * _9461.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _9475 = floor(p);\n    float2 _9478 = frac(p);\n    float2 _9486 = (_9478 * _9478) * (3.0f.xx - (_9478 * 2.0f));\n    float2 _9491 = mod(_9475, period.xx);\n    float2 _9498 = mod(_9475 + 1.0f.xx, period.xx);\n    float2 param = _9491;\n    float2 param_1 = float2(_9498.x, _9491.y);\n    float _9510 = _9486.x;\n    float2 param_2 = float2(_9491.x, _9498.y);\n    float2 param_3 = _9498;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _9510), lerp(fa_hash21(param_2), fa_hash21(param_3), _9510), _9486.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _9553 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_9553 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _9561 = xz * 3.0f;\n    float2 _9567 = mod(floor(_9561), 3840.0f.xx);\n    float2 param = _9567 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _9585 = frac(_9561) - 0.5f.xx;\n    float2 param_1 = _9567 + 3.0f.xx;\n    float2 param_2 = _9567 + 29.0f.xx;\n    float2 _9603 = _9585 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _9567 + 17.0f.xx;\n    float _9615 = frac((_752_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _9618 = length(_9603);\n    float _9623 = _9618 - (_9615 * 0.3499999940395355224609375f);\n    return (_9603 / max(_9618, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_9623 * 70.0f) * (((1.0f - _9615) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_9623)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_9585.x), abs(_9585.y))))) * _9553);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _9877 = clamp(_752_fa_weather.x, 0.0f, 1.0f);\n    float wet = _9877;\n    float _9881 = clamp(_752_fa_weather.y, 0.0f, 1.0f);\n    float snow = _9881;\n    float _9885 = clamp(_752_fa_weather.w, 0.0f, 1.0f);\n    float pud = _9885;\n    if (((_9877 <= 0.0f) && (_9881 <= 0.0f)) && (_9885 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9903 = 1.0f - fa_shelter(param);\n    float _9905 = wet;\n    float _9906 = _9905 * _9903;\n    wet = _9906;\n    float _9908 = snow;\n    float _9909 = _9908 * _9903;\n    snow = _9909;\n    float _9911 = pud;\n    float _9912 = _9911 * _9903;\n    pud = _9912;\n    if (((_9906 <= 0.0f) && (_9909 <= 0.0f)) && (_9912 <= 0.0f))\n    {\n        return;\n    }\n    float3 _9927 = s.normal;\n    float _9931 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_9927).y);\n    float _9934 = s.metallic;\n    float _9936 = 1.0f - clamp(_9934, 0.0f, 1.0f);\n    float _9940 = 1.0f - _9931;\n    float _9941 = wet * _9940;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9941) * _9936));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9941);\n    float _9964 = (0.300000011920928955078125f * _9941) * _9936;\n    if (_9964 > s.clearcoat)\n    {\n        s.clearcoat = _9964;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9977;\n    if (pud > 0.0f)\n    {\n        _9977 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9977 = 0.0f;\n    }\n    if (_9977 > 0.0f)\n    {\n        float2 _9995 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _9995 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_9995 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _10028 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _9977) * _9940;\n        if (_10028 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _10028.xxx);\n            float _10043 = clamp(_752_fa_weather2.x, 0.0f, 1.0f);\n            if (_10043 > 0.0f)\n            {\n                float2 param_5 = _9995;\n                float param_6 = _10043;\n                float param_7 = fa_footprint;\n                float2 _10055 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_10055.x, 0.0f, _10055.y) * _10028);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _10028));\n            s.metallic *= (1.0f - _10028);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _10028);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _10028);\n            s.clearcoat = max(s.clearcoat, _10028);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_752_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_9931 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9940;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _9931);\n    s.clearcoat *= _9940;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5739 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _5747 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _5750 = int(_5739);\n    int _5753 = int(_5747);\n    float _5763 = _5747 - float(_5753);\n    int _5818 = (_5750 * 9) + _5753;\n    int _5838 = ((_5750 + 1) * 9) + _5753;\n    return lerp(lerp(_5814[_5818], _5814[_5818 + 1], _5763), lerp(_5814[_5838], _5814[_5838 + 1], _5763), _5739 - float(_5750));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _12207 = false;\n    float _12208 = 1.0f;\n    float _12209 = 1.0f;\n    float _12210 = 1.0f;\n    float _12211 = 0.0f;\n    float _12212 = 0.0f;\n    float _12213 = 0.0f;\n    float _12214 = 0.0f;\n    float _12216 = 1.0f;\n    bool _12217 = false;\n    float3 _12218 = 0.0f.xxx;\n    float _12219 = 1.0f;\n    float _12220 = 1.0f;\n    float _12221 = 1.0f;\n    float _12222 = 0.0f;\n    float _12223 = 0.0f;\n    float3 _12224 = float3(1.0f, 0.0f, 0.0f);\n    float3 _12225 = float3(0.0f, 0.0f, 1.0f);\n    float _12226 = 1.0f;\n    float _12227 = 1.0f;\n    bool _12228 = false;\n    float _12229 = 0.0f;\n    float3 _12230 = float3(1.0f, 0.0f, 0.0f);\n    float _12231 = 0.0f;\n    float _12232 = 0.0f;\n    float3 _12233 = 1.0f.xxx;\n    float _12234 = 0.0f;\n    float _5897 = clamp(s.specular, 0.0f, 1.0f);\n    float _5901 = clamp(s.ior, 1.0f, 3.0f);\n    bool _5906 = (_5897 != 1.0f) || (_5901 != 1.5f);\n    bool _5914;\n    if (!_5906)\n    {\n        _5914 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _5914 = _5906;\n    }\n    if (_5914)\n    {\n        float _5922 = (_5901 - 1.0f) / (_5901 + 1.0f);\n        f0 = lerp(min((_5922 * _5922).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _5897, s.albedo, metallic.xxx);\n        _12208 = lerp(_5897, 1.0f, metallic);\n        _12207 = true;\n    }\n    float _5949 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_5949 > 0.0f)\n    {\n        float _5957 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _12211 = _5949;\n        _12212 = _5957;\n        float _5964 = _5957 * _5957;\n        _12213 = _5964;\n        _12214 = _5964 * _5964;\n        float _5976 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _12216 = _5976;\n        _12209 = 1.0f - (_5949 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5976, 0.0f, 1.0f), 5.0f))));\n        _12207 = true;\n    }\n    float3 _5995 = max(s.sheen_color, 0.0f.xxx);\n    float _6004 = max(_5995.x, max(_5995.y, _5995.z));\n    if (_6004 > 0.0f)\n    {\n        float _6012 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _12217 = true;\n        _12218 = _5995;\n        _12219 = _6012;\n        _12220 = _6012 * _6012;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6012;\n        float _6029 = fa_sheen_albedo(param, param_1);\n        _12222 = _6029;\n        _12221 = 1.0f - min(_6004 * _6029, 1.0f);\n        _12207 = true;\n    }\n    _12210 = _12209 * _12221;\n    float _6048 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6048 != 0.0f)\n    {\n        float3 _6063 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6063;\n        if (dot(_6063, _6063) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6075 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6075.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6075.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6075.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6079 = t;\n        float3 _6080 = normalize(_6079);\n        t = _6080;\n        float3 _6105 = normalize((_6080 * cos(s.anisotropy_rotation)) + ((cross(n, _6080) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _12224 = _6105;\n        _12225 = cross(n, _6105);\n        float _6115 = roughness * roughness;\n        float _6121 = lerp(_6115, 1.0f, _6048 * _6048);\n        bool _6123 = _6048 > 0.0f;\n        _12226 = _6123 ? _6121 : _6115;\n        _12227 = _6123 ? _6115 : _6121;\n        _12223 = _6048;\n        _12207 = true;\n    }\n    float _6140 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6140 > 0.0f)\n    {\n        float3 _6155 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6155;\n        if (dot(_6155, _6155) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6166 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6166.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6166.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6166.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6170 = t_1;\n        float3 _6171 = normalize(_6170);\n        t_1 = _6171;\n        float3 _6180 = cross(n, _6171) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _12230 = normalize((t_1 * s.hair_flow.x) + (_6180 * s.hair_flow.y));\n        }\n        else\n        {\n            _12230 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6180 * sin(s.anisotropy_rotation)));\n        }\n        _12228 = true;\n        _12229 = _6140;\n        _12231 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _12232 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _12233 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _12234 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6140;\n        _12207 = true;\n    }\n    FaLayers _12263 = { _12207, _12208, _12209, _12210, _12211, _12212, _12213, _12214, i.world_normal, _12216, _12217, _12218, _12219, _12220, _12221, _12222, _12223, _12224, _12225, _12226, _12227, _12228, _12229, _12230, _12231, _12232, _12233, _12234 };\n    return _12263;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4958_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4958_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_752_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4899 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4899;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_752_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _5551 = (1.0f - _752_fa_rpa_tile.w) - _752_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _5556 = _752_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_5551 > 0.0005000000237487256526947021484375f)\n    {\n        if (_5556)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _752_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5551;\n            }\n        }\n        else\n        {\n            amb = _752_fa_ambient.xyz * _5551;\n        }\n    }\n    bool _5606 = _752_fa_rpa_tile.w > 0.0f;\n    if (_5606)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _752_fa_rpa_tile.xy;\n            float param_4 = _752_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _752_fa_rpa_tile.w);\n        }\n    }\n    bool _5637 = _752_fa_rpb_tile.w > 0.0f;\n    if (_5637)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _752_fa_rpb_tile.xy;\n            float param_7 = _752_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _752_fa_rpb_tile.w);\n        }\n    }\n    if ((_5556 || _5606) || _5637)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _4919 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _4922 = _4919.x;\n    float _4924 = _4919.z;\n    float2 e = float2(_4922, _4924);\n    if (_4919.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_4924)) * ((_4922 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_4922)) * ((_4924 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _10143 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _10148 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _10153 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _10158 = fa_light_texel(param_3);\n    bool _10161 = _10158.z < 0.5f;\n    bool _10169;\n    if (!_10161)\n    {\n        _10169 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _10169 = _10161;\n    }\n    if (_10169)\n    {\n        return 0.0f.xxx;\n    }\n    float _10176 = max(_10143.w, 9.9999997473787516355514526367188e-05f);\n    float3 _10179 = _10148.xyz;\n    float3 _10183 = _10143.xyz;\n    float3 _10187 = (fa_world_pos - _10183) / _10176.xxx;\n    float3 _10196 = min(_10187 + 0.5f.xxx, (_10179 - 0.5f.xxx) - _10187);\n    float _10205 = min(_10196.x, min(_10196.y, _10196.z));\n    if (!(_10205 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _10220 = _10179 - 1.0f.xxx;\n    float3 _10221 = clamp(_10187, 0.0f.xxx, _10220);\n    float3 _10229 = min(floor(_10221), max(_10179 - 2.0f.xxx, 0.0f.xxx));\n    float3 _10233 = _10221 - _10229;\n    float3 _10244 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _10176));\n    int _10249 = int(_10153.y + 0.5f);\n    float _10254 = 0.3257350027561187744140625f * n.y;\n    float _10258 = 0.3257350027561187744140625f * n.z;\n    float _10262 = 0.3257350027561187744140625f * n.x;\n    float _10269 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _10276 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _10285 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _10292 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _10305 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _10312 = 8 + int(_10158.w);\n    float _10339;\n    float _10352;\n    float _10366;\n    for (int k = 0; k < _10312; k++)\n    {\n        float _10325 = float(k & 1);\n        float _10329 = float((k >> 1) & 1);\n        float _10333 = float((k >> 2) & 1);\n        if (_10325 > 0.5f)\n        {\n            _10339 = _10233.x;\n        }\n        else\n        {\n            _10339 = 1.0f - _10233.x;\n        }\n        if (_10329 > 0.5f)\n        {\n            _10352 = _10233.y;\n        }\n        else\n        {\n            _10352 = 1.0f - _10233.y;\n        }\n        if (_10333 > 0.5f)\n        {\n            _10366 = _10233.z;\n        }\n        else\n        {\n            _10366 = 1.0f - _10233.z;\n        }\n        float _10376 = (_10339 * _10352) * _10366;\n        if (!(_10376 > 0.0f))\n        {\n            continue;\n        }\n        float3 _10389 = min(_10229 + float3(_10325, _10329, _10333), _10220);\n        int _10409 = int(((_10153.x + _10389.x) + (_10148.x * (_10389.y + (_10148.y * _10389.z)))) + 0.5f);\n        float2 _10423 = float2(float(_10409 % _10249) * 10.0f, 1024.0f + (float(_10409 / _10249) * 11.0f));\n        float2 param_4 = _10423 + float2(9.5f, 10.5f);\n        float4 _10431 = fa_gi_fetch(param_4);\n        bool _10434 = _10431.y < 0.5f;\n        bool _10443;\n        if (!_10434)\n        {\n            _10443 = _10431.x > _10158.y;\n        }\n        else\n        {\n            _10443 = _10434;\n        }\n        if (_10443)\n        {\n            continue;\n        }\n        float3 _10455 = _10244 - (_10183 + (_10389 * _10176));\n        float _10458 = length(_10455);\n        float3 _10464 = _10455 / max(_10458, 9.9999997473787516355514526367188e-05f).xxx;\n        float _10474 = max(9.9999997473787516355514526367188e-05f, (dot(-_10464, n) + 1.0f) * 0.5f);\n        float w = _10376 * (_10474 * _10474);\n        float3 param_5 = _10464;\n        float2 param_6 = (_10423 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _10493 = fa_gi_fetch(param_6);\n        float _10500 = _10458 / max(_10153.z, 9.9999997473787516355514526367188e-05f);\n        float _10503 = _10493.x;\n        if (_10500 > _10503)\n        {\n            float _10516 = max(_10493.y - (_10503 * _10503), 0.0f);\n            float _10521 = _10500 - _10503;\n            float _10530 = _10516 / max(_10516 + (_10521 * _10521), 9.9999999600419720025001879548654e-13f);\n            w *= ((_10530 * _10530) * _10530);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _10423 + float2(0.5f, 10.5f);\n        float2 param_8 = _10423 + float2(1.5f, 10.5f);\n        float2 param_9 = _10423 + float2(2.5f, 10.5f);\n        float2 param_10 = _10423 + float2(3.5f, 10.5f);\n        float2 param_11 = _10423 + float2(4.5f, 10.5f);\n        float2 param_12 = _10423 + float2(5.5f, 10.5f);\n        float2 param_13 = _10423 + float2(6.5f, 10.5f);\n        float2 param_14 = _10423 + float2(7.5f, 10.5f);\n        float2 param_15 = _10423 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _10254)) + (fa_gi_fetch(param_9).xyz * _10258)) + (fa_gi_fetch(param_10).xyz * _10262)) + (fa_gi_fetch(param_11).xyz * _10269)) + (fa_gi_fetch(param_12).xyz * _10276)) + (fa_gi_fetch(param_13).xyz * _10285)) + (fa_gi_fetch(param_14).xyz * _10292)) + (fa_gi_fetch(param_15).xyz * _10305)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_10205 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _10654;\n    if (_752_fa_gi.z > 0.5f)\n    {\n        _10654 = _10158.x;\n    }\n    else\n    {\n        _10654 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_10153.w * _10654);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _10675 = _752_fa_stereo_px.x > 0.0f;\n    bool _10683;\n    if (_10675)\n    {\n        _10683 = gl_FragCoord.x >= _752_fa_stereo_px.x;\n    }\n    else\n    {\n        _10683 = _10675;\n    }\n    float4 _10684;\n    if (_10683)\n    {\n        _10684 = _752_fa_camera_pos_r;\n    }\n    else\n    {\n        _10684 = _752_fa_camera_pos;\n    }\n    float3 _10696 = normalize(_10684.xyz - fa_world_pos);\n    int _10701 = int(_752_fa_gi.x + 0.5f);\n    int _10706 = int(_752_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _10706) && (k < 8); k++)\n    {\n        int param = _10701 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _10696;\n        float3 _10731 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10736 = param_3 * left;\n        acc += (_10731 * _10736);\n        left -= _10736;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_752_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _10765 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _10765;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_752_fa_gi_px.x > 0.5f)\n    {\n        float4 _10807 = float4(fa_world_pos, 1.0f);\n        float2 _10826 = float2(dot(_752_fa_ct_vpx, _10807), dot(_752_fa_ct_vpy, _10807)) / max(dot(_752_fa_ct_vpw, _10807), 9.9999997473787516355514526367188e-05f).xx;\n        float _10835;\n        if (_752_fa_ct_a.y > 0.5f)\n        {\n            _10835 = (_10826.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _10835 = 0.5f - (_10826.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_10826.x * 0.5f) + 0.5f, _10835) * _752_fa_ct_a.zw), int2(0, 0), int2(_752_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_752_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _752_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_752_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_752_fa_cl_info.x) + int(_752_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_752_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7727;\n    if (fa_lm.z > 0.5f)\n    {\n        _7727 = 0.0f;\n    }\n    else\n    {\n        _7727 = 1.0f - clamp(_752_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _7738 = _7727 < 1.0f;\n    bool _7744;\n    if (_7738)\n    {\n        int param = li;\n        _7744 = fa_light_baked(param);\n    }\n    else\n    {\n        _7744 = _7738;\n    }\n    return _7744 ? _7727 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _7958 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _7964;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _7964 = normalize(_7958);\n    }\n    else\n    {\n        _7964 = normalize(_7958 - world_pos);\n    }\n    float3 _7979;\n    if (dot(gn, _7964) < 0.0f)\n    {\n        _7979 = -gn;\n    }\n    else\n    {\n        _7979 = gn;\n    }\n    return _7979;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _820_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _820_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _939 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _952 = (c - (ru * hx)) - p;\n        float3 _958 = ru * (2.0f * hx);\n        float _964 = max(dot(_958, _958), 9.9999999392252902907785028219223e-09f);\n        float _968 = dot(_952, _958);\n        float t = clamp((-_968) / _964, 0.0f, 1.0f);\n        if (_939)\n        {\n            float _983 = dot(r, _958);\n            float _989 = _964 - (_983 * _983);\n            if (abs(_989) > (9.9999997473787516355514526367188e-06f * _964))\n            {\n                t = clamp(((dot(r, _952) * _983) - _968) / _989, 0.0f, 1.0f);\n            }\n        }\n        return (p + _952) + (_958 * t);\n    }\n    float3 q = p;\n    float _1021 = dot(r, axis);\n    bool _1029;\n    if (_939)\n    {\n        _1029 = abs(_1021) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1029 = _939;\n    }\n    if (_1029)\n    {\n        float _1039 = dot(c - p, axis) / _1021;\n        if (_1039 > 0.0f)\n        {\n            q = p + (r * _1039);\n        }\n    }\n    float3 _1052 = q - c;\n    float2 xy = float2(dot(_1052, ru), dot(_1052, uu));\n    if (shape > 0.5f)\n    {\n        float _1067 = length(xy);\n        if (_1067 > hx)\n        {\n            xy *= (hx / _1067);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _701 = abs(d);\n    float _703 = _701.x;\n    float _705 = _701.y;\n    bool _706 = _703 >= _705;\n    bool _714;\n    if (_706)\n    {\n        _714 = _703 >= _701.z;\n    }\n    else\n    {\n        _714 = _706;\n    }\n    int _715;\n    if (_714)\n    {\n        _715 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _729;\n        if (_705 >= _701.z)\n        {\n            _729 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _729 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _715 = _729;\n    }\n    return _715;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _859 = dot(d, right);\n    float _863 = dot(d, up);\n    float _874;\n    if (((_859 * _859) + (_863 * _863)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _874 = atan2(_863, _859) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _874 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_874 - floor(_874)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1105 = fa_light_base(param);\n    bool _1109 = _752_fa_ambient.w > 4.5f;\n    int param_1 = _1105;\n    float4 _1113 = fa_light_texel(param_1);\n    int param_2 = _1105 + 1;\n    float4 _1118 = fa_light_texel(param_2);\n    float _1121 = _1118.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1133 = _1109 && (_1121 > 2.5f);\n    fa_light_is_area = _1133;\n    bool _1135 = _1121 < 0.5f;\n    float3 l;\n    if (_1135)\n    {\n        l = normalize(_1113.xyz);\n        if (_1109)\n        {\n            int param_3 = _1105 + 6;\n            float4 _1149 = fa_light_texel(param_3);\n            if (_1149.z > 0.5f)\n            {\n                int param_4 = _1105 + 4;\n                float4 _1159 = fa_light_texel(param_4);\n                int param_5 = _1105 + 5;\n                float4 _1164 = fa_light_texel(param_5);\n                float2 param_6 = _1149.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1159.xyz) * _1159.w, (-dot(world_pos, _1164.xyz)) * _1164.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1194 = _1113.xyz;\n        float3 _1196 = _1194 - world_pos;\n        float3 to_light = _1196;\n        float _1199 = length(_1196);\n        float reach = _1199;\n        bool front = true;\n        if (_1133)\n        {\n            int param_8 = _1105 + 7;\n            reach = max(_1199 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1105 + 4;\n            float4 _1223 = fa_light_texel(param_9);\n            int param_10 = _1105 + 5;\n            float4 _1228 = fa_light_texel(param_10);\n            int param_11 = _1105 + 6;\n            float4 _1233 = fa_light_texel(param_11);\n            float _1234 = _1233.w;\n            int param_12 = _1105 + 2;\n            float3 _1241 = normalize(fa_light_texel(param_12).xyz);\n            bool _1243 = _1234 > 1.5f;\n            bool _1251;\n            if (!_1243)\n            {\n                _1251 = dot(_1241, to_light) < 0.0f;\n            }\n            else\n            {\n                _1251 = _1243;\n            }\n            front = _1251;\n            float3 r = 0.0f.xxx;\n            bool _1258 = _752_fa_stereo_px.x > 0.0f;\n            bool _1269;\n            if (_1258)\n            {\n                _1269 = gl_FragCoord.x >= _752_fa_stereo_px.x;\n            }\n            else\n            {\n                _1269 = _1258;\n            }\n            float4 _1270;\n            if (_1269)\n            {\n                _1270 = _752_fa_camera_pos_r;\n            }\n            else\n            {\n                _1270 = _752_fa_camera_pos;\n            }\n            float3 _1283 = _1270.xyz - world_pos;\n            bool _1287 = dot(n, n) > 0.5f;\n            bool _1295;\n            if (_1287)\n            {\n                _1295 = dot(_1283, _1283) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1295 = _1287;\n            }\n            if (_1295)\n            {\n                r = reflect(-normalize(_1283), normalize(n));\n            }\n            float3 param_13 = _1194;\n            float3 param_14 = _1241;\n            float3 param_15 = _1223.xyz;\n            float3 param_16 = _1228.xyz;\n            float param_17 = _1223.w;\n            float param_18 = _1228.w;\n            float param_19 = _1234;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1331 = length(to_light);\n        dist = _1331;\n        l = to_light / max(_1331, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1345 = reach / max(_1113.w, 0.001000000047497451305389404296875f);\n        float _1351 = clamp(1.0f - (_1345 * _1345), 0.0f, 1.0f);\n        float _1353;\n        if (front)\n        {\n            _1353 = _1351 * _1351;\n        }\n        else\n        {\n            _1353 = 0.0f;\n        }\n        atten = _1353;\n        bool _1364 = _1121 < 2.5f;\n        if ((_1121 > 1.5f) && _1364)\n        {\n            int param_22 = _1105 + 2;\n            float4 _1372 = fa_light_texel(param_22);\n            float _1382 = _1372.w;\n            int param_23 = _1105 + 3;\n            float4 _1387 = fa_light_texel(param_23);\n            float _1388 = _1387.x;\n            float cos_inner = _1388;\n            if (_1388 > 1.5f)\n            {\n                cos_inner = lerp(_1382, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1382, cos_inner, dot(-l, normalize(_1372.xyz)));\n        }\n        if (_1109 && (_1121 < 1.5f))\n        {\n            int param_24 = _1105 + 6;\n            float4 _1412 = fa_light_texel(param_24);\n            if (_1412.z > 0.5f)\n            {\n                float3 _1420 = -to_light;\n                int param_25 = _1105 + 4;\n                int param_26 = _1105 + 5;\n                float3 _1434 = fa_light_texel(param_25).xyz;\n                float3 _1438 = fa_light_texel(param_26).xyz;\n                float3 _1447 = float3(dot(_1420, _1434), dot(_1420, _1438), dot(_1420, cross(_1434, _1438)));\n                float3 param_27 = _1447;\n                int _1451 = fa_cube_face(param_27);\n                int param_28 = _1451;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1478 = float2(dot(_1447, cross(param_29, param_30)), dot(_1447, param_30)) / max(dot(_1447, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1482 = _1451 / 3;\n                float2 param_31 = _1412.xy + (float2(float(_1451 - (_1482 * 3)), float(_1482)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1478.x), 0.5f - (0.5f * _1478.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1105 + 7;\n            float4 _1512 = fa_light_texel(param_33);\n            if (_1512.z > 0.5f)\n            {\n                int param_34 = _1105 + 2;\n                int param_35 = _1105 + 4;\n                int param_36 = _1105 + 5;\n                float2 param_37 = _1512.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1109 && _1364)\n            {\n                int param_42 = _1105 + 6;\n                float4 _1559 = fa_light_texel(param_42);\n                int param_43 = _1105 + 7;\n                float4 _1564 = fa_light_texel(param_43);\n                bool _1567 = _1559.z > 0.5f;\n                bool _1574;\n                if (!_1567)\n                {\n                    _1574 = _1564.z > 0.5f;\n                }\n                else\n                {\n                    _1574 = _1567;\n                }\n                if (_1574)\n                {\n                    int param_44 = _1105 + 2;\n                    float4 _1581 = fa_light_texel(param_44);\n                    float3 _1585 = normalize(_1581.xyz);\n                    int param_45 = _1105 + 4;\n                    float4 _1590 = fa_light_texel(param_45);\n                    int param_46 = _1105 + 5;\n                    float4 _1595 = fa_light_texel(param_46);\n                    if (_1567)\n                    {\n                        float3 _1603 = -to_light;\n                        float _1610 = _1581.w;\n                        float _1626 = 0.5f / max(dot(_1603, _1585) * (sqrt(max(1.0f - (_1610 * _1610), 0.0f)) / max(_1610, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1559.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1603, _1590.xyz) * _1626), 0.5f - (dot(_1603, _1595.xyz) * _1626));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1564.z > 0.5f)\n                    {\n                        float2 param_49 = _1564.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1585;\n                        float3 param_52 = _1590.xyz;\n                        float3 param_53 = _1595.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _12195 = _1118.xyz * atten;\n    if (_1109)\n    {\n        _12195 *= fa_light_tint;\n    }\n    int _1695;\n    if (_1135)\n    {\n        _1695 = 0;\n    }\n    else\n    {\n        _1695 = ((_1121 > 1.5f) && (_1121 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _12206 = { l, _12195, atten, 1.0f, dist, _1695 };\n    return _12206;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2439;\n    if (i == 0)\n    {\n        _2439 = _2451_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2457;\n        if (i == 1)\n        {\n            _2457 = _2451_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2465;\n            if (i == 2)\n            {\n                _2465 = _2451_fa_shadow_split.z;\n            }\n            else\n            {\n                _2465 = _2451_fa_shadow_split.w;\n            }\n            _2457 = _2465;\n        }\n        _2439 = _2457;\n    }\n    return _2439;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2451_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2902 = fa_vsm_texel(param);\n    int _2905 = entry & 3;\n    float _2908;\n    if (_2905 == 0)\n    {\n        _2908 = _2902.x;\n    }\n    else\n    {\n        float _2916;\n        if (_2905 == 1)\n        {\n            _2916 = _2902.y;\n        }\n        else\n        {\n            float _2924;\n            if (_2905 == 2)\n            {\n                _2924 = _2902.z;\n            }\n            else\n            {\n                _2924 = _2902.w;\n            }\n            _2916 = _2924;\n        }\n        _2908 = _2916;\n    }\n    return _2908;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2951 = 0.125f * exp2(float(level));\n    float _2957 = exp2(float(got - level));\n    float _2980 = _2951 * _2957;\n    return float4(_2451_fa_vsm_win[got].xy + (floor((page + floor(((_2451_fa_vsm_win[level].xy - _2451_fa_vsm_win[got].xy) / _2951.xx) + 0.5f.xx)) / _2957.xx) * _2980), _2980, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2999 = 0.125f * exp2(float(level));\n    float2 _3008 = floor((at - _2451_fa_vsm_win[level].xy) / _2999.xx);\n    float _3010 = _3008.x;\n    bool _3011 = _3010 < 0.0f;\n    bool _3018;\n    if (!_3011)\n    {\n        _3018 = _3008.y < 0.0f;\n    }\n    else\n    {\n        _3018 = _3011;\n    }\n    bool _3025;\n    if (!_3018)\n    {\n        _3025 = _3010 >= 64.0f;\n    }\n    else\n    {\n        _3025 = _3018;\n    }\n    bool _3032;\n    if (!_3025)\n    {\n        _3032 = _3008.y >= 64.0f;\n    }\n    else\n    {\n        _3032 = _3025;\n    }\n    if (_3032)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3048 = (int2(_2451_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3008)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3048.y * 64) + _3048.x;\n    float _3060 = fa_vsm_entry(param, param_1);\n    if (_3060 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3072 = (int(_3060 + 0.5f) >> 14) & 15;\n    if (_3072 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3072;\n        float2 param_4 = _3008;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3060);\n    }\n    return float4(_2451_fa_vsm_win[level].xy + (_3008 * _2999), _2999, _3060);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3109 = int(found.w + 0.5f);\n    int _3117 = (_3109 & 16383) - 1;\n    int _3123 = int(_2451_fa_vsm_az.w + 0.5f);\n    float _3127 = found.z * 0.0078125f;\n    float _3132;\n    if (_2451_fa_shadow_bias.y > 0.0f)\n    {\n        _3132 = _2451_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3132 = found.z * 0.01171875f;\n    }\n    float _3145 = _3132 * b.z;\n    int _3171 = _3117 / _3123;\n    float2 _3187 = (float2(float(_3117 - (_3171 * _3123)), float(_3171)) * 136.0f) + float2(4.0f, 4.0f + _2451_fa_vsm_atlas.w);\n    uv = (_3187 + clamp((((a.xy + (a.zw * _3145)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2451_fa_vsm_atlas.xy;\n    rect = float4((_3187 - 3.5f.xx) / _2451_fa_vsm_atlas.xy, (_3187 + 131.5f.xx) / _2451_fa_vsm_atlas.xy);\n    float _3219 = max(_2451_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3224;\n    if (_2451_fa_shadow_bias.x > 0.0f)\n    {\n        _3224 = _2451_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3224 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3145)) - _2451_fa_vsm_ax.w) * _2451_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3224 * (1.0f + (0.5f * b.w))) / _3219), _3127, _3219, ((_3127 * min(b.w, 3.0f)) * 0.5f) / _3219);\n    fa_vsm_fresh = float(_3109 >> 18);\n    return (_3109 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2749 = max(_2451_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2754 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2760 = sqrt(1.0f - (_2754 * _2754));\n    float _2768 = min(_2760 / max(_2754, 0.20000000298023223876953125f), 4.0f);\n    float _2773;\n    if (_2451_fa_shadow_bias.y > 0.0f)\n    {\n        _2773 = _2451_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2773 = 1.5f * _2451_fa_shadow_info[ci].x;\n    }\n    float4 _2798 = mul(float4(world + (n * (_2773 * _2760)), 1.0f), _2451_fa_shadow_mat[ci]);\n    rect = _2451_fa_shadow_rect[ci];\n    uv = _2798.xy;\n    z = 0.0f.xxxx;\n    float _2806 = _2798.x;\n    bool _2809 = _2806 < rect.x;\n    bool _2818;\n    if (!_2809)\n    {\n        _2818 = _2806 > rect.z;\n    }\n    else\n    {\n        _2818 = _2809;\n    }\n    bool _2827;\n    if (!_2818)\n    {\n        _2827 = _2798.y < rect.y;\n    }\n    else\n    {\n        _2827 = _2818;\n    }\n    bool _2836;\n    if (!_2827)\n    {\n        _2836 = _2798.y > rect.w;\n    }\n    else\n    {\n        _2836 = _2827;\n    }\n    bool _2843;\n    if (!_2836)\n    {\n        _2843 = _2798.z > 1.0f;\n    }\n    else\n    {\n        _2843 = _2836;\n    }\n    if (_2843)\n    {\n        return false;\n    }\n    float _2852;\n    if (_2451_fa_shadow_bias.x > 0.0f)\n    {\n        _2852 = _2451_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2852 = 1.5f * _2451_fa_shadow_info[ci].x;\n    }\n    z = float4(_2798.z - ((_2852 * (1.0f + (0.5f * _2768))) / _2749), _2451_fa_shadow_info[ci].x, _2749, ((_2451_fa_shadow_info[ci].x * min(_2768, 3.0f)) * 0.5f) / _2749);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2498 = fa_shadow_depth(param, param_1);\n    float _2502;\n    if (conv.x < 0.5f)\n    {\n        _2502 = _2498;\n    }\n    else\n    {\n        _2502 = (conv.y * conv.z) / (conv.z - (_2498 * (conv.z - conv.y)));\n    }\n    return _2502;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2400;\n    if (gl_FragCoord.x >= _752_fa_stereo_px.x)\n    {\n        _2400 = _752_fa_stereo_px.x;\n    }\n    else\n    {\n        _2400 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2400, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2548 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2554 = float2(cos(_2548), sin(_2548));\n    float2 dir = _2554;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2563;\n        if (k < 0.0f)\n        {\n            _2563 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2563 = k;\n        }\n        float _2586 = clamp((_2563 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2604 = sqrt((float(i) + 0.5f) * 0.0625f) * _2586;\n            float2 param_3 = uv + (dir * (_2451_fa_shadow_bias.zw * _2604));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2618 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2618 < (zr - (_2604 * plane)))\n            {\n                sum += _2618;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2646 = sum / cnt;\n        float _2656;\n        if (k < 0.0f)\n        {\n            _2656 = (-k) / max(_2646, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2656 = k;\n        }\n        fa_shadow_want = ((max(zr - _2646, 0.0f) * unit) * _2656) / texel_m;\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2554;\n    }\n    float lit = 0.0f;\n    int _2684 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2684; i_1++)\n    {\n        float _2703 = sqrt((float(i_1) + 0.5f) / float(_2684)) * radius;\n        float2 param_7 = uv + (dir * (_2451_fa_shadow_bias.zw * _2703));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2703 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2684);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_752_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3600 = int(_2451_fa_shadow_cfg.x + 0.5f);\n    if (_3600 < 1)\n    {\n        return 1.0f;\n    }\n    bool _3609 = _2451_fa_shadow_lcfg.y > 0.5f;\n    float _3619 = dot(world - _2451_fa_shadow_eye.xyz, _2451_fa_shadow_fwd.xyz);\n    float _3622;\n    if (_3609)\n    {\n        _3622 = _2451_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _3600 - 1;\n        _3622 = fa_shadow_split_at(param);\n    }\n    if (_3619 > _3622)\n    {\n        return 1.0f;\n    }\n    int _3644 = int(_2451_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_3609)\n    {\n        int _3662 = int(_2451_fa_vsm_sel.w + 0.5f);\n        float _3677 = log2(max(((_2451_fa_vsm_sel.x * _3619) + _2451_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2451_fa_vsm_sel.z;\n        int _3682 = clamp(int(floor(_3677)), 0, _3662);\n        own = _3682;\n        if (((_2451_fa_shadow_cfg.y > 0.0f) && (_3677 > 0.0f)) && (_3682 < _3662))\n        {\n            t = clamp((frac(_3677) - (1.0f - _2451_fa_shadow_cfg.y)) / _2451_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _3707 = (_3644 == 2) && (own < _3662);\n        wide = _3707;\n        int _3709;\n        if (_3707)\n        {\n            _3709 = min((own + 2), _3662);\n        }\n        else\n        {\n            _3709 = own;\n        }\n        m = _3709;\n        end = _3662 + 1;\n        tries = _3662 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _3725 = _3600 > 1;\n        bool _3732;\n        if (_3725)\n        {\n            _3732 = _3619 > _2451_fa_shadow_split.x;\n        }\n        else\n        {\n            _3732 = _3725;\n        }\n        if (_3732)\n        {\n            m = 1;\n        }\n        bool _3736 = _3600 > 2;\n        bool _3743;\n        if (_3736)\n        {\n            _3743 = _3619 > _2451_fa_shadow_split.y;\n        }\n        else\n        {\n            _3743 = _3736;\n        }\n        if (_3743)\n        {\n            m = 2;\n        }\n        bool _3747 = _3600 > 3;\n        bool _3754;\n        if (_3747)\n        {\n            _3754 = _3619 > _2451_fa_shadow_split.z;\n        }\n        else\n        {\n            _3754 = _3747;\n        }\n        if (_3754)\n        {\n            m = 3;\n        }\n        int _3758 = min(_3600, 4);\n        end = _3758;\n        tries = _3758;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_3609)\n    {\n        pa = float4(dot(world, _2451_fa_vsm_ax.xyz), dot(world, _2451_fa_vsm_ay.xyz), dot(n, _2451_fa_vsm_ax.xyz), dot(n, _2451_fa_vsm_ay.xyz));\n        float _3794 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _3800 = sqrt(1.0f - (_3794 * _3794));\n        pb = float4(dot(world, _2451_fa_vsm_az.xyz), dot(n, _2451_fa_vsm_az.xyz), _3800, min(_3800 / max(_3794, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    int _3963;\n    float _3991;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_3609)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _3848 = fa_vsm_page_at(param_1, param_2);\n            float _3850 = _3848.w;\n            bool _3851 = _3850 >= 0.0f;\n            has = _3851;\n            none = (_3850 > (-1.5f)) && (!_3851);\n            if (_3851)\n            {\n                float4 param_3 = _3848;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _3871 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _3871;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _3887 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _3887;\n        }\n        float v = -1.0f;\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _3644;\n            float param_25 = _2451_fa_shadow_cfg.w;\n            float _3921 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25);\n            v = _3921;\n        }\n        if (wide)\n        {\n            wide = false;\n            bool _3930 = (v >= 0.0f) && (v < 1.0f);\n            bool _3941;\n            if (_3930)\n            {\n                _3941 = (fa_shadow_want * exp2(float(m - own))) > 3.5f;\n            }\n            else\n            {\n                _3941 = _3930;\n            }\n            if (!_3941)\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _3963 = end;\n            }\n            else\n            {\n                _3963 = m + 1;\n            }\n            m = _3963;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_3609)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2451_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_26 = m - 1;\n                    _3991 = fa_shadow_split_at(param_26);\n                }\n                else\n                {\n                    _3991 = _2451_fa_shadow_fwd.w;\n                }\n                int param_27 = m;\n                float _4010 = _2451_fa_shadow_cfg.y * max(fa_shadow_split_at(param_27) - _3991, 9.9999997473787516355514526367188e-05f);\n                int param_28 = m;\n                t = clamp((_3619 - (fa_shadow_split_at(param_28) - _4010)) / _4010, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_3609)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_3609)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4059 = max(_2451_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2451_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_3619 - (_2451_fa_shadow_split.x - _4059)) / _4059, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4080;\n        if ((found + 1) < _3600)\n        {\n            _4080 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4080 = 1.0f;\n        }\n        s = lerp(s, _4080, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4249 = _752_fa_ct_b.y > 0.5f;\n    bool _4255;\n    if (_4249)\n    {\n        _4255 = _752_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4255 = _4249;\n    }\n    if (_4255)\n    {\n        float _4269 = dot(_752_fa_ct_fwd.xyz, fa_world_pos) + _752_fa_ct_fwd.w;\n        float4 _4277 = float4(fa_world_pos, 1.0f);\n        float _4283 = dot(_752_fa_ct_vpw, _4277);\n        if (_4283 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4302 = float2(dot(_752_fa_ct_vpx, _4277), dot(_752_fa_ct_vpy, _4277)) / _4283.xx;\n            float _4307 = (_4302.x * 0.5f) + 0.5f;\n            float _4311;\n            if (_752_fa_ct_a.y > 0.5f)\n            {\n                _4311 = (_4302.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4311 = 0.5f - (_4302.y * 0.5f);\n            }\n            bool _4327 = _4307 >= 0.0f;\n            bool _4333;\n            if (_4327)\n            {\n                _4333 = _4307 < 1.0f;\n            }\n            else\n            {\n                _4333 = _4327;\n            }\n            bool _4339;\n            if (_4333)\n            {\n                _4339 = _4311 >= 0.0f;\n            }\n            else\n            {\n                _4339 = _4333;\n            }\n            bool _4345;\n            if (_4339)\n            {\n                _4345 = _4311 < 1.0f;\n            }\n            else\n            {\n                _4345 = _4339;\n            }\n            if (_4345)\n            {\n                float4 _4370 = fa_screen_tex.Load(int3(clamp(int2(float2(_4307, _4311) * _752_fa_ct_a.zw), int2(0, 0), int2(_752_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _4373 = _4370.w > 0.5f;\n                bool _4389;\n                if (_4373)\n                {\n                    _4389 = abs(_4269 - _4370.x) <= (((0.00200000009499490261077880859375f * _4269) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4389 = _4373;\n                }\n                if (_4389)\n                {\n                    rt_hit = true;\n                    rt_vis = _4370.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _4396 = !rt_hit;\n    bool _4403;\n    if (!_4396)\n    {\n        _4403 = _752_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4403 = _4396;\n    }\n    if (_4403)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _4412 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4412;\n    }\n    if (rt_hit)\n    {\n        float _4419;\n        if (_752_fa_ct_b.z > 0.5f)\n        {\n            _4419 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4419 = rt_vis;\n        }\n        return _4419;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _4442 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _4445 = _4442.w > 0.5f;\n    bool _4455;\n    if (_4445)\n    {\n        _4455 = abs(d - _4442.x) <= tol;\n    }\n    else\n    {\n        _4455 = _4445;\n    }\n    if (_4455)\n    {\n        best = min(best, mod(floor(_4442.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3280 = _752_fa_pbr.z < 0.5f;\n    bool _3287;\n    if (!_3280)\n    {\n        _3287 = _2451_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3287 = _3280;\n    }\n    if (_3287)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2451_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3300 = fa_light_texel(param);\n    float _3301 = _3300.x;\n    if (_3301 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3310 = int(_3301 + 0.5f);\n    int param_1 = _3310;\n    float4 _3314 = fa_light_texel(param_1);\n    int param_2 = _3310 + 1;\n    float4 _3319 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3322 = _3314.y;\n    if (_3322 > 0.0f)\n    {\n        float _3339 = 1.0f - smoothstep(0.75f * _3322, _3322, length(world - _2451_fa_shadow_eye.xyz));\n        fade = _3339;\n        if (_3339 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_3314.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _3363 = (_3310 + 2) + (face * 6);\n    int param_4 = _3363;\n    int param_5 = _3363 + 1;\n    int param_6 = _3363 + 3;\n    float4 _3377 = fa_light_texel(param_6);\n    int param_7 = _3363 + 4;\n    float4 _3382 = fa_light_texel(param_7);\n    int param_8 = _3363 + 5;\n    float4 _3387 = fa_light_texel(param_8);\n    float _3399 = _3387.x * max(dot(_3377, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _3404 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3427 = clamp(dot(n, _3377.xyz), -1.0f, 1.0f);\n    float _3446 = min(sqrt(1.0f - (_3427 * _3427)) / max(abs(dot(n, world - lpos)) / max(dot(_3377, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _3449 = _3319.y;\n    float _3451;\n    if (_3449 > 0.0f)\n    {\n        _3451 = _3449;\n    }\n    else\n    {\n        _3451 = 1.5f * _3399;\n    }\n    float4 _3471 = float4(world + (n * (_3451 * sqrt(1.0f - (_3404 * _3404)))), 1.0f);\n    float _3475 = dot(_3377, _3471);\n    float _3478 = _3387.y;\n    if (_3475 < _3478)\n    {\n        return 1.0f;\n    }\n    float2 _3493 = float2(dot(fa_light_texel(param_4), _3471), dot(fa_light_texel(param_5), _3471)) / _3475.xx;\n    float _3495 = _3493.x;\n    bool _3498 = _3495 < _3382.x;\n    bool _3507;\n    if (!_3498)\n    {\n        _3507 = _3495 > _3382.z;\n    }\n    else\n    {\n        _3507 = _3498;\n    }\n    bool _3516;\n    if (!_3507)\n    {\n        _3516 = _3493.y < _3382.y;\n    }\n    else\n    {\n        _3516 = _3507;\n    }\n    bool _3525;\n    if (!_3516)\n    {\n        _3525 = _3493.y > _3382.w;\n    }\n    else\n    {\n        _3525 = _3516;\n    }\n    if (_3525)\n    {\n        return 1.0f;\n    }\n    float _3531 = _3319.x;\n    float _3533;\n    if (_3531 > 0.0f)\n    {\n        _3533 = _3531;\n    }\n    else\n    {\n        _3533 = 1.5f * _3399;\n    }\n    float2 param_9 = _3493;\n    float4 param_10 = _3382;\n    float param_11 = _3475 - (_3533 * (1.0f + (0.5f * _3446)));\n    float param_12 = _3399;\n    float param_13 = 1.0f;\n    float param_14 = _3387.z * 0.25f;\n    float param_15 = (_3399 * min(_3446, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _3478, _3387.z);\n    int param_17 = int(_3314.z + 0.5f);\n    float param_18 = _3314.w;\n    float _3584 = fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n    return lerp(1.0f, _3584, fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _4475 = _752_fa_ct_b.w > 0.5f;\n    bool _4481;\n    if (_4475)\n    {\n        _4481 = _752_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4481 = _4475;\n    }\n    bool _4487;\n    if (_4481)\n    {\n        _4487 = _2451_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _4487 = _4481;\n    }\n    if (_4487)\n    {\n        int param = (int(_2451_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _4499 = fa_light_texel(param);\n        float _4500 = _4499.z;\n        if (_4500 > 0.5f)\n        {\n            traced = true;\n            float _4513 = dot(_752_fa_ct_fwd.xyz, world) + _752_fa_ct_fwd.w;\n            float _4519 = ((0.00200000009499490261077880859375f * _4513) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _4525 = float4(world, 1.0f);\n            float _4530 = dot(_752_fa_ct_vpw, _4525);\n            if (_4530 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _4547 = float2(dot(_752_fa_ct_vpx, _4525), dot(_752_fa_ct_vpy, _4525)) / _4530.xx;\n                float _4552 = (_4547.x * 0.5f) + 0.5f;\n                float _4556;\n                if (_752_fa_ct_a.y > 0.5f)\n                {\n                    _4556 = (_4547.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _4556 = 0.5f - (_4547.y * 0.5f);\n                }\n                bool _4572 = _4552 >= 0.0f;\n                bool _4578;\n                if (_4572)\n                {\n                    _4578 = _4552 < 1.0f;\n                }\n                else\n                {\n                    _4578 = _4572;\n                }\n                bool _4584;\n                if (_4578)\n                {\n                    _4584 = _4556 >= 0.0f;\n                }\n                else\n                {\n                    _4584 = _4578;\n                }\n                bool _4590;\n                if (_4584)\n                {\n                    _4590 = _4556 < 1.0f;\n                }\n                else\n                {\n                    _4590 = _4584;\n                }\n                if (_4590)\n                {\n                    int2 _4597 = int2(_752_fa_ct_a.zw);\n                    int2 _4608 = clamp(int2(float2(_4552, _4556) * _752_fa_ct_a.zw), int2(0, 0), _4597 - int2(1, 1));\n                    float _4612;\n                    if (_4500 < 1.5f)\n                    {\n                        _4612 = 1.0f;\n                    }\n                    else\n                    {\n                        _4612 = (_4500 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _4627 = fa_screen_tex.Load(int3(_4608, 0));\n                    bool _4630 = _4627.w > 0.5f;\n                    bool _4640;\n                    if (_4630)\n                    {\n                        _4640 = abs(_4513 - _4627.x) <= _4519;\n                    }\n                    else\n                    {\n                        _4640 = _4630;\n                    }\n                    if (_4640)\n                    {\n                        best = mod(floor(_4627.z / _4612), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _4608 + int2(-1, -1);\n                        int2 param_2 = _4597;\n                        float param_3 = _4513;\n                        float param_4 = _4519;\n                        float param_5 = _4612;\n                        float param_6 = best;\n                        float _4665 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _4665;\n                        int2 param_7 = _4608 + int2(0, -1);\n                        int2 param_8 = _4597;\n                        float param_9 = _4513;\n                        float param_10 = _4519;\n                        float param_11 = _4612;\n                        float param_12 = _4665;\n                        float _4680 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _4680;\n                        int2 param_13 = _4608 + int2(1, -1);\n                        int2 param_14 = _4597;\n                        float param_15 = _4513;\n                        float param_16 = _4519;\n                        float param_17 = _4612;\n                        float param_18 = _4680;\n                        float _4695 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _4695;\n                        int2 param_19 = _4608 + int2(-1, 0);\n                        int2 param_20 = _4597;\n                        float param_21 = _4513;\n                        float param_22 = _4519;\n                        float param_23 = _4612;\n                        float param_24 = _4695;\n                        float _4710 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _4710;\n                        int2 param_25 = _4608 + int2(1, 0);\n                        int2 param_26 = _4597;\n                        float param_27 = _4513;\n                        float param_28 = _4519;\n                        float param_29 = _4612;\n                        float param_30 = _4710;\n                        float _4725 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _4725;\n                        int2 param_31 = _4608 + int2(-1, 1);\n                        int2 param_32 = _4597;\n                        float param_33 = _4513;\n                        float param_34 = _4519;\n                        float param_35 = _4612;\n                        float param_36 = _4725;\n                        float _4740 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _4740;\n                        int2 param_37 = _4608 + int2(0, 1);\n                        int2 param_38 = _4597;\n                        float param_39 = _4513;\n                        float param_40 = _4519;\n                        float param_41 = _4612;\n                        float param_42 = _4740;\n                        float _4755 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _4755;\n                        int2 param_43 = _4608 + int2(1, 1);\n                        int2 param_44 = _4597;\n                        float param_45 = _4513;\n                        float param_46 = _4519;\n                        float param_47 = _4612;\n                        float param_48 = _4755;\n                        float _4770 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _4770;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _4773 = !traced;\n    bool _4780;\n    if (!_4773)\n    {\n        _4780 = _752_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4780 = _4773;\n    }\n    if (_4780)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _4793 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _4793;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6925 = _752_fa_ct_a.x < 0.5f;\n    bool _6932;\n    if (!_6925)\n    {\n        _6932 = _2451_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6932 = _6925;\n    }\n    if (_6932)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2451_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6945 = fa_light_texel(param);\n    float _6946 = _6945.y;\n    float len = _6946;\n    if (_6946 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _6956 = _752_fa_stereo_px.x > 0.0f;\n    bool _6964;\n    if (_6956)\n    {\n        _6964 = gl_FragCoord.x >= _752_fa_stereo_px.x;\n    }\n    else\n    {\n        _6964 = _6956;\n    }\n    float4 _6965;\n    if (_6964)\n    {\n        _6965 = _752_fa_camera_pos_r;\n    }\n    else\n    {\n        _6965 = _752_fa_camera_pos;\n    }\n    float _6976 = length(world - _6965.xyz);\n    float _6985 = 1.0f - smoothstep(0.5f * _752_fa_ct_b.x, _752_fa_ct_b.x, _6976);\n    if (_6985 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6991 = len;\n    float _6994 = min(_6991, 0.89999997615814208984375f * dist);\n    len = _6994;\n    float _6999 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6976);\n    float _7004 = _6999 + (0.5f * _6994);\n    float3 _7010 = world + (gn * _6999);\n    float _7012 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _7073;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7027 = (float(k) + _7012) * 0.083333335816860198974609375f;\n        float3 _7035 = _7010 + (l * (_7027 * len));\n        float4 _7041 = float4(_7035, 1.0f);\n        float _7046 = dot(_752_fa_ct_vpw, _7041);\n        if (_7046 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _7064 = float2(dot(_752_fa_ct_vpx, _7041), dot(_752_fa_ct_vpy, _7041)) / _7046.xx;\n        float _7068 = _7064.x * 0.5f;\n        float _7069 = _7068 + 0.5f;\n        if (_752_fa_ct_a.y > 0.5f)\n        {\n            _7073 = (_7064.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7073 = 0.5f - (_7064.y * 0.5f);\n        }\n        bool _7089 = _7069 < 0.0f;\n        bool _7096;\n        if (!_7089)\n        {\n            _7096 = _7069 >= 1.0f;\n        }\n        else\n        {\n            _7096 = _7089;\n        }\n        bool _7103;\n        if (!_7096)\n        {\n            _7103 = _7073 < 0.0f;\n        }\n        else\n        {\n            _7103 = _7096;\n        }\n        bool _7110;\n        if (!_7103)\n        {\n            _7110 = _7073 >= 1.0f;\n        }\n        else\n        {\n            _7110 = _7103;\n        }\n        if (_7110)\n        {\n            break;\n        }\n        float4 _7134 = fa_screen_tex.Load(int3(clamp(int2(float2(_7069, _7073) * _752_fa_ct_a.zw), int2(0, 0), int2(_752_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_7134.w < 0.5f)\n        {\n            continue;\n        }\n        float _7152 = (dot(_752_fa_ct_fwd.xyz, _7035) + _752_fa_ct_fwd.w) - _7134.x;\n        if ((_7152 > _6999) && (_7152 < _7004))\n        {\n            occ = max(occ, (1.0f - (_7027 * _7027)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_7069, 0.5f - _7068), min(_7073, 1.0f - _7073))));\n        }\n    }\n    return 1.0f - (occ * _6985);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _7811 = fa_baked_keep(param);\n    if (_7811 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _12276 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _12276;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7837 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _12278 = _7837.color;\n    float _12279 = _7837.attenuation;\n    float _12280 = _7837.shadow;\n    bool _7840 = _7837.type == 0;\n    if (_7840 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7837.direction;\n        float _7851 = fa_shadow_factor(param_5, param_6);\n        _12280 = _7851;\n        _12278 *= _7851;\n    }\n    else\n    {\n        bool _7862 = _7837.type != 0;\n        bool _7868;\n        if (_7862)\n        {\n            _7868 = _12279 > 0.0f;\n        }\n        else\n        {\n            _7868 = _7862;\n        }\n        if (_7868)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7837.direction;\n            float _7887 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12280 = _7887;\n            _12278 *= _7887;\n        }\n    }\n    bool _7897 = _752_fa_ct_a.x > 0.5f;\n    bool _7903;\n    if (_7897)\n    {\n        _7903 = _12279 > 0.0f;\n    }\n    else\n    {\n        _7903 = _7897;\n    }\n    if (_7903)\n    {\n        float _7910;\n        if (_7840)\n        {\n            _7910 = 1000000000.0f;\n        }\n        else\n        {\n            _7910 = _7837._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7837.direction;\n        float param_18 = _7910;\n        float _7928 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12280 *= _7928;\n        _12278 *= _7928;\n    }\n    float _7941 = _12279;\n    float _7942 = _7941 * _7811;\n    _12279 = _7942;\n    float3 _7946 = _12278;\n    float3 _7947 = _7946 * _7811;\n    _12278 = _7947;\n    LightSample _12295 = { _7837.direction, _7947, _7942, _12280, _7837._distance, _7837.type };\n    return _12295;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _8018 = v - (n * dot(v, n));\n    float3 t = _8018;\n    float _8022 = dot(_8018, _8018);\n    float l2 = _8022;\n    if (_8022 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _8032;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _8032 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _8032 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _8032;\n        l2 = dot(_8032, _8032);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _8419;\n    if ((j == 0) || (j == 7))\n    {\n        _8419 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _8429;\n        if ((j == 3) || (j == 4))\n        {\n            _8429 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _8429 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _8419 = _8429;\n    }\n    float _8450;\n    if ((j == 1) || (j == 2))\n    {\n        _8450 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _8459;\n        if ((j == 5) || (j == 6))\n        {\n            _8459 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _8459 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _8450 = _8459;\n    }\n    return (pc + (ex * _8419)) + (ey * _8450);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _8067 = dot(a, a);\n    float _8071 = dot(b, b);\n    if ((_8067 < 1.0000000195414813782625560981111e-24f) || (_8071 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8085 = a * rsqrt(_8067);\n    float3 _8090 = b * rsqrt(_8071);\n    float _8094 = dot(_8085, _8090);\n    float _8097 = abs(_8094);\n    float g = (((((((((((0.0416471660137176513671875f * _8097) - 0.1924748718738555908203125f) * _8097) + 0.4179156124591827392578125f) * _8097) - 0.616057217121124267578125f) * _8097) + 0.777722418308258056640625f) * _8097) - 0.999542415142059326171875f) * _8097) + 1.570791721343994140625f;\n    if (_8094 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_8094 * _8094), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_8085, _8090) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _8154 = a.z > 0.0f;\n    bool _8158 = b.z > 0.0f;\n    if (_8154 && _8158)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8154 != _8158)\n        {\n            float3 _8193 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8193.z = 0.0f;\n            if (_8154)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _8193;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8193;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _8193;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8193;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _8242 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _8268 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _8294 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _8320 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _8242;\n    float3 param_1 = _8268;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _8268;\n    float3 param_7 = _8294;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _8294;\n    float3 param_13 = _8320;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _8320;\n    float3 param_19 = _8242;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _8488 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _8506;\n    for (int k = 0; k < (2 * _8488); k++)\n    {\n        bool _8503 = k >= _8488;\n        if (_8503)\n        {\n            _8506 = k - _8488;\n        }\n        else\n        {\n            _8506 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_8488 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _8552 = 2 * _8506;\n            int param_4 = _8552 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _8552 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _8552 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _8589 = _8503.xxxx;\n        float4 param_16 = float4(_8589.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _8589.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _8589.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _8589.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _8600 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_8503)\n        {\n            float2 _12566 = sum;\n            _12566.y = _12566.y + _8600;\n            sum = _12566;\n        }\n        else\n        {\n            float2 _12569 = sum;\n            _12569.x = _12569.x + _8600;\n            sum = _12569;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _8624 = fa_light_base(param);\n    int param_1 = _8624;\n    int param_2 = _8624 + 1;\n    int param_3 = _8624 + 2;\n    int param_4 = _8624 + 4;\n    float4 _8646 = fa_light_texel(param_4);\n    int param_5 = _8624 + 5;\n    float4 _8651 = fa_light_texel(param_5);\n    int param_6 = _8624 + 6;\n    float4 _8656 = fa_light_texel(param_6);\n    float _8657 = _8656.w;\n    float3 _8662 = fa_light_texel(param_1).xyz - world_pos;\n    bool _8664 = _8657 < 1.5f;\n    bool _8671;\n    if (_8664)\n    {\n        _8671 = dot(normalize(fa_light_texel(param_3).xyz), _8662) >= 0.0f;\n    }\n    else\n    {\n        _8671 = _8664;\n    }\n    if (_8671)\n    {\n        return 0.0f.xxx;\n    }\n    bool _8680 = (_8657 > 0.5f) && _8664;\n    float _8684 = _8680 ? 1.0539000034332275390625f : 1.0f;\n    float3 _8687 = _8646.xyz;\n    float _8689 = _8646.w;\n    float3 _8695 = _8651.xyz;\n    float _8697 = _8651.w;\n    float3 up = _8695 * (_8697 * _8684);\n    float _8703;\n    if (_8680)\n    {\n        _8703 = (3.1415927410125732421875f * _8689) * _8689;\n    }\n    else\n    {\n        _8703 = (4.0f * _8689) * _8697;\n    }\n    if (_8657 > 1.5f)\n    {\n        float3 _8729 = cross(_8687, -_8662);\n        float3 perp = _8729;\n        float _8733 = dot(_8729, _8729);\n        float3 _8736;\n        if (_8733 > 1.0000000133514319600180897396058e-10f)\n        {\n            _8736 = perp * rsqrt(_8733);\n        }\n        else\n        {\n            _8736 = _8695;\n        }\n        perp = _8736;\n        up = _8736 * _8697;\n    }\n    float _8757 = max(_8703, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _8767 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _8767;\n    float3 param_10 = n;\n    float3 param_11 = _8662;\n    float3 param_12 = _8767;\n    float3 param_13 = n;\n    float3 param_14 = _8687 * (_8689 * _8684);\n    float3 param_15 = _8767;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _8798 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _8798;\n    float2 param_21 = _8798 + float2(64.0f, 0.0f);\n    float4 _8808 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _8657;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _8820 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8820.x) + (((f0 * _8808.x) + ((f90.xxx - f0) * _8808.y)) * _8820.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_8662, _8662)) + _8757) / _8757) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _6536 = 1.0f / alpha;\n    return ((2.0f + _6536) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _6536)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _6571 = max(dot(L.nc, l), 0.0f);\n    float _6577 = max(dot(L.nc, h), 0.0f);\n    float _6586 = ((_6577 * _6577) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _6586) * _6586)) * (0.5f / max(lerp((2.0f * _6571) * L.coat_ndv, _6571 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _6571)) * _6571;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _8857;\n    if (L.sheen_on)\n    {\n        _8857 = L.sheen_scale;\n    }\n    else\n    {\n        _8857 = 1.0f;\n    }\n    float3 result = base * (L.keep * _8857);\n    float3 _8870 = normalize(l + v);\n    int param = li;\n    float3 _8881 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8890 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8870), 0.0f);\n        float param_3 = _8890;\n        float param_4 = ndv;\n        result += ((L.sheen * _8881) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _8890)) * _8890) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _8870;\n        float param_8 = max(dot(v, _8870), 0.0f);\n        result += (_8881 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _6439 = tdh / at;\n    float _6443 = bdh / ab;\n    float _6455 = ((_6439 * _6439) + (_6443 * _6443)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _6455) * _6455);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _6639 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _6643 = max(_6639 * 0.25f, 1.0f);\n    float _6665 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _6669 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _6665) * pow(sqrt(max(1.0f - (_6665 * _6665), 0.0f)), _6639)) * (_6639 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _6669) * pow(sqrt(max(1.0f - (_6669 * _6669), 0.0f)), _6643)) * (_6643 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _6716 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _6729 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6795 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _6795) * _6795);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_6729 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _6716);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _6729;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_6729 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _6716, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _6716));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _5703 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _5706 = _5703.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_5706 * _5706, exp2((-9.27999973297119140625f) * ndv)) * _5706) + _5703.y)) + _5703.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5138 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5145 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5152 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5158 = dot(bx.xyz, d);\n    float _5162 = dot(by.xyz, d);\n    float _5166 = dot(bz.xyz, d);\n    float _5172;\n    if (_5158 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5172 = (1.0f - _5138) / _5158;\n    }\n    else\n    {\n        float _5186;\n        if (_5158 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5186 = ((-1.0f) - _5138) / _5158;\n        }\n        else\n        {\n            _5186 = 1000000015047466219876688855040.0f;\n        }\n        _5172 = _5186;\n    }\n    float tx = _5172;\n    float _5203;\n    if (_5162 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5203 = (1.0f - _5145) / _5162;\n    }\n    else\n    {\n        float _5216;\n        if (_5162 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5216 = ((-1.0f) - _5145) / _5162;\n        }\n        else\n        {\n            _5216 = 1000000015047466219876688855040.0f;\n        }\n        _5203 = _5216;\n    }\n    float ty = _5203;\n    float _5232;\n    if (_5166 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5232 = (1.0f - _5152) / _5166;\n    }\n    else\n    {\n        float _5245;\n        if (_5166 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5245 = ((-1.0f) - _5152) / _5166;\n        }\n        else\n        {\n            _5245 = 1000000015047466219876688855040.0f;\n        }\n        _5232 = _5245;\n    }\n    float _5257 = tx;\n    float _5260 = (_5257 > 0.0f) ? _5257 : 1000000015047466219876688855040.0f;\n    tx = _5260;\n    float _5261 = ty;\n    float _5264 = (_5261 > 0.0f) ? _5261 : 1000000015047466219876688855040.0f;\n    ty = _5264;\n    float _5274 = min(_5260, min(_5264, (_5232 > 0.0f) ? _5232 : 1000000015047466219876688855040.0f));\n    if (_5274 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _5290 = (fa_world_pos + (d * _5274)) - posw.xyz;\n    float3 _5295;\n    if (dot(_5290, _5290) > 1.0000000133514319600180897396058e-10f)\n    {\n        _5295 = normalize(_5290);\n    }\n    else\n    {\n        _5295 = d;\n    }\n    return _5295;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _4971;\n    if (lv == 0)\n    {\n        _4971 = 0.0f;\n    }\n    else\n    {\n        _4971 = res + 2.0f;\n    }\n    float _4981;\n    if (lv == 0)\n    {\n        _4981 = 0.0f;\n    }\n    else\n    {\n        _4981 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_4971, _4981)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5027;\n    if (res > 64.5f)\n    {\n        _5027 = 5.0f;\n    }\n    else\n    {\n        _5027 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5042 = clamp(rough, 0.0f, 1.0f) * (_5027 - 1.0f);\n    int _5049 = int(min(floor(_5042), _5027 - 2.0f));\n    float _5054 = _5042 - float(_5049);\n    float3 param = d;\n    float2 _5058 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5049;\n    float2 param_4 = _5058;\n    float3 _5068 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5054 < 0.00200000009499490261077880859375f)\n    {\n        return _5068;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5049 + 1;\n    float2 param_8 = _5058;\n    return lerp(_5068, fa_probe_level(param_5, param_6, param_7, param_8), _5054.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _5321 = (1.0f - _752_fa_rpa_tile.w) - _752_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _5325 = _5321 > 0.0005000000237487256526947021484375f;\n    bool _5331;\n    if (_5325)\n    {\n        _5331 = _752_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _5331 = _5325;\n    }\n    if (_5331)\n    {\n        float _5337 = rough * rough;\n        float _5366 = 0.60000002384185791015625f * _5337;\n        outc = lerp(lerp(_752_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_752_fa_env_horizon.xyz, _752_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _5337)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _5366, 0.0500000007450580596923828125f + _5366, d.y).xxx), ((_752_fa_env_sky.xyz + _752_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_5337 * 0.60000002384185791015625f).xxx) * _5321;\n    }\n    float4 _5430;\n    float4 _5451;\n    float4 _5465;\n    float4 _5479;\n    float4 _5493;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _752_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _5321;\n        bool _5420;\n        if (_5325)\n        {\n            _5420 = _752_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _5420 = _5325;\n        }\n        bool run = _5420;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5430 = _752_fa_rpa_tile;\n            }\n            else\n            {\n                _5430 = _752_fa_rpb_tile;\n            }\n            origin = _5430.xy;\n            res = _5430.z;\n            wgt = _5430.w;\n            run = _5430.w > 0.0f;\n            if (t == 1)\n            {\n                _5451 = _752_fa_rpa_pos;\n            }\n            else\n            {\n                _5451 = _752_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _5465 = _752_fa_rpa_bx;\n            }\n            else\n            {\n                _5465 = _752_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _5479 = _752_fa_rpa_by;\n            }\n            else\n            {\n                _5479 = _752_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _5493 = _752_fa_rpa_bz;\n            }\n            else\n            {\n                _5493 = _752_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _5451;\n                float4 param_2 = _5465;\n                float4 param_3 = _5479;\n                float4 param_4 = _5493;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _6259 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6259, _6259) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_6259), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _6287;\n            if (L.aniso >= 0.0f)\n            {\n                _6287 = L.b;\n            }\n            else\n            {\n                _6287 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_6287, v), _6287), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6318 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _6318.x) + (L.f90.xxx * _6318.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _6388 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _6388.x) + _6388.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_752_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_752_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _7255 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _7259 = fa_xm_origin(param_1);\n    float2 _7265 = (uv * _7255) - 0.5f.xx;\n    float2 _7268 = frac(_7265);\n    float2 _7271 = floor(_7265);\n    float2 param_2 = _7255;\n    float2 param_3 = _7259;\n    float2 param_4 = _7271;\n    float2 param_5 = _7255;\n    float2 param_6 = _7259;\n    float2 param_7 = _7271 + float2(1.0f, 0.0f);\n    float2 param_8 = _7255;\n    float2 param_9 = _7259;\n    float2 param_10 = _7271 + float2(0.0f, 1.0f);\n    float2 param_11 = _7255;\n    float2 param_12 = _7259;\n    float2 param_13 = _7271 + 1.0f.xx;\n    float3 _7313 = _7268.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _7313), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _7313), _7268.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _7332 = max(_752_fa_tr_b.w - 1.0f, 0.0f);\n    float _7336 = clamp(lod, 0.0f, _7332);\n    int _7340 = int(floor(_7336));\n    int param = _7340;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _7350 = float(_7340);\n    float _7351 = _7336 - _7350;\n    bool _7353 = _7351 > 0.001000000047497451305389404296875f;\n    bool _7360;\n    if (_7353)\n    {\n        _7360 = _7350 < _7332;\n    }\n    else\n    {\n        _7360 = _7353;\n    }\n    if (_7360)\n    {\n        int param_2 = _7340 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _7351.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7386 = fa_env_brdf(param, param_1);\n    float3 _7410 = ((1.0f.xxx - clamp((f0 * _7386.x) + (f90.xxx * _7386.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _7410;\n    float _7416 = max(s.thickness, 0.0f);\n    bool _7421 = _7416 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _7421)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _7416);\n    }\n    bool _7446 = _752_fa_tr_a.w > 1.5f;\n    bool _7452;\n    if (_7446)\n    {\n        _7452 = _752_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _7452 = _7446;\n    }\n    bool _7459;\n    if (!_7452)\n    {\n        _7459 = _752_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _7459 = _7452;\n    }\n    if (_7459)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _7474 = float4(fa_world_pos, 1.0f);\n    float _7479 = dot(_752_fa_ct_vpw, _7474);\n    float2 uv0 = 0.5f.xx;\n    if (_7479 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _7497 = float2(dot(_752_fa_ct_vpx, _7474), dot(_752_fa_ct_vpy, _7474)) / _7479.xx;\n        float _7505;\n        if (_752_fa_ct_a.y > 0.5f)\n        {\n            _7505 = (_7497.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7505 = 0.5f - (_7497.y * 0.5f);\n        }\n        uv0 = float2((_7497.x * 0.5f) + 0.5f, _7505);\n    }\n    if (_752_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _7526 = fa_xm_size(param_2);\n        float2 _7534 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _7526);\n        if (fa_screen_tex.Load(int3(int2(_7534), 0)).w > 0.5f)\n        {\n            int _7554 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _7577 = abs(dx) > _7554;\n                    bool _7585;\n                    if (!_7577)\n                    {\n                        _7585 = abs(dy) > _7554;\n                    }\n                    else\n                    {\n                        _7585 = _7577;\n                    }\n                    if (_7585)\n                    {\n                        continue;\n                    }\n                    float4 _7606 = fa_screen_tex.Load(int3(int2(clamp(_7534 + float2(float(dx), float(dy)), 0.0f.xx, _7526 - 1.0f.xx)), 0));\n                    if (_7606.w > 0.5f)\n                    {\n                        acc += _7606.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _7410 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_7421)\n    {\n        float4 _7654 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _7416), 1.0f);\n        float _7659 = dot(_752_fa_ct_vpw, _7654);\n        uv = 0.5f.xx;\n        if (_7659 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _7676 = float2(dot(_752_fa_ct_vpx, _7654), dot(_752_fa_ct_vpy, _7654)) / _7659.xx;\n            float _7684;\n            if (_752_fa_ct_a.y > 0.5f)\n            {\n                _7684 = (_7676.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _7684 = 0.5f - (_7676.y * 0.5f);\n            }\n            uv = float2((_7676.x * 0.5f) + 0.5f, _7684);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_752_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2451_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if (_2451_fa_shadow_lcfg.y > 0.5f)\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4121 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4124;\n            if (_4121 == 0)\n            {\n                _4124 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4132;\n                if (_4121 == 1)\n                {\n                    _4132 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4140;\n                    if (_4121 == 2)\n                    {\n                        _4140 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4148;\n                        if (_4121 == 3)\n                        {\n                            _4148 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4158 = (_4121 == 4).xxx;\n                            _4148 = float3(_4158.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4158.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4158.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4140 = _4148;\n                    }\n                    _4132 = _4140;\n                }\n                _4124 = _4132;\n            }\n            paint = lerp(_4124, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4180 = int(_2451_fa_shadow_cfg.x + 0.5f);\n    float _4190 = dot(world - _2451_fa_shadow_eye.xyz, _2451_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4193 = _4180 > 0;\n    bool _4202;\n    if (_4193)\n    {\n        int param = _4180 - 1;\n        _4202 = _4190 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4202 = _4193;\n    }\n    if (_4202)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4206 = _4180 > 1;\n        bool _4213;\n        if (_4206)\n        {\n            _4213 = _4190 > _2451_fa_shadow_split.x;\n        }\n        else\n        {\n            _4213 = _4206;\n        }\n        if (_4213)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4217 = _4180 > 2;\n        bool _4224;\n        if (_4217)\n        {\n            _4224 = _4190 > _2451_fa_shadow_split.y;\n        }\n        else\n        {\n            _4224 = _4217;\n        }\n        if (_4224)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4228 = _4180 > 3;\n        bool _4235;\n        if (_4228)\n        {\n            _4235 = _4190 > _2451_fa_shadow_split.z;\n        }\n        else\n        {\n            _4235 = _4228;\n        }\n        if (_4235)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _9028 = int2(frag) & int2(3, 3);\n    int _9031 = _9028.x;\n    int _9034 = _9028.y;\n    int _9035 = _9034 & 1;\n    int _9048 = _9034 >> 1;\n    return (float((4 * ((2 * ((_9031 & 1) ^ _9035)) + _9035)) + ((2 * ((_9031 >> 1) ^ _9048)) + _9048)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _9071 = _752_fa_retro.z > 0.5f;\n    if (_9071)\n    {\n        float3 param = c;\n        float3 _9076 = fa_linear_to_srgb(param);\n        c = _9076;\n    }\n    float _9081 = exp2(_752_fa_retro.x) - 1.0f;\n    float _9086;\n    if (_752_fa_retro.y > 0.5f)\n    {\n        float _9096;\n        if (gl_FragCoord.x >= _752_fa_stereo_px.x)\n        {\n            _9096 = _752_fa_stereo_px.x;\n        }\n        else\n        {\n            _9096 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_9096, 0.0f);\n        _9086 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9086 = 0.5f;\n    }\n    c = floor((c * _9081) + _9086.xxx) / _9081.xxx;\n    if (_9071)\n    {\n        float3 param_2 = c;\n        float3 _9126 = fa_srgb_to_linear(param_2);\n        c = _9126;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _11799 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11799 = -_11799;\n    }\n    float2 param = fa_uv;\n    float2 _10941 = fa_retro_uv(param);\n    bool _10948 = _752_fa_stereo_px.x > 0.0f;\n    bool _10956;\n    if (_10948)\n    {\n        _10956 = gl_FragCoord.x >= _752_fa_stereo_px.x;\n    }\n    else\n    {\n        _10956 = _10948;\n    }\n    float4 _10957;\n    if (_10956)\n    {\n        _10957 = _752_fa_camera_pos_r;\n    }\n    else\n    {\n        _10957 = _752_fa_camera_pos;\n    }\n    float3 _10969 = normalize(_10957.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _11812 = { fa_world_pos, _11799, fa_world_tangent, _10941, fa_vertex_color, _10969, gl_FrontFacing };\n    SurfaceInput param_2 = _11812;\n    Surface _10977 = fa_standard_surface(param_2);\n    float3 _11830 = _10977.albedo;\n    float _11831 = _10977.alpha;\n    float3 _11832 = _10977.normal;\n    float _11833 = _10977.metallic;\n    float _11834 = _10977.roughness;\n    float _11835 = _10977.occlusion;\n    float3 _11836 = _10977.emission;\n    float _11837 = _10977.clearcoat;\n    float _11838 = _10977.clearcoat_roughness;\n    float3 _11839 = _10977.sheen_color;\n    float _11840 = _10977.sheen_roughness;\n    float _11841 = _10977.anisotropy;\n    float _11842 = _10977.anisotropy_rotation;\n    float _11843 = _10977.specular;\n    float _11844 = _10977.ior;\n    float3 _11845 = _10977.specular_color;\n    float _11846 = _10977.transmission;\n    float _11847 = _10977.thickness;\n    float3 _11848 = _10977.attenuation_color;\n    float _11849 = _10977.attenuation_distance;\n    float _11850 = _10977.hair;\n    float _11851 = _10977.hair_shift;\n    float _11852 = _10977.hair_secondary_shift;\n    float3 _11853 = _10977.hair_secondary_color;\n    float _11854 = _10977.hair_wrap;\n    float2 _11855 = _10977.hair_flow;\n    SurfaceInput _11820 = { fa_world_pos, _11799, fa_world_tangent, _10941, fa_vertex_color, _10969, gl_FrontFacing };\n    SurfaceInput param_3 = _11820;\n    Surface param_4 = _10977;\n    surface(param_3, param_4);\n    _11830 = param_4.albedo;\n    _11831 = param_4.alpha;\n    _11832 = param_4.normal;\n    _11833 = param_4.metallic;\n    _11834 = param_4.roughness;\n    _11835 = param_4.occlusion;\n    _11836 = param_4.emission;\n    _11837 = param_4.clearcoat;\n    _11838 = param_4.clearcoat_roughness;\n    _11839 = param_4.sheen_color;\n    _11840 = param_4.sheen_roughness;\n    _11841 = param_4.anisotropy;\n    _11842 = param_4.anisotropy_rotation;\n    _11843 = param_4.specular;\n    _11844 = param_4.ior;\n    _11845 = param_4.specular_color;\n    _11846 = param_4.transmission;\n    _11847 = param_4.thickness;\n    _11848 = param_4.attenuation_color;\n    _11849 = param_4.attenuation_distance;\n    _11850 = param_4.hair;\n    _11851 = param_4.hair_shift;\n    _11852 = param_4.hair_secondary_shift;\n    _11853 = param_4.hair_secondary_color;\n    _11854 = param_4.hair_wrap;\n    _11855 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _11799;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11830 = param_7;\n    _11832 = param_8;\n    if (_752_fa_emissive.w < 0.5f)\n    {\n        Surface _11961 = { _11830, _11831, _11832, _11833, _11834, _11835, _11836, _11837, _11838, _11839, _11840, _11841, _11842, _11843, _11844, _11845, _11846, _11847, _11848, _11849, _11850, _11851, _11852, _11853, _11854, _11855 };\n        Surface param_9 = _11961;\n        float3 param_10 = _11799;\n        fa_apply_weather(param_9, param_10);\n        _11830 = param_9.albedo;\n        _11831 = param_9.alpha;\n        _11832 = param_9.normal;\n        _11833 = param_9.metallic;\n        _11834 = param_9.roughness;\n        _11835 = param_9.occlusion;\n        _11836 = param_9.emission;\n        _11837 = param_9.clearcoat;\n        _11838 = param_9.clearcoat_roughness;\n        _11839 = param_9.sheen_color;\n        _11840 = param_9.sheen_roughness;\n        _11841 = param_9.anisotropy;\n        _11842 = param_9.anisotropy_rotation;\n        _11843 = param_9.specular;\n        _11844 = param_9.ior;\n        _11845 = param_9.specular_color;\n        _11846 = param_9.transmission;\n        _11847 = param_9.thickness;\n        _11848 = param_9.attenuation_color;\n        _11849 = param_9.attenuation_distance;\n        _11850 = param_9.hair;\n        _11851 = param_9.hair_shift;\n        _11852 = param_9.hair_secondary_shift;\n        _11853 = param_9.hair_secondary_color;\n        _11854 = param_9.hair_wrap;\n        _11855 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_752_fa_emissive.w > 0.5f)\n    {\n        result = _11830;\n    }\n    else\n    {\n        float3 _11029 = normalize(_11832);\n        float _11036 = clamp(_11833, 0.0f, 1.0f);\n        float _11040 = clamp(_11834, 0.0500000007450580596923828125f, 1.0f);\n        float _11044 = _11040 * _11040;\n        float _11048 = _11044 * _11044;\n        float _11053 = max(dot(_11029, _10969), 9.9999997473787516355514526367188e-05f);\n        float _11059 = 1.0f - _11036;\n        float _11060 = clamp(_11846, 0.0f, 1.0f) * _11059;\n        float3 _11069 = (_11830 * _11059) * (1.0f - _11060);\n        float3 _11076 = lerp(0.039999999105930328369140625f.xxx, _11830, _11036.xxx);\n        float3 f0 = _11076;\n        SurfaceInput _11828 = { fa_world_pos, _11799, fa_world_tangent, _10941, fa_vertex_color, _10969, gl_FrontFacing };\n        SurfaceInput param_11 = _11828;\n        Surface _12014 = { _11830, _11831, _11832, _11833, _11834, _11835, _11836, _11837, _11838, _11839, _11840, _11841, _11842, _11843, _11844, _11845, _11846, _11847, _11848, _11849, _11850, _11851, _11852, _11853, _11854, _11855 };\n        Surface param_12 = _12014;\n        float3 param_13 = _11029;\n        float3 param_14 = _10969;\n        float param_15 = _11036;\n        float param_16 = _11040;\n        float3 param_17 = _11076;\n        FaLayers _11092 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _11029;\n        float3 lit = (fa_indirect_diffuse(param_18) * _11069) * _11835;\n        if (_11092.on)\n        {\n            lit *= _11092.base_scale;\n        }\n        int _11114 = fa_cl_ndir + fa_cl_local;\n        float _11202;\n        for (int ln = 0; ln < _11114; ln++)\n        {\n            int param_19 = ln;\n            int _11127 = fa_cl_light(param_19);\n            int param_20 = _11127;\n            if (fa_baked_keep(param_20) <= 0.0f)\n            {\n                continue;\n            }\n            float3 sgn = _11799;\n            bool _11140 = _752_fa_leaf_a.x > 0.0f;\n            bool _11147;\n            if (_11140)\n            {\n                int param_21 = _11127;\n                _11147 = fa_light_type(param_21) < 2.5f;\n            }\n            else\n            {\n                _11147 = _11140;\n            }\n            if (_11147)\n            {\n                int param_22 = _11127;\n                float3 param_23 = fa_world_pos;\n                float3 param_24 = _11799;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24);\n            }\n            int param_25 = _11127;\n            float3 param_26 = fa_world_pos;\n            float3 param_27 = sgn;\n            LightSample _11166 = fa_light_shadowed(param_25, param_26, param_27);\n            float _11173 = dot(_11029, _11166.direction);\n            float _11174 = max(_11173, 0.0f);\n            float _11180 = _11166.attenuation * _11166.shadow;\n            float3 _11185 = normalize(_11166.direction + _10969);\n            float _11190 = max(dot(_11029, _11185), 0.0f);\n            float _11195 = max(dot(_10969, _11185), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_11092.on)\n                {\n                    _11202 = _11092.f90;\n                }\n                else\n                {\n                    _11202 = 1.0f;\n                }\n                int param_28 = _11127;\n                float3 param_29 = fa_world_pos;\n                float3 param_30 = _11029;\n                float3 param_31 = _10969;\n                float3 param_32 = _11069;\n                float3 param_33 = f0;\n                float param_34 = _11202;\n                float param_35 = _11040;\n                float param_36 = _11053;\n                float param_37 = _11180;\n                float3 area = fa_area_shade(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37);\n                if (_11092.on)\n                {\n                    FaLayers param_38 = _11092;\n                    float3 param_39 = area;\n                    int param_40 = _11127;\n                    float3 param_41 = _11029;\n                    float3 param_42 = _10969;\n                    float3 param_43 = _11166.direction;\n                    float param_44 = _11053;\n                    float param_45 = _11180;\n                    area = fa_area_layers(param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_11092.on)\n                {\n                    FaLayers param_46 = _11092;\n                    float3 param_47 = _11069;\n                    float3 param_48 = f0;\n                    float3 param_49 = _11029;\n                    float3 param_50 = _10969;\n                    float3 param_51 = _11166.direction;\n                    float3 param_52 = _11185;\n                    float param_53 = _11174;\n                    float param_54 = _11053;\n                    float param_55 = _11190;\n                    float param_56 = _11195;\n                    float param_57 = _11044;\n                    float param_58 = _11048;\n                    int param_59 = _11127;\n                    lit += (fa_layers_light(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58) * ((fa_light_rgb(param_59) * fa_light_tint) * _11180));\n                }\n                else\n                {\n                    float _11304 = ((_11190 * _11190) * (_11048 - 1.0f)) + 1.0f;\n                    int param_60 = _11127;\n                    lit += (((_11069 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _11195, 5.0f))) * (((_11048 / ((3.1415927410125732421875f * _11304) * _11304)) * (0.5f / max(lerp((2.0f * _11174) * _11053, _11174 + _11053, _11044), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _11174))) * (fa_light_rgb(param_60) * fa_light_tint)) * (_11174 * _11180));\n                }\n            }\n            if (_11140 && (!fa_light_is_area))\n            {\n                float _11372 = clamp(-_11173, 0.0f, 1.0f);\n                if (_11372 > 0.0f)\n                {\n                    int param_61 = _11127;\n                    lit += (((_11069 * _752_fa_leaf_b.xyz) * (fa_light_rgb(param_61) * fa_light_tint)) * (((_11180 * _11372) * pow(clamp(dot(_10969, -_11166.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _752_fa_leaf_a.y)) * _752_fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_62 = _11092;\n        float3 param_63 = _11029;\n        float3 param_64 = _10969;\n        float3 param_65 = f0;\n        float param_66 = _11040;\n        float param_67 = _11835;\n        lit += fa_layers_ibl(param_62, param_63, param_64, param_65, param_66, param_67);\n        if (_11060 > 0.0f)\n        {\n            float _11433;\n            if (_11092.on)\n            {\n                _11433 = _11092.f90;\n            }\n            else\n            {\n                _11433 = 1.0f;\n            }\n            float _11441;\n            if (_11092.on)\n            {\n                _11441 = _11092.base_scale;\n            }\n            else\n            {\n                _11441 = 1.0f;\n            }\n            Surface _12041 = { _11830, _11831, _11832, _11833, _11834, _11835, _11836, _11837, _11838, _11839, _11840, _11841, _11842, _11843, _11844, _11845, _11846, _11847, _11848, _11849, _11850, _11851, _11852, _11853, _11854, _11855 };\n            Surface param_68 = _12041;\n            float3 param_69 = _11029;\n            float3 param_70 = _10969;\n            float param_71 = _11040;\n            float3 param_72 = f0;\n            float param_73 = _11433;\n            float param_74 = _11441;\n            float param_75 = _11060;\n            float param_76 = fa_tr_blend;\n            float3 _11465 = fa_transmitted(param_68, param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76);\n            fa_tr_blend = param_76;\n            lit += _11465;\n        }\n        result = lit;\n    }\n    float3 _11472 = result;\n    float3 _11473 = _11472 + _11836;\n    result = _11473;\n    float3 param_77 = _11473;\n    float3 param_78 = fa_world_pos;\n    result = fa_shadow_debug(param_77, param_78);\n    bool _11482 = _752_fa_fog.w > 0.0f;\n    bool _11489;\n    if (!_11482)\n    {\n        _11489 = _752_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _11489 = _11482;\n    }\n    if (_11489)\n    {\n        bool _11505;\n        if (_10948)\n        {\n            _11505 = gl_FragCoord.x >= _752_fa_stereo_px.x;\n        }\n        else\n        {\n            _11505 = _10948;\n        }\n        float4 _11506;\n        if (_11505)\n        {\n            _11506 = _752_fa_camera_pos_r;\n        }\n        else\n        {\n            _11506 = _752_fa_camera_pos;\n        }\n        float3 _11516 = fa_world_pos - _11506.xyz;\n        float _11522 = dot(_11516, _752_fa_fog_c.xyz);\n        bool _11526 = _752_fa_fog_c.w > 0.5f;\n        float _11527;\n        if (_11526)\n        {\n            _11527 = _11522;\n        }\n        else\n        {\n            _11527 = length(_11516);\n        }\n        float _11539 = _11527 - _752_fa_fog_b.x;\n        if (_11539 > 0.0f)\n        {\n            float _11548 = _752_fa_fog.w * _11539;\n            float tau = _11548 * _11548;\n            if (_752_fa_fog_b.y > 0.0f)\n            {\n                float _11564;\n                if (_11526)\n                {\n                    _11564 = fa_world_pos.y - (_752_fa_fog_c.y * _11522);\n                }\n                else\n                {\n                    bool _11584;\n                    if (_10948)\n                    {\n                        _11584 = gl_FragCoord.x >= _752_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _11584 = _10948;\n                    }\n                    float4 _11585;\n                    if (_11584)\n                    {\n                        _11585 = _752_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _11585 = _752_fa_camera_pos;\n                    }\n                    _11564 = _11585.y;\n                }\n                float _11604 = lerp(_11564, fa_world_pos.y, clamp(_752_fa_fog_b.x / _11527, 0.0f, 1.0f));\n                float _11608 = fa_world_pos.y - _11604;\n                float _11613 = _11604 - _752_fa_fog_b.z;\n                float _11618 = fa_world_pos.y - _752_fa_fog_b.z;\n                bool _11621 = _11613 <= 0.0f;\n                bool _11622 = !_11621;\n                bool _11628;\n                if (_11622)\n                {\n                    _11628 = _752_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11628 = _11621;\n                }\n                float _11629;\n                if (_11628)\n                {\n                    _11629 = _752_fa_fog_b.y;\n                }\n                else\n                {\n                    _11629 = _752_fa_fog_b.y * exp(-min(_752_fa_fog_b.w * _11613, 80.0f));\n                }\n                bool _11656;\n                if (_11622)\n                {\n                    _11656 = _752_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11656 = _11621;\n                }\n                float _11657;\n                if (_11656)\n                {\n                    _11657 = _752_fa_fog_b.y * _11613;\n                }\n                else\n                {\n                    _11657 = (_752_fa_fog_b.y * (1.0f - exp(-min(_752_fa_fog_b.w * _11613, 80.0f)))) / _752_fa_fog_b.w;\n                }\n                bool _11682 = _11618 <= 0.0f;\n                bool _11689;\n                if (!_11682)\n                {\n                    _11689 = _752_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11689 = _11682;\n                }\n                float _11690;\n                if (_11689)\n                {\n                    _11690 = _752_fa_fog_b.y * _11618;\n                }\n                else\n                {\n                    _11690 = (_752_fa_fog_b.y * (1.0f - exp(-min(_752_fa_fog_b.w * _11618, 80.0f)))) / _752_fa_fog_b.w;\n                }\n                float _11717;\n                if (abs(_11608) < 0.001000000047497451305389404296875f)\n                {\n                    _11717 = _11629;\n                }\n                else\n                {\n                    _11717 = (_11690 - _11657) / _11608;\n                }\n                tau += (_11539 * max(_11717, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_752_fa_retro.w > 0.5f)\n            {\n                f = clamp((_11527 - _752_fa_retro_b.x) / max(_752_fa_retro_b.y - _752_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _752_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _11770 = 1.0f - fa_tr_blend;\n        result /= _11770.xxx;\n        _11831 *= _11770;\n    }\n    if (_752_fa_retro.x > 0.0f)\n    {\n        float3 param_79 = result;\n        float3 _11787 = fa_retro_depth(param_79);\n        result = _11787;\n    }\n    fa_frag_color = float4(result, _11831);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_752",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2451",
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
            "inst_name": "_752",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2451",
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
            "inst_name": "_752",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2451",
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
            "inst_name": "_752",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2451",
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
