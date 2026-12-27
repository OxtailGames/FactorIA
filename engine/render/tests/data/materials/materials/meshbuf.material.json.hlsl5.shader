{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "bcf8e0ca691b9adb0d65e639fa81296d419a30806062d63e3cd6297aebef1f6d",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstatic const float _6558[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _884_fa_camera_pos : packoffset(c0);\n    float4 _884_fa_ambient : packoffset(c1);\n    float4 _884_fa_base_color : packoffset(c2);\n    float4 _884_fa_emissive : packoffset(c3);\n    float4 _884_fa_model_emissive : packoffset(c4);\n    float4 _884_fa_pbr : packoffset(c5);\n    float4 _884_fa_maps : packoffset(c6);\n    float4 _884_fa_fog : packoffset(c7);\n    float4 _884_fa_fog_b : packoffset(c8);\n    float4 _884_fa_fog_c : packoffset(c9);\n    float4 _884_fa_counts : packoffset(c10);\n    float4 _884_fa_env_sky : packoffset(c11);\n    float4 _884_fa_env_horizon : packoffset(c12);\n    float4 _884_fa_time : packoffset(c13);\n    float4 _884_fa_cl_vpx : packoffset(c14);\n    float4 _884_fa_cl_vpy : packoffset(c15);\n    float4 _884_fa_cl_vpw : packoffset(c16);\n    float4 _884_fa_cl_fwd : packoffset(c17);\n    float4 _884_fa_cl_grid : packoffset(c18);\n    float4 _884_fa_cl_info : packoffset(c19);\n    float4 _884_fa_layers_a : packoffset(c20);\n    float4 _884_fa_layers_b : packoffset(c21);\n    float4 _884_fa_layers_c : packoffset(c22);\n    float4 _884_fa_layers_d : packoffset(c23);\n    float4 _884_fa_ct_a : packoffset(c24);\n    float4 _884_fa_ct_b : packoffset(c25);\n    float4 _884_fa_ct_vpx : packoffset(c26);\n    float4 _884_fa_ct_vpy : packoffset(c27);\n    float4 _884_fa_ct_vpw : packoffset(c28);\n    float4 _884_fa_ct_fwd : packoffset(c29);\n    float4 _884_fa_tr_a : packoffset(c30);\n    float4 _884_fa_tr_b : packoffset(c31);\n    float4 _884_fa_probe_sh[9] : packoffset(c32);\n    float4 _884_fa_atlas : packoffset(c41);\n    float4 _884_fa_rpa_tile : packoffset(c42);\n    float4 _884_fa_rpa_pos : packoffset(c43);\n    float4 _884_fa_rpa_bx : packoffset(c44);\n    float4 _884_fa_rpa_by : packoffset(c45);\n    float4 _884_fa_rpa_bz : packoffset(c46);\n    float4 _884_fa_rpb_tile : packoffset(c47);\n    float4 _884_fa_rpb_pos : packoffset(c48);\n    float4 _884_fa_rpb_bx : packoffset(c49);\n    float4 _884_fa_rpb_by : packoffset(c50);\n    float4 _884_fa_rpb_bz : packoffset(c51);\n    float4 _884_fa_gi : packoffset(c52);\n    float4 _884_fa_gi_px : packoffset(c53);\n    float4 _884_fa_retro : packoffset(c54);\n    float4 _884_fa_retro_b : packoffset(c55);\n    float4 _884_fa_layers_e : packoffset(c56);\n    float4 _884_fa_layers_f : packoffset(c57);\n    float4 _884_fa_leaf_a : packoffset(c58);\n    float4 _884_fa_leaf_b : packoffset(c59);\n    float4 _884_fa_weather : packoffset(c60);\n    float4 _884_fa_weather2 : packoffset(c61);\n    float4 _884_fa_weather3 : packoffset(c62);\n    float4 _884_fa_weather4 : packoffset(c63);\n    float4 _884_fa_camera_pos_r : packoffset(c64);\n    float4 _884_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2581_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2581_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2581_fa_shadow_info[4] : packoffset(c20);\n    float4 _2581_fa_shadow_split : packoffset(c24);\n    float4 _2581_fa_shadow_cfg : packoffset(c25);\n    float4 _2581_fa_shadow_bias : packoffset(c26);\n    float4 _2581_fa_shadow_eye : packoffset(c27);\n    float4 _2581_fa_shadow_fwd : packoffset(c28);\n    float4 _2581_fa_shadow_lcfg : packoffset(c29);\n    float4 _2581_fa_vsm_win[12] : packoffset(c30);\n    float4 _2581_fa_vsm_ax : packoffset(c42);\n    float4 _2581_fa_vsm_ay : packoffset(c43);\n    float4 _2581_fa_vsm_az : packoffset(c44);\n    float4 _2581_fa_vsm_sel : packoffset(c45);\n    float4 _2581_fa_vsm_atlas : packoffset(c46);\n};\n\nByteAddressBuffer points : register(t7);\nTexture2D<float4> fa_light_tex : register(t8);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t9);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t11);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t12);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t10);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _9799;\n    if (_884_fa_retro_b.z > 0.5f)\n    {\n        _9799 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9799 = uv;\n    }\n    return _9799;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1843 = _884_fa_cl_info.x < 0.0f;\n    bool _1850;\n    if (!_1843)\n    {\n        _1850 = _884_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1850 = _1843;\n    }\n    bool _1858;\n    if (!_1850)\n    {\n        _1858 = _884_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1858 = _1850;\n    }\n    bool _1865;\n    if (!_1858)\n    {\n        _1865 = _884_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1865 = _1858;\n    }\n    bool _1872;\n    if (!_1865)\n    {\n        _1872 = _884_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1872 = _1865;\n    }\n    if (_1872)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1882 = float4(world_pos, 1.0f);\n    float _1888 = dot(_884_fa_cl_vpw, _1882);\n    if (!(_1888 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1910 = float2(dot(_884_fa_cl_vpx, _1882), dot(_884_fa_cl_vpy, _1882)) / _1888.xx;\n    int _1914 = int(_884_fa_cl_grid.x);\n    int _1918 = int(_884_fa_cl_grid.y);\n    int param = (int(_884_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_884_fa_cl_fwd.xyz, world_pos) + _884_fa_cl_fwd.w, _884_fa_cl_grid.w) / _884_fa_cl_grid.w) * _884_fa_cl_grid.z)), 0, int(_884_fa_cl_info.y) - 1) * _1918) + clamp(int(floor(((_1910.y * 0.5f) + 0.5f) * _884_fa_cl_grid.y)), 0, _1918 - 1)) * _1914)) + clamp(int(floor(((_1910.x * 0.5f) + 0.5f) * _884_fa_cl_grid.x)), 0, _1914 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1994 = fa_cluster_texel(param);\n    return int2(int(_1994.x), int(_1994.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _8503 = dot(_884_fa_ct_fwd.xyz, world_pos) + _884_fa_ct_fwd.w;\n    float _8506 = fwidth(_8503);\n    bool _8509 = _884_fa_ct_b.y > 0.5f;\n    bool _8516;\n    if (!_8509)\n    {\n        _8516 = _884_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _8516 = _8509;\n    }\n    if (_8516)\n    {\n        fa_rt_slope = min(1.5f * _8506, 0.100000001490116119384765625f * _8503);\n    }\n    fa_cl_ndir = int(_884_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8531 = fa_cluster_lookup(param);\n    fa_cl_slot = _8531.x;\n    fa_cl_local = _8531.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _9783 = fa_linear_to_srgb(param);\n        c = _9783;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _9791 = fa_srgb_to_linear(param_1);\n            c = _9791;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _692;\n    if (i.front_facing)\n    {\n        _692 = i.world_normal;\n    }\n    else\n    {\n        _692 = -i.world_normal;\n    }\n    float3 _716 = normalize(i.world_tangent.xyz - (_692 * dot(_692, i.world_tangent.xyz)));\n    float3 _743 = normalize(((_716 * m.x) + ((cross(_692, _716) * i.world_tangent.w) * m.y)) + (_692 * m.z));\n    float3 _746;\n    if (i.front_facing)\n    {\n        _746 = _743;\n    }\n    else\n    {\n        _746 = -_743;\n    }\n    return _746;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _884_fa_env_horizon.w);\n    float param = _884_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _9945 = fa_tex_fix(param_2, param_3);\n    float4 _14541 = base_t;\n    _14541.x = _9945.x;\n    _14541.y = _9945.y;\n    _14541.z = _9945.z;\n    base_t = _14541;\n    float4 _9959 = (_14541 * _884_fa_base_color) * i.vertex_color;\n    float3 _14214 = i.world_normal;\n    float2 _14237 = 0.0f.xx;\n    if (_884_fa_maps.z > 0.5f)\n    {\n        float param_4 = _884_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _884_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _9994 = fa_tex_fix(param_6, param_7);\n        float3 m = (_9994 * 2.0f) - 1.0f.xxx;\n        bool _10001 = _884_fa_layers_f.w > 0.5f;\n        bool _10008;\n        if (_10001)\n        {\n            _10008 = _884_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _10008 = _10001;\n        }\n        if (_10008)\n        {\n            _14237 = m.xy;\n        }\n        else\n        {\n            float3 _10017 = m;\n            float2 _10019 = _10017.xy * _884_fa_maps.x;\n            float3 _14549 = _10017;\n            _14549.x = _10019.x;\n            _14549.y = _10019.y;\n            m = _14549;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _14549;\n            _14214 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _884_fa_env_horizon.w);\n    float param_10 = _884_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _10049 = fa_tex_fix(param_12, param_13);\n    float4 _14552 = mrt;\n    _14552.x = _10049.x;\n    _14552.y = _10049.y;\n    _14552.z = _10049.z;\n    mrt = _14552;\n    float4 _10079 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _884_fa_env_horizon.w);\n    float param_14 = _884_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _10079.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _10090 = fa_tex_fix(param_16, param_17);\n    float param_18 = _884_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _884_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _10122 = fa_tex_fix(param_20, param_21);\n    float _14219 = _884_fa_layers_a.x;\n    float _14220 = _884_fa_layers_a.y;\n    float _14223 = _884_fa_layers_a.z;\n    float _14222 = _884_fa_layers_b.w;\n    float _14225 = _884_fa_layers_c.x;\n    if (_884_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_884_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _14219 *= _10090.y;\n            _14220 *= _10090.z;\n            _14222 *= _10079.w;\n        }\n        if (_884_fa_layers_c.z > 1.5f)\n        {\n            _14223 *= mrt.x;\n            _14225 *= mrt.w;\n        }\n    }\n    Surface _14264 = { _9959.xyz, _9959.w, _14214, clamp(_884_fa_pbr.x * _10049.z, 0.0f, 1.0f), clamp(_884_fa_pbr.y * _10049.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_884_fa_maps.y * (_10090.x - 1.0f)), _884_fa_emissive.xyz + (_884_fa_model_emissive.xyz * _10122), _14219, _14220, _884_fa_layers_b.xyz, _14222, _14223, _884_fa_layers_a.w, _14225, _884_fa_layers_c.y, _884_fa_layers_d.xyz, _884_fa_tr_a.x, _884_fa_tr_a.y, _884_fa_tr_b.xyz, _884_fa_tr_a.z, _884_fa_layers_e.x, _884_fa_layers_e.y, _884_fa_layers_e.z, _884_fa_layers_f.xyz, _884_fa_layers_e.w, _14237 };\n    return _14264;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * asfloat(points.Load(28)));\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2074 = rect.zw - rect.xy;\n    float2 _2078 = _2074 * atlas;\n    float2 _2082 = ddx * _2078;\n    float2 _2086 = ddy * _2078;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2074), clamp(0.5f * log2(max(max(dot(_2082, _2082), dot(_2086, _2086)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2119 = _884_fa_counts.y < 0.5f;\n    bool _2126;\n    if (!_2119)\n    {\n        _2126 = _884_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2126 = _2119;\n    }\n    if (_2126)\n    {\n        return;\n    }\n    float3 _2132 = ddx(world_pos);\n    float3 _2135 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2139 = fa_cluster_texel(param);\n    int _2143 = int(_2139.w);\n    if (_2143 < 1)\n    {\n        return;\n    }\n    int _2153 = int(_884_fa_counts.y + 0.5f);\n    int param_1 = _2153;\n    float4 _2157 = fa_light_texel(param_1);\n    float2 _2160 = _2157.yz;\n    int _2164 = int(_2157.w);\n    int param_2 = _2153 + 1;\n    float4 _2169 = fa_light_texel(param_2);\n    float _2170 = _2169.x;\n    int _2176 = int(_884_fa_counts.w + 0.5f) - 1;\n    int _2180 = int(_2139.z);\n    float3 _2445;\n    for (int k = 0; k < _2143; k++)\n    {\n        int _2193 = _2180 + k;\n        int param_3 = _2164 + (_2193 >> 2);\n        int _2210 = (_2153 + 2) + (int(fa_light_texel(param_3)[_2193 & 3]) * 7);\n        int param_4 = _2210 + 6;\n        float4 _2215 = fa_light_texel(param_4);\n        if (((int(_2215.w + 0.5f) >> _2176) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2210;\n        float4 _2230 = fa_light_texel(param_5);\n        int param_6 = _2210 + 1;\n        float4 _2235 = fa_light_texel(param_6);\n        int param_7 = _2210 + 2;\n        float4 _2240 = fa_light_texel(param_7);\n        float3 _2243 = _2230.xyz;\n        float _2248 = dot(_2243, world_pos) + _2230.w;\n        float3 _2250 = _2235.xyz;\n        float _2255 = dot(_2250, world_pos) + _2235.w;\n        float3 _2257 = _2240.xyz;\n        float _2262 = dot(_2257, world_pos) + _2240.w;\n        bool _2267 = abs(_2248) > 0.5f;\n        bool _2275;\n        if (!_2267)\n        {\n            _2275 = abs(_2255) > 0.5f;\n        }\n        else\n        {\n            _2275 = _2267;\n        }\n        bool _2283;\n        if (!_2275)\n        {\n            _2283 = abs(_2262) > 0.5f;\n        }\n        else\n        {\n            _2283 = _2275;\n        }\n        if (_2283)\n        {\n            continue;\n        }\n        float _2298 = clamp(dot(geo_normal, normalize(_2257)) * _2215.z, 0.0f, 1.0f);\n        if (_2298 <= 0.0f)\n        {\n            continue;\n        }\n        float _2318 = (clamp((0.5f - abs(_2262)) * 10.0f, 0.0f, 1.0f) * _2298) * _2215.x;\n        float2 _2326 = float2(_2248 + 0.5f, 0.5f - _2255);\n        float2 _2336 = float2(dot(_2243, _2132), dot(_2250, _2132));\n        float2 _2346 = float2(dot(_2243, _2135), dot(_2250, _2135));\n        int param_8 = _2210 + 5;\n        float4 _2351 = fa_light_texel(param_8);\n        int param_9 = _2210 + 3;\n        float4 _2356 = fa_light_texel(param_9);\n        int param_10 = _2210 + 4;\n        float4 _2361 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2351.xyz;\n        bool _2371 = _2356.z > _2356.x;\n        if (_2371)\n        {\n            float4 param_11 = _2356;\n            float2 param_12 = _2326;\n            float2 param_13 = _2160;\n            float2 param_14 = _2336;\n            float2 param_15 = _2346;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2170 > 0.5f) && (_2170 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2397 = fa_dc_to_linear(param_16);\n                float4 _14315 = tx;\n                _14315.x = _2397.x;\n                _14315.y = _2397.y;\n                _14315.z = _2397.z;\n                tx = _14315;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2318 * tex_a) * _2351.w, 0.0f, 1.0f).xxx);\n        if (_2361.z > _2361.x)\n        {\n            float4 param_17 = _2361;\n            float2 param_18 = _2326;\n            float2 param_19 = _2160;\n            float2 param_20 = _2336;\n            float2 param_21 = _2346;\n            float4 _2441 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2170 > 1.5f)\n            {\n                float3 param_22 = _2441.xyz;\n                float3 _2451 = fa_dc_to_srgb(param_22);\n                _2445 = _2451;\n            }\n            else\n            {\n                _2445 = _2441.xyz;\n            }\n            float3 _2460 = (_2445 * 2.0f) - 1.0f.xxx;\n            float2 _2465 = _2460.xy * _2215.y;\n            float3 _2487 = (normalize(_2243) * _2465.x) + (normalize(_2250) * _2465.y);\n            float3 _2490 = normalize(normal);\n            normal = normalize(lerp(_2490, normalize((_2490 * max(_2460.z, 0.0500000007450580596923828125f)) + (_2487 - (_2490 * dot(_2490, _2487)))), clamp(_2318 * (_2371 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _10451 = ix < org.x;\n    bool _10460;\n    if (!_10451)\n    {\n        _10460 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10460 = _10451;\n    }\n    bool _10468;\n    if (!_10460)\n    {\n        _10468 = iz < org.y;\n    }\n    else\n    {\n        _10468 = _10460;\n    }\n    bool _10477;\n    if (!_10468)\n    {\n        _10477 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10477 = _10468;\n    }\n    if (_10477)\n    {\n        return 0.0f;\n    }\n    int _10487 = ((ix & 31) * 32) + (iz & 31);\n    int _10492 = base + (_10487 >> 2);\n    float4 _10503 = fa_light_tex.Load(int3(int2(_10492 & 1023, _10492 >> 10), 0));\n    int _10506 = _10487 & 3;\n    float _10510;\n    if (_10506 == 0)\n    {\n        _10510 = _10503.x;\n    }\n    else\n    {\n        float _10518;\n        if (_10506 == 1)\n        {\n            _10518 = _10503.y;\n        }\n        else\n        {\n            float _10526;\n            if (_10506 == 2)\n            {\n                _10526 = _10503.z;\n            }\n            else\n            {\n                _10526 = _10503.w;\n            }\n            _10518 = _10526;\n        }\n        _10510 = _10518;\n    }\n    return float(y < (_10510 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_884_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _10556 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _10561 = _10556.xz - 0.5f.xx;\n    float2 _10564 = floor(_10561);\n    float2 _10568 = _10561 - _10564;\n    int _10572 = int(_10564.x);\n    int _10576 = int(_10564.y);\n    int _10580 = int(_884_fa_weather3.x);\n    int2 _10588 = int2(int(_884_fa_weather3.y), int(_884_fa_weather3.z));\n    int param = _10572;\n    int param_1 = _10576;\n    float _10596 = _10556.y;\n    float param_2 = _10596;\n    int param_3 = _10580;\n    int2 param_4 = _10588;\n    int _10604 = _10572 + 1;\n    int param_5 = _10604;\n    int param_6 = _10576;\n    float param_7 = _10596;\n    int param_8 = _10580;\n    int2 param_9 = _10588;\n    int _10618 = _10576 + 1;\n    int param_10 = _10572;\n    int param_11 = _10618;\n    float param_12 = _10596;\n    int param_13 = _10580;\n    int2 param_14 = _10588;\n    int param_15 = _10604;\n    int param_16 = _10618;\n    float param_17 = _10596;\n    int param_18 = _10580;\n    int2 param_19 = _10588;\n    float _10648 = _10568.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _10648), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _10648), _10568.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _884_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _10238 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _10248 = _10238 + dot(_10238, _10238.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_10248.x + _10248.y) * _10248.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _10262 = floor(p);\n    float2 _10265 = frac(p);\n    float2 _10273 = (_10265 * _10265) * (3.0f.xx - (_10265 * 2.0f));\n    float2 _10278 = mod(_10262, period.xx);\n    float2 _10285 = mod(_10262 + 1.0f.xx, period.xx);\n    float2 param = _10278;\n    float2 param_1 = float2(_10285.x, _10278.y);\n    float _10297 = _10273.x;\n    float2 param_2 = float2(_10278.x, _10285.y);\n    float2 param_3 = _10285;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _10297), lerp(fa_hash21(param_2), fa_hash21(param_3), _10297), _10273.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _10340 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_10340 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _10348 = xz * 3.0f;\n    float2 _10354 = mod(floor(_10348), 3840.0f.xx);\n    float2 param = _10354 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _10372 = frac(_10348) - 0.5f.xx;\n    float2 param_1 = _10354 + 3.0f.xx;\n    float2 param_2 = _10354 + 29.0f.xx;\n    float2 _10390 = _10372 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _10354 + 17.0f.xx;\n    float _10402 = frac((_884_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _10405 = length(_10390);\n    float _10410 = _10405 - (_10402 * 0.3499999940395355224609375f);\n    return (_10390 / max(_10405, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_10410 * 70.0f) * (((1.0f - _10402) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_10410)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_10372.x), abs(_10372.y))))) * _10340);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _10664 = clamp(_884_fa_weather.x, 0.0f, 1.0f);\n    float wet = _10664;\n    float _10668 = clamp(_884_fa_weather.y, 0.0f, 1.0f);\n    float snow = _10668;\n    float _10672 = clamp(_884_fa_weather.w, 0.0f, 1.0f);\n    float pud = _10672;\n    if (((_10664 <= 0.0f) && (_10668 <= 0.0f)) && (_10672 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _10690 = 1.0f - fa_shelter(param);\n    float _10692 = wet;\n    float _10693 = _10692 * _10690;\n    wet = _10693;\n    float _10695 = snow;\n    float _10696 = _10695 * _10690;\n    snow = _10696;\n    float _10698 = pud;\n    float _10699 = _10698 * _10690;\n    pud = _10699;\n    if (((_10693 <= 0.0f) && (_10696 <= 0.0f)) && (_10699 <= 0.0f))\n    {\n        return;\n    }\n    float3 _10714 = s.normal;\n    float _10718 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_10714).y);\n    float _10721 = s.metallic;\n    float _10723 = 1.0f - clamp(_10721, 0.0f, 1.0f);\n    float _10727 = 1.0f - _10718;\n    float _10728 = wet * _10727;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _10728) * _10723));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _10728);\n    float _10751 = (0.300000011920928955078125f * _10728) * _10723;\n    if (_10751 > s.clearcoat)\n    {\n        s.clearcoat = _10751;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _10764;\n    if (pud > 0.0f)\n    {\n        _10764 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _10764 = 0.0f;\n    }\n    if (_10764 > 0.0f)\n    {\n        float2 _10782 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _10782 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_10782 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _10815 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _10764) * _10727;\n        if (_10815 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _10815.xxx);\n            float _10830 = clamp(_884_fa_weather2.x, 0.0f, 1.0f);\n            if (_10830 > 0.0f)\n            {\n                float2 param_5 = _10782;\n                float param_6 = _10830;\n                float param_7 = fa_footprint;\n                float2 _10842 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_10842.x, 0.0f, _10842.y) * _10815);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _10815));\n            s.metallic *= (1.0f - _10815);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _10815);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _10815);\n            s.clearcoat = max(s.clearcoat, _10815);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_884_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_10718 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _10727;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _10718);\n    s.clearcoat *= _10727;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _11544 = float(3 << rootLevel);\n    float span = _11544;\n    float3 _11550 = floor(rel / _11544.xxx);\n    bool _11553 = any(bool3(_11550.x < 0.0f.xxx.x, _11550.y < 0.0f.xxx.y, _11550.z < 0.0f.xxx.z));\n    bool _11561;\n    if (!_11553)\n    {\n        _11561 = any(bool3(_11550.x >= dims.x, _11550.y >= dims.y, _11550.z >= dims.z));\n    }\n    else\n    {\n        _11561 = _11553;\n    }\n    if (_11561)\n    {\n        return 0;\n    }\n    int _11581 = int((_11550.x + (dims.x * (_11550.y + (dims.y * _11550.z)))) + 0.5f);\n    int param = base + (_11581 / 4);\n    int code = int(fa_light_texel(param)[_11581 & 3]);\n    float3 org = _11550 * span;\n    int _11599 = rootLevel + 2;\n    for (int k = 0; (k < _11599) && (code > 0); k++)\n    {\n        float _11612 = span;\n        float _11613 = _11612 * 0.5f;\n        span = _11613;\n        float3 _11615 = org;\n        float3 _11620 = step(_11615 + _11613.xxx, rel);\n        org = _11615 + (_11620 * _11613);\n        int _11638 = int(((_11620.x + (2.0f * _11620.y)) + (4.0f * _11620.z)) + 0.5f);\n        int param_1 = (base + code) + (_11638 / 4);\n        code = int(fa_light_texel(param_1)[_11638 & 3]);\n    }\n    int _11655;\n    if (code < 0)\n    {\n        _11655 = -code;\n    }\n    else\n    {\n        _11655 = 0;\n    }\n    return _11655;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5702_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5702_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5663 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5666 = _5663.x;\n    float _5668 = _5663.z;\n    float2 e = float2(_5666, _5668);\n    if (_5663.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5668)) * ((_5666 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5666)) * ((_5668 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _11670 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _11678 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _11686 = fa_light_texel(param_2);\n    float _11690 = max(_11670.w, 9.9999997473787516355514526367188e-05f);\n    float3 _11698 = (fa_world_pos - _11670.xyz) / _11690.xxx;\n    int _11705 = region + int(_11686.x + 0.5f);\n    int param_3 = _11705;\n    float3 param_4 = _11698;\n    float3 param_5 = _11678.xyz;\n    int param_6 = int(_11678.w + 0.5f);\n    int _11719 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_11719 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _11733 = _11698 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _11737 = _11705 + _11719;\n    int param_7 = _11737;\n    float4 _11739 = fa_light_texel(param_7);\n    bool _11743 = _11739.x < 0.0f;\n    int _11746;\n    if (_11743)\n    {\n        _11746 = min(int(_11739.y + 0.5f), 8);\n    }\n    else\n    {\n        _11746 = 1;\n    }\n    float _11760 = 0.3257350027561187744140625f * n.y;\n    float _11764 = 0.3257350027561187744140625f * n.z;\n    float _11768 = 0.3257350027561187744140625f * n.x;\n    float _11775 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _11782 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _11791 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _11798 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _11811 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _11821 = 8 + int(_11686.w);\n    int _11833;\n    float _11967;\n    float _11980;\n    float _11994;\n    for (int i = 0; i < _11746; i++)\n    {\n        if (_11743)\n        {\n            int param_8 = (_11737 + 1) + (i / 4);\n            _11833 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _11833 = _11719;\n        }\n        int _11855 = _11705 + _11833;\n        int param_9 = _11855;\n        float4 _11857 = fa_light_texel(param_9);\n        int _11862 = int(_11857.x + 0.5f);\n        float _11866 = float(1 << _11862);\n        float3 spot = _11698;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_11743)\n        {\n            float3 _11875 = spot;\n            float3 _11877 = _11857.yzw;\n            float3 _11884 = clamp(_11875, _11877, _11877 + (3.0f * _11866).xxx);\n            float _11891 = 1.0f - (length(_11875 - _11884) / _11866);\n            within = _11891;\n            spot = _11884;\n            if (!(_11891 > 0.0f))\n            {\n                continue;\n            }\n            float _11901 = 1.0f - within;\n            pull = within / max(_11901 * _11901, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _11690 * _11866;\n            info.x = float(_11862);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _11924 = _11857.yzw;\n        float3 _11928 = (spot - _11924) / _11866.xxx;\n        float3 _11931 = floor(_11928);\n        float3 _11932 = clamp(_11931, 0.0f.xxx, 2.0f.xxx);\n        float3 _11937 = clamp(_11928 - _11932, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        for (int k = 0; k < _11821; k++)\n        {\n            float _11953 = float(k & 1);\n            float _11957 = float((k >> 1) & 1);\n            float _11961 = float((k >> 2) & 1);\n            if (_11953 > 0.5f)\n            {\n                _11967 = _11937.x;\n            }\n            else\n            {\n                _11967 = 1.0f - _11937.x;\n            }\n            if (_11957 > 0.5f)\n            {\n                _11980 = _11937.y;\n            }\n            else\n            {\n                _11980 = 1.0f - _11937.y;\n            }\n            if (_11961 > 0.5f)\n            {\n                _11994 = _11937.z;\n            }\n            else\n            {\n                _11994 = 1.0f - _11937.z;\n            }\n            float w = (_11967 * _11980) * _11994;\n            float3 _12008 = _11932 + float3(_11953, _11957, _11961);\n            int _12021 = int(((_12008.x + (4.0f * _12008.y)) + (16.0f * _12008.z)) + 0.5f);\n            int param_10 = (_11855 + 1) + (_12021 / 4);\n            int _12035 = int(fa_light_texel(param_10)[_12021 & 3]);\n            if (_12035 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_12035 < 0))\n            {\n                continue;\n            }\n            float2 _12062 = float2(float(_12035 % 102) * 10.0f, 1024.0f + (float(_12035 / 102) * 11.0f));\n            float2 param_11 = _12062 + float2(9.5f, 10.5f);\n            float3 _12081 = ((_11733 - (_11924 + (_12008 * _11866))) * _11690) - fa_gi_fetch(param_11).xyz;\n            float _12084 = length(_12081);\n            if (_12084 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _12093 = _12081 / _12084.xxx;\n                float _12100 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_12093, n)) * 0.5f);\n                w *= (_12100 * _12100);\n                float3 param_12 = _12093;\n                float2 param_13 = (_12062 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                float4 _12117 = fa_gi_fetch(param_13);\n                float _12124 = min(_12084 / _11686.y, 1.0f);\n                float _12127 = _12117.x;\n                if (_12124 > _12127)\n                {\n                    float _12140 = max(_12117.y - (_12127 * _12127), 0.0f);\n                    float _12145 = _12124 - _12127;\n                    float _12154 = _12140 / max(_12140 + (_12145 * _12145), 9.9999999600419720025001879548654e-13f);\n                    w *= ((_12154 * _12154) * _12154);\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _12062 + float2(0.5f, 10.5f);\n            float2 param_15 = _12062 + float2(1.5f, 10.5f);\n            float2 param_16 = _12062 + float2(2.5f, 10.5f);\n            float2 param_17 = _12062 + float2(3.5f, 10.5f);\n            float2 param_18 = _12062 + float2(4.5f, 10.5f);\n            float2 param_19 = _12062 + float2(5.5f, 10.5f);\n            float2 param_20 = _12062 + float2(6.5f, 10.5f);\n            float2 param_21 = _12062 + float2(7.5f, 10.5f);\n            float2 param_22 = _12062 + float2(8.5f, 10.5f);\n            here += ((((((((((fa_gi_fetch(param_14).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_15).xyz * _11760)) + (fa_gi_fetch(param_16).xyz * _11764)) + (fa_gi_fetch(param_17).xyz * _11768)) + (fa_gi_fetch(param_18).xyz * _11775)) + (fa_gi_fetch(param_19).xyz * _11782)) + (fa_gi_fetch(param_20).xyz * _11791)) + (fa_gi_fetch(param_21).xyz * _11798)) + (fa_gi_fetch(param_22).xyz * _11811)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _12262 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_12262 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_12262 / total));\n        weights += _12262;\n        if ((!_11743) || (_12262 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_11931, 1.0f.xxx), 2.0f);\n        }\n        if (_11743 && (_12262 > strongest))\n        {\n            strongest = _12262;\n            spacing = _11690 * _11866;\n            info.x = float(_11862);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _11686.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _12340 = int(_884_fa_gi_px.y + 0.5f);\n    int _12345 = int(_884_fa_gi_px.z + 0.5f);\n    int used = 0;\n    float param_4;\n    float3 param_5;\n    float spacings[8];\n    float4 found[8];\n    for (int i = 0; (i < _12345) && (i < 8); i++)\n    {\n        int param = _12340;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _12372 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        if (!(_12372.w > 0.0f))\n        {\n            continue;\n        }\n        int at = used;\n        for (int j = used; j > 0; j--)\n        {\n            if (!(spacings[j - 1] > param_4))\n            {\n                break;\n            }\n            int _12412 = j - 1;\n            found[j] = found[_12412];\n            spacings[j] = spacings[_12412];\n            at = _12412;\n        }\n        found[at] = _12372;\n        spacings[at] = param_4;\n        if (at == 0)\n        {\n            fa_pv_info = param_5;\n        }\n        used++;\n    }\n    float left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    for (int k = 0; k < used; k++)\n    {\n        float _12457 = left * found[k].w;\n        bool _12460 = !(left > 0.001000000047497451305389404296875f);\n        bool _12467;\n        if (!_12460)\n        {\n            _12467 = !(_12457 > 0.0f);\n        }\n        else\n        {\n            _12467 = _12460;\n        }\n        if (_12467)\n        {\n            continue;\n        }\n        acc += (found[k].xyz * _12457);\n        left -= _12457;\n    }\n    fa_pv_light = acc;\n    fa_pv_cover = 1.0f - left;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6483 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6491 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6494 = int(_6483);\n    int _6497 = int(_6491);\n    float _6507 = _6491 - float(_6497);\n    int _6562 = (_6494 * 9) + _6497;\n    int _6582 = ((_6494 + 1) * 9) + _6497;\n    return lerp(lerp(_6558[_6562], _6558[_6562 + 1], _6507), lerp(_6558[_6582], _6558[_6582 + 1], _6507), _6483 - float(_6494));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _14123 = false;\n    float _14124 = 1.0f;\n    float _14125 = 1.0f;\n    float _14126 = 1.0f;\n    float _14127 = 0.0f;\n    float _14128 = 0.0f;\n    float _14129 = 0.0f;\n    float _14130 = 0.0f;\n    float _14132 = 1.0f;\n    bool _14133 = false;\n    float3 _14134 = 0.0f.xxx;\n    float _14135 = 1.0f;\n    float _14136 = 1.0f;\n    float _14137 = 1.0f;\n    float _14138 = 0.0f;\n    float _14139 = 0.0f;\n    float3 _14140 = float3(1.0f, 0.0f, 0.0f);\n    float3 _14141 = float3(0.0f, 0.0f, 1.0f);\n    float _14142 = 1.0f;\n    float _14143 = 1.0f;\n    bool _14144 = false;\n    float _14145 = 0.0f;\n    float3 _14146 = float3(1.0f, 0.0f, 0.0f);\n    float _14147 = 0.0f;\n    float _14148 = 0.0f;\n    float3 _14149 = 1.0f.xxx;\n    float _14150 = 0.0f;\n    float _6641 = clamp(s.specular, 0.0f, 1.0f);\n    float _6645 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6650 = (_6641 != 1.0f) || (_6645 != 1.5f);\n    bool _6658;\n    if (!_6650)\n    {\n        _6658 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6658 = _6650;\n    }\n    if (_6658)\n    {\n        float _6666 = (_6645 - 1.0f) / (_6645 + 1.0f);\n        f0 = lerp(min((_6666 * _6666).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6641, s.albedo, metallic.xxx);\n        _14124 = lerp(_6641, 1.0f, metallic);\n        _14123 = true;\n    }\n    float _6693 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6693 > 0.0f)\n    {\n        float _6701 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _14127 = _6693;\n        _14128 = _6701;\n        float _6708 = _6701 * _6701;\n        _14129 = _6708;\n        _14130 = _6708 * _6708;\n        float _6720 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _14132 = _6720;\n        _14125 = 1.0f - (_6693 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6720, 0.0f, 1.0f), 5.0f))));\n        _14123 = true;\n    }\n    float3 _6739 = max(s.sheen_color, 0.0f.xxx);\n    float _6748 = max(_6739.x, max(_6739.y, _6739.z));\n    if (_6748 > 0.0f)\n    {\n        float _6756 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _14133 = true;\n        _14134 = _6739;\n        _14135 = _6756;\n        _14136 = _6756 * _6756;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6756;\n        float _6773 = fa_sheen_albedo(param, param_1);\n        _14138 = _6773;\n        _14137 = 1.0f - min(_6748 * _6773, 1.0f);\n        _14123 = true;\n    }\n    _14126 = _14125 * _14137;\n    float _6792 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6792 != 0.0f)\n    {\n        float3 _6807 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6807;\n        if (dot(_6807, _6807) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6819 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6819.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6819.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6819.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6823 = t;\n        float3 _6824 = normalize(_6823);\n        t = _6824;\n        float3 _6849 = normalize((_6824 * cos(s.anisotropy_rotation)) + ((cross(n, _6824) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _14140 = _6849;\n        _14141 = cross(n, _6849);\n        float _6859 = roughness * roughness;\n        float _6865 = lerp(_6859, 1.0f, _6792 * _6792);\n        bool _6867 = _6792 > 0.0f;\n        _14142 = _6867 ? _6865 : _6859;\n        _14143 = _6867 ? _6859 : _6865;\n        _14139 = _6792;\n        _14123 = true;\n    }\n    float _6884 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6884 > 0.0f)\n    {\n        float3 _6899 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6899;\n        if (dot(_6899, _6899) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6910 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6910.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6910.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6910.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6914 = t_1;\n        float3 _6915 = normalize(_6914);\n        t_1 = _6915;\n        float3 _6924 = cross(n, _6915) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _14146 = normalize((t_1 * s.hair_flow.x) + (_6924 * s.hair_flow.y));\n        }\n        else\n        {\n            _14146 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6924 * sin(s.anisotropy_rotation)));\n        }\n        _14144 = true;\n        _14145 = _6884;\n        _14147 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _14148 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _14149 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _14150 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6884;\n        _14123 = true;\n    }\n    FaLayers _14179 = { _14123, _14124, _14125, _14126, _14127, _14128, _14129, _14130, i.world_normal, _14132, _14133, _14134, _14135, _14136, _14137, _14138, _14139, _14140, _14141, _14142, _14143, _14144, _14145, _14146, _14147, _14148, _14149, _14150 };\n    return _14179;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_884_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5643 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5643;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_884_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6295 = (1.0f - _884_fa_rpa_tile.w) - _884_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6300 = _884_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6295 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6300)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _884_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6295;\n            }\n        }\n        else\n        {\n            amb = _884_fa_ambient.xyz * _6295;\n        }\n    }\n    bool _6350 = _884_fa_rpa_tile.w > 0.0f;\n    if (_6350)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _884_fa_rpa_tile.xy;\n            float param_4 = _884_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _884_fa_rpa_tile.w);\n        }\n    }\n    bool _6381 = _884_fa_rpb_tile.w > 0.0f;\n    if (_6381)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _884_fa_rpb_tile.xy;\n            float param_7 = _884_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _884_fa_rpb_tile.w);\n        }\n    }\n    if ((_6300 || _6350) || _6381)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _10930 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _10935 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _10940 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _10945 = fa_light_texel(param_3);\n    bool _10948 = _10945.z < 0.5f;\n    bool _10956;\n    if (!_10948)\n    {\n        _10956 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _10956 = _10948;\n    }\n    if (_10956)\n    {\n        return 0.0f.xxx;\n    }\n    float _10963 = max(_10930.w, 9.9999997473787516355514526367188e-05f);\n    float3 _10966 = _10935.xyz;\n    float3 _10970 = _10930.xyz;\n    float3 _10974 = (fa_world_pos - _10970) / _10963.xxx;\n    float3 _10983 = min(_10974 + 0.5f.xxx, (_10966 - 0.5f.xxx) - _10974);\n    float _10992 = min(_10983.x, min(_10983.y, _10983.z));\n    if (!(_10992 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _11007 = _10966 - 1.0f.xxx;\n    float3 _11008 = clamp(_10974, 0.0f.xxx, _11007);\n    float3 _11016 = min(floor(_11008), max(_10966 - 2.0f.xxx, 0.0f.xxx));\n    float3 _11020 = _11008 - _11016;\n    float3 _11031 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _10963));\n    int _11036 = int(_10940.y + 0.5f);\n    float _11041 = 0.3257350027561187744140625f * n.y;\n    float _11045 = 0.3257350027561187744140625f * n.z;\n    float _11049 = 0.3257350027561187744140625f * n.x;\n    float _11056 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _11063 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _11072 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _11079 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _11092 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _11099 = 8 + int(_10945.w);\n    float _11126;\n    float _11139;\n    float _11153;\n    for (int k = 0; k < _11099; k++)\n    {\n        float _11112 = float(k & 1);\n        float _11116 = float((k >> 1) & 1);\n        float _11120 = float((k >> 2) & 1);\n        if (_11112 > 0.5f)\n        {\n            _11126 = _11020.x;\n        }\n        else\n        {\n            _11126 = 1.0f - _11020.x;\n        }\n        if (_11116 > 0.5f)\n        {\n            _11139 = _11020.y;\n        }\n        else\n        {\n            _11139 = 1.0f - _11020.y;\n        }\n        if (_11120 > 0.5f)\n        {\n            _11153 = _11020.z;\n        }\n        else\n        {\n            _11153 = 1.0f - _11020.z;\n        }\n        float _11163 = (_11126 * _11139) * _11153;\n        if (!(_11163 > 0.0f))\n        {\n            continue;\n        }\n        float3 _11176 = min(_11016 + float3(_11112, _11116, _11120), _11007);\n        int _11196 = int(((_10940.x + _11176.x) + (_10935.x * (_11176.y + (_10935.y * _11176.z)))) + 0.5f);\n        float2 _11210 = float2(float(_11196 % _11036) * 10.0f, 1024.0f + (float(_11196 / _11036) * 11.0f));\n        float2 param_4 = _11210 + float2(9.5f, 10.5f);\n        float4 _11218 = fa_gi_fetch(param_4);\n        bool _11221 = _11218.y < 0.5f;\n        bool _11230;\n        if (!_11221)\n        {\n            _11230 = _11218.x > _10945.y;\n        }\n        else\n        {\n            _11230 = _11221;\n        }\n        if (_11230)\n        {\n            continue;\n        }\n        float3 _11242 = _11031 - (_10970 + (_11176 * _10963));\n        float _11245 = length(_11242);\n        float3 _11251 = _11242 / max(_11245, 9.9999997473787516355514526367188e-05f).xxx;\n        float _11261 = max(9.9999997473787516355514526367188e-05f, (dot(-_11251, n) + 1.0f) * 0.5f);\n        float w = _11163 * (_11261 * _11261);\n        float3 param_5 = _11251;\n        float2 param_6 = (_11210 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _11280 = fa_gi_fetch(param_6);\n        float _11287 = _11245 / max(_10940.z, 9.9999997473787516355514526367188e-05f);\n        float _11290 = _11280.x;\n        if (_11287 > _11290)\n        {\n            float _11303 = max(_11280.y - (_11290 * _11290), 0.0f);\n            float _11308 = _11287 - _11290;\n            float _11317 = _11303 / max(_11303 + (_11308 * _11308), 9.9999999600419720025001879548654e-13f);\n            w *= ((_11317 * _11317) * _11317);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _11210 + float2(0.5f, 10.5f);\n        float2 param_8 = _11210 + float2(1.5f, 10.5f);\n        float2 param_9 = _11210 + float2(2.5f, 10.5f);\n        float2 param_10 = _11210 + float2(3.5f, 10.5f);\n        float2 param_11 = _11210 + float2(4.5f, 10.5f);\n        float2 param_12 = _11210 + float2(5.5f, 10.5f);\n        float2 param_13 = _11210 + float2(6.5f, 10.5f);\n        float2 param_14 = _11210 + float2(7.5f, 10.5f);\n        float2 param_15 = _11210 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _11041)) + (fa_gi_fetch(param_9).xyz * _11045)) + (fa_gi_fetch(param_10).xyz * _11049)) + (fa_gi_fetch(param_11).xyz * _11056)) + (fa_gi_fetch(param_12).xyz * _11063)) + (fa_gi_fetch(param_13).xyz * _11072)) + (fa_gi_fetch(param_14).xyz * _11079)) + (fa_gi_fetch(param_15).xyz * _11092)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_10992 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _11441;\n    if (_884_fa_gi.z > 0.5f)\n    {\n        _11441 = _10945.x;\n    }\n    else\n    {\n        _11441 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_10940.w * _11441);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _11461 = _884_fa_stereo_px.x > 0.0f;\n    bool _11469;\n    if (_11461)\n    {\n        _11469 = gl_FragCoord.x >= _884_fa_stereo_px.x;\n    }\n    else\n    {\n        _11469 = _11461;\n    }\n    float4 _11470;\n    if (_11469)\n    {\n        _11470 = _884_fa_camera_pos_r;\n    }\n    else\n    {\n        _11470 = _884_fa_camera_pos;\n    }\n    float3 _11482 = normalize(_11470.xyz - fa_world_pos);\n    int _11487 = int(_884_fa_gi.x + 0.5f);\n    int _11492 = int(_884_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _11492) && (k < 8); k++)\n    {\n        int param = _11487 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _11482;\n        float3 _11517 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _11522 = param_3 * left;\n        acc += (_11517 * _11522);\n        left -= _11522;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _12594 = 1.0f - fa_pv_cover;\n    float left = _12594;\n    if ((_884_fa_gi.y > 0.5f) && (_12594 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _12609 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _12609;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_884_fa_gi_px.x > 0.5f)\n    {\n        float4 _12650 = float4(fa_world_pos, 1.0f);\n        float2 _12669 = float2(dot(_884_fa_ct_vpx, _12650), dot(_884_fa_ct_vpy, _12650)) / max(dot(_884_fa_ct_vpw, _12650), 9.9999997473787516355514526367188e-05f).xx;\n        float _12678;\n        if (_884_fa_ct_a.y > 0.5f)\n        {\n            _12678 = (_12669.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _12678 = 0.5f - (_12669.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_12669.x * 0.5f) + 0.5f, _12678) * _884_fa_ct_a.zw), int2(0, 0), int2(_884_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_884_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _884_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_884_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_884_fa_cl_info.x) + int(_884_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_884_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8471;\n    if (fa_lm.z > 0.5f)\n    {\n        _8471 = 0.0f;\n    }\n    else\n    {\n        _8471 = (1.0f - clamp(_884_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _8484 = _8471 < 1.0f;\n    bool _8490;\n    if (_8484)\n    {\n        int param = li;\n        _8490 = fa_light_baked(param);\n    }\n    else\n    {\n        _8490 = _8484;\n    }\n    return _8490 ? _8471 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _8745 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _8751;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _8751 = normalize(_8745);\n    }\n    else\n    {\n        _8751 = normalize(_8745 - world_pos);\n    }\n    float3 _8766;\n    if (dot(gn, _8751) < 0.0f)\n    {\n        _8766 = -gn;\n    }\n    else\n    {\n        _8766 = gn;\n    }\n    return _8766;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _952_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _952_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1071 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1084 = (c - (ru * hx)) - p;\n        float3 _1090 = ru * (2.0f * hx);\n        float _1096 = max(dot(_1090, _1090), 9.9999999392252902907785028219223e-09f);\n        float _1100 = dot(_1084, _1090);\n        float t = clamp((-_1100) / _1096, 0.0f, 1.0f);\n        if (_1071)\n        {\n            float _1115 = dot(r, _1090);\n            float _1121 = _1096 - (_1115 * _1115);\n            if (abs(_1121) > (9.9999997473787516355514526367188e-06f * _1096))\n            {\n                t = clamp(((dot(r, _1084) * _1115) - _1100) / _1121, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1084) + (_1090 * t);\n    }\n    float3 q = p;\n    float _1153 = dot(r, axis);\n    bool _1161;\n    if (_1071)\n    {\n        _1161 = abs(_1153) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1161 = _1071;\n    }\n    if (_1161)\n    {\n        float _1171 = dot(c - p, axis) / _1153;\n        if (_1171 > 0.0f)\n        {\n            q = p + (r * _1171);\n        }\n    }\n    float3 _1184 = q - c;\n    float2 xy = float2(dot(_1184, ru), dot(_1184, uu));\n    if (shape > 0.5f)\n    {\n        float _1199 = length(xy);\n        if (_1199 > hx)\n        {\n            xy *= (hx / _1199);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _758 = abs(d);\n    float _760 = _758.x;\n    float _762 = _758.y;\n    bool _763 = _760 >= _762;\n    bool _771;\n    if (_763)\n    {\n        _771 = _760 >= _758.z;\n    }\n    else\n    {\n        _771 = _763;\n    }\n    int _772;\n    if (_771)\n    {\n        _772 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _786;\n        if (_762 >= _758.z)\n        {\n            _786 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _786 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _772 = _786;\n    }\n    return _772;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _991 = dot(d, right);\n    float _995 = dot(d, up);\n    float _1006;\n    if (((_991 * _991) + (_995 * _995)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _1006 = atan2(_995, _991) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _1006 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_1006 - floor(_1006)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1237 = fa_light_base(param);\n    bool _1241 = _884_fa_ambient.w > 4.5f;\n    int param_1 = _1237;\n    float4 _1245 = fa_light_texel(param_1);\n    int param_2 = _1237 + 1;\n    float4 _1250 = fa_light_texel(param_2);\n    float _1253 = _1250.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1264 = _1241 && (_1253 > 2.5f);\n    fa_light_is_area = _1264;\n    bool _1266 = _1253 < 0.5f;\n    float3 l;\n    if (_1266)\n    {\n        l = normalize(_1245.xyz);\n        if (_1241)\n        {\n            int param_3 = _1237 + 6;\n            float4 _1280 = fa_light_texel(param_3);\n            if (_1280.z > 0.5f)\n            {\n                int param_4 = _1237 + 4;\n                float4 _1290 = fa_light_texel(param_4);\n                int param_5 = _1237 + 5;\n                float4 _1295 = fa_light_texel(param_5);\n                float2 param_6 = _1280.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1290.xyz) * _1290.w, (-dot(world_pos, _1295.xyz)) * _1295.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1325 = _1245.xyz;\n        float3 _1327 = _1325 - world_pos;\n        float3 to_light = _1327;\n        float _1330 = length(_1327);\n        float reach = _1330;\n        bool front = true;\n        if (_1264)\n        {\n            int param_8 = _1237 + 7;\n            reach = max(_1330 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1237 + 4;\n            float4 _1354 = fa_light_texel(param_9);\n            int param_10 = _1237 + 5;\n            float4 _1359 = fa_light_texel(param_10);\n            int param_11 = _1237 + 6;\n            float4 _1364 = fa_light_texel(param_11);\n            float _1365 = _1364.w;\n            int param_12 = _1237 + 2;\n            float3 _1372 = normalize(fa_light_texel(param_12).xyz);\n            bool _1374 = _1365 > 1.5f;\n            bool _1382;\n            if (!_1374)\n            {\n                _1382 = dot(_1372, to_light) < 0.0f;\n            }\n            else\n            {\n                _1382 = _1374;\n            }\n            front = _1382;\n            float3 r = 0.0f.xxx;\n            bool _1388 = _884_fa_stereo_px.x > 0.0f;\n            bool _1399;\n            if (_1388)\n            {\n                _1399 = gl_FragCoord.x >= _884_fa_stereo_px.x;\n            }\n            else\n            {\n                _1399 = _1388;\n            }\n            float4 _1400;\n            if (_1399)\n            {\n                _1400 = _884_fa_camera_pos_r;\n            }\n            else\n            {\n                _1400 = _884_fa_camera_pos;\n            }\n            float3 _1413 = _1400.xyz - world_pos;\n            bool _1417 = dot(n, n) > 0.5f;\n            bool _1425;\n            if (_1417)\n            {\n                _1425 = dot(_1413, _1413) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1425 = _1417;\n            }\n            if (_1425)\n            {\n                r = reflect(-normalize(_1413), normalize(n));\n            }\n            float3 param_13 = _1325;\n            float3 param_14 = _1372;\n            float3 param_15 = _1354.xyz;\n            float3 param_16 = _1359.xyz;\n            float param_17 = _1354.w;\n            float param_18 = _1359.w;\n            float param_19 = _1365;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1461 = length(to_light);\n        dist = _1461;\n        l = to_light / max(_1461, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1475 = reach / max(_1245.w, 0.001000000047497451305389404296875f);\n        float _1481 = clamp(1.0f - (_1475 * _1475), 0.0f, 1.0f);\n        float _1483;\n        if (front)\n        {\n            _1483 = _1481 * _1481;\n        }\n        else\n        {\n            _1483 = 0.0f;\n        }\n        atten = _1483;\n        bool _1494 = _1253 < 2.5f;\n        if ((_1253 > 1.5f) && _1494)\n        {\n            int param_22 = _1237 + 2;\n            float4 _1502 = fa_light_texel(param_22);\n            float _1512 = _1502.w;\n            int param_23 = _1237 + 3;\n            float4 _1517 = fa_light_texel(param_23);\n            float _1518 = _1517.x;\n            float cos_inner = _1518;\n            if (_1518 > 1.5f)\n            {\n                cos_inner = lerp(_1512, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1512, cos_inner, dot(-l, normalize(_1502.xyz)));\n        }\n        if (_1241 && (_1253 < 1.5f))\n        {\n            int param_24 = _1237 + 6;\n            float4 _1542 = fa_light_texel(param_24);\n            if (_1542.z > 0.5f)\n            {\n                float3 _1550 = -to_light;\n                int param_25 = _1237 + 4;\n                int param_26 = _1237 + 5;\n                float3 _1564 = fa_light_texel(param_25).xyz;\n                float3 _1568 = fa_light_texel(param_26).xyz;\n                float3 _1577 = float3(dot(_1550, _1564), dot(_1550, _1568), dot(_1550, cross(_1564, _1568)));\n                float3 param_27 = _1577;\n                int _1581 = fa_cube_face(param_27);\n                int param_28 = _1581;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1608 = float2(dot(_1577, cross(param_29, param_30)), dot(_1577, param_30)) / max(dot(_1577, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1612 = _1581 / 3;\n                float2 param_31 = _1542.xy + (float2(float(_1581 - (_1612 * 3)), float(_1612)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1608.x), 0.5f - (0.5f * _1608.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1237 + 7;\n            float4 _1642 = fa_light_texel(param_33);\n            if (_1642.z > 0.5f)\n            {\n                int param_34 = _1237 + 2;\n                int param_35 = _1237 + 4;\n                int param_36 = _1237 + 5;\n                float2 param_37 = _1642.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1241 && _1494)\n            {\n                int param_42 = _1237 + 6;\n                float4 _1689 = fa_light_texel(param_42);\n                int param_43 = _1237 + 7;\n                float4 _1694 = fa_light_texel(param_43);\n                bool _1697 = _1689.z > 0.5f;\n                bool _1704;\n                if (!_1697)\n                {\n                    _1704 = _1694.z > 0.5f;\n                }\n                else\n                {\n                    _1704 = _1697;\n                }\n                if (_1704)\n                {\n                    int param_44 = _1237 + 2;\n                    float4 _1711 = fa_light_texel(param_44);\n                    float3 _1715 = normalize(_1711.xyz);\n                    int param_45 = _1237 + 4;\n                    float4 _1720 = fa_light_texel(param_45);\n                    int param_46 = _1237 + 5;\n                    float4 _1725 = fa_light_texel(param_46);\n                    if (_1697)\n                    {\n                        float3 _1733 = -to_light;\n                        float _1740 = _1711.w;\n                        float _1756 = 0.5f / max(dot(_1733, _1715) * (sqrt(max(1.0f - (_1740 * _1740), 0.0f)) / max(_1740, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1689.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1733, _1720.xyz) * _1756), 0.5f - (dot(_1733, _1725.xyz) * _1756));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1694.z > 0.5f)\n                    {\n                        float2 param_49 = _1694.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1715;\n                        float3 param_52 = _1720.xyz;\n                        float3 param_53 = _1725.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _14111 = _1250.xyz * atten;\n    if (_1241)\n    {\n        _14111 *= fa_light_tint;\n    }\n    int _1825;\n    if (_1266)\n    {\n        _1825 = 0;\n    }\n    else\n    {\n        _1825 = ((_1253 > 1.5f) && (_1253 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _14122 = { l, _14111, atten, 1.0f, dist, _1825 };\n    return _14122;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2569;\n    if (i == 0)\n    {\n        _2569 = _2581_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2587;\n        if (i == 1)\n        {\n            _2587 = _2581_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2595;\n            if (i == 2)\n            {\n                _2595 = _2581_fa_shadow_split.z;\n            }\n            else\n            {\n                _2595 = _2581_fa_shadow_split.w;\n            }\n            _2587 = _2595;\n        }\n        _2569 = _2587;\n    }\n    return _2569;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2581_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3038 = fa_vsm_texel(param);\n    int _3041 = entry & 3;\n    float _3044;\n    if (_3041 == 0)\n    {\n        _3044 = _3038.x;\n    }\n    else\n    {\n        float _3052;\n        if (_3041 == 1)\n        {\n            _3052 = _3038.y;\n        }\n        else\n        {\n            float _3060;\n            if (_3041 == 2)\n            {\n                _3060 = _3038.z;\n            }\n            else\n            {\n                _3060 = _3038.w;\n            }\n            _3052 = _3060;\n        }\n        _3044 = _3052;\n    }\n    return _3044;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3087 = 0.125f * exp2(float(level));\n    float _3093 = exp2(float(got - level));\n    float _3116 = _3087 * _3093;\n    return float4(_2581_fa_vsm_win[got].xy + (floor((page + floor(((_2581_fa_vsm_win[level].xy - _2581_fa_vsm_win[got].xy) / _3087.xx) + 0.5f.xx)) / _3093.xx) * _3116), _3116, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3135 = 0.125f * exp2(float(level));\n    float2 _3144 = floor((at - _2581_fa_vsm_win[level].xy) / _3135.xx);\n    float _3146 = _3144.x;\n    bool _3147 = _3146 < 0.0f;\n    bool _3154;\n    if (!_3147)\n    {\n        _3154 = _3144.y < 0.0f;\n    }\n    else\n    {\n        _3154 = _3147;\n    }\n    bool _3161;\n    if (!_3154)\n    {\n        _3161 = _3146 >= 64.0f;\n    }\n    else\n    {\n        _3161 = _3154;\n    }\n    bool _3168;\n    if (!_3161)\n    {\n        _3168 = _3144.y >= 64.0f;\n    }\n    else\n    {\n        _3168 = _3161;\n    }\n    if (_3168)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3184 = (int2(_2581_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3144)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3184.y * 64) + _3184.x;\n    float _3196 = fa_vsm_entry(param, param_1);\n    if (_3196 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3208 = (int(_3196 + 0.5f) >> 14) & 15;\n    if (_3208 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3208;\n        float2 param_4 = _3144;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3196);\n    }\n    return float4(_2581_fa_vsm_win[level].xy + (_3144 * _3135), _3135, _3196);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3245 = int(found.w + 0.5f);\n    int _3253 = (_3245 & 16383) - 1;\n    int _3259 = int(_2581_fa_vsm_az.w + 0.5f);\n    float _3263 = found.z * 0.0078125f;\n    float _3268;\n    if (_2581_fa_shadow_bias.y > 0.0f)\n    {\n        _3268 = _2581_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3268 = found.z * 0.01171875f;\n    }\n    float _3281 = _3268 * b.z;\n    int _3307 = _3253 / _3259;\n    float2 _3318 = float2(float(_3253 - (_3307 * _3259)), float(_3307)) * 136.0f;\n    uv = ((_3318 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3281)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2581_fa_vsm_atlas.xy;\n    rect = float4((_3318 + 0.5f.xx) / _2581_fa_vsm_atlas.xy, (_3318 + 135.5f.xx) / _2581_fa_vsm_atlas.xy);\n    float _3352 = max(_2581_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3357;\n    if (_2581_fa_shadow_bias.x > 0.0f)\n    {\n        _3357 = _2581_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3357 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3281)) - _2581_fa_vsm_ax.w) * _2581_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3357 * (1.0f + (0.5f * b.w))) / _3352), _3263, _3352, ((_3263 * min(b.w, 3.0f)) * 0.5f) / _3352);\n    fa_vsm_fresh = float(_3245 >> 18);\n    return (_3245 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2885 = max(_2581_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2890 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2896 = sqrt(1.0f - (_2890 * _2890));\n    float _2904 = min(_2896 / max(_2890, 0.20000000298023223876953125f), 4.0f);\n    float _2909;\n    if (_2581_fa_shadow_bias.y > 0.0f)\n    {\n        _2909 = _2581_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2909 = 1.5f * _2581_fa_shadow_info[ci].x;\n    }\n    float4 _2934 = mul(float4(world + (n * (_2909 * _2896)), 1.0f), _2581_fa_shadow_mat[ci]);\n    rect = _2581_fa_shadow_rect[ci];\n    uv = _2934.xy;\n    z = 0.0f.xxxx;\n    float _2942 = _2934.x;\n    bool _2945 = _2942 < rect.x;\n    bool _2954;\n    if (!_2945)\n    {\n        _2954 = _2942 > rect.z;\n    }\n    else\n    {\n        _2954 = _2945;\n    }\n    bool _2963;\n    if (!_2954)\n    {\n        _2963 = _2934.y < rect.y;\n    }\n    else\n    {\n        _2963 = _2954;\n    }\n    bool _2972;\n    if (!_2963)\n    {\n        _2972 = _2934.y > rect.w;\n    }\n    else\n    {\n        _2972 = _2963;\n    }\n    bool _2979;\n    if (!_2972)\n    {\n        _2979 = _2934.z > 1.0f;\n    }\n    else\n    {\n        _2979 = _2972;\n    }\n    if (_2979)\n    {\n        return false;\n    }\n    float _2988;\n    if (_2581_fa_shadow_bias.x > 0.0f)\n    {\n        _2988 = _2581_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2988 = 1.5f * _2581_fa_shadow_info[ci].x;\n    }\n    z = float4(_2934.z - ((_2988 * (1.0f + (0.5f * _2904))) / _2885), _2581_fa_shadow_info[ci].x, _2885, ((_2581_fa_shadow_info[ci].x * min(_2904, 3.0f)) * 0.5f) / _2885);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2628 = fa_shadow_depth(param, param_1);\n    float _2632;\n    if (conv.x < 0.5f)\n    {\n        _2632 = _2628;\n    }\n    else\n    {\n        _2632 = (conv.y * conv.z) / (conv.z - (_2628 * (conv.z - conv.y)));\n    }\n    return _2632;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2530;\n    if (gl_FragCoord.x >= _884_fa_stereo_px.x)\n    {\n        _2530 = _884_fa_stereo_px.x;\n    }\n    else\n    {\n        _2530 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2530, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2678 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2684 = float2(cos(_2678), sin(_2678));\n    float2 dir = _2684;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2693;\n        if (k < 0.0f)\n        {\n            _2693 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2693 = k;\n        }\n        float _2716 = clamp((_2693 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2734 = sqrt((float(i) + 0.5f) * 0.0625f) * _2716;\n            float2 param_3 = uv + (dir * (_2581_fa_shadow_bias.zw * _2734));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2748 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2748 < (zr - (_2734 * plane)))\n            {\n                sum += _2748;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2776 = sum / cnt;\n        float _2786;\n        if (k < 0.0f)\n        {\n            _2786 = (-k) / max(_2776, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2786 = k;\n        }\n        fa_shadow_want = ((max(zr - _2776, 0.0f) * unit) * _2786) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2684;\n    }\n    float lit = 0.0f;\n    int _2820 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2820; i_1++)\n    {\n        float _2839 = sqrt((float(i_1) + 0.5f) / float(_2820)) * radius;\n        float2 param_7 = uv + (dir * (_2581_fa_shadow_bias.zw * _2839));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2839 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2820);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_884_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4341 = int(_2581_fa_shadow_cfg.x + 0.5f);\n    if (_4341 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4350 = _2581_fa_shadow_lcfg.y > 0.5f;\n    float _4360 = dot(world - _2581_fa_shadow_eye.xyz, _2581_fa_shadow_fwd.xyz);\n    float _4363;\n    if (_4350)\n    {\n        _4363 = _2581_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4341 - 1;\n        _4363 = fa_shadow_split_at(param);\n    }\n    if (_4360 > _4363)\n    {\n        return 1.0f;\n    }\n    int _4385 = int(_2581_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4350)\n    {\n        int _4402 = int(_2581_fa_vsm_sel.w + 0.5f);\n        float _4417 = log2(max(((_2581_fa_vsm_sel.x * _4360) + _2581_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2581_fa_vsm_sel.z;\n        int _4422 = clamp(int(floor(_4417)), 0, _4402);\n        own = _4422;\n        if (((_2581_fa_shadow_cfg.y > 0.0f) && (_4417 > 0.0f)) && (_4422 < _4402))\n        {\n            t = clamp((frac(_4417) - (1.0f - _2581_fa_shadow_cfg.y)) / _2581_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4447 = (_4385 == 2) && (own < _4402);\n        wide = _4447;\n        int _4449;\n        if (_4447)\n        {\n            _4449 = min((own + 2), _4402);\n        }\n        else\n        {\n            _4449 = own;\n        }\n        m = _4449;\n        end = _4402 + 1;\n        tries = _4402 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4465 = _4341 > 1;\n        bool _4472;\n        if (_4465)\n        {\n            _4472 = _4360 > _2581_fa_shadow_split.x;\n        }\n        else\n        {\n            _4472 = _4465;\n        }\n        if (_4472)\n        {\n            m = 1;\n        }\n        bool _4476 = _4341 > 2;\n        bool _4483;\n        if (_4476)\n        {\n            _4483 = _4360 > _2581_fa_shadow_split.y;\n        }\n        else\n        {\n            _4483 = _4476;\n        }\n        if (_4483)\n        {\n            m = 2;\n        }\n        bool _4487 = _4341 > 3;\n        bool _4494;\n        if (_4487)\n        {\n            _4494 = _4360 > _2581_fa_shadow_split.z;\n        }\n        else\n        {\n            _4494 = _4487;\n        }\n        if (_4494)\n        {\n            m = 3;\n        }\n        int _4498 = min(_4341, 4);\n        end = _4498;\n        tries = _4498;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4350)\n    {\n        pa = float4(dot(world, _2581_fa_vsm_ax.xyz), dot(world, _2581_fa_vsm_ay.xyz), dot(n, _2581_fa_vsm_ax.xyz), dot(n, _2581_fa_vsm_ay.xyz));\n        float _4534 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4540 = sqrt(1.0f - (_4534 * _4534));\n        pb = float4(dot(world, _2581_fa_vsm_az.xyz), dot(n, _2581_fa_vsm_az.xyz), _4540, min(_4540 / max(_4534, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4633;\n    int _4704;\n    float _4732;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4350)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4587 = fa_vsm_page_at(param_1, param_2);\n            float _4589 = _4587.w;\n            bool _4590 = _4589 >= 0.0f;\n            has = _4590;\n            none = (_4589 > (-1.5f)) && (!_4590);\n            if (_4590)\n            {\n                float4 param_3 = _4587;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4610 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4610;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4626 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4626;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4633 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4633 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4385;\n            float param_25 = _2581_fa_shadow_cfg.w;\n            float param_26 = _4633;\n            float _4675 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4675;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4704 = end;\n            }\n            else\n            {\n                _4704 = m + 1;\n            }\n            m = _4704;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4350)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2581_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4732 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4732 = _2581_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4751 = _2581_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4732, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4360 - (fa_shadow_split_at(param_29) - _4751)) / _4751, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4350)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4350)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4800 = max(_2581_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2581_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4360 - (_2581_fa_shadow_split.x - _4800)) / _4800, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4821;\n        if ((found + 1) < _4341)\n        {\n            _4821 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4821 = 1.0f;\n        }\n        s = lerp(s, _4821, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4993 = _884_fa_ct_b.y > 0.5f;\n    bool _4999;\n    if (_4993)\n    {\n        _4999 = _884_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4999 = _4993;\n    }\n    if (_4999)\n    {\n        float _5013 = dot(_884_fa_ct_fwd.xyz, fa_world_pos) + _884_fa_ct_fwd.w;\n        float4 _5021 = float4(fa_world_pos, 1.0f);\n        float _5027 = dot(_884_fa_ct_vpw, _5021);\n        if (_5027 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5046 = float2(dot(_884_fa_ct_vpx, _5021), dot(_884_fa_ct_vpy, _5021)) / _5027.xx;\n            float _5051 = (_5046.x * 0.5f) + 0.5f;\n            float _5055;\n            if (_884_fa_ct_a.y > 0.5f)\n            {\n                _5055 = (_5046.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5055 = 0.5f - (_5046.y * 0.5f);\n            }\n            bool _5071 = _5051 >= 0.0f;\n            bool _5077;\n            if (_5071)\n            {\n                _5077 = _5051 < 1.0f;\n            }\n            else\n            {\n                _5077 = _5071;\n            }\n            bool _5083;\n            if (_5077)\n            {\n                _5083 = _5055 >= 0.0f;\n            }\n            else\n            {\n                _5083 = _5077;\n            }\n            bool _5089;\n            if (_5083)\n            {\n                _5089 = _5055 < 1.0f;\n            }\n            else\n            {\n                _5089 = _5083;\n            }\n            if (_5089)\n            {\n                float4 _5114 = fa_screen_tex.Load(int3(clamp(int2(float2(_5051, _5055) * _884_fa_ct_a.zw), int2(0, 0), int2(_884_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _5117 = _5114.w > 0.5f;\n                bool _5133;\n                if (_5117)\n                {\n                    _5133 = abs(_5013 - _5114.x) <= (((0.00200000009499490261077880859375f * _5013) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5133 = _5117;\n                }\n                if (_5133)\n                {\n                    rt_hit = true;\n                    rt_vis = _5114.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5140 = !rt_hit;\n    bool _5147;\n    if (!_5140)\n    {\n        _5147 = _884_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5147 = _5140;\n    }\n    if (_5147)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5156 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5156;\n    }\n    if (rt_hit)\n    {\n        float _5163;\n        if (_884_fa_ct_b.z > 0.5f)\n        {\n            _5163 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5163 = rt_vis;\n        }\n        return _5163;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _5186 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _5189 = _5186.w > 0.5f;\n    bool _5199;\n    if (_5189)\n    {\n        _5199 = abs(d - _5186.x) <= tol;\n    }\n    else\n    {\n        _5199 = _5189;\n    }\n    if (_5199)\n    {\n        best = min(best, mod(floor(_5186.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3416 = int(face.y + 0.5f);\n    int _3427 = 32 >> _3416;\n    int _3430 = 32 >> ((want < _3416) ? _3416 : want);\n    int n = _3430;\n    float2 _3442 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3454 = int2(clamp(floor(_3442 * float(_3430)), 0.0f.xx, float(_3430 - 1).xx));\n    int2 page = _3454;\n    int _3472 = (((((_3427 * _3427) - (_3430 * _3430)) * 4) / 3) + (_3454.y * _3430)) + _3454.x;\n    int param = int(face.x + 0.5f) + (_3472 >> 2);\n    float4 _3482 = fa_light_texel(param);\n    int _3485 = _3472 & 3;\n    float _3489;\n    if (_3485 == 0)\n    {\n        _3489 = _3482.x;\n    }\n    else\n    {\n        float _3497;\n        if (_3485 == 1)\n        {\n            _3497 = _3482.y;\n        }\n        else\n        {\n            float _3505;\n            if (_3485 == 2)\n            {\n                _3505 = _3482.z;\n            }\n            else\n            {\n                _3505 = _3482.w;\n            }\n            _3497 = _3505;\n        }\n        _3489 = _3497;\n    }\n    if (_3489 < 0.5f)\n    {\n        return -1;\n    }\n    int _3524 = int(_3489 + 0.5f);\n    int _3528 = (_3524 >> 14) & 15;\n    int _3530 = 32 >> _3528;\n    n = _3530;\n    float _3533 = float(_3530);\n    page = int2(clamp(floor(_3442 * _3533), 0.0f.xx, float(_3530 - 1).xx));\n    int _3545 = (_3524 & 16383) - 1;\n    int _3550 = int(_2581_fa_vsm_az.w + 0.5f);\n    float _3561 = ((2.0f * face.z) * q.z) / (_3533 * 128.0f);\n    float _3566;\n    if (biases.y > 0.0f)\n    {\n        _3566 = biases.y;\n    }\n    else\n    {\n        _3566 = 1.5f * _3561;\n    }\n    float3 _3580 = q + (dq * _3566);\n    float _3588 = _3580.z;\n    int _3608 = _3545 / _3550;\n    float2 _3618 = float2(float(_3545 - (_3608 * _3550)), float(_3608)) * 136.0f;\n    uv = ((_3618 + 4.0f.xx) + clamp(((((_3580.xy / ((2.0f * face.z) * max(_3588, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2581_fa_vsm_atlas.xy;\n    rect = float4((_3618 + 0.5f.xx) / _2581_fa_vsm_atlas.xy, (_3618 + 135.5f.xx) / _2581_fa_vsm_atlas.xy);\n    float _3648;\n    if (biases.x > 0.0f)\n    {\n        _3648 = biases.x;\n    }\n    else\n    {\n        _3648 = 1.5f * _3561;\n    }\n    z = float4(_3588 - (_3648 * (1.0f + (0.5f * biases.z))), _3561, (_3561 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3524 >> 18);\n    return _3528;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3682 = _884_fa_pbr.z < 0.5f;\n    bool _3689;\n    if (!_3682)\n    {\n        _3689 = _2581_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3689 = _3682;\n    }\n    if (_3689)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2581_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3702 = fa_light_texel(param);\n    float _3703 = _3702.x;\n    if (_3703 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3712 = int(_3703 + 0.5f);\n    int param_1 = _3712;\n    float4 _3716 = fa_light_texel(param_1);\n    int param_2 = _3712 + 1;\n    float4 _3721 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3724 = _3716.y;\n    if (_3724 > 0.0f)\n    {\n        float _3741 = 1.0f - smoothstep(0.75f * _3724, _3724, length(world - _2581_fa_shadow_eye.xyz));\n        fade = _3741;\n        if (_3741 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3749 = _3716.x;\n    bool _3750 = _3749 > 2.5f;\n    int face = 0;\n    bool _3754 = _3749 > 3.5f;\n    bool _3766;\n    if (!_3754)\n    {\n        bool _3759 = !_3750;\n        bool _3765;\n        if (_3759)\n        {\n            _3765 = _3749 > 1.5f;\n        }\n        else\n        {\n            _3765 = _3759;\n        }\n        _3766 = _3765;\n    }\n    else\n    {\n        _3766 = _3754;\n    }\n    if (_3766)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3780 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3786 = sqrt(1.0f - (_3780 * _3780));\n    int _3791 = int(_3716.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3750)\n    {\n        int param_4 = _3712 + 2;\n        float4 _3810 = fa_light_texel(param_4);\n        int param_5 = (_3712 + 3) + face;\n        float4 _3817 = fa_light_texel(param_5);\n        if (_3817.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3828 = world - lpos;\n        float3 axis;\n        if (_3754)\n        {\n            int param_6 = face;\n            float3 param_7 = _3828;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3786;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3712 + 4;\n            float3 _3858 = fa_light_texel(param_12).xyz;\n            int param_13 = _3712 + 5;\n            float3 _3864 = fa_light_texel(param_13).xyz;\n            int param_14 = _3712 + 6;\n            float3 _3870 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3828, _3858), dot(_3828, _3864), dot(_3828, _3870));\n            float3 _3890 = float3(dot(n, _3858), dot(n, _3864), dot(n, _3870));\n            axis = _3890;\n            dq = _3890 * _3786;\n        }\n        planes = _3810.xy;\n        bool _3900 = q.z < _3810.x;\n        bool _3909;\n        if (!_3900)\n        {\n            _3909 = q.z > planes.y;\n        }\n        else\n        {\n            _3909 = _3900;\n        }\n        bool _3922;\n        if (!_3909)\n        {\n            _3922 = abs(q.x) > (_3810.w * q.z);\n        }\n        else\n        {\n            _3922 = _3909;\n        }\n        bool _3935;\n        if (!_3922)\n        {\n            _3935 = abs(q.y) > (_3810.w * q.z);\n        }\n        else\n        {\n            _3935 = _3922;\n        }\n        if (_3935)\n        {\n            return 1.0f;\n        }\n        float _3942 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3721.xy, min(sqrt(1.0f - (_3942 * _3942)) / max(abs(dot(n, _3828)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3817.xy, _3810.w, 0.0f);\n        int _4015 = clamp(int(floor(log2(max(max((_2581_fa_vsm_sel.x * dot(world - _2581_fa_shadow_eye.xyz, _2581_fa_shadow_fwd.xyz)) + _2581_fa_vsm_sel.y, 0.0f) / max(_3810.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3721.z)), int(_3817.z + 0.5f), 5);\n        own = _4015;\n        bool _4020 = (_3791 == 2) && (_4015 < 5);\n        wide = _4020;\n        tries = _4020 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4029 = (_3712 + 2) + (face * 6);\n        int param_15 = _4029;\n        int param_16 = _4029 + 1;\n        int param_17 = _4029 + 3;\n        float4 _4043 = fa_light_texel(param_17);\n        int param_18 = _4029 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4029 + 5;\n        float4 _4052 = fa_light_texel(param_19);\n        float _4064 = _4052.x * max(dot(_4043, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4081 = clamp(dot(n, _4043.xyz), -1.0f, 1.0f);\n        float _4100 = min(sqrt(1.0f - (_4081 * _4081)) / max(abs(dot(n, world - lpos)) / max(dot(_4043, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4103 = _3721.y;\n        float _4105;\n        if (_4103 > 0.0f)\n        {\n            _4105 = _4103;\n        }\n        else\n        {\n            _4105 = 1.5f * _4064;\n        }\n        float4 _4125 = float4(world + (n * (_4105 * _3786)), 1.0f);\n        float _4129 = dot(_4043, _4125);\n        if (_4129 < _4052.y)\n        {\n            return 1.0f;\n        }\n        float2 _4146 = float2(dot(fa_light_texel(param_15), _4125), dot(fa_light_texel(param_16), _4125)) / _4129.xx;\n        uv = _4146;\n        bool _4151 = _4146.x < rect.x;\n        bool _4160;\n        if (!_4151)\n        {\n            _4160 = uv.x > rect.z;\n        }\n        else\n        {\n            _4160 = _4151;\n        }\n        bool _4169;\n        if (!_4160)\n        {\n            _4169 = uv.y < rect.y;\n        }\n        else\n        {\n            _4169 = _4160;\n        }\n        bool _4178;\n        if (!_4169)\n        {\n            _4178 = uv.y > rect.w;\n        }\n        else\n        {\n            _4178 = _4169;\n        }\n        if (_4178)\n        {\n            return 1.0f;\n        }\n        float _4184 = _3721.x;\n        float _4186;\n        if (_4184 > 0.0f)\n        {\n            _4186 = _4184;\n        }\n        else\n        {\n            _4186 = 1.5f * _4064;\n        }\n        z = float4(_4129 - (_4186 * (1.0f + (0.5f * _4100))), _4064, (_4064 * min(_4100, 3.0f)) * 0.5f, 0.0f);\n        planes = _4052.yz;\n    }\n    float s = -1.0f;\n    int _4226;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4258;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3750)\n        {\n            if (wide)\n            {\n                _4226 = min((own + 2), 5);\n            }\n            else\n            {\n                _4226 = own;\n            }\n            int param_20 = _4226;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4247 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4247;\n            if (_4247 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4258 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4258 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3791;\n        float param_37 = _3716.w;\n        float param_38 = _4258;\n        float _4301 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4301 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4301;\n        if (_3750)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4321;\n    if (s < 0.0f)\n    {\n        _4321 = 1.0f;\n    }\n    else\n    {\n        _4321 = lerp(1.0f, s, fade);\n    }\n    return _4321;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _5219 = _884_fa_ct_b.w > 0.5f;\n    bool _5225;\n    if (_5219)\n    {\n        _5225 = _884_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5225 = _5219;\n    }\n    bool _5231;\n    if (_5225)\n    {\n        _5231 = _2581_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5231 = _5225;\n    }\n    if (_5231)\n    {\n        int param = (int(_2581_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5243 = fa_light_texel(param);\n        float _5244 = _5243.z;\n        if (_5244 > 0.5f)\n        {\n            traced = true;\n            float _5257 = dot(_884_fa_ct_fwd.xyz, world) + _884_fa_ct_fwd.w;\n            float _5263 = ((0.00200000009499490261077880859375f * _5257) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _5269 = float4(world, 1.0f);\n            float _5274 = dot(_884_fa_ct_vpw, _5269);\n            if (_5274 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5291 = float2(dot(_884_fa_ct_vpx, _5269), dot(_884_fa_ct_vpy, _5269)) / _5274.xx;\n                float _5296 = (_5291.x * 0.5f) + 0.5f;\n                float _5300;\n                if (_884_fa_ct_a.y > 0.5f)\n                {\n                    _5300 = (_5291.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5300 = 0.5f - (_5291.y * 0.5f);\n                }\n                bool _5316 = _5296 >= 0.0f;\n                bool _5322;\n                if (_5316)\n                {\n                    _5322 = _5296 < 1.0f;\n                }\n                else\n                {\n                    _5322 = _5316;\n                }\n                bool _5328;\n                if (_5322)\n                {\n                    _5328 = _5300 >= 0.0f;\n                }\n                else\n                {\n                    _5328 = _5322;\n                }\n                bool _5334;\n                if (_5328)\n                {\n                    _5334 = _5300 < 1.0f;\n                }\n                else\n                {\n                    _5334 = _5328;\n                }\n                if (_5334)\n                {\n                    int2 _5341 = int2(_884_fa_ct_a.zw);\n                    int2 _5352 = clamp(int2(float2(_5296, _5300) * _884_fa_ct_a.zw), int2(0, 0), _5341 - int2(1, 1));\n                    float _5356;\n                    if (_5244 < 1.5f)\n                    {\n                        _5356 = 1.0f;\n                    }\n                    else\n                    {\n                        _5356 = (_5244 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5371 = fa_screen_tex.Load(int3(_5352, 0));\n                    bool _5374 = _5371.w > 0.5f;\n                    bool _5384;\n                    if (_5374)\n                    {\n                        _5384 = abs(_5257 - _5371.x) <= _5263;\n                    }\n                    else\n                    {\n                        _5384 = _5374;\n                    }\n                    if (_5384)\n                    {\n                        best = mod(floor(_5371.z / _5356), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5352 + int2(-1, -1);\n                        int2 param_2 = _5341;\n                        float param_3 = _5257;\n                        float param_4 = _5263;\n                        float param_5 = _5356;\n                        float param_6 = best;\n                        float _5409 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5409;\n                        int2 param_7 = _5352 + int2(0, -1);\n                        int2 param_8 = _5341;\n                        float param_9 = _5257;\n                        float param_10 = _5263;\n                        float param_11 = _5356;\n                        float param_12 = _5409;\n                        float _5424 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5424;\n                        int2 param_13 = _5352 + int2(1, -1);\n                        int2 param_14 = _5341;\n                        float param_15 = _5257;\n                        float param_16 = _5263;\n                        float param_17 = _5356;\n                        float param_18 = _5424;\n                        float _5439 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5439;\n                        int2 param_19 = _5352 + int2(-1, 0);\n                        int2 param_20 = _5341;\n                        float param_21 = _5257;\n                        float param_22 = _5263;\n                        float param_23 = _5356;\n                        float param_24 = _5439;\n                        float _5454 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5454;\n                        int2 param_25 = _5352 + int2(1, 0);\n                        int2 param_26 = _5341;\n                        float param_27 = _5257;\n                        float param_28 = _5263;\n                        float param_29 = _5356;\n                        float param_30 = _5454;\n                        float _5469 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5469;\n                        int2 param_31 = _5352 + int2(-1, 1);\n                        int2 param_32 = _5341;\n                        float param_33 = _5257;\n                        float param_34 = _5263;\n                        float param_35 = _5356;\n                        float param_36 = _5469;\n                        float _5484 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5484;\n                        int2 param_37 = _5352 + int2(0, 1);\n                        int2 param_38 = _5341;\n                        float param_39 = _5257;\n                        float param_40 = _5263;\n                        float param_41 = _5356;\n                        float param_42 = _5484;\n                        float _5499 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5499;\n                        int2 param_43 = _5352 + int2(1, 1);\n                        int2 param_44 = _5341;\n                        float param_45 = _5257;\n                        float param_46 = _5263;\n                        float param_47 = _5356;\n                        float param_48 = _5499;\n                        float _5514 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5514;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5517 = !traced;\n    bool _5524;\n    if (!_5517)\n    {\n        _5524 = _884_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5524 = _5517;\n    }\n    if (_5524)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5537 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5537;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _7669 = _884_fa_ct_a.x < 0.5f;\n    bool _7676;\n    if (!_7669)\n    {\n        _7676 = _2581_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _7676 = _7669;\n    }\n    if (_7676)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2581_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _7689 = fa_light_texel(param);\n    float _7690 = _7689.y;\n    float len = _7690;\n    if (_7690 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _7700 = _884_fa_stereo_px.x > 0.0f;\n    bool _7708;\n    if (_7700)\n    {\n        _7708 = gl_FragCoord.x >= _884_fa_stereo_px.x;\n    }\n    else\n    {\n        _7708 = _7700;\n    }\n    float4 _7709;\n    if (_7708)\n    {\n        _7709 = _884_fa_camera_pos_r;\n    }\n    else\n    {\n        _7709 = _884_fa_camera_pos;\n    }\n    float _7720 = length(world - _7709.xyz);\n    float _7729 = 1.0f - smoothstep(0.5f * _884_fa_ct_b.x, _884_fa_ct_b.x, _7720);\n    if (_7729 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _7735 = len;\n    float _7738 = min(_7735, 0.89999997615814208984375f * dist);\n    len = _7738;\n    float _7743 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _7720);\n    float _7748 = _7743 + (0.5f * _7738);\n    float3 _7754 = world + (gn * _7743);\n    float _7756 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _7817;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7771 = (float(k) + _7756) * 0.083333335816860198974609375f;\n        float3 _7779 = _7754 + (l * (_7771 * len));\n        float4 _7785 = float4(_7779, 1.0f);\n        float _7790 = dot(_884_fa_ct_vpw, _7785);\n        if (_7790 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _7808 = float2(dot(_884_fa_ct_vpx, _7785), dot(_884_fa_ct_vpy, _7785)) / _7790.xx;\n        float _7812 = _7808.x * 0.5f;\n        float _7813 = _7812 + 0.5f;\n        if (_884_fa_ct_a.y > 0.5f)\n        {\n            _7817 = (_7808.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7817 = 0.5f - (_7808.y * 0.5f);\n        }\n        bool _7833 = _7813 < 0.0f;\n        bool _7840;\n        if (!_7833)\n        {\n            _7840 = _7813 >= 1.0f;\n        }\n        else\n        {\n            _7840 = _7833;\n        }\n        bool _7847;\n        if (!_7840)\n        {\n            _7847 = _7817 < 0.0f;\n        }\n        else\n        {\n            _7847 = _7840;\n        }\n        bool _7854;\n        if (!_7847)\n        {\n            _7854 = _7817 >= 1.0f;\n        }\n        else\n        {\n            _7854 = _7847;\n        }\n        if (_7854)\n        {\n            break;\n        }\n        float4 _7878 = fa_screen_tex.Load(int3(clamp(int2(float2(_7813, _7817) * _884_fa_ct_a.zw), int2(0, 0), int2(_884_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_7878.w < 0.5f)\n        {\n            continue;\n        }\n        float _7896 = (dot(_884_fa_ct_fwd.xyz, _7779) + _884_fa_ct_fwd.w) - _7878.x;\n        if ((_7896 > _7743) && (_7896 < _7748))\n        {\n            occ = max(occ, (1.0f - (_7771 * _7771)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_7813, 0.5f - _7812), min(_7817, 1.0f - _7817))));\n        }\n    }\n    return 1.0f - (occ * _7729);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _8557 = fa_baked_keep(param);\n    if (_8557 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _14192 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _14192;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8583 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _14194 = _8583.color;\n    float _14195 = _8583.attenuation;\n    float _14196 = _8583.shadow;\n    bool _8587 = shadow_always || fa_light_is_area;\n    bool _8594;\n    if (!_8587)\n    {\n        _8594 = _2581_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _8594 = _8587;\n    }\n    bool _8603;\n    if (!_8594)\n    {\n        _8603 = dot(seen, _8583.direction) > 0.0f;\n    }\n    else\n    {\n        _8603 = _8594;\n    }\n    bool _8612;\n    if (!_8603)\n    {\n        _8612 = dot(coat, _8583.direction) > 0.0f;\n    }\n    else\n    {\n        _8612 = _8603;\n    }\n    bool _8619;\n    if (_8612)\n    {\n        _8619 = _8583.type == 0;\n    }\n    else\n    {\n        _8619 = _8612;\n    }\n    if (_8619 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8583.direction;\n        float _8630 = fa_shadow_factor(param_5, param_6);\n        _14196 = _8630;\n        _14194 *= _8630;\n    }\n    else\n    {\n        bool _8645;\n        if (_8612)\n        {\n            _8645 = _8583.type != 0;\n        }\n        else\n        {\n            _8645 = _8612;\n        }\n        bool _8651;\n        if (_8645)\n        {\n            _8651 = _14195 > 0.0f;\n        }\n        else\n        {\n            _8651 = _8645;\n        }\n        if (_8651)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8583.direction;\n            float _8670 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _14196 = _8670;\n            _14194 *= _8670;\n        }\n    }\n    bool _8684;\n    if (_8612)\n    {\n        _8684 = _884_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _8684 = _8612;\n    }\n    bool _8690;\n    if (_8684)\n    {\n        _8690 = _14195 > 0.0f;\n    }\n    else\n    {\n        _8690 = _8684;\n    }\n    if (_8690)\n    {\n        float _8697;\n        if (_8583.type == 0)\n        {\n            _8697 = 1000000000.0f;\n        }\n        else\n        {\n            _8697 = _8583._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8583.direction;\n        float param_18 = _8697;\n        float _8715 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _14196 *= _8715;\n        _14194 *= _8715;\n    }\n    float _8728 = _14195;\n    float _8729 = _8728 * _8557;\n    _14195 = _8729;\n    float3 _8733 = _14194;\n    float3 _8734 = _8733 * _8557;\n    _14194 = _8734;\n    LightSample _14211 = { _8583.direction, _8734, _8729, _14196, _8583._distance, _8583.type };\n    return _14211;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _8805 = v - (n * dot(v, n));\n    float3 t = _8805;\n    float _8809 = dot(_8805, _8805);\n    float l2 = _8809;\n    if (_8809 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _8819;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _8819 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _8819 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _8819;\n        l2 = dot(_8819, _8819);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _9206;\n    if ((j == 0) || (j == 7))\n    {\n        _9206 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9216;\n        if ((j == 3) || (j == 4))\n        {\n            _9216 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9216 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9206 = _9216;\n    }\n    float _9237;\n    if ((j == 1) || (j == 2))\n    {\n        _9237 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9246;\n        if ((j == 5) || (j == 6))\n        {\n            _9246 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9246 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9237 = _9246;\n    }\n    return (pc + (ex * _9206)) + (ey * _9237);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _8854 = dot(a, a);\n    float _8858 = dot(b, b);\n    if ((_8854 < 1.0000000195414813782625560981111e-24f) || (_8858 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8872 = a * rsqrt(_8854);\n    float3 _8877 = b * rsqrt(_8858);\n    float _8881 = dot(_8872, _8877);\n    float _8884 = abs(_8881);\n    float g = (((((((((((0.0416471660137176513671875f * _8884) - 0.1924748718738555908203125f) * _8884) + 0.4179156124591827392578125f) * _8884) - 0.616057217121124267578125f) * _8884) + 0.777722418308258056640625f) * _8884) - 0.999542415142059326171875f) * _8884) + 1.570791721343994140625f;\n    if (_8881 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_8881 * _8881), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_8872, _8877) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _8941 = a.z > 0.0f;\n    bool _8945 = b.z > 0.0f;\n    if (_8941 && _8945)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8941 != _8945)\n        {\n            float3 _8980 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8980.z = 0.0f;\n            if (_8941)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _8980;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8980;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _8980;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8980;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _9029 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9055 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9081 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9107 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _9029;\n    float3 param_1 = _9055;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9055;\n    float3 param_7 = _9081;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9081;\n    float3 param_13 = _9107;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9107;\n    float3 param_19 = _9029;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _9275 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _9293;\n    for (int k = 0; k < (2 * _9275); k++)\n    {\n        bool _9290 = k >= _9275;\n        if (_9290)\n        {\n            _9293 = k - _9275;\n        }\n        else\n        {\n            _9293 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9275 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9339 = 2 * _9293;\n            int param_4 = _9339 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9339 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9339 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _9376 = _9290.xxxx;\n        float4 param_16 = float4(_9376.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _9376.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _9376.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _9376.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9387 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9290)\n        {\n            float2 _14518 = sum;\n            _14518.y = _14518.y + _9387;\n            sum = _14518;\n        }\n        else\n        {\n            float2 _14521 = sum;\n            _14521.x = _14521.x + _9387;\n            sum = _14521;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9411 = fa_light_base(param);\n    int param_1 = _9411;\n    int param_2 = _9411 + 1;\n    int param_3 = _9411 + 2;\n    int param_4 = _9411 + 4;\n    float4 _9433 = fa_light_texel(param_4);\n    int param_5 = _9411 + 5;\n    float4 _9438 = fa_light_texel(param_5);\n    int param_6 = _9411 + 6;\n    float4 _9443 = fa_light_texel(param_6);\n    float _9444 = _9443.w;\n    float3 _9449 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9451 = _9444 < 1.5f;\n    bool _9458;\n    if (_9451)\n    {\n        _9458 = dot(normalize(fa_light_texel(param_3).xyz), _9449) >= 0.0f;\n    }\n    else\n    {\n        _9458 = _9451;\n    }\n    if (_9458)\n    {\n        return 0.0f.xxx;\n    }\n    bool _9467 = (_9444 > 0.5f) && _9451;\n    float _9471 = _9467 ? 1.0539000034332275390625f : 1.0f;\n    float3 _9474 = _9433.xyz;\n    float _9476 = _9433.w;\n    float3 _9482 = _9438.xyz;\n    float _9484 = _9438.w;\n    float3 up = _9482 * (_9484 * _9471);\n    float _9490;\n    if (_9467)\n    {\n        _9490 = (3.1415927410125732421875f * _9476) * _9476;\n    }\n    else\n    {\n        _9490 = (4.0f * _9476) * _9484;\n    }\n    if (_9444 > 1.5f)\n    {\n        float3 _9516 = cross(_9474, -_9449);\n        float3 perp = _9516;\n        float _9520 = dot(_9516, _9516);\n        float3 _9523;\n        if (_9520 > 1.0000000133514319600180897396058e-10f)\n        {\n            _9523 = perp * rsqrt(_9520);\n        }\n        else\n        {\n            _9523 = _9482;\n        }\n        perp = _9523;\n        up = _9523 * _9484;\n    }\n    float _9544 = max(_9490, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _9554 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _9554;\n    float3 param_10 = n;\n    float3 param_11 = _9449;\n    float3 param_12 = _9554;\n    float3 param_13 = n;\n    float3 param_14 = _9474 * (_9476 * _9471);\n    float3 param_15 = _9554;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _9585 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _9585;\n    float2 param_21 = _9585 + float2(64.0f, 0.0f);\n    float4 _9595 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9444;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _9607 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9607.x) + (((f0 * _9595.x) + ((f90.xxx - f0) * _9595.y)) * _9607.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_9449, _9449)) + _9544) / _9544) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7280 = 1.0f / alpha;\n    return ((2.0f + _7280) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _7280)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _7315 = max(dot(L.nc, l), 0.0f);\n    float _7321 = max(dot(L.nc, h), 0.0f);\n    float _7330 = ((_7321 * _7321) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _7330) * _7330)) * (0.5f / max(lerp((2.0f * _7315) * L.coat_ndv, _7315 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _7315)) * _7315;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _9644;\n    if (L.sheen_on)\n    {\n        _9644 = L.sheen_scale;\n    }\n    else\n    {\n        _9644 = 1.0f;\n    }\n    float3 result = base * (L.keep * _9644);\n    float3 _9657 = normalize(l + v);\n    int param = li;\n    float3 _9668 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _9677 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _9657), 0.0f);\n        float param_3 = _9677;\n        float param_4 = ndv;\n        result += ((L.sheen * _9668) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _9677)) * _9677) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _9657;\n        float param_8 = max(dot(v, _9657), 0.0f);\n        result += (_9668 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7183 = tdh / at;\n    float _7187 = bdh / ab;\n    float _7199 = ((_7183 * _7183) + (_7187 * _7187)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _7199) * _7199);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _7383 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _7387 = max(_7383 * 0.25f, 1.0f);\n    float _7409 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7413 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _7409) * pow(sqrt(max(1.0f - (_7409 * _7409), 0.0f)), _7383)) * (_7383 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _7413) * pow(sqrt(max(1.0f - (_7413 * _7413), 0.0f)), _7387)) * (_7387 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7460 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _7473 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7539 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _7539) * _7539);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_7473 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7460);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7473;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_7473 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7460, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _7460));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6447 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6450 = _6447.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6450 * _6450, exp2((-9.27999973297119140625f) * ndv)) * _6450) + _6447.y)) + _6447.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5882 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5889 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5896 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5902 = dot(bx.xyz, d);\n    float _5906 = dot(by.xyz, d);\n    float _5910 = dot(bz.xyz, d);\n    float _5916;\n    if (_5902 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5916 = (1.0f - _5882) / _5902;\n    }\n    else\n    {\n        float _5930;\n        if (_5902 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5930 = ((-1.0f) - _5882) / _5902;\n        }\n        else\n        {\n            _5930 = 1000000015047466219876688855040.0f;\n        }\n        _5916 = _5930;\n    }\n    float tx = _5916;\n    float _5947;\n    if (_5906 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5947 = (1.0f - _5889) / _5906;\n    }\n    else\n    {\n        float _5960;\n        if (_5906 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5960 = ((-1.0f) - _5889) / _5906;\n        }\n        else\n        {\n            _5960 = 1000000015047466219876688855040.0f;\n        }\n        _5947 = _5960;\n    }\n    float ty = _5947;\n    float _5976;\n    if (_5910 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5976 = (1.0f - _5896) / _5910;\n    }\n    else\n    {\n        float _5989;\n        if (_5910 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5989 = ((-1.0f) - _5896) / _5910;\n        }\n        else\n        {\n            _5989 = 1000000015047466219876688855040.0f;\n        }\n        _5976 = _5989;\n    }\n    float _6001 = tx;\n    float _6004 = (_6001 > 0.0f) ? _6001 : 1000000015047466219876688855040.0f;\n    tx = _6004;\n    float _6005 = ty;\n    float _6008 = (_6005 > 0.0f) ? _6005 : 1000000015047466219876688855040.0f;\n    ty = _6008;\n    float _6018 = min(_6004, min(_6008, (_5976 > 0.0f) ? _5976 : 1000000015047466219876688855040.0f));\n    if (_6018 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6034 = (fa_world_pos + (d * _6018)) - posw.xyz;\n    float3 _6039;\n    if (dot(_6034, _6034) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6039 = normalize(_6034);\n    }\n    else\n    {\n        _6039 = d;\n    }\n    return _6039;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5715;\n    if (lv == 0)\n    {\n        _5715 = 0.0f;\n    }\n    else\n    {\n        _5715 = res + 2.0f;\n    }\n    float _5725;\n    if (lv == 0)\n    {\n        _5725 = 0.0f;\n    }\n    else\n    {\n        _5725 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5715, _5725)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5771;\n    if (res > 64.5f)\n    {\n        _5771 = 5.0f;\n    }\n    else\n    {\n        _5771 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5786 = clamp(rough, 0.0f, 1.0f) * (_5771 - 1.0f);\n    int _5793 = int(min(floor(_5786), _5771 - 2.0f));\n    float _5798 = _5786 - float(_5793);\n    float3 param = d;\n    float2 _5802 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5793;\n    float2 param_4 = _5802;\n    float3 _5812 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5798 < 0.00200000009499490261077880859375f)\n    {\n        return _5812;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5793 + 1;\n    float2 param_8 = _5802;\n    return lerp(_5812, fa_probe_level(param_5, param_6, param_7, param_8), _5798.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6065 = (1.0f - _884_fa_rpa_tile.w) - _884_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6069 = _6065 > 0.0005000000237487256526947021484375f;\n    bool _6075;\n    if (_6069)\n    {\n        _6075 = _884_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6075 = _6069;\n    }\n    if (_6075)\n    {\n        float _6081 = rough * rough;\n        float _6110 = 0.60000002384185791015625f * _6081;\n        outc = lerp(lerp(_884_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_884_fa_env_horizon.xyz, _884_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6081)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6110, 0.0500000007450580596923828125f + _6110, d.y).xxx), ((_884_fa_env_sky.xyz + _884_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6081 * 0.60000002384185791015625f).xxx) * _6065;\n    }\n    float4 _6174;\n    float4 _6195;\n    float4 _6209;\n    float4 _6223;\n    float4 _6237;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _884_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6065;\n        bool _6164;\n        if (_6069)\n        {\n            _6164 = _884_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6164 = _6069;\n        }\n        bool run = _6164;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6174 = _884_fa_rpa_tile;\n            }\n            else\n            {\n                _6174 = _884_fa_rpb_tile;\n            }\n            origin = _6174.xy;\n            res = _6174.z;\n            wgt = _6174.w;\n            run = _6174.w > 0.0f;\n            if (t == 1)\n            {\n                _6195 = _884_fa_rpa_pos;\n            }\n            else\n            {\n                _6195 = _884_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6209 = _884_fa_rpa_bx;\n            }\n            else\n            {\n                _6209 = _884_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6223 = _884_fa_rpa_by;\n            }\n            else\n            {\n                _6223 = _884_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6237 = _884_fa_rpa_bz;\n            }\n            else\n            {\n                _6237 = _884_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6195;\n                float4 param_2 = _6209;\n                float4 param_3 = _6223;\n                float4 param_4 = _6237;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _7003 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7003, _7003) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_7003), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _7031;\n            if (L.aniso >= 0.0f)\n            {\n                _7031 = L.b;\n            }\n            else\n            {\n                _7031 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_7031, v), _7031), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7062 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7062.x) + (L.f90.xxx * _7062.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7132 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7132.x) + _7132.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(float3 n, float roughness)\n{\n    float _12491 = fa_pv_cover * smoothstep(0.20000000298023223876953125f, 0.699999988079071044921875f, roughness);\n    if (!(_12491 > 0.0f))\n    {\n        return 1.0f;\n    }\n    float3 param = n;\n    return lerp(1.0f, clamp((dot(fa_pv_light, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) / fa_pv_cover) / max(dot(fa_ambient_light(param), float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f), _12491);\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_884_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_884_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _7999 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _8003 = fa_xm_origin(param_1);\n    float2 _8009 = (uv * _7999) - 0.5f.xx;\n    float2 _8012 = frac(_8009);\n    float2 _8015 = floor(_8009);\n    float2 param_2 = _7999;\n    float2 param_3 = _8003;\n    float2 param_4 = _8015;\n    float2 param_5 = _7999;\n    float2 param_6 = _8003;\n    float2 param_7 = _8015 + float2(1.0f, 0.0f);\n    float2 param_8 = _7999;\n    float2 param_9 = _8003;\n    float2 param_10 = _8015 + float2(0.0f, 1.0f);\n    float2 param_11 = _7999;\n    float2 param_12 = _8003;\n    float2 param_13 = _8015 + 1.0f.xx;\n    float3 _8057 = _8012.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8057), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8057), _8012.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _8076 = max(_884_fa_tr_b.w - 1.0f, 0.0f);\n    float _8080 = clamp(lod, 0.0f, _8076);\n    int _8084 = int(floor(_8080));\n    int param = _8084;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _8094 = float(_8084);\n    float _8095 = _8080 - _8094;\n    bool _8097 = _8095 > 0.001000000047497451305389404296875f;\n    bool _8104;\n    if (_8097)\n    {\n        _8104 = _8094 < _8076;\n    }\n    else\n    {\n        _8104 = _8097;\n    }\n    if (_8104)\n    {\n        int param_2 = _8084 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _8095.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _8130 = fa_env_brdf(param, param_1);\n    float3 _8154 = ((1.0f.xxx - clamp((f0 * _8130.x) + (f90.xxx * _8130.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _8154;\n    float _8160 = max(s.thickness, 0.0f);\n    bool _8165 = _8160 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _8165)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _8160);\n    }\n    bool _8190 = _884_fa_tr_a.w > 1.5f;\n    bool _8196;\n    if (_8190)\n    {\n        _8196 = _884_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _8196 = _8190;\n    }\n    bool _8203;\n    if (!_8196)\n    {\n        _8203 = _884_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _8203 = _8196;\n    }\n    if (_8203)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _8218 = float4(fa_world_pos, 1.0f);\n    float _8223 = dot(_884_fa_ct_vpw, _8218);\n    float2 uv0 = 0.5f.xx;\n    if (_8223 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _8241 = float2(dot(_884_fa_ct_vpx, _8218), dot(_884_fa_ct_vpy, _8218)) / _8223.xx;\n        float _8249;\n        if (_884_fa_ct_a.y > 0.5f)\n        {\n            _8249 = (_8241.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8249 = 0.5f - (_8241.y * 0.5f);\n        }\n        uv0 = float2((_8241.x * 0.5f) + 0.5f, _8249);\n    }\n    if (_884_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _8270 = fa_xm_size(param_2);\n        float2 _8278 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _8270);\n        if (fa_screen_tex.Load(int3(int2(_8278), 0)).w > 0.5f)\n        {\n            int _8298 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8321 = abs(dx) > _8298;\n                    bool _8329;\n                    if (!_8321)\n                    {\n                        _8329 = abs(dy) > _8298;\n                    }\n                    else\n                    {\n                        _8329 = _8321;\n                    }\n                    if (_8329)\n                    {\n                        continue;\n                    }\n                    float4 _8350 = fa_screen_tex.Load(int3(int2(clamp(_8278 + float2(float(dx), float(dy)), 0.0f.xx, _8270 - 1.0f.xx)), 0));\n                    if (_8350.w > 0.5f)\n                    {\n                        acc += _8350.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _8154 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_8165)\n    {\n        float4 _8398 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _8160), 1.0f);\n        float _8403 = dot(_884_fa_ct_vpw, _8398);\n        uv = 0.5f.xx;\n        if (_8403 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _8420 = float2(dot(_884_fa_ct_vpx, _8398), dot(_884_fa_ct_vpy, _8398)) / _8403.xx;\n            float _8428;\n            if (_884_fa_ct_a.y > 0.5f)\n            {\n                _8428 = (_8420.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _8428 = 0.5f - (_8420.y * 0.5f);\n            }\n            uv = float2((_8420.x * 0.5f) + 0.5f, _8428);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_884_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2581_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2581_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4865 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4868;\n            if (_4865 == 0)\n            {\n                _4868 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4876;\n                if (_4865 == 1)\n                {\n                    _4876 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4884;\n                    if (_4865 == 2)\n                    {\n                        _4884 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4892;\n                        if (_4865 == 3)\n                        {\n                            _4892 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4902 = (_4865 == 4).xxx;\n                            _4892 = float3(_4902.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4902.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4902.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4884 = _4892;\n                    }\n                    _4876 = _4884;\n                }\n                _4868 = _4876;\n            }\n            paint = lerp(_4868, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4924 = int(_2581_fa_shadow_cfg.x + 0.5f);\n    float _4934 = dot(world - _2581_fa_shadow_eye.xyz, _2581_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4937 = _4924 > 0;\n    bool _4946;\n    if (_4937)\n    {\n        int param = _4924 - 1;\n        _4946 = _4934 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4946 = _4937;\n    }\n    if (_4946)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4950 = _4924 > 1;\n        bool _4957;\n        if (_4950)\n        {\n            _4957 = _4934 > _2581_fa_shadow_split.x;\n        }\n        else\n        {\n            _4957 = _4950;\n        }\n        if (_4957)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4961 = _4924 > 2;\n        bool _4968;\n        if (_4961)\n        {\n            _4968 = _4934 > _2581_fa_shadow_split.y;\n        }\n        else\n        {\n            _4968 = _4961;\n        }\n        if (_4968)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4972 = _4924 > 3;\n        bool _4979;\n        if (_4972)\n        {\n            _4979 = _4934 > _2581_fa_shadow_split.z;\n        }\n        else\n        {\n            _4979 = _4972;\n        }\n        if (_4979)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_884_fa_gi_px.w < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _12543 = int(fa_pv_info.x + 0.5f);\n    float3 _12547;\n    if (_12543 == 0)\n    {\n        _12547 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _12554;\n        if (_12543 == 1)\n        {\n            _12554 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _12564 = (_12543 == 2).xxx;\n            _12554 = float3(_12564.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _12564.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _12564.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _12547 = _12554;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _12547 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _9815 = int2(frag) & int2(3, 3);\n    int _9818 = _9815.x;\n    int _9821 = _9815.y;\n    int _9822 = _9821 & 1;\n    int _9835 = _9821 >> 1;\n    return (float((4 * ((2 * ((_9818 & 1) ^ _9822)) + _9822)) + ((2 * ((_9818 >> 1) ^ _9835)) + _9835)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _9858 = _884_fa_retro.z > 0.5f;\n    if (_9858)\n    {\n        float3 param = c;\n        float3 _9863 = fa_linear_to_srgb(param);\n        c = _9863;\n    }\n    float _9868 = exp2(_884_fa_retro.x) - 1.0f;\n    float _9873;\n    if (_884_fa_retro.y > 0.5f)\n    {\n        float _9883;\n        if (gl_FragCoord.x >= _884_fa_stereo_px.x)\n        {\n            _9883 = _884_fa_stereo_px.x;\n        }\n        else\n        {\n            _9883 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_9883, 0.0f);\n        _9873 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9873 = 0.5f;\n    }\n    c = floor((c * _9868) + _9873.xxx) / _9868.xxx;\n    if (_9858)\n    {\n        float3 param_2 = c;\n        float3 _9913 = fa_srgb_to_linear(param_2);\n        c = _9913;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _13715 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _13715 = -_13715;\n    }\n    float2 param = fa_uv;\n    float2 _12796 = fa_retro_uv(param);\n    bool _12803 = _884_fa_stereo_px.x > 0.0f;\n    bool _12811;\n    if (_12803)\n    {\n        _12811 = gl_FragCoord.x >= _884_fa_stereo_px.x;\n    }\n    else\n    {\n        _12811 = _12803;\n    }\n    float4 _12812;\n    if (_12811)\n    {\n        _12812 = _884_fa_camera_pos_r;\n    }\n    else\n    {\n        _12812 = _884_fa_camera_pos;\n    }\n    float3 _12824 = normalize(_12812.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _13728 = { fa_world_pos, _13715, fa_world_tangent, _12796, fa_vertex_color, _12824, gl_FrontFacing };\n    SurfaceInput param_2 = _13728;\n    Surface _12832 = fa_standard_surface(param_2);\n    float3 _13746 = _12832.albedo;\n    float _13747 = _12832.alpha;\n    float3 _13748 = _12832.normal;\n    float _13749 = _12832.metallic;\n    float _13750 = _12832.roughness;\n    float _13751 = _12832.occlusion;\n    float3 _13752 = _12832.emission;\n    float _13753 = _12832.clearcoat;\n    float _13754 = _12832.clearcoat_roughness;\n    float3 _13755 = _12832.sheen_color;\n    float _13756 = _12832.sheen_roughness;\n    float _13757 = _12832.anisotropy;\n    float _13758 = _12832.anisotropy_rotation;\n    float _13759 = _12832.specular;\n    float _13760 = _12832.ior;\n    float3 _13761 = _12832.specular_color;\n    float _13762 = _12832.transmission;\n    float _13763 = _12832.thickness;\n    float3 _13764 = _12832.attenuation_color;\n    float _13765 = _12832.attenuation_distance;\n    float _13766 = _12832.hair;\n    float _13767 = _12832.hair_shift;\n    float _13768 = _12832.hair_secondary_shift;\n    float3 _13769 = _12832.hair_secondary_color;\n    float _13770 = _12832.hair_wrap;\n    float2 _13771 = _12832.hair_flow;\n    SurfaceInput _13736 = { fa_world_pos, _13715, fa_world_tangent, _12796, fa_vertex_color, _12824, gl_FrontFacing };\n    SurfaceInput param_3 = _13736;\n    Surface param_4 = _12832;\n    surface(param_3, param_4);\n    _13746 = param_4.albedo;\n    _13747 = param_4.alpha;\n    _13748 = param_4.normal;\n    _13749 = param_4.metallic;\n    _13750 = param_4.roughness;\n    _13751 = param_4.occlusion;\n    _13752 = param_4.emission;\n    _13753 = param_4.clearcoat;\n    _13754 = param_4.clearcoat_roughness;\n    _13755 = param_4.sheen_color;\n    _13756 = param_4.sheen_roughness;\n    _13757 = param_4.anisotropy;\n    _13758 = param_4.anisotropy_rotation;\n    _13759 = param_4.specular;\n    _13760 = param_4.ior;\n    _13761 = param_4.specular_color;\n    _13762 = param_4.transmission;\n    _13763 = param_4.thickness;\n    _13764 = param_4.attenuation_color;\n    _13765 = param_4.attenuation_distance;\n    _13766 = param_4.hair;\n    _13767 = param_4.hair_shift;\n    _13768 = param_4.hair_secondary_shift;\n    _13769 = param_4.hair_secondary_color;\n    _13770 = param_4.hair_wrap;\n    _13771 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _13715;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _13746 = param_7;\n    _13748 = param_8;\n    if (_884_fa_emissive.w < 0.5f)\n    {\n        Surface _13877 = { _13746, _13747, _13748, _13749, _13750, _13751, _13752, _13753, _13754, _13755, _13756, _13757, _13758, _13759, _13760, _13761, _13762, _13763, _13764, _13765, _13766, _13767, _13768, _13769, _13770, _13771 };\n        Surface param_9 = _13877;\n        float3 param_10 = _13715;\n        fa_apply_weather(param_9, param_10);\n        _13746 = param_9.albedo;\n        _13747 = param_9.alpha;\n        _13748 = param_9.normal;\n        _13749 = param_9.metallic;\n        _13750 = param_9.roughness;\n        _13751 = param_9.occlusion;\n        _13752 = param_9.emission;\n        _13753 = param_9.clearcoat;\n        _13754 = param_9.clearcoat_roughness;\n        _13755 = param_9.sheen_color;\n        _13756 = param_9.sheen_roughness;\n        _13757 = param_9.anisotropy;\n        _13758 = param_9.anisotropy_rotation;\n        _13759 = param_9.specular;\n        _13760 = param_9.ior;\n        _13761 = param_9.specular_color;\n        _13762 = param_9.transmission;\n        _13763 = param_9.thickness;\n        _13764 = param_9.attenuation_color;\n        _13765 = param_9.attenuation_distance;\n        _13766 = param_9.hair;\n        _13767 = param_9.hair_shift;\n        _13768 = param_9.hair_secondary_shift;\n        _13769 = param_9.hair_secondary_color;\n        _13770 = param_9.hair_wrap;\n        _13771 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_884_fa_emissive.w > 0.5f)\n    {\n        result = _13746;\n    }\n    else\n    {\n        float3 _12884 = normalize(_13748);\n        bool _12890 = _884_fa_gi_px.z > 0.5f;\n        bool _12896;\n        if (_12890)\n        {\n            _12896 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _12896 = _12890;\n        }\n        if (_12896)\n        {\n            float3 param_11 = _12884;\n            float3 param_12 = _12824;\n            fa_pv_apply(param_11, param_12);\n        }\n        float _12907 = clamp(_13749, 0.0f, 1.0f);\n        float _12911 = clamp(_13750, 0.0500000007450580596923828125f, 1.0f);\n        float _12915 = _12911 * _12911;\n        float _12919 = _12915 * _12915;\n        float _12924 = max(dot(_12884, _12824), 9.9999997473787516355514526367188e-05f);\n        float _12930 = 1.0f - _12907;\n        float _12931 = clamp(_13762, 0.0f, 1.0f) * _12930;\n        float3 _12940 = (_13746 * _12930) * (1.0f - _12931);\n        float3 _12947 = lerp(0.039999999105930328369140625f.xxx, _13746, _12907.xxx);\n        float3 f0 = _12947;\n        SurfaceInput _13744 = { fa_world_pos, _13715, fa_world_tangent, _12796, fa_vertex_color, _12824, gl_FrontFacing };\n        SurfaceInput param_13 = _13744;\n        Surface _13930 = { _13746, _13747, _13748, _13749, _13750, _13751, _13752, _13753, _13754, _13755, _13756, _13757, _13758, _13759, _13760, _13761, _13762, _13763, _13764, _13765, _13766, _13767, _13768, _13769, _13770, _13771 };\n        Surface param_14 = _13930;\n        float3 param_15 = _12884;\n        float3 param_16 = _12824;\n        float param_17 = _12907;\n        float param_18 = _12911;\n        float3 param_19 = _12947;\n        FaLayers _12963 = fa_layers_setup(param_13, param_14, param_15, param_16, param_17, param_18, param_19);\n        f0 = param_19;\n        float3 param_20 = _12884;\n        float3 lit = (fa_indirect_diffuse(param_20) * _12940) * _13751;\n        if (_12963.on)\n        {\n            lit *= _12963.base_scale;\n        }\n        int _12985 = fa_cl_ndir + fa_cl_local;\n        float3 _13038;\n        float _13109;\n        for (int ln = 0; ln < _12985; ln++)\n        {\n            int param_21 = ln;\n            int _12998 = fa_cl_light(param_21);\n            int param_22 = _12998;\n            if (fa_baked_keep(param_22) <= 0.0f)\n            {\n                continue;\n            }\n            float3 sgn = _13715;\n            bool _13011 = _884_fa_leaf_a.x > 0.0f;\n            bool _13018;\n            if (_13011)\n            {\n                int param_23 = _12998;\n                _13018 = fa_light_type(param_23) < 2.5f;\n            }\n            else\n            {\n                _13018 = _13011;\n            }\n            if (_13018)\n            {\n                int param_24 = _12998;\n                float3 param_25 = fa_world_pos;\n                float3 param_26 = _13715;\n                sgn = fa_leaf_shadow_normal(param_24, param_25, param_26);\n            }\n            bool _13037;\n            if (_12963.on)\n            {\n                _13037 = _12963.coat > 0.0f;\n            }\n            else\n            {\n                _13037 = _12963.on;\n            }\n            if (_13037)\n            {\n                _13038 = _12963.nc;\n            }\n            else\n            {\n                _13038 = _12884;\n            }\n            bool _13058;\n            if (!_13011)\n            {\n                _13058 = _12963.on && _12963.hair_on;\n            }\n            else\n            {\n                _13058 = _13011;\n            }\n            int param_27 = _12998;\n            float3 param_28 = fa_world_pos;\n            float3 param_29 = sgn;\n            float3 param_30 = _12884;\n            float3 param_31 = _13038;\n            bool param_32 = _13058;\n            LightSample _13073 = fa_light_shadowed(param_27, param_28, param_29, param_30, param_31, param_32);\n            float _13080 = dot(_12884, _13073.direction);\n            float _13081 = max(_13080, 0.0f);\n            float _13087 = _13073.attenuation * _13073.shadow;\n            float3 _13092 = normalize(_13073.direction + _12824);\n            float _13097 = max(dot(_12884, _13092), 0.0f);\n            float _13102 = max(dot(_12824, _13092), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_12963.on)\n                {\n                    _13109 = _12963.f90;\n                }\n                else\n                {\n                    _13109 = 1.0f;\n                }\n                int param_33 = _12998;\n                float3 param_34 = fa_world_pos;\n                float3 param_35 = _12884;\n                float3 param_36 = _12824;\n                float3 param_37 = _12940;\n                float3 param_38 = f0;\n                float param_39 = _13109;\n                float param_40 = _12911;\n                float param_41 = _12924;\n                float param_42 = _13087;\n                float3 area = fa_area_shade(param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42);\n                if (_12963.on)\n                {\n                    FaLayers param_43 = _12963;\n                    float3 param_44 = area;\n                    int param_45 = _12998;\n                    float3 param_46 = _12884;\n                    float3 param_47 = _12824;\n                    float3 param_48 = _13073.direction;\n                    float param_49 = _12924;\n                    float param_50 = _13087;\n                    area = fa_area_layers(param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_12963.on)\n                {\n                    FaLayers param_51 = _12963;\n                    float3 param_52 = _12940;\n                    float3 param_53 = f0;\n                    float3 param_54 = _12884;\n                    float3 param_55 = _12824;\n                    float3 param_56 = _13073.direction;\n                    float3 param_57 = _13092;\n                    float param_58 = _13081;\n                    float param_59 = _12924;\n                    float param_60 = _13097;\n                    float param_61 = _13102;\n                    float param_62 = _12915;\n                    float param_63 = _12919;\n                    int param_64 = _12998;\n                    lit += (fa_layers_light(param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63) * ((fa_light_rgb(param_64) * fa_light_tint) * _13087));\n                }\n                else\n                {\n                    float _13211 = ((_13097 * _13097) * (_12919 - 1.0f)) + 1.0f;\n                    int param_65 = _12998;\n                    lit += (((_12940 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _13102, 5.0f))) * (((_12919 / ((3.1415927410125732421875f * _13211) * _13211)) * (0.5f / max(lerp((2.0f * _13081) * _12924, _13081 + _12924, _12915), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _13081))) * (fa_light_rgb(param_65) * fa_light_tint)) * (_13081 * _13087));\n                }\n            }\n            if (_13011 && (!fa_light_is_area))\n            {\n                float _13279 = clamp(-_13080, 0.0f, 1.0f);\n                if (_13279 > 0.0f)\n                {\n                    int param_66 = _12998;\n                    lit += (((_12940 * _884_fa_leaf_b.xyz) * (fa_light_rgb(param_66) * fa_light_tint)) * (((_13087 * _13279) * pow(clamp(dot(_12824, -_13073.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _884_fa_leaf_a.y)) * _884_fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_67 = _12963;\n        float3 param_68 = _12884;\n        float3 param_69 = _12824;\n        float3 param_70 = f0;\n        float param_71 = _12911;\n        float param_72 = _13751;\n        float3 param_73 = _12884;\n        float param_74 = _12911;\n        lit += (fa_layers_ibl(param_67, param_68, param_69, param_70, param_71, param_72) * fa_pv_reflect(param_73, param_74));\n        if (_12931 > 0.0f)\n        {\n            float _13346;\n            if (_12963.on)\n            {\n                _13346 = _12963.f90;\n            }\n            else\n            {\n                _13346 = 1.0f;\n            }\n            float _13354;\n            if (_12963.on)\n            {\n                _13354 = _12963.base_scale;\n            }\n            else\n            {\n                _13354 = 1.0f;\n            }\n            Surface _13957 = { _13746, _13747, _13748, _13749, _13750, _13751, _13752, _13753, _13754, _13755, _13756, _13757, _13758, _13759, _13760, _13761, _13762, _13763, _13764, _13765, _13766, _13767, _13768, _13769, _13770, _13771 };\n            Surface param_75 = _13957;\n            float3 param_76 = _12884;\n            float3 param_77 = _12824;\n            float param_78 = _12911;\n            float3 param_79 = f0;\n            float param_80 = _13346;\n            float param_81 = _13354;\n            float param_82 = _12931;\n            float param_83 = fa_tr_blend;\n            float3 _13378 = fa_transmitted(param_75, param_76, param_77, param_78, param_79, param_80, param_81, param_82, param_83);\n            fa_tr_blend = param_83;\n            lit += _13378;\n        }\n        result = lit;\n    }\n    float3 _13385 = result;\n    float3 _13386 = _13385 + _13752;\n    result = _13386;\n    float3 param_84 = _13386;\n    float3 param_85 = fa_world_pos;\n    float3 _13392 = fa_shadow_debug(param_84, param_85);\n    result = _13392;\n    float3 param_86 = _13392;\n    result = fa_pv_debug(param_86);\n    bool _13398 = _884_fa_fog.w > 0.0f;\n    bool _13405;\n    if (!_13398)\n    {\n        _13405 = _884_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _13405 = _13398;\n    }\n    if (_13405)\n    {\n        bool _13421;\n        if (_12803)\n        {\n            _13421 = gl_FragCoord.x >= _884_fa_stereo_px.x;\n        }\n        else\n        {\n            _13421 = _12803;\n        }\n        float4 _13422;\n        if (_13421)\n        {\n            _13422 = _884_fa_camera_pos_r;\n        }\n        else\n        {\n            _13422 = _884_fa_camera_pos;\n        }\n        float3 _13432 = fa_world_pos - _13422.xyz;\n        float _13438 = dot(_13432, _884_fa_fog_c.xyz);\n        bool _13442 = _884_fa_fog_c.w > 0.5f;\n        float _13443;\n        if (_13442)\n        {\n            _13443 = _13438;\n        }\n        else\n        {\n            _13443 = length(_13432);\n        }\n        float _13455 = _13443 - _884_fa_fog_b.x;\n        if (_13455 > 0.0f)\n        {\n            float _13464 = _884_fa_fog.w * _13455;\n            float tau = _13464 * _13464;\n            if (_884_fa_fog_b.y > 0.0f)\n            {\n                float _13480;\n                if (_13442)\n                {\n                    _13480 = fa_world_pos.y - (_884_fa_fog_c.y * _13438);\n                }\n                else\n                {\n                    bool _13500;\n                    if (_12803)\n                    {\n                        _13500 = gl_FragCoord.x >= _884_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _13500 = _12803;\n                    }\n                    float4 _13501;\n                    if (_13500)\n                    {\n                        _13501 = _884_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _13501 = _884_fa_camera_pos;\n                    }\n                    _13480 = _13501.y;\n                }\n                float _13520 = lerp(_13480, fa_world_pos.y, clamp(_884_fa_fog_b.x / _13443, 0.0f, 1.0f));\n                float _13524 = fa_world_pos.y - _13520;\n                float _13529 = _13520 - _884_fa_fog_b.z;\n                float _13534 = fa_world_pos.y - _884_fa_fog_b.z;\n                bool _13537 = _13529 <= 0.0f;\n                bool _13538 = !_13537;\n                bool _13544;\n                if (_13538)\n                {\n                    _13544 = _884_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13544 = _13537;\n                }\n                float _13545;\n                if (_13544)\n                {\n                    _13545 = _884_fa_fog_b.y;\n                }\n                else\n                {\n                    _13545 = _884_fa_fog_b.y * exp(-min(_884_fa_fog_b.w * _13529, 80.0f));\n                }\n                bool _13572;\n                if (_13538)\n                {\n                    _13572 = _884_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13572 = _13537;\n                }\n                float _13573;\n                if (_13572)\n                {\n                    _13573 = _884_fa_fog_b.y * _13529;\n                }\n                else\n                {\n                    _13573 = (_884_fa_fog_b.y * (1.0f - exp(-min(_884_fa_fog_b.w * _13529, 80.0f)))) / _884_fa_fog_b.w;\n                }\n                bool _13598 = _13534 <= 0.0f;\n                bool _13605;\n                if (!_13598)\n                {\n                    _13605 = _884_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13605 = _13598;\n                }\n                float _13606;\n                if (_13605)\n                {\n                    _13606 = _884_fa_fog_b.y * _13534;\n                }\n                else\n                {\n                    _13606 = (_884_fa_fog_b.y * (1.0f - exp(-min(_884_fa_fog_b.w * _13534, 80.0f)))) / _884_fa_fog_b.w;\n                }\n                float _13633;\n                if (abs(_13524) < 0.001000000047497451305389404296875f)\n                {\n                    _13633 = _13545;\n                }\n                else\n                {\n                    _13633 = (_13606 - _13573) / _13524;\n                }\n                tau += (_13455 * max(_13633, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_884_fa_retro.w > 0.5f)\n            {\n                f = clamp((_13443 - _884_fa_retro_b.x) / max(_884_fa_retro_b.y - _884_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _884_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _13686 = 1.0f - fa_tr_blend;\n        result /= _13686.xxx;\n        _13747 *= _13686;\n    }\n    if (_884_fa_retro.x > 0.0f)\n    {\n        float3 param_87 = result;\n        float3 _13703 = fa_retro_depth(param_87);\n        result = _13703;\n    }\n    fa_frag_color = float4(result, _13747);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _72_fa_view_proj : packoffset(c0);\n    row_major float4x4 _72_fa_light_vp : packoffset(c4);\n    float4 _72_fa_uv_scale : packoffset(c8);\n    float4 _72_fa_time : packoffset(c9);\n    float4 _72_fa_lm_so : packoffset(c10);\n    float4 _72_fa_retro : packoffset(c11);\n    float4 _72_fa_weather : packoffset(c12);\n    float4 _72_fa_weather2 : packoffset(c13);\n    float4 _72_fa_wind_a : packoffset(c14);\n    float4 _72_fa_wind_b : packoffset(c15);\n    row_major float4x4 _72_fa_view_proj_r : packoffset(c16);\n    float4 _72_fa_stereo : packoffset(c20);\n};\n\nByteAddressBuffer fa_vs_points : register(t0);\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _332_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _332_fa_vel_prev_vp : packoffset(c4);\n    float4 _332_fa_vel_on : packoffset(c8);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _511_fa_base_model : packoffset(c0);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_time_now()\n{\n    return _72_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _253 = cross(model[1].xyz, model[2].xyz);\n    float _257 = (dot(model[0].xyz, _253) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _552 = { mul(float4(position, 1.0f), model).xyz, (((_253 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _257, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _257), texcoord0 * _72_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _552;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _184 = _72_fa_stereo.x > 0.5f;\n    int _186;\n    if (_184)\n    {\n        _186 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _186 = gl_InstanceIndex;\n    }\n    if (asfloat(fa_vs_points.Load4(_186 * 32 + 0)).w < 0.5f)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_186 * 32 + 0)).xyz;\n    int _215;\n    if (_184)\n    {\n        _215 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _215 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_215 * 32 + 16));\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _81 = _72_fa_stereo.x > 0.5f;\n    bool _91;\n    if (_81)\n    {\n        _91 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _91 = _81;\n    }\n    float4x4 _93;\n    if (_91)\n    {\n        _93 = _72_fa_view_proj_r;\n    }\n    else\n    {\n        _93 = _72_fa_view_proj;\n    }\n    return _93;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _109 = _72_fa_retro.x > 0.0f;\n    bool _117;\n    if (_109)\n    {\n        _117 = p.w > 0.0f;\n    }\n    else\n    {\n        _117 = _109;\n    }\n    if (_117)\n    {\n        float2 _130 = float2(_72_fa_retro.x * _72_fa_retro.y, _72_fa_retro.x) * 0.5f;\n        float4 _131 = p;\n        float _134 = p.w;\n        float _145 = p.w;\n        float2 _146 = (floor(((_131.xy / _134.xx) * _130) + 0.5f.xx) / _130) * _145;\n        p.x = _146.x;\n        p.y = _146.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _158;\n    if (_72_fa_retro.z > 0.5f)\n    {\n        _158 = uv * p.w;\n    }\n    else\n    {\n        _158 = uv;\n    }\n    return _158;\n}\n\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _336;\n    if (has_prev)\n    {\n        _336 = _332_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _336 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _351 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _553 = _351.world_pos;\n    float2 _556 = _351.uv;\n    VertexData param_6 = _351;\n    vertex(param_6);\n    _553 = param_6.world_pos;\n    _556 = param_6.uv;\n    float4 _365 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _383 = mul(_365, fa_view_proj_eye());\n    float4 clip = _383;\n    float4 param_7 = _383;\n    float4 _389 = fa_retro_snap(param_7);\n    clip = _389;\n    float2 param_8 = _556;\n    float4 param_9 = _389;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_553, 1.0f), _72_fa_light_vp).z;\n    fa_pre_r0 = float3(_72_fa_light_vp[0].x, _72_fa_light_vp[1].x, _72_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_72_fa_light_vp[0].y, _72_fa_light_vp[1].y, _72_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_72_fa_light_vp[0].z, _72_fa_light_vp[1].z, _72_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_336)\n    {\n        fa_vtime.x = _332_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_365, _332_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _332_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = _511_fa_base_model;\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = false;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer points : register(t5);\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _221_fa_camera_pos : packoffset(c0);\n    float4 _221_fa_ambient : packoffset(c1);\n    float4 _221_fa_base_color : packoffset(c2);\n    float4 _221_fa_emissive : packoffset(c3);\n    float4 _221_fa_model_emissive : packoffset(c4);\n    float4 _221_fa_pbr : packoffset(c5);\n    float4 _221_fa_maps : packoffset(c6);\n    float4 _221_fa_fog : packoffset(c7);\n    float4 _221_fa_fog_b : packoffset(c8);\n    float4 _221_fa_fog_c : packoffset(c9);\n    float4 _221_fa_counts : packoffset(c10);\n    float4 _221_fa_env_sky : packoffset(c11);\n    float4 _221_fa_env_horizon : packoffset(c12);\n    float4 _221_fa_time : packoffset(c13);\n    float4 _221_fa_cl_vpx : packoffset(c14);\n    float4 _221_fa_cl_vpy : packoffset(c15);\n    float4 _221_fa_cl_vpw : packoffset(c16);\n    float4 _221_fa_cl_fwd : packoffset(c17);\n    float4 _221_fa_cl_grid : packoffset(c18);\n    float4 _221_fa_cl_info : packoffset(c19);\n    float4 _221_fa_layers_a : packoffset(c20);\n    float4 _221_fa_layers_b : packoffset(c21);\n    float4 _221_fa_layers_c : packoffset(c22);\n    float4 _221_fa_layers_d : packoffset(c23);\n    float4 _221_fa_ct_a : packoffset(c24);\n    float4 _221_fa_ct_b : packoffset(c25);\n    float4 _221_fa_ct_vpx : packoffset(c26);\n    float4 _221_fa_ct_vpy : packoffset(c27);\n    float4 _221_fa_ct_vpw : packoffset(c28);\n    float4 _221_fa_ct_fwd : packoffset(c29);\n    float4 _221_fa_tr_a : packoffset(c30);\n    float4 _221_fa_tr_b : packoffset(c31);\n    float4 _221_fa_probe_sh[9] : packoffset(c32);\n    float4 _221_fa_atlas : packoffset(c41);\n    float4 _221_fa_rpa_tile : packoffset(c42);\n    float4 _221_fa_rpa_pos : packoffset(c43);\n    float4 _221_fa_rpa_bx : packoffset(c44);\n    float4 _221_fa_rpa_by : packoffset(c45);\n    float4 _221_fa_rpa_bz : packoffset(c46);\n    float4 _221_fa_rpb_tile : packoffset(c47);\n    float4 _221_fa_rpb_pos : packoffset(c48);\n    float4 _221_fa_rpb_bx : packoffset(c49);\n    float4 _221_fa_rpb_by : packoffset(c50);\n    float4 _221_fa_rpb_bz : packoffset(c51);\n    float4 _221_fa_gi : packoffset(c52);\n    float4 _221_fa_gi_px : packoffset(c53);\n    float4 _221_fa_retro : packoffset(c54);\n    float4 _221_fa_retro_b : packoffset(c55);\n    float4 _221_fa_layers_e : packoffset(c56);\n    float4 _221_fa_layers_f : packoffset(c57);\n    float4 _221_fa_leaf_a : packoffset(c58);\n    float4 _221_fa_leaf_b : packoffset(c59);\n    float4 _221_fa_weather : packoffset(c60);\n    float4 _221_fa_weather2 : packoffset(c61);\n    float4 _221_fa_weather3 : packoffset(c62);\n    float4 _221_fa_weather4 : packoffset(c63);\n    float4 _221_fa_camera_pos_r : packoffset(c64);\n    float4 _221_fa_stereo_px : packoffset(c65);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _226;\n    if (_221_fa_retro_b.z > 0.5f)\n    {\n        _226 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _226 = uv;\n    }\n    return _226;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _204 = fa_linear_to_srgb(param);\n        c = _204;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _213 = fa_srgb_to_linear(param_1);\n            c = _213;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _72;\n    if (i.front_facing)\n    {\n        _72 = i.world_normal;\n    }\n    else\n    {\n        _72 = -i.world_normal;\n    }\n    float3 _97 = normalize(i.world_tangent.xyz - (_72 * dot(_72, i.world_tangent.xyz)));\n    float3 _125 = normalize(((_97 * m.x) + ((cross(_72, _97) * i.world_tangent.w) * m.y)) + (_72 * m.z));\n    float3 _128;\n    if (i.front_facing)\n    {\n        _128 = _125;\n    }\n    else\n    {\n        _128 = -_125;\n    }\n    return _128;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _221_fa_env_horizon.w);\n    float param = _221_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _279 = fa_tex_fix(param_2, param_3);\n    float4 _989 = base_t;\n    _989.x = _279.x;\n    _989.y = _279.y;\n    _989.z = _279.z;\n    base_t = _989;\n    float4 _294 = (_989 * _221_fa_base_color) * i.vertex_color;\n    float3 _932 = i.world_normal;\n    float2 _955 = 0.0f.xx;\n    if (_221_fa_maps.z > 0.5f)\n    {\n        float param_4 = _221_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _221_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _332 = fa_tex_fix(param_6, param_7);\n        float3 m = (_332 * 2.0f) - 1.0f.xxx;\n        bool _340 = _221_fa_layers_f.w > 0.5f;\n        bool _347;\n        if (_340)\n        {\n            _347 = _221_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _347 = _340;\n        }\n        if (_347)\n        {\n            _955 = m.xy;\n        }\n        else\n        {\n            float3 _356 = m;\n            float2 _358 = _356.xy * _221_fa_maps.x;\n            float3 _997 = _356;\n            _997.x = _358.x;\n            _997.y = _358.y;\n            m = _997;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _997;\n            _932 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _221_fa_env_horizon.w);\n    float param_10 = _221_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _389 = fa_tex_fix(param_12, param_13);\n    float4 _1000 = mrt;\n    _1000.x = _389.x;\n    _1000.y = _389.y;\n    _1000.z = _389.z;\n    mrt = _1000;\n    float4 _421 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _221_fa_env_horizon.w);\n    float param_14 = _221_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _421.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _433 = fa_tex_fix(param_16, param_17);\n    float param_18 = _221_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _221_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _465 = fa_tex_fix(param_20, param_21);\n    float _937 = _221_fa_layers_a.x;\n    float _938 = _221_fa_layers_a.y;\n    float _941 = _221_fa_layers_a.z;\n    float _940 = _221_fa_layers_b.w;\n    float _943 = _221_fa_layers_c.x;\n    if (_221_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_221_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _937 *= _433.y;\n            _938 *= _433.z;\n            _940 *= _421.w;\n        }\n        if (_221_fa_layers_c.z > 1.5f)\n        {\n            _941 *= mrt.x;\n            _943 *= mrt.w;\n        }\n    }\n    Surface _982 = { _294.xyz, _294.w, _932, clamp(_221_fa_pbr.x * _389.z, 0.0f, 1.0f), clamp(_221_fa_pbr.y * _389.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_221_fa_maps.y * (_433.x - 1.0f)), _221_fa_emissive.xyz + (_221_fa_model_emissive.xyz * _465), _937, _938, _221_fa_layers_b.xyz, _940, _941, _221_fa_layers_a.w, _943, _221_fa_layers_c.y, _221_fa_layers_d.xyz, _221_fa_tr_a.x, _221_fa_tr_a.y, _221_fa_tr_b.xyz, _221_fa_tr_a.z, _221_fa_layers_e.x, _221_fa_layers_e.y, _221_fa_layers_e.z, _221_fa_layers_f.xyz, _221_fa_layers_e.w, _955 };\n    return _982;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * asfloat(points.Load(28)));\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _803 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _803 = -_803;\n    }\n    float2 param = fa_uv;\n    float2 _635 = fa_retro_uv(param);\n    bool _643 = _221_fa_stereo_px.x > 0.0f;\n    bool _651;\n    if (_643)\n    {\n        _651 = gl_FragCoord.x >= _221_fa_stereo_px.x;\n    }\n    else\n    {\n        _651 = _643;\n    }\n    float4 _652;\n    if (_651)\n    {\n        _652 = _221_fa_camera_pos_r;\n    }\n    else\n    {\n        _652 = _221_fa_camera_pos;\n    }\n    float3 _665 = normalize(_652.xyz - fa_world_pos);\n    SurfaceInput _816 = { fa_world_pos, _803, fa_world_tangent, _635, fa_vertex_color, _665, gl_FrontFacing };\n    SurfaceInput param_1 = _816;\n    SurfaceInput _824 = { fa_world_pos, _803, fa_world_tangent, _635, fa_vertex_color, _665, gl_FrontFacing };\n    SurfaceInput param_2 = _824;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _680 = normalize(param_3.normal);\n    float3 _695 = normalize(float3(dot(fa_pre_r0, _680), dot(fa_pre_r1, _680), dot(fa_pre_r2, _680)));\n    float _707 = _695.z;\n    float2 e = _695.xy / ((abs(_695.x) + abs(_695.y)) + abs(_707)).xx;\n    if (_707 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _750 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _757;\n    if (_750)\n    {\n        _757 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _757 = _750;\n    }\n    if (_757)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
