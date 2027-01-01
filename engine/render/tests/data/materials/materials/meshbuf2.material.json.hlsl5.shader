{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "dc56803b60578d3063d7b5cbffa18f395ed5eb28e9797dc9c5f6ff3584c12019",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "buffers": [
    {
      "name": "extra",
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
    },
    {
      "name": "points",
      "binding": 1,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _430_fa_base_model : packoffset(c0);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _263 = cross(model[1].xyz, model[2].xyz);\n    float _266 = (dot(model[0].xyz, _263) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _471 = { mul(float4(position, 1.0f), model).xyz, (((_263 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _266, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _266), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _471;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _169 = _62_fa_stereo.x > 0.5f;\n    int _171;\n    if (_169)\n    {\n        _171 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _171 = gl_InstanceIndex;\n    }\n    bool _184 = asfloat(fa_vs_points.Load4(_171 * 32 + 0)).w < 0.5f;\n    bool _208;\n    if (!_184)\n    {\n        int _196;\n        if (_169)\n        {\n            _196 = gl_InstanceIndex >> 1;\n        }\n        else\n        {\n            _196 = gl_InstanceIndex;\n        }\n        _208 = asfloat(fa_vs_extra.Load(_196 * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _208 = _184;\n    }\n    if (_208)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_171 * 32 + 0)).xyz;\n    int _225;\n    if (_169)\n    {\n        _225 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _225 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_225 * 32 + 16));\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _108;\n    if (_100)\n    {\n        _108 = p.w > 0.0f;\n    }\n    else\n    {\n        _108 = _100;\n    }\n    if (_108)\n    {\n        float2 _121 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _122 = p;\n        float _125 = p.w;\n        float _136 = p.w;\n        float2 _137 = (floor(((_122.xy / _125.xx) * _121) + 0.5f.xx) / _121) * _136;\n        p.x = _137.x;\n        p.y = _137.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _149;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _149 = uv * p.w;\n    }\n    else\n    {\n        _149 = uv;\n    }\n    return _149;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _349 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _475 = _349.uv;\n    VertexData param_6 = _349;\n    vertex(param_6);\n    _475 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _378 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _378;\n    float4 param_7 = _378;\n    float4 _381 = fa_retro_snap(param_7);\n    clip = _381;\n    float2 param_8 = _475;\n    float4 param_9 = _381;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _400 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _498 = clip;\n        inside = _498.w + (_400 * _498.x);\n        _498.x = (0.5f * _498.x) + ((0.5f * _400) * _498.w);\n        clip = _498;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = _430_fa_base_model;\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstatic const float _7484[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _1277_fa_camera_pos : packoffset(c0);\n    float4 _1277_fa_ambient : packoffset(c1);\n    float4 _1277_fa_base_color : packoffset(c2);\n    float4 _1277_fa_emissive : packoffset(c3);\n    float4 _1277_fa_model_emissive : packoffset(c4);\n    float4 _1277_fa_pbr : packoffset(c5);\n    float4 _1277_fa_maps : packoffset(c6);\n    float4 _1277_fa_fog : packoffset(c7);\n    float4 _1277_fa_fog_b : packoffset(c8);\n    float4 _1277_fa_fog_c : packoffset(c9);\n    float4 _1277_fa_counts : packoffset(c10);\n    float4 _1277_fa_env_sky : packoffset(c11);\n    float4 _1277_fa_env_horizon : packoffset(c12);\n    float4 _1277_fa_time : packoffset(c13);\n    float4 _1277_fa_cl_vpx : packoffset(c14);\n    float4 _1277_fa_cl_vpy : packoffset(c15);\n    float4 _1277_fa_cl_vpw : packoffset(c16);\n    float4 _1277_fa_cl_fwd : packoffset(c17);\n    float4 _1277_fa_cl_grid : packoffset(c18);\n    float4 _1277_fa_cl_info : packoffset(c19);\n    float4 _1277_fa_layers_a : packoffset(c20);\n    float4 _1277_fa_layers_b : packoffset(c21);\n    float4 _1277_fa_layers_c : packoffset(c22);\n    float4 _1277_fa_layers_d : packoffset(c23);\n    float4 _1277_fa_ct_a : packoffset(c24);\n    float4 _1277_fa_ct_b : packoffset(c25);\n    float4 _1277_fa_ct_vpx : packoffset(c26);\n    float4 _1277_fa_ct_vpy : packoffset(c27);\n    float4 _1277_fa_ct_vpw : packoffset(c28);\n    float4 _1277_fa_ct_fwd : packoffset(c29);\n    float4 _1277_fa_tr_a : packoffset(c30);\n    float4 _1277_fa_tr_b : packoffset(c31);\n    float4 _1277_fa_probe_sh[9] : packoffset(c32);\n    float4 _1277_fa_atlas : packoffset(c41);\n    float4 _1277_fa_rpa_tile : packoffset(c42);\n    float4 _1277_fa_rpa_pos : packoffset(c43);\n    float4 _1277_fa_rpa_bx : packoffset(c44);\n    float4 _1277_fa_rpa_by : packoffset(c45);\n    float4 _1277_fa_rpa_bz : packoffset(c46);\n    float4 _1277_fa_rpb_tile : packoffset(c47);\n    float4 _1277_fa_rpb_pos : packoffset(c48);\n    float4 _1277_fa_rpb_bx : packoffset(c49);\n    float4 _1277_fa_rpb_by : packoffset(c50);\n    float4 _1277_fa_rpb_bz : packoffset(c51);\n    float4 _1277_fa_gi : packoffset(c52);\n    float4 _1277_fa_gi_px : packoffset(c53);\n    float4 _1277_fa_pv : packoffset(c54);\n    float4 _1277_fa_retro : packoffset(c55);\n    float4 _1277_fa_retro_b : packoffset(c56);\n    float4 _1277_fa_layers_e : packoffset(c57);\n    float4 _1277_fa_layers_f : packoffset(c58);\n    float4 _1277_fa_leaf_a : packoffset(c59);\n    float4 _1277_fa_leaf_b : packoffset(c60);\n    float4 _1277_fa_weather : packoffset(c61);\n    float4 _1277_fa_weather2 : packoffset(c62);\n    float4 _1277_fa_vt[5] : packoffset(c63);\n    float4 _1277_fa_weather3 : packoffset(c68);\n    float4 _1277_fa_weather4 : packoffset(c69);\n    float4 _1277_fa_camera_pos_r : packoffset(c70);\n    float4 _1277_fa_stereo_px : packoffset(c71);\n    float4 _1277_fa_fg0 : packoffset(c72);\n    float4 _1277_fa_fg1 : packoffset(c73);\n    float4 _1277_fa_fg_rect : packoffset(c74);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _3088_fa_shadow_mat[4] : packoffset(c0);\n    float4 _3088_fa_shadow_rect[4] : packoffset(c16);\n    float4 _3088_fa_shadow_info[4] : packoffset(c20);\n    float4 _3088_fa_shadow_split : packoffset(c24);\n    float4 _3088_fa_shadow_cfg : packoffset(c25);\n    float4 _3088_fa_shadow_bias : packoffset(c26);\n    float4 _3088_fa_shadow_eye : packoffset(c27);\n    float4 _3088_fa_shadow_fwd : packoffset(c28);\n    float4 _3088_fa_shadow_lcfg : packoffset(c29);\n    float4 _3088_fa_vsm_win[12] : packoffset(c30);\n    float4 _3088_fa_vsm_ax : packoffset(c42);\n    float4 _3088_fa_vsm_ay : packoffset(c43);\n    float4 _3088_fa_vsm_az : packoffset(c44);\n    float4 _3088_fa_vsm_sel : packoffset(c45);\n    float4 _3088_fa_vsm_atlas : packoffset(c46);\n};\n\nByteAddressBuffer points : register(t7);\nTexture2D<float4> fa_screen_tex : register(t12);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_tex : register(t8);\nTexture2D<float4> fa_light_atlas : register(t9);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t11);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t10);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_fog_behind;\nstatic float fa_fog_behind_k;\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _11154;\n    if (_1277_fa_retro_b.z > 0.5f)\n    {\n        _11154 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _11154 = uv;\n    }\n    return _11154;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _2351 = _1277_fa_cl_info.x < 0.0f;\n    bool _2358;\n    if (!_2351)\n    {\n        _2358 = _1277_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _2358 = _2351;\n    }\n    bool _2366;\n    if (!_2358)\n    {\n        _2366 = _1277_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _2366 = _2358;\n    }\n    bool _2373;\n    if (!_2366)\n    {\n        _2373 = _1277_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _2373 = _2366;\n    }\n    bool _2380;\n    if (!_2373)\n    {\n        _2380 = _1277_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _2380 = _2373;\n    }\n    if (_2380)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _2389 = float4(world_pos, 1.0f);\n    float _2395 = dot(_1277_fa_cl_vpw, _2389);\n    if (!(_2395 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _2417 = float2(dot(_1277_fa_cl_vpx, _2389), dot(_1277_fa_cl_vpy, _2389)) / _2395.xx;\n    int _2421 = int(_1277_fa_cl_grid.x);\n    int _2425 = int(_1277_fa_cl_grid.y);\n    int param = (int(_1277_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_1277_fa_cl_fwd.xyz, world_pos) + _1277_fa_cl_fwd.w, _1277_fa_cl_grid.w) / _1277_fa_cl_grid.w) * _1277_fa_cl_grid.z)), 0, int(_1277_fa_cl_info.y) - 1) * _2425) + clamp(int(floor(((_2417.y * 0.5f) + 0.5f) * _1277_fa_cl_grid.y)), 0, _2425 - 1)) * _2421)) + clamp(int(floor(((_2417.x * 0.5f) + 0.5f) * _1277_fa_cl_grid.x)), 0, _2421 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _2501 = fa_cluster_texel(param);\n    return int2(int(_2501.x), int(_2501.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _9466 = dot(_1277_fa_ct_fwd.xyz, world_pos) + _1277_fa_ct_fwd.w;\n    float _9469 = fwidth(_9466);\n    bool _9472 = _1277_fa_ct_b.y > 0.5f;\n    bool _9479;\n    if (!_9472)\n    {\n        _9479 = _1277_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _9479 = _9472;\n    }\n    if (_9479)\n    {\n        fa_rt_slope = min(1.5f * _9469, 0.100000001490116119384765625f * _9466);\n    }\n    fa_cl_ndir = int(_1277_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _9494 = fa_cluster_lookup(param);\n    fa_cl_slot = _9494.x;\n    fa_cl_local = _9494.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _10733;\n    if (info.x < 0.0f)\n    {\n        _10733 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _10733 = info.x;\n    }\n    int _10744 = int(_10733);\n    int param = _10744 + (level >> 1);\n    float4 _10751 = fa_vt_texel(param);\n    float2 _10756;\n    if ((level & 1) == 0)\n    {\n        _10756 = _10751.xy;\n    }\n    else\n    {\n        _10756 = _10751.zw;\n    }\n    float2 _10774 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _10777 = frac(uv);\n    float2 _10791 = min(floor((_10777 * _10774) * 0.0078125f.xx), ceil(_10774 * 0.0078125f.xx) - 1.0f.xx);\n    int _10807 = (int(_10756.x) + (int(_10791.y) * int(_10756.y))) + int(_10791.x);\n    int param_1 = (_10744 + 8) + (_10807 >> 2);\n    float4 _10815 = fa_vt_texel(param_1);\n    int _10818 = _10807 & 3;\n    float _10822;\n    if (_10818 == 0)\n    {\n        _10822 = _10815.x;\n    }\n    else\n    {\n        float _10830;\n        if (_10818 == 1)\n        {\n            _10830 = _10815.y;\n        }\n        else\n        {\n            float _10838;\n            if (_10818 == 2)\n            {\n                _10838 = _10815.z;\n            }\n            else\n            {\n                _10838 = _10815.w;\n            }\n            _10830 = _10838;\n        }\n        _10822 = _10830;\n    }\n    float _10852 = max(_10822 - 1.0f, 0.0f);\n    float _10856 = floor(_10852 * 0.000244140625f);\n    float _10861 = _10852 - (_10856 * 4096.0f);\n    float _10865 = floor(_10861 * 0.015625f);\n    float2 _10881 = max(floor(info.yz * exp2(-_10856)), 1.0f.xx);\n    return float4((((float2(_10861 - (_10865 * 64.0f), _10865) * 136.0f) + 4.0f.xx) + clamp((_10777 * _10881) - (min(floor(_10791 * exp2(float(level) - _10856)), ceil(_10881 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _10881 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _10934 = dx * info.yz;\n    float2 _10939 = dy * info.yz;\n    float _10943 = dot(_10934, _10934);\n    float _10947 = dot(_10939, _10939);\n    float _10968 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _10977 = clamp((0.5f * log2(max(max(min(_10943, _10947), max(_10943, _10947) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _10968);\n    float _10980 = floor(_10977);\n    weight = _10977 - _10980;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_10980);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_10980 + 1.0f, _10968));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _11007 = dx * tap.zw;\n    float2 _11012 = dy * tap.zw;\n    float _11020 = max(length(_11007), length(_11012)) * side;\n    float _11024;\n    if (_11020 > 4.0f)\n    {\n        _11024 = 4.0f / _11020;\n    }\n    else\n    {\n        _11024 = 1.0f;\n    }\n    return float4(_11007 * _11024, _11012 * _11024);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _11066 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _11072 = min(_11066, 128.0f.xx - _11066);\n    float3 _11085 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _11093 = (min(_11072.x, _11072.y) < 2.0f).xxx;\n    return float4(float3(_11093.x ? 0.0f.xxx.x : _11085.x, _11093.y ? 0.0f.xxx.y : _11085.y, _11093.z ? 0.0f.xxx.z : _11085.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _11138 = fa_linear_to_srgb(param);\n        c = _11138;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _11146 = fa_srgb_to_linear(param_1);\n            c = _11146;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _1089;\n    if (i.front_facing)\n    {\n        _1089 = i.world_normal;\n    }\n    else\n    {\n        _1089 = -i.world_normal;\n    }\n    float3 _1112 = normalize(i.world_tangent.xyz - (_1089 * dot(_1089, i.world_tangent.xyz)));\n    float3 _1135 = normalize(((_1112 * m.x) + ((cross(_1089, _1112) * i.world_tangent.w) * m.y)) + (_1089 * m.z));\n    float3 _1138;\n    if (i.front_facing)\n    {\n        _1138 = _1135;\n    }\n    else\n    {\n        _1138 = -_1135;\n    }\n    return _1138;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _11283 = ddx(i.uv);\n    float2 _11287 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_1277_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _1277_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _11283;\n        float2 param_3 = _11287;\n        float param_4 = _1277_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _11283;\n        float2 param_9 = _11287;\n        float4 param_10 = param_5;\n        float param_11 = _1277_fa_vt[0].w;\n        float4 _11327 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _11283;\n        float2 param_13 = _11287;\n        float4 param_14 = param_6;\n        float param_15 = _1277_fa_vt[0].w;\n        float4 _11338 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _11327.xy, _11327.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _11338.xy, _11338.zw), param_7.xxxx);\n        if (_1277_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _1277_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _1277_fa_env_horizon.w);\n    }\n    float param_19 = _1277_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _11397 = fa_tex_fix(param_21, param_22);\n    float4 _17512 = base_t;\n    _17512.x = _11397.x;\n    _17512.y = _11397.y;\n    _17512.z = _11397.z;\n    base_t = _17512;\n    float4 _11411 = (_17512 * _1277_fa_base_color) * i.vertex_color;\n    float3 _17143 = i.world_normal;\n    float2 _17166 = 0.0f.xx;\n    if (_1277_fa_maps.z > 0.5f)\n    {\n        float2 _11431 = ddx(i.uv);\n        float2 _11435 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_1277_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _1277_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _11431;\n            float2 param_26 = _11435;\n            float param_27 = _1277_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _11431;\n            float2 param_32 = _11435;\n            float4 param_33 = param_28;\n            float param_34 = _1277_fa_vt[1].w;\n            float4 _11474 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _11431;\n            float2 param_36 = _11435;\n            float4 param_37 = param_29;\n            float param_38 = _1277_fa_vt[1].w;\n            float4 _11485 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _11474.xy, _11474.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _11485.xy, _11485.zw), param_30.xxxx);\n            if (_1277_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _1277_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _1277_fa_env_horizon.w);\n        }\n        float param_42 = _1277_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _11544 = fa_tex_fix(param_44, param_45);\n        float3 m = (_11544 * 2.0f) - 1.0f.xxx;\n        bool _11551 = _1277_fa_layers_f.w > 0.5f;\n        bool _11558;\n        if (_11551)\n        {\n            _11558 = _1277_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _11558 = _11551;\n        }\n        if (_11558)\n        {\n            _17166 = m.xy;\n        }\n        else\n        {\n            float3 _11567 = m;\n            float2 _11569 = _11567.xy * _1277_fa_maps.x;\n            float3 _17521 = _11567;\n            _17521.x = _11569.x;\n            _17521.y = _11569.y;\n            m = _17521;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _17521;\n            _17143 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _11583 = ddx(i.uv);\n    float2 _11587 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_1277_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _1277_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _11583;\n        float2 param_51 = _11587;\n        float param_52 = _1277_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _11583;\n        float2 param_57 = _11587;\n        float4 param_58 = param_53;\n        float param_59 = _1277_fa_vt[2].w;\n        float4 _11626 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _11583;\n        float2 param_61 = _11587;\n        float4 param_62 = param_54;\n        float param_63 = _1277_fa_vt[2].w;\n        float4 _11637 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _11626.xy, _11626.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _11637.xy, _11637.zw), param_55.xxxx);\n        if (_1277_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _1277_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _1277_fa_env_horizon.w);\n    }\n    float param_67 = _1277_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _11695 = fa_tex_fix(param_69, param_70);\n    float4 _17525 = mrt;\n    _17525.x = _11695.x;\n    _17525.y = _11695.y;\n    _17525.z = _11695.z;\n    mrt = _17525;\n    float2 _11719 = ddx(i.uv);\n    float2 _11723 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_1277_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _1277_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _11719;\n        float2 param_74 = _11723;\n        float param_75 = _1277_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _11719;\n        float2 param_80 = _11723;\n        float4 param_81 = param_76;\n        float param_82 = _1277_fa_vt[3].w;\n        float4 _11762 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _11719;\n        float2 param_84 = _11723;\n        float4 param_85 = param_77;\n        float param_86 = _1277_fa_vt[3].w;\n        float4 _11773 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _11762.xy, _11762.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _11773.xy, _11773.zw), param_78.xxxx);\n        if (_1277_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _1277_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _1277_fa_env_horizon.w);\n    }\n    float param_90 = _1277_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _11832 = fa_tex_fix(param_92, param_93);\n    float2 _11844 = ddx(i.uv);\n    float2 _11848 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_1277_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _1277_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _11844;\n        float2 param_97 = _11848;\n        float param_98 = _1277_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _11844;\n        float2 param_103 = _11848;\n        float4 param_104 = param_99;\n        float param_105 = _1277_fa_vt[4].w;\n        float4 _11887 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _11844;\n        float2 param_107 = _11848;\n        float4 param_108 = param_100;\n        float param_109 = _1277_fa_vt[4].w;\n        float4 _11898 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _11887.xy, _11887.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _11898.xy, _11898.zw), param_101.xxxx);\n        if (_1277_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _1277_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _1277_fa_env_horizon.w);\n    }\n    if (_1277_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _1277_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _11968 = fa_tex_fix(param_115, param_116);\n    float _17148 = _1277_fa_layers_a.x;\n    float _17149 = _1277_fa_layers_a.y;\n    float _17152 = _1277_fa_layers_a.z;\n    float _17151 = _1277_fa_layers_b.w;\n    float _17154 = _1277_fa_layers_c.x;\n    if (_1277_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_1277_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _17148 *= _11832.y;\n            _17149 *= _11832.z;\n            _17151 *= occ_t.w;\n        }\n        if (_1277_fa_layers_c.z > 1.5f)\n        {\n            _17152 *= mrt.x;\n            _17154 *= mrt.w;\n        }\n    }\n    Surface _17193 = { _11411.xyz, _11411.w, _17143, clamp(_1277_fa_pbr.x * _11695.z, 0.0f, 1.0f), clamp(_1277_fa_pbr.y * _11695.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_1277_fa_maps.y * (_11832.x - 1.0f)), _1277_fa_emissive.xyz + (_1277_fa_model_emissive.xyz * _11968), _17148, _17149, _1277_fa_layers_b.xyz, _17151, _17152, _1277_fa_layers_a.w, _17154, _1277_fa_layers_c.y, _1277_fa_layers_d.xyz, _1277_fa_tr_a.x, _1277_fa_tr_a.y, _1277_fa_tr_b.xyz, _1277_fa_tr_a.z, _1277_fa_layers_e.x, _1277_fa_layers_e.y, _1277_fa_layers_e.z, _1277_fa_layers_f.xyz, _1277_fa_layers_e.w, _17166 };\n    return _17193;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * asfloat(points.Load(28)));\n}\n\nfloat4 fa_ground_page(float4 g0, int base_levels, float2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    float4 _14861 = fa_light_texel(param);\n    float2 _14866;\n    if ((level & 1) == 0)\n    {\n        _14866 = _14861.xy;\n    }\n    else\n    {\n        _14866 = _14861.zw;\n    }\n    float2 _14884 = max(floor(g0.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _14898 = min(floor((uv * _14884) * 0.0078125f.xx), ceil(_14884 * 0.0078125f.xx) - 1.0f.xx);\n    int _14914 = (int(_14866.x) + (int(_14898.y) * int(_14866.y))) + int(_14898.x);\n    int param_1 = (base_levels + 8) + (_14914 >> 2);\n    float4 _14922 = fa_light_texel(param_1);\n    int _14925 = _14914 & 3;\n    float _14929;\n    if (_14925 == 0)\n    {\n        _14929 = _14922.x;\n    }\n    else\n    {\n        float _14937;\n        if (_14925 == 1)\n        {\n            _14937 = _14922.y;\n        }\n        else\n        {\n            float _14945;\n            if (_14925 == 2)\n            {\n                _14945 = _14922.z;\n            }\n            else\n            {\n                _14945 = _14922.w;\n            }\n            _14937 = _14945;\n        }\n        _14929 = _14937;\n    }\n    float _14959 = max(_14929 - 1.0f, 0.0f);\n    float _14963 = floor(_14959 * 0.000244140625f);\n    float _14968 = _14959 - (_14963 * 4096.0f);\n    float _14972 = floor(_14968 * 0.015625f);\n    float2 _14988 = max(floor(g0.yz * exp2(-_14963)), 1.0f.xx);\n    return float4(((float2(_14968 - (_14972 * 64.0f), _14972) * 136.0f) + 4.0f.xx) + clamp((uv * _14988) - (min(floor(_14898 * exp2(float(level) - _14963)), ceil(_14988 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.0f).xx, 131.0f.xx), _14988);\n}\n\nvoid fa_ground_blend(float3 world, inout Surface s)\n{\n    int _15035 = int(_1277_fa_retro_b.w + 0.5f);\n    int param = _15035 - 1;\n    float4 _15040 = fa_light_texel(param);\n    int param_1 = _15035;\n    float4 _15045 = fa_light_texel(param_1);\n    int param_2 = _15035 + 1;\n    float4 _15050 = fa_light_texel(param_2);\n    int param_3 = _15035 + 2;\n    float4 _15055 = fa_light_texel(param_3);\n    int param_4 = _15035 + 3;\n    float4 _15060 = fa_light_texel(param_4);\n    int param_5 = _15035 + 4;\n    float4 _15065 = fa_light_texel(param_5);\n    float4 _15071 = float4(world, 1.0f);\n    float _15078 = dot(_15045, _15071);\n    float3 _15085 = ddx(world);\n    float3 _15088 = ddy(world);\n    float2 _15093 = _15060.xy;\n    float2 _15096 = (float3(dot(_15040, _15071), _15078, dot(_15050, _15071)).xz * _15093) + 0.5f.xx;\n    bool _15100 = any(bool2(_15096.x < 0.0f.xx.x, _15096.y < 0.0f.xx.y));\n    bool _15107;\n    if (!_15100)\n    {\n        _15107 = any(bool2(_15096.x > 1.0f.xx.x, _15096.y > 1.0f.xx.y));\n    }\n    else\n    {\n        _15107 = _15100;\n    }\n    if (_15107)\n    {\n        return;\n    }\n    float3 _15113 = _15040.xyz;\n    float3 _15117 = _15050.xyz;\n    float2 _15125 = _15055.yz;\n    float2 _15126 = (float2(dot(_15113, _15085), dot(_15117, _15085)) * _15093) * _15125;\n    float2 _15142 = (float2(dot(_15113, _15088), dot(_15117, _15088)) * _15093) * _15125;\n    float _15146 = dot(_15126, _15126);\n    float _15150 = dot(_15142, _15142);\n    float4 param_6 = _15055;\n    int param_7 = int(_15055.x + 0.5f);\n    float2 param_8 = _15096;\n    int param_9 = int(clamp((0.5f * log2(max(max(min(_15146, _15150), max(_15146, _15150) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + 0.5f, 0.0f, _15060.z - 1.0f));\n    float4 _15183 = fa_ground_page(param_6, param_7, param_8, param_9);\n    float2 _15188 = _15183.xy - 0.5f.xx;\n    float2 _15191 = floor(_15188);\n    int2 _15192 = int2(_15191);\n    float2 _15203 = _15188 - _15191;\n    float4 _15210 = fa_emissive_tex.Load(int3(_15192, 0));\n    float4 _15218 = fa_emissive_tex.Load(int3(_15192 + int2(1, 0), 0));\n    float4 _15226 = fa_emissive_tex.Load(int3(_15192 + int2(0, 1), 0));\n    float4 _15234 = fa_emissive_tex.Load(int3(_15192 + int2(1, 1), 0));\n    int2 _15241 = _15192 + int2(int(_15055.w + 0.5f), 0);\n    float4 _15243 = fa_emissive_tex.Load(int3(_15241, 0));\n    float4 _15253 = fa_emissive_tex.Load(int3(_15241 + int2(1, 0), 0));\n    float4 _15263 = fa_emissive_tex.Load(int3(_15241 + int2(0, 1), 0));\n    float4 _15273 = fa_emissive_tex.Load(int3(_15241 + int2(1, 1), 0));\n    float _15284 = ((_15210.w * 65280.0f) + (_15243.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _15293 = ((_15218.w * 65280.0f) + (_15253.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _15302 = ((_15226.w * 65280.0f) + (_15263.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _15311 = ((_15234.w * 65280.0f) + (_15273.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _15318 = _15203.x;\n    float _15326 = _15203.y;\n    float _15329 = _15065.y;\n    float _15344 = 1.0f - smoothstep(0.0f, _1277_fa_leaf_b.w, (_15078 - (_15065.x + (lerp(lerp(_15284, _15293, _15318), lerp(_15302, _15311, _15318), _15326) * _15329))) * _15065.z);\n    if (_15344 <= 0.0f)\n    {\n        return;\n    }\n    float4 _15355 = _15318.xxxx;\n    float4 _15365 = _15326.xxxx;\n    float4 _15366 = lerp(lerp(_15210, _15218, _15355), lerp(_15226, _15234, _15355), _15365);\n    float4 _15383 = lerp(lerp(_15243, _15253, _15355), lerp(_15263, _15273, _15355), _15365);\n    float2 _15393 = 1.0f.xx / max(_15093 * _15183.zw, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _15431 = (_15383.xy * 2.0f) - 1.0f.xx;\n    float3 _15451 = (normalize(float3(-((lerp(_15293 - _15284, _15311 - _15302, _15326) * _15329) / _15393.x), 1.0f, -((lerp(_15302 - _15284, _15311 - _15293, _15318) * _15329) / _15393.y))) * sqrt(max(1.0f - dot(_15431, _15431), 0.0f))) + float3(_15431.x, 0.0f, _15431.y);\n    float3 _15476;\n    if (_15060.w > 0.5f)\n    {\n        float3 param_10 = _15366.xyz;\n        float param_11 = 1.0f;\n        float3 _15483 = fa_tex_fix(param_10, param_11);\n        _15476 = _15483;\n    }\n    else\n    {\n        _15476 = _15366.xyz;\n    }\n    float3 _15489 = _15344.xxx;\n    s.albedo = lerp(s.albedo, _15476, _15489);\n    s.normal = normalize(lerp(s.normal, normalize(((_15113 * _15451.x) + (_15045.xyz * _15451.y)) + (_15117 * _15451.z)), _15489));\n    s.roughness = lerp(s.roughness, _15383.z, _15344);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2581 = rect.zw - rect.xy;\n    float2 _2585 = _2581 * atlas;\n    float2 _2589 = ddx * _2585;\n    float2 _2593 = ddy * _2585;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2581), clamp(0.5f * log2(max(max(dot(_2589, _2589), dot(_2593, _2593)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2626 = _1277_fa_counts.y < 0.5f;\n    bool _2633;\n    if (!_2626)\n    {\n        _2633 = _1277_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2633 = _2626;\n    }\n    if (_2633)\n    {\n        return;\n    }\n    float3 _2639 = ddx(world_pos);\n    float3 _2642 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2646 = fa_cluster_texel(param);\n    int _2650 = int(_2646.w);\n    if (_2650 < 1)\n    {\n        return;\n    }\n    int _2660 = int(_1277_fa_counts.y + 0.5f);\n    int param_1 = _2660;\n    float4 _2664 = fa_light_texel(param_1);\n    float2 _2667 = _2664.yz;\n    int _2671 = int(_2664.w);\n    int param_2 = _2660 + 1;\n    float4 _2676 = fa_light_texel(param_2);\n    float _2677 = _2676.x;\n    int _2683 = int(_1277_fa_counts.w + 0.5f) - 1;\n    int _2687 = int(_2646.z);\n    float3 _2952;\n    for (int k = 0; k < _2650; k++)\n    {\n        int _2700 = _2687 + k;\n        int param_3 = _2671 + (_2700 >> 2);\n        int _2717 = (_2660 + 2) + (int(fa_light_texel(param_3)[_2700 & 3]) * 7);\n        int param_4 = _2717 + 6;\n        float4 _2722 = fa_light_texel(param_4);\n        if (((int(_2722.w + 0.5f) >> _2683) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2717;\n        float4 _2737 = fa_light_texel(param_5);\n        int param_6 = _2717 + 1;\n        float4 _2742 = fa_light_texel(param_6);\n        int param_7 = _2717 + 2;\n        float4 _2747 = fa_light_texel(param_7);\n        float3 _2750 = _2737.xyz;\n        float _2755 = dot(_2750, world_pos) + _2737.w;\n        float3 _2757 = _2742.xyz;\n        float _2762 = dot(_2757, world_pos) + _2742.w;\n        float3 _2764 = _2747.xyz;\n        float _2769 = dot(_2764, world_pos) + _2747.w;\n        bool _2774 = abs(_2755) > 0.5f;\n        bool _2782;\n        if (!_2774)\n        {\n            _2782 = abs(_2762) > 0.5f;\n        }\n        else\n        {\n            _2782 = _2774;\n        }\n        bool _2790;\n        if (!_2782)\n        {\n            _2790 = abs(_2769) > 0.5f;\n        }\n        else\n        {\n            _2790 = _2782;\n        }\n        if (_2790)\n        {\n            continue;\n        }\n        float _2805 = clamp(dot(geo_normal, normalize(_2764)) * _2722.z, 0.0f, 1.0f);\n        if (_2805 <= 0.0f)\n        {\n            continue;\n        }\n        float _2825 = (clamp((0.5f - abs(_2769)) * 10.0f, 0.0f, 1.0f) * _2805) * _2722.x;\n        float2 _2833 = float2(_2755 + 0.5f, 0.5f - _2762);\n        float2 _2843 = float2(dot(_2750, _2639), dot(_2757, _2639));\n        float2 _2853 = float2(dot(_2750, _2642), dot(_2757, _2642));\n        int param_8 = _2717 + 5;\n        float4 _2858 = fa_light_texel(param_8);\n        int param_9 = _2717 + 3;\n        float4 _2863 = fa_light_texel(param_9);\n        int param_10 = _2717 + 4;\n        float4 _2868 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2858.xyz;\n        bool _2878 = _2863.z > _2863.x;\n        if (_2878)\n        {\n            float4 param_11 = _2863;\n            float2 param_12 = _2833;\n            float2 param_13 = _2667;\n            float2 param_14 = _2843;\n            float2 param_15 = _2853;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2677 > 0.5f) && (_2677 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2904 = fa_dc_to_linear(param_16);\n                float4 _17262 = tx;\n                _17262.x = _2904.x;\n                _17262.y = _2904.y;\n                _17262.z = _2904.z;\n                tx = _17262;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2825 * tex_a) * _2858.w, 0.0f, 1.0f).xxx);\n        if (_2868.z > _2868.x)\n        {\n            float4 param_17 = _2868;\n            float2 param_18 = _2833;\n            float2 param_19 = _2667;\n            float2 param_20 = _2843;\n            float2 param_21 = _2853;\n            float4 _2948 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2677 > 1.5f)\n            {\n                float3 param_22 = _2948.xyz;\n                float3 _2958 = fa_dc_to_srgb(param_22);\n                _2952 = _2958;\n            }\n            else\n            {\n                _2952 = _2948.xyz;\n            }\n            float3 _2967 = (_2952 * 2.0f) - 1.0f.xxx;\n            float2 _2972 = _2967.xy * _2722.y;\n            float3 _2994 = (normalize(_2750) * _2972.x) + (normalize(_2757) * _2972.y);\n            float3 _2997 = normalize(normal);\n            normal = normalize(lerp(_2997, normalize((_2997 * max(_2967.z, 0.0500000007450580596923828125f)) + (_2994 - (_2997 * dot(_2997, _2994)))), clamp(_2825 * (_2878 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _12297 = ix < org.x;\n    bool _12306;\n    if (!_12297)\n    {\n        _12306 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _12306 = _12297;\n    }\n    bool _12314;\n    if (!_12306)\n    {\n        _12314 = iz < org.y;\n    }\n    else\n    {\n        _12314 = _12306;\n    }\n    bool _12323;\n    if (!_12314)\n    {\n        _12323 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _12323 = _12314;\n    }\n    if (_12323)\n    {\n        return 0.0f;\n    }\n    int _12333 = ((ix & 31) * 32) + (iz & 31);\n    int _12338 = base + (_12333 >> 2);\n    float4 _12349 = fa_light_tex.Load(int3(int2(_12338 & 1023, _12338 >> 10), 0));\n    int _12352 = _12333 & 3;\n    float _12356;\n    if (_12352 == 0)\n    {\n        _12356 = _12349.x;\n    }\n    else\n    {\n        float _12364;\n        if (_12352 == 1)\n        {\n            _12364 = _12349.y;\n        }\n        else\n        {\n            float _12372;\n            if (_12352 == 2)\n            {\n                _12372 = _12349.z;\n            }\n            else\n            {\n                _12372 = _12349.w;\n            }\n            _12364 = _12372;\n        }\n        _12356 = _12364;\n    }\n    return float(y < (_12356 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_1277_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _12402 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _12407 = _12402.xz - 0.5f.xx;\n    float2 _12410 = floor(_12407);\n    float2 _12414 = _12407 - _12410;\n    int _12418 = int(_12410.x);\n    int _12422 = int(_12410.y);\n    int _12426 = int(_1277_fa_weather3.x);\n    int2 _12434 = int2(int(_1277_fa_weather3.y), int(_1277_fa_weather3.z));\n    int param = _12418;\n    int param_1 = _12422;\n    float _12442 = _12402.y;\n    float param_2 = _12442;\n    int param_3 = _12426;\n    int2 param_4 = _12434;\n    int _12450 = _12418 + 1;\n    int param_5 = _12450;\n    int param_6 = _12422;\n    float param_7 = _12442;\n    int param_8 = _12426;\n    int2 param_9 = _12434;\n    int _12464 = _12422 + 1;\n    int param_10 = _12418;\n    int param_11 = _12464;\n    float param_12 = _12442;\n    int param_13 = _12426;\n    int2 param_14 = _12434;\n    int param_15 = _12450;\n    int param_16 = _12464;\n    float param_17 = _12442;\n    int param_18 = _12426;\n    int2 param_19 = _12434;\n    float _12494 = _12414.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _12494), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _12494), _12414.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _1277_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _12084 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _12094 = _12084 + dot(_12084, _12084.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_12094.x + _12094.y) * _12094.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _12108 = floor(p);\n    float2 _12111 = frac(p);\n    float2 _12119 = (_12111 * _12111) * (3.0f.xx - (_12111 * 2.0f));\n    float2 _12124 = mod(_12108, period.xx);\n    float2 _12131 = mod(_12108 + 1.0f.xx, period.xx);\n    float2 param = _12124;\n    float2 param_1 = float2(_12131.x, _12124.y);\n    float _12143 = _12119.x;\n    float2 param_2 = float2(_12124.x, _12131.y);\n    float2 param_3 = _12131;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _12143), lerp(fa_hash21(param_2), fa_hash21(param_3), _12143), _12119.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _12186 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_12186 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _12194 = xz * 3.0f;\n    float2 _12200 = mod(floor(_12194), 3840.0f.xx);\n    float2 param = _12200 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _12218 = frac(_12194) - 0.5f.xx;\n    float2 param_1 = _12200 + 3.0f.xx;\n    float2 param_2 = _12200 + 29.0f.xx;\n    float2 _12236 = _12218 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _12200 + 17.0f.xx;\n    float _12248 = frac((_1277_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _12251 = length(_12236);\n    float _12256 = _12251 - (_12248 * 0.3499999940395355224609375f);\n    return (_12236 / max(_12251, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_12256 * 70.0f) * (((1.0f - _12248) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_12256)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_12218.x), abs(_12218.y))))) * _12186);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _12510 = clamp(_1277_fa_weather.x, 0.0f, 1.0f);\n    float wet = _12510;\n    float _12514 = clamp(_1277_fa_weather.y, 0.0f, 1.0f);\n    float snow = _12514;\n    float _12518 = clamp(_1277_fa_weather.w, 0.0f, 1.0f);\n    float pud = _12518;\n    if (((_12510 <= 0.0f) && (_12514 <= 0.0f)) && (_12518 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _12536 = 1.0f - fa_shelter(param);\n    float _12538 = wet;\n    float _12539 = _12538 * _12536;\n    wet = _12539;\n    float _12541 = snow;\n    float _12542 = _12541 * _12536;\n    snow = _12542;\n    float _12544 = pud;\n    float _12545 = _12544 * _12536;\n    pud = _12545;\n    if (((_12539 <= 0.0f) && (_12542 <= 0.0f)) && (_12545 <= 0.0f))\n    {\n        return;\n    }\n    float3 _12560 = s.normal;\n    float _12564 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_12560).y);\n    float _12567 = s.metallic;\n    float _12569 = 1.0f - clamp(_12567, 0.0f, 1.0f);\n    float _12573 = 1.0f - _12564;\n    float _12574 = wet * _12573;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _12574) * _12569));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _12574);\n    float _12597 = (0.300000011920928955078125f * _12574) * _12569;\n    if (_12597 > s.clearcoat)\n    {\n        s.clearcoat = _12597;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _12610;\n    if (pud > 0.0f)\n    {\n        _12610 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _12610 = 0.0f;\n    }\n    if (_12610 > 0.0f)\n    {\n        float2 _12628 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _12628 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_12628 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _12660 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _12610) * _12573;\n        if (_12660 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _12660.xxx);\n            float _12675 = clamp(_1277_fa_weather2.x, 0.0f, 1.0f);\n            if (_12675 > 0.0f)\n            {\n                float2 param_5 = _12628;\n                float param_6 = _12675;\n                float param_7 = fa_footprint;\n                float2 _12687 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_12687.x, 0.0f, _12687.y) * _12660);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _12660));\n            s.metallic *= (1.0f - _12660);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _12660);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _12660);\n            s.clearcoat = max(s.clearcoat, _12660);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_1277_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_12564 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _12573;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _12564);\n    s.clearcoat *= _12573;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _13389 = float(3 << rootLevel);\n    float span = _13389;\n    float3 _13395 = floor(rel / _13389.xxx);\n    bool _13398 = any(bool3(_13395.x < 0.0f.xxx.x, _13395.y < 0.0f.xxx.y, _13395.z < 0.0f.xxx.z));\n    bool _13406;\n    if (!_13398)\n    {\n        _13406 = any(bool3(_13395.x >= dims.x, _13395.y >= dims.y, _13395.z >= dims.z));\n    }\n    else\n    {\n        _13406 = _13398;\n    }\n    if (_13406)\n    {\n        return 0;\n    }\n    int _13426 = int((_13395.x + (dims.x * (_13395.y + (dims.y * _13395.z)))) + 0.5f);\n    int param = base + (_13426 / 4);\n    int code = int(fa_light_texel(param)[_13426 & 3]);\n    float3 org = _13395 * span;\n    int _13444 = rootLevel + 2;\n    for (int k = 0; (k < _13444) && (code > 0); k++)\n    {\n        float _13457 = span;\n        float _13458 = _13457 * 0.5f;\n        span = _13458;\n        float3 _13460 = org;\n        float3 _13465 = step(_13460 + _13458.xxx, rel);\n        org = _13460 + (_13465 * _13458);\n        int _13483 = int(((_13465.x + (2.0f * _13465.y)) + (4.0f * _13465.z)) + 0.5f);\n        int param_1 = (base + code) + (_13483 / 4);\n        code = int(fa_light_texel(param_1)[_13483 & 3]);\n    }\n    int _13500;\n    if (code < 0)\n    {\n        _13500 = -code;\n    }\n    else\n    {\n        _13500 = 0;\n    }\n    return _13500;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _6629_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _6629_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _6590 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _6593 = _6590.x;\n    float _6595 = _6590.z;\n    float2 e = float2(_6593, _6595);\n    if (_6590.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_6595)) * ((_6593 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_6593)) * ((_6595 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _13515 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _13523 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _13531 = fa_light_texel(param_2);\n    float _13535 = max(_13515.w, 9.9999997473787516355514526367188e-05f);\n    float3 _13543 = (fa_world_pos - _13515.xyz) / _13535.xxx;\n    int _13550 = region + int(_13531.x + 0.5f);\n    int param_3 = _13550;\n    float3 param_4 = _13543;\n    float3 param_5 = _13523.xyz;\n    int param_6 = int(_13523.w + 0.5f);\n    int _13564 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_13564 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _13578 = _13543 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _13582 = _13550 + _13564;\n    int param_7 = _13582;\n    float4 _13584 = fa_light_texel(param_7);\n    bool _13588 = _13584.x < 0.0f;\n    int _13591;\n    if (_13588)\n    {\n        _13591 = min(int(_13584.y + 0.5f), 8);\n    }\n    else\n    {\n        _13591 = 1;\n    }\n    float _13605 = 0.3257350027561187744140625f * n.y;\n    float _13609 = 0.3257350027561187744140625f * n.z;\n    float _13613 = 0.3257350027561187744140625f * n.x;\n    float _13620 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _13627 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _13636 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _13643 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _13656 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _13666 = 8 + int(_13531.w);\n    int _13678;\n    float _13834;\n    float _13847;\n    float _13861;\n    for (int i = 0; i < _13591; i++)\n    {\n        if (_13588)\n        {\n            int param_8 = (_13582 + 1) + (i / 4);\n            _13678 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _13678 = _13564;\n        }\n        float4 brick = _13584;\n        if (_13588)\n        {\n            int param_9 = _13550 + _13678;\n            brick = fa_light_texel(param_9);\n        }\n        int _13711 = int(brick.x + 0.5f);\n        int _13714 = _13711 & 15;\n        float _13718 = float(1 << _13714);\n        bool _13721 = !_13588;\n        bool _13727;\n        if (_13721)\n        {\n            _13727 = (_13711 & 16) != 0;\n        }\n        else\n        {\n            _13727 = _13721;\n        }\n        bool _13731 = (_13711 & 32) != 0;\n        float3 spot = _13543;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_13588)\n        {\n            float3 _13740 = spot;\n            float3 _13749 = clamp(_13740, brick.yzw, brick.yzw + (3.0f * _13718).xxx);\n            float _13756 = 1.0f - (length(_13740 - _13749) / _13718);\n            within = _13756;\n            spot = _13749;\n            if (!(_13756 > 0.0f))\n            {\n                continue;\n            }\n            float _13766 = 1.0f - within;\n            pull = within / max(_13766 * _13766, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _13535 * _13718;\n            info.x = float(_13714);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _13793 = (spot - brick.yzw) / _13718.xxx;\n        float3 _13796 = floor(_13793);\n        float3 _13797 = clamp(_13796, 0.0f.xxx, 2.0f.xxx);\n        float3 _13802 = clamp(_13793 - _13797, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _13666; k++)\n        {\n            float _13820 = float(k & 1);\n            float _13824 = float((k >> 1) & 1);\n            float _13828 = float((k >> 2) & 1);\n            if (_13820 > 0.5f)\n            {\n                _13834 = _13802.x;\n            }\n            else\n            {\n                _13834 = 1.0f - _13802.x;\n            }\n            if (_13824 > 0.5f)\n            {\n                _13847 = _13802.y;\n            }\n            else\n            {\n                _13847 = 1.0f - _13802.y;\n            }\n            if (_13828 > 0.5f)\n            {\n                _13861 = _13802.z;\n            }\n            else\n            {\n                _13861 = 1.0f - _13802.z;\n            }\n            float w = (_13834 * _13847) * _13861;\n            float3 _13875 = _13797 + float3(_13820, _13824, _13828);\n            int _13888 = int(((_13875.x + (4.0f * _13875.y)) + (16.0f * _13875.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13550 + _13678) + 1) + (_13888 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _13908 = int(blocks[_13888 & 3]);\n            if (_13908 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_13908 < 0))\n            {\n                continue;\n            }\n            float2 _13935 = float2(float(_13908 % 102) * 10.0f, 1024.0f + (float(_13908 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_13731)\n            {\n                float2 param_11 = _13935 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _13958 = ((_13578 - (brick.yzw + (_13875 * _13718))) * _13535) - moved;\n            float _13961 = length(_13958);\n            if (_13961 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _13970 = _13958 / _13961.xxx;\n                float _13977 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_13970, n)) * 0.5f);\n                w *= (_13977 * _13977);\n                if (!_13727)\n                {\n                    float3 param_12 = _13970;\n                    float2 param_13 = (_13935 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _13998 = fa_gi_fetch(param_13);\n                    float _14005 = min(_13961 / _13531.y, 1.0f);\n                    float _14008 = _13998.x;\n                    if (_14005 > _14008)\n                    {\n                        float _14021 = max(_13998.y - (_14008 * _14008), 0.0f);\n                        float _14026 = _14005 - _14008;\n                        float _14035 = _14021 / max(_14021 + (_14026 * _14026), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_14035 * _14035) * _14035);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _13935 + float2(0.5f, 10.5f);\n            float4 _14055 = fa_gi_fetch(param_14);\n            float2 param_15 = _13935 + float2(1.5f, 10.5f);\n            float4 _14060 = fa_gi_fetch(param_15);\n            float2 param_16 = _13935 + float2(2.5f, 10.5f);\n            float4 _14065 = fa_gi_fetch(param_16);\n            float2 param_17 = _13935 + float2(3.5f, 10.5f);\n            float4 _14070 = fa_gi_fetch(param_17);\n            float2 param_18 = _13935 + float2(4.5f, 10.5f);\n            float4 _14075 = fa_gi_fetch(param_18);\n            float2 param_19 = _13935 + float2(5.5f, 10.5f);\n            float4 _14080 = fa_gi_fetch(param_19);\n            float2 param_20 = _13935 + float2(6.5f, 10.5f);\n            here += ((((((((((_14055.xyz * 0.2820948064327239990234375f) + (float3(_14055.w, _14060.xy) * _13605)) + (float3(_14060.zw, _14065.x) * _13609)) + (_14065.yzw * _13613)) + (_14070.xyz * _13620)) + (float3(_14070.w, _14075.xy) * _13627)) + (float3(_14075.zw, _14080.x) * _13636)) + (_14080.yzw * _13643)) + (fa_gi_fetch(param_20).xyz * _13656)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _14171 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_14171 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_14171 / total));\n        weights += _14171;\n        if (_13721 || (_14171 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13796, 1.0f.xxx), 2.0f);\n        }\n        if (_13588 && (_14171 > strongest))\n        {\n            strongest = _14171;\n            spacing = _13535 * _13718;\n            info.x = float(_13714);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _13531.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _14245 = !moving;\n    bool _14252;\n    if (_14245)\n    {\n        _14252 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _14252 = _14245;\n    }\n    if (_14252)\n    {\n        return;\n    }\n    float4 _14257 = slot;\n    float _14259 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _14257;\n    spacing = _14259;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _14268 = left * layer.w;\n    bool _14271 = !(left > 0.001000000047497451305389404296875f);\n    bool _14278;\n    if (!_14271)\n    {\n        _14278 = !(_14268 > 0.0f);\n    }\n    else\n    {\n        _14278 = _14271;\n    }\n    if (_14278)\n    {\n        return;\n    }\n    acc += (layer.xyz * _14268);\n    left -= _14268;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _14296 = int(_1277_fa_pv.x + 0.5f);\n    int _14301 = int(_1277_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _14301) && (i < 8); i++)\n    {\n        int param = _14296;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _14343 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _14343;\n        if (!(_14343.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_14301 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _7410 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _7418 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _7421 = int(_7410);\n    int _7424 = int(_7418);\n    float _7434 = _7418 - float(_7424);\n    int _7488 = (_7421 * 9) + _7424;\n    int _7508 = ((_7421 + 1) * 9) + _7424;\n    return lerp(lerp(_7484[_7488], _7484[_7488 + 1], _7434), lerp(_7484[_7508], _7484[_7508 + 1], _7434), _7410 - float(_7421));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _17052 = false;\n    float _17053 = 1.0f;\n    float _17054 = 1.0f;\n    float _17055 = 1.0f;\n    float _17056 = 0.0f;\n    float _17057 = 0.0f;\n    float _17058 = 0.0f;\n    float _17059 = 0.0f;\n    float _17061 = 1.0f;\n    bool _17062 = false;\n    float3 _17063 = 0.0f.xxx;\n    float _17064 = 1.0f;\n    float _17065 = 1.0f;\n    float _17066 = 1.0f;\n    float _17067 = 0.0f;\n    float _17068 = 0.0f;\n    float3 _17069 = float3(1.0f, 0.0f, 0.0f);\n    float3 _17070 = float3(0.0f, 0.0f, 1.0f);\n    float _17071 = 1.0f;\n    float _17072 = 1.0f;\n    bool _17073 = false;\n    float _17074 = 0.0f;\n    float3 _17075 = float3(1.0f, 0.0f, 0.0f);\n    float _17076 = 0.0f;\n    float _17077 = 0.0f;\n    float3 _17078 = 1.0f.xxx;\n    float _17079 = 0.0f;\n    float _7567 = clamp(s.specular, 0.0f, 1.0f);\n    float _7571 = clamp(s.ior, 1.0f, 3.0f);\n    bool _7576 = (_7567 != 1.0f) || (_7571 != 1.5f);\n    bool _7584;\n    if (!_7576)\n    {\n        _7584 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _7584 = _7576;\n    }\n    if (_7584)\n    {\n        float _7592 = (_7571 - 1.0f) / (_7571 + 1.0f);\n        f0 = lerp(min((_7592 * _7592).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _7567, s.albedo, metallic.xxx);\n        _17053 = lerp(_7567, 1.0f, metallic);\n        _17052 = true;\n    }\n    float _7619 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_7619 > 0.0f)\n    {\n        float _7627 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _17056 = _7619;\n        _17057 = _7627;\n        float _7634 = _7627 * _7627;\n        _17058 = _7634;\n        _17059 = _7634 * _7634;\n        float _7646 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _17061 = _7646;\n        _17054 = 1.0f - (_7619 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _7646, 0.0f, 1.0f), 5.0f))));\n        _17052 = true;\n    }\n    float3 _7665 = max(s.sheen_color, 0.0f.xxx);\n    float _7674 = max(_7665.x, max(_7665.y, _7665.z));\n    if (_7674 > 0.0f)\n    {\n        float _7682 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _17062 = true;\n        _17063 = _7665;\n        _17064 = _7682;\n        _17065 = _7682 * _7682;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _7682;\n        float _7699 = fa_sheen_albedo(param, param_1);\n        _17067 = _7699;\n        _17066 = 1.0f - min(_7674 * _7699, 1.0f);\n        _17052 = true;\n    }\n    _17055 = _17054 * _17066;\n    float _7718 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_7718 != 0.0f)\n    {\n        float3 _7733 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7733;\n        if (dot(_7733, _7733) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7745 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_7745.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7745.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7745.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7749 = t;\n        float3 _7750 = normalize(_7749);\n        t = _7750;\n        float3 _7775 = normalize((_7750 * cos(s.anisotropy_rotation)) + ((cross(n, _7750) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _17069 = _7775;\n        _17070 = cross(n, _7775);\n        float _7785 = roughness * roughness;\n        float _7791 = lerp(_7785, 1.0f, _7718 * _7718);\n        bool _7793 = _7718 > 0.0f;\n        _17071 = _7793 ? _7791 : _7785;\n        _17072 = _7793 ? _7785 : _7791;\n        _17068 = _7718;\n        _17052 = true;\n    }\n    float _7810 = clamp(s.hair, 0.0f, 1.0f);\n    if (_7810 > 0.0f)\n    {\n        float3 _7825 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7825;\n        if (dot(_7825, _7825) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7836 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_7836.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7836.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7836.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7840 = t_1;\n        float3 _7841 = normalize(_7840);\n        t_1 = _7841;\n        float3 _7850 = cross(n, _7841) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _17075 = normalize((t_1 * s.hair_flow.x) + (_7850 * s.hair_flow.y));\n        }\n        else\n        {\n            _17075 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7850 * sin(s.anisotropy_rotation)));\n        }\n        _17073 = true;\n        _17074 = _7810;\n        _17076 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _17077 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _17078 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _17079 = clamp(s.hair_wrap, 0.0f, 1.0f) * _7810;\n        _17052 = true;\n    }\n    FaLayers _17108 = { _17052, _17053, _17054, _17055, _17056, _17057, _17058, _17059, i.world_normal, _17061, _17062, _17063, _17064, _17065, _17066, _17067, _17068, _17069, _17070, _17071, _17072, _17073, _17074, _17075, _17076, _17077, _17078, _17079 };\n    return _17108;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_1277_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _6570 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _6570;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_1277_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _7222 = (1.0f - _1277_fa_rpa_tile.w) - _1277_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _7227 = _1277_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_7222 > 0.0005000000237487256526947021484375f)\n    {\n        if (_7227)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _1277_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _7222;\n            }\n        }\n        else\n        {\n            amb = _1277_fa_ambient.xyz * _7222;\n        }\n    }\n    bool _7277 = _1277_fa_rpa_tile.w > 0.0f;\n    if (_7277)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _1277_fa_rpa_tile.xy;\n            float param_4 = _1277_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _1277_fa_rpa_tile.w);\n        }\n    }\n    bool _7308 = _1277_fa_rpb_tile.w > 0.0f;\n    if (_7308)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _1277_fa_rpb_tile.xy;\n            float param_7 = _1277_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _1277_fa_rpb_tile.w);\n        }\n    }\n    if ((_7227 || _7277) || _7308)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _12775 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _12780 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _12785 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _12790 = fa_light_texel(param_3);\n    bool _12793 = _12790.z < 0.5f;\n    bool _12801;\n    if (!_12793)\n    {\n        _12801 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _12801 = _12793;\n    }\n    if (_12801)\n    {\n        return 0.0f.xxx;\n    }\n    float _12808 = max(_12775.w, 9.9999997473787516355514526367188e-05f);\n    float3 _12811 = _12780.xyz;\n    float3 _12815 = _12775.xyz;\n    float3 _12819 = (fa_world_pos - _12815) / _12808.xxx;\n    float3 _12828 = min(_12819 + 0.5f.xxx, (_12811 - 0.5f.xxx) - _12819);\n    float _12837 = min(_12828.x, min(_12828.y, _12828.z));\n    if (!(_12837 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _12852 = _12811 - 1.0f.xxx;\n    float3 _12853 = clamp(_12819, 0.0f.xxx, _12852);\n    float3 _12861 = min(floor(_12853), max(_12811 - 2.0f.xxx, 0.0f.xxx));\n    float3 _12865 = _12853 - _12861;\n    float3 _12876 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _12808));\n    int _12881 = int(_12785.y + 0.5f);\n    float _12886 = 0.3257350027561187744140625f * n.y;\n    float _12890 = 0.3257350027561187744140625f * n.z;\n    float _12894 = 0.3257350027561187744140625f * n.x;\n    float _12901 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _12908 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _12917 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _12924 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _12937 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _12944 = 8 + int(_12790.w);\n    float _12971;\n    float _12984;\n    float _12998;\n    for (int k = 0; k < _12944; k++)\n    {\n        float _12957 = float(k & 1);\n        float _12961 = float((k >> 1) & 1);\n        float _12965 = float((k >> 2) & 1);\n        if (_12957 > 0.5f)\n        {\n            _12971 = _12865.x;\n        }\n        else\n        {\n            _12971 = 1.0f - _12865.x;\n        }\n        if (_12961 > 0.5f)\n        {\n            _12984 = _12865.y;\n        }\n        else\n        {\n            _12984 = 1.0f - _12865.y;\n        }\n        if (_12965 > 0.5f)\n        {\n            _12998 = _12865.z;\n        }\n        else\n        {\n            _12998 = 1.0f - _12865.z;\n        }\n        float _13008 = (_12971 * _12984) * _12998;\n        if (!(_13008 > 0.0f))\n        {\n            continue;\n        }\n        float3 _13021 = min(_12861 + float3(_12957, _12961, _12965), _12852);\n        int _13041 = int(((_12785.x + _13021.x) + (_12780.x * (_13021.y + (_12780.y * _13021.z)))) + 0.5f);\n        float2 _13055 = float2(float(_13041 % _12881) * 10.0f, 1024.0f + (float(_13041 / _12881) * 11.0f));\n        float2 param_4 = _13055 + float2(9.5f, 10.5f);\n        float4 _13063 = fa_gi_fetch(param_4);\n        bool _13066 = _13063.y < 0.5f;\n        bool _13075;\n        if (!_13066)\n        {\n            _13075 = _13063.x > _12790.y;\n        }\n        else\n        {\n            _13075 = _13066;\n        }\n        if (_13075)\n        {\n            continue;\n        }\n        float3 _13087 = _12876 - (_12815 + (_13021 * _12808));\n        float _13090 = length(_13087);\n        float3 _13096 = _13087 / max(_13090, 9.9999997473787516355514526367188e-05f).xxx;\n        float _13106 = max(9.9999997473787516355514526367188e-05f, (dot(-_13096, n) + 1.0f) * 0.5f);\n        float w = _13008 * (_13106 * _13106);\n        float3 param_5 = _13096;\n        float2 param_6 = (_13055 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _13125 = fa_gi_fetch(param_6);\n        float _13132 = _13090 / max(_12785.z, 9.9999997473787516355514526367188e-05f);\n        float _13135 = _13125.x;\n        if (_13132 > _13135)\n        {\n            float _13148 = max(_13125.y - (_13135 * _13135), 0.0f);\n            float _13153 = _13132 - _13135;\n            float _13162 = _13148 / max(_13148 + (_13153 * _13153), 9.9999999600419720025001879548654e-13f);\n            w *= ((_13162 * _13162) * _13162);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _13055 + float2(0.5f, 10.5f);\n        float2 param_8 = _13055 + float2(1.5f, 10.5f);\n        float2 param_9 = _13055 + float2(2.5f, 10.5f);\n        float2 param_10 = _13055 + float2(3.5f, 10.5f);\n        float2 param_11 = _13055 + float2(4.5f, 10.5f);\n        float2 param_12 = _13055 + float2(5.5f, 10.5f);\n        float2 param_13 = _13055 + float2(6.5f, 10.5f);\n        float2 param_14 = _13055 + float2(7.5f, 10.5f);\n        float2 param_15 = _13055 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _12886)) + (fa_gi_fetch(param_9).xyz * _12890)) + (fa_gi_fetch(param_10).xyz * _12894)) + (fa_gi_fetch(param_11).xyz * _12901)) + (fa_gi_fetch(param_12).xyz * _12908)) + (fa_gi_fetch(param_13).xyz * _12917)) + (fa_gi_fetch(param_14).xyz * _12924)) + (fa_gi_fetch(param_15).xyz * _12937)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_12837 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _13286;\n    if (_1277_fa_gi.z > 0.5f)\n    {\n        _13286 = _12790.x;\n    }\n    else\n    {\n        _13286 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_12785.w * _13286);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _13306 = _1277_fa_stereo_px.x > 0.0f;\n    bool _13314;\n    if (_13306)\n    {\n        _13314 = gl_FragCoord.x >= _1277_fa_stereo_px.x;\n    }\n    else\n    {\n        _13314 = _13306;\n    }\n    float4 _13315;\n    if (_13314)\n    {\n        _13315 = _1277_fa_camera_pos_r;\n    }\n    else\n    {\n        _13315 = _1277_fa_camera_pos;\n    }\n    float3 _13327 = normalize(_13315.xyz - fa_world_pos);\n    int _13332 = int(_1277_fa_gi.x + 0.5f);\n    int _13337 = int(_1277_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _13337) && (k < 8); k++)\n    {\n        int param = _13332 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _13327;\n        float3 _13362 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _13367 = param_3 * left;\n        acc += (_13362 * _13367);\n        left -= _13367;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _14680 = 1.0f - fa_pv_cover;\n    float left = _14680;\n    if ((_1277_fa_gi.y > 0.5f) && (_14680 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _14695 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _14695;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_1277_fa_gi_px.x > 0.5f)\n    {\n        float4 _14736 = float4(fa_world_pos, 1.0f);\n        float2 _14755 = float2(dot(_1277_fa_ct_vpx, _14736), dot(_1277_fa_ct_vpy, _14736)) / max(dot(_1277_fa_ct_vpw, _14736), 9.9999997473787516355514526367188e-05f).xx;\n        float _14764;\n        if (_1277_fa_ct_a.y > 0.5f)\n        {\n            _14764 = (_14755.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _14764 = 0.5f - (_14755.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_14755.x * 0.5f) + 0.5f, _14764) * _1277_fa_ct_a.zw), int2(0, 0), int2(_1277_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_1277_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _1277_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_1277_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_1277_fa_cl_info.x) + int(_1277_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_1277_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _9396;\n    if (fa_lm.z > 0.5f)\n    {\n        _9396 = 0.0f;\n    }\n    else\n    {\n        _9396 = (1.0f - clamp(_1277_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _9412 = _1277_fa_gi_px.y > 0.5f;\n    if ((_9396 >= 1.0f) && (!_9412))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _9427 = fa_light_texel(param_1);\n    bool _9442;\n    if (_9412)\n    {\n        _9442 = (int(_9427.y + 0.5f) & (int(_1277_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _9442 = _9412;\n    }\n    if (_9442)\n    {\n        return 0.0f;\n    }\n    bool _9447 = _9396 < 1.0f;\n    bool _9453;\n    if (_9447)\n    {\n        _9453 = _9427.w > 0.5f;\n    }\n    else\n    {\n        _9453 = _9447;\n    }\n    return _9453 ? _9396 : 1.0f;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _9715 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _9721;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _9721 = normalize(_9715);\n    }\n    else\n    {\n        _9721 = normalize(_9715 - world_pos);\n    }\n    float3 _9736;\n    if (dot(gn, _9721) < 0.0f)\n    {\n        _9736 = -gn;\n    }\n    else\n    {\n        _9736 = gn;\n    }\n    return _9736;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _1339_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _1339_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_cloud_shadow(float4 e, float2 centre, float3 p, float3 l)\n{\n    float2 _1390 = ((p.xz - ((l.xz / max(l.y, 0.07999999821186065673828125f).xx) * p.y)) * float2(e.w, -e.w)) + 0.5f.xx;\n    float2 _1403 = abs(_1390 - ((centre * float2(e.w, -e.w)) + 0.5f.xx));\n    float _1409 = floor(e.z * 0.000244140625f);\n    float2 param = float2(e.z - (_1409 * 4096.0f), _1409);\n    float2 param_1 = frac(_1390);\n    return lerp(lerp(fa_cookie_sample(param, param_1), e.x.xxx, clamp((max(_1403.x, _1403.y) - 0.4199999868869781494140625f) * 12.5f, 0.0f, 1.0f).xxx), 1.0f.xxx, clamp((p.y - e.y) * 0.0024999999441206455230712890625f, 0.0f, 1.0f).xxx);\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1544 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1557 = (c - (ru * hx)) - p;\n        float3 _1563 = ru * (2.0f * hx);\n        float _1569 = max(dot(_1563, _1563), 9.9999999392252902907785028219223e-09f);\n        float _1573 = dot(_1557, _1563);\n        float t = clamp((-_1573) / _1569, 0.0f, 1.0f);\n        if (_1544)\n        {\n            float _1588 = dot(r, _1563);\n            float _1594 = _1569 - (_1588 * _1588);\n            if (abs(_1594) > (9.9999997473787516355514526367188e-06f * _1569))\n            {\n                t = clamp(((dot(r, _1557) * _1588) - _1573) / _1594, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1557) + (_1563 * t);\n    }\n    float3 q = p;\n    float _1626 = dot(r, axis);\n    bool _1633;\n    if (_1544)\n    {\n        _1633 = abs(_1626) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1633 = _1544;\n    }\n    if (_1633)\n    {\n        float _1643 = dot(c - p, axis) / _1626;\n        if (_1643 > 0.0f)\n        {\n            q = p + (r * _1643);\n        }\n    }\n    float3 _1656 = q - c;\n    float2 xy = float2(dot(_1656, ru), dot(_1656, uu));\n    if (shape > 0.5f)\n    {\n        float _1671 = length(xy);\n        if (_1671 > hx)\n        {\n            xy *= (hx / _1671);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _1150 = abs(d);\n    float _1152 = _1150.x;\n    float _1154 = _1150.y;\n    bool _1155 = _1152 >= _1154;\n    bool _1163;\n    if (_1155)\n    {\n        _1163 = _1152 >= _1150.z;\n    }\n    else\n    {\n        _1163 = _1155;\n    }\n    int _1164;\n    if (_1163)\n    {\n        _1164 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _1177;\n        if (_1154 >= _1150.z)\n        {\n            _1177 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _1177 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _1164 = _1177;\n    }\n    return _1164;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _1464 = dot(d, right);\n    float _1468 = dot(d, up);\n    float _1479;\n    if (((_1464 * _1464) + (_1468 * _1468)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _1479 = atan2(_1468, _1464) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _1479 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_1479 - floor(_1479)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1709 = fa_light_base(param);\n    bool _1713 = _1277_fa_ambient.w > 4.5f;\n    int param_1 = _1709;\n    float4 _1717 = fa_light_texel(param_1);\n    int param_2 = _1709 + 1;\n    float4 _1722 = fa_light_texel(param_2);\n    float _1725 = _1722.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1735 = _1713 && (_1725 > 2.5f);\n    fa_light_is_area = _1735;\n    bool _1737 = _1725 < 0.5f;\n    float3 l;\n    if (_1737)\n    {\n        l = normalize(_1717.xyz);\n        if (_1713)\n        {\n            int param_3 = _1709 + 6;\n            float4 _1751 = fa_light_texel(param_3);\n            float _1753 = _1751.z;\n            if (_1753 > 0.5f)\n            {\n                int param_4 = _1709 + 4;\n                float4 _1761 = fa_light_texel(param_4);\n                int param_5 = _1709 + 5;\n                float4 _1766 = fa_light_texel(param_5);\n                bool _1787 = _1753 < 1.5f;\n                bool _1794;\n                if (!_1787)\n                {\n                    _1794 = _1753 > 2.5f;\n                }\n                else\n                {\n                    _1794 = _1787;\n                }\n                if (_1794)\n                {\n                    float2 param_6 = _1751.xy;\n                    float2 param_7 = frac(float2(dot(world_pos, _1761.xyz) * _1761.w, (-dot(world_pos, _1766.xyz)) * _1766.w) + 0.5f.xx);\n                    fa_light_tint = fa_cookie_sample(param_6, param_7);\n                }\n                if (_1753 > 1.5f)\n                {\n                    int param_8 = _1709 + 7;\n                    int param_9 = _1709 + 2;\n                    float4 param_10 = fa_light_texel(param_8);\n                    float2 param_11 = float2(_1751.w, fa_light_texel(param_9).w);\n                    float3 param_12 = world_pos;\n                    float3 param_13 = l;\n                    fa_light_tint *= fa_cloud_shadow(param_10, param_11, param_12, param_13);\n                }\n            }\n        }\n    }\n    else\n    {\n        float3 _1834 = _1717.xyz;\n        float3 _1836 = _1834 - world_pos;\n        float3 to_light = _1836;\n        float _1839 = length(_1836);\n        float reach = _1839;\n        bool front = true;\n        if (_1735)\n        {\n            int param_14 = _1709 + 7;\n            reach = max(_1839 - fa_light_texel(param_14).w, 0.0f);\n            int param_15 = _1709 + 4;\n            float4 _1862 = fa_light_texel(param_15);\n            int param_16 = _1709 + 5;\n            float4 _1867 = fa_light_texel(param_16);\n            int param_17 = _1709 + 6;\n            float4 _1872 = fa_light_texel(param_17);\n            float _1873 = _1872.w;\n            int param_18 = _1709 + 2;\n            float3 _1880 = normalize(fa_light_texel(param_18).xyz);\n            bool _1882 = _1873 > 1.5f;\n            bool _1890;\n            if (!_1882)\n            {\n                _1890 = dot(_1880, to_light) < 0.0f;\n            }\n            else\n            {\n                _1890 = _1882;\n            }\n            front = _1890;\n            float3 r = 0.0f.xxx;\n            bool _1896 = _1277_fa_stereo_px.x > 0.0f;\n            bool _1907;\n            if (_1896)\n            {\n                _1907 = gl_FragCoord.x >= _1277_fa_stereo_px.x;\n            }\n            else\n            {\n                _1907 = _1896;\n            }\n            float4 _1908;\n            if (_1907)\n            {\n                _1908 = _1277_fa_camera_pos_r;\n            }\n            else\n            {\n                _1908 = _1277_fa_camera_pos;\n            }\n            float3 _1921 = _1908.xyz - world_pos;\n            bool _1925 = dot(n, n) > 0.5f;\n            bool _1933;\n            if (_1925)\n            {\n                _1933 = dot(_1921, _1921) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1933 = _1925;\n            }\n            if (_1933)\n            {\n                r = reflect(-normalize(_1921), normalize(n));\n            }\n            float3 param_19 = _1834;\n            float3 param_20 = _1880;\n            float3 param_21 = _1862.xyz;\n            float3 param_22 = _1867.xyz;\n            float param_23 = _1862.w;\n            float param_24 = _1867.w;\n            float param_25 = _1873;\n            float3 param_26 = world_pos;\n            float3 param_27 = r;\n            to_light = fa_area_point(param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27) - world_pos;\n        }\n        float _1969 = length(to_light);\n        dist = _1969;\n        l = to_light / max(_1969, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1983 = reach / max(_1717.w, 0.001000000047497451305389404296875f);\n        float _1989 = clamp(1.0f - (_1983 * _1983), 0.0f, 1.0f);\n        float _1991;\n        if (front)\n        {\n            _1991 = _1989 * _1989;\n        }\n        else\n        {\n            _1991 = 0.0f;\n        }\n        atten = _1991;\n        bool _2002 = _1725 < 2.5f;\n        if ((_1725 > 1.5f) && _2002)\n        {\n            int param_28 = _1709 + 2;\n            float4 _2010 = fa_light_texel(param_28);\n            float _2020 = _2010.w;\n            int param_29 = _1709 + 3;\n            float4 _2025 = fa_light_texel(param_29);\n            float _2026 = _2025.x;\n            float cos_inner = _2026;\n            if (_2026 > 1.5f)\n            {\n                cos_inner = lerp(_2020, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_2020, cos_inner, dot(-l, normalize(_2010.xyz)));\n        }\n        if (_1713 && (_1725 < 1.5f))\n        {\n            int param_30 = _1709 + 6;\n            float4 _2050 = fa_light_texel(param_30);\n            if (_2050.z > 0.5f)\n            {\n                float3 _2058 = -to_light;\n                int param_31 = _1709 + 4;\n                int param_32 = _1709 + 5;\n                float3 _2072 = fa_light_texel(param_31).xyz;\n                float3 _2076 = fa_light_texel(param_32).xyz;\n                float3 _2085 = float3(dot(_2058, _2072), dot(_2058, _2076), dot(_2058, cross(_2072, _2076)));\n                float3 param_33 = _2085;\n                int _2089 = fa_cube_face(param_33);\n                int param_34 = _2089;\n                float3 param_35;\n                float3 param_36;\n                fa_cube_face_basis(param_34, param_35, param_36);\n                float2 _2116 = float2(dot(_2085, cross(param_35, param_36)), dot(_2085, param_36)) / max(dot(_2085, param_35), 9.9999997473787516355514526367188e-05f).xx;\n                int _2120 = _2089 / 3;\n                float2 param_37 = _2050.xy + (float2(float(_2089 - (_2120 * 3)), float(_2120)) * 256.0f);\n                float2 param_38 = float2(0.5f + (0.5f * _2116.x), 0.5f - (0.5f * _2116.y));\n                fa_light_tint = fa_cookie_sample(param_37, param_38);\n            }\n            int param_39 = _1709 + 7;\n            float4 _2150 = fa_light_texel(param_39);\n            if (_2150.z > 0.5f)\n            {\n                int param_40 = _1709 + 2;\n                int param_41 = _1709 + 4;\n                int param_42 = _1709 + 5;\n                float2 param_43 = _2150.xy;\n                float3 param_44 = -l;\n                float3 param_45 = normalize(fa_light_texel(param_40).xyz);\n                float3 param_46 = fa_light_texel(param_41).xyz;\n                float3 param_47 = fa_light_texel(param_42).xyz;\n                atten *= fa_ies_sample(param_43, param_44, param_45, param_46, param_47);\n            }\n        }\n        else\n        {\n            if (_1713 && _2002)\n            {\n                int param_48 = _1709 + 6;\n                float4 _2197 = fa_light_texel(param_48);\n                int param_49 = _1709 + 7;\n                float4 _2202 = fa_light_texel(param_49);\n                bool _2205 = _2197.z > 0.5f;\n                bool _2212;\n                if (!_2205)\n                {\n                    _2212 = _2202.z > 0.5f;\n                }\n                else\n                {\n                    _2212 = _2205;\n                }\n                if (_2212)\n                {\n                    int param_50 = _1709 + 2;\n                    float4 _2219 = fa_light_texel(param_50);\n                    float3 _2223 = normalize(_2219.xyz);\n                    int param_51 = _1709 + 4;\n                    float4 _2228 = fa_light_texel(param_51);\n                    int param_52 = _1709 + 5;\n                    float4 _2233 = fa_light_texel(param_52);\n                    if (_2205)\n                    {\n                        float3 _2241 = -to_light;\n                        float _2248 = _2219.w;\n                        float _2264 = 0.5f / max(dot(_2241, _2223) * (sqrt(max(1.0f - (_2248 * _2248), 0.0f)) / max(_2248, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_53 = _2197.xy;\n                        float2 param_54 = float2(0.5f + (dot(_2241, _2228.xyz) * _2264), 0.5f - (dot(_2241, _2233.xyz) * _2264));\n                        fa_light_tint = fa_cookie_sample(param_53, param_54);\n                    }\n                    if (_2202.z > 0.5f)\n                    {\n                        float2 param_55 = _2202.xy;\n                        float3 param_56 = -l;\n                        float3 param_57 = _2223;\n                        float3 param_58 = _2228.xyz;\n                        float3 param_59 = _2233.xyz;\n                        atten *= fa_ies_sample(param_55, param_56, param_57, param_58, param_59);\n                    }\n                }\n            }\n        }\n    }\n    float3 _17040 = _1722.xyz * atten;\n    if (_1713)\n    {\n        _17040 *= fa_light_tint;\n    }\n    int _2333;\n    if (_1737)\n    {\n        _2333 = 0;\n    }\n    else\n    {\n        _2333 = ((_1725 > 1.5f) && (_1725 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _17051 = { l, _17040, atten, 1.0f, dist, _2333 };\n    return _17051;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _3076;\n    if (i == 0)\n    {\n        _3076 = _3088_fa_shadow_split.x;\n    }\n    else\n    {\n        float _3094;\n        if (i == 1)\n        {\n            _3094 = _3088_fa_shadow_split.y;\n        }\n        else\n        {\n            float _3102;\n            if (i == 2)\n            {\n                _3102 = _3088_fa_shadow_split.z;\n            }\n            else\n            {\n                _3102 = _3088_fa_shadow_split.w;\n            }\n            _3094 = _3102;\n        }\n        _3076 = _3094;\n    }\n    return _3076;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_3088_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3544 = fa_vsm_texel(param);\n    int _3547 = entry & 3;\n    float _3550;\n    if (_3547 == 0)\n    {\n        _3550 = _3544.x;\n    }\n    else\n    {\n        float _3558;\n        if (_3547 == 1)\n        {\n            _3558 = _3544.y;\n        }\n        else\n        {\n            float _3566;\n            if (_3547 == 2)\n            {\n                _3566 = _3544.z;\n            }\n            else\n            {\n                _3566 = _3544.w;\n            }\n            _3558 = _3566;\n        }\n        _3550 = _3558;\n    }\n    return _3550;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3593 = 0.125f * exp2(float(level));\n    float _3599 = exp2(float(got - level));\n    float _3622 = _3593 * _3599;\n    return float4(_3088_fa_vsm_win[got].xy + (floor((page + floor(((_3088_fa_vsm_win[level].xy - _3088_fa_vsm_win[got].xy) / _3593.xx) + 0.5f.xx)) / _3599.xx) * _3622), _3622, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3641 = 0.125f * exp2(float(level));\n    float2 _3650 = floor((at - _3088_fa_vsm_win[level].xy) / _3641.xx);\n    float _3652 = _3650.x;\n    bool _3653 = _3652 < 0.0f;\n    bool _3660;\n    if (!_3653)\n    {\n        _3660 = _3650.y < 0.0f;\n    }\n    else\n    {\n        _3660 = _3653;\n    }\n    bool _3667;\n    if (!_3660)\n    {\n        _3667 = _3652 >= 64.0f;\n    }\n    else\n    {\n        _3667 = _3660;\n    }\n    bool _3674;\n    if (!_3667)\n    {\n        _3674 = _3650.y >= 64.0f;\n    }\n    else\n    {\n        _3674 = _3667;\n    }\n    if (_3674)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3690 = (int2(_3088_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3650)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3690.y * 64) + _3690.x;\n    float _3702 = fa_vsm_entry(param, param_1);\n    if (_3702 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3714 = (int(_3702 + 0.5f) >> 14) & 15;\n    if (_3714 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3714;\n        float2 param_4 = _3650;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3702);\n    }\n    return float4(_3088_fa_vsm_win[level].xy + (_3650 * _3641), _3641, _3702);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3751 = int(found.w + 0.5f);\n    int _3759 = (_3751 & 16383) - 1;\n    int _3765 = int(_3088_fa_vsm_az.w + 0.5f);\n    float _3769 = found.z * 0.0078125f;\n    float _3774;\n    if (_3088_fa_shadow_bias.y > 0.0f)\n    {\n        _3774 = _3088_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3774 = found.z * 0.01171875f;\n    }\n    float _3787 = _3774 * b.z;\n    int _3813 = _3759 / _3765;\n    float2 _3824 = float2(float(_3759 - (_3813 * _3765)), float(_3813)) * 136.0f;\n    uv = ((_3824 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3787)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _3088_fa_vsm_atlas.xy;\n    rect = float4((_3824 + 0.5f.xx) / _3088_fa_vsm_atlas.xy, (_3824 + 135.5f.xx) / _3088_fa_vsm_atlas.xy);\n    float _3858 = max(_3088_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3863;\n    if (_3088_fa_shadow_bias.x > 0.0f)\n    {\n        _3863 = _3088_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3863 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3787)) - _3088_fa_vsm_ax.w) * _3088_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3863 * (1.0f + (0.5f * b.w))) / _3858), _3769, _3858, ((_3769 * min(b.w, 3.0f)) * 0.5f) / _3858);\n    fa_vsm_fresh = float(_3751 >> 18);\n    return (_3751 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _3391 = max(_3088_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _3396 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3402 = sqrt(1.0f - (_3396 * _3396));\n    float _3410 = min(_3402 / max(_3396, 0.20000000298023223876953125f), 4.0f);\n    float _3415;\n    if (_3088_fa_shadow_bias.y > 0.0f)\n    {\n        _3415 = _3088_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3415 = 1.5f * _3088_fa_shadow_info[ci].x;\n    }\n    float4 _3440 = mul(float4(world + (n * (_3415 * _3402)), 1.0f), _3088_fa_shadow_mat[ci]);\n    rect = _3088_fa_shadow_rect[ci];\n    uv = _3440.xy;\n    z = 0.0f.xxxx;\n    float _3448 = _3440.x;\n    bool _3451 = _3448 < rect.x;\n    bool _3460;\n    if (!_3451)\n    {\n        _3460 = _3448 > rect.z;\n    }\n    else\n    {\n        _3460 = _3451;\n    }\n    bool _3469;\n    if (!_3460)\n    {\n        _3469 = _3440.y < rect.y;\n    }\n    else\n    {\n        _3469 = _3460;\n    }\n    bool _3478;\n    if (!_3469)\n    {\n        _3478 = _3440.y > rect.w;\n    }\n    else\n    {\n        _3478 = _3469;\n    }\n    bool _3485;\n    if (!_3478)\n    {\n        _3485 = _3440.z > 1.0f;\n    }\n    else\n    {\n        _3485 = _3478;\n    }\n    if (_3485)\n    {\n        return false;\n    }\n    float _3494;\n    if (_3088_fa_shadow_bias.x > 0.0f)\n    {\n        _3494 = _3088_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3494 = 1.5f * _3088_fa_shadow_info[ci].x;\n    }\n    z = float4(_3440.z - ((_3494 * (1.0f + (0.5f * _3410))) / _3391), _3088_fa_shadow_info[ci].x, _3391, ((_3088_fa_shadow_info[ci].x * min(_3410, 3.0f)) * 0.5f) / _3391);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _3135 = fa_shadow_depth(param, param_1);\n    float _3139;\n    if (conv.x < 0.5f)\n    {\n        _3139 = _3135;\n    }\n    else\n    {\n        _3139 = (conv.y * conv.z) / (conv.z - (_3135 * (conv.z - conv.y)));\n    }\n    return _3139;\n}\n\nfloat fa_shadow_noise()\n{\n    float _3037;\n    if (gl_FragCoord.x >= _1277_fa_stereo_px.x)\n    {\n        _3037 = _1277_fa_stereo_px.x;\n    }\n    else\n    {\n        _3037 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_3037, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _3185 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _3191 = float2(cos(_3185), sin(_3185));\n    float2 dir = _3191;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _3200;\n        if (k < 0.0f)\n        {\n            _3200 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _3200 = k;\n        }\n        float _3222 = clamp((_3200 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _3240 = sqrt((float(i) + 0.5f) * 0.0625f) * _3222;\n            float2 param_3 = uv + (dir * (_3088_fa_shadow_bias.zw * _3240));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _3254 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_3254 < (zr - (_3240 * plane)))\n            {\n                sum += _3254;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _3282 = sum / cnt;\n        float _3292;\n        if (k < 0.0f)\n        {\n            _3292 = (-k) / max(_3282, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _3292 = k;\n        }\n        fa_shadow_want = ((max(zr - _3282, 0.0f) * unit) * _3292) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _3191;\n    }\n    float lit = 0.0f;\n    int _3326 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _3326; i_1++)\n    {\n        float _3345 = sqrt((float(i_1) + 0.5f) / float(_3326)) * radius;\n        float2 param_7 = uv + (dir * (_3088_fa_shadow_bias.zw * _3345));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_3345 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_3326);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_1277_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4846 = int(_3088_fa_shadow_cfg.x + 0.5f);\n    if (_4846 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4855 = _3088_fa_shadow_lcfg.y > 0.5f;\n    float _4865 = dot(world - _3088_fa_shadow_eye.xyz, _3088_fa_shadow_fwd.xyz);\n    float _4868;\n    if (_4855)\n    {\n        _4868 = _3088_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4846 - 1;\n        _4868 = fa_shadow_split_at(param);\n    }\n    if (_4865 > _4868)\n    {\n        return 1.0f;\n    }\n    int _4890 = int(_3088_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4855)\n    {\n        int _4907 = int(_3088_fa_vsm_sel.w + 0.5f);\n        float _4922 = log2(max(((_3088_fa_vsm_sel.x * _4865) + _3088_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _3088_fa_vsm_sel.z;\n        int _4927 = clamp(int(floor(_4922)), 0, _4907);\n        own = _4927;\n        if (((_3088_fa_shadow_cfg.y > 0.0f) && (_4922 > 0.0f)) && (_4927 < _4907))\n        {\n            t = clamp((frac(_4922) - (1.0f - _3088_fa_shadow_cfg.y)) / _3088_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4952 = (_4890 == 2) && (own < _4907);\n        wide = _4952;\n        int _4954;\n        if (_4952)\n        {\n            _4954 = min((own + 2), _4907);\n        }\n        else\n        {\n            _4954 = own;\n        }\n        m = _4954;\n        end = _4907 + 1;\n        tries = _4907 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4970 = _4846 > 1;\n        bool _4977;\n        if (_4970)\n        {\n            _4977 = _4865 > _3088_fa_shadow_split.x;\n        }\n        else\n        {\n            _4977 = _4970;\n        }\n        if (_4977)\n        {\n            m = 1;\n        }\n        bool _4981 = _4846 > 2;\n        bool _4988;\n        if (_4981)\n        {\n            _4988 = _4865 > _3088_fa_shadow_split.y;\n        }\n        else\n        {\n            _4988 = _4981;\n        }\n        if (_4988)\n        {\n            m = 2;\n        }\n        bool _4992 = _4846 > 3;\n        bool _4999;\n        if (_4992)\n        {\n            _4999 = _4865 > _3088_fa_shadow_split.z;\n        }\n        else\n        {\n            _4999 = _4992;\n        }\n        if (_4999)\n        {\n            m = 3;\n        }\n        int _5003 = min(_4846, 4);\n        end = _5003;\n        tries = _5003;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4855)\n    {\n        pa = float4(dot(world, _3088_fa_vsm_ax.xyz), dot(world, _3088_fa_vsm_ay.xyz), dot(n, _3088_fa_vsm_ax.xyz), dot(n, _3088_fa_vsm_ay.xyz));\n        float _5039 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _5045 = sqrt(1.0f - (_5039 * _5039));\n        pb = float4(dot(world, _3088_fa_vsm_az.xyz), dot(n, _3088_fa_vsm_az.xyz), _5045, min(_5045 / max(_5039, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _5138;\n    int _5209;\n    float _5237;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4855)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _5092 = fa_vsm_page_at(param_1, param_2);\n            float _5094 = _5092.w;\n            bool _5095 = _5094 >= 0.0f;\n            has = _5095;\n            none = (_5094 > (-1.5f)) && (!_5095);\n            if (_5095)\n            {\n                float4 param_3 = _5092;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _5115 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _5115;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _5131 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _5131;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _5138 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _5138 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4890;\n            float param_25 = _3088_fa_shadow_cfg.w;\n            float param_26 = _5138;\n            float _5180 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _5180;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _5209 = end;\n            }\n            else\n            {\n                _5209 = m + 1;\n            }\n            m = _5209;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4855)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_3088_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _5237 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _5237 = _3088_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _5256 = _3088_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _5237, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4865 - (fa_shadow_split_at(param_29) - _5256)) / _5256, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4855)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4855)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _5305 = max(_3088_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _3088_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4865 - (_3088_fa_shadow_split.x - _5305)) / _5305, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _5326;\n        if ((found + 1) < _4846)\n        {\n            _5326 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _5326 = 1.0f;\n        }\n        s = lerp(s, _5326, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5516 = _1277_fa_ct_b.y > 0.5f;\n    bool _5522;\n    if (_5516)\n    {\n        _5522 = _1277_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5522 = _5516;\n    }\n    if (_5522)\n    {\n        float _5536 = dot(_1277_fa_ct_fwd.xyz, fa_world_pos) + _1277_fa_ct_fwd.w;\n        float4 _5544 = float4(fa_world_pos, 1.0f);\n        float _5550 = dot(_1277_fa_ct_vpw, _5544);\n        if (_5550 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5569 = float2(dot(_1277_fa_ct_vpx, _5544), dot(_1277_fa_ct_vpy, _5544)) / _5550.xx;\n            float _5574 = (_5569.x * 0.5f) + 0.5f;\n            float _5578;\n            if (_1277_fa_ct_a.y > 0.5f)\n            {\n                _5578 = (_5569.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5578 = 0.5f - (_5569.y * 0.5f);\n            }\n            bool _5594 = _5574 >= 0.0f;\n            bool _5600;\n            if (_5594)\n            {\n                _5600 = _5574 < 1.0f;\n            }\n            else\n            {\n                _5600 = _5594;\n            }\n            bool _5606;\n            if (_5600)\n            {\n                _5606 = _5578 >= 0.0f;\n            }\n            else\n            {\n                _5606 = _5600;\n            }\n            bool _5612;\n            if (_5606)\n            {\n                _5612 = _5578 < 1.0f;\n            }\n            else\n            {\n                _5612 = _5606;\n            }\n            if (_5612)\n            {\n                int2 _5628 = clamp(int2(float2(_5574, _5578) * _1277_fa_ct_a.zw), int2(0, 0), int2(_1277_fa_ct_a.zw) - int2(1, 1));\n                float4 _5635 = fa_screen_tex.Load(int3(_5628, 0));\n                bool _5638 = _5635.w > 0.5f;\n                bool _5654;\n                if (_5638)\n                {\n                    _5654 = abs(_5536 - _5635.x) <= (((0.00200000009499490261077880859375f * _5536) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5654 = _5638;\n                }\n                if (_5654)\n                {\n                    rt_hit = true;\n                    rt_vis = _5635.y;\n                    if (_1277_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _5674 = fa_screen_tex.Load(int3(_5628 + int2(int(_1277_fa_ct_a.z), 0), 0));\n                        float _5675 = _5674.x;\n                        if (_5675 < 16777214.0f)\n                        {\n                            float param = _5675;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5688 = _1277_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _5688)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5701 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5701;\n    }\n    if (rt_hit)\n    {\n        float _5706;\n        if (_5688)\n        {\n            _5706 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5706 = rt_vis;\n        }\n        return _5706;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5724 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5731 = fa_screen_tex.Load(int3(_5724, 0));\n    bool _5734 = _5731.w > 0.5f;\n    bool _5744;\n    if (_5734)\n    {\n        _5744 = abs(d - _5731.x) <= tol;\n    }\n    else\n    {\n        _5744 = _5734;\n    }\n    if (_5744)\n    {\n        best = min(best, mod(floor(_5731.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5724;\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3921 = int(face.y + 0.5f);\n    int _3932 = 32 >> _3921;\n    int _3935 = 32 >> ((want < _3921) ? _3921 : want);\n    int n = _3935;\n    float2 _3947 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3959 = int2(clamp(floor(_3947 * float(_3935)), 0.0f.xx, float(_3935 - 1).xx));\n    int2 page = _3959;\n    int _3977 = (((((_3932 * _3932) - (_3935 * _3935)) * 4) / 3) + (_3959.y * _3935)) + _3959.x;\n    int param = int(face.x + 0.5f) + (_3977 >> 2);\n    float4 _3987 = fa_light_texel(param);\n    int _3990 = _3977 & 3;\n    float _3994;\n    if (_3990 == 0)\n    {\n        _3994 = _3987.x;\n    }\n    else\n    {\n        float _4002;\n        if (_3990 == 1)\n        {\n            _4002 = _3987.y;\n        }\n        else\n        {\n            float _4010;\n            if (_3990 == 2)\n            {\n                _4010 = _3987.z;\n            }\n            else\n            {\n                _4010 = _3987.w;\n            }\n            _4002 = _4010;\n        }\n        _3994 = _4002;\n    }\n    if (_3994 < 0.5f)\n    {\n        return -1;\n    }\n    int _4029 = int(_3994 + 0.5f);\n    int _4033 = (_4029 >> 14) & 15;\n    int _4035 = 32 >> _4033;\n    n = _4035;\n    float _4038 = float(_4035);\n    page = int2(clamp(floor(_3947 * _4038), 0.0f.xx, float(_4035 - 1).xx));\n    int _4050 = (_4029 & 16383) - 1;\n    int _4055 = int(_3088_fa_vsm_az.w + 0.5f);\n    float _4066 = ((2.0f * face.z) * q.z) / (_4038 * 128.0f);\n    float _4071;\n    if (biases.y > 0.0f)\n    {\n        _4071 = biases.y;\n    }\n    else\n    {\n        _4071 = 1.5f * _4066;\n    }\n    float3 _4085 = q + (dq * _4071);\n    float _4093 = _4085.z;\n    int _4113 = _4050 / _4055;\n    float2 _4123 = float2(float(_4050 - (_4113 * _4055)), float(_4113)) * 136.0f;\n    uv = ((_4123 + 4.0f.xx) + clamp(((((_4085.xy / ((2.0f * face.z) * max(_4093, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _3088_fa_vsm_atlas.xy;\n    rect = float4((_4123 + 0.5f.xx) / _3088_fa_vsm_atlas.xy, (_4123 + 135.5f.xx) / _3088_fa_vsm_atlas.xy);\n    float _4153;\n    if (biases.x > 0.0f)\n    {\n        _4153 = biases.x;\n    }\n    else\n    {\n        _4153 = 1.5f * _4066;\n    }\n    z = float4(_4093 - (_4153 * (1.0f + (0.5f * biases.z))), _4066, (_4066 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_4029 >> 18);\n    return _4033;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _4187 = _1277_fa_pbr.z < 0.5f;\n    bool _4194;\n    if (!_4187)\n    {\n        _4194 = _3088_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _4194 = _4187;\n    }\n    if (_4194)\n    {\n        return 1.0f;\n    }\n    int param = (int(_3088_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _4207 = fa_light_texel(param);\n    float _4208 = _4207.x;\n    if (_4208 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _4217 = int(_4208 + 0.5f);\n    int param_1 = _4217;\n    float4 _4221 = fa_light_texel(param_1);\n    int param_2 = _4217 + 1;\n    float4 _4226 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _4229 = _4221.y;\n    if (_4229 > 0.0f)\n    {\n        float _4246 = 1.0f - smoothstep(0.75f * _4229, _4229, length(world - _3088_fa_shadow_eye.xyz));\n        fade = _4246;\n        if (_4246 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _4254 = _4221.x;\n    bool _4255 = _4254 > 2.5f;\n    int face = 0;\n    bool _4259 = _4254 > 3.5f;\n    bool _4271;\n    if (!_4259)\n    {\n        bool _4264 = !_4255;\n        bool _4270;\n        if (_4264)\n        {\n            _4270 = _4254 > 1.5f;\n        }\n        else\n        {\n            _4270 = _4264;\n        }\n        _4271 = _4270;\n    }\n    else\n    {\n        _4271 = _4259;\n    }\n    if (_4271)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _4285 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _4291 = sqrt(1.0f - (_4285 * _4285));\n    int _4296 = int(_4221.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_4255)\n    {\n        int param_4 = _4217 + 2;\n        float4 _4315 = fa_light_texel(param_4);\n        int param_5 = (_4217 + 3) + face;\n        float4 _4322 = fa_light_texel(param_5);\n        if (_4322.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _4333 = world - lpos;\n        float3 axis;\n        if (_4259)\n        {\n            int param_6 = face;\n            float3 param_7 = _4333;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _4291;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _4217 + 4;\n            float3 _4363 = fa_light_texel(param_12).xyz;\n            int param_13 = _4217 + 5;\n            float3 _4369 = fa_light_texel(param_13).xyz;\n            int param_14 = _4217 + 6;\n            float3 _4375 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_4333, _4363), dot(_4333, _4369), dot(_4333, _4375));\n            float3 _4395 = float3(dot(n, _4363), dot(n, _4369), dot(n, _4375));\n            axis = _4395;\n            dq = _4395 * _4291;\n        }\n        planes = _4315.xy;\n        bool _4405 = q.z < _4315.x;\n        bool _4414;\n        if (!_4405)\n        {\n            _4414 = q.z > planes.y;\n        }\n        else\n        {\n            _4414 = _4405;\n        }\n        bool _4427;\n        if (!_4414)\n        {\n            _4427 = abs(q.x) > (_4315.w * q.z);\n        }\n        else\n        {\n            _4427 = _4414;\n        }\n        bool _4440;\n        if (!_4427)\n        {\n            _4440 = abs(q.y) > (_4315.w * q.z);\n        }\n        else\n        {\n            _4440 = _4427;\n        }\n        if (_4440)\n        {\n            return 1.0f;\n        }\n        float _4447 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_4226.xy, min(sqrt(1.0f - (_4447 * _4447)) / max(abs(dot(n, _4333)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_4322.xy, _4315.w, 0.0f);\n        int _4520 = clamp(int(floor(log2(max(max((_3088_fa_vsm_sel.x * dot(world - _3088_fa_shadow_eye.xyz, _3088_fa_shadow_fwd.xyz)) + _3088_fa_vsm_sel.y, 0.0f) / max(_4315.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _4226.z)), int(_4322.z + 0.5f), 5);\n        own = _4520;\n        bool _4525 = (_4296 == 2) && (_4520 < 5);\n        wide = _4525;\n        tries = _4525 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4534 = (_4217 + 2) + (face * 6);\n        int param_15 = _4534;\n        int param_16 = _4534 + 1;\n        int param_17 = _4534 + 3;\n        float4 _4548 = fa_light_texel(param_17);\n        int param_18 = _4534 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4534 + 5;\n        float4 _4557 = fa_light_texel(param_19);\n        float _4569 = _4557.x * max(dot(_4548, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4586 = clamp(dot(n, _4548.xyz), -1.0f, 1.0f);\n        float _4605 = min(sqrt(1.0f - (_4586 * _4586)) / max(abs(dot(n, world - lpos)) / max(dot(_4548, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4608 = _4226.y;\n        float _4610;\n        if (_4608 > 0.0f)\n        {\n            _4610 = _4608;\n        }\n        else\n        {\n            _4610 = 1.5f * _4569;\n        }\n        float4 _4630 = float4(world + (n * (_4610 * _4291)), 1.0f);\n        float _4634 = dot(_4548, _4630);\n        if (_4634 < _4557.y)\n        {\n            return 1.0f;\n        }\n        float2 _4651 = float2(dot(fa_light_texel(param_15), _4630), dot(fa_light_texel(param_16), _4630)) / _4634.xx;\n        uv = _4651;\n        bool _4656 = _4651.x < rect.x;\n        bool _4665;\n        if (!_4656)\n        {\n            _4665 = uv.x > rect.z;\n        }\n        else\n        {\n            _4665 = _4656;\n        }\n        bool _4674;\n        if (!_4665)\n        {\n            _4674 = uv.y < rect.y;\n        }\n        else\n        {\n            _4674 = _4665;\n        }\n        bool _4683;\n        if (!_4674)\n        {\n            _4683 = uv.y > rect.w;\n        }\n        else\n        {\n            _4683 = _4674;\n        }\n        if (_4683)\n        {\n            return 1.0f;\n        }\n        float _4689 = _4226.x;\n        float _4691;\n        if (_4689 > 0.0f)\n        {\n            _4691 = _4689;\n        }\n        else\n        {\n            _4691 = 1.5f * _4569;\n        }\n        z = float4(_4634 - (_4691 * (1.0f + (0.5f * _4605))), _4569, (_4569 * min(_4605, 3.0f)) * 0.5f, 0.0f);\n        planes = _4557.yz;\n    }\n    float s = -1.0f;\n    int _4731;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4763;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_4255)\n        {\n            if (wide)\n            {\n                _4731 = min((own + 2), 5);\n            }\n            else\n            {\n                _4731 = own;\n            }\n            int param_20 = _4731;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4752 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4752;\n            if (_4752 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4763 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4763 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _4296;\n        float param_37 = _4221.w;\n        float param_38 = _4763;\n        float _4806 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4806 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4806;\n        if (_4255)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4826;\n    if (s < 0.0f)\n    {\n        _4826 = 1.0f;\n    }\n    else\n    {\n        _4826 = lerp(1.0f, s, fade);\n    }\n    return _4826;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _6107 = _1277_fa_ct_b.w > 0.5f;\n    bool _6113;\n    if (_6107)\n    {\n        _6113 = _1277_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _6113 = _6107;\n    }\n    bool _6119;\n    if (_6113)\n    {\n        _6119 = _3088_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _6119 = _6113;\n    }\n    if (_6119)\n    {\n        int param = (int(_3088_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _6131 = fa_light_texel(param);\n        float _6132 = _6131.z;\n        if (_6132 > 0.5f)\n        {\n            traced = true;\n            float _6145 = dot(_1277_fa_ct_fwd.xyz, world) + _1277_fa_ct_fwd.w;\n            float _6150 = fa_rt_slope;\n            float _6151 = ((0.00200000009499490261077880859375f * _6145) + 0.00999999977648258209228515625f) + _6150;\n            float4 _6157 = float4(world, 1.0f);\n            float _6162 = dot(_1277_fa_ct_vpw, _6157);\n            if (_6162 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _6179 = float2(dot(_1277_fa_ct_vpx, _6157), dot(_1277_fa_ct_vpy, _6157)) / _6162.xx;\n                float _6184 = (_6179.x * 0.5f) + 0.5f;\n                float _6188;\n                if (_1277_fa_ct_a.y > 0.5f)\n                {\n                    _6188 = (_6179.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _6188 = 0.5f - (_6179.y * 0.5f);\n                }\n                bool _6204 = _6184 >= 0.0f;\n                bool _6210;\n                if (_6204)\n                {\n                    _6210 = _6184 < 1.0f;\n                }\n                else\n                {\n                    _6210 = _6204;\n                }\n                bool _6216;\n                if (_6210)\n                {\n                    _6216 = _6188 >= 0.0f;\n                }\n                else\n                {\n                    _6216 = _6210;\n                }\n                bool _6222;\n                if (_6216)\n                {\n                    _6222 = _6188 < 1.0f;\n                }\n                else\n                {\n                    _6222 = _6216;\n                }\n                if (_6222)\n                {\n                    int2 _6229 = int2(_1277_fa_ct_a.zw);\n                    int2 _6240 = clamp(int2(float2(_6184, _6188) * _1277_fa_ct_a.zw), int2(0, 0), _6229 - int2(1, 1));\n                    bool _6243 = _6132 < 1.5f;\n                    float _6244;\n                    if (_6243)\n                    {\n                        _6244 = 1.0f;\n                    }\n                    else\n                    {\n                        _6244 = (_6132 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _6258 = fa_screen_tex.Load(int3(_6240, 0));\n                    bool _6261 = _6258.w > 0.5f;\n                    bool _6271;\n                    if (_6261)\n                    {\n                        _6271 = abs(_6145 - _6258.x) <= _6151;\n                    }\n                    else\n                    {\n                        _6271 = _6261;\n                    }\n                    if (_6271)\n                    {\n                        best = mod(floor(_6258.z / _6244), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _6240;\n                    }\n                    else\n                    {\n                        int2 param_1 = _6240 + int2(-1, -1);\n                        int2 param_2 = _6229;\n                        float param_3 = _6145;\n                        float param_4 = _6151;\n                        float param_5 = _6244;\n                        float param_6 = best;\n                        float _6296 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _6296;\n                        int2 param_7 = _6240 + int2(0, -1);\n                        int2 param_8 = _6229;\n                        float param_9 = _6145;\n                        float param_10 = _6151;\n                        float param_11 = _6244;\n                        float param_12 = _6296;\n                        float _6310 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _6310;\n                        int2 param_13 = _6240 + int2(1, -1);\n                        int2 param_14 = _6229;\n                        float param_15 = _6145;\n                        float param_16 = _6151;\n                        float param_17 = _6244;\n                        float param_18 = _6310;\n                        float _6324 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _6324;\n                        int2 param_19 = _6240 + int2(-1, 0);\n                        int2 param_20 = _6229;\n                        float param_21 = _6145;\n                        float param_22 = _6151;\n                        float param_23 = _6244;\n                        float param_24 = _6324;\n                        float _6338 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _6338;\n                        int2 param_25 = _6240 + int2(1, 0);\n                        int2 param_26 = _6229;\n                        float param_27 = _6145;\n                        float param_28 = _6151;\n                        float param_29 = _6244;\n                        float param_30 = _6338;\n                        float _6352 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _6352;\n                        int2 param_31 = _6240 + int2(-1, 1);\n                        int2 param_32 = _6229;\n                        float param_33 = _6145;\n                        float param_34 = _6151;\n                        float param_35 = _6244;\n                        float param_36 = _6352;\n                        float _6366 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _6366;\n                        int2 param_37 = _6240 + int2(0, 1);\n                        int2 param_38 = _6229;\n                        float param_39 = _6145;\n                        float param_40 = _6151;\n                        float param_41 = _6244;\n                        float param_42 = _6366;\n                        float _6380 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _6380;\n                        int2 param_43 = _6240 + int2(1, 1);\n                        int2 param_44 = _6229;\n                        float param_45 = _6145;\n                        float param_46 = _6151;\n                        float param_47 = _6244;\n                        float param_48 = _6380;\n                        float _6394 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _6394;\n                    }\n                    if ((_1277_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _6413 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_6229.x, 0), 0));\n                        float _6417;\n                        if (_6243)\n                        {\n                            _6417 = _6413.y;\n                        }\n                        else\n                        {\n                            float _6425;\n                            if (_6132 < 2.5f)\n                            {\n                                _6425 = _6413.z;\n                            }\n                            else\n                            {\n                                _6425 = _6413.w;\n                            }\n                            _6417 = _6425;\n                        }\n                        if (_6417 < 16777214.0f)\n                        {\n                            float param_49 = _6417;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _6444 = !traced;\n    bool _6451;\n    if (!_6444)\n    {\n        _6451 = _1277_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _6451 = _6444;\n    }\n    if (_6451)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _6464 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _6464;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _8595 = _1277_fa_ct_a.x < 0.5f;\n    bool _8602;\n    if (!_8595)\n    {\n        _8602 = _3088_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _8602 = _8595;\n    }\n    if (_8602)\n    {\n        return 1.0f;\n    }\n    int param = (int(_3088_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _8615 = fa_light_texel(param);\n    float _8616 = _8615.y;\n    float len = _8616;\n    if (_8616 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _8626 = _1277_fa_stereo_px.x > 0.0f;\n    bool _8634;\n    if (_8626)\n    {\n        _8634 = gl_FragCoord.x >= _1277_fa_stereo_px.x;\n    }\n    else\n    {\n        _8634 = _8626;\n    }\n    float4 _8635;\n    if (_8634)\n    {\n        _8635 = _1277_fa_camera_pos_r;\n    }\n    else\n    {\n        _8635 = _1277_fa_camera_pos;\n    }\n    float _8646 = length(world - _8635.xyz);\n    float _8655 = 1.0f - smoothstep(0.5f * _1277_fa_ct_b.x, _1277_fa_ct_b.x, _8646);\n    if (_8655 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _8661 = len;\n    float _8664 = min(_8661, 0.89999997615814208984375f * dist);\n    len = _8664;\n    float _8669 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _8646);\n    float _8674 = _8669 + (0.5f * _8664);\n    float3 _8680 = world + (gn * _8669);\n    float _8682 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _8743;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8697 = (float(k) + _8682) * 0.083333335816860198974609375f;\n        float3 _8705 = _8680 + (l * (_8697 * len));\n        float4 _8711 = float4(_8705, 1.0f);\n        float _8716 = dot(_1277_fa_ct_vpw, _8711);\n        if (_8716 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _8734 = float2(dot(_1277_fa_ct_vpx, _8711), dot(_1277_fa_ct_vpy, _8711)) / _8716.xx;\n        float _8738 = _8734.x * 0.5f;\n        float _8739 = _8738 + 0.5f;\n        if (_1277_fa_ct_a.y > 0.5f)\n        {\n            _8743 = (_8734.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8743 = 0.5f - (_8734.y * 0.5f);\n        }\n        bool _8759 = _8739 < 0.0f;\n        bool _8766;\n        if (!_8759)\n        {\n            _8766 = _8739 >= 1.0f;\n        }\n        else\n        {\n            _8766 = _8759;\n        }\n        bool _8773;\n        if (!_8766)\n        {\n            _8773 = _8743 < 0.0f;\n        }\n        else\n        {\n            _8773 = _8766;\n        }\n        bool _8780;\n        if (!_8773)\n        {\n            _8780 = _8743 >= 1.0f;\n        }\n        else\n        {\n            _8780 = _8773;\n        }\n        if (_8780)\n        {\n            break;\n        }\n        float4 _8804 = fa_screen_tex.Load(int3(clamp(int2(float2(_8739, _8743) * _1277_fa_ct_a.zw), int2(0, 0), int2(_1277_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_8804.w < 0.5f)\n        {\n            continue;\n        }\n        float _8822 = (dot(_1277_fa_ct_fwd.xyz, _8705) + _1277_fa_ct_fwd.w) - _8804.x;\n        if ((_8822 > _8669) && (_8822 < _8674))\n        {\n            occ = max(occ, (1.0f - (_8697 * _8697)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_8739, 0.5f - _8738), min(_8743, 1.0f - _8743))));\n        }\n    }\n    return 1.0f - (occ * _8655);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _9520 = fa_baked_keep(param);\n    if (_9520 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _17121 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _17121;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _9546 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _17123 = _9546.color;\n    float _17124 = _9546.attenuation;\n    float _17125 = _9546.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _9550 = shadow_always || fa_light_is_area;\n    bool _9557;\n    if (!_9550)\n    {\n        _9557 = _3088_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _9557 = _9550;\n    }\n    bool _9566;\n    if (!_9557)\n    {\n        _9566 = dot(seen, _9546.direction) > 0.0f;\n    }\n    else\n    {\n        _9566 = _9557;\n    }\n    bool _9575;\n    if (!_9566)\n    {\n        _9575 = dot(coat, _9546.direction) > 0.0f;\n    }\n    else\n    {\n        _9575 = _9566;\n    }\n    bool _9582;\n    if (_9575)\n    {\n        _9582 = _9546.type == 0;\n    }\n    else\n    {\n        _9582 = _9575;\n    }\n    if (_9582 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _9546.direction;\n        float _9593 = fa_shadow_factor(param_5, param_6);\n        _17125 = _9593;\n        _17123 = (_17123 * _9593) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9610;\n        if (_9575)\n        {\n            _9610 = _9546.type != 0;\n        }\n        else\n        {\n            _9610 = _9575;\n        }\n        bool _9616;\n        if (_9610)\n        {\n            _9616 = _17124 > 0.0f;\n        }\n        else\n        {\n            _9616 = _9610;\n        }\n        if (_9616)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _9546.direction;\n            float _9635 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _17125 = _9635;\n            _17123 = (_17123 * _9635) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9654;\n    if (_9575)\n    {\n        _9654 = _1277_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _9654 = _9575;\n    }\n    bool _9660;\n    if (_9654)\n    {\n        _9660 = _17124 > 0.0f;\n    }\n    else\n    {\n        _9660 = _9654;\n    }\n    if (_9660)\n    {\n        float _9667;\n        if (_9546.type == 0)\n        {\n            _9667 = 1000000000.0f;\n        }\n        else\n        {\n            _9667 = _9546._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _9546.direction;\n        float param_18 = _9667;\n        float _9685 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _17125 *= _9685;\n        _17123 *= _9685;\n    }\n    float _9698 = _17124;\n    float _9699 = _9698 * _9520;\n    _17124 = _9699;\n    float3 _9703 = _17123;\n    float3 _9704 = _9703 * _9520;\n    _17123 = _9704;\n    LightSample _17140 = { _9546.direction, _9704, _9699, _17125, _9546._distance, _9546.type };\n    return _17140;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _9775 = v - (n * dot(v, n));\n    float3 t = _9775;\n    float _9779 = dot(_9775, _9775);\n    float l2 = _9779;\n    if (_9779 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _9789;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _9789 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _9789 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _9789;\n        l2 = dot(_9789, _9789);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _10176;\n    if ((j == 0) || (j == 7))\n    {\n        _10176 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _10186;\n        if ((j == 3) || (j == 4))\n        {\n            _10186 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _10186 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _10176 = _10186;\n    }\n    float _10207;\n    if ((j == 1) || (j == 2))\n    {\n        _10207 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _10216;\n        if ((j == 5) || (j == 6))\n        {\n            _10216 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _10216 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _10207 = _10216;\n    }\n    return (pc + (ex * _10176)) + (ey * _10207);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _9824 = dot(a, a);\n    float _9828 = dot(b, b);\n    if ((_9824 < 1.0000000195414813782625560981111e-24f) || (_9828 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9842 = a * rsqrt(_9824);\n    float3 _9847 = b * rsqrt(_9828);\n    float _9851 = dot(_9842, _9847);\n    float _9854 = abs(_9851);\n    float g = (((((((((((0.0416471660137176513671875f * _9854) - 0.1924748718738555908203125f) * _9854) + 0.4179156124591827392578125f) * _9854) - 0.616057217121124267578125f) * _9854) + 0.777722418308258056640625f) * _9854) - 0.999542415142059326171875f) * _9854) + 1.570791721343994140625f;\n    if (_9851 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_9851 * _9851), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_9842, _9847) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _9911 = a.z > 0.0f;\n    bool _9915 = b.z > 0.0f;\n    if (_9911 && _9915)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9911 != _9915)\n        {\n            float3 _9950 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9950.z = 0.0f;\n            if (_9911)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9950;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9950;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _9950;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9950;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _9999 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _10025 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _10051 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _10077 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _9999;\n    float3 param_1 = _10025;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _10025;\n    float3 param_7 = _10051;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _10051;\n    float3 param_13 = _10077;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _10077;\n    float3 param_19 = _9999;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _10245 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _10263;\n    for (int k = 0; k < (2 * _10245); k++)\n    {\n        bool _10260 = k >= _10245;\n        if (_10260)\n        {\n            _10263 = k - _10245;\n        }\n        else\n        {\n            _10263 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_10245 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _10309 = 2 * _10263;\n            int param_4 = _10309 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _10309 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _10309 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _10346 = _10260.xxxx;\n        float4 param_16 = float4(_10346.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _10346.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _10346.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _10346.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _10357 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_10260)\n        {\n            float2 _17478 = sum;\n            _17478.y = _17478.y + _10357;\n            sum = _17478;\n        }\n        else\n        {\n            float2 _17481 = sum;\n            _17481.x = _17481.x + _10357;\n            sum = _17481;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _10381 = fa_light_base(param);\n    int param_1 = _10381;\n    int param_2 = _10381 + 1;\n    int param_3 = _10381 + 2;\n    int param_4 = _10381 + 4;\n    float4 _10403 = fa_light_texel(param_4);\n    int param_5 = _10381 + 5;\n    float4 _10408 = fa_light_texel(param_5);\n    int param_6 = _10381 + 6;\n    float4 _10413 = fa_light_texel(param_6);\n    float _10414 = _10413.w;\n    float3 _10419 = fa_light_texel(param_1).xyz - world_pos;\n    bool _10421 = _10414 < 1.5f;\n    bool _10428;\n    if (_10421)\n    {\n        _10428 = dot(normalize(fa_light_texel(param_3).xyz), _10419) >= 0.0f;\n    }\n    else\n    {\n        _10428 = _10421;\n    }\n    if (_10428)\n    {\n        return 0.0f.xxx;\n    }\n    bool _10437 = (_10414 > 0.5f) && _10421;\n    float _10441 = _10437 ? 1.0539000034332275390625f : 1.0f;\n    float3 _10444 = _10403.xyz;\n    float _10446 = _10403.w;\n    float3 _10452 = _10408.xyz;\n    float _10454 = _10408.w;\n    float3 up = _10452 * (_10454 * _10441);\n    float _10460;\n    if (_10437)\n    {\n        _10460 = (3.1415927410125732421875f * _10446) * _10446;\n    }\n    else\n    {\n        _10460 = (4.0f * _10446) * _10454;\n    }\n    if (_10414 > 1.5f)\n    {\n        float3 _10486 = cross(_10444, -_10419);\n        float3 perp = _10486;\n        float _10490 = dot(_10486, _10486);\n        float3 _10493;\n        if (_10490 > 1.0000000133514319600180897396058e-10f)\n        {\n            _10493 = perp * rsqrt(_10490);\n        }\n        else\n        {\n            _10493 = _10452;\n        }\n        perp = _10493;\n        up = _10493 * _10454;\n    }\n    float _10514 = max(_10460, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _10524 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _10524;\n    float3 param_10 = n;\n    float3 param_11 = _10419;\n    float3 param_12 = _10524;\n    float3 param_13 = n;\n    float3 param_14 = _10444 * (_10446 * _10441);\n    float3 param_15 = _10524;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _10555 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _10555;\n    float2 param_21 = _10555 + float2(64.0f, 0.0f);\n    float4 _10565 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _10414;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _10577 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10577.x) + (((f0 * _10565.x) + ((f90.xxx - f0) * _10565.y)) * _10577.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_10419, _10419)) + _10514) / _10514) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _8206 = 1.0f / alpha;\n    return ((2.0f + _8206) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _8206)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _8241 = max(dot(L.nc, l), 0.0f);\n    float _8247 = max(dot(L.nc, h), 0.0f);\n    float _8256 = ((_8247 * _8247) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _8256) * _8256)) * (0.5f / max(lerp((2.0f * _8241) * L.coat_ndv, _8241 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _8241)) * _8241;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _10614;\n    if (L.sheen_on)\n    {\n        _10614 = L.sheen_scale;\n    }\n    else\n    {\n        _10614 = 1.0f;\n    }\n    float3 result = base * (L.keep * _10614);\n    float3 _10627 = normalize(l + v);\n    int param = li;\n    float3 _10638 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10647 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10627), 0.0f);\n        float param_3 = _10647;\n        float param_4 = ndv;\n        result += ((L.sheen * _10638) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _10647)) * _10647) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _10627;\n        float param_8 = max(dot(v, _10627), 0.0f);\n        result += (_10638 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _8109 = tdh / at;\n    float _8113 = bdh / ab;\n    float _8125 = ((_8109 * _8109) + (_8113 * _8113)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _8125) * _8125);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _8309 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _8313 = max(_8309 * 0.25f, 1.0f);\n    float _8335 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _8339 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _8335) * pow(sqrt(max(1.0f - (_8335 * _8335), 0.0f)), _8309)) * (_8309 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _8339) * pow(sqrt(max(1.0f - (_8339 * _8339), 0.0f)), _8313)) * (_8313 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _8386 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _8399 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8465 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _8465) * _8465);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_8399 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _8386);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _8399;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_8399 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _8386, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _8386));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(int2 p, int2 size, float d)\n{\n    int2 _5765 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5772 = fa_screen_tex.Load(int3(_5765, 0));\n    float _5778 = abs(d - _5772.x);\n    if ((_5772.w > 0.5f) && (_5778 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5778;\n        fa_rt_many_px = _5765;\n    }\n}\n\nfloat3 fa_rt_many(float3 world, float3 diffuse_color, float3 spec_color)\n{\n    float4 _5795 = float4(world, 1.0f);\n    float2 _5814 = float2(dot(_1277_fa_ct_vpx, _5795), dot(_1277_fa_ct_vpy, _5795)) / max(dot(_1277_fa_ct_vpw, _5795), 9.9999997473787516355514526367188e-05f).xx;\n    float _5823;\n    if (_1277_fa_ct_a.y > 0.5f)\n    {\n        _5823 = (_5814.y * 0.5f) + 0.5f;\n    }\n    else\n    {\n        _5823 = 0.5f - (_5814.y * 0.5f);\n    }\n    int2 _5841 = int2(_1277_fa_ct_a.zw);\n    int2 _5852 = clamp(int2(float2((_5814.x * 0.5f) + 0.5f, _5823) * _1277_fa_ct_a.zw), int2(0, 0), _5841 - int2(1, 1));\n    float _5861 = dot(_1277_fa_ct_fwd.xyz, world) + _1277_fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    int2 param = _5852;\n    int2 param_1 = _5841;\n    float param_2 = _5861;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625f + (0.0040000001899898052215576171875f * _5861)))\n    {\n        int2 param_3 = _5852 + int2(-1, 0);\n        int2 param_4 = _5841;\n        float param_5 = _5861;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        int2 param_6 = _5852 + int2(1, 0);\n        int2 param_7 = _5841;\n        float param_8 = _5861;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        int2 param_9 = _5852 + int2(0, -1);\n        int2 param_10 = _5841;\n        float param_11 = _5861;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        int2 param_12 = _5852 + int2(0, 1);\n        int2 param_13 = _5841;\n        float param_14 = _5861;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        int2 param_15 = _5852 + int2(-1, -1);\n        int2 param_16 = _5841;\n        float param_17 = _5861;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        int2 param_18 = _5852 + int2(1, -1);\n        int2 param_19 = _5841;\n        float param_20 = _5861;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        int2 param_21 = _5852 + int2(-1, 1);\n        int2 param_22 = _5841;\n        float param_23 = _5861;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        int2 param_24 = _5852 + int2(1, 1);\n        int2 param_25 = _5841;\n        float param_26 = _5861;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _5852 + int2(-2, 0);\n        int2 param_28 = _5841;\n        float param_29 = _5861;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        int2 param_30 = _5852 + int2(2, 0);\n        int2 param_31 = _5841;\n        float param_32 = _5861;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        int2 param_33 = _5852 + int2(0, -2);\n        int2 param_34 = _5841;\n        float param_35 = _5861;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        int2 param_36 = _5852 + int2(0, 2);\n        int2 param_37 = _5841;\n        float param_38 = _5861;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        int2 param_39 = _5852 + int2(-2, -2);\n        int2 param_40 = _5841;\n        float param_41 = _5861;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        int2 param_42 = _5852 + int2(2, -2);\n        int2 param_43 = _5841;\n        float param_44 = _5861;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        int2 param_45 = _5852 + int2(-2, 2);\n        int2 param_46 = _5841;\n        float param_47 = _5861;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        int2 param_48 = _5852 + int2(2, 2);\n        int2 param_49 = _5841;\n        float param_50 = _5861;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        int2 param_51 = _5852 + int2(-3, 0);\n        int2 param_52 = _5841;\n        float param_53 = _5861;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        int2 param_54 = _5852 + int2(3, 0);\n        int2 param_55 = _5841;\n        float param_56 = _5861;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        int2 param_57 = _5852 + int2(0, -3);\n        int2 param_58 = _5841;\n        float param_59 = _5861;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        int2 param_60 = _5852 + int2(0, 3);\n        int2 param_61 = _5841;\n        float param_62 = _5861;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int _6075 = _5841.x;\n    return (diffuse_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(2 * _6075, 0), 0)).xyz) + (spec_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(_6075, 0), 0)).yzw);\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _7374 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _7377 = _7374.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_7377 * _7377, exp2((-9.27999973297119140625f) * ndv)) * _7377) + _7374.y)) + _7374.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _6809 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6816 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6823 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6829 = dot(bx.xyz, d);\n    float _6833 = dot(by.xyz, d);\n    float _6837 = dot(bz.xyz, d);\n    float _6843;\n    if (_6829 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6843 = (1.0f - _6809) / _6829;\n    }\n    else\n    {\n        float _6857;\n        if (_6829 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6857 = ((-1.0f) - _6809) / _6829;\n        }\n        else\n        {\n            _6857 = 1000000015047466219876688855040.0f;\n        }\n        _6843 = _6857;\n    }\n    float tx = _6843;\n    float _6874;\n    if (_6833 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6874 = (1.0f - _6816) / _6833;\n    }\n    else\n    {\n        float _6887;\n        if (_6833 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6887 = ((-1.0f) - _6816) / _6833;\n        }\n        else\n        {\n            _6887 = 1000000015047466219876688855040.0f;\n        }\n        _6874 = _6887;\n    }\n    float ty = _6874;\n    float _6903;\n    if (_6837 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6903 = (1.0f - _6823) / _6837;\n    }\n    else\n    {\n        float _6916;\n        if (_6837 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6916 = ((-1.0f) - _6823) / _6837;\n        }\n        else\n        {\n            _6916 = 1000000015047466219876688855040.0f;\n        }\n        _6903 = _6916;\n    }\n    float _6928 = tx;\n    float _6931 = (_6928 > 0.0f) ? _6928 : 1000000015047466219876688855040.0f;\n    tx = _6931;\n    float _6932 = ty;\n    float _6935 = (_6932 > 0.0f) ? _6932 : 1000000015047466219876688855040.0f;\n    ty = _6935;\n    float _6945 = min(_6931, min(_6935, (_6903 > 0.0f) ? _6903 : 1000000015047466219876688855040.0f));\n    if (_6945 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6961 = (fa_world_pos + (d * _6945)) - posw.xyz;\n    float3 _6966;\n    if (dot(_6961, _6961) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6966 = normalize(_6961);\n    }\n    else\n    {\n        _6966 = d;\n    }\n    return _6966;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _6642;\n    if (lv == 0)\n    {\n        _6642 = 0.0f;\n    }\n    else\n    {\n        _6642 = res + 2.0f;\n    }\n    float _6652;\n    if (lv == 0)\n    {\n        _6652 = 0.0f;\n    }\n    else\n    {\n        _6652 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_6642, _6652)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _6698;\n    if (res > 64.5f)\n    {\n        _6698 = 5.0f;\n    }\n    else\n    {\n        _6698 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _6713 = clamp(rough, 0.0f, 1.0f) * (_6698 - 1.0f);\n    int _6720 = int(min(floor(_6713), _6698 - 2.0f));\n    float _6725 = _6713 - float(_6720);\n    float3 param = d;\n    float2 _6729 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6720;\n    float2 param_4 = _6729;\n    float3 _6739 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6725 < 0.00200000009499490261077880859375f)\n    {\n        return _6739;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6720 + 1;\n    float2 param_8 = _6729;\n    return lerp(_6739, fa_probe_level(param_5, param_6, param_7, param_8), _6725.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6992 = (1.0f - _1277_fa_rpa_tile.w) - _1277_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6996 = _6992 > 0.0005000000237487256526947021484375f;\n    bool _7002;\n    if (_6996)\n    {\n        _7002 = _1277_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _7002 = _6996;\n    }\n    if (_7002)\n    {\n        float _7008 = rough * rough;\n        float _7037 = 0.60000002384185791015625f * _7008;\n        outc = lerp(lerp(_1277_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_1277_fa_env_horizon.xyz, _1277_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _7008)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _7037, 0.0500000007450580596923828125f + _7037, d.y).xxx), ((_1277_fa_env_sky.xyz + _1277_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_7008 * 0.60000002384185791015625f).xxx) * _6992;\n    }\n    float4 _7101;\n    float4 _7122;\n    float4 _7136;\n    float4 _7150;\n    float4 _7164;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _1277_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6992;\n        bool _7091;\n        if (_6996)\n        {\n            _7091 = _1277_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _7091 = _6996;\n        }\n        bool run = _7091;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _7101 = _1277_fa_rpa_tile;\n            }\n            else\n            {\n                _7101 = _1277_fa_rpb_tile;\n            }\n            origin = _7101.xy;\n            res = _7101.z;\n            wgt = _7101.w;\n            run = _7101.w > 0.0f;\n            if (t == 1)\n            {\n                _7122 = _1277_fa_rpa_pos;\n            }\n            else\n            {\n                _7122 = _1277_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _7136 = _1277_fa_rpa_bx;\n            }\n            else\n            {\n                _7136 = _1277_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _7150 = _1277_fa_rpa_by;\n            }\n            else\n            {\n                _7150 = _1277_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _7164 = _1277_fa_rpa_bz;\n            }\n            else\n            {\n                _7164 = _1277_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _7122;\n                float4 param_2 = _7136;\n                float4 param_3 = _7150;\n                float4 param_4 = _7164;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _7929 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7929, _7929) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_7929), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _7957;\n            if (L.aniso >= 0.0f)\n            {\n                _7957 = L.b;\n            }\n            else\n            {\n                _7957 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_7957, v), _7957), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7988 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7988.x) + (L.f90.xxx * _7988.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _8058 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _8058.x) + _8058.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(float3 n, float roughness)\n{\n    float _14577 = fa_pv_cover * smoothstep(0.20000000298023223876953125f, 0.699999988079071044921875f, roughness);\n    if (!(_14577 > 0.0f))\n    {\n        return 1.0f;\n    }\n    float3 param = n;\n    return lerp(1.0f, clamp((dot(fa_pv_light, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) / fa_pv_cover) / max(dot(fa_ambient_light(param), float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f), _14577);\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_1277_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_1277_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _8925 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _8929 = fa_xm_origin(param_1);\n    float2 _8935 = (uv * _8925) - 0.5f.xx;\n    float2 _8938 = frac(_8935);\n    float2 _8941 = floor(_8935);\n    float2 param_2 = _8925;\n    float2 param_3 = _8929;\n    float2 param_4 = _8941;\n    float2 param_5 = _8925;\n    float2 param_6 = _8929;\n    float2 param_7 = _8941 + float2(1.0f, 0.0f);\n    float2 param_8 = _8925;\n    float2 param_9 = _8929;\n    float2 param_10 = _8941 + float2(0.0f, 1.0f);\n    float2 param_11 = _8925;\n    float2 param_12 = _8929;\n    float2 param_13 = _8941 + 1.0f.xx;\n    float3 _8983 = _8938.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8983), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8983), _8938.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _9002 = max(_1277_fa_tr_b.w - 1.0f, 0.0f);\n    float _9006 = clamp(lod, 0.0f, _9002);\n    int _9010 = int(floor(_9006));\n    int param = _9010;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _9020 = float(_9010);\n    float _9021 = _9006 - _9020;\n    bool _9023 = _9021 > 0.001000000047497451305389404296875f;\n    bool _9030;\n    if (_9023)\n    {\n        _9030 = _9020 < _9002;\n    }\n    else\n    {\n        _9030 = _9023;\n    }\n    if (_9030)\n    {\n        int param_2 = _9010 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _9021.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _9056 = fa_env_brdf(param, param_1);\n    float3 _9080 = ((1.0f.xxx - clamp((f0 * _9056.x) + (f90.xxx * _9056.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _9080;\n    float _9086 = max(s.thickness, 0.0f);\n    bool _9091 = _9086 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _9091)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _9086);\n    }\n    bool _9116 = _1277_fa_tr_a.w > 1.5f;\n    bool _9122;\n    if (_9116)\n    {\n        _9122 = _1277_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _9122 = _9116;\n    }\n    bool _9129;\n    if (!_9122)\n    {\n        _9129 = _1277_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _9129 = _9122;\n    }\n    if (_9129)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _9144 = float4(fa_world_pos, 1.0f);\n    float _9149 = dot(_1277_fa_ct_vpw, _9144);\n    float2 uv0 = 0.5f.xx;\n    if (_9149 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _9167 = float2(dot(_1277_fa_ct_vpx, _9144), dot(_1277_fa_ct_vpy, _9144)) / _9149.xx;\n        float _9175;\n        if (_1277_fa_ct_a.y > 0.5f)\n        {\n            _9175 = (_9167.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _9175 = 0.5f - (_9167.y * 0.5f);\n        }\n        uv0 = float2((_9167.x * 0.5f) + 0.5f, _9175);\n    }\n    if (_1277_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _9196 = fa_xm_size(param_2);\n        float2 _9204 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _9196);\n        if (fa_screen_tex.Load(int3(int2(_9204), 0)).w > 0.5f)\n        {\n            int _9224 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _9246 = abs(dx) > _9224;\n                    bool _9254;\n                    if (!_9246)\n                    {\n                        _9254 = abs(dy) > _9224;\n                    }\n                    else\n                    {\n                        _9254 = _9246;\n                    }\n                    if (_9254)\n                    {\n                        continue;\n                    }\n                    float4 _9275 = fa_screen_tex.Load(int3(int2(clamp(_9204 + float2(float(dx), float(dy)), 0.0f.xx, _9196 - 1.0f.xx)), 0));\n                    if (_9275.w > 0.5f)\n                    {\n                        acc += _9275.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _9080 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_9091)\n    {\n        float4 _9323 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _9086), 1.0f);\n        float _9328 = dot(_1277_fa_ct_vpw, _9323);\n        uv = 0.5f.xx;\n        if (_9328 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _9345 = float2(dot(_1277_fa_ct_vpx, _9323), dot(_1277_fa_ct_vpy, _9323)) / _9328.xx;\n            float _9353;\n            if (_1277_fa_ct_a.y > 0.5f)\n            {\n                _9353 = (_9345.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _9353 = 0.5f - (_9345.y * 0.5f);\n            }\n            uv = float2((_9345.x * 0.5f) + 0.5f, _9353);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_1277_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_3088_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_3088_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _5370 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _5373;\n            if (_5370 == 0)\n            {\n                _5373 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _5381;\n                if (_5370 == 1)\n                {\n                    _5381 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _5389;\n                    if (_5370 == 2)\n                    {\n                        _5389 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _5397;\n                        if (_5370 == 3)\n                        {\n                            _5397 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _5407 = (_5370 == 4).xxx;\n                            _5397 = float3(_5407.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _5407.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _5407.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _5389 = _5397;\n                    }\n                    _5381 = _5389;\n                }\n                _5373 = _5381;\n            }\n            paint = lerp(_5373, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _5429 = int(_3088_fa_shadow_cfg.x + 0.5f);\n    float _5439 = dot(world - _3088_fa_shadow_eye.xyz, _3088_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _5442 = _5429 > 0;\n    bool _5451;\n    if (_5442)\n    {\n        int param = _5429 - 1;\n        _5451 = _5439 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5451 = _5442;\n    }\n    if (_5451)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _5455 = _5429 > 1;\n        bool _5462;\n        if (_5455)\n        {\n            _5462 = _5439 > _3088_fa_shadow_split.x;\n        }\n        else\n        {\n            _5462 = _5455;\n        }\n        if (_5462)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _5466 = _5429 > 2;\n        bool _5473;\n        if (_5466)\n        {\n            _5473 = _5439 > _3088_fa_shadow_split.y;\n        }\n        else\n        {\n            _5473 = _5466;\n        }\n        if (_5473)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _5477 = _5429 > 3;\n        bool _5484;\n        if (_5477)\n        {\n            _5484 = _5439 > _3088_fa_shadow_split.z;\n        }\n        else\n        {\n            _5484 = _5477;\n        }\n        if (_5484)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_1277_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _14629 = int(fa_pv_info.x + 0.5f);\n    float3 _14633;\n    if (_14629 == 0)\n    {\n        _14633 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _14640;\n        if (_14629 == 1)\n        {\n            _14640 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _14650 = (_14629 == 2).xxx;\n            _14640 = float3(_14650.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _14650.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _14650.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _14633 = _14640;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _14633 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat4 fa_fog_slice(float4 g0, float4 g1, int k, float2 s)\n{\n    int _800 = int(g0.w);\n    float2 _814 = clamp((s * g0.xy) - 0.5f.xx, 0.0f.xx, g0.xy - 1.0f.xx);\n    int2 _817 = int2(_814);\n    int2 _828 = min((_817 + int2(1, 1)), (int2(g0.xy) - int2(1, 1)));\n    float2 _833 = _814 - float2(_817);\n    int2 _859 = int2((k - ((k / _800) * _800)) * int(g0.x), ((k / _800) * int(g0.y)) + int(g1.w));\n    float4 _890 = _833.x.xxxx;\n    return lerp(lerp(fa_screen_tex.Load(int3(_859 + _817, 0)), fa_screen_tex.Load(int3(_859 + int2(_828.x, _817.y), 0)), _890), lerp(fa_screen_tex.Load(int3(_859 + int2(_817.x, _828.y), 0)), fa_screen_tex.Load(int3(_859 + _828, 0)), _890), _833.y.xxxx);\n}\n\nfloat4 fa_fog_read(float4 g0, float4 g1, float2 s, float r)\n{\n    float _936 = clamp(r, 0.0f, g1.y);\n    float _941;\n    if (_936 < g1.x)\n    {\n        _941 = _936 / g1.x;\n    }\n    else\n    {\n        _941 = 1.0f + (((g0.z - 1.0f) * log(_936 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05f));\n    }\n    float _966 = g0.z - 1.0f;\n    int _968 = int(clamp(floor(_941), 0.0f, _966));\n    float _972;\n    if (_968 == 0)\n    {\n        _972 = 0.0f;\n    }\n    else\n    {\n        _972 = g1.x * exp((g1.z * float(_968 - 1)) / _966);\n    }\n    float _1010 = clamp((_936 - _972) / max((g1.x * exp((g1.z * float(_968)) / _966)) - _972, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n    float4 lo = 0.0f.xxxx;\n    if (_968 > 0)\n    {\n        float4 param = g0;\n        float4 param_1 = g1;\n        int param_2 = _968 - 1;\n        float2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    float4 param_4 = g0;\n    float4 param_5 = g1;\n    int param_6 = _968;\n    float2 param_7 = s;\n    float4 _1036 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _1039 = _1036.w;\n    float _1043 = max(_1039 - lo.w, 0.0f);\n    float _1047;\n    if (_1043 > 9.9999997473787516355514526367188e-05f)\n    {\n        float _1051 = -_1043;\n        _1047 = (1.0f - exp(_1051 * _1010)) / (1.0f - exp(_1051));\n    }\n    else\n    {\n        _1047 = _1010;\n    }\n    return float4(lerp(lo.xyz, _1036.xyz, _1047.xxx), exp(-lerp(lo.w, _1039, _1010)));\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _11170 = int2(frag) & int2(3, 3);\n    int _11173 = _11170.x;\n    int _11176 = _11170.y;\n    int _11177 = _11176 & 1;\n    int _11190 = _11176 >> 1;\n    return (float((4 * ((2 * ((_11173 & 1) ^ _11177)) + _11177)) + ((2 * ((_11173 >> 1) ^ _11190)) + _11190)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _11213 = _1277_fa_retro.z > 0.5f;\n    if (_11213)\n    {\n        float3 param = c;\n        float3 _11218 = fa_linear_to_srgb(param);\n        c = _11218;\n    }\n    float _11223 = exp2(_1277_fa_retro.x) - 1.0f;\n    float _11228;\n    if (_1277_fa_retro.y > 0.5f)\n    {\n        float _11238;\n        if (gl_FragCoord.x >= _1277_fa_stereo_px.x)\n        {\n            _11238 = _1277_fa_stereo_px.x;\n        }\n        else\n        {\n            _11238 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_11238, 0.0f);\n        _11228 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _11228 = 0.5f;\n    }\n    c = floor((c * _11223) + _11228.xxx) / _11223.xxx;\n    if (_11213)\n    {\n        float3 param_2 = c;\n        float3 _11268 = fa_srgb_to_linear(param_2);\n        c = _11268;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_fog_behind = 0.0f.xxx;\n    fa_fog_behind_k = 0.0f;\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _16591 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _16591 = -_16591;\n    }\n    float2 param = fa_uv;\n    float2 _15536 = fa_retro_uv(param);\n    bool _15543 = _1277_fa_stereo_px.x > 0.0f;\n    bool _15551;\n    if (_15543)\n    {\n        _15551 = gl_FragCoord.x >= _1277_fa_stereo_px.x;\n    }\n    else\n    {\n        _15551 = _15543;\n    }\n    float4 _15552;\n    if (_15551)\n    {\n        _15552 = _1277_fa_camera_pos_r;\n    }\n    else\n    {\n        _15552 = _1277_fa_camera_pos;\n    }\n    float3 _15564 = normalize(_15552.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _16604 = { fa_world_pos, _16591, fa_world_tangent, _15536, fa_vertex_color, _15564, gl_FrontFacing };\n    SurfaceInput param_2 = _16604;\n    Surface _15572 = fa_standard_surface(param_2);\n    float3 _16622 = _15572.albedo;\n    float _16623 = _15572.alpha;\n    float3 _16624 = _15572.normal;\n    float _16625 = _15572.metallic;\n    float _16626 = _15572.roughness;\n    float _16627 = _15572.occlusion;\n    float3 _16628 = _15572.emission;\n    float _16629 = _15572.clearcoat;\n    float _16630 = _15572.clearcoat_roughness;\n    float3 _16631 = _15572.sheen_color;\n    float _16632 = _15572.sheen_roughness;\n    float _16633 = _15572.anisotropy;\n    float _16634 = _15572.anisotropy_rotation;\n    float _16635 = _15572.specular;\n    float _16636 = _15572.ior;\n    float3 _16637 = _15572.specular_color;\n    float _16638 = _15572.transmission;\n    float _16639 = _15572.thickness;\n    float3 _16640 = _15572.attenuation_color;\n    float _16641 = _15572.attenuation_distance;\n    float _16642 = _15572.hair;\n    float _16643 = _15572.hair_shift;\n    float _16644 = _15572.hair_secondary_shift;\n    float3 _16645 = _15572.hair_secondary_color;\n    float _16646 = _15572.hair_wrap;\n    float2 _16647 = _15572.hair_flow;\n    SurfaceInput _16612 = { fa_world_pos, _16591, fa_world_tangent, _15536, fa_vertex_color, _15564, gl_FrontFacing };\n    SurfaceInput param_3 = _16612;\n    Surface param_4 = _15572;\n    surface(param_3, param_4);\n    _16622 = param_4.albedo;\n    _16623 = param_4.alpha;\n    _16624 = param_4.normal;\n    _16625 = param_4.metallic;\n    _16626 = param_4.roughness;\n    _16627 = param_4.occlusion;\n    _16628 = param_4.emission;\n    _16629 = param_4.clearcoat;\n    _16630 = param_4.clearcoat_roughness;\n    _16631 = param_4.sheen_color;\n    _16632 = param_4.sheen_roughness;\n    _16633 = param_4.anisotropy;\n    _16634 = param_4.anisotropy_rotation;\n    _16635 = param_4.specular;\n    _16636 = param_4.ior;\n    _16637 = param_4.specular_color;\n    _16638 = param_4.transmission;\n    _16639 = param_4.thickness;\n    _16640 = param_4.attenuation_color;\n    _16641 = param_4.attenuation_distance;\n    _16642 = param_4.hair;\n    _16643 = param_4.hair_shift;\n    _16644 = param_4.hair_secondary_shift;\n    _16645 = param_4.hair_secondary_color;\n    _16646 = param_4.hair_wrap;\n    _16647 = param_4.hair_flow;\n    if (_1277_fa_retro_b.w > 0.0f)\n    {\n        float3 param_5 = fa_world_pos;\n        Surface _16753 = { _16622, _16623, _16624, _16625, _16626, _16627, _16628, _16629, _16630, _16631, _16632, _16633, _16634, _16635, _16636, _16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644, _16645, _16646, _16647 };\n        Surface param_6 = _16753;\n        fa_ground_blend(param_5, param_6);\n        _16622 = param_6.albedo;\n        _16623 = param_6.alpha;\n        _16624 = param_6.normal;\n        _16625 = param_6.metallic;\n        _16626 = param_6.roughness;\n        _16627 = param_6.occlusion;\n        _16628 = param_6.emission;\n        _16629 = param_6.clearcoat;\n        _16630 = param_6.clearcoat_roughness;\n        _16631 = param_6.sheen_color;\n        _16632 = param_6.sheen_roughness;\n        _16633 = param_6.anisotropy;\n        _16634 = param_6.anisotropy_rotation;\n        _16635 = param_6.specular;\n        _16636 = param_6.ior;\n        _16637 = param_6.specular_color;\n        _16638 = param_6.transmission;\n        _16639 = param_6.thickness;\n        _16640 = param_6.attenuation_color;\n        _16641 = param_6.attenuation_distance;\n        _16642 = param_6.hair;\n        _16643 = param_6.hair_shift;\n        _16644 = param_6.hair_secondary_shift;\n        _16645 = param_6.hair_secondary_color;\n        _16646 = param_6.hair_wrap;\n        _16647 = param_6.hair_flow;\n    }\n    float3 param_7 = fa_world_pos;\n    float3 param_8 = _16591;\n    float3 param_9 = _16622;\n    float3 param_10 = _16624;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _16622 = param_9;\n    _16624 = param_10;\n    if (_1277_fa_emissive.w < 0.5f)\n    {\n        Surface _16806 = { _16622, _16623, _16624, _16625, _16626, _16627, _16628, _16629, _16630, _16631, _16632, _16633, _16634, _16635, _16636, _16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644, _16645, _16646, _16647 };\n        Surface param_11 = _16806;\n        float3 param_12 = _16591;\n        fa_apply_weather(param_11, param_12);\n        _16622 = param_11.albedo;\n        _16623 = param_11.alpha;\n        _16624 = param_11.normal;\n        _16625 = param_11.metallic;\n        _16626 = param_11.roughness;\n        _16627 = param_11.occlusion;\n        _16628 = param_11.emission;\n        _16629 = param_11.clearcoat;\n        _16630 = param_11.clearcoat_roughness;\n        _16631 = param_11.sheen_color;\n        _16632 = param_11.sheen_roughness;\n        _16633 = param_11.anisotropy;\n        _16634 = param_11.anisotropy_rotation;\n        _16635 = param_11.specular;\n        _16636 = param_11.ior;\n        _16637 = param_11.specular_color;\n        _16638 = param_11.transmission;\n        _16639 = param_11.thickness;\n        _16640 = param_11.attenuation_color;\n        _16641 = param_11.attenuation_distance;\n        _16642 = param_11.hair;\n        _16643 = param_11.hair_shift;\n        _16644 = param_11.hair_secondary_shift;\n        _16645 = param_11.hair_secondary_color;\n        _16646 = param_11.hair_wrap;\n        _16647 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_1277_fa_emissive.w > 0.5f)\n    {\n        result = _16622;\n    }\n    else\n    {\n        float3 _15636 = normalize(_16624);\n        bool _15642 = _1277_fa_pv.y > 0.5f;\n        bool _15648;\n        if (_15642)\n        {\n            _15648 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _15648 = _15642;\n        }\n        if (_15648)\n        {\n            float3 param_13 = _15636;\n            float3 param_14 = _15564;\n            fa_pv_apply(param_13, param_14);\n        }\n        float _15659 = clamp(_16625, 0.0f, 1.0f);\n        float _15663 = clamp(_16626, 0.0500000007450580596923828125f, 1.0f);\n        float _15667 = _15663 * _15663;\n        float _15671 = _15667 * _15667;\n        float _15676 = max(dot(_15636, _15564), 9.9999997473787516355514526367188e-05f);\n        float _15682 = 1.0f - _15659;\n        float _15683 = clamp(_16638, 0.0f, 1.0f) * _15682;\n        float3 _15692 = (_16622 * _15682) * (1.0f - _15683);\n        float3 _15699 = lerp(0.039999999105930328369140625f.xxx, _16622, _15659.xxx);\n        float3 f0 = _15699;\n        SurfaceInput _16620 = { fa_world_pos, _16591, fa_world_tangent, _15536, fa_vertex_color, _15564, gl_FrontFacing };\n        SurfaceInput param_15 = _16620;\n        Surface _16859 = { _16622, _16623, _16624, _16625, _16626, _16627, _16628, _16629, _16630, _16631, _16632, _16633, _16634, _16635, _16636, _16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644, _16645, _16646, _16647 };\n        Surface param_16 = _16859;\n        float3 param_17 = _15636;\n        float3 param_18 = _15564;\n        float param_19 = _15659;\n        float param_20 = _15663;\n        float3 param_21 = _15699;\n        FaLayers _15715 = fa_layers_setup(param_15, param_16, param_17, param_18, param_19, param_20, param_21);\n        f0 = param_21;\n        float3 param_22 = _15636;\n        float3 lit = (fa_indirect_diffuse(param_22) * _15692) * _16627;\n        if (_15715.on)\n        {\n            lit *= _15715.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_1277_fa_gi_px.z > 1.5f)\n        {\n            count = fa_cl_ndir;\n        }\n        float3 _15813;\n        float _15884;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_23 = ln;\n            int _15756 = fa_cl_light(param_23);\n            int param_24 = _15756;\n            if (fa_baked_keep(param_24) <= 0.0f)\n            {\n                continue;\n            }\n            bool _15770 = (_1277_fa_gi_px.z > 0.5f) && (ln >= fa_cl_ndir);\n            bool _15777;\n            if (_15770)\n            {\n                int param_25 = _15756;\n                _15777 = !fa_light_looped(param_25);\n            }\n            else\n            {\n                _15777 = _15770;\n            }\n            if (_15777)\n            {\n                continue;\n            }\n            float3 sgn = _16591;\n            bool _15786 = _1277_fa_leaf_a.x > 0.0f;\n            bool _15793;\n            if (_15786)\n            {\n                int param_26 = _15756;\n                _15793 = fa_light_type(param_26) < 2.5f;\n            }\n            else\n            {\n                _15793 = _15786;\n            }\n            if (_15793)\n            {\n                int param_27 = _15756;\n                float3 param_28 = fa_world_pos;\n                float3 param_29 = _16591;\n                sgn = fa_leaf_shadow_normal(param_27, param_28, param_29);\n            }\n            bool _15812;\n            if (_15715.on)\n            {\n                _15812 = _15715.coat > 0.0f;\n            }\n            else\n            {\n                _15812 = _15715.on;\n            }\n            if (_15812)\n            {\n                _15813 = _15715.nc;\n            }\n            else\n            {\n                _15813 = _15636;\n            }\n            bool _15833;\n            if (!_15786)\n            {\n                _15833 = _15715.on && _15715.hair_on;\n            }\n            else\n            {\n                _15833 = _15786;\n            }\n            int param_30 = _15756;\n            float3 param_31 = fa_world_pos;\n            float3 param_32 = sgn;\n            float3 param_33 = _15636;\n            float3 param_34 = _15813;\n            bool param_35 = _15833;\n            LightSample _15848 = fa_light_shadowed(param_30, param_31, param_32, param_33, param_34, param_35);\n            float _15855 = dot(_15636, _15848.direction);\n            float _15856 = max(_15855, 0.0f);\n            float _15862 = _15848.attenuation * _15848.shadow;\n            float3 _15867 = normalize(_15848.direction + _15564);\n            float _15872 = max(dot(_15636, _15867), 0.0f);\n            float _15877 = max(dot(_15564, _15867), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_15715.on)\n                {\n                    _15884 = _15715.f90;\n                }\n                else\n                {\n                    _15884 = 1.0f;\n                }\n                int param_36 = _15756;\n                float3 param_37 = fa_world_pos;\n                float3 param_38 = _15636;\n                float3 param_39 = _15564;\n                float3 param_40 = _15692;\n                float3 param_41 = f0;\n                float param_42 = _15884;\n                float param_43 = _15663;\n                float param_44 = _15676;\n                float param_45 = _15862;\n                float3 area = fa_area_shade(param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                if (_15715.on)\n                {\n                    FaLayers param_46 = _15715;\n                    float3 param_47 = area;\n                    int param_48 = _15756;\n                    float3 param_49 = _15636;\n                    float3 param_50 = _15564;\n                    float3 param_51 = _15848.direction;\n                    float param_52 = _15676;\n                    float param_53 = _15862;\n                    area = fa_area_layers(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_15715.on)\n                {\n                    FaLayers param_54 = _15715;\n                    float3 param_55 = _15692;\n                    float3 param_56 = f0;\n                    float3 param_57 = _15636;\n                    float3 param_58 = _15564;\n                    float3 param_59 = _15848.direction;\n                    float3 param_60 = _15867;\n                    float param_61 = _15856;\n                    float param_62 = _15676;\n                    float param_63 = _15872;\n                    float param_64 = _15877;\n                    float param_65 = _15667;\n                    float param_66 = _15671;\n                    int param_67 = _15756;\n                    lit += (fa_layers_light(param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64, param_65, param_66) * ((fa_light_rgb(param_67) * fa_light_tint) * _15862));\n                }\n                else\n                {\n                    float _15988 = ((_15872 * _15872) * (_15671 - 1.0f)) + 1.0f;\n                    int param_68 = _15756;\n                    lit += (((_15692 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _15877, 5.0f))) * (((_15671 / ((3.1415927410125732421875f * _15988) * _15988)) * (0.5f / max(lerp((2.0f * _15856) * _15676, _15856 + _15676, _15667), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _15856))) * (fa_light_rgb(param_68) * fa_light_tint)) * (_15856 * _15862));\n                }\n            }\n            if (_15786 && (!fa_light_is_area))\n            {\n                float _16056 = clamp(-_15855, 0.0f, 1.0f);\n                if (_16056 > 0.0f)\n                {\n                    int param_69 = _15756;\n                    lit += (((_15692 * _1277_fa_leaf_b.xyz) * (fa_light_rgb(param_69) * fa_light_tint)) * (((_15862 * _16056) * pow(clamp(dot(_15564, -_15848.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _1277_fa_leaf_a.y)) * _1277_fa_leaf_a.x));\n                }\n            }\n        }\n        if (_1277_fa_gi_px.z > 0.5f)\n        {\n            float3 param_70 = fa_world_pos;\n            float3 param_71 = _15692;\n            float3 param_72 = max(f0, 0.039999999105930328369140625f.xxx);\n            float3 _16107 = fa_rt_many(param_70, param_71, param_72);\n            lit += _16107;\n        }\n        FaLayers param_73 = _15715;\n        float3 param_74 = _15636;\n        float3 param_75 = _15564;\n        float3 param_76 = f0;\n        float param_77 = _15663;\n        float param_78 = _16627;\n        float3 param_79 = _15636;\n        float param_80 = _15663;\n        lit += (fa_layers_ibl(param_73, param_74, param_75, param_76, param_77, param_78) * fa_pv_reflect(param_79, param_80));\n        if (_15683 > 0.0f)\n        {\n            float _16139;\n            if (_15715.on)\n            {\n                _16139 = _15715.f90;\n            }\n            else\n            {\n                _16139 = 1.0f;\n            }\n            float _16147;\n            if (_15715.on)\n            {\n                _16147 = _15715.base_scale;\n            }\n            else\n            {\n                _16147 = 1.0f;\n            }\n            Surface _16886 = { _16622, _16623, _16624, _16625, _16626, _16627, _16628, _16629, _16630, _16631, _16632, _16633, _16634, _16635, _16636, _16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644, _16645, _16646, _16647 };\n            Surface param_81 = _16886;\n            float3 param_82 = _15636;\n            float3 param_83 = _15564;\n            float param_84 = _15663;\n            float3 param_85 = f0;\n            float param_86 = _16139;\n            float param_87 = _16147;\n            float param_88 = _15683;\n            float param_89 = fa_tr_blend;\n            float3 _16171 = fa_transmitted(param_81, param_82, param_83, param_84, param_85, param_86, param_87, param_88, param_89);\n            fa_tr_blend = param_89;\n            lit += _16171;\n            fa_fog_behind += _16171;\n            fa_fog_behind_k = _15683 * dot(clamp(_16622, 0.0f.xxx, 1.0f.xxx), 0.3333333432674407958984375f.xxx);\n        }\n        result = lit;\n    }\n    float3 _16188 = result;\n    float3 _16189 = _16188 + _16628;\n    result = _16189;\n    float3 param_90 = _16189;\n    float3 param_91 = fa_world_pos;\n    float3 _16195 = fa_shadow_debug(param_90, param_91);\n    result = _16195;\n    float3 param_92 = _16195;\n    result = fa_pv_debug(param_92);\n    bool _16201 = _1277_fa_fog.w > 0.0f;\n    bool _16208;\n    if (!_16201)\n    {\n        _16208 = _1277_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _16208 = _16201;\n    }\n    if (_16208)\n    {\n        bool _16224;\n        if (_15543)\n        {\n            _16224 = gl_FragCoord.x >= _1277_fa_stereo_px.x;\n        }\n        else\n        {\n            _16224 = _15543;\n        }\n        float4 _16225;\n        if (_16224)\n        {\n            _16225 = _1277_fa_camera_pos_r;\n        }\n        else\n        {\n            _16225 = _1277_fa_camera_pos;\n        }\n        float3 _16235 = fa_world_pos - _16225.xyz;\n        float _16241 = dot(_16235, _1277_fa_fog_c.xyz);\n        bool _16245 = _1277_fa_fog_c.w > 0.5f;\n        float _16246;\n        if (_16245)\n        {\n            _16246 = _16241;\n        }\n        else\n        {\n            _16246 = length(_16235);\n        }\n        float _16258 = _16246 - _1277_fa_fog_b.x;\n        if (_16258 > 0.0f)\n        {\n            float _16267 = _1277_fa_fog.w * _16258;\n            float tau = _16267 * _16267;\n            if (_1277_fa_fog_b.y > 0.0f)\n            {\n                float _16283;\n                if (_16245)\n                {\n                    _16283 = fa_world_pos.y - (_1277_fa_fog_c.y * _16241);\n                }\n                else\n                {\n                    bool _16303;\n                    if (_15543)\n                    {\n                        _16303 = gl_FragCoord.x >= _1277_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _16303 = _15543;\n                    }\n                    float4 _16304;\n                    if (_16303)\n                    {\n                        _16304 = _1277_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _16304 = _1277_fa_camera_pos;\n                    }\n                    _16283 = _16304.y;\n                }\n                float _16323 = lerp(_16283, fa_world_pos.y, clamp(_1277_fa_fog_b.x / _16246, 0.0f, 1.0f));\n                float _16327 = fa_world_pos.y - _16323;\n                float _16332 = _16323 - _1277_fa_fog_b.z;\n                float _16337 = fa_world_pos.y - _1277_fa_fog_b.z;\n                bool _16340 = _16332 <= 0.0f;\n                bool _16341 = !_16340;\n                bool _16347;\n                if (_16341)\n                {\n                    _16347 = _1277_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _16347 = _16340;\n                }\n                float _16348;\n                if (_16347)\n                {\n                    _16348 = _1277_fa_fog_b.y;\n                }\n                else\n                {\n                    _16348 = _1277_fa_fog_b.y * exp(-min(_1277_fa_fog_b.w * _16332, 80.0f));\n                }\n                bool _16375;\n                if (_16341)\n                {\n                    _16375 = _1277_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _16375 = _16340;\n                }\n                float _16376;\n                if (_16375)\n                {\n                    _16376 = _1277_fa_fog_b.y * _16332;\n                }\n                else\n                {\n                    _16376 = (_1277_fa_fog_b.y * (1.0f - exp(-min(_1277_fa_fog_b.w * _16332, 80.0f)))) / _1277_fa_fog_b.w;\n                }\n                bool _16401 = _16337 <= 0.0f;\n                bool _16408;\n                if (!_16401)\n                {\n                    _16408 = _1277_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _16408 = _16401;\n                }\n                float _16409;\n                if (_16408)\n                {\n                    _16409 = _1277_fa_fog_b.y * _16337;\n                }\n                else\n                {\n                    _16409 = (_1277_fa_fog_b.y * (1.0f - exp(-min(_1277_fa_fog_b.w * _16337, 80.0f)))) / _1277_fa_fog_b.w;\n                }\n                float _16436;\n                if (abs(_16327) < 0.001000000047497451305389404296875f)\n                {\n                    _16436 = _16348;\n                }\n                else\n                {\n                    _16436 = (_16409 - _16376) / _16327;\n                }\n                tau += (_16258 * max(_16436, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_1277_fa_retro.w > 0.5f)\n            {\n                f = clamp((_16246 - _1277_fa_retro_b.x) / max(_1277_fa_retro_b.y - _1277_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _1277_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _16489 = 1.0f - fa_tr_blend;\n        result /= _16489.xxx;\n        _16623 *= _16489;\n    }\n    if (_1277_fa_fg0.x > 0.0f)\n    {\n        bool _16530;\n        if (_15543)\n        {\n            _16530 = gl_FragCoord.x >= _1277_fa_stereo_px.x;\n        }\n        else\n        {\n            _16530 = _15543;\n        }\n        float4 _16531;\n        if (_16530)\n        {\n            _16531 = _1277_fa_camera_pos_r;\n        }\n        else\n        {\n            _16531 = _1277_fa_camera_pos;\n        }\n        float4 param_93 = _1277_fa_fg0;\n        float4 param_94 = _1277_fa_fg1;\n        float2 param_95 = (gl_FragCoord.xy - _1277_fa_fg_rect.xy) * _1277_fa_fg_rect.zw;\n        float param_96 = length(fa_world_pos - _16531.xyz);\n        float4 _16551 = fa_fog_read(param_93, param_94, param_95, param_96);\n        result = (((result - fa_fog_behind) * _16551.w) + (_16551.xyz * clamp(1.0f - fa_fog_behind_k, 0.0f, 1.0f))) + fa_fog_behind;\n    }\n    if (_1277_fa_retro.x > 0.0f)\n    {\n        float3 param_97 = result;\n        float3 _16574 = fa_retro_depth(param_97);\n        result = _16574;\n    }\n    fa_frag_color = float4(result, _16623);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_373",
            "hlsl_register_b_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1277",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_3088",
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
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 1
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _97_fa_view_proj : packoffset(c0);\n    row_major float4x4 _97_fa_light_vp : packoffset(c4);\n    float4 _97_fa_uv_scale : packoffset(c8);\n    float4 _97_fa_time : packoffset(c9);\n    float4 _97_fa_lm_so : packoffset(c10);\n    float4 _97_fa_retro : packoffset(c11);\n    float4 _97_fa_weather : packoffset(c12);\n    float4 _97_fa_weather2 : packoffset(c13);\n    float4 _97_fa_wind_a : packoffset(c14);\n    float4 _97_fa_wind_b : packoffset(c15);\n    row_major float4x4 _97_fa_view_proj_r : packoffset(c16);\n    float4 _97_fa_stereo : packoffset(c20);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _429_fa_skin_info : packoffset(c0);\n    float4 _429_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _768_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _415;\n    if (h <= (-3))\n    {\n        _415 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _415 = h;\n    }\n    return _415;\n}\n\nint fa_morph_header()\n{\n    int param = int(_429_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _438 = fa_morph_header();\n    if (_438 < 0)\n    {\n        return;\n    }\n    int param = _438;\n    float4 _447 = fa_pal_texel(param);\n    int _453 = min(int(_447.x), 64);\n    int _457 = int(_447.y);\n    int _462 = max(int(_447.z), 1);\n    int _466 = int(_447.w);\n    int _469 = _466 & 1;\n    int _470 = 1 + _469;\n    int _474 = _470 + ((_466 >> 1) & 1);\n    if (gl_VertexIndex >= _457)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _513;\n    for (int i = 0; i < _453; i++)\n    {\n        int param_1 = (_438 + 1) + (i >> 1);\n        float4 _508 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _513 = _508.xy;\n        }\n        else\n        {\n            _513 = _508.zw;\n        }\n        int _531 = ((int(_513.x) * _457) + gl_VertexIndex) * _474;\n        int param_2 = _531;\n        int param_3 = _462;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _513.y);\n        if (shading)\n        {\n            if (_469 != 0)\n            {\n                int param_4 = _531 + 1;\n                int param_5 = _462;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _513.y);\n            }\n            if ((_466 & 2) != 0)\n            {\n                int param_6 = _531 + _470;\n                int param_7 = _462;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _513.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _590 = tangent;\n    float3 _592 = _590.xyz + dt;\n    tangent.x = _592.x;\n    tangent.y = _592.y;\n    tangent.z = _592.z;\n    bool _606;\n    if (shading)\n    {\n        _606 = int(_429_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _606 = shading;\n    }\n    if (_606)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_466 & 2) != 0)\n        {\n            float4 _622 = tangent;\n            float4 _624 = tangent;\n            float4 _629 = tangent;\n            float3 _631 = _629.xyz * rsqrt(max(dot(_622.xyz, _624.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _631.x;\n            tangent.y = _631.y;\n            tangent.z = _631.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _296 = cross(model[1].xyz, model[2].xyz);\n    float _299 = (dot(model[0].xyz, _296) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _803 = { mul(float4(position, 1.0f), model).xyz, (((_296 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _299, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _299), texcoord0 * _97_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _803;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _203 = _97_fa_stereo.x > 0.5f;\n    int _204;\n    if (_203)\n    {\n        _204 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _204 = gl_InstanceIndex;\n    }\n    bool _217 = asfloat(fa_vs_points.Load4(_204 * 32 + 0)).w < 0.5f;\n    bool _241;\n    if (!_217)\n    {\n        int _229;\n        if (_203)\n        {\n            _229 = gl_InstanceIndex >> 1;\n        }\n        else\n        {\n            _229 = gl_InstanceIndex;\n        }\n        _241 = asfloat(fa_vs_extra.Load(_229 * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _241 = _217;\n    }\n    if (_241)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_204 * 32 + 0)).xyz;\n    int _258;\n    if (_203)\n    {\n        _258 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _258 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_258 * 32 + 16));\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _105 = _97_fa_stereo.x > 0.5f;\n    bool _115;\n    if (_105)\n    {\n        _115 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _115 = _105;\n    }\n    float4x4 _117;\n    if (_115)\n    {\n        _117 = _97_fa_view_proj_r;\n    }\n    else\n    {\n        _117 = _97_fa_view_proj;\n    }\n    return _117;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _134 = _97_fa_retro.x > 0.0f;\n    bool _142;\n    if (_134)\n    {\n        _142 = p.w > 0.0f;\n    }\n    else\n    {\n        _142 = _134;\n    }\n    if (_142)\n    {\n        float2 _155 = float2(_97_fa_retro.x * _97_fa_retro.y, _97_fa_retro.x) * 0.5f;\n        float4 _156 = p;\n        float _159 = p.w;\n        float _170 = p.w;\n        float2 _171 = (floor(((_156.xy / _159.xx) * _155) + 0.5f.xx) / _155) * _170;\n        p.x = _171.x;\n        p.y = _171.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _183;\n    if (_97_fa_retro.z > 0.5f)\n    {\n        _183 = uv * p.w;\n    }\n    else\n    {\n        _183 = uv;\n    }\n    return _183;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _663 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _807 = _663.uv;\n    VertexData param_6 = _663;\n    vertex(param_6);\n    _807 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _692 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _692;\n    float4 param_7 = _692;\n    float4 _695 = fa_retro_snap(param_7);\n    clip = _695;\n    float2 param_8 = _807;\n    float4 param_9 = _695;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_97_fa_stereo.x > 0.5f)\n    {\n        float _714 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _838 = clip;\n        inside = _838.w + (_714 * _838.x);\n        _838.x = (0.5f * _838.x) + ((0.5f * _714) * _838.w);\n        clip = _838;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(_429_fa_skin_info.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = _768_fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_93",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_403",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_713",
            "hlsl_register_b_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1277",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_3088",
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
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 1
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _84_fa_view_proj : packoffset(c0);\n    row_major float4x4 _84_fa_light_vp : packoffset(c4);\n    float4 _84_fa_uv_scale : packoffset(c8);\n    float4 _84_fa_time : packoffset(c9);\n    float4 _84_fa_lm_so : packoffset(c10);\n    float4 _84_fa_retro : packoffset(c11);\n    float4 _84_fa_weather : packoffset(c12);\n    float4 _84_fa_weather2 : packoffset(c13);\n    float4 _84_fa_wind_a : packoffset(c14);\n    float4 _84_fa_wind_b : packoffset(c15);\n    row_major float4x4 _84_fa_view_proj_r : packoffset(c16);\n    float4 _84_fa_stereo : packoffset(c20);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _416_fa_skin_info : packoffset(c0);\n    float4 _416_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _718_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _382 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _382) & 65535u);\n    return float((weights[i >> 1] >> _382) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_416_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _429 = int(_416_fa_skin_layout.x);\n    if (_429 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _446 = asfloat(weights[i]);\n            int _459 = base + ((int(joints[i]) + ((_446 < 0.0f) ? 256 : 0)) * 3);\n            float _462 = abs(_446);\n            int param = _459;\n            r0 += (fa_pal_texel(param) * _462);\n            int param_1 = _459 + 1;\n            r1 += (fa_pal_texel(param_1) * _462);\n            int param_2 = _459 + 2;\n            r2 += (fa_pal_texel(param_2) * _462);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _429)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _514 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_514 == 0.0f)\n            {\n                break;\n            }\n            int _525 = base + (param_6 * 3);\n            total += _514;\n            int param_7 = _525;\n            r0 += (fa_pal_texel(param_7) * _514);\n            int param_8 = _525 + 1;\n            r1 += (fa_pal_texel(param_8) * _514);\n            int param_9 = _525 + 2;\n            r2 += (fa_pal_texel(param_9) * _514);\n        }\n        if ((_429 < 8) && (total > 0.0f))\n        {\n            float4 _563 = total.xxxx;\n            r0 /= _563;\n            r1 /= _563;\n            r2 /= _563;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _282 = cross(model[1].xyz, model[2].xyz);\n    float _285 = (dot(model[0].xyz, _282) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _772 = { mul(float4(position, 1.0f), model).xyz, (((_282 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _285, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _285), texcoord0 * _84_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _772;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _189 = _84_fa_stereo.x > 0.5f;\n    int _190;\n    if (_189)\n    {\n        _190 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _190 = gl_InstanceIndex;\n    }\n    bool _203 = asfloat(fa_vs_points.Load4(_190 * 32 + 0)).w < 0.5f;\n    bool _227;\n    if (!_203)\n    {\n        int _215;\n        if (_189)\n        {\n            _215 = gl_InstanceIndex >> 1;\n        }\n        else\n        {\n            _215 = gl_InstanceIndex;\n        }\n        _227 = asfloat(fa_vs_extra.Load(_215 * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _227 = _203;\n    }\n    if (_227)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_190 * 32 + 0)).xyz;\n    int _244;\n    if (_189)\n    {\n        _244 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _244 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_244 * 32 + 16));\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _91 = _84_fa_stereo.x > 0.5f;\n    bool _101;\n    if (_91)\n    {\n        _101 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _101 = _91;\n    }\n    float4x4 _103;\n    if (_101)\n    {\n        _103 = _84_fa_view_proj_r;\n    }\n    else\n    {\n        _103 = _84_fa_view_proj;\n    }\n    return _103;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _120 = _84_fa_retro.x > 0.0f;\n    bool _128;\n    if (_120)\n    {\n        _128 = p.w > 0.0f;\n    }\n    else\n    {\n        _128 = _120;\n    }\n    if (_128)\n    {\n        float2 _141 = float2(_84_fa_retro.x * _84_fa_retro.y, _84_fa_retro.x) * 0.5f;\n        float4 _142 = p;\n        float _145 = p.w;\n        float _156 = p.w;\n        float2 _157 = (floor(((_142.xy / _145.xx) * _141) + 0.5f.xx) / _141) * _156;\n        p.x = _157.x;\n        p.y = _157.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _169;\n    if (_84_fa_retro.z > 0.5f)\n    {\n        _169 = uv * p.w;\n    }\n    else\n    {\n        _169 = uv;\n    }\n    return _169;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _637 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _776 = _637.uv;\n    VertexData param_6 = _637;\n    vertex(param_6);\n    _776 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _666 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _666;\n    float4 param_7 = _666;\n    float4 _669 = fa_retro_snap(param_7);\n    clip = _669;\n    float2 param_8 = _776;\n    float4 param_9 = _669;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_84_fa_stereo.x > 0.5f)\n    {\n        float _688 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _811 = clip;\n        inside = _811.w + (_688 * _811.x);\n        _811.x = (0.5f * _811.x) + ((0.5f * _688) * _811.w);\n        clip = _811;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(_416_fa_skin_info.w);\n    float4x4 _732 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_732, _718_fa_base_model);\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_389",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_662",
            "hlsl_register_b_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1277",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_3088",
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
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 1
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _113_fa_view_proj : packoffset(c0);\n    row_major float4x4 _113_fa_light_vp : packoffset(c4);\n    float4 _113_fa_uv_scale : packoffset(c8);\n    float4 _113_fa_time : packoffset(c9);\n    float4 _113_fa_lm_so : packoffset(c10);\n    float4 _113_fa_retro : packoffset(c11);\n    float4 _113_fa_weather : packoffset(c12);\n    float4 _113_fa_weather2 : packoffset(c13);\n    float4 _113_fa_wind_a : packoffset(c14);\n    float4 _113_fa_wind_b : packoffset(c15);\n    row_major float4x4 _113_fa_view_proj_r : packoffset(c16);\n    float4 _113_fa_stereo : packoffset(c20);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _445_fa_skin_info : packoffset(c0);\n    float4 _445_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _1028_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _678;\n    if (h <= (-3))\n    {\n        _678 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _678 = h;\n    }\n    return _678;\n}\n\nint fa_morph_header()\n{\n    int param = int(_445_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _698 = fa_morph_header();\n    if (_698 < 0)\n    {\n        return;\n    }\n    int param = _698;\n    float4 _707 = fa_pal_texel(param);\n    int _713 = min(int(_707.x), 64);\n    int _717 = int(_707.y);\n    int _722 = max(int(_707.z), 1);\n    int _726 = int(_707.w);\n    int _729 = _726 & 1;\n    int _730 = 1 + _729;\n    int _734 = _730 + ((_726 >> 1) & 1);\n    if (gl_VertexIndex >= _717)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _773;\n    for (int i = 0; i < _713; i++)\n    {\n        int param_1 = (_698 + 1) + (i >> 1);\n        float4 _768 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _773 = _768.xy;\n        }\n        else\n        {\n            _773 = _768.zw;\n        }\n        int _791 = ((int(_773.x) * _717) + gl_VertexIndex) * _734;\n        int param_2 = _791;\n        int param_3 = _722;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _773.y);\n        if (shading)\n        {\n            if (_729 != 0)\n            {\n                int param_4 = _791 + 1;\n                int param_5 = _722;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _773.y);\n            }\n            if ((_726 & 2) != 0)\n            {\n                int param_6 = _791 + _730;\n                int param_7 = _722;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _773.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _850 = tangent;\n    float3 _852 = _850.xyz + dt;\n    tangent.x = _852.x;\n    tangent.y = _852.y;\n    tangent.z = _852.z;\n    bool _866;\n    if (shading)\n    {\n        _866 = int(_445_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _866 = shading;\n    }\n    if (_866)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_726 & 2) != 0)\n        {\n            float4 _882 = tangent;\n            float4 _884 = tangent;\n            float4 _889 = tangent;\n            float3 _891 = _889.xyz * rsqrt(max(dot(_882.xyz, _884.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _891.x;\n            tangent.y = _891.y;\n            tangent.z = _891.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _411 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _411) & 65535u);\n    return float((weights[i >> 1] >> _411) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_445_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _458 = int(_445_fa_skin_layout.x);\n    if (_458 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _475 = asfloat(weights[i]);\n            int _488 = base + ((int(joints[i]) + ((_475 < 0.0f) ? 256 : 0)) * 3);\n            float _491 = abs(_475);\n            int param = _488;\n            r0 += (fa_pal_texel(param) * _491);\n            int param_1 = _488 + 1;\n            r1 += (fa_pal_texel(param_1) * _491);\n            int param_2 = _488 + 2;\n            r2 += (fa_pal_texel(param_2) * _491);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _458)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _543 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_543 == 0.0f)\n            {\n                break;\n            }\n            int _554 = base + (param_6 * 3);\n            total += _543;\n            int param_7 = _554;\n            r0 += (fa_pal_texel(param_7) * _543);\n            int param_8 = _554 + 1;\n            r1 += (fa_pal_texel(param_8) * _543);\n            int param_9 = _554 + 2;\n            r2 += (fa_pal_texel(param_9) * _543);\n        }\n        if ((_458 < 8) && (total > 0.0f))\n        {\n            float4 _592 = total.xxxx;\n            r0 /= _592;\n            r1 /= _592;\n            r2 /= _592;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _311 = cross(model[1].xyz, model[2].xyz);\n    float _314 = (dot(model[0].xyz, _311) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1076 = { mul(float4(position, 1.0f), model).xyz, (((_311 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _314, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _314), texcoord0 * _113_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1076;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _218 = _113_fa_stereo.x > 0.5f;\n    int _219;\n    if (_218)\n    {\n        _219 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _219 = gl_InstanceIndex;\n    }\n    bool _232 = asfloat(fa_vs_points.Load4(_219 * 32 + 0)).w < 0.5f;\n    bool _256;\n    if (!_232)\n    {\n        int _244;\n        if (_218)\n        {\n            _244 = gl_InstanceIndex >> 1;\n        }\n        else\n        {\n            _244 = gl_InstanceIndex;\n        }\n        _256 = asfloat(fa_vs_extra.Load(_244 * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _256 = _232;\n    }\n    if (_256)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_219 * 32 + 0)).xyz;\n    int _273;\n    if (_218)\n    {\n        _273 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _273 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_273 * 32 + 16));\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _120 = _113_fa_stereo.x > 0.5f;\n    bool _130;\n    if (_120)\n    {\n        _130 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _130 = _120;\n    }\n    float4x4 _132;\n    if (_130)\n    {\n        _132 = _113_fa_view_proj_r;\n    }\n    else\n    {\n        _132 = _113_fa_view_proj;\n    }\n    return _132;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _149 = _113_fa_retro.x > 0.0f;\n    bool _157;\n    if (_149)\n    {\n        _157 = p.w > 0.0f;\n    }\n    else\n    {\n        _157 = _149;\n    }\n    if (_157)\n    {\n        float2 _170 = float2(_113_fa_retro.x * _113_fa_retro.y, _113_fa_retro.x) * 0.5f;\n        float4 _171 = p;\n        float _174 = p.w;\n        float _185 = p.w;\n        float2 _186 = (floor(((_171.xy / _174.xx) * _170) + 0.5f.xx) / _170) * _185;\n        p.x = _186.x;\n        p.y = _186.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _198;\n    if (_113_fa_retro.z > 0.5f)\n    {\n        _198 = uv * p.w;\n    }\n    else\n    {\n        _198 = uv;\n    }\n    return _198;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _923 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _1080 = _923.uv;\n    VertexData param_6 = _923;\n    vertex(param_6);\n    _1080 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _952 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _952;\n    float4 param_7 = _952;\n    float4 _955 = fa_retro_snap(param_7);\n    clip = _955;\n    float2 param_8 = _1080;\n    float4 param_9 = _955;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_113_fa_stereo.x > 0.5f)\n    {\n        float _974 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _1123 = clip;\n        inside = _1123.w + (_974 * _1123.x);\n        _1123.x = (0.5f * _1123.x) + ((0.5f * _974) * _1123.w);\n        clip = _1123;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _1003 = int(_445_fa_skin_info.w);\n    fa_anim_header = _1003;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = _1003;\n    float4x4 _1042 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1042, _1028_fa_base_model);\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_109",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_419",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_973",
            "hlsl_register_b_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1277",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_3088",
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
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 1
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _72_fa_view_proj : packoffset(c0);\n    row_major float4x4 _72_fa_light_vp : packoffset(c4);\n    float4 _72_fa_uv_scale : packoffset(c8);\n    float4 _72_fa_time : packoffset(c9);\n    float4 _72_fa_lm_so : packoffset(c10);\n    float4 _72_fa_retro : packoffset(c11);\n    float4 _72_fa_weather : packoffset(c12);\n    float4 _72_fa_weather2 : packoffset(c13);\n    float4 _72_fa_wind_a : packoffset(c14);\n    float4 _72_fa_wind_b : packoffset(c15);\n    row_major float4x4 _72_fa_view_proj_r : packoffset(c16);\n    float4 _72_fa_stereo : packoffset(c20);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _355_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _355_fa_vel_prev_vp : packoffset(c4);\n    float4 _355_fa_vel_on : packoffset(c8);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _534_fa_base_model : packoffset(c0);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_time_now()\n{\n    return _72_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _277 = cross(model[1].xyz, model[2].xyz);\n    float _280 = (dot(model[0].xyz, _277) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _575 = { mul(float4(position, 1.0f), model).xyz, (((_277 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _280, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _280), texcoord0 * _72_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _575;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _184 = _72_fa_stereo.x > 0.5f;\n    int _186;\n    if (_184)\n    {\n        _186 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _186 = gl_InstanceIndex;\n    }\n    bool _198 = asfloat(fa_vs_points.Load4(_186 * 32 + 0)).w < 0.5f;\n    bool _222;\n    if (!_198)\n    {\n        int _210;\n        if (_184)\n        {\n            _210 = gl_InstanceIndex >> 1;\n        }\n        else\n        {\n            _210 = gl_InstanceIndex;\n        }\n        _222 = asfloat(fa_vs_extra.Load(_210 * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _222 = _198;\n    }\n    if (_222)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_186 * 32 + 0)).xyz;\n    int _239;\n    if (_184)\n    {\n        _239 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _239 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_239 * 32 + 16));\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _81 = _72_fa_stereo.x > 0.5f;\n    bool _91;\n    if (_81)\n    {\n        _91 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _91 = _81;\n    }\n    float4x4 _93;\n    if (_91)\n    {\n        _93 = _72_fa_view_proj_r;\n    }\n    else\n    {\n        _93 = _72_fa_view_proj;\n    }\n    return _93;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _109 = _72_fa_retro.x > 0.0f;\n    bool _117;\n    if (_109)\n    {\n        _117 = p.w > 0.0f;\n    }\n    else\n    {\n        _117 = _109;\n    }\n    if (_117)\n    {\n        float2 _130 = float2(_72_fa_retro.x * _72_fa_retro.y, _72_fa_retro.x) * 0.5f;\n        float4 _131 = p;\n        float _134 = p.w;\n        float _145 = p.w;\n        float2 _146 = (floor(((_131.xy / _134.xx) * _130) + 0.5f.xx) / _130) * _145;\n        p.x = _146.x;\n        p.y = _146.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _158;\n    if (_72_fa_retro.z > 0.5f)\n    {\n        _158 = uv * p.w;\n    }\n    else\n    {\n        _158 = uv;\n    }\n    return _158;\n}\n\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _359;\n    if (has_prev)\n    {\n        _359 = _355_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _359 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _374 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _576 = _374.world_pos;\n    float2 _579 = _374.uv;\n    VertexData param_6 = _374;\n    vertex(param_6);\n    _576 = param_6.world_pos;\n    _579 = param_6.uv;\n    float4 _388 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _406 = mul(_388, fa_view_proj_eye());\n    float4 clip = _406;\n    float4 param_7 = _406;\n    float4 _412 = fa_retro_snap(param_7);\n    clip = _412;\n    float2 param_8 = _579;\n    float4 param_9 = _412;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_576, 1.0f), _72_fa_light_vp).z;\n    fa_pre_r0 = float3(_72_fa_light_vp[0].x, _72_fa_light_vp[1].x, _72_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_72_fa_light_vp[0].y, _72_fa_light_vp[1].y, _72_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_72_fa_light_vp[0].z, _72_fa_light_vp[1].z, _72_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_359)\n    {\n        fa_vtime.x = _355_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_388, _355_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _355_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = _534_fa_base_model;\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = false;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer points : register(t5);\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _672_fa_camera_pos : packoffset(c0);\n    float4 _672_fa_ambient : packoffset(c1);\n    float4 _672_fa_base_color : packoffset(c2);\n    float4 _672_fa_emissive : packoffset(c3);\n    float4 _672_fa_model_emissive : packoffset(c4);\n    float4 _672_fa_pbr : packoffset(c5);\n    float4 _672_fa_maps : packoffset(c6);\n    float4 _672_fa_fog : packoffset(c7);\n    float4 _672_fa_fog_b : packoffset(c8);\n    float4 _672_fa_fog_c : packoffset(c9);\n    float4 _672_fa_counts : packoffset(c10);\n    float4 _672_fa_env_sky : packoffset(c11);\n    float4 _672_fa_env_horizon : packoffset(c12);\n    float4 _672_fa_time : packoffset(c13);\n    float4 _672_fa_cl_vpx : packoffset(c14);\n    float4 _672_fa_cl_vpy : packoffset(c15);\n    float4 _672_fa_cl_vpw : packoffset(c16);\n    float4 _672_fa_cl_fwd : packoffset(c17);\n    float4 _672_fa_cl_grid : packoffset(c18);\n    float4 _672_fa_cl_info : packoffset(c19);\n    float4 _672_fa_layers_a : packoffset(c20);\n    float4 _672_fa_layers_b : packoffset(c21);\n    float4 _672_fa_layers_c : packoffset(c22);\n    float4 _672_fa_layers_d : packoffset(c23);\n    float4 _672_fa_ct_a : packoffset(c24);\n    float4 _672_fa_ct_b : packoffset(c25);\n    float4 _672_fa_ct_vpx : packoffset(c26);\n    float4 _672_fa_ct_vpy : packoffset(c27);\n    float4 _672_fa_ct_vpw : packoffset(c28);\n    float4 _672_fa_ct_fwd : packoffset(c29);\n    float4 _672_fa_tr_a : packoffset(c30);\n    float4 _672_fa_tr_b : packoffset(c31);\n    float4 _672_fa_probe_sh[9] : packoffset(c32);\n    float4 _672_fa_atlas : packoffset(c41);\n    float4 _672_fa_rpa_tile : packoffset(c42);\n    float4 _672_fa_rpa_pos : packoffset(c43);\n    float4 _672_fa_rpa_bx : packoffset(c44);\n    float4 _672_fa_rpa_by : packoffset(c45);\n    float4 _672_fa_rpa_bz : packoffset(c46);\n    float4 _672_fa_rpb_tile : packoffset(c47);\n    float4 _672_fa_rpb_pos : packoffset(c48);\n    float4 _672_fa_rpb_bx : packoffset(c49);\n    float4 _672_fa_rpb_by : packoffset(c50);\n    float4 _672_fa_rpb_bz : packoffset(c51);\n    float4 _672_fa_gi : packoffset(c52);\n    float4 _672_fa_gi_px : packoffset(c53);\n    float4 _672_fa_pv : packoffset(c54);\n    float4 _672_fa_retro : packoffset(c55);\n    float4 _672_fa_retro_b : packoffset(c56);\n    float4 _672_fa_layers_e : packoffset(c57);\n    float4 _672_fa_layers_f : packoffset(c58);\n    float4 _672_fa_leaf_a : packoffset(c59);\n    float4 _672_fa_leaf_b : packoffset(c60);\n    float4 _672_fa_weather : packoffset(c61);\n    float4 _672_fa_weather2 : packoffset(c62);\n    float4 _672_fa_vt[5] : packoffset(c63);\n    float4 _672_fa_weather3 : packoffset(c68);\n    float4 _672_fa_weather4 : packoffset(c69);\n    float4 _672_fa_camera_pos_r : packoffset(c70);\n    float4 _672_fa_stereo_px : packoffset(c71);\n    float4 _672_fa_fg0 : packoffset(c72);\n    float4 _672_fa_fg1 : packoffset(c73);\n    float4 _672_fa_fg_rect : packoffset(c74);\n};\n\nTexture2D<float4> fa_light_tex : register(t6);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_fog_behind;\nstatic float fa_fog_behind_k;\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _677;\n    if (_672_fa_retro_b.z > 0.5f)\n    {\n        _677 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _677 = uv;\n    }\n    return _677;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _219;\n    if (info.x < 0.0f)\n    {\n        _219 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _219 = info.x;\n    }\n    int _231 = int(_219);\n    int param = _231 + (level >> 1);\n    float4 _238 = fa_vt_texel(param);\n    float2 _243;\n    if ((level & 1) == 0)\n    {\n        _243 = _238.xy;\n    }\n    else\n    {\n        _243 = _238.zw;\n    }\n    float2 _262 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _265 = frac(uv);\n    float2 _280 = min(floor((_265 * _262) * 0.0078125f.xx), ceil(_262 * 0.0078125f.xx) - 1.0f.xx);\n    int _296 = (int(_243.x) + (int(_280.y) * int(_243.y))) + int(_280.x);\n    int param_1 = (_231 + 8) + (_296 >> 2);\n    float4 _305 = fa_vt_texel(param_1);\n    int _309 = _296 & 3;\n    float _313;\n    if (_309 == 0)\n    {\n        _313 = _305.x;\n    }\n    else\n    {\n        float _321;\n        if (_309 == 1)\n        {\n            _321 = _305.y;\n        }\n        else\n        {\n            float _329;\n            if (_309 == 2)\n            {\n                _329 = _305.z;\n            }\n            else\n            {\n                _329 = _305.w;\n            }\n            _321 = _329;\n        }\n        _313 = _321;\n    }\n    float _343 = max(_313 - 1.0f, 0.0f);\n    float _348 = floor(_343 * 0.000244140625f);\n    float _353 = _343 - (_348 * 4096.0f);\n    float _358 = floor(_353 * 0.015625f);\n    float2 _374 = max(floor(info.yz * exp2(-_348)), 1.0f.xx);\n    return float4((((float2(_353 - (_358 * 64.0f), _358) * 136.0f) + 4.0f.xx) + clamp((_265 * _374) - (min(floor(_280 * exp2(float(level) - _348)), ceil(_374 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _374 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _431 = dx * info.yz;\n    float2 _436 = dy * info.yz;\n    float _440 = dot(_431, _431);\n    float _444 = dot(_436, _436);\n    float _466 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _477 = clamp((0.5f * log2(max(max(min(_440, _444), max(_440, _444) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _466);\n    float _480 = floor(_477);\n    weight = _477 - _480;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_480);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_480 + 1.0f, _466));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _507 = dx * tap.zw;\n    float2 _512 = dy * tap.zw;\n    float _520 = max(length(_507), length(_512)) * side;\n    float _524;\n    if (_520 > 4.0f)\n    {\n        _524 = 4.0f / _520;\n    }\n    else\n    {\n        _524 = 1.0f;\n    }\n    return float4(_507 * _524, _512 * _524);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _566 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _572 = min(_566, 128.0f.xx - _566);\n    float3 _587 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _597 = (min(_572.x, _572.y) < 2.0f).xxx;\n    return float4(float3(_597.x ? 0.0f.xxx.x : _587.x, _597.y ? 0.0f.xxx.y : _587.y, _597.z ? 0.0f.xxx.z : _587.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _654 = fa_linear_to_srgb(param);\n        c = _654;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _662 = fa_srgb_to_linear(param_1);\n            c = _662;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _110;\n    if (i.front_facing)\n    {\n        _110 = i.world_normal;\n    }\n    else\n    {\n        _110 = -i.world_normal;\n    }\n    float3 _134 = normalize(i.world_tangent.xyz - (_110 * dot(_110, i.world_tangent.xyz)));\n    float3 _162 = normalize(((_134 * m.x) + ((cross(_110, _134) * i.world_tangent.w) * m.y)) + (_110 * m.z));\n    float3 _165;\n    if (i.front_facing)\n    {\n        _165 = _162;\n    }\n    else\n    {\n        _165 = -_162;\n    }\n    return _165;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _704 = ddx(i.uv);\n    float2 _708 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_672_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _672_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _704;\n        float2 param_3 = _708;\n        float param_4 = _672_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _704;\n        float2 param_9 = _708;\n        float4 param_10 = param_5;\n        float param_11 = _672_fa_vt[0].w;\n        float4 _750 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _704;\n        float2 param_13 = _708;\n        float4 param_14 = param_6;\n        float param_15 = _672_fa_vt[0].w;\n        float4 _761 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _750.xy, _750.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _761.xy, _761.zw), param_7.xxxx);\n        if (_672_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _672_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _672_fa_env_horizon.w);\n    }\n    float param_19 = _672_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _820 = fa_tex_fix(param_21, param_22);\n    float4 _1932 = base_t;\n    _1932.x = _820.x;\n    _1932.y = _820.y;\n    _1932.z = _820.z;\n    base_t = _1932;\n    float4 _834 = (_1932 * _672_fa_base_color) * i.vertex_color;\n    float3 _1864 = i.world_normal;\n    float2 _1887 = 0.0f.xx;\n    if (_672_fa_maps.z > 0.5f)\n    {\n        float2 _856 = ddx(i.uv);\n        float2 _860 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_672_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _672_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _856;\n            float2 param_26 = _860;\n            float param_27 = _672_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _856;\n            float2 param_32 = _860;\n            float4 param_33 = param_28;\n            float param_34 = _672_fa_vt[1].w;\n            float4 _899 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _856;\n            float2 param_36 = _860;\n            float4 param_37 = param_29;\n            float param_38 = _672_fa_vt[1].w;\n            float4 _910 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _899.xy, _899.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _910.xy, _910.zw), param_30.xxxx);\n            if (_672_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _672_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _672_fa_env_horizon.w);\n        }\n        float param_42 = _672_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _969 = fa_tex_fix(param_44, param_45);\n        float3 m = (_969 * 2.0f) - 1.0f.xxx;\n        bool _976 = _672_fa_layers_f.w > 0.5f;\n        bool _983;\n        if (_976)\n        {\n            _983 = _672_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _983 = _976;\n        }\n        if (_983)\n        {\n            _1887 = m.xy;\n        }\n        else\n        {\n            float3 _992 = m;\n            float2 _994 = _992.xy * _672_fa_maps.x;\n            float3 _1941 = _992;\n            _1941.x = _994.x;\n            _1941.y = _994.y;\n            m = _1941;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1941;\n            _1864 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1008 = ddx(i.uv);\n    float2 _1012 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_672_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _672_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1008;\n        float2 param_51 = _1012;\n        float param_52 = _672_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _1008;\n        float2 param_57 = _1012;\n        float4 param_58 = param_53;\n        float param_59 = _672_fa_vt[2].w;\n        float4 _1051 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1008;\n        float2 param_61 = _1012;\n        float4 param_62 = param_54;\n        float param_63 = _672_fa_vt[2].w;\n        float4 _1062 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1051.xy, _1051.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1062.xy, _1062.zw), param_55.xxxx);\n        if (_672_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _672_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _672_fa_env_horizon.w);\n    }\n    float param_67 = _672_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1120 = fa_tex_fix(param_69, param_70);\n    float4 _1945 = mrt;\n    _1945.x = _1120.x;\n    _1945.y = _1120.y;\n    _1945.z = _1120.z;\n    mrt = _1945;\n    float2 _1146 = ddx(i.uv);\n    float2 _1150 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_672_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _672_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1146;\n        float2 param_74 = _1150;\n        float param_75 = _672_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1146;\n        float2 param_80 = _1150;\n        float4 param_81 = param_76;\n        float param_82 = _672_fa_vt[3].w;\n        float4 _1189 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1146;\n        float2 param_84 = _1150;\n        float4 param_85 = param_77;\n        float param_86 = _672_fa_vt[3].w;\n        float4 _1200 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1189.xy, _1189.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1200.xy, _1200.zw), param_78.xxxx);\n        if (_672_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _672_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _672_fa_env_horizon.w);\n    }\n    float param_90 = _672_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1260 = fa_tex_fix(param_92, param_93);\n    float2 _1272 = ddx(i.uv);\n    float2 _1276 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_672_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _672_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1272;\n        float2 param_97 = _1276;\n        float param_98 = _672_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1272;\n        float2 param_103 = _1276;\n        float4 param_104 = param_99;\n        float param_105 = _672_fa_vt[4].w;\n        float4 _1315 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1272;\n        float2 param_107 = _1276;\n        float4 param_108 = param_100;\n        float param_109 = _672_fa_vt[4].w;\n        float4 _1326 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1315.xy, _1315.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1326.xy, _1326.zw), param_101.xxxx);\n        if (_672_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _672_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _672_fa_env_horizon.w);\n    }\n    if (_672_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _672_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1396 = fa_tex_fix(param_115, param_116);\n    float _1869 = _672_fa_layers_a.x;\n    float _1870 = _672_fa_layers_a.y;\n    float _1873 = _672_fa_layers_a.z;\n    float _1872 = _672_fa_layers_b.w;\n    float _1875 = _672_fa_layers_c.x;\n    if (_672_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_672_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1869 *= _1260.y;\n            _1870 *= _1260.z;\n            _1872 *= occ_t.w;\n        }\n        if (_672_fa_layers_c.z > 1.5f)\n        {\n            _1873 *= mrt.x;\n            _1875 *= mrt.w;\n        }\n    }\n    Surface _1914 = { _834.xyz, _834.w, _1864, clamp(_672_fa_pbr.x * _1120.z, 0.0f, 1.0f), clamp(_672_fa_pbr.y * _1120.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_672_fa_maps.y * (_1260.x - 1.0f)), _672_fa_emissive.xyz + (_672_fa_model_emissive.xyz * _1396), _1869, _1870, _672_fa_layers_b.xyz, _1872, _1873, _672_fa_layers_a.w, _1875, _672_fa_layers_c.y, _672_fa_layers_d.xyz, _672_fa_tr_a.x, _672_fa_tr_a.y, _672_fa_tr_b.xyz, _672_fa_tr_a.z, _672_fa_layers_e.x, _672_fa_layers_e.y, _672_fa_layers_e.z, _672_fa_layers_f.xyz, _672_fa_layers_e.w, _1887 };\n    return _1914;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * asfloat(points.Load(28)));\n}\n\nvoid frag_main()\n{\n    fa_fog_behind = 0.0f.xxx;\n    fa_fog_behind_k = 0.0f;\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _1735 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1735 = -_1735;\n    }\n    float2 param = fa_uv;\n    float2 _1564 = fa_retro_uv(param);\n    bool _1572 = _672_fa_stereo_px.x > 0.0f;\n    bool _1580;\n    if (_1572)\n    {\n        _1580 = gl_FragCoord.x >= _672_fa_stereo_px.x;\n    }\n    else\n    {\n        _1580 = _1572;\n    }\n    float4 _1581;\n    if (_1580)\n    {\n        _1581 = _672_fa_camera_pos_r;\n    }\n    else\n    {\n        _1581 = _672_fa_camera_pos;\n    }\n    float3 _1594 = normalize(_1581.xyz - fa_world_pos);\n    SurfaceInput _1748 = { fa_world_pos, _1735, fa_world_tangent, _1564, fa_vertex_color, _1594, gl_FrontFacing };\n    SurfaceInput param_1 = _1748;\n    SurfaceInput _1756 = { fa_world_pos, _1735, fa_world_tangent, _1564, fa_vertex_color, _1594, gl_FrontFacing };\n    SurfaceInput param_2 = _1756;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _1609 = normalize(param_3.normal);\n    float3 _1624 = normalize(float3(dot(fa_pre_r0, _1609), dot(fa_pre_r1, _1609), dot(fa_pre_r2, _1609)));\n    float _1636 = _1624.z;\n    float2 e = _1624.xy / ((abs(_1624.x) + abs(_1624.y)) + abs(_1636)).xx;\n    if (_1636 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _1679 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _1686;\n    if (_1679)\n    {\n        _1686 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _1686 = _1679;\n    }\n    if (_1686)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_329",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_510",
            "hlsl_register_b_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_672",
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
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 1
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "hlsl_register_t_n": 6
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
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _107_fa_view_proj : packoffset(c0);\n    row_major float4x4 _107_fa_light_vp : packoffset(c4);\n    float4 _107_fa_uv_scale : packoffset(c8);\n    float4 _107_fa_time : packoffset(c9);\n    float4 _107_fa_lm_so : packoffset(c10);\n    float4 _107_fa_retro : packoffset(c11);\n    float4 _107_fa_weather : packoffset(c12);\n    float4 _107_fa_weather2 : packoffset(c13);\n    float4 _107_fa_wind_a : packoffset(c14);\n    float4 _107_fa_wind_b : packoffset(c15);\n    row_major float4x4 _107_fa_view_proj_r : packoffset(c16);\n    float4 _107_fa_stereo : packoffset(c20);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _442_fa_skin_info : packoffset(c0);\n    float4 _442_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _669_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _669_fa_vel_prev_vp : packoffset(c4);\n    float4 _669_fa_vel_on : packoffset(c8);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _871_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _428;\n    if (h <= (-3))\n    {\n        _428 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _428 = h;\n    }\n    return _428;\n}\n\nint fa_morph_header()\n{\n    int param = int(_442_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _451 = fa_morph_header();\n    if (_451 < 0)\n    {\n        return;\n    }\n    int param = _451;\n    float4 _460 = fa_pal_texel(param);\n    int _466 = min(int(_460.x), 64);\n    int _470 = int(_460.y);\n    int _475 = max(int(_460.z), 1);\n    int _479 = int(_460.w);\n    int _482 = _479 & 1;\n    int _483 = 1 + _482;\n    int _487 = _483 + ((_479 >> 1) & 1);\n    if (gl_VertexIndex >= _470)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _526;\n    for (int i = 0; i < _466; i++)\n    {\n        int param_1 = (_451 + 1) + (i >> 1);\n        float4 _521 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _526 = _521.xy;\n        }\n        else\n        {\n            _526 = _521.zw;\n        }\n        int _544 = ((int(_526.x) * _470) + gl_VertexIndex) * _487;\n        int param_2 = _544;\n        int param_3 = _475;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _526.y);\n        if (shading)\n        {\n            if (_482 != 0)\n            {\n                int param_4 = _544 + 1;\n                int param_5 = _475;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _526.y);\n            }\n            if ((_479 & 2) != 0)\n            {\n                int param_6 = _544 + _483;\n                int param_7 = _475;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _526.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _603 = tangent;\n    float3 _605 = _603.xyz + dt;\n    tangent.x = _605.x;\n    tangent.y = _605.y;\n    tangent.z = _605.z;\n    bool _619;\n    if (shading)\n    {\n        _619 = int(_442_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _619 = shading;\n    }\n    if (_619)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_479 & 2) != 0)\n        {\n            float4 _635 = tangent;\n            float4 _637 = tangent;\n            float4 _642 = tangent;\n            float3 _644 = _642.xyz * rsqrt(max(dot(_635.xyz, _637.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _644.x;\n            tangent.y = _644.y;\n            tangent.z = _644.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _107_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _310 = cross(model[1].xyz, model[2].xyz);\n    float _313 = (dot(model[0].xyz, _310) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _907 = { mul(float4(position, 1.0f), model).xyz, (((_310 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _313, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _313), texcoord0 * _107_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _907;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _218 = _107_fa_stereo.x > 0.5f;\n    int _219;\n    if (_218)\n    {\n        _219 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _219 = gl_InstanceIndex;\n    }\n    bool _231 = asfloat(fa_vs_points.Load4(_219 * 32 + 0)).w < 0.5f;\n    bool _255;\n    if (!_231)\n    {\n        int _243;\n        if (_218)\n        {\n            _243 = gl_InstanceIndex >> 1;\n        }\n        else\n        {\n            _243 = gl_InstanceIndex;\n        }\n        _255 = asfloat(fa_vs_extra.Load(_243 * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _255 = _231;\n    }\n    if (_255)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_219 * 32 + 0)).xyz;\n    int _272;\n    if (_218)\n    {\n        _272 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _272 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_272 * 32 + 16));\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _115 = _107_fa_stereo.x > 0.5f;\n    bool _125;\n    if (_115)\n    {\n        _125 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _125 = _115;\n    }\n    float4x4 _127;\n    if (_125)\n    {\n        _127 = _107_fa_view_proj_r;\n    }\n    else\n    {\n        _127 = _107_fa_view_proj;\n    }\n    return _127;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _143 = _107_fa_retro.x > 0.0f;\n    bool _151;\n    if (_143)\n    {\n        _151 = p.w > 0.0f;\n    }\n    else\n    {\n        _151 = _143;\n    }\n    if (_151)\n    {\n        float2 _164 = float2(_107_fa_retro.x * _107_fa_retro.y, _107_fa_retro.x) * 0.5f;\n        float4 _165 = p;\n        float _168 = p.w;\n        float _179 = p.w;\n        float2 _180 = (floor(((_165.xy / _168.xx) * _164) + 0.5f.xx) / _164) * _179;\n        p.x = _180.x;\n        p.y = _180.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _192;\n    if (_107_fa_retro.z > 0.5f)\n    {\n        _192 = uv * p.w;\n    }\n    else\n    {\n        _192 = uv;\n    }\n    return _192;\n}\n\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _673;\n    if (has_prev)\n    {\n        _673 = _669_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _673 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _688 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _908 = _688.world_pos;\n    float2 _911 = _688.uv;\n    VertexData param_6 = _688;\n    vertex(param_6);\n    _908 = param_6.world_pos;\n    _911 = param_6.uv;\n    float4 _702 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _720 = mul(_702, fa_view_proj_eye());\n    float4 clip = _720;\n    float4 param_7 = _720;\n    float4 _726 = fa_retro_snap(param_7);\n    clip = _726;\n    float2 param_8 = _911;\n    float4 param_9 = _726;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_908, 1.0f), _107_fa_light_vp).z;\n    fa_pre_r0 = float3(_107_fa_light_vp[0].x, _107_fa_light_vp[1].x, _107_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_107_fa_light_vp[0].y, _107_fa_light_vp[1].y, _107_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_107_fa_light_vp[0].z, _107_fa_light_vp[1].z, _107_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_673)\n    {\n        fa_vtime.x = _669_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_702, _669_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _669_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(_442_fa_skin_info.w);\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = _871_fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = false;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_104",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_417",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_644",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_848",
            "hlsl_register_b_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_672",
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
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 1
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "hlsl_register_t_n": 6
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _94_fa_view_proj : packoffset(c0);\n    row_major float4x4 _94_fa_light_vp : packoffset(c4);\n    float4 _94_fa_uv_scale : packoffset(c8);\n    float4 _94_fa_time : packoffset(c9);\n    float4 _94_fa_lm_so : packoffset(c10);\n    float4 _94_fa_retro : packoffset(c11);\n    float4 _94_fa_weather : packoffset(c12);\n    float4 _94_fa_weather2 : packoffset(c13);\n    float4 _94_fa_wind_a : packoffset(c14);\n    float4 _94_fa_wind_b : packoffset(c15);\n    row_major float4x4 _94_fa_view_proj_r : packoffset(c16);\n    float4 _94_fa_stereo : packoffset(c20);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _429_fa_skin_info : packoffset(c0);\n    float4 _429_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _642_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _642_fa_vel_prev_vp : packoffset(c4);\n    float4 _642_fa_vel_on : packoffset(c8);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _816_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _395 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _395) & 65535u);\n    return float((weights[i >> 1] >> _395) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_429_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _441 = int(_429_fa_skin_layout.x);\n    if (_441 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _458 = asfloat(weights[i]);\n            int _471 = base + ((int(joints[i]) + ((_458 < 0.0f) ? 256 : 0)) * 3);\n            float _474 = abs(_458);\n            int param = _471;\n            r0 += (fa_pal_texel(param) * _474);\n            int param_1 = _471 + 1;\n            r1 += (fa_pal_texel(param_1) * _474);\n            int param_2 = _471 + 2;\n            r2 += (fa_pal_texel(param_2) * _474);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _441)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _526 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_526 == 0.0f)\n            {\n                break;\n            }\n            int _537 = base + (param_6 * 3);\n            total += _526;\n            int param_7 = _537;\n            r0 += (fa_pal_texel(param_7) * _526);\n            int param_8 = _537 + 1;\n            r1 += (fa_pal_texel(param_8) * _526);\n            int param_9 = _537 + 2;\n            r2 += (fa_pal_texel(param_9) * _526);\n        }\n        if ((_441 < 8) && (total > 0.0f))\n        {\n            float4 _575 = total.xxxx;\n            r0 /= _575;\n            r1 /= _575;\n            r2 /= _575;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _94_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _296 = cross(model[1].xyz, model[2].xyz);\n    float _299 = (dot(model[0].xyz, _296) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _871 = { mul(float4(position, 1.0f), model).xyz, (((_296 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _299, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _299), texcoord0 * _94_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _871;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _204 = _94_fa_stereo.x > 0.5f;\n    int _205;\n    if (_204)\n    {\n        _205 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _205 = gl_InstanceIndex;\n    }\n    bool _217 = asfloat(fa_vs_points.Load4(_205 * 32 + 0)).w < 0.5f;\n    bool _241;\n    if (!_217)\n    {\n        int _229;\n        if (_204)\n        {\n            _229 = gl_InstanceIndex >> 1;\n        }\n        else\n        {\n            _229 = gl_InstanceIndex;\n        }\n        _241 = asfloat(fa_vs_extra.Load(_229 * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _241 = _217;\n    }\n    if (_241)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_205 * 32 + 0)).xyz;\n    int _258;\n    if (_204)\n    {\n        _258 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _258 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_258 * 32 + 16));\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _101 = _94_fa_stereo.x > 0.5f;\n    bool _111;\n    if (_101)\n    {\n        _111 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _111 = _101;\n    }\n    float4x4 _113;\n    if (_111)\n    {\n        _113 = _94_fa_view_proj_r;\n    }\n    else\n    {\n        _113 = _94_fa_view_proj;\n    }\n    return _113;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _129 = _94_fa_retro.x > 0.0f;\n    bool _137;\n    if (_129)\n    {\n        _137 = p.w > 0.0f;\n    }\n    else\n    {\n        _137 = _129;\n    }\n    if (_137)\n    {\n        float2 _150 = float2(_94_fa_retro.x * _94_fa_retro.y, _94_fa_retro.x) * 0.5f;\n        float4 _151 = p;\n        float _154 = p.w;\n        float _165 = p.w;\n        float2 _166 = (floor(((_151.xy / _154.xx) * _150) + 0.5f.xx) / _150) * _165;\n        p.x = _166.x;\n        p.y = _166.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _178;\n    if (_94_fa_retro.z > 0.5f)\n    {\n        _178 = uv * p.w;\n    }\n    else\n    {\n        _178 = uv;\n    }\n    return _178;\n}\n\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _646;\n    if (has_prev)\n    {\n        _646 = _642_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _646 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _661 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _872 = _661.world_pos;\n    float2 _875 = _661.uv;\n    VertexData param_6 = _661;\n    vertex(param_6);\n    _872 = param_6.world_pos;\n    _875 = param_6.uv;\n    float4 _675 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _693 = mul(_675, fa_view_proj_eye());\n    float4 clip = _693;\n    float4 param_7 = _693;\n    float4 _699 = fa_retro_snap(param_7);\n    clip = _699;\n    float2 param_8 = _875;\n    float4 param_9 = _699;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_872, 1.0f), _94_fa_light_vp).z;\n    fa_pre_r0 = float3(_94_fa_light_vp[0].x, _94_fa_light_vp[1].x, _94_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_94_fa_light_vp[0].y, _94_fa_light_vp[1].y, _94_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_94_fa_light_vp[0].z, _94_fa_light_vp[1].z, _94_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_646)\n    {\n        fa_vtime.x = _642_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_675, _642_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _642_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(_429_fa_skin_info.w);\n    float4x4 _830 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_830, _816_fa_base_model);\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = false;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_404",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_617",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_793",
            "hlsl_register_b_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_672",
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
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 1
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "hlsl_register_t_n": 6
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _123_fa_view_proj : packoffset(c0);\n    row_major float4x4 _123_fa_light_vp : packoffset(c4);\n    float4 _123_fa_uv_scale : packoffset(c8);\n    float4 _123_fa_time : packoffset(c9);\n    float4 _123_fa_lm_so : packoffset(c10);\n    float4 _123_fa_retro : packoffset(c11);\n    float4 _123_fa_weather : packoffset(c12);\n    float4 _123_fa_weather2 : packoffset(c13);\n    float4 _123_fa_wind_a : packoffset(c14);\n    float4 _123_fa_wind_b : packoffset(c15);\n    row_major float4x4 _123_fa_view_proj_r : packoffset(c16);\n    float4 _123_fa_stereo : packoffset(c20);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _458_fa_skin_info : packoffset(c0);\n    float4 _458_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _928_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _928_fa_vel_prev_vp : packoffset(c4);\n    float4 _928_fa_vel_on : packoffset(c8);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _1125_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _690;\n    if (h <= (-3))\n    {\n        _690 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _690 = h;\n    }\n    return _690;\n}\n\nint fa_morph_header()\n{\n    int param = int(_458_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _710 = fa_morph_header();\n    if (_710 < 0)\n    {\n        return;\n    }\n    int param = _710;\n    float4 _719 = fa_pal_texel(param);\n    int _725 = min(int(_719.x), 64);\n    int _729 = int(_719.y);\n    int _734 = max(int(_719.z), 1);\n    int _738 = int(_719.w);\n    int _741 = _738 & 1;\n    int _742 = 1 + _741;\n    int _746 = _742 + ((_738 >> 1) & 1);\n    if (gl_VertexIndex >= _729)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _785;\n    for (int i = 0; i < _725; i++)\n    {\n        int param_1 = (_710 + 1) + (i >> 1);\n        float4 _780 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _785 = _780.xy;\n        }\n        else\n        {\n            _785 = _780.zw;\n        }\n        int _803 = ((int(_785.x) * _729) + gl_VertexIndex) * _746;\n        int param_2 = _803;\n        int param_3 = _734;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _785.y);\n        if (shading)\n        {\n            if (_741 != 0)\n            {\n                int param_4 = _803 + 1;\n                int param_5 = _734;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _785.y);\n            }\n            if ((_738 & 2) != 0)\n            {\n                int param_6 = _803 + _742;\n                int param_7 = _734;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _785.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _862 = tangent;\n    float3 _864 = _862.xyz + dt;\n    tangent.x = _864.x;\n    tangent.y = _864.y;\n    tangent.z = _864.z;\n    bool _878;\n    if (shading)\n    {\n        _878 = int(_458_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _878 = shading;\n    }\n    if (_878)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_738 & 2) != 0)\n        {\n            float4 _894 = tangent;\n            float4 _896 = tangent;\n            float4 _901 = tangent;\n            float3 _903 = _901.xyz * rsqrt(max(dot(_894.xyz, _896.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _903.x;\n            tangent.y = _903.y;\n            tangent.z = _903.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _424 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _424) & 65535u);\n    return float((weights[i >> 1] >> _424) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_458_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _470 = int(_458_fa_skin_layout.x);\n    if (_470 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _487 = asfloat(weights[i]);\n            int _500 = base + ((int(joints[i]) + ((_487 < 0.0f) ? 256 : 0)) * 3);\n            float _503 = abs(_487);\n            int param = _500;\n            r0 += (fa_pal_texel(param) * _503);\n            int param_1 = _500 + 1;\n            r1 += (fa_pal_texel(param_1) * _503);\n            int param_2 = _500 + 2;\n            r2 += (fa_pal_texel(param_2) * _503);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _470)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _555 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_555 == 0.0f)\n            {\n                break;\n            }\n            int _566 = base + (param_6 * 3);\n            total += _555;\n            int param_7 = _566;\n            r0 += (fa_pal_texel(param_7) * _555);\n            int param_8 = _566 + 1;\n            r1 += (fa_pal_texel(param_8) * _555);\n            int param_9 = _566 + 2;\n            r2 += (fa_pal_texel(param_9) * _555);\n        }\n        if ((_470 < 8) && (total > 0.0f))\n        {\n            float4 _604 = total.xxxx;\n            r0 /= _604;\n            r1 /= _604;\n            r2 /= _604;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _123_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _325 = cross(model[1].xyz, model[2].xyz);\n    float _328 = (dot(model[0].xyz, _325) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1175 = { mul(float4(position, 1.0f), model).xyz, (((_325 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _328, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _328), texcoord0 * _123_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1175;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _233 = _123_fa_stereo.x > 0.5f;\n    int _234;\n    if (_233)\n    {\n        _234 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _234 = gl_InstanceIndex;\n    }\n    bool _246 = asfloat(fa_vs_points.Load4(_234 * 32 + 0)).w < 0.5f;\n    bool _270;\n    if (!_246)\n    {\n        int _258;\n        if (_233)\n        {\n            _258 = gl_InstanceIndex >> 1;\n        }\n        else\n        {\n            _258 = gl_InstanceIndex;\n        }\n        _270 = asfloat(fa_vs_extra.Load(_258 * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _270 = _246;\n    }\n    if (_270)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_234 * 32 + 0)).xyz;\n    int _287;\n    if (_233)\n    {\n        _287 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _287 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_287 * 32 + 16));\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _130 = _123_fa_stereo.x > 0.5f;\n    bool _140;\n    if (_130)\n    {\n        _140 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _140 = _130;\n    }\n    float4x4 _142;\n    if (_140)\n    {\n        _142 = _123_fa_view_proj_r;\n    }\n    else\n    {\n        _142 = _123_fa_view_proj;\n    }\n    return _142;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _158 = _123_fa_retro.x > 0.0f;\n    bool _166;\n    if (_158)\n    {\n        _166 = p.w > 0.0f;\n    }\n    else\n    {\n        _166 = _158;\n    }\n    if (_166)\n    {\n        float2 _179 = float2(_123_fa_retro.x * _123_fa_retro.y, _123_fa_retro.x) * 0.5f;\n        float4 _180 = p;\n        float _183 = p.w;\n        float _194 = p.w;\n        float2 _195 = (floor(((_180.xy / _183.xx) * _179) + 0.5f.xx) / _179) * _194;\n        p.x = _195.x;\n        p.y = _195.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _207;\n    if (_123_fa_retro.z > 0.5f)\n    {\n        _207 = uv * p.w;\n    }\n    else\n    {\n        _207 = uv;\n    }\n    return _207;\n}\n\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _932;\n    if (has_prev)\n    {\n        _932 = _928_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _932 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _947 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1176 = _947.world_pos;\n    float2 _1179 = _947.uv;\n    VertexData param_6 = _947;\n    vertex(param_6);\n    _1176 = param_6.world_pos;\n    _1179 = param_6.uv;\n    float4 _961 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _979 = mul(_961, fa_view_proj_eye());\n    float4 clip = _979;\n    float4 param_7 = _979;\n    float4 _985 = fa_retro_snap(param_7);\n    clip = _985;\n    float2 param_8 = _1179;\n    float4 param_9 = _985;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_1176, 1.0f), _123_fa_light_vp).z;\n    fa_pre_r0 = float3(_123_fa_light_vp[0].x, _123_fa_light_vp[1].x, _123_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_123_fa_light_vp[0].y, _123_fa_light_vp[1].y, _123_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_123_fa_light_vp[0].z, _123_fa_light_vp[1].z, _123_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_932)\n    {\n        fa_vtime.x = _928_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_961, _928_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _928_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _1100 = int(_458_fa_skin_info.w);\n    fa_anim_header = _1100;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = _1100;\n    float4x4 _1139 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1139, _1125_fa_base_model);\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = false;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_120",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_433",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_903",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_1102",
            "hlsl_register_b_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_672",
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
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 1
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "hlsl_register_t_n": 6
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "shadow": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _46_fa_view_proj : packoffset(c0);\n    row_major float4x4 _46_fa_light_vp : packoffset(c4);\n    float4 _46_fa_uv_scale : packoffset(c8);\n    float4 _46_fa_time : packoffset(c9);\n    float4 _46_fa_lm_so : packoffset(c10);\n    float4 _46_fa_retro : packoffset(c11);\n    float4 _46_fa_weather : packoffset(c12);\n    float4 _46_fa_weather2 : packoffset(c13);\n    float4 _46_fa_wind_a : packoffset(c14);\n    float4 _46_fa_wind_b : packoffset(c15);\n    row_major float4x4 _46_fa_view_proj_r : packoffset(c16);\n    float4 _46_fa_stereo : packoffset(c20);\n};\n\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _234_fa_base_model : packoffset(c0);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _154 = cross(model[1].xyz, model[2].xyz);\n    float _158 = (dot(model[0].xyz, _154) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _321 = { mul(float4(position, 1.0f), model).xyz, (((_154 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _158, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _158), texcoord0 * _46_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _321;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _55 = _46_fa_stereo.x > 0.5f;\n    int _57;\n    if (_55)\n    {\n        _57 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _57 = gl_InstanceIndex;\n    }\n    bool _75 = asfloat(fa_vs_points.Load4(_57 * 32 + 0)).w < 0.5f;\n    bool _99;\n    if (!_75)\n    {\n        int _87;\n        if (_55)\n        {\n            _87 = gl_InstanceIndex >> 1;\n        }\n        else\n        {\n            _87 = gl_InstanceIndex;\n        }\n        _99 = asfloat(fa_vs_extra.Load(_87 * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _99 = _75;\n    }\n    if (_99)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_57 * 32 + 0)).xyz;\n    int _116;\n    if (_55)\n    {\n        _116 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _116 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_116 * 32 + 16));\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = _234_fa_base_model;\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mul(float4(param_6.world_pos, 1.0f), _46_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "inst_name": "_234",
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
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 1
            }
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _82_fa_view_proj : packoffset(c0);\n    row_major float4x4 _82_fa_light_vp : packoffset(c4);\n    float4 _82_fa_uv_scale : packoffset(c8);\n    float4 _82_fa_time : packoffset(c9);\n    float4 _82_fa_lm_so : packoffset(c10);\n    float4 _82_fa_retro : packoffset(c11);\n    float4 _82_fa_weather : packoffset(c12);\n    float4 _82_fa_weather2 : packoffset(c13);\n    float4 _82_fa_wind_a : packoffset(c14);\n    float4 _82_fa_wind_b : packoffset(c15);\n    row_major float4x4 _82_fa_view_proj_r : packoffset(c16);\n    float4 _82_fa_stereo : packoffset(c20);\n};\n\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _326_fa_skin_info : packoffset(c0);\n    float4 _326_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _553_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _312;\n    if (h <= (-3))\n    {\n        _312 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _312 = h;\n    }\n    return _312;\n}\n\nint fa_morph_header()\n{\n    int param = int(_326_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _335 = fa_morph_header();\n    if (_335 < 0)\n    {\n        return;\n    }\n    int param = _335;\n    float4 _344 = fa_pal_texel(param);\n    int _350 = min(int(_344.x), 64);\n    int _354 = int(_344.y);\n    int _359 = max(int(_344.z), 1);\n    int _363 = int(_344.w);\n    int _366 = _363 & 1;\n    int _367 = 1 + _366;\n    int _371 = _367 + ((_363 >> 1) & 1);\n    if (gl_VertexIndex >= _354)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _410;\n    for (int i = 0; i < _350; i++)\n    {\n        int param_1 = (_335 + 1) + (i >> 1);\n        float4 _405 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _410 = _405.xy;\n        }\n        else\n        {\n            _410 = _405.zw;\n        }\n        int _428 = ((int(_410.x) * _354) + gl_VertexIndex) * _371;\n        int param_2 = _428;\n        int param_3 = _359;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _410.y);\n        if (shading)\n        {\n            if (_366 != 0)\n            {\n                int param_4 = _428 + 1;\n                int param_5 = _359;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _410.y);\n            }\n            if ((_363 & 2) != 0)\n            {\n                int param_6 = _428 + _367;\n                int param_7 = _359;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _410.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _487 = tangent;\n    float3 _489 = _487.xyz + dt;\n    tangent.x = _489.x;\n    tangent.y = _489.y;\n    tangent.z = _489.z;\n    bool _503;\n    if (shading)\n    {\n        _503 = int(_326_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _503 = shading;\n    }\n    if (_503)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_363 & 2) != 0)\n        {\n            float4 _519 = tangent;\n            float4 _521 = tangent;\n            float4 _526 = tangent;\n            float3 _528 = _526.xyz * rsqrt(max(dot(_519.xyz, _521.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _528.x;\n            tangent.y = _528.y;\n            tangent.z = _528.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _188 = cross(model[1].xyz, model[2].xyz);\n    float _192 = (dot(model[0].xyz, _188) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _656 = { mul(float4(position, 1.0f), model).xyz, (((_188 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _192, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _192), texcoord0 * _82_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _656;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _90 = _82_fa_stereo.x > 0.5f;\n    int _91;\n    if (_90)\n    {\n        _91 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _91 = gl_InstanceIndex;\n    }\n    bool _109 = asfloat(fa_vs_points.Load4(_91 * 32 + 0)).w < 0.5f;\n    bool _133;\n    if (!_109)\n    {\n        int _121;\n        if (_90)\n        {\n            _121 = gl_InstanceIndex >> 1;\n        }\n        else\n        {\n            _121 = gl_InstanceIndex;\n        }\n        _133 = asfloat(fa_vs_extra.Load(_121 * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _133 = _109;\n    }\n    if (_133)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_91 * 32 + 0)).xyz;\n    int _150;\n    if (_90)\n    {\n        _150 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _150 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_150 * 32 + 16));\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(_326_fa_skin_info.w);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param = p;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    float4x4 param_3 = _553_fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _82_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "inst_name": "_82",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_326",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_553",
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
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _67_fa_view_proj : packoffset(c0);\n    row_major float4x4 _67_fa_light_vp : packoffset(c4);\n    float4 _67_fa_uv_scale : packoffset(c8);\n    float4 _67_fa_time : packoffset(c9);\n    float4 _67_fa_lm_so : packoffset(c10);\n    float4 _67_fa_retro : packoffset(c11);\n    float4 _67_fa_weather : packoffset(c12);\n    float4 _67_fa_weather2 : packoffset(c13);\n    float4 _67_fa_wind_a : packoffset(c14);\n    float4 _67_fa_wind_b : packoffset(c15);\n    row_major float4x4 _67_fa_view_proj_r : packoffset(c16);\n    float4 _67_fa_stereo : packoffset(c20);\n};\n\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _312_fa_skin_info : packoffset(c0);\n    float4 _312_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _523_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _278 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _278) & 65535u);\n    return float((weights[i >> 1] >> _278) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_312_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _325 = int(_312_fa_skin_layout.x);\n    if (_325 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _342 = asfloat(weights[i]);\n            int _355 = base + ((int(joints[i]) + ((_342 < 0.0f) ? 256 : 0)) * 3);\n            float _358 = abs(_342);\n            int param = _355;\n            r0 += (fa_pal_texel(param) * _358);\n            int param_1 = _355 + 1;\n            r1 += (fa_pal_texel(param_1) * _358);\n            int param_2 = _355 + 2;\n            r2 += (fa_pal_texel(param_2) * _358);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _325)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _410 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_410 == 0.0f)\n            {\n                break;\n            }\n            int _421 = base + (param_6 * 3);\n            total += _410;\n            int param_7 = _421;\n            r0 += (fa_pal_texel(param_7) * _410);\n            int param_8 = _421 + 1;\n            r1 += (fa_pal_texel(param_8) * _410);\n            int param_9 = _421 + 2;\n            r2 += (fa_pal_texel(param_9) * _410);\n        }\n        if ((_325 < 8) && (total > 0.0f))\n        {\n            float4 _459 = total.xxxx;\n            r0 /= _459;\n            r1 /= _459;\n            r2 /= _459;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _173 = cross(model[1].xyz, model[2].xyz);\n    float _177 = (dot(model[0].xyz, _173) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _623 = { mul(float4(position, 1.0f), model).xyz, (((_173 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _177, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _177), texcoord0 * _67_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _623;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _75 = _67_fa_stereo.x > 0.5f;\n    int _76;\n    if (_75)\n    {\n        _76 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _76 = gl_InstanceIndex;\n    }\n    bool _94 = asfloat(fa_vs_points.Load4(_76 * 32 + 0)).w < 0.5f;\n    bool _118;\n    if (!_94)\n    {\n        int _106;\n        if (_75)\n        {\n            _106 = gl_InstanceIndex >> 1;\n        }\n        else\n        {\n            _106 = gl_InstanceIndex;\n        }\n        _118 = asfloat(fa_vs_extra.Load(_106 * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _118 = _94;\n    }\n    if (_118)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_76 * 32 + 0)).xyz;\n    int _135;\n    if (_75)\n    {\n        _135 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _135 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_135 * 32 + 16));\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(_312_fa_skin_info.w);\n    float4x4 _538 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    float4x4 param_3 = mul(_538, _523_fa_base_model);\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _67_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "inst_name": "_312",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_523",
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
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _98_fa_view_proj : packoffset(c0);\n    row_major float4x4 _98_fa_light_vp : packoffset(c4);\n    float4 _98_fa_uv_scale : packoffset(c8);\n    float4 _98_fa_time : packoffset(c9);\n    float4 _98_fa_lm_so : packoffset(c10);\n    float4 _98_fa_retro : packoffset(c11);\n    float4 _98_fa_weather : packoffset(c12);\n    float4 _98_fa_weather2 : packoffset(c13);\n    float4 _98_fa_wind_a : packoffset(c14);\n    float4 _98_fa_wind_b : packoffset(c15);\n    row_major float4x4 _98_fa_view_proj_r : packoffset(c16);\n    float4 _98_fa_stereo : packoffset(c20);\n};\n\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _342_fa_skin_info : packoffset(c0);\n    float4 _342_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _813_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _308 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _308) & 65535u);\n    return float((weights[i >> 1] >> _308) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_342_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _355 = int(_342_fa_skin_layout.x);\n    if (_355 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _372 = asfloat(weights[i]);\n            int _385 = base + ((int(joints[i]) + ((_372 < 0.0f) ? 256 : 0)) * 3);\n            float _388 = abs(_372);\n            int param = _385;\n            r0 += (fa_pal_texel(param) * _388);\n            int param_1 = _385 + 1;\n            r1 += (fa_pal_texel(param_1) * _388);\n            int param_2 = _385 + 2;\n            r2 += (fa_pal_texel(param_2) * _388);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _355)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _440 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_440 == 0.0f)\n            {\n                break;\n            }\n            int _451 = base + (param_6 * 3);\n            total += _440;\n            int param_7 = _451;\n            r0 += (fa_pal_texel(param_7) * _440);\n            int param_8 = _451 + 1;\n            r1 += (fa_pal_texel(param_8) * _440);\n            int param_9 = _451 + 2;\n            r2 += (fa_pal_texel(param_9) * _440);\n        }\n        if ((_355 < 8) && (total > 0.0f))\n        {\n            float4 _489 = total.xxxx;\n            r0 /= _489;\n            r1 /= _489;\n            r2 /= _489;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _575;\n    if (h <= (-3))\n    {\n        _575 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _575 = h;\n    }\n    return _575;\n}\n\nint fa_morph_header()\n{\n    int param = int(_342_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _595 = fa_morph_header();\n    if (_595 < 0)\n    {\n        return;\n    }\n    int param = _595;\n    float4 _604 = fa_pal_texel(param);\n    int _610 = min(int(_604.x), 64);\n    int _614 = int(_604.y);\n    int _619 = max(int(_604.z), 1);\n    int _623 = int(_604.w);\n    int _626 = _623 & 1;\n    int _627 = 1 + _626;\n    int _631 = _627 + ((_623 >> 1) & 1);\n    if (gl_VertexIndex >= _614)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _670;\n    for (int i = 0; i < _610; i++)\n    {\n        int param_1 = (_595 + 1) + (i >> 1);\n        float4 _665 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _670 = _665.xy;\n        }\n        else\n        {\n            _670 = _665.zw;\n        }\n        int _688 = ((int(_670.x) * _614) + gl_VertexIndex) * _631;\n        int param_2 = _688;\n        int param_3 = _619;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _670.y);\n        if (shading)\n        {\n            if (_626 != 0)\n            {\n                int param_4 = _688 + 1;\n                int param_5 = _619;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _670.y);\n            }\n            if ((_623 & 2) != 0)\n            {\n                int param_6 = _688 + _627;\n                int param_7 = _619;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _670.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _747 = tangent;\n    float3 _749 = _747.xyz + dt;\n    tangent.x = _749.x;\n    tangent.y = _749.y;\n    tangent.z = _749.z;\n    bool _763;\n    if (shading)\n    {\n        _763 = int(_342_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _763 = shading;\n    }\n    if (_763)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_623 & 2) != 0)\n        {\n            float4 _779 = tangent;\n            float4 _781 = tangent;\n            float4 _786 = tangent;\n            float3 _788 = _786.xyz * rsqrt(max(dot(_779.xyz, _781.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _788.x;\n            tangent.y = _788.y;\n            tangent.z = _788.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _203 = cross(model[1].xyz, model[2].xyz);\n    float _207 = (dot(model[0].xyz, _203) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _929 = { mul(float4(position, 1.0f), model).xyz, (((_203 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _207, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _207), texcoord0 * _98_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _929;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _105 = _98_fa_stereo.x > 0.5f;\n    int _106;\n    if (_105)\n    {\n        _106 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _106 = gl_InstanceIndex;\n    }\n    bool _124 = asfloat(fa_vs_points.Load4(_106 * 32 + 0)).w < 0.5f;\n    bool _148;\n    if (!_124)\n    {\n        int _136;\n        if (_105)\n        {\n            _136 = gl_InstanceIndex >> 1;\n        }\n        else\n        {\n            _136 = gl_InstanceIndex;\n        }\n        _148 = asfloat(fa_vs_extra.Load(_136 * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _148 = _124;\n    }\n    if (_148)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_106 * 32 + 0)).xyz;\n    int _165;\n    if (_105)\n    {\n        _165 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _165 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_165 * 32 + 16));\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _809 = int(_342_fa_skin_info.w);\n    fa_anim_header = _809;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = _809;\n    float4x4 _828 = fa_skin_matrix(param, param_1, param_2);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param_3 = p;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    float4x4 param_6 = mul(_828, _813_fa_base_model);\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mul(float4(param_12.world_pos, 1.0f), _98_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "inst_name": "_98",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_342",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_813",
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
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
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
