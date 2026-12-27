{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "deeac43456ac9813a25e83bad4156030f2536224c398b61dff35f80c798ddae5",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstatic const float _6545[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _879_fa_camera_pos : packoffset(c0);\n    float4 _879_fa_ambient : packoffset(c1);\n    float4 _879_fa_base_color : packoffset(c2);\n    float4 _879_fa_emissive : packoffset(c3);\n    float4 _879_fa_model_emissive : packoffset(c4);\n    float4 _879_fa_pbr : packoffset(c5);\n    float4 _879_fa_maps : packoffset(c6);\n    float4 _879_fa_fog : packoffset(c7);\n    float4 _879_fa_fog_b : packoffset(c8);\n    float4 _879_fa_fog_c : packoffset(c9);\n    float4 _879_fa_counts : packoffset(c10);\n    float4 _879_fa_env_sky : packoffset(c11);\n    float4 _879_fa_env_horizon : packoffset(c12);\n    float4 _879_fa_time : packoffset(c13);\n    float4 _879_fa_cl_vpx : packoffset(c14);\n    float4 _879_fa_cl_vpy : packoffset(c15);\n    float4 _879_fa_cl_vpw : packoffset(c16);\n    float4 _879_fa_cl_fwd : packoffset(c17);\n    float4 _879_fa_cl_grid : packoffset(c18);\n    float4 _879_fa_cl_info : packoffset(c19);\n    float4 _879_fa_layers_a : packoffset(c20);\n    float4 _879_fa_layers_b : packoffset(c21);\n    float4 _879_fa_layers_c : packoffset(c22);\n    float4 _879_fa_layers_d : packoffset(c23);\n    float4 _879_fa_ct_a : packoffset(c24);\n    float4 _879_fa_ct_b : packoffset(c25);\n    float4 _879_fa_ct_vpx : packoffset(c26);\n    float4 _879_fa_ct_vpy : packoffset(c27);\n    float4 _879_fa_ct_vpw : packoffset(c28);\n    float4 _879_fa_ct_fwd : packoffset(c29);\n    float4 _879_fa_tr_a : packoffset(c30);\n    float4 _879_fa_tr_b : packoffset(c31);\n    float4 _879_fa_probe_sh[9] : packoffset(c32);\n    float4 _879_fa_atlas : packoffset(c41);\n    float4 _879_fa_rpa_tile : packoffset(c42);\n    float4 _879_fa_rpa_pos : packoffset(c43);\n    float4 _879_fa_rpa_bx : packoffset(c44);\n    float4 _879_fa_rpa_by : packoffset(c45);\n    float4 _879_fa_rpa_bz : packoffset(c46);\n    float4 _879_fa_rpb_tile : packoffset(c47);\n    float4 _879_fa_rpb_pos : packoffset(c48);\n    float4 _879_fa_rpb_bx : packoffset(c49);\n    float4 _879_fa_rpb_by : packoffset(c50);\n    float4 _879_fa_rpb_bz : packoffset(c51);\n    float4 _879_fa_gi : packoffset(c52);\n    float4 _879_fa_gi_px : packoffset(c53);\n    float4 _879_fa_retro : packoffset(c54);\n    float4 _879_fa_retro_b : packoffset(c55);\n    float4 _879_fa_layers_e : packoffset(c56);\n    float4 _879_fa_layers_f : packoffset(c57);\n    float4 _879_fa_leaf_a : packoffset(c58);\n    float4 _879_fa_leaf_b : packoffset(c59);\n    float4 _879_fa_weather : packoffset(c60);\n    float4 _879_fa_weather2 : packoffset(c61);\n    float4 _879_fa_vt[5] : packoffset(c62);\n    float4 _879_fa_weather3 : packoffset(c67);\n    float4 _879_fa_weather4 : packoffset(c68);\n    float4 _879_fa_camera_pos_r : packoffset(c69);\n    float4 _879_fa_stereo_px : packoffset(c70);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2568_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2568_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2568_fa_shadow_info[4] : packoffset(c20);\n    float4 _2568_fa_shadow_split : packoffset(c24);\n    float4 _2568_fa_shadow_cfg : packoffset(c25);\n    float4 _2568_fa_shadow_bias : packoffset(c26);\n    float4 _2568_fa_shadow_eye : packoffset(c27);\n    float4 _2568_fa_shadow_fwd : packoffset(c28);\n    float4 _2568_fa_shadow_lcfg : packoffset(c29);\n    float4 _2568_fa_vsm_win[12] : packoffset(c30);\n    float4 _2568_fa_vsm_ax : packoffset(c42);\n    float4 _2568_fa_vsm_ay : packoffset(c43);\n    float4 _2568_fa_vsm_az : packoffset(c44);\n    float4 _2568_fa_vsm_sel : packoffset(c45);\n    float4 _2568_fa_vsm_atlas : packoffset(c46);\n};\n\nByteAddressBuffer points : register(t7);\nTexture2D<float4> fa_light_tex : register(t8);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t9);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t11);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t12);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t10);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _10207;\n    if (_879_fa_retro_b.z > 0.5f)\n    {\n        _10207 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10207 = uv;\n    }\n    return _10207;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1830 = _879_fa_cl_info.x < 0.0f;\n    bool _1837;\n    if (!_1830)\n    {\n        _1837 = _879_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1837 = _1830;\n    }\n    bool _1845;\n    if (!_1837)\n    {\n        _1845 = _879_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1845 = _1837;\n    }\n    bool _1852;\n    if (!_1845)\n    {\n        _1852 = _879_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1852 = _1845;\n    }\n    bool _1859;\n    if (!_1852)\n    {\n        _1859 = _879_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1859 = _1852;\n    }\n    if (_1859)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1869 = float4(world_pos, 1.0f);\n    float _1875 = dot(_879_fa_cl_vpw, _1869);\n    if (!(_1875 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1897 = float2(dot(_879_fa_cl_vpx, _1869), dot(_879_fa_cl_vpy, _1869)) / _1875.xx;\n    int _1901 = int(_879_fa_cl_grid.x);\n    int _1905 = int(_879_fa_cl_grid.y);\n    int param = (int(_879_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_879_fa_cl_fwd.xyz, world_pos) + _879_fa_cl_fwd.w, _879_fa_cl_grid.w) / _879_fa_cl_grid.w) * _879_fa_cl_grid.z)), 0, int(_879_fa_cl_info.y) - 1) * _1905) + clamp(int(floor(((_1897.y * 0.5f) + 0.5f) * _879_fa_cl_grid.y)), 0, _1905 - 1)) * _1901)) + clamp(int(floor(((_1897.x * 0.5f) + 0.5f) * _879_fa_cl_grid.x)), 0, _1901 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1981 = fa_cluster_texel(param);\n    return int2(int(_1981.x), int(_1981.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _8525 = dot(_879_fa_ct_fwd.xyz, world_pos) + _879_fa_ct_fwd.w;\n    float _8528 = fwidth(_8525);\n    bool _8531 = _879_fa_ct_b.y > 0.5f;\n    bool _8538;\n    if (!_8531)\n    {\n        _8538 = _879_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _8538 = _8531;\n    }\n    if (_8538)\n    {\n        fa_rt_slope = min(1.5f * _8528, 0.100000001490116119384765625f * _8525);\n    }\n    fa_cl_ndir = int(_879_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8553 = fa_cluster_lookup(param);\n    fa_cl_slot = _8553.x;\n    fa_cl_local = _8553.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _9785;\n    if (info.x < 0.0f)\n    {\n        _9785 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _9785 = info.x;\n    }\n    int _9796 = int(_9785);\n    int param = _9796 + (level >> 1);\n    float4 _9803 = fa_vt_texel(param);\n    float2 _9808;\n    if ((level & 1) == 0)\n    {\n        _9808 = _9803.xy;\n    }\n    else\n    {\n        _9808 = _9803.zw;\n    }\n    float2 _9826 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _9829 = frac(uv);\n    float2 _9843 = min(floor((_9829 * _9826) * 0.0078125f.xx), ceil(_9826 * 0.0078125f.xx) - 1.0f.xx);\n    int _9859 = (int(_9808.x) + (int(_9843.y) * int(_9808.y))) + int(_9843.x);\n    int param_1 = (_9796 + 8) + (_9859 >> 2);\n    float4 _9867 = fa_vt_texel(param_1);\n    int _9870 = _9859 & 3;\n    float _9874;\n    if (_9870 == 0)\n    {\n        _9874 = _9867.x;\n    }\n    else\n    {\n        float _9882;\n        if (_9870 == 1)\n        {\n            _9882 = _9867.y;\n        }\n        else\n        {\n            float _9890;\n            if (_9870 == 2)\n            {\n                _9890 = _9867.z;\n            }\n            else\n            {\n                _9890 = _9867.w;\n            }\n            _9882 = _9890;\n        }\n        _9874 = _9882;\n    }\n    float _9904 = max(_9874 - 1.0f, 0.0f);\n    float _9909 = floor(_9904 * 0.000244140625f);\n    float _9914 = _9904 - (_9909 * 4096.0f);\n    float _9918 = floor(_9914 * 0.015625f);\n    float2 _9934 = max(floor(info.yz * exp2(-_9909)), 1.0f.xx);\n    return float4((((float2(_9914 - (_9918 * 64.0f), _9918) * 136.0f) + 4.0f.xx) + clamp((_9829 * _9934) - (min(floor(_9843 * exp2(float(level) - _9909)), ceil(_9934 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _9934 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _9987 = dx * info.yz;\n    float2 _9992 = dy * info.yz;\n    float _9996 = dot(_9987, _9987);\n    float _10000 = dot(_9992, _9992);\n    float _10021 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _10030 = clamp((0.5f * log2(max(max(min(_9996, _10000), max(_9996, _10000) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _10021);\n    float _10033 = floor(_10030);\n    weight = _10030 - _10033;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_10033);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_10033 + 1.0f, _10021));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _10060 = dx * tap.zw;\n    float2 _10065 = dy * tap.zw;\n    float _10073 = max(length(_10060), length(_10065)) * side;\n    float _10077;\n    if (_10073 > 4.0f)\n    {\n        _10077 = 4.0f / _10073;\n    }\n    else\n    {\n        _10077 = 1.0f;\n    }\n    return float4(_10060 * _10077, _10065 * _10077);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _10119 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _10125 = min(_10119, 128.0f.xx - _10119);\n    float3 _10138 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _10146 = (min(_10125.x, _10125.y) < 2.0f).xxx;\n    return float4(float3(_10146.x ? 0.0f.xxx.x : _10138.x, _10146.y ? 0.0f.xxx.y : _10138.y, _10146.z ? 0.0f.xxx.z : _10138.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _10191 = fa_linear_to_srgb(param);\n        c = _10191;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _10199 = fa_srgb_to_linear(param_1);\n            c = _10199;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _685;\n    if (i.front_facing)\n    {\n        _685 = i.world_normal;\n    }\n    else\n    {\n        _685 = -i.world_normal;\n    }\n    float3 _709 = normalize(i.world_tangent.xyz - (_685 * dot(_685, i.world_tangent.xyz)));\n    float3 _736 = normalize(((_709 * m.x) + ((cross(_685, _709) * i.world_tangent.w) * m.y)) + (_685 * m.z));\n    float3 _739;\n    if (i.front_facing)\n    {\n        _739 = _736;\n    }\n    else\n    {\n        _739 = -_736;\n    }\n    return _739;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _10336 = ddx(i.uv);\n    float2 _10340 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_879_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _879_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _10336;\n        float2 param_3 = _10340;\n        float param_4 = _879_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _10336;\n        float2 param_9 = _10340;\n        float4 param_10 = param_5;\n        float param_11 = _879_fa_vt[0].w;\n        float4 _10380 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _10336;\n        float2 param_13 = _10340;\n        float4 param_14 = param_6;\n        float param_15 = _879_fa_vt[0].w;\n        float4 _10391 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _10380.xy, _10380.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _10391.xy, _10391.zw), param_7.xxxx);\n        if (_879_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _879_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _879_fa_env_horizon.w);\n    }\n    float param_19 = _879_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _10450 = fa_tex_fix(param_21, param_22);\n    float4 _14358 = base_t;\n    _14358.x = _10450.x;\n    _14358.y = _10450.y;\n    _14358.z = _10450.z;\n    base_t = _14358;\n    float4 _10464 = (_14358 * _879_fa_base_color) * i.vertex_color;\n    float3 _14018 = i.world_normal;\n    float2 _14041 = 0.0f.xx;\n    if (_879_fa_maps.z > 0.5f)\n    {\n        float2 _10484 = ddx(i.uv);\n        float2 _10488 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_879_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _879_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _10484;\n            float2 param_26 = _10488;\n            float param_27 = _879_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _10484;\n            float2 param_32 = _10488;\n            float4 param_33 = param_28;\n            float param_34 = _879_fa_vt[1].w;\n            float4 _10527 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _10484;\n            float2 param_36 = _10488;\n            float4 param_37 = param_29;\n            float param_38 = _879_fa_vt[1].w;\n            float4 _10538 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _10527.xy, _10527.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _10538.xy, _10538.zw), param_30.xxxx);\n            if (_879_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _879_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _879_fa_env_horizon.w);\n        }\n        float param_42 = _879_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _10597 = fa_tex_fix(param_44, param_45);\n        float3 m = (_10597 * 2.0f) - 1.0f.xxx;\n        bool _10604 = _879_fa_layers_f.w > 0.5f;\n        bool _10611;\n        if (_10604)\n        {\n            _10611 = _879_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _10611 = _10604;\n        }\n        if (_10611)\n        {\n            _14041 = m.xy;\n        }\n        else\n        {\n            float3 _10620 = m;\n            float2 _10622 = _10620.xy * _879_fa_maps.x;\n            float3 _14367 = _10620;\n            _14367.x = _10622.x;\n            _14367.y = _10622.y;\n            m = _14367;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _14367;\n            _14018 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _10636 = ddx(i.uv);\n    float2 _10640 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_879_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _879_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _10636;\n        float2 param_51 = _10640;\n        float param_52 = _879_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _10636;\n        float2 param_57 = _10640;\n        float4 param_58 = param_53;\n        float param_59 = _879_fa_vt[2].w;\n        float4 _10679 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _10636;\n        float2 param_61 = _10640;\n        float4 param_62 = param_54;\n        float param_63 = _879_fa_vt[2].w;\n        float4 _10690 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _10679.xy, _10679.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _10690.xy, _10690.zw), param_55.xxxx);\n        if (_879_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _879_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _879_fa_env_horizon.w);\n    }\n    float param_67 = _879_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _10748 = fa_tex_fix(param_69, param_70);\n    float4 _14371 = mrt;\n    _14371.x = _10748.x;\n    _14371.y = _10748.y;\n    _14371.z = _10748.z;\n    mrt = _14371;\n    float2 _10772 = ddx(i.uv);\n    float2 _10776 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_879_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _879_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _10772;\n        float2 param_74 = _10776;\n        float param_75 = _879_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _10772;\n        float2 param_80 = _10776;\n        float4 param_81 = param_76;\n        float param_82 = _879_fa_vt[3].w;\n        float4 _10815 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _10772;\n        float2 param_84 = _10776;\n        float4 param_85 = param_77;\n        float param_86 = _879_fa_vt[3].w;\n        float4 _10826 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _10815.xy, _10815.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _10826.xy, _10826.zw), param_78.xxxx);\n        if (_879_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _879_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _879_fa_env_horizon.w);\n    }\n    float param_90 = _879_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _10885 = fa_tex_fix(param_92, param_93);\n    float2 _10897 = ddx(i.uv);\n    float2 _10901 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_879_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _879_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _10897;\n        float2 param_97 = _10901;\n        float param_98 = _879_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _10897;\n        float2 param_103 = _10901;\n        float4 param_104 = param_99;\n        float param_105 = _879_fa_vt[4].w;\n        float4 _10940 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _10897;\n        float2 param_107 = _10901;\n        float4 param_108 = param_100;\n        float param_109 = _879_fa_vt[4].w;\n        float4 _10951 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _10940.xy, _10940.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _10951.xy, _10951.zw), param_101.xxxx);\n        if (_879_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _879_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _879_fa_env_horizon.w);\n    }\n    float param_113 = _879_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _11015 = fa_tex_fix(param_115, param_116);\n    float _14023 = _879_fa_layers_a.x;\n    float _14024 = _879_fa_layers_a.y;\n    float _14027 = _879_fa_layers_a.z;\n    float _14026 = _879_fa_layers_b.w;\n    float _14029 = _879_fa_layers_c.x;\n    if (_879_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_879_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _14023 *= _10885.y;\n            _14024 *= _10885.z;\n            _14026 *= occ_t.w;\n        }\n        if (_879_fa_layers_c.z > 1.5f)\n        {\n            _14027 *= mrt.x;\n            _14029 *= mrt.w;\n        }\n    }\n    Surface _14068 = { _10464.xyz, _10464.w, _14018, clamp(_879_fa_pbr.x * _10748.z, 0.0f, 1.0f), clamp(_879_fa_pbr.y * _10748.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_879_fa_maps.y * (_10885.x - 1.0f)), _879_fa_emissive.xyz + (_879_fa_model_emissive.xyz * _11015), _14023, _14024, _879_fa_layers_b.xyz, _14026, _14027, _879_fa_layers_a.w, _14029, _879_fa_layers_c.y, _879_fa_layers_d.xyz, _879_fa_tr_a.x, _879_fa_tr_a.y, _879_fa_tr_b.xyz, _879_fa_tr_a.z, _879_fa_layers_e.x, _879_fa_layers_e.y, _879_fa_layers_e.z, _879_fa_layers_f.xyz, _879_fa_layers_e.w, _14041 };\n    return _14068;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * asfloat(points.Load(28)));\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2061 = rect.zw - rect.xy;\n    float2 _2065 = _2061 * atlas;\n    float2 _2069 = ddx * _2065;\n    float2 _2073 = ddy * _2065;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2061), clamp(0.5f * log2(max(max(dot(_2069, _2069), dot(_2073, _2073)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2106 = _879_fa_counts.y < 0.5f;\n    bool _2113;\n    if (!_2106)\n    {\n        _2113 = _879_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2113 = _2106;\n    }\n    if (_2113)\n    {\n        return;\n    }\n    float3 _2119 = ddx(world_pos);\n    float3 _2122 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2126 = fa_cluster_texel(param);\n    int _2130 = int(_2126.w);\n    if (_2130 < 1)\n    {\n        return;\n    }\n    int _2140 = int(_879_fa_counts.y + 0.5f);\n    int param_1 = _2140;\n    float4 _2144 = fa_light_texel(param_1);\n    float2 _2147 = _2144.yz;\n    int _2151 = int(_2144.w);\n    int param_2 = _2140 + 1;\n    float4 _2156 = fa_light_texel(param_2);\n    float _2157 = _2156.x;\n    int _2163 = int(_879_fa_counts.w + 0.5f) - 1;\n    int _2167 = int(_2126.z);\n    float3 _2432;\n    for (int k = 0; k < _2130; k++)\n    {\n        int _2180 = _2167 + k;\n        int param_3 = _2151 + (_2180 >> 2);\n        int _2197 = (_2140 + 2) + (int(fa_light_texel(param_3)[_2180 & 3]) * 7);\n        int param_4 = _2197 + 6;\n        float4 _2202 = fa_light_texel(param_4);\n        if (((int(_2202.w + 0.5f) >> _2163) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2197;\n        float4 _2217 = fa_light_texel(param_5);\n        int param_6 = _2197 + 1;\n        float4 _2222 = fa_light_texel(param_6);\n        int param_7 = _2197 + 2;\n        float4 _2227 = fa_light_texel(param_7);\n        float3 _2230 = _2217.xyz;\n        float _2235 = dot(_2230, world_pos) + _2217.w;\n        float3 _2237 = _2222.xyz;\n        float _2242 = dot(_2237, world_pos) + _2222.w;\n        float3 _2244 = _2227.xyz;\n        float _2249 = dot(_2244, world_pos) + _2227.w;\n        bool _2254 = abs(_2235) > 0.5f;\n        bool _2262;\n        if (!_2254)\n        {\n            _2262 = abs(_2242) > 0.5f;\n        }\n        else\n        {\n            _2262 = _2254;\n        }\n        bool _2270;\n        if (!_2262)\n        {\n            _2270 = abs(_2249) > 0.5f;\n        }\n        else\n        {\n            _2270 = _2262;\n        }\n        if (_2270)\n        {\n            continue;\n        }\n        float _2285 = clamp(dot(geo_normal, normalize(_2244)) * _2202.z, 0.0f, 1.0f);\n        if (_2285 <= 0.0f)\n        {\n            continue;\n        }\n        float _2305 = (clamp((0.5f - abs(_2249)) * 10.0f, 0.0f, 1.0f) * _2285) * _2202.x;\n        float2 _2313 = float2(_2235 + 0.5f, 0.5f - _2242);\n        float2 _2323 = float2(dot(_2230, _2119), dot(_2237, _2119));\n        float2 _2333 = float2(dot(_2230, _2122), dot(_2237, _2122));\n        int param_8 = _2197 + 5;\n        float4 _2338 = fa_light_texel(param_8);\n        int param_9 = _2197 + 3;\n        float4 _2343 = fa_light_texel(param_9);\n        int param_10 = _2197 + 4;\n        float4 _2348 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2338.xyz;\n        bool _2358 = _2343.z > _2343.x;\n        if (_2358)\n        {\n            float4 param_11 = _2343;\n            float2 param_12 = _2313;\n            float2 param_13 = _2147;\n            float2 param_14 = _2323;\n            float2 param_15 = _2333;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2157 > 0.5f) && (_2157 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2384 = fa_dc_to_linear(param_16);\n                float4 _14119 = tx;\n                _14119.x = _2384.x;\n                _14119.y = _2384.y;\n                _14119.z = _2384.z;\n                tx = _14119;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2305 * tex_a) * _2338.w, 0.0f, 1.0f).xxx);\n        if (_2348.z > _2348.x)\n        {\n            float4 param_17 = _2348;\n            float2 param_18 = _2313;\n            float2 param_19 = _2147;\n            float2 param_20 = _2323;\n            float2 param_21 = _2333;\n            float4 _2428 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2157 > 1.5f)\n            {\n                float3 param_22 = _2428.xyz;\n                float3 _2438 = fa_dc_to_srgb(param_22);\n                _2432 = _2438;\n            }\n            else\n            {\n                _2432 = _2428.xyz;\n            }\n            float3 _2447 = (_2432 * 2.0f) - 1.0f.xxx;\n            float2 _2452 = _2447.xy * _2202.y;\n            float3 _2474 = (normalize(_2230) * _2452.x) + (normalize(_2237) * _2452.y);\n            float3 _2477 = normalize(normal);\n            normal = normalize(lerp(_2477, normalize((_2477 * max(_2447.z, 0.0500000007450580596923828125f)) + (_2474 - (_2477 * dot(_2477, _2474)))), clamp(_2305 * (_2358 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _11344 = ix < org.x;\n    bool _11353;\n    if (!_11344)\n    {\n        _11353 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _11353 = _11344;\n    }\n    bool _11361;\n    if (!_11353)\n    {\n        _11361 = iz < org.y;\n    }\n    else\n    {\n        _11361 = _11353;\n    }\n    bool _11370;\n    if (!_11361)\n    {\n        _11370 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11370 = _11361;\n    }\n    if (_11370)\n    {\n        return 0.0f;\n    }\n    int _11380 = ((ix & 31) * 32) + (iz & 31);\n    int _11385 = base + (_11380 >> 2);\n    float4 _11396 = fa_light_tex.Load(int3(int2(_11385 & 1023, _11385 >> 10), 0));\n    int _11399 = _11380 & 3;\n    float _11403;\n    if (_11399 == 0)\n    {\n        _11403 = _11396.x;\n    }\n    else\n    {\n        float _11411;\n        if (_11399 == 1)\n        {\n            _11411 = _11396.y;\n        }\n        else\n        {\n            float _11419;\n            if (_11399 == 2)\n            {\n                _11419 = _11396.z;\n            }\n            else\n            {\n                _11419 = _11396.w;\n            }\n            _11411 = _11419;\n        }\n        _11403 = _11411;\n    }\n    return float(y < (_11403 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_879_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _11449 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _11454 = _11449.xz - 0.5f.xx;\n    float2 _11457 = floor(_11454);\n    float2 _11461 = _11454 - _11457;\n    int _11465 = int(_11457.x);\n    int _11469 = int(_11457.y);\n    int _11473 = int(_879_fa_weather3.x);\n    int2 _11481 = int2(int(_879_fa_weather3.y), int(_879_fa_weather3.z));\n    int param = _11465;\n    int param_1 = _11469;\n    float _11489 = _11449.y;\n    float param_2 = _11489;\n    int param_3 = _11473;\n    int2 param_4 = _11481;\n    int _11497 = _11465 + 1;\n    int param_5 = _11497;\n    int param_6 = _11469;\n    float param_7 = _11489;\n    int param_8 = _11473;\n    int2 param_9 = _11481;\n    int _11511 = _11469 + 1;\n    int param_10 = _11465;\n    int param_11 = _11511;\n    float param_12 = _11489;\n    int param_13 = _11473;\n    int2 param_14 = _11481;\n    int param_15 = _11497;\n    int param_16 = _11511;\n    float param_17 = _11489;\n    int param_18 = _11473;\n    int2 param_19 = _11481;\n    float _11541 = _11461.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _11541), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _11541), _11461.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _879_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _11131 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _11141 = _11131 + dot(_11131, _11131.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_11141.x + _11141.y) * _11141.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _11155 = floor(p);\n    float2 _11158 = frac(p);\n    float2 _11166 = (_11158 * _11158) * (3.0f.xx - (_11158 * 2.0f));\n    float2 _11171 = mod(_11155, period.xx);\n    float2 _11178 = mod(_11155 + 1.0f.xx, period.xx);\n    float2 param = _11171;\n    float2 param_1 = float2(_11178.x, _11171.y);\n    float _11190 = _11166.x;\n    float2 param_2 = float2(_11171.x, _11178.y);\n    float2 param_3 = _11178;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _11190), lerp(fa_hash21(param_2), fa_hash21(param_3), _11190), _11166.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _11233 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_11233 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _11241 = xz * 3.0f;\n    float2 _11247 = mod(floor(_11241), 3840.0f.xx);\n    float2 param = _11247 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _11265 = frac(_11241) - 0.5f.xx;\n    float2 param_1 = _11247 + 3.0f.xx;\n    float2 param_2 = _11247 + 29.0f.xx;\n    float2 _11283 = _11265 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _11247 + 17.0f.xx;\n    float _11295 = frac((_879_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _11298 = length(_11283);\n    float _11303 = _11298 - (_11295 * 0.3499999940395355224609375f);\n    return (_11283 / max(_11298, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_11303 * 70.0f) * (((1.0f - _11295) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_11303)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_11265.x), abs(_11265.y))))) * _11233);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _11557 = clamp(_879_fa_weather.x, 0.0f, 1.0f);\n    float wet = _11557;\n    float _11561 = clamp(_879_fa_weather.y, 0.0f, 1.0f);\n    float snow = _11561;\n    float _11565 = clamp(_879_fa_weather.w, 0.0f, 1.0f);\n    float pud = _11565;\n    if (((_11557 <= 0.0f) && (_11561 <= 0.0f)) && (_11565 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _11583 = 1.0f - fa_shelter(param);\n    float _11585 = wet;\n    float _11586 = _11585 * _11583;\n    wet = _11586;\n    float _11588 = snow;\n    float _11589 = _11588 * _11583;\n    snow = _11589;\n    float _11591 = pud;\n    float _11592 = _11591 * _11583;\n    pud = _11592;\n    if (((_11586 <= 0.0f) && (_11589 <= 0.0f)) && (_11592 <= 0.0f))\n    {\n        return;\n    }\n    float3 _11607 = s.normal;\n    float _11611 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_11607).y);\n    float _11614 = s.metallic;\n    float _11616 = 1.0f - clamp(_11614, 0.0f, 1.0f);\n    float _11620 = 1.0f - _11611;\n    float _11621 = wet * _11620;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _11621) * _11616));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _11621);\n    float _11644 = (0.300000011920928955078125f * _11621) * _11616;\n    if (_11644 > s.clearcoat)\n    {\n        s.clearcoat = _11644;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _11657;\n    if (pud > 0.0f)\n    {\n        _11657 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _11657 = 0.0f;\n    }\n    if (_11657 > 0.0f)\n    {\n        float2 _11675 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _11675 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_11675 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _11708 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _11657) * _11620;\n        if (_11708 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _11708.xxx);\n            float _11723 = clamp(_879_fa_weather2.x, 0.0f, 1.0f);\n            if (_11723 > 0.0f)\n            {\n                float2 param_5 = _11675;\n                float param_6 = _11723;\n                float param_7 = fa_footprint;\n                float2 _11735 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_11735.x, 0.0f, _11735.y) * _11708);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _11708));\n            s.metallic *= (1.0f - _11708);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _11708);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _11708);\n            s.clearcoat = max(s.clearcoat, _11708);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_879_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_11611 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _11620;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _11611);\n    s.clearcoat *= _11620;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6470 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6478 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6481 = int(_6470);\n    int _6484 = int(_6478);\n    float _6494 = _6478 - float(_6484);\n    int _6549 = (_6481 * 9) + _6484;\n    int _6569 = ((_6481 + 1) * 9) + _6484;\n    return lerp(lerp(_6545[_6549], _6545[_6549 + 1], _6494), lerp(_6545[_6569], _6545[_6569 + 1], _6494), _6470 - float(_6481));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _13927 = false;\n    float _13928 = 1.0f;\n    float _13929 = 1.0f;\n    float _13930 = 1.0f;\n    float _13931 = 0.0f;\n    float _13932 = 0.0f;\n    float _13933 = 0.0f;\n    float _13934 = 0.0f;\n    float _13936 = 1.0f;\n    bool _13937 = false;\n    float3 _13938 = 0.0f.xxx;\n    float _13939 = 1.0f;\n    float _13940 = 1.0f;\n    float _13941 = 1.0f;\n    float _13942 = 0.0f;\n    float _13943 = 0.0f;\n    float3 _13944 = float3(1.0f, 0.0f, 0.0f);\n    float3 _13945 = float3(0.0f, 0.0f, 1.0f);\n    float _13946 = 1.0f;\n    float _13947 = 1.0f;\n    bool _13948 = false;\n    float _13949 = 0.0f;\n    float3 _13950 = float3(1.0f, 0.0f, 0.0f);\n    float _13951 = 0.0f;\n    float _13952 = 0.0f;\n    float3 _13953 = 1.0f.xxx;\n    float _13954 = 0.0f;\n    float _6628 = clamp(s.specular, 0.0f, 1.0f);\n    float _6632 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6637 = (_6628 != 1.0f) || (_6632 != 1.5f);\n    bool _6645;\n    if (!_6637)\n    {\n        _6645 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6645 = _6637;\n    }\n    if (_6645)\n    {\n        float _6653 = (_6632 - 1.0f) / (_6632 + 1.0f);\n        f0 = lerp(min((_6653 * _6653).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6628, s.albedo, metallic.xxx);\n        _13928 = lerp(_6628, 1.0f, metallic);\n        _13927 = true;\n    }\n    float _6680 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6680 > 0.0f)\n    {\n        float _6688 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _13931 = _6680;\n        _13932 = _6688;\n        float _6695 = _6688 * _6688;\n        _13933 = _6695;\n        _13934 = _6695 * _6695;\n        float _6707 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _13936 = _6707;\n        _13929 = 1.0f - (_6680 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6707, 0.0f, 1.0f), 5.0f))));\n        _13927 = true;\n    }\n    float3 _6726 = max(s.sheen_color, 0.0f.xxx);\n    float _6735 = max(_6726.x, max(_6726.y, _6726.z));\n    if (_6735 > 0.0f)\n    {\n        float _6743 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _13937 = true;\n        _13938 = _6726;\n        _13939 = _6743;\n        _13940 = _6743 * _6743;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6743;\n        float _6760 = fa_sheen_albedo(param, param_1);\n        _13942 = _6760;\n        _13941 = 1.0f - min(_6735 * _6760, 1.0f);\n        _13927 = true;\n    }\n    _13930 = _13929 * _13941;\n    float _6779 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6779 != 0.0f)\n    {\n        float3 _6794 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6794;\n        if (dot(_6794, _6794) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6806 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6806.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6806.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6806.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6810 = t;\n        float3 _6811 = normalize(_6810);\n        t = _6811;\n        float3 _6836 = normalize((_6811 * cos(s.anisotropy_rotation)) + ((cross(n, _6811) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _13944 = _6836;\n        _13945 = cross(n, _6836);\n        float _6846 = roughness * roughness;\n        float _6852 = lerp(_6846, 1.0f, _6779 * _6779);\n        bool _6854 = _6779 > 0.0f;\n        _13946 = _6854 ? _6852 : _6846;\n        _13947 = _6854 ? _6846 : _6852;\n        _13943 = _6779;\n        _13927 = true;\n    }\n    float _6871 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6871 > 0.0f)\n    {\n        float3 _6886 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6886;\n        if (dot(_6886, _6886) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6897 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6897.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6897.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6897.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6901 = t_1;\n        float3 _6902 = normalize(_6901);\n        t_1 = _6902;\n        float3 _6911 = cross(n, _6902) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _13950 = normalize((t_1 * s.hair_flow.x) + (_6911 * s.hair_flow.y));\n        }\n        else\n        {\n            _13950 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6911 * sin(s.anisotropy_rotation)));\n        }\n        _13948 = true;\n        _13949 = _6871;\n        _13951 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _13952 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _13953 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _13954 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6871;\n        _13927 = true;\n    }\n    FaLayers _13983 = { _13927, _13928, _13929, _13930, _13931, _13932, _13933, _13934, i.world_normal, _13936, _13937, _13938, _13939, _13940, _13941, _13942, _13943, _13944, _13945, _13946, _13947, _13948, _13949, _13950, _13951, _13952, _13953, _13954 };\n    return _13983;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5689_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5689_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_879_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5630 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5630;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_879_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6282 = (1.0f - _879_fa_rpa_tile.w) - _879_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6287 = _879_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6282 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6287)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _879_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6282;\n            }\n        }\n        else\n        {\n            amb = _879_fa_ambient.xyz * _6282;\n        }\n    }\n    bool _6337 = _879_fa_rpa_tile.w > 0.0f;\n    if (_6337)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _879_fa_rpa_tile.xy;\n            float param_4 = _879_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _879_fa_rpa_tile.w);\n        }\n    }\n    bool _6368 = _879_fa_rpb_tile.w > 0.0f;\n    if (_6368)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _879_fa_rpb_tile.xy;\n            float param_7 = _879_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _879_fa_rpb_tile.w);\n        }\n    }\n    if ((_6287 || _6337) || _6368)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5650 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5653 = _5650.x;\n    float _5655 = _5650.z;\n    float2 e = float2(_5653, _5655);\n    if (_5650.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5655)) * ((_5653 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5653)) * ((_5655 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _11823 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _11828 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _11833 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _11838 = fa_light_texel(param_3);\n    bool _11841 = _11838.z < 0.5f;\n    bool _11849;\n    if (!_11841)\n    {\n        _11849 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _11849 = _11841;\n    }\n    if (_11849)\n    {\n        return 0.0f.xxx;\n    }\n    float _11856 = max(_11823.w, 9.9999997473787516355514526367188e-05f);\n    float3 _11859 = _11828.xyz;\n    float3 _11863 = _11823.xyz;\n    float3 _11867 = (fa_world_pos - _11863) / _11856.xxx;\n    float3 _11876 = min(_11867 + 0.5f.xxx, (_11859 - 0.5f.xxx) - _11867);\n    float _11885 = min(_11876.x, min(_11876.y, _11876.z));\n    if (!(_11885 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _11900 = _11859 - 1.0f.xxx;\n    float3 _11901 = clamp(_11867, 0.0f.xxx, _11900);\n    float3 _11909 = min(floor(_11901), max(_11859 - 2.0f.xxx, 0.0f.xxx));\n    float3 _11913 = _11901 - _11909;\n    float3 _11924 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _11856));\n    int _11929 = int(_11833.y + 0.5f);\n    float _11934 = 0.3257350027561187744140625f * n.y;\n    float _11938 = 0.3257350027561187744140625f * n.z;\n    float _11942 = 0.3257350027561187744140625f * n.x;\n    float _11949 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _11956 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _11965 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _11972 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _11985 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _11992 = 8 + int(_11838.w);\n    float _12019;\n    float _12032;\n    float _12046;\n    for (int k = 0; k < _11992; k++)\n    {\n        float _12005 = float(k & 1);\n        float _12009 = float((k >> 1) & 1);\n        float _12013 = float((k >> 2) & 1);\n        if (_12005 > 0.5f)\n        {\n            _12019 = _11913.x;\n        }\n        else\n        {\n            _12019 = 1.0f - _11913.x;\n        }\n        if (_12009 > 0.5f)\n        {\n            _12032 = _11913.y;\n        }\n        else\n        {\n            _12032 = 1.0f - _11913.y;\n        }\n        if (_12013 > 0.5f)\n        {\n            _12046 = _11913.z;\n        }\n        else\n        {\n            _12046 = 1.0f - _11913.z;\n        }\n        float _12056 = (_12019 * _12032) * _12046;\n        if (!(_12056 > 0.0f))\n        {\n            continue;\n        }\n        float3 _12069 = min(_11909 + float3(_12005, _12009, _12013), _11900);\n        int _12089 = int(((_11833.x + _12069.x) + (_11828.x * (_12069.y + (_11828.y * _12069.z)))) + 0.5f);\n        float2 _12103 = float2(float(_12089 % _11929) * 10.0f, 1024.0f + (float(_12089 / _11929) * 11.0f));\n        float2 param_4 = _12103 + float2(9.5f, 10.5f);\n        float4 _12111 = fa_gi_fetch(param_4);\n        bool _12114 = _12111.y < 0.5f;\n        bool _12123;\n        if (!_12114)\n        {\n            _12123 = _12111.x > _11838.y;\n        }\n        else\n        {\n            _12123 = _12114;\n        }\n        if (_12123)\n        {\n            continue;\n        }\n        float3 _12135 = _11924 - (_11863 + (_12069 * _11856));\n        float _12138 = length(_12135);\n        float3 _12144 = _12135 / max(_12138, 9.9999997473787516355514526367188e-05f).xxx;\n        float _12154 = max(9.9999997473787516355514526367188e-05f, (dot(-_12144, n) + 1.0f) * 0.5f);\n        float w = _12056 * (_12154 * _12154);\n        float3 param_5 = _12144;\n        float2 param_6 = (_12103 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _12173 = fa_gi_fetch(param_6);\n        float _12180 = _12138 / max(_11833.z, 9.9999997473787516355514526367188e-05f);\n        float _12183 = _12173.x;\n        if (_12180 > _12183)\n        {\n            float _12196 = max(_12173.y - (_12183 * _12183), 0.0f);\n            float _12201 = _12180 - _12183;\n            float _12210 = _12196 / max(_12196 + (_12201 * _12201), 9.9999999600419720025001879548654e-13f);\n            w *= ((_12210 * _12210) * _12210);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _12103 + float2(0.5f, 10.5f);\n        float2 param_8 = _12103 + float2(1.5f, 10.5f);\n        float2 param_9 = _12103 + float2(2.5f, 10.5f);\n        float2 param_10 = _12103 + float2(3.5f, 10.5f);\n        float2 param_11 = _12103 + float2(4.5f, 10.5f);\n        float2 param_12 = _12103 + float2(5.5f, 10.5f);\n        float2 param_13 = _12103 + float2(6.5f, 10.5f);\n        float2 param_14 = _12103 + float2(7.5f, 10.5f);\n        float2 param_15 = _12103 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _11934)) + (fa_gi_fetch(param_9).xyz * _11938)) + (fa_gi_fetch(param_10).xyz * _11942)) + (fa_gi_fetch(param_11).xyz * _11949)) + (fa_gi_fetch(param_12).xyz * _11956)) + (fa_gi_fetch(param_13).xyz * _11965)) + (fa_gi_fetch(param_14).xyz * _11972)) + (fa_gi_fetch(param_15).xyz * _11985)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_11885 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _12334;\n    if (_879_fa_gi.z > 0.5f)\n    {\n        _12334 = _11838.x;\n    }\n    else\n    {\n        _12334 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_11833.w * _12334);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _12355 = _879_fa_stereo_px.x > 0.0f;\n    bool _12363;\n    if (_12355)\n    {\n        _12363 = gl_FragCoord.x >= _879_fa_stereo_px.x;\n    }\n    else\n    {\n        _12363 = _12355;\n    }\n    float4 _12364;\n    if (_12363)\n    {\n        _12364 = _879_fa_camera_pos_r;\n    }\n    else\n    {\n        _12364 = _879_fa_camera_pos;\n    }\n    float3 _12376 = normalize(_12364.xyz - fa_world_pos);\n    int _12381 = int(_879_fa_gi.x + 0.5f);\n    int _12386 = int(_879_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _12386) && (k < 8); k++)\n    {\n        int param = _12381 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _12376;\n        float3 _12411 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _12416 = param_3 * left;\n        acc += (_12411 * _12416);\n        left -= _12416;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_879_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _12445 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _12445;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_879_fa_gi_px.x > 0.5f)\n    {\n        float4 _12486 = float4(fa_world_pos, 1.0f);\n        float2 _12505 = float2(dot(_879_fa_ct_vpx, _12486), dot(_879_fa_ct_vpy, _12486)) / max(dot(_879_fa_ct_vpw, _12486), 9.9999997473787516355514526367188e-05f).xx;\n        float _12514;\n        if (_879_fa_ct_a.y > 0.5f)\n        {\n            _12514 = (_12505.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _12514 = 0.5f - (_12505.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_12505.x * 0.5f) + 0.5f, _12514) * _879_fa_ct_a.zw), int2(0, 0), int2(_879_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_879_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _879_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_879_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_879_fa_cl_info.x) + int(_879_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_879_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8458;\n    if (fa_lm.z > 0.5f)\n    {\n        _8458 = 0.0f;\n    }\n    else\n    {\n        _8458 = 1.0f - clamp(_879_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _8471 = _879_fa_gi_px.y > 0.5f;\n    if ((_8458 >= 1.0f) && (!_8471))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _8486 = fa_light_texel(param_1);\n    bool _8501;\n    if (_8471)\n    {\n        _8501 = (int(_8486.y + 0.5f) & (int(_879_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _8501 = _8471;\n    }\n    if (_8501)\n    {\n        return 0.0f;\n    }\n    bool _8506 = _8458 < 1.0f;\n    bool _8512;\n    if (_8506)\n    {\n        _8512 = _8486.w > 0.5f;\n    }\n    else\n    {\n        _8512 = _8506;\n    }\n    return _8512 ? _8458 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _8767 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _8773;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _8773 = normalize(_8767);\n    }\n    else\n    {\n        _8773 = normalize(_8767 - world_pos);\n    }\n    float3 _8788;\n    if (dot(gn, _8773) < 0.0f)\n    {\n        _8788 = -gn;\n    }\n    else\n    {\n        _8788 = gn;\n    }\n    return _8788;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _936_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _936_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1056 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1069 = (c - (ru * hx)) - p;\n        float3 _1075 = ru * (2.0f * hx);\n        float _1081 = max(dot(_1075, _1075), 9.9999999392252902907785028219223e-09f);\n        float _1085 = dot(_1069, _1075);\n        float t = clamp((-_1085) / _1081, 0.0f, 1.0f);\n        if (_1056)\n        {\n            float _1100 = dot(r, _1075);\n            float _1106 = _1081 - (_1100 * _1100);\n            if (abs(_1106) > (9.9999997473787516355514526367188e-06f * _1081))\n            {\n                t = clamp(((dot(r, _1069) * _1100) - _1085) / _1106, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1069) + (_1075 * t);\n    }\n    float3 q = p;\n    float _1138 = dot(r, axis);\n    bool _1146;\n    if (_1056)\n    {\n        _1146 = abs(_1138) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1146 = _1056;\n    }\n    if (_1146)\n    {\n        float _1156 = dot(c - p, axis) / _1138;\n        if (_1156 > 0.0f)\n        {\n            q = p + (r * _1156);\n        }\n    }\n    float3 _1169 = q - c;\n    float2 xy = float2(dot(_1169, ru), dot(_1169, uu));\n    if (shape > 0.5f)\n    {\n        float _1184 = length(xy);\n        if (_1184 > hx)\n        {\n            xy *= (hx / _1184);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _751 = abs(d);\n    float _753 = _751.x;\n    float _755 = _751.y;\n    bool _756 = _753 >= _755;\n    bool _764;\n    if (_756)\n    {\n        _764 = _753 >= _751.z;\n    }\n    else\n    {\n        _764 = _756;\n    }\n    int _765;\n    if (_764)\n    {\n        _765 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _779;\n        if (_755 >= _751.z)\n        {\n            _779 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _779 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _765 = _779;\n    }\n    return _765;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _975 = dot(d, right);\n    float _979 = dot(d, up);\n    float _990;\n    if (((_975 * _975) + (_979 * _979)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _990 = atan2(_979, _975) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _990 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_990 - floor(_990)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1222 = fa_light_base(param);\n    bool _1226 = _879_fa_ambient.w > 4.5f;\n    int param_1 = _1222;\n    float4 _1230 = fa_light_texel(param_1);\n    int param_2 = _1222 + 1;\n    float4 _1235 = fa_light_texel(param_2);\n    float _1238 = _1235.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1250 = _1226 && (_1238 > 2.5f);\n    fa_light_is_area = _1250;\n    bool _1252 = _1238 < 0.5f;\n    float3 l;\n    if (_1252)\n    {\n        l = normalize(_1230.xyz);\n        if (_1226)\n        {\n            int param_3 = _1222 + 6;\n            float4 _1266 = fa_light_texel(param_3);\n            if (_1266.z > 0.5f)\n            {\n                int param_4 = _1222 + 4;\n                float4 _1276 = fa_light_texel(param_4);\n                int param_5 = _1222 + 5;\n                float4 _1281 = fa_light_texel(param_5);\n                float2 param_6 = _1266.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1276.xyz) * _1276.w, (-dot(world_pos, _1281.xyz)) * _1281.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1311 = _1230.xyz;\n        float3 _1313 = _1311 - world_pos;\n        float3 to_light = _1313;\n        float _1316 = length(_1313);\n        float reach = _1316;\n        bool front = true;\n        if (_1250)\n        {\n            int param_8 = _1222 + 7;\n            reach = max(_1316 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1222 + 4;\n            float4 _1340 = fa_light_texel(param_9);\n            int param_10 = _1222 + 5;\n            float4 _1345 = fa_light_texel(param_10);\n            int param_11 = _1222 + 6;\n            float4 _1350 = fa_light_texel(param_11);\n            float _1351 = _1350.w;\n            int param_12 = _1222 + 2;\n            float3 _1358 = normalize(fa_light_texel(param_12).xyz);\n            bool _1360 = _1351 > 1.5f;\n            bool _1368;\n            if (!_1360)\n            {\n                _1368 = dot(_1358, to_light) < 0.0f;\n            }\n            else\n            {\n                _1368 = _1360;\n            }\n            front = _1368;\n            float3 r = 0.0f.xxx;\n            bool _1375 = _879_fa_stereo_px.x > 0.0f;\n            bool _1386;\n            if (_1375)\n            {\n                _1386 = gl_FragCoord.x >= _879_fa_stereo_px.x;\n            }\n            else\n            {\n                _1386 = _1375;\n            }\n            float4 _1387;\n            if (_1386)\n            {\n                _1387 = _879_fa_camera_pos_r;\n            }\n            else\n            {\n                _1387 = _879_fa_camera_pos;\n            }\n            float3 _1400 = _1387.xyz - world_pos;\n            bool _1404 = dot(n, n) > 0.5f;\n            bool _1412;\n            if (_1404)\n            {\n                _1412 = dot(_1400, _1400) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1412 = _1404;\n            }\n            if (_1412)\n            {\n                r = reflect(-normalize(_1400), normalize(n));\n            }\n            float3 param_13 = _1311;\n            float3 param_14 = _1358;\n            float3 param_15 = _1340.xyz;\n            float3 param_16 = _1345.xyz;\n            float param_17 = _1340.w;\n            float param_18 = _1345.w;\n            float param_19 = _1351;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1448 = length(to_light);\n        dist = _1448;\n        l = to_light / max(_1448, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1462 = reach / max(_1230.w, 0.001000000047497451305389404296875f);\n        float _1468 = clamp(1.0f - (_1462 * _1462), 0.0f, 1.0f);\n        float _1470;\n        if (front)\n        {\n            _1470 = _1468 * _1468;\n        }\n        else\n        {\n            _1470 = 0.0f;\n        }\n        atten = _1470;\n        bool _1481 = _1238 < 2.5f;\n        if ((_1238 > 1.5f) && _1481)\n        {\n            int param_22 = _1222 + 2;\n            float4 _1489 = fa_light_texel(param_22);\n            float _1499 = _1489.w;\n            int param_23 = _1222 + 3;\n            float4 _1504 = fa_light_texel(param_23);\n            float _1505 = _1504.x;\n            float cos_inner = _1505;\n            if (_1505 > 1.5f)\n            {\n                cos_inner = lerp(_1499, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1499, cos_inner, dot(-l, normalize(_1489.xyz)));\n        }\n        if (_1226 && (_1238 < 1.5f))\n        {\n            int param_24 = _1222 + 6;\n            float4 _1529 = fa_light_texel(param_24);\n            if (_1529.z > 0.5f)\n            {\n                float3 _1537 = -to_light;\n                int param_25 = _1222 + 4;\n                int param_26 = _1222 + 5;\n                float3 _1551 = fa_light_texel(param_25).xyz;\n                float3 _1555 = fa_light_texel(param_26).xyz;\n                float3 _1564 = float3(dot(_1537, _1551), dot(_1537, _1555), dot(_1537, cross(_1551, _1555)));\n                float3 param_27 = _1564;\n                int _1568 = fa_cube_face(param_27);\n                int param_28 = _1568;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1595 = float2(dot(_1564, cross(param_29, param_30)), dot(_1564, param_30)) / max(dot(_1564, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1599 = _1568 / 3;\n                float2 param_31 = _1529.xy + (float2(float(_1568 - (_1599 * 3)), float(_1599)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1595.x), 0.5f - (0.5f * _1595.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1222 + 7;\n            float4 _1629 = fa_light_texel(param_33);\n            if (_1629.z > 0.5f)\n            {\n                int param_34 = _1222 + 2;\n                int param_35 = _1222 + 4;\n                int param_36 = _1222 + 5;\n                float2 param_37 = _1629.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1226 && _1481)\n            {\n                int param_42 = _1222 + 6;\n                float4 _1676 = fa_light_texel(param_42);\n                int param_43 = _1222 + 7;\n                float4 _1681 = fa_light_texel(param_43);\n                bool _1684 = _1676.z > 0.5f;\n                bool _1691;\n                if (!_1684)\n                {\n                    _1691 = _1681.z > 0.5f;\n                }\n                else\n                {\n                    _1691 = _1684;\n                }\n                if (_1691)\n                {\n                    int param_44 = _1222 + 2;\n                    float4 _1698 = fa_light_texel(param_44);\n                    float3 _1702 = normalize(_1698.xyz);\n                    int param_45 = _1222 + 4;\n                    float4 _1707 = fa_light_texel(param_45);\n                    int param_46 = _1222 + 5;\n                    float4 _1712 = fa_light_texel(param_46);\n                    if (_1684)\n                    {\n                        float3 _1720 = -to_light;\n                        float _1727 = _1698.w;\n                        float _1743 = 0.5f / max(dot(_1720, _1702) * (sqrt(max(1.0f - (_1727 * _1727), 0.0f)) / max(_1727, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1676.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1720, _1707.xyz) * _1743), 0.5f - (dot(_1720, _1712.xyz) * _1743));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1681.z > 0.5f)\n                    {\n                        float2 param_49 = _1681.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1702;\n                        float3 param_52 = _1707.xyz;\n                        float3 param_53 = _1712.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _13915 = _1235.xyz * atten;\n    if (_1226)\n    {\n        _13915 *= fa_light_tint;\n    }\n    int _1812;\n    if (_1252)\n    {\n        _1812 = 0;\n    }\n    else\n    {\n        _1812 = ((_1238 > 1.5f) && (_1238 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _13926 = { l, _13915, atten, 1.0f, dist, _1812 };\n    return _13926;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2556;\n    if (i == 0)\n    {\n        _2556 = _2568_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2574;\n        if (i == 1)\n        {\n            _2574 = _2568_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2582;\n            if (i == 2)\n            {\n                _2582 = _2568_fa_shadow_split.z;\n            }\n            else\n            {\n                _2582 = _2568_fa_shadow_split.w;\n            }\n            _2574 = _2582;\n        }\n        _2556 = _2574;\n    }\n    return _2556;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2568_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3025 = fa_vsm_texel(param);\n    int _3028 = entry & 3;\n    float _3031;\n    if (_3028 == 0)\n    {\n        _3031 = _3025.x;\n    }\n    else\n    {\n        float _3039;\n        if (_3028 == 1)\n        {\n            _3039 = _3025.y;\n        }\n        else\n        {\n            float _3047;\n            if (_3028 == 2)\n            {\n                _3047 = _3025.z;\n            }\n            else\n            {\n                _3047 = _3025.w;\n            }\n            _3039 = _3047;\n        }\n        _3031 = _3039;\n    }\n    return _3031;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3074 = 0.125f * exp2(float(level));\n    float _3080 = exp2(float(got - level));\n    float _3103 = _3074 * _3080;\n    return float4(_2568_fa_vsm_win[got].xy + (floor((page + floor(((_2568_fa_vsm_win[level].xy - _2568_fa_vsm_win[got].xy) / _3074.xx) + 0.5f.xx)) / _3080.xx) * _3103), _3103, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3122 = 0.125f * exp2(float(level));\n    float2 _3131 = floor((at - _2568_fa_vsm_win[level].xy) / _3122.xx);\n    float _3133 = _3131.x;\n    bool _3134 = _3133 < 0.0f;\n    bool _3141;\n    if (!_3134)\n    {\n        _3141 = _3131.y < 0.0f;\n    }\n    else\n    {\n        _3141 = _3134;\n    }\n    bool _3148;\n    if (!_3141)\n    {\n        _3148 = _3133 >= 64.0f;\n    }\n    else\n    {\n        _3148 = _3141;\n    }\n    bool _3155;\n    if (!_3148)\n    {\n        _3155 = _3131.y >= 64.0f;\n    }\n    else\n    {\n        _3155 = _3148;\n    }\n    if (_3155)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3171 = (int2(_2568_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3131)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3171.y * 64) + _3171.x;\n    float _3183 = fa_vsm_entry(param, param_1);\n    if (_3183 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3195 = (int(_3183 + 0.5f) >> 14) & 15;\n    if (_3195 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3195;\n        float2 param_4 = _3131;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3183);\n    }\n    return float4(_2568_fa_vsm_win[level].xy + (_3131 * _3122), _3122, _3183);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3232 = int(found.w + 0.5f);\n    int _3240 = (_3232 & 16383) - 1;\n    int _3246 = int(_2568_fa_vsm_az.w + 0.5f);\n    float _3250 = found.z * 0.0078125f;\n    float _3255;\n    if (_2568_fa_shadow_bias.y > 0.0f)\n    {\n        _3255 = _2568_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3255 = found.z * 0.01171875f;\n    }\n    float _3268 = _3255 * b.z;\n    int _3294 = _3240 / _3246;\n    float2 _3305 = float2(float(_3240 - (_3294 * _3246)), float(_3294)) * 136.0f;\n    uv = ((_3305 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3268)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2568_fa_vsm_atlas.xy;\n    rect = float4((_3305 + 0.5f.xx) / _2568_fa_vsm_atlas.xy, (_3305 + 135.5f.xx) / _2568_fa_vsm_atlas.xy);\n    float _3339 = max(_2568_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3344;\n    if (_2568_fa_shadow_bias.x > 0.0f)\n    {\n        _3344 = _2568_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3344 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3268)) - _2568_fa_vsm_ax.w) * _2568_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3344 * (1.0f + (0.5f * b.w))) / _3339), _3250, _3339, ((_3250 * min(b.w, 3.0f)) * 0.5f) / _3339);\n    fa_vsm_fresh = float(_3232 >> 18);\n    return (_3232 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2872 = max(_2568_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2877 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2883 = sqrt(1.0f - (_2877 * _2877));\n    float _2891 = min(_2883 / max(_2877, 0.20000000298023223876953125f), 4.0f);\n    float _2896;\n    if (_2568_fa_shadow_bias.y > 0.0f)\n    {\n        _2896 = _2568_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2896 = 1.5f * _2568_fa_shadow_info[ci].x;\n    }\n    float4 _2921 = mul(float4(world + (n * (_2896 * _2883)), 1.0f), _2568_fa_shadow_mat[ci]);\n    rect = _2568_fa_shadow_rect[ci];\n    uv = _2921.xy;\n    z = 0.0f.xxxx;\n    float _2929 = _2921.x;\n    bool _2932 = _2929 < rect.x;\n    bool _2941;\n    if (!_2932)\n    {\n        _2941 = _2929 > rect.z;\n    }\n    else\n    {\n        _2941 = _2932;\n    }\n    bool _2950;\n    if (!_2941)\n    {\n        _2950 = _2921.y < rect.y;\n    }\n    else\n    {\n        _2950 = _2941;\n    }\n    bool _2959;\n    if (!_2950)\n    {\n        _2959 = _2921.y > rect.w;\n    }\n    else\n    {\n        _2959 = _2950;\n    }\n    bool _2966;\n    if (!_2959)\n    {\n        _2966 = _2921.z > 1.0f;\n    }\n    else\n    {\n        _2966 = _2959;\n    }\n    if (_2966)\n    {\n        return false;\n    }\n    float _2975;\n    if (_2568_fa_shadow_bias.x > 0.0f)\n    {\n        _2975 = _2568_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2975 = 1.5f * _2568_fa_shadow_info[ci].x;\n    }\n    z = float4(_2921.z - ((_2975 * (1.0f + (0.5f * _2891))) / _2872), _2568_fa_shadow_info[ci].x, _2872, ((_2568_fa_shadow_info[ci].x * min(_2891, 3.0f)) * 0.5f) / _2872);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2615 = fa_shadow_depth(param, param_1);\n    float _2619;\n    if (conv.x < 0.5f)\n    {\n        _2619 = _2615;\n    }\n    else\n    {\n        _2619 = (conv.y * conv.z) / (conv.z - (_2615 * (conv.z - conv.y)));\n    }\n    return _2619;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2517;\n    if (gl_FragCoord.x >= _879_fa_stereo_px.x)\n    {\n        _2517 = _879_fa_stereo_px.x;\n    }\n    else\n    {\n        _2517 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2517, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2665 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2671 = float2(cos(_2665), sin(_2665));\n    float2 dir = _2671;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2680;\n        if (k < 0.0f)\n        {\n            _2680 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2680 = k;\n        }\n        float _2703 = clamp((_2680 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2721 = sqrt((float(i) + 0.5f) * 0.0625f) * _2703;\n            float2 param_3 = uv + (dir * (_2568_fa_shadow_bias.zw * _2721));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2735 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2735 < (zr - (_2721 * plane)))\n            {\n                sum += _2735;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2763 = sum / cnt;\n        float _2773;\n        if (k < 0.0f)\n        {\n            _2773 = (-k) / max(_2763, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2773 = k;\n        }\n        fa_shadow_want = ((max(zr - _2763, 0.0f) * unit) * _2773) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2671;\n    }\n    float lit = 0.0f;\n    int _2807 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2807; i_1++)\n    {\n        float _2826 = sqrt((float(i_1) + 0.5f) / float(_2807)) * radius;\n        float2 param_7 = uv + (dir * (_2568_fa_shadow_bias.zw * _2826));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2826 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2807);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_879_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4328 = int(_2568_fa_shadow_cfg.x + 0.5f);\n    if (_4328 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4337 = _2568_fa_shadow_lcfg.y > 0.5f;\n    float _4347 = dot(world - _2568_fa_shadow_eye.xyz, _2568_fa_shadow_fwd.xyz);\n    float _4350;\n    if (_4337)\n    {\n        _4350 = _2568_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4328 - 1;\n        _4350 = fa_shadow_split_at(param);\n    }\n    if (_4347 > _4350)\n    {\n        return 1.0f;\n    }\n    int _4372 = int(_2568_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4337)\n    {\n        int _4389 = int(_2568_fa_vsm_sel.w + 0.5f);\n        float _4404 = log2(max(((_2568_fa_vsm_sel.x * _4347) + _2568_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2568_fa_vsm_sel.z;\n        int _4409 = clamp(int(floor(_4404)), 0, _4389);\n        own = _4409;\n        if (((_2568_fa_shadow_cfg.y > 0.0f) && (_4404 > 0.0f)) && (_4409 < _4389))\n        {\n            t = clamp((frac(_4404) - (1.0f - _2568_fa_shadow_cfg.y)) / _2568_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4434 = (_4372 == 2) && (own < _4389);\n        wide = _4434;\n        int _4436;\n        if (_4434)\n        {\n            _4436 = min((own + 2), _4389);\n        }\n        else\n        {\n            _4436 = own;\n        }\n        m = _4436;\n        end = _4389 + 1;\n        tries = _4389 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4452 = _4328 > 1;\n        bool _4459;\n        if (_4452)\n        {\n            _4459 = _4347 > _2568_fa_shadow_split.x;\n        }\n        else\n        {\n            _4459 = _4452;\n        }\n        if (_4459)\n        {\n            m = 1;\n        }\n        bool _4463 = _4328 > 2;\n        bool _4470;\n        if (_4463)\n        {\n            _4470 = _4347 > _2568_fa_shadow_split.y;\n        }\n        else\n        {\n            _4470 = _4463;\n        }\n        if (_4470)\n        {\n            m = 2;\n        }\n        bool _4474 = _4328 > 3;\n        bool _4481;\n        if (_4474)\n        {\n            _4481 = _4347 > _2568_fa_shadow_split.z;\n        }\n        else\n        {\n            _4481 = _4474;\n        }\n        if (_4481)\n        {\n            m = 3;\n        }\n        int _4485 = min(_4328, 4);\n        end = _4485;\n        tries = _4485;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4337)\n    {\n        pa = float4(dot(world, _2568_fa_vsm_ax.xyz), dot(world, _2568_fa_vsm_ay.xyz), dot(n, _2568_fa_vsm_ax.xyz), dot(n, _2568_fa_vsm_ay.xyz));\n        float _4521 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4527 = sqrt(1.0f - (_4521 * _4521));\n        pb = float4(dot(world, _2568_fa_vsm_az.xyz), dot(n, _2568_fa_vsm_az.xyz), _4527, min(_4527 / max(_4521, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4620;\n    int _4691;\n    float _4719;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4337)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4574 = fa_vsm_page_at(param_1, param_2);\n            float _4576 = _4574.w;\n            bool _4577 = _4576 >= 0.0f;\n            has = _4577;\n            none = (_4576 > (-1.5f)) && (!_4577);\n            if (_4577)\n            {\n                float4 param_3 = _4574;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4597 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4597;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4613 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4613;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4620 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4620 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4372;\n            float param_25 = _2568_fa_shadow_cfg.w;\n            float param_26 = _4620;\n            float _4662 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4662;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4691 = end;\n            }\n            else\n            {\n                _4691 = m + 1;\n            }\n            m = _4691;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4337)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2568_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4719 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4719 = _2568_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4738 = _2568_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4719, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4347 - (fa_shadow_split_at(param_29) - _4738)) / _4738, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4337)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4337)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4787 = max(_2568_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2568_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4347 - (_2568_fa_shadow_split.x - _4787)) / _4787, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4808;\n        if ((found + 1) < _4328)\n        {\n            _4808 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4808 = 1.0f;\n        }\n        s = lerp(s, _4808, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4980 = _879_fa_ct_b.y > 0.5f;\n    bool _4986;\n    if (_4980)\n    {\n        _4986 = _879_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4986 = _4980;\n    }\n    if (_4986)\n    {\n        float _5000 = dot(_879_fa_ct_fwd.xyz, fa_world_pos) + _879_fa_ct_fwd.w;\n        float4 _5008 = float4(fa_world_pos, 1.0f);\n        float _5014 = dot(_879_fa_ct_vpw, _5008);\n        if (_5014 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5033 = float2(dot(_879_fa_ct_vpx, _5008), dot(_879_fa_ct_vpy, _5008)) / _5014.xx;\n            float _5038 = (_5033.x * 0.5f) + 0.5f;\n            float _5042;\n            if (_879_fa_ct_a.y > 0.5f)\n            {\n                _5042 = (_5033.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5042 = 0.5f - (_5033.y * 0.5f);\n            }\n            bool _5058 = _5038 >= 0.0f;\n            bool _5064;\n            if (_5058)\n            {\n                _5064 = _5038 < 1.0f;\n            }\n            else\n            {\n                _5064 = _5058;\n            }\n            bool _5070;\n            if (_5064)\n            {\n                _5070 = _5042 >= 0.0f;\n            }\n            else\n            {\n                _5070 = _5064;\n            }\n            bool _5076;\n            if (_5070)\n            {\n                _5076 = _5042 < 1.0f;\n            }\n            else\n            {\n                _5076 = _5070;\n            }\n            if (_5076)\n            {\n                float4 _5101 = fa_screen_tex.Load(int3(clamp(int2(float2(_5038, _5042) * _879_fa_ct_a.zw), int2(0, 0), int2(_879_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _5104 = _5101.w > 0.5f;\n                bool _5120;\n                if (_5104)\n                {\n                    _5120 = abs(_5000 - _5101.x) <= (((0.00200000009499490261077880859375f * _5000) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5120 = _5104;\n                }\n                if (_5120)\n                {\n                    rt_hit = true;\n                    rt_vis = _5101.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5127 = !rt_hit;\n    bool _5134;\n    if (!_5127)\n    {\n        _5134 = _879_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5134 = _5127;\n    }\n    if (_5134)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5143 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5143;\n    }\n    if (rt_hit)\n    {\n        float _5150;\n        if (_879_fa_ct_b.z > 0.5f)\n        {\n            _5150 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5150 = rt_vis;\n        }\n        return _5150;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _5173 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _5176 = _5173.w > 0.5f;\n    bool _5186;\n    if (_5176)\n    {\n        _5186 = abs(d - _5173.x) <= tol;\n    }\n    else\n    {\n        _5186 = _5176;\n    }\n    if (_5186)\n    {\n        best = min(best, mod(floor(_5173.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3403 = int(face.y + 0.5f);\n    int _3414 = 32 >> _3403;\n    int _3417 = 32 >> ((want < _3403) ? _3403 : want);\n    int n = _3417;\n    float2 _3429 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3441 = int2(clamp(floor(_3429 * float(_3417)), 0.0f.xx, float(_3417 - 1).xx));\n    int2 page = _3441;\n    int _3459 = (((((_3414 * _3414) - (_3417 * _3417)) * 4) / 3) + (_3441.y * _3417)) + _3441.x;\n    int param = int(face.x + 0.5f) + (_3459 >> 2);\n    float4 _3469 = fa_light_texel(param);\n    int _3472 = _3459 & 3;\n    float _3476;\n    if (_3472 == 0)\n    {\n        _3476 = _3469.x;\n    }\n    else\n    {\n        float _3484;\n        if (_3472 == 1)\n        {\n            _3484 = _3469.y;\n        }\n        else\n        {\n            float _3492;\n            if (_3472 == 2)\n            {\n                _3492 = _3469.z;\n            }\n            else\n            {\n                _3492 = _3469.w;\n            }\n            _3484 = _3492;\n        }\n        _3476 = _3484;\n    }\n    if (_3476 < 0.5f)\n    {\n        return -1;\n    }\n    int _3511 = int(_3476 + 0.5f);\n    int _3515 = (_3511 >> 14) & 15;\n    int _3517 = 32 >> _3515;\n    n = _3517;\n    float _3520 = float(_3517);\n    page = int2(clamp(floor(_3429 * _3520), 0.0f.xx, float(_3517 - 1).xx));\n    int _3532 = (_3511 & 16383) - 1;\n    int _3537 = int(_2568_fa_vsm_az.w + 0.5f);\n    float _3548 = ((2.0f * face.z) * q.z) / (_3520 * 128.0f);\n    float _3553;\n    if (biases.y > 0.0f)\n    {\n        _3553 = biases.y;\n    }\n    else\n    {\n        _3553 = 1.5f * _3548;\n    }\n    float3 _3567 = q + (dq * _3553);\n    float _3575 = _3567.z;\n    int _3595 = _3532 / _3537;\n    float2 _3605 = float2(float(_3532 - (_3595 * _3537)), float(_3595)) * 136.0f;\n    uv = ((_3605 + 4.0f.xx) + clamp(((((_3567.xy / ((2.0f * face.z) * max(_3575, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2568_fa_vsm_atlas.xy;\n    rect = float4((_3605 + 0.5f.xx) / _2568_fa_vsm_atlas.xy, (_3605 + 135.5f.xx) / _2568_fa_vsm_atlas.xy);\n    float _3635;\n    if (biases.x > 0.0f)\n    {\n        _3635 = biases.x;\n    }\n    else\n    {\n        _3635 = 1.5f * _3548;\n    }\n    z = float4(_3575 - (_3635 * (1.0f + (0.5f * biases.z))), _3548, (_3548 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3511 >> 18);\n    return _3515;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3669 = _879_fa_pbr.z < 0.5f;\n    bool _3676;\n    if (!_3669)\n    {\n        _3676 = _2568_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3676 = _3669;\n    }\n    if (_3676)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2568_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3689 = fa_light_texel(param);\n    float _3690 = _3689.x;\n    if (_3690 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3699 = int(_3690 + 0.5f);\n    int param_1 = _3699;\n    float4 _3703 = fa_light_texel(param_1);\n    int param_2 = _3699 + 1;\n    float4 _3708 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3711 = _3703.y;\n    if (_3711 > 0.0f)\n    {\n        float _3728 = 1.0f - smoothstep(0.75f * _3711, _3711, length(world - _2568_fa_shadow_eye.xyz));\n        fade = _3728;\n        if (_3728 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3736 = _3703.x;\n    bool _3737 = _3736 > 2.5f;\n    int face = 0;\n    bool _3741 = _3736 > 3.5f;\n    bool _3753;\n    if (!_3741)\n    {\n        bool _3746 = !_3737;\n        bool _3752;\n        if (_3746)\n        {\n            _3752 = _3736 > 1.5f;\n        }\n        else\n        {\n            _3752 = _3746;\n        }\n        _3753 = _3752;\n    }\n    else\n    {\n        _3753 = _3741;\n    }\n    if (_3753)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3767 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3773 = sqrt(1.0f - (_3767 * _3767));\n    int _3778 = int(_3703.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3737)\n    {\n        int param_4 = _3699 + 2;\n        float4 _3797 = fa_light_texel(param_4);\n        int param_5 = (_3699 + 3) + face;\n        float4 _3804 = fa_light_texel(param_5);\n        if (_3804.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3815 = world - lpos;\n        float3 axis;\n        if (_3741)\n        {\n            int param_6 = face;\n            float3 param_7 = _3815;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3773;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3699 + 4;\n            float3 _3845 = fa_light_texel(param_12).xyz;\n            int param_13 = _3699 + 5;\n            float3 _3851 = fa_light_texel(param_13).xyz;\n            int param_14 = _3699 + 6;\n            float3 _3857 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3815, _3845), dot(_3815, _3851), dot(_3815, _3857));\n            float3 _3877 = float3(dot(n, _3845), dot(n, _3851), dot(n, _3857));\n            axis = _3877;\n            dq = _3877 * _3773;\n        }\n        planes = _3797.xy;\n        bool _3887 = q.z < _3797.x;\n        bool _3896;\n        if (!_3887)\n        {\n            _3896 = q.z > planes.y;\n        }\n        else\n        {\n            _3896 = _3887;\n        }\n        bool _3909;\n        if (!_3896)\n        {\n            _3909 = abs(q.x) > (_3797.w * q.z);\n        }\n        else\n        {\n            _3909 = _3896;\n        }\n        bool _3922;\n        if (!_3909)\n        {\n            _3922 = abs(q.y) > (_3797.w * q.z);\n        }\n        else\n        {\n            _3922 = _3909;\n        }\n        if (_3922)\n        {\n            return 1.0f;\n        }\n        float _3929 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3708.xy, min(sqrt(1.0f - (_3929 * _3929)) / max(abs(dot(n, _3815)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3804.xy, _3797.w, 0.0f);\n        int _4002 = clamp(int(floor(log2(max(max((_2568_fa_vsm_sel.x * dot(world - _2568_fa_shadow_eye.xyz, _2568_fa_shadow_fwd.xyz)) + _2568_fa_vsm_sel.y, 0.0f) / max(_3797.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3708.z)), int(_3804.z + 0.5f), 5);\n        own = _4002;\n        bool _4007 = (_3778 == 2) && (_4002 < 5);\n        wide = _4007;\n        tries = _4007 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4016 = (_3699 + 2) + (face * 6);\n        int param_15 = _4016;\n        int param_16 = _4016 + 1;\n        int param_17 = _4016 + 3;\n        float4 _4030 = fa_light_texel(param_17);\n        int param_18 = _4016 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4016 + 5;\n        float4 _4039 = fa_light_texel(param_19);\n        float _4051 = _4039.x * max(dot(_4030, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4068 = clamp(dot(n, _4030.xyz), -1.0f, 1.0f);\n        float _4087 = min(sqrt(1.0f - (_4068 * _4068)) / max(abs(dot(n, world - lpos)) / max(dot(_4030, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4090 = _3708.y;\n        float _4092;\n        if (_4090 > 0.0f)\n        {\n            _4092 = _4090;\n        }\n        else\n        {\n            _4092 = 1.5f * _4051;\n        }\n        float4 _4112 = float4(world + (n * (_4092 * _3773)), 1.0f);\n        float _4116 = dot(_4030, _4112);\n        if (_4116 < _4039.y)\n        {\n            return 1.0f;\n        }\n        float2 _4133 = float2(dot(fa_light_texel(param_15), _4112), dot(fa_light_texel(param_16), _4112)) / _4116.xx;\n        uv = _4133;\n        bool _4138 = _4133.x < rect.x;\n        bool _4147;\n        if (!_4138)\n        {\n            _4147 = uv.x > rect.z;\n        }\n        else\n        {\n            _4147 = _4138;\n        }\n        bool _4156;\n        if (!_4147)\n        {\n            _4156 = uv.y < rect.y;\n        }\n        else\n        {\n            _4156 = _4147;\n        }\n        bool _4165;\n        if (!_4156)\n        {\n            _4165 = uv.y > rect.w;\n        }\n        else\n        {\n            _4165 = _4156;\n        }\n        if (_4165)\n        {\n            return 1.0f;\n        }\n        float _4171 = _3708.x;\n        float _4173;\n        if (_4171 > 0.0f)\n        {\n            _4173 = _4171;\n        }\n        else\n        {\n            _4173 = 1.5f * _4051;\n        }\n        z = float4(_4116 - (_4173 * (1.0f + (0.5f * _4087))), _4051, (_4051 * min(_4087, 3.0f)) * 0.5f, 0.0f);\n        planes = _4039.yz;\n    }\n    float s = -1.0f;\n    int _4213;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4245;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3737)\n        {\n            if (wide)\n            {\n                _4213 = min((own + 2), 5);\n            }\n            else\n            {\n                _4213 = own;\n            }\n            int param_20 = _4213;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4234 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4234;\n            if (_4234 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4245 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4245 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3778;\n        float param_37 = _3703.w;\n        float param_38 = _4245;\n        float _4288 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4288 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4288;\n        if (_3737)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4308;\n    if (s < 0.0f)\n    {\n        _4308 = 1.0f;\n    }\n    else\n    {\n        _4308 = lerp(1.0f, s, fade);\n    }\n    return _4308;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _5206 = _879_fa_ct_b.w > 0.5f;\n    bool _5212;\n    if (_5206)\n    {\n        _5212 = _879_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5212 = _5206;\n    }\n    bool _5218;\n    if (_5212)\n    {\n        _5218 = _2568_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5218 = _5212;\n    }\n    if (_5218)\n    {\n        int param = (int(_2568_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5230 = fa_light_texel(param);\n        float _5231 = _5230.z;\n        if (_5231 > 0.5f)\n        {\n            traced = true;\n            float _5244 = dot(_879_fa_ct_fwd.xyz, world) + _879_fa_ct_fwd.w;\n            float _5250 = ((0.00200000009499490261077880859375f * _5244) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _5256 = float4(world, 1.0f);\n            float _5261 = dot(_879_fa_ct_vpw, _5256);\n            if (_5261 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5278 = float2(dot(_879_fa_ct_vpx, _5256), dot(_879_fa_ct_vpy, _5256)) / _5261.xx;\n                float _5283 = (_5278.x * 0.5f) + 0.5f;\n                float _5287;\n                if (_879_fa_ct_a.y > 0.5f)\n                {\n                    _5287 = (_5278.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5287 = 0.5f - (_5278.y * 0.5f);\n                }\n                bool _5303 = _5283 >= 0.0f;\n                bool _5309;\n                if (_5303)\n                {\n                    _5309 = _5283 < 1.0f;\n                }\n                else\n                {\n                    _5309 = _5303;\n                }\n                bool _5315;\n                if (_5309)\n                {\n                    _5315 = _5287 >= 0.0f;\n                }\n                else\n                {\n                    _5315 = _5309;\n                }\n                bool _5321;\n                if (_5315)\n                {\n                    _5321 = _5287 < 1.0f;\n                }\n                else\n                {\n                    _5321 = _5315;\n                }\n                if (_5321)\n                {\n                    int2 _5328 = int2(_879_fa_ct_a.zw);\n                    int2 _5339 = clamp(int2(float2(_5283, _5287) * _879_fa_ct_a.zw), int2(0, 0), _5328 - int2(1, 1));\n                    float _5343;\n                    if (_5231 < 1.5f)\n                    {\n                        _5343 = 1.0f;\n                    }\n                    else\n                    {\n                        _5343 = (_5231 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5358 = fa_screen_tex.Load(int3(_5339, 0));\n                    bool _5361 = _5358.w > 0.5f;\n                    bool _5371;\n                    if (_5361)\n                    {\n                        _5371 = abs(_5244 - _5358.x) <= _5250;\n                    }\n                    else\n                    {\n                        _5371 = _5361;\n                    }\n                    if (_5371)\n                    {\n                        best = mod(floor(_5358.z / _5343), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5339 + int2(-1, -1);\n                        int2 param_2 = _5328;\n                        float param_3 = _5244;\n                        float param_4 = _5250;\n                        float param_5 = _5343;\n                        float param_6 = best;\n                        float _5396 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5396;\n                        int2 param_7 = _5339 + int2(0, -1);\n                        int2 param_8 = _5328;\n                        float param_9 = _5244;\n                        float param_10 = _5250;\n                        float param_11 = _5343;\n                        float param_12 = _5396;\n                        float _5411 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5411;\n                        int2 param_13 = _5339 + int2(1, -1);\n                        int2 param_14 = _5328;\n                        float param_15 = _5244;\n                        float param_16 = _5250;\n                        float param_17 = _5343;\n                        float param_18 = _5411;\n                        float _5426 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5426;\n                        int2 param_19 = _5339 + int2(-1, 0);\n                        int2 param_20 = _5328;\n                        float param_21 = _5244;\n                        float param_22 = _5250;\n                        float param_23 = _5343;\n                        float param_24 = _5426;\n                        float _5441 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5441;\n                        int2 param_25 = _5339 + int2(1, 0);\n                        int2 param_26 = _5328;\n                        float param_27 = _5244;\n                        float param_28 = _5250;\n                        float param_29 = _5343;\n                        float param_30 = _5441;\n                        float _5456 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5456;\n                        int2 param_31 = _5339 + int2(-1, 1);\n                        int2 param_32 = _5328;\n                        float param_33 = _5244;\n                        float param_34 = _5250;\n                        float param_35 = _5343;\n                        float param_36 = _5456;\n                        float _5471 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5471;\n                        int2 param_37 = _5339 + int2(0, 1);\n                        int2 param_38 = _5328;\n                        float param_39 = _5244;\n                        float param_40 = _5250;\n                        float param_41 = _5343;\n                        float param_42 = _5471;\n                        float _5486 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5486;\n                        int2 param_43 = _5339 + int2(1, 1);\n                        int2 param_44 = _5328;\n                        float param_45 = _5244;\n                        float param_46 = _5250;\n                        float param_47 = _5343;\n                        float param_48 = _5486;\n                        float _5501 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5501;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5504 = !traced;\n    bool _5511;\n    if (!_5504)\n    {\n        _5511 = _879_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5511 = _5504;\n    }\n    if (_5511)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5524 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5524;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _7656 = _879_fa_ct_a.x < 0.5f;\n    bool _7663;\n    if (!_7656)\n    {\n        _7663 = _2568_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _7663 = _7656;\n    }\n    if (_7663)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2568_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _7676 = fa_light_texel(param);\n    float _7677 = _7676.y;\n    float len = _7677;\n    if (_7677 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _7687 = _879_fa_stereo_px.x > 0.0f;\n    bool _7695;\n    if (_7687)\n    {\n        _7695 = gl_FragCoord.x >= _879_fa_stereo_px.x;\n    }\n    else\n    {\n        _7695 = _7687;\n    }\n    float4 _7696;\n    if (_7695)\n    {\n        _7696 = _879_fa_camera_pos_r;\n    }\n    else\n    {\n        _7696 = _879_fa_camera_pos;\n    }\n    float _7707 = length(world - _7696.xyz);\n    float _7716 = 1.0f - smoothstep(0.5f * _879_fa_ct_b.x, _879_fa_ct_b.x, _7707);\n    if (_7716 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _7722 = len;\n    float _7725 = min(_7722, 0.89999997615814208984375f * dist);\n    len = _7725;\n    float _7730 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _7707);\n    float _7735 = _7730 + (0.5f * _7725);\n    float3 _7741 = world + (gn * _7730);\n    float _7743 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _7804;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7758 = (float(k) + _7743) * 0.083333335816860198974609375f;\n        float3 _7766 = _7741 + (l * (_7758 * len));\n        float4 _7772 = float4(_7766, 1.0f);\n        float _7777 = dot(_879_fa_ct_vpw, _7772);\n        if (_7777 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _7795 = float2(dot(_879_fa_ct_vpx, _7772), dot(_879_fa_ct_vpy, _7772)) / _7777.xx;\n        float _7799 = _7795.x * 0.5f;\n        float _7800 = _7799 + 0.5f;\n        if (_879_fa_ct_a.y > 0.5f)\n        {\n            _7804 = (_7795.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7804 = 0.5f - (_7795.y * 0.5f);\n        }\n        bool _7820 = _7800 < 0.0f;\n        bool _7827;\n        if (!_7820)\n        {\n            _7827 = _7800 >= 1.0f;\n        }\n        else\n        {\n            _7827 = _7820;\n        }\n        bool _7834;\n        if (!_7827)\n        {\n            _7834 = _7804 < 0.0f;\n        }\n        else\n        {\n            _7834 = _7827;\n        }\n        bool _7841;\n        if (!_7834)\n        {\n            _7841 = _7804 >= 1.0f;\n        }\n        else\n        {\n            _7841 = _7834;\n        }\n        if (_7841)\n        {\n            break;\n        }\n        float4 _7865 = fa_screen_tex.Load(int3(clamp(int2(float2(_7800, _7804) * _879_fa_ct_a.zw), int2(0, 0), int2(_879_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_7865.w < 0.5f)\n        {\n            continue;\n        }\n        float _7883 = (dot(_879_fa_ct_fwd.xyz, _7766) + _879_fa_ct_fwd.w) - _7865.x;\n        if ((_7883 > _7730) && (_7883 < _7735))\n        {\n            occ = max(occ, (1.0f - (_7758 * _7758)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_7800, 0.5f - _7799), min(_7804, 1.0f - _7804))));\n        }\n    }\n    return 1.0f - (occ * _7716);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _8579 = fa_baked_keep(param);\n    if (_8579 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _13996 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _13996;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8605 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _13998 = _8605.color;\n    float _13999 = _8605.attenuation;\n    float _14000 = _8605.shadow;\n    bool _8609 = shadow_always || fa_light_is_area;\n    bool _8616;\n    if (!_8609)\n    {\n        _8616 = _2568_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _8616 = _8609;\n    }\n    bool _8625;\n    if (!_8616)\n    {\n        _8625 = dot(seen, _8605.direction) > 0.0f;\n    }\n    else\n    {\n        _8625 = _8616;\n    }\n    bool _8634;\n    if (!_8625)\n    {\n        _8634 = dot(coat, _8605.direction) > 0.0f;\n    }\n    else\n    {\n        _8634 = _8625;\n    }\n    bool _8641;\n    if (_8634)\n    {\n        _8641 = _8605.type == 0;\n    }\n    else\n    {\n        _8641 = _8634;\n    }\n    if (_8641 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8605.direction;\n        float _8652 = fa_shadow_factor(param_5, param_6);\n        _14000 = _8652;\n        _13998 *= _8652;\n    }\n    else\n    {\n        bool _8667;\n        if (_8634)\n        {\n            _8667 = _8605.type != 0;\n        }\n        else\n        {\n            _8667 = _8634;\n        }\n        bool _8673;\n        if (_8667)\n        {\n            _8673 = _13999 > 0.0f;\n        }\n        else\n        {\n            _8673 = _8667;\n        }\n        if (_8673)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8605.direction;\n            float _8692 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _14000 = _8692;\n            _13998 *= _8692;\n        }\n    }\n    bool _8706;\n    if (_8634)\n    {\n        _8706 = _879_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _8706 = _8634;\n    }\n    bool _8712;\n    if (_8706)\n    {\n        _8712 = _13999 > 0.0f;\n    }\n    else\n    {\n        _8712 = _8706;\n    }\n    if (_8712)\n    {\n        float _8719;\n        if (_8605.type == 0)\n        {\n            _8719 = 1000000000.0f;\n        }\n        else\n        {\n            _8719 = _8605._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8605.direction;\n        float param_18 = _8719;\n        float _8737 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _14000 *= _8737;\n        _13998 *= _8737;\n    }\n    float _8750 = _13999;\n    float _8751 = _8750 * _8579;\n    _13999 = _8751;\n    float3 _8755 = _13998;\n    float3 _8756 = _8755 * _8579;\n    _13998 = _8756;\n    LightSample _14015 = { _8605.direction, _8756, _8751, _14000, _8605._distance, _8605.type };\n    return _14015;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _8827 = v - (n * dot(v, n));\n    float3 t = _8827;\n    float _8831 = dot(_8827, _8827);\n    float l2 = _8831;\n    if (_8831 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _8841;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _8841 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _8841 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _8841;\n        l2 = dot(_8841, _8841);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _9228;\n    if ((j == 0) || (j == 7))\n    {\n        _9228 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9238;\n        if ((j == 3) || (j == 4))\n        {\n            _9238 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9238 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9228 = _9238;\n    }\n    float _9259;\n    if ((j == 1) || (j == 2))\n    {\n        _9259 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9268;\n        if ((j == 5) || (j == 6))\n        {\n            _9268 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9268 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9259 = _9268;\n    }\n    return (pc + (ex * _9228)) + (ey * _9259);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _8876 = dot(a, a);\n    float _8880 = dot(b, b);\n    if ((_8876 < 1.0000000195414813782625560981111e-24f) || (_8880 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8894 = a * rsqrt(_8876);\n    float3 _8899 = b * rsqrt(_8880);\n    float _8903 = dot(_8894, _8899);\n    float _8906 = abs(_8903);\n    float g = (((((((((((0.0416471660137176513671875f * _8906) - 0.1924748718738555908203125f) * _8906) + 0.4179156124591827392578125f) * _8906) - 0.616057217121124267578125f) * _8906) + 0.777722418308258056640625f) * _8906) - 0.999542415142059326171875f) * _8906) + 1.570791721343994140625f;\n    if (_8903 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_8903 * _8903), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_8894, _8899) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _8963 = a.z > 0.0f;\n    bool _8967 = b.z > 0.0f;\n    if (_8963 && _8967)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8963 != _8967)\n        {\n            float3 _9002 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9002.z = 0.0f;\n            if (_8963)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9002;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9002;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _9002;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9002;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _9051 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9077 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9103 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9129 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _9051;\n    float3 param_1 = _9077;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9077;\n    float3 param_7 = _9103;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9103;\n    float3 param_13 = _9129;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9129;\n    float3 param_19 = _9051;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _9297 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _9315;\n    for (int k = 0; k < (2 * _9297); k++)\n    {\n        bool _9312 = k >= _9297;\n        if (_9312)\n        {\n            _9315 = k - _9297;\n        }\n        else\n        {\n            _9315 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9297 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9361 = 2 * _9315;\n            int param_4 = _9361 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9361 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9361 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _9398 = _9312.xxxx;\n        float4 param_16 = float4(_9398.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _9398.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _9398.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _9398.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9409 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9312)\n        {\n            float2 _14324 = sum;\n            _14324.y = _14324.y + _9409;\n            sum = _14324;\n        }\n        else\n        {\n            float2 _14327 = sum;\n            _14327.x = _14327.x + _9409;\n            sum = _14327;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9433 = fa_light_base(param);\n    int param_1 = _9433;\n    int param_2 = _9433 + 1;\n    int param_3 = _9433 + 2;\n    int param_4 = _9433 + 4;\n    float4 _9455 = fa_light_texel(param_4);\n    int param_5 = _9433 + 5;\n    float4 _9460 = fa_light_texel(param_5);\n    int param_6 = _9433 + 6;\n    float4 _9465 = fa_light_texel(param_6);\n    float _9466 = _9465.w;\n    float3 _9471 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9473 = _9466 < 1.5f;\n    bool _9480;\n    if (_9473)\n    {\n        _9480 = dot(normalize(fa_light_texel(param_3).xyz), _9471) >= 0.0f;\n    }\n    else\n    {\n        _9480 = _9473;\n    }\n    if (_9480)\n    {\n        return 0.0f.xxx;\n    }\n    bool _9489 = (_9466 > 0.5f) && _9473;\n    float _9493 = _9489 ? 1.0539000034332275390625f : 1.0f;\n    float3 _9496 = _9455.xyz;\n    float _9498 = _9455.w;\n    float3 _9504 = _9460.xyz;\n    float _9506 = _9460.w;\n    float3 up = _9504 * (_9506 * _9493);\n    float _9512;\n    if (_9489)\n    {\n        _9512 = (3.1415927410125732421875f * _9498) * _9498;\n    }\n    else\n    {\n        _9512 = (4.0f * _9498) * _9506;\n    }\n    if (_9466 > 1.5f)\n    {\n        float3 _9538 = cross(_9496, -_9471);\n        float3 perp = _9538;\n        float _9542 = dot(_9538, _9538);\n        float3 _9545;\n        if (_9542 > 1.0000000133514319600180897396058e-10f)\n        {\n            _9545 = perp * rsqrt(_9542);\n        }\n        else\n        {\n            _9545 = _9504;\n        }\n        perp = _9545;\n        up = _9545 * _9506;\n    }\n    float _9566 = max(_9512, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _9576 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _9576;\n    float3 param_10 = n;\n    float3 param_11 = _9471;\n    float3 param_12 = _9576;\n    float3 param_13 = n;\n    float3 param_14 = _9496 * (_9498 * _9493);\n    float3 param_15 = _9576;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _9607 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _9607;\n    float2 param_21 = _9607 + float2(64.0f, 0.0f);\n    float4 _9617 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9466;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _9629 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9629.x) + (((f0 * _9617.x) + ((f90.xxx - f0) * _9617.y)) * _9629.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_9471, _9471)) + _9566) / _9566) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7267 = 1.0f / alpha;\n    return ((2.0f + _7267) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _7267)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _7302 = max(dot(L.nc, l), 0.0f);\n    float _7308 = max(dot(L.nc, h), 0.0f);\n    float _7317 = ((_7308 * _7308) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _7317) * _7317)) * (0.5f / max(lerp((2.0f * _7302) * L.coat_ndv, _7302 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _7302)) * _7302;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _9666;\n    if (L.sheen_on)\n    {\n        _9666 = L.sheen_scale;\n    }\n    else\n    {\n        _9666 = 1.0f;\n    }\n    float3 result = base * (L.keep * _9666);\n    float3 _9679 = normalize(l + v);\n    int param = li;\n    float3 _9690 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _9699 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _9679), 0.0f);\n        float param_3 = _9699;\n        float param_4 = ndv;\n        result += ((L.sheen * _9690) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _9699)) * _9699) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _9679;\n        float param_8 = max(dot(v, _9679), 0.0f);\n        result += (_9690 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7170 = tdh / at;\n    float _7174 = bdh / ab;\n    float _7186 = ((_7170 * _7170) + (_7174 * _7174)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _7186) * _7186);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _7370 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _7374 = max(_7370 * 0.25f, 1.0f);\n    float _7396 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7400 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _7396) * pow(sqrt(max(1.0f - (_7396 * _7396), 0.0f)), _7370)) * (_7370 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _7400) * pow(sqrt(max(1.0f - (_7400 * _7400), 0.0f)), _7374)) * (_7374 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7447 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _7460 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7526 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _7526) * _7526);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_7460 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7447);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7460;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_7460 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7447, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _7447));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6434 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6437 = _6434.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6437 * _6437, exp2((-9.27999973297119140625f) * ndv)) * _6437) + _6434.y)) + _6434.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5869 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5876 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5883 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5889 = dot(bx.xyz, d);\n    float _5893 = dot(by.xyz, d);\n    float _5897 = dot(bz.xyz, d);\n    float _5903;\n    if (_5889 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5903 = (1.0f - _5869) / _5889;\n    }\n    else\n    {\n        float _5917;\n        if (_5889 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5917 = ((-1.0f) - _5869) / _5889;\n        }\n        else\n        {\n            _5917 = 1000000015047466219876688855040.0f;\n        }\n        _5903 = _5917;\n    }\n    float tx = _5903;\n    float _5934;\n    if (_5893 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5934 = (1.0f - _5876) / _5893;\n    }\n    else\n    {\n        float _5947;\n        if (_5893 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5947 = ((-1.0f) - _5876) / _5893;\n        }\n        else\n        {\n            _5947 = 1000000015047466219876688855040.0f;\n        }\n        _5934 = _5947;\n    }\n    float ty = _5934;\n    float _5963;\n    if (_5897 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5963 = (1.0f - _5883) / _5897;\n    }\n    else\n    {\n        float _5976;\n        if (_5897 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5976 = ((-1.0f) - _5883) / _5897;\n        }\n        else\n        {\n            _5976 = 1000000015047466219876688855040.0f;\n        }\n        _5963 = _5976;\n    }\n    float _5988 = tx;\n    float _5991 = (_5988 > 0.0f) ? _5988 : 1000000015047466219876688855040.0f;\n    tx = _5991;\n    float _5992 = ty;\n    float _5995 = (_5992 > 0.0f) ? _5992 : 1000000015047466219876688855040.0f;\n    ty = _5995;\n    float _6005 = min(_5991, min(_5995, (_5963 > 0.0f) ? _5963 : 1000000015047466219876688855040.0f));\n    if (_6005 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6021 = (fa_world_pos + (d * _6005)) - posw.xyz;\n    float3 _6026;\n    if (dot(_6021, _6021) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6026 = normalize(_6021);\n    }\n    else\n    {\n        _6026 = d;\n    }\n    return _6026;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5702;\n    if (lv == 0)\n    {\n        _5702 = 0.0f;\n    }\n    else\n    {\n        _5702 = res + 2.0f;\n    }\n    float _5712;\n    if (lv == 0)\n    {\n        _5712 = 0.0f;\n    }\n    else\n    {\n        _5712 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5702, _5712)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5758;\n    if (res > 64.5f)\n    {\n        _5758 = 5.0f;\n    }\n    else\n    {\n        _5758 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5773 = clamp(rough, 0.0f, 1.0f) * (_5758 - 1.0f);\n    int _5780 = int(min(floor(_5773), _5758 - 2.0f));\n    float _5785 = _5773 - float(_5780);\n    float3 param = d;\n    float2 _5789 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5780;\n    float2 param_4 = _5789;\n    float3 _5799 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5785 < 0.00200000009499490261077880859375f)\n    {\n        return _5799;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5780 + 1;\n    float2 param_8 = _5789;\n    return lerp(_5799, fa_probe_level(param_5, param_6, param_7, param_8), _5785.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6052 = (1.0f - _879_fa_rpa_tile.w) - _879_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6056 = _6052 > 0.0005000000237487256526947021484375f;\n    bool _6062;\n    if (_6056)\n    {\n        _6062 = _879_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6062 = _6056;\n    }\n    if (_6062)\n    {\n        float _6068 = rough * rough;\n        float _6097 = 0.60000002384185791015625f * _6068;\n        outc = lerp(lerp(_879_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_879_fa_env_horizon.xyz, _879_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6068)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6097, 0.0500000007450580596923828125f + _6097, d.y).xxx), ((_879_fa_env_sky.xyz + _879_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6068 * 0.60000002384185791015625f).xxx) * _6052;\n    }\n    float4 _6161;\n    float4 _6182;\n    float4 _6196;\n    float4 _6210;\n    float4 _6224;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _879_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6052;\n        bool _6151;\n        if (_6056)\n        {\n            _6151 = _879_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6151 = _6056;\n        }\n        bool run = _6151;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6161 = _879_fa_rpa_tile;\n            }\n            else\n            {\n                _6161 = _879_fa_rpb_tile;\n            }\n            origin = _6161.xy;\n            res = _6161.z;\n            wgt = _6161.w;\n            run = _6161.w > 0.0f;\n            if (t == 1)\n            {\n                _6182 = _879_fa_rpa_pos;\n            }\n            else\n            {\n                _6182 = _879_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6196 = _879_fa_rpa_bx;\n            }\n            else\n            {\n                _6196 = _879_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6210 = _879_fa_rpa_by;\n            }\n            else\n            {\n                _6210 = _879_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6224 = _879_fa_rpa_bz;\n            }\n            else\n            {\n                _6224 = _879_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6182;\n                float4 param_2 = _6196;\n                float4 param_3 = _6210;\n                float4 param_4 = _6224;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _6990 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6990, _6990) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_6990), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _7018;\n            if (L.aniso >= 0.0f)\n            {\n                _7018 = L.b;\n            }\n            else\n            {\n                _7018 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_7018, v), _7018), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7049 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7049.x) + (L.f90.xxx * _7049.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7119 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7119.x) + _7119.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_879_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_879_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _7986 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _7990 = fa_xm_origin(param_1);\n    float2 _7996 = (uv * _7986) - 0.5f.xx;\n    float2 _7999 = frac(_7996);\n    float2 _8002 = floor(_7996);\n    float2 param_2 = _7986;\n    float2 param_3 = _7990;\n    float2 param_4 = _8002;\n    float2 param_5 = _7986;\n    float2 param_6 = _7990;\n    float2 param_7 = _8002 + float2(1.0f, 0.0f);\n    float2 param_8 = _7986;\n    float2 param_9 = _7990;\n    float2 param_10 = _8002 + float2(0.0f, 1.0f);\n    float2 param_11 = _7986;\n    float2 param_12 = _7990;\n    float2 param_13 = _8002 + 1.0f.xx;\n    float3 _8044 = _7999.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8044), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8044), _7999.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _8063 = max(_879_fa_tr_b.w - 1.0f, 0.0f);\n    float _8067 = clamp(lod, 0.0f, _8063);\n    int _8071 = int(floor(_8067));\n    int param = _8071;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _8081 = float(_8071);\n    float _8082 = _8067 - _8081;\n    bool _8084 = _8082 > 0.001000000047497451305389404296875f;\n    bool _8091;\n    if (_8084)\n    {\n        _8091 = _8081 < _8063;\n    }\n    else\n    {\n        _8091 = _8084;\n    }\n    if (_8091)\n    {\n        int param_2 = _8071 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _8082.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _8117 = fa_env_brdf(param, param_1);\n    float3 _8141 = ((1.0f.xxx - clamp((f0 * _8117.x) + (f90.xxx * _8117.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _8141;\n    float _8147 = max(s.thickness, 0.0f);\n    bool _8152 = _8147 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _8152)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _8147);\n    }\n    bool _8177 = _879_fa_tr_a.w > 1.5f;\n    bool _8183;\n    if (_8177)\n    {\n        _8183 = _879_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _8183 = _8177;\n    }\n    bool _8190;\n    if (!_8183)\n    {\n        _8190 = _879_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _8190 = _8183;\n    }\n    if (_8190)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _8205 = float4(fa_world_pos, 1.0f);\n    float _8210 = dot(_879_fa_ct_vpw, _8205);\n    float2 uv0 = 0.5f.xx;\n    if (_8210 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _8228 = float2(dot(_879_fa_ct_vpx, _8205), dot(_879_fa_ct_vpy, _8205)) / _8210.xx;\n        float _8236;\n        if (_879_fa_ct_a.y > 0.5f)\n        {\n            _8236 = (_8228.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8236 = 0.5f - (_8228.y * 0.5f);\n        }\n        uv0 = float2((_8228.x * 0.5f) + 0.5f, _8236);\n    }\n    if (_879_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _8257 = fa_xm_size(param_2);\n        float2 _8265 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _8257);\n        if (fa_screen_tex.Load(int3(int2(_8265), 0)).w > 0.5f)\n        {\n            int _8285 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8308 = abs(dx) > _8285;\n                    bool _8316;\n                    if (!_8308)\n                    {\n                        _8316 = abs(dy) > _8285;\n                    }\n                    else\n                    {\n                        _8316 = _8308;\n                    }\n                    if (_8316)\n                    {\n                        continue;\n                    }\n                    float4 _8337 = fa_screen_tex.Load(int3(int2(clamp(_8265 + float2(float(dx), float(dy)), 0.0f.xx, _8257 - 1.0f.xx)), 0));\n                    if (_8337.w > 0.5f)\n                    {\n                        acc += _8337.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _8141 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_8152)\n    {\n        float4 _8385 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _8147), 1.0f);\n        float _8390 = dot(_879_fa_ct_vpw, _8385);\n        uv = 0.5f.xx;\n        if (_8390 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _8407 = float2(dot(_879_fa_ct_vpx, _8385), dot(_879_fa_ct_vpy, _8385)) / _8390.xx;\n            float _8415;\n            if (_879_fa_ct_a.y > 0.5f)\n            {\n                _8415 = (_8407.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _8415 = 0.5f - (_8407.y * 0.5f);\n            }\n            uv = float2((_8407.x * 0.5f) + 0.5f, _8415);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_879_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2568_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2568_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4852 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4855;\n            if (_4852 == 0)\n            {\n                _4855 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4863;\n                if (_4852 == 1)\n                {\n                    _4863 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4871;\n                    if (_4852 == 2)\n                    {\n                        _4871 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4879;\n                        if (_4852 == 3)\n                        {\n                            _4879 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4889 = (_4852 == 4).xxx;\n                            _4879 = float3(_4889.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4889.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4889.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4871 = _4879;\n                    }\n                    _4863 = _4871;\n                }\n                _4855 = _4863;\n            }\n            paint = lerp(_4855, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4911 = int(_2568_fa_shadow_cfg.x + 0.5f);\n    float _4921 = dot(world - _2568_fa_shadow_eye.xyz, _2568_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4924 = _4911 > 0;\n    bool _4933;\n    if (_4924)\n    {\n        int param = _4911 - 1;\n        _4933 = _4921 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4933 = _4924;\n    }\n    if (_4933)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4937 = _4911 > 1;\n        bool _4944;\n        if (_4937)\n        {\n            _4944 = _4921 > _2568_fa_shadow_split.x;\n        }\n        else\n        {\n            _4944 = _4937;\n        }\n        if (_4944)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4948 = _4911 > 2;\n        bool _4955;\n        if (_4948)\n        {\n            _4955 = _4921 > _2568_fa_shadow_split.y;\n        }\n        else\n        {\n            _4955 = _4948;\n        }\n        if (_4955)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4959 = _4911 > 3;\n        bool _4966;\n        if (_4959)\n        {\n            _4966 = _4921 > _2568_fa_shadow_split.z;\n        }\n        else\n        {\n            _4966 = _4959;\n        }\n        if (_4966)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _10223 = int2(frag) & int2(3, 3);\n    int _10226 = _10223.x;\n    int _10229 = _10223.y;\n    int _10230 = _10229 & 1;\n    int _10243 = _10229 >> 1;\n    return (float((4 * ((2 * ((_10226 & 1) ^ _10230)) + _10230)) + ((2 * ((_10226 >> 1) ^ _10243)) + _10243)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _10266 = _879_fa_retro.z > 0.5f;\n    if (_10266)\n    {\n        float3 param = c;\n        float3 _10271 = fa_linear_to_srgb(param);\n        c = _10271;\n    }\n    float _10276 = exp2(_879_fa_retro.x) - 1.0f;\n    float _10281;\n    if (_879_fa_retro.y > 0.5f)\n    {\n        float _10291;\n        if (gl_FragCoord.x >= _879_fa_stereo_px.x)\n        {\n            _10291 = _879_fa_stereo_px.x;\n        }\n        else\n        {\n            _10291 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_10291, 0.0f);\n        _10281 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10281 = 0.5f;\n    }\n    c = floor((c * _10276) + _10281.xxx) / _10276.xxx;\n    if (_10266)\n    {\n        float3 param_2 = c;\n        float3 _10321 = fa_srgb_to_linear(param_2);\n        c = _10321;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _13519 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _13519 = -_13519;\n    }\n    float2 param = fa_uv;\n    float2 _12620 = fa_retro_uv(param);\n    bool _12627 = _879_fa_stereo_px.x > 0.0f;\n    bool _12635;\n    if (_12627)\n    {\n        _12635 = gl_FragCoord.x >= _879_fa_stereo_px.x;\n    }\n    else\n    {\n        _12635 = _12627;\n    }\n    float4 _12636;\n    if (_12635)\n    {\n        _12636 = _879_fa_camera_pos_r;\n    }\n    else\n    {\n        _12636 = _879_fa_camera_pos;\n    }\n    float3 _12648 = normalize(_12636.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _13532 = { fa_world_pos, _13519, fa_world_tangent, _12620, fa_vertex_color, _12648, gl_FrontFacing };\n    SurfaceInput param_2 = _13532;\n    Surface _12656 = fa_standard_surface(param_2);\n    float3 _13550 = _12656.albedo;\n    float _13551 = _12656.alpha;\n    float3 _13552 = _12656.normal;\n    float _13553 = _12656.metallic;\n    float _13554 = _12656.roughness;\n    float _13555 = _12656.occlusion;\n    float3 _13556 = _12656.emission;\n    float _13557 = _12656.clearcoat;\n    float _13558 = _12656.clearcoat_roughness;\n    float3 _13559 = _12656.sheen_color;\n    float _13560 = _12656.sheen_roughness;\n    float _13561 = _12656.anisotropy;\n    float _13562 = _12656.anisotropy_rotation;\n    float _13563 = _12656.specular;\n    float _13564 = _12656.ior;\n    float3 _13565 = _12656.specular_color;\n    float _13566 = _12656.transmission;\n    float _13567 = _12656.thickness;\n    float3 _13568 = _12656.attenuation_color;\n    float _13569 = _12656.attenuation_distance;\n    float _13570 = _12656.hair;\n    float _13571 = _12656.hair_shift;\n    float _13572 = _12656.hair_secondary_shift;\n    float3 _13573 = _12656.hair_secondary_color;\n    float _13574 = _12656.hair_wrap;\n    float2 _13575 = _12656.hair_flow;\n    SurfaceInput _13540 = { fa_world_pos, _13519, fa_world_tangent, _12620, fa_vertex_color, _12648, gl_FrontFacing };\n    SurfaceInput param_3 = _13540;\n    Surface param_4 = _12656;\n    surface(param_3, param_4);\n    _13550 = param_4.albedo;\n    _13551 = param_4.alpha;\n    _13552 = param_4.normal;\n    _13553 = param_4.metallic;\n    _13554 = param_4.roughness;\n    _13555 = param_4.occlusion;\n    _13556 = param_4.emission;\n    _13557 = param_4.clearcoat;\n    _13558 = param_4.clearcoat_roughness;\n    _13559 = param_4.sheen_color;\n    _13560 = param_4.sheen_roughness;\n    _13561 = param_4.anisotropy;\n    _13562 = param_4.anisotropy_rotation;\n    _13563 = param_4.specular;\n    _13564 = param_4.ior;\n    _13565 = param_4.specular_color;\n    _13566 = param_4.transmission;\n    _13567 = param_4.thickness;\n    _13568 = param_4.attenuation_color;\n    _13569 = param_4.attenuation_distance;\n    _13570 = param_4.hair;\n    _13571 = param_4.hair_shift;\n    _13572 = param_4.hair_secondary_shift;\n    _13573 = param_4.hair_secondary_color;\n    _13574 = param_4.hair_wrap;\n    _13575 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _13519;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _13550 = param_7;\n    _13552 = param_8;\n    if (_879_fa_emissive.w < 0.5f)\n    {\n        Surface _13681 = { _13550, _13551, _13552, _13553, _13554, _13555, _13556, _13557, _13558, _13559, _13560, _13561, _13562, _13563, _13564, _13565, _13566, _13567, _13568, _13569, _13570, _13571, _13572, _13573, _13574, _13575 };\n        Surface param_9 = _13681;\n        float3 param_10 = _13519;\n        fa_apply_weather(param_9, param_10);\n        _13550 = param_9.albedo;\n        _13551 = param_9.alpha;\n        _13552 = param_9.normal;\n        _13553 = param_9.metallic;\n        _13554 = param_9.roughness;\n        _13555 = param_9.occlusion;\n        _13556 = param_9.emission;\n        _13557 = param_9.clearcoat;\n        _13558 = param_9.clearcoat_roughness;\n        _13559 = param_9.sheen_color;\n        _13560 = param_9.sheen_roughness;\n        _13561 = param_9.anisotropy;\n        _13562 = param_9.anisotropy_rotation;\n        _13563 = param_9.specular;\n        _13564 = param_9.ior;\n        _13565 = param_9.specular_color;\n        _13566 = param_9.transmission;\n        _13567 = param_9.thickness;\n        _13568 = param_9.attenuation_color;\n        _13569 = param_9.attenuation_distance;\n        _13570 = param_9.hair;\n        _13571 = param_9.hair_shift;\n        _13572 = param_9.hair_secondary_shift;\n        _13573 = param_9.hair_secondary_color;\n        _13574 = param_9.hair_wrap;\n        _13575 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_879_fa_emissive.w > 0.5f)\n    {\n        result = _13550;\n    }\n    else\n    {\n        float3 _12708 = normalize(_13552);\n        float _12715 = clamp(_13553, 0.0f, 1.0f);\n        float _12719 = clamp(_13554, 0.0500000007450580596923828125f, 1.0f);\n        float _12723 = _12719 * _12719;\n        float _12727 = _12723 * _12723;\n        float _12732 = max(dot(_12708, _12648), 9.9999997473787516355514526367188e-05f);\n        float _12738 = 1.0f - _12715;\n        float _12739 = clamp(_13566, 0.0f, 1.0f) * _12738;\n        float3 _12748 = (_13550 * _12738) * (1.0f - _12739);\n        float3 _12755 = lerp(0.039999999105930328369140625f.xxx, _13550, _12715.xxx);\n        float3 f0 = _12755;\n        SurfaceInput _13548 = { fa_world_pos, _13519, fa_world_tangent, _12620, fa_vertex_color, _12648, gl_FrontFacing };\n        SurfaceInput param_11 = _13548;\n        Surface _13734 = { _13550, _13551, _13552, _13553, _13554, _13555, _13556, _13557, _13558, _13559, _13560, _13561, _13562, _13563, _13564, _13565, _13566, _13567, _13568, _13569, _13570, _13571, _13572, _13573, _13574, _13575 };\n        Surface param_12 = _13734;\n        float3 param_13 = _12708;\n        float3 param_14 = _12648;\n        float param_15 = _12715;\n        float param_16 = _12719;\n        float3 param_17 = _12755;\n        FaLayers _12771 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _12708;\n        float3 lit = (fa_indirect_diffuse(param_18) * _12748) * _13555;\n        if (_12771.on)\n        {\n            lit *= _12771.base_scale;\n        }\n        int _12793 = fa_cl_ndir + fa_cl_local;\n        float3 _12846;\n        float _12917;\n        for (int ln = 0; ln < _12793; ln++)\n        {\n            int param_19 = ln;\n            int _12806 = fa_cl_light(param_19);\n            int param_20 = _12806;\n            if (fa_baked_keep(param_20) <= 0.0f)\n            {\n                continue;\n            }\n            float3 sgn = _13519;\n            bool _12819 = _879_fa_leaf_a.x > 0.0f;\n            bool _12826;\n            if (_12819)\n            {\n                int param_21 = _12806;\n                _12826 = fa_light_type(param_21) < 2.5f;\n            }\n            else\n            {\n                _12826 = _12819;\n            }\n            if (_12826)\n            {\n                int param_22 = _12806;\n                float3 param_23 = fa_world_pos;\n                float3 param_24 = _13519;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24);\n            }\n            bool _12845;\n            if (_12771.on)\n            {\n                _12845 = _12771.coat > 0.0f;\n            }\n            else\n            {\n                _12845 = _12771.on;\n            }\n            if (_12845)\n            {\n                _12846 = _12771.nc;\n            }\n            else\n            {\n                _12846 = _12708;\n            }\n            bool _12866;\n            if (!_12819)\n            {\n                _12866 = _12771.on && _12771.hair_on;\n            }\n            else\n            {\n                _12866 = _12819;\n            }\n            int param_25 = _12806;\n            float3 param_26 = fa_world_pos;\n            float3 param_27 = sgn;\n            float3 param_28 = _12708;\n            float3 param_29 = _12846;\n            bool param_30 = _12866;\n            LightSample _12881 = fa_light_shadowed(param_25, param_26, param_27, param_28, param_29, param_30);\n            float _12888 = dot(_12708, _12881.direction);\n            float _12889 = max(_12888, 0.0f);\n            float _12895 = _12881.attenuation * _12881.shadow;\n            float3 _12900 = normalize(_12881.direction + _12648);\n            float _12905 = max(dot(_12708, _12900), 0.0f);\n            float _12910 = max(dot(_12648, _12900), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_12771.on)\n                {\n                    _12917 = _12771.f90;\n                }\n                else\n                {\n                    _12917 = 1.0f;\n                }\n                int param_31 = _12806;\n                float3 param_32 = fa_world_pos;\n                float3 param_33 = _12708;\n                float3 param_34 = _12648;\n                float3 param_35 = _12748;\n                float3 param_36 = f0;\n                float param_37 = _12917;\n                float param_38 = _12719;\n                float param_39 = _12732;\n                float param_40 = _12895;\n                float3 area = fa_area_shade(param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40);\n                if (_12771.on)\n                {\n                    FaLayers param_41 = _12771;\n                    float3 param_42 = area;\n                    int param_43 = _12806;\n                    float3 param_44 = _12708;\n                    float3 param_45 = _12648;\n                    float3 param_46 = _12881.direction;\n                    float param_47 = _12732;\n                    float param_48 = _12895;\n                    area = fa_area_layers(param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_12771.on)\n                {\n                    FaLayers param_49 = _12771;\n                    float3 param_50 = _12748;\n                    float3 param_51 = f0;\n                    float3 param_52 = _12708;\n                    float3 param_53 = _12648;\n                    float3 param_54 = _12881.direction;\n                    float3 param_55 = _12900;\n                    float param_56 = _12889;\n                    float param_57 = _12732;\n                    float param_58 = _12905;\n                    float param_59 = _12910;\n                    float param_60 = _12723;\n                    float param_61 = _12727;\n                    int param_62 = _12806;\n                    lit += (fa_layers_light(param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61) * ((fa_light_rgb(param_62) * fa_light_tint) * _12895));\n                }\n                else\n                {\n                    float _13019 = ((_12905 * _12905) * (_12727 - 1.0f)) + 1.0f;\n                    int param_63 = _12806;\n                    lit += (((_12748 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _12910, 5.0f))) * (((_12727 / ((3.1415927410125732421875f * _13019) * _13019)) * (0.5f / max(lerp((2.0f * _12889) * _12732, _12889 + _12732, _12723), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _12889))) * (fa_light_rgb(param_63) * fa_light_tint)) * (_12889 * _12895));\n                }\n            }\n            if (_12819 && (!fa_light_is_area))\n            {\n                float _13087 = clamp(-_12888, 0.0f, 1.0f);\n                if (_13087 > 0.0f)\n                {\n                    int param_64 = _12806;\n                    lit += (((_12748 * _879_fa_leaf_b.xyz) * (fa_light_rgb(param_64) * fa_light_tint)) * (((_12895 * _13087) * pow(clamp(dot(_12648, -_12881.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _879_fa_leaf_a.y)) * _879_fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_65 = _12771;\n        float3 param_66 = _12708;\n        float3 param_67 = _12648;\n        float3 param_68 = f0;\n        float param_69 = _12719;\n        float param_70 = _13555;\n        lit += fa_layers_ibl(param_65, param_66, param_67, param_68, param_69, param_70);\n        if (_12739 > 0.0f)\n        {\n            float _13148;\n            if (_12771.on)\n            {\n                _13148 = _12771.f90;\n            }\n            else\n            {\n                _13148 = 1.0f;\n            }\n            float _13156;\n            if (_12771.on)\n            {\n                _13156 = _12771.base_scale;\n            }\n            else\n            {\n                _13156 = 1.0f;\n            }\n            Surface _13761 = { _13550, _13551, _13552, _13553, _13554, _13555, _13556, _13557, _13558, _13559, _13560, _13561, _13562, _13563, _13564, _13565, _13566, _13567, _13568, _13569, _13570, _13571, _13572, _13573, _13574, _13575 };\n            Surface param_71 = _13761;\n            float3 param_72 = _12708;\n            float3 param_73 = _12648;\n            float param_74 = _12719;\n            float3 param_75 = f0;\n            float param_76 = _13148;\n            float param_77 = _13156;\n            float param_78 = _12739;\n            float param_79 = fa_tr_blend;\n            float3 _13180 = fa_transmitted(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, param_79);\n            fa_tr_blend = param_79;\n            lit += _13180;\n        }\n        result = lit;\n    }\n    float3 _13187 = result;\n    float3 _13188 = _13187 + _13556;\n    result = _13188;\n    float3 param_80 = _13188;\n    float3 param_81 = fa_world_pos;\n    result = fa_shadow_debug(param_80, param_81);\n    bool _13197 = _879_fa_fog.w > 0.0f;\n    bool _13204;\n    if (!_13197)\n    {\n        _13204 = _879_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _13204 = _13197;\n    }\n    if (_13204)\n    {\n        bool _13220;\n        if (_12627)\n        {\n            _13220 = gl_FragCoord.x >= _879_fa_stereo_px.x;\n        }\n        else\n        {\n            _13220 = _12627;\n        }\n        float4 _13221;\n        if (_13220)\n        {\n            _13221 = _879_fa_camera_pos_r;\n        }\n        else\n        {\n            _13221 = _879_fa_camera_pos;\n        }\n        float3 _13231 = fa_world_pos - _13221.xyz;\n        float _13237 = dot(_13231, _879_fa_fog_c.xyz);\n        bool _13241 = _879_fa_fog_c.w > 0.5f;\n        float _13242;\n        if (_13241)\n        {\n            _13242 = _13237;\n        }\n        else\n        {\n            _13242 = length(_13231);\n        }\n        float _13254 = _13242 - _879_fa_fog_b.x;\n        if (_13254 > 0.0f)\n        {\n            float _13263 = _879_fa_fog.w * _13254;\n            float tau = _13263 * _13263;\n            if (_879_fa_fog_b.y > 0.0f)\n            {\n                float _13279;\n                if (_13241)\n                {\n                    _13279 = fa_world_pos.y - (_879_fa_fog_c.y * _13237);\n                }\n                else\n                {\n                    bool _13299;\n                    if (_12627)\n                    {\n                        _13299 = gl_FragCoord.x >= _879_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _13299 = _12627;\n                    }\n                    float4 _13300;\n                    if (_13299)\n                    {\n                        _13300 = _879_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _13300 = _879_fa_camera_pos;\n                    }\n                    _13279 = _13300.y;\n                }\n                float _13319 = lerp(_13279, fa_world_pos.y, clamp(_879_fa_fog_b.x / _13242, 0.0f, 1.0f));\n                float _13323 = fa_world_pos.y - _13319;\n                float _13328 = _13319 - _879_fa_fog_b.z;\n                float _13333 = fa_world_pos.y - _879_fa_fog_b.z;\n                bool _13336 = _13328 <= 0.0f;\n                bool _13337 = !_13336;\n                bool _13343;\n                if (_13337)\n                {\n                    _13343 = _879_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13343 = _13336;\n                }\n                float _13344;\n                if (_13343)\n                {\n                    _13344 = _879_fa_fog_b.y;\n                }\n                else\n                {\n                    _13344 = _879_fa_fog_b.y * exp(-min(_879_fa_fog_b.w * _13328, 80.0f));\n                }\n                bool _13371;\n                if (_13337)\n                {\n                    _13371 = _879_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13371 = _13336;\n                }\n                float _13372;\n                if (_13371)\n                {\n                    _13372 = _879_fa_fog_b.y * _13328;\n                }\n                else\n                {\n                    _13372 = (_879_fa_fog_b.y * (1.0f - exp(-min(_879_fa_fog_b.w * _13328, 80.0f)))) / _879_fa_fog_b.w;\n                }\n                bool _13397 = _13333 <= 0.0f;\n                bool _13404;\n                if (!_13397)\n                {\n                    _13404 = _879_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13404 = _13397;\n                }\n                float _13405;\n                if (_13404)\n                {\n                    _13405 = _879_fa_fog_b.y * _13333;\n                }\n                else\n                {\n                    _13405 = (_879_fa_fog_b.y * (1.0f - exp(-min(_879_fa_fog_b.w * _13333, 80.0f)))) / _879_fa_fog_b.w;\n                }\n                float _13432;\n                if (abs(_13323) < 0.001000000047497451305389404296875f)\n                {\n                    _13432 = _13344;\n                }\n                else\n                {\n                    _13432 = (_13405 - _13372) / _13323;\n                }\n                tau += (_13254 * max(_13432, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_879_fa_retro.w > 0.5f)\n            {\n                f = clamp((_13242 - _879_fa_retro_b.x) / max(_879_fa_retro_b.y - _879_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _879_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _13485 = 1.0f - fa_tr_blend;\n        result /= _13485.xxx;\n        _13551 *= _13485;\n    }\n    if (_879_fa_retro.x > 0.0f)\n    {\n        float3 param_82 = result;\n        float3 _13502 = fa_retro_depth(param_82);\n        result = _13502;\n    }\n    fa_frag_color = float4(result, _13551);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_879",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2568",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _93_fa_view_proj : packoffset(c0);\n    row_major float4x4 _93_fa_light_vp : packoffset(c4);\n    float4 _93_fa_uv_scale : packoffset(c8);\n    float4 _93_fa_time : packoffset(c9);\n    float4 _93_fa_lm_so : packoffset(c10);\n    float4 _93_fa_retro : packoffset(c11);\n    float4 _93_fa_weather : packoffset(c12);\n    float4 _93_fa_weather2 : packoffset(c13);\n    float4 _93_fa_wind_a : packoffset(c14);\n    float4 _93_fa_wind_b : packoffset(c15);\n    row_major float4x4 _93_fa_view_proj_r : packoffset(c16);\n    float4 _93_fa_stereo : packoffset(c20);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _404_fa_skin_info : packoffset(c0);\n    float4 _404_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _747_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nint fa_morph_header()\n{\n    int _407 = int(_404_fa_skin_info.y);\n    return (_407 == (-2)) ? fa_anim_header : _407;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _417 = fa_morph_header();\n    if (_417 < 0)\n    {\n        return;\n    }\n    int param = _417;\n    float4 _426 = fa_pal_texel(param);\n    int _432 = min(int(_426.x), 64);\n    int _436 = int(_426.y);\n    int _441 = max(int(_426.z), 1);\n    int _445 = int(_426.w);\n    int _448 = _445 & 1;\n    int _449 = 1 + _448;\n    int _453 = _449 + ((_445 >> 1) & 1);\n    if (gl_VertexIndex >= _436)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _492;\n    for (int i = 0; i < _432; i++)\n    {\n        int param_1 = (_417 + 1) + (i >> 1);\n        float4 _487 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _492 = _487.xy;\n        }\n        else\n        {\n            _492 = _487.zw;\n        }\n        int _510 = ((int(_492.x) * _436) + gl_VertexIndex) * _453;\n        int param_2 = _510;\n        int param_3 = _441;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _492.y);\n        if (shading)\n        {\n            if (_448 != 0)\n            {\n                int param_4 = _510 + 1;\n                int param_5 = _441;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _492.y);\n            }\n            if ((_445 & 2) != 0)\n            {\n                int param_6 = _510 + _449;\n                int param_7 = _441;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _492.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _569 = tangent;\n    float3 _571 = _569.xyz + dt;\n    tangent.x = _571.x;\n    tangent.y = _571.y;\n    tangent.z = _571.z;\n    bool _585;\n    if (shading)\n    {\n        _585 = int(_404_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _585 = shading;\n    }\n    if (_585)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_445 & 2) != 0)\n        {\n            float4 _601 = tangent;\n            float4 _603 = tangent;\n            float4 _608 = tangent;\n            float3 _610 = _608.xyz * rsqrt(max(dot(_601.xyz, _603.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _610.x;\n            tangent.y = _610.y;\n            tangent.z = _610.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _292 = cross(model[1].xyz, model[2].xyz);\n    float _295 = (dot(model[0].xyz, _292) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _782 = { mul(float4(position, 1.0f), model).xyz, (((_292 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _295, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _295), texcoord0 * _93_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _782;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _199 = _93_fa_stereo.x > 0.5f;\n    int _200;\n    if (_199)\n    {\n        _200 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _200 = gl_InstanceIndex;\n    }\n    bool _213 = asfloat(fa_vs_points.Load4(_200 * 32 + 0)).w < 0.5f;\n    bool _237;\n    if (!_213)\n    {\n        int _225;\n        if (_199)\n        {\n            _225 = gl_InstanceIndex >> 1;\n        }\n        else\n        {\n            _225 = gl_InstanceIndex;\n        }\n        _237 = asfloat(fa_vs_extra.Load(_225 * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _237 = _213;\n    }\n    if (_237)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_200 * 32 + 0)).xyz;\n    int _254;\n    if (_199)\n    {\n        _254 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _254 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_254 * 32 + 16));\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _101 = _93_fa_stereo.x > 0.5f;\n    bool _111;\n    if (_101)\n    {\n        _111 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _111 = _101;\n    }\n    float4x4 _113;\n    if (_111)\n    {\n        _113 = _93_fa_view_proj_r;\n    }\n    else\n    {\n        _113 = _93_fa_view_proj;\n    }\n    return _113;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _130 = _93_fa_retro.x > 0.0f;\n    bool _138;\n    if (_130)\n    {\n        _138 = p.w > 0.0f;\n    }\n    else\n    {\n        _138 = _130;\n    }\n    if (_138)\n    {\n        float2 _151 = float2(_93_fa_retro.x * _93_fa_retro.y, _93_fa_retro.x) * 0.5f;\n        float4 _152 = p;\n        float _155 = p.w;\n        float _166 = p.w;\n        float2 _167 = (floor(((_152.xy / _155.xx) * _151) + 0.5f.xx) / _151) * _166;\n        p.x = _167.x;\n        p.y = _167.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _179;\n    if (_93_fa_retro.z > 0.5f)\n    {\n        _179 = uv * p.w;\n    }\n    else\n    {\n        _179 = uv;\n    }\n    return _179;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _642 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _786 = _642.uv;\n    VertexData param_6 = _642;\n    vertex(param_6);\n    _786 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _671 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _671;\n    float4 param_7 = _671;\n    float4 _674 = fa_retro_snap(param_7);\n    clip = _674;\n    float2 param_8 = _786;\n    float4 param_9 = _674;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_93_fa_stereo.x > 0.5f)\n    {\n        float _693 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _817 = clip;\n        inside = _817.w + (_693 * _817.x);\n        _817.x = (0.5f * _817.x) + ((0.5f * _693) * _817.w);\n        clip = _817;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(_404_fa_skin_info.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = _747_fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_378",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_692",
            "hlsl_register_b_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_879",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2568",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_879",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2568",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _109_fa_view_proj : packoffset(c0);\n    row_major float4x4 _109_fa_light_vp : packoffset(c4);\n    float4 _109_fa_uv_scale : packoffset(c8);\n    float4 _109_fa_time : packoffset(c9);\n    float4 _109_fa_lm_so : packoffset(c10);\n    float4 _109_fa_retro : packoffset(c11);\n    float4 _109_fa_weather : packoffset(c12);\n    float4 _109_fa_weather2 : packoffset(c13);\n    float4 _109_fa_wind_a : packoffset(c14);\n    float4 _109_fa_wind_b : packoffset(c15);\n    row_major float4x4 _109_fa_view_proj_r : packoffset(c16);\n    float4 _109_fa_stereo : packoffset(c20);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _441_fa_skin_info : packoffset(c0);\n    float4 _441_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _1004_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nint fa_morph_header()\n{\n    int _667 = int(_441_fa_skin_info.y);\n    return (_667 == (-2)) ? fa_anim_header : _667;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _677 = fa_morph_header();\n    if (_677 < 0)\n    {\n        return;\n    }\n    int param = _677;\n    float4 _686 = fa_pal_texel(param);\n    int _692 = min(int(_686.x), 64);\n    int _696 = int(_686.y);\n    int _701 = max(int(_686.z), 1);\n    int _705 = int(_686.w);\n    int _708 = _705 & 1;\n    int _709 = 1 + _708;\n    int _713 = _709 + ((_705 >> 1) & 1);\n    if (gl_VertexIndex >= _696)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _752;\n    for (int i = 0; i < _692; i++)\n    {\n        int param_1 = (_677 + 1) + (i >> 1);\n        float4 _747 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _752 = _747.xy;\n        }\n        else\n        {\n            _752 = _747.zw;\n        }\n        int _770 = ((int(_752.x) * _696) + gl_VertexIndex) * _713;\n        int param_2 = _770;\n        int param_3 = _701;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _752.y);\n        if (shading)\n        {\n            if (_708 != 0)\n            {\n                int param_4 = _770 + 1;\n                int param_5 = _701;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _752.y);\n            }\n            if ((_705 & 2) != 0)\n            {\n                int param_6 = _770 + _709;\n                int param_7 = _701;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _752.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _829 = tangent;\n    float3 _831 = _829.xyz + dt;\n    tangent.x = _831.x;\n    tangent.y = _831.y;\n    tangent.z = _831.z;\n    bool _845;\n    if (shading)\n    {\n        _845 = int(_441_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _845 = shading;\n    }\n    if (_845)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_705 & 2) != 0)\n        {\n            float4 _861 = tangent;\n            float4 _863 = tangent;\n            float4 _868 = tangent;\n            float3 _870 = _868.xyz * rsqrt(max(dot(_861.xyz, _863.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _870.x;\n            tangent.y = _870.y;\n            tangent.z = _870.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _407 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _407) & 65535u);\n    return float((weights[i >> 1] >> _407) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_441_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _454 = int(_441_fa_skin_layout.x);\n    if (_454 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _471 = asfloat(weights[i]);\n            int _484 = base + ((int(joints[i]) + ((_471 < 0.0f) ? 256 : 0)) * 3);\n            float _487 = abs(_471);\n            int param = _484;\n            r0 += (fa_pal_texel(param) * _487);\n            int param_1 = _484 + 1;\n            r1 += (fa_pal_texel(param_1) * _487);\n            int param_2 = _484 + 2;\n            r2 += (fa_pal_texel(param_2) * _487);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _454)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _539 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_539 == 0.0f)\n            {\n                break;\n            }\n            int _550 = base + (param_6 * 3);\n            total += _539;\n            int param_7 = _550;\n            r0 += (fa_pal_texel(param_7) * _539);\n            int param_8 = _550 + 1;\n            r1 += (fa_pal_texel(param_8) * _539);\n            int param_9 = _550 + 2;\n            r2 += (fa_pal_texel(param_9) * _539);\n        }\n        if ((_454 < 8) && (total > 0.0f))\n        {\n            float4 _588 = total.xxxx;\n            r0 /= _588;\n            r1 /= _588;\n            r2 /= _588;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _307 = cross(model[1].xyz, model[2].xyz);\n    float _310 = (dot(model[0].xyz, _307) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1052 = { mul(float4(position, 1.0f), model).xyz, (((_307 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _310, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _310), texcoord0 * _109_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1052;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _214 = _109_fa_stereo.x > 0.5f;\n    int _215;\n    if (_214)\n    {\n        _215 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _215 = gl_InstanceIndex;\n    }\n    bool _228 = asfloat(fa_vs_points.Load4(_215 * 32 + 0)).w < 0.5f;\n    bool _252;\n    if (!_228)\n    {\n        int _240;\n        if (_214)\n        {\n            _240 = gl_InstanceIndex >> 1;\n        }\n        else\n        {\n            _240 = gl_InstanceIndex;\n        }\n        _252 = asfloat(fa_vs_extra.Load(_240 * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _252 = _228;\n    }\n    if (_252)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_215 * 32 + 0)).xyz;\n    int _269;\n    if (_214)\n    {\n        _269 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _269 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_269 * 32 + 16));\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _116 = _109_fa_stereo.x > 0.5f;\n    bool _126;\n    if (_116)\n    {\n        _126 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _126 = _116;\n    }\n    float4x4 _128;\n    if (_126)\n    {\n        _128 = _109_fa_view_proj_r;\n    }\n    else\n    {\n        _128 = _109_fa_view_proj;\n    }\n    return _128;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _145 = _109_fa_retro.x > 0.0f;\n    bool _153;\n    if (_145)\n    {\n        _153 = p.w > 0.0f;\n    }\n    else\n    {\n        _153 = _145;\n    }\n    if (_153)\n    {\n        float2 _166 = float2(_109_fa_retro.x * _109_fa_retro.y, _109_fa_retro.x) * 0.5f;\n        float4 _167 = p;\n        float _170 = p.w;\n        float _181 = p.w;\n        float2 _182 = (floor(((_167.xy / _170.xx) * _166) + 0.5f.xx) / _166) * _181;\n        p.x = _182.x;\n        p.y = _182.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _194;\n    if (_109_fa_retro.z > 0.5f)\n    {\n        _194 = uv * p.w;\n    }\n    else\n    {\n        _194 = uv;\n    }\n    return _194;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _902 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _1056 = _902.uv;\n    VertexData param_6 = _902;\n    vertex(param_6);\n    _1056 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _931 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _931;\n    float4 param_7 = _931;\n    float4 _934 = fa_retro_snap(param_7);\n    clip = _934;\n    float2 param_8 = _1056;\n    float4 param_9 = _934;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_109_fa_stereo.x > 0.5f)\n    {\n        float _953 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _1099 = clip;\n        inside = _1099.w + (_953 * _1099.x);\n        _1099.x = (0.5f * _1099.x) + ((0.5f * _953) * _1099.w);\n        clip = _1099;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(_441_fa_skin_info.w);\n    float4x4 _1018 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1018, _1004_fa_base_model);\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_415",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_949",
            "hlsl_register_b_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_879",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2568",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _72_fa_view_proj : packoffset(c0);\n    row_major float4x4 _72_fa_light_vp : packoffset(c4);\n    float4 _72_fa_uv_scale : packoffset(c8);\n    float4 _72_fa_time : packoffset(c9);\n    float4 _72_fa_lm_so : packoffset(c10);\n    float4 _72_fa_retro : packoffset(c11);\n    float4 _72_fa_weather : packoffset(c12);\n    float4 _72_fa_weather2 : packoffset(c13);\n    float4 _72_fa_wind_a : packoffset(c14);\n    float4 _72_fa_wind_b : packoffset(c15);\n    row_major float4x4 _72_fa_view_proj_r : packoffset(c16);\n    float4 _72_fa_stereo : packoffset(c20);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _355_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _355_fa_vel_prev_vp : packoffset(c4);\n    float4 _355_fa_vel_on : packoffset(c8);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _534_fa_base_model : packoffset(c0);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_time_now()\n{\n    return _72_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _277 = cross(model[1].xyz, model[2].xyz);\n    float _280 = (dot(model[0].xyz, _277) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _575 = { mul(float4(position, 1.0f), model).xyz, (((_277 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _280, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _280), texcoord0 * _72_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _575;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _184 = _72_fa_stereo.x > 0.5f;\n    int _186;\n    if (_184)\n    {\n        _186 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _186 = gl_InstanceIndex;\n    }\n    bool _198 = asfloat(fa_vs_points.Load4(_186 * 32 + 0)).w < 0.5f;\n    bool _222;\n    if (!_198)\n    {\n        int _210;\n        if (_184)\n        {\n            _210 = gl_InstanceIndex >> 1;\n        }\n        else\n        {\n            _210 = gl_InstanceIndex;\n        }\n        _222 = asfloat(fa_vs_extra.Load(_210 * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _222 = _198;\n    }\n    if (_222)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_186 * 32 + 0)).xyz;\n    int _239;\n    if (_184)\n    {\n        _239 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _239 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_239 * 32 + 16));\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _81 = _72_fa_stereo.x > 0.5f;\n    bool _91;\n    if (_81)\n    {\n        _91 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _91 = _81;\n    }\n    float4x4 _93;\n    if (_91)\n    {\n        _93 = _72_fa_view_proj_r;\n    }\n    else\n    {\n        _93 = _72_fa_view_proj;\n    }\n    return _93;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _109 = _72_fa_retro.x > 0.0f;\n    bool _117;\n    if (_109)\n    {\n        _117 = p.w > 0.0f;\n    }\n    else\n    {\n        _117 = _109;\n    }\n    if (_117)\n    {\n        float2 _130 = float2(_72_fa_retro.x * _72_fa_retro.y, _72_fa_retro.x) * 0.5f;\n        float4 _131 = p;\n        float _134 = p.w;\n        float _145 = p.w;\n        float2 _146 = (floor(((_131.xy / _134.xx) * _130) + 0.5f.xx) / _130) * _145;\n        p.x = _146.x;\n        p.y = _146.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _158;\n    if (_72_fa_retro.z > 0.5f)\n    {\n        _158 = uv * p.w;\n    }\n    else\n    {\n        _158 = uv;\n    }\n    return _158;\n}\n\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _359;\n    if (has_prev)\n    {\n        _359 = _355_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _359 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _374 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _576 = _374.world_pos;\n    float2 _579 = _374.uv;\n    VertexData param_6 = _374;\n    vertex(param_6);\n    _576 = param_6.world_pos;\n    _579 = param_6.uv;\n    float4 _388 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _406 = mul(_388, fa_view_proj_eye());\n    float4 clip = _406;\n    float4 param_7 = _406;\n    float4 _412 = fa_retro_snap(param_7);\n    clip = _412;\n    float2 param_8 = _579;\n    float4 param_9 = _412;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_576, 1.0f), _72_fa_light_vp).z;\n    fa_pre_r0 = float3(_72_fa_light_vp[0].x, _72_fa_light_vp[1].x, _72_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_72_fa_light_vp[0].y, _72_fa_light_vp[1].y, _72_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_72_fa_light_vp[0].z, _72_fa_light_vp[1].z, _72_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_359)\n    {\n        fa_vtime.x = _355_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_388, _355_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _355_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = _534_fa_base_model;\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = false;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer points : register(t5);\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _666_fa_camera_pos : packoffset(c0);\n    float4 _666_fa_ambient : packoffset(c1);\n    float4 _666_fa_base_color : packoffset(c2);\n    float4 _666_fa_emissive : packoffset(c3);\n    float4 _666_fa_model_emissive : packoffset(c4);\n    float4 _666_fa_pbr : packoffset(c5);\n    float4 _666_fa_maps : packoffset(c6);\n    float4 _666_fa_fog : packoffset(c7);\n    float4 _666_fa_fog_b : packoffset(c8);\n    float4 _666_fa_fog_c : packoffset(c9);\n    float4 _666_fa_counts : packoffset(c10);\n    float4 _666_fa_env_sky : packoffset(c11);\n    float4 _666_fa_env_horizon : packoffset(c12);\n    float4 _666_fa_time : packoffset(c13);\n    float4 _666_fa_cl_vpx : packoffset(c14);\n    float4 _666_fa_cl_vpy : packoffset(c15);\n    float4 _666_fa_cl_vpw : packoffset(c16);\n    float4 _666_fa_cl_fwd : packoffset(c17);\n    float4 _666_fa_cl_grid : packoffset(c18);\n    float4 _666_fa_cl_info : packoffset(c19);\n    float4 _666_fa_layers_a : packoffset(c20);\n    float4 _666_fa_layers_b : packoffset(c21);\n    float4 _666_fa_layers_c : packoffset(c22);\n    float4 _666_fa_layers_d : packoffset(c23);\n    float4 _666_fa_ct_a : packoffset(c24);\n    float4 _666_fa_ct_b : packoffset(c25);\n    float4 _666_fa_ct_vpx : packoffset(c26);\n    float4 _666_fa_ct_vpy : packoffset(c27);\n    float4 _666_fa_ct_vpw : packoffset(c28);\n    float4 _666_fa_ct_fwd : packoffset(c29);\n    float4 _666_fa_tr_a : packoffset(c30);\n    float4 _666_fa_tr_b : packoffset(c31);\n    float4 _666_fa_probe_sh[9] : packoffset(c32);\n    float4 _666_fa_atlas : packoffset(c41);\n    float4 _666_fa_rpa_tile : packoffset(c42);\n    float4 _666_fa_rpa_pos : packoffset(c43);\n    float4 _666_fa_rpa_bx : packoffset(c44);\n    float4 _666_fa_rpa_by : packoffset(c45);\n    float4 _666_fa_rpa_bz : packoffset(c46);\n    float4 _666_fa_rpb_tile : packoffset(c47);\n    float4 _666_fa_rpb_pos : packoffset(c48);\n    float4 _666_fa_rpb_bx : packoffset(c49);\n    float4 _666_fa_rpb_by : packoffset(c50);\n    float4 _666_fa_rpb_bz : packoffset(c51);\n    float4 _666_fa_gi : packoffset(c52);\n    float4 _666_fa_gi_px : packoffset(c53);\n    float4 _666_fa_retro : packoffset(c54);\n    float4 _666_fa_retro_b : packoffset(c55);\n    float4 _666_fa_layers_e : packoffset(c56);\n    float4 _666_fa_layers_f : packoffset(c57);\n    float4 _666_fa_leaf_a : packoffset(c58);\n    float4 _666_fa_leaf_b : packoffset(c59);\n    float4 _666_fa_weather : packoffset(c60);\n    float4 _666_fa_weather2 : packoffset(c61);\n    float4 _666_fa_vt[5] : packoffset(c62);\n    float4 _666_fa_weather3 : packoffset(c67);\n    float4 _666_fa_weather4 : packoffset(c68);\n    float4 _666_fa_camera_pos_r : packoffset(c69);\n    float4 _666_fa_stereo_px : packoffset(c70);\n};\n\nTexture2D<float4> fa_light_tex : register(t6);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _671;\n    if (_666_fa_retro_b.z > 0.5f)\n    {\n        _671 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _671 = uv;\n    }\n    return _671;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _212;\n    if (info.x < 0.0f)\n    {\n        _212 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _212 = info.x;\n    }\n    int _224 = int(_212);\n    int param = _224 + (level >> 1);\n    float4 _231 = fa_vt_texel(param);\n    float2 _236;\n    if ((level & 1) == 0)\n    {\n        _236 = _231.xy;\n    }\n    else\n    {\n        _236 = _231.zw;\n    }\n    float2 _255 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _258 = frac(uv);\n    float2 _273 = min(floor((_258 * _255) * 0.0078125f.xx), ceil(_255 * 0.0078125f.xx) - 1.0f.xx);\n    int _289 = (int(_236.x) + (int(_273.y) * int(_236.y))) + int(_273.x);\n    int param_1 = (_224 + 8) + (_289 >> 2);\n    float4 _298 = fa_vt_texel(param_1);\n    int _302 = _289 & 3;\n    float _306;\n    if (_302 == 0)\n    {\n        _306 = _298.x;\n    }\n    else\n    {\n        float _314;\n        if (_302 == 1)\n        {\n            _314 = _298.y;\n        }\n        else\n        {\n            float _322;\n            if (_302 == 2)\n            {\n                _322 = _298.z;\n            }\n            else\n            {\n                _322 = _298.w;\n            }\n            _314 = _322;\n        }\n        _306 = _314;\n    }\n    float _336 = max(_306 - 1.0f, 0.0f);\n    float _341 = floor(_336 * 0.000244140625f);\n    float _346 = _336 - (_341 * 4096.0f);\n    float _351 = floor(_346 * 0.015625f);\n    float2 _367 = max(floor(info.yz * exp2(-_341)), 1.0f.xx);\n    return float4((((float2(_346 - (_351 * 64.0f), _351) * 136.0f) + 4.0f.xx) + clamp((_258 * _367) - (min(floor(_273 * exp2(float(level) - _341)), ceil(_367 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _367 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _424 = dx * info.yz;\n    float2 _429 = dy * info.yz;\n    float _433 = dot(_424, _424);\n    float _437 = dot(_429, _429);\n    float _459 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _470 = clamp((0.5f * log2(max(max(min(_433, _437), max(_433, _437) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _459);\n    float _473 = floor(_470);\n    weight = _470 - _473;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_473);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_473 + 1.0f, _459));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _500 = dx * tap.zw;\n    float2 _505 = dy * tap.zw;\n    float _513 = max(length(_500), length(_505)) * side;\n    float _517;\n    if (_513 > 4.0f)\n    {\n        _517 = 4.0f / _513;\n    }\n    else\n    {\n        _517 = 1.0f;\n    }\n    return float4(_500 * _517, _505 * _517);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _559 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _565 = min(_559, 128.0f.xx - _559);\n    float3 _580 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _591 = (min(_565.x, _565.y) < 2.0f).xxx;\n    return float4(float3(_591.x ? 0.0f.xxx.x : _580.x, _591.y ? 0.0f.xxx.y : _580.y, _591.z ? 0.0f.xxx.z : _580.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _648 = fa_linear_to_srgb(param);\n        c = _648;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _656 = fa_srgb_to_linear(param_1);\n            c = _656;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _103;\n    if (i.front_facing)\n    {\n        _103 = i.world_normal;\n    }\n    else\n    {\n        _103 = -i.world_normal;\n    }\n    float3 _127 = normalize(i.world_tangent.xyz - (_103 * dot(_103, i.world_tangent.xyz)));\n    float3 _155 = normalize(((_127 * m.x) + ((cross(_103, _127) * i.world_tangent.w) * m.y)) + (_103 * m.z));\n    float3 _158;\n    if (i.front_facing)\n    {\n        _158 = _155;\n    }\n    else\n    {\n        _158 = -_155;\n    }\n    return _158;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _698 = ddx(i.uv);\n    float2 _702 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_666_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _666_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _698;\n        float2 param_3 = _702;\n        float param_4 = _666_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _698;\n        float2 param_9 = _702;\n        float4 param_10 = param_5;\n        float param_11 = _666_fa_vt[0].w;\n        float4 _744 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _698;\n        float2 param_13 = _702;\n        float4 param_14 = param_6;\n        float param_15 = _666_fa_vt[0].w;\n        float4 _755 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _744.xy, _744.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _755.xy, _755.zw), param_7.xxxx);\n        if (_666_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _666_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _666_fa_env_horizon.w);\n    }\n    float param_19 = _666_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _814 = fa_tex_fix(param_21, param_22);\n    float4 _1920 = base_t;\n    _1920.x = _814.x;\n    _1920.y = _814.y;\n    _1920.z = _814.z;\n    base_t = _1920;\n    float4 _828 = (_1920 * _666_fa_base_color) * i.vertex_color;\n    float3 _1852 = i.world_normal;\n    float2 _1875 = 0.0f.xx;\n    if (_666_fa_maps.z > 0.5f)\n    {\n        float2 _850 = ddx(i.uv);\n        float2 _854 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_666_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _666_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _850;\n            float2 param_26 = _854;\n            float param_27 = _666_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _850;\n            float2 param_32 = _854;\n            float4 param_33 = param_28;\n            float param_34 = _666_fa_vt[1].w;\n            float4 _893 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _850;\n            float2 param_36 = _854;\n            float4 param_37 = param_29;\n            float param_38 = _666_fa_vt[1].w;\n            float4 _904 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _893.xy, _893.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _904.xy, _904.zw), param_30.xxxx);\n            if (_666_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _666_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _666_fa_env_horizon.w);\n        }\n        float param_42 = _666_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _963 = fa_tex_fix(param_44, param_45);\n        float3 m = (_963 * 2.0f) - 1.0f.xxx;\n        bool _970 = _666_fa_layers_f.w > 0.5f;\n        bool _977;\n        if (_970)\n        {\n            _977 = _666_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _977 = _970;\n        }\n        if (_977)\n        {\n            _1875 = m.xy;\n        }\n        else\n        {\n            float3 _986 = m;\n            float2 _988 = _986.xy * _666_fa_maps.x;\n            float3 _1929 = _986;\n            _1929.x = _988.x;\n            _1929.y = _988.y;\n            m = _1929;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1929;\n            _1852 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1002 = ddx(i.uv);\n    float2 _1006 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_666_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _666_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1002;\n        float2 param_51 = _1006;\n        float param_52 = _666_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _1002;\n        float2 param_57 = _1006;\n        float4 param_58 = param_53;\n        float param_59 = _666_fa_vt[2].w;\n        float4 _1045 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1002;\n        float2 param_61 = _1006;\n        float4 param_62 = param_54;\n        float param_63 = _666_fa_vt[2].w;\n        float4 _1056 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1045.xy, _1045.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1056.xy, _1056.zw), param_55.xxxx);\n        if (_666_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _666_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _666_fa_env_horizon.w);\n    }\n    float param_67 = _666_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1114 = fa_tex_fix(param_69, param_70);\n    float4 _1933 = mrt;\n    _1933.x = _1114.x;\n    _1933.y = _1114.y;\n    _1933.z = _1114.z;\n    mrt = _1933;\n    float2 _1140 = ddx(i.uv);\n    float2 _1144 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_666_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _666_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1140;\n        float2 param_74 = _1144;\n        float param_75 = _666_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1140;\n        float2 param_80 = _1144;\n        float4 param_81 = param_76;\n        float param_82 = _666_fa_vt[3].w;\n        float4 _1183 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1140;\n        float2 param_84 = _1144;\n        float4 param_85 = param_77;\n        float param_86 = _666_fa_vt[3].w;\n        float4 _1194 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1183.xy, _1183.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1194.xy, _1194.zw), param_78.xxxx);\n        if (_666_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _666_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _666_fa_env_horizon.w);\n    }\n    float param_90 = _666_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1254 = fa_tex_fix(param_92, param_93);\n    float2 _1266 = ddx(i.uv);\n    float2 _1270 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_666_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _666_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1266;\n        float2 param_97 = _1270;\n        float param_98 = _666_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1266;\n        float2 param_103 = _1270;\n        float4 param_104 = param_99;\n        float param_105 = _666_fa_vt[4].w;\n        float4 _1309 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1266;\n        float2 param_107 = _1270;\n        float4 param_108 = param_100;\n        float param_109 = _666_fa_vt[4].w;\n        float4 _1320 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1309.xy, _1309.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1320.xy, _1320.zw), param_101.xxxx);\n        if (_666_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _666_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _666_fa_env_horizon.w);\n    }\n    float param_113 = _666_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1384 = fa_tex_fix(param_115, param_116);\n    float _1857 = _666_fa_layers_a.x;\n    float _1858 = _666_fa_layers_a.y;\n    float _1861 = _666_fa_layers_a.z;\n    float _1860 = _666_fa_layers_b.w;\n    float _1863 = _666_fa_layers_c.x;\n    if (_666_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_666_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1857 *= _1254.y;\n            _1858 *= _1254.z;\n            _1860 *= occ_t.w;\n        }\n        if (_666_fa_layers_c.z > 1.5f)\n        {\n            _1861 *= mrt.x;\n            _1863 *= mrt.w;\n        }\n    }\n    Surface _1902 = { _828.xyz, _828.w, _1852, clamp(_666_fa_pbr.x * _1114.z, 0.0f, 1.0f), clamp(_666_fa_pbr.y * _1114.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_666_fa_maps.y * (_1254.x - 1.0f)), _666_fa_emissive.xyz + (_666_fa_model_emissive.xyz * _1384), _1857, _1858, _666_fa_layers_b.xyz, _1860, _1861, _666_fa_layers_a.w, _1863, _666_fa_layers_c.y, _666_fa_layers_d.xyz, _666_fa_tr_a.x, _666_fa_tr_a.y, _666_fa_tr_b.xyz, _666_fa_tr_a.z, _666_fa_layers_e.x, _666_fa_layers_e.y, _666_fa_layers_e.z, _666_fa_layers_f.xyz, _666_fa_layers_e.w, _1875 };\n    return _1902;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * asfloat(points.Load(28)));\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _1723 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1723 = -_1723;\n    }\n    float2 param = fa_uv;\n    float2 _1552 = fa_retro_uv(param);\n    bool _1560 = _666_fa_stereo_px.x > 0.0f;\n    bool _1568;\n    if (_1560)\n    {\n        _1568 = gl_FragCoord.x >= _666_fa_stereo_px.x;\n    }\n    else\n    {\n        _1568 = _1560;\n    }\n    float4 _1569;\n    if (_1568)\n    {\n        _1569 = _666_fa_camera_pos_r;\n    }\n    else\n    {\n        _1569 = _666_fa_camera_pos;\n    }\n    float3 _1582 = normalize(_1569.xyz - fa_world_pos);\n    SurfaceInput _1736 = { fa_world_pos, _1723, fa_world_tangent, _1552, fa_vertex_color, _1582, gl_FrontFacing };\n    SurfaceInput param_1 = _1736;\n    SurfaceInput _1744 = { fa_world_pos, _1723, fa_world_tangent, _1552, fa_vertex_color, _1582, gl_FrontFacing };\n    SurfaceInput param_2 = _1744;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _1597 = normalize(param_3.normal);\n    float3 _1612 = normalize(float3(dot(fa_pre_r0, _1597), dot(fa_pre_r1, _1597), dot(fa_pre_r2, _1597)));\n    float _1624 = _1612.z;\n    float2 e = _1612.xy / ((abs(_1612.x) + abs(_1612.y)) + abs(_1624)).xx;\n    if (_1624 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _1667 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _1674;\n    if (_1667)\n    {\n        _1674 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _1674 = _1667;\n    }\n    if (_1674)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_666",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _103_fa_view_proj : packoffset(c0);\n    row_major float4x4 _103_fa_light_vp : packoffset(c4);\n    float4 _103_fa_uv_scale : packoffset(c8);\n    float4 _103_fa_time : packoffset(c9);\n    float4 _103_fa_lm_so : packoffset(c10);\n    float4 _103_fa_retro : packoffset(c11);\n    float4 _103_fa_weather : packoffset(c12);\n    float4 _103_fa_weather2 : packoffset(c13);\n    float4 _103_fa_wind_a : packoffset(c14);\n    float4 _103_fa_wind_b : packoffset(c15);\n    row_major float4x4 _103_fa_view_proj_r : packoffset(c16);\n    float4 _103_fa_stereo : packoffset(c20);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _417_fa_skin_info : packoffset(c0);\n    float4 _417_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _648_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _648_fa_vel_prev_vp : packoffset(c4);\n    float4 _648_fa_vel_on : packoffset(c8);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _850_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nint fa_morph_header()\n{\n    int _420 = int(_417_fa_skin_info.y);\n    return (_420 == (-2)) ? fa_anim_header : _420;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _430 = fa_morph_header();\n    if (_430 < 0)\n    {\n        return;\n    }\n    int param = _430;\n    float4 _439 = fa_pal_texel(param);\n    int _445 = min(int(_439.x), 64);\n    int _449 = int(_439.y);\n    int _454 = max(int(_439.z), 1);\n    int _458 = int(_439.w);\n    int _461 = _458 & 1;\n    int _462 = 1 + _461;\n    int _466 = _462 + ((_458 >> 1) & 1);\n    if (gl_VertexIndex >= _449)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _505;\n    for (int i = 0; i < _445; i++)\n    {\n        int param_1 = (_430 + 1) + (i >> 1);\n        float4 _500 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _505 = _500.xy;\n        }\n        else\n        {\n            _505 = _500.zw;\n        }\n        int _523 = ((int(_505.x) * _449) + gl_VertexIndex) * _466;\n        int param_2 = _523;\n        int param_3 = _454;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _505.y);\n        if (shading)\n        {\n            if (_461 != 0)\n            {\n                int param_4 = _523 + 1;\n                int param_5 = _454;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _505.y);\n            }\n            if ((_458 & 2) != 0)\n            {\n                int param_6 = _523 + _462;\n                int param_7 = _454;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _505.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _582 = tangent;\n    float3 _584 = _582.xyz + dt;\n    tangent.x = _584.x;\n    tangent.y = _584.y;\n    tangent.z = _584.z;\n    bool _598;\n    if (shading)\n    {\n        _598 = int(_417_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _598 = shading;\n    }\n    if (_598)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_458 & 2) != 0)\n        {\n            float4 _614 = tangent;\n            float4 _616 = tangent;\n            float4 _621 = tangent;\n            float3 _623 = _621.xyz * rsqrt(max(dot(_614.xyz, _616.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _623.x;\n            tangent.y = _623.y;\n            tangent.z = _623.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _103_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _306 = cross(model[1].xyz, model[2].xyz);\n    float _309 = (dot(model[0].xyz, _306) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _886 = { mul(float4(position, 1.0f), model).xyz, (((_306 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _309, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _309), texcoord0 * _103_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _886;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _214 = _103_fa_stereo.x > 0.5f;\n    int _215;\n    if (_214)\n    {\n        _215 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _215 = gl_InstanceIndex;\n    }\n    bool _227 = asfloat(fa_vs_points.Load4(_215 * 32 + 0)).w < 0.5f;\n    bool _251;\n    if (!_227)\n    {\n        int _239;\n        if (_214)\n        {\n            _239 = gl_InstanceIndex >> 1;\n        }\n        else\n        {\n            _239 = gl_InstanceIndex;\n        }\n        _251 = asfloat(fa_vs_extra.Load(_239 * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _251 = _227;\n    }\n    if (_251)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_215 * 32 + 0)).xyz;\n    int _268;\n    if (_214)\n    {\n        _268 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _268 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_268 * 32 + 16));\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _111 = _103_fa_stereo.x > 0.5f;\n    bool _121;\n    if (_111)\n    {\n        _121 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _121 = _111;\n    }\n    float4x4 _123;\n    if (_121)\n    {\n        _123 = _103_fa_view_proj_r;\n    }\n    else\n    {\n        _123 = _103_fa_view_proj;\n    }\n    return _123;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _139 = _103_fa_retro.x > 0.0f;\n    bool _147;\n    if (_139)\n    {\n        _147 = p.w > 0.0f;\n    }\n    else\n    {\n        _147 = _139;\n    }\n    if (_147)\n    {\n        float2 _160 = float2(_103_fa_retro.x * _103_fa_retro.y, _103_fa_retro.x) * 0.5f;\n        float4 _161 = p;\n        float _164 = p.w;\n        float _175 = p.w;\n        float2 _176 = (floor(((_161.xy / _164.xx) * _160) + 0.5f.xx) / _160) * _175;\n        p.x = _176.x;\n        p.y = _176.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _188;\n    if (_103_fa_retro.z > 0.5f)\n    {\n        _188 = uv * p.w;\n    }\n    else\n    {\n        _188 = uv;\n    }\n    return _188;\n}\n\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _652;\n    if (has_prev)\n    {\n        _652 = _648_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _652 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _667 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _887 = _667.world_pos;\n    float2 _890 = _667.uv;\n    VertexData param_6 = _667;\n    vertex(param_6);\n    _887 = param_6.world_pos;\n    _890 = param_6.uv;\n    float4 _681 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _699 = mul(_681, fa_view_proj_eye());\n    float4 clip = _699;\n    float4 param_7 = _699;\n    float4 _705 = fa_retro_snap(param_7);\n    clip = _705;\n    float2 param_8 = _890;\n    float4 param_9 = _705;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_887, 1.0f), _103_fa_light_vp).z;\n    fa_pre_r0 = float3(_103_fa_light_vp[0].x, _103_fa_light_vp[1].x, _103_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_103_fa_light_vp[0].y, _103_fa_light_vp[1].y, _103_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_103_fa_light_vp[0].z, _103_fa_light_vp[1].z, _103_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_652)\n    {\n        fa_vtime.x = _648_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_681, _648_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _648_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(_417_fa_skin_info.w);\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = _850_fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = false;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_392",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_623",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_827",
            "hlsl_register_b_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_666",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_666",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _119_fa_view_proj : packoffset(c0);\n    row_major float4x4 _119_fa_light_vp : packoffset(c4);\n    float4 _119_fa_uv_scale : packoffset(c8);\n    float4 _119_fa_time : packoffset(c9);\n    float4 _119_fa_lm_so : packoffset(c10);\n    float4 _119_fa_retro : packoffset(c11);\n    float4 _119_fa_weather : packoffset(c12);\n    float4 _119_fa_weather2 : packoffset(c13);\n    float4 _119_fa_wind_a : packoffset(c14);\n    float4 _119_fa_wind_b : packoffset(c15);\n    row_major float4x4 _119_fa_view_proj_r : packoffset(c16);\n    float4 _119_fa_stereo : packoffset(c20);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _454_fa_skin_info : packoffset(c0);\n    float4 _454_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _907_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _907_fa_vel_prev_vp : packoffset(c4);\n    float4 _907_fa_vel_on : packoffset(c8);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _1101_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nint fa_morph_header()\n{\n    int _679 = int(_454_fa_skin_info.y);\n    return (_679 == (-2)) ? fa_anim_header : _679;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _689 = fa_morph_header();\n    if (_689 < 0)\n    {\n        return;\n    }\n    int param = _689;\n    float4 _698 = fa_pal_texel(param);\n    int _704 = min(int(_698.x), 64);\n    int _708 = int(_698.y);\n    int _713 = max(int(_698.z), 1);\n    int _717 = int(_698.w);\n    int _720 = _717 & 1;\n    int _721 = 1 + _720;\n    int _725 = _721 + ((_717 >> 1) & 1);\n    if (gl_VertexIndex >= _708)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _764;\n    for (int i = 0; i < _704; i++)\n    {\n        int param_1 = (_689 + 1) + (i >> 1);\n        float4 _759 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _764 = _759.xy;\n        }\n        else\n        {\n            _764 = _759.zw;\n        }\n        int _782 = ((int(_764.x) * _708) + gl_VertexIndex) * _725;\n        int param_2 = _782;\n        int param_3 = _713;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _764.y);\n        if (shading)\n        {\n            if (_720 != 0)\n            {\n                int param_4 = _782 + 1;\n                int param_5 = _713;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _764.y);\n            }\n            if ((_717 & 2) != 0)\n            {\n                int param_6 = _782 + _721;\n                int param_7 = _713;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _764.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _841 = tangent;\n    float3 _843 = _841.xyz + dt;\n    tangent.x = _843.x;\n    tangent.y = _843.y;\n    tangent.z = _843.z;\n    bool _857;\n    if (shading)\n    {\n        _857 = int(_454_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _857 = shading;\n    }\n    if (_857)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_717 & 2) != 0)\n        {\n            float4 _873 = tangent;\n            float4 _875 = tangent;\n            float4 _880 = tangent;\n            float3 _882 = _880.xyz * rsqrt(max(dot(_873.xyz, _875.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _882.x;\n            tangent.y = _882.y;\n            tangent.z = _882.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _420 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _420) & 65535u);\n    return float((weights[i >> 1] >> _420) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_454_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _466 = int(_454_fa_skin_layout.x);\n    if (_466 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _483 = asfloat(weights[i]);\n            int _496 = base + ((int(joints[i]) + ((_483 < 0.0f) ? 256 : 0)) * 3);\n            float _499 = abs(_483);\n            int param = _496;\n            r0 += (fa_pal_texel(param) * _499);\n            int param_1 = _496 + 1;\n            r1 += (fa_pal_texel(param_1) * _499);\n            int param_2 = _496 + 2;\n            r2 += (fa_pal_texel(param_2) * _499);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _466)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _551 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_551 == 0.0f)\n            {\n                break;\n            }\n            int _562 = base + (param_6 * 3);\n            total += _551;\n            int param_7 = _562;\n            r0 += (fa_pal_texel(param_7) * _551);\n            int param_8 = _562 + 1;\n            r1 += (fa_pal_texel(param_8) * _551);\n            int param_9 = _562 + 2;\n            r2 += (fa_pal_texel(param_9) * _551);\n        }\n        if ((_466 < 8) && (total > 0.0f))\n        {\n            float4 _600 = total.xxxx;\n            r0 /= _600;\n            r1 /= _600;\n            r2 /= _600;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _119_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _321 = cross(model[1].xyz, model[2].xyz);\n    float _324 = (dot(model[0].xyz, _321) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1151 = { mul(float4(position, 1.0f), model).xyz, (((_321 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _324, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _324), texcoord0 * _119_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1151;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _229 = _119_fa_stereo.x > 0.5f;\n    int _230;\n    if (_229)\n    {\n        _230 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _230 = gl_InstanceIndex;\n    }\n    bool _242 = asfloat(fa_vs_points.Load4(_230 * 32 + 0)).w < 0.5f;\n    bool _266;\n    if (!_242)\n    {\n        int _254;\n        if (_229)\n        {\n            _254 = gl_InstanceIndex >> 1;\n        }\n        else\n        {\n            _254 = gl_InstanceIndex;\n        }\n        _266 = asfloat(fa_vs_extra.Load(_254 * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _266 = _242;\n    }\n    if (_266)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_230 * 32 + 0)).xyz;\n    int _283;\n    if (_229)\n    {\n        _283 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _283 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_283 * 32 + 16));\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _126 = _119_fa_stereo.x > 0.5f;\n    bool _136;\n    if (_126)\n    {\n        _136 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _136 = _126;\n    }\n    float4x4 _138;\n    if (_136)\n    {\n        _138 = _119_fa_view_proj_r;\n    }\n    else\n    {\n        _138 = _119_fa_view_proj;\n    }\n    return _138;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _154 = _119_fa_retro.x > 0.0f;\n    bool _162;\n    if (_154)\n    {\n        _162 = p.w > 0.0f;\n    }\n    else\n    {\n        _162 = _154;\n    }\n    if (_162)\n    {\n        float2 _175 = float2(_119_fa_retro.x * _119_fa_retro.y, _119_fa_retro.x) * 0.5f;\n        float4 _176 = p;\n        float _179 = p.w;\n        float _190 = p.w;\n        float2 _191 = (floor(((_176.xy / _179.xx) * _175) + 0.5f.xx) / _175) * _190;\n        p.x = _191.x;\n        p.y = _191.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _203;\n    if (_119_fa_retro.z > 0.5f)\n    {\n        _203 = uv * p.w;\n    }\n    else\n    {\n        _203 = uv;\n    }\n    return _203;\n}\n\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _911;\n    if (has_prev)\n    {\n        _911 = _907_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _911 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _926 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1152 = _926.world_pos;\n    float2 _1155 = _926.uv;\n    VertexData param_6 = _926;\n    vertex(param_6);\n    _1152 = param_6.world_pos;\n    _1155 = param_6.uv;\n    float4 _940 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _958 = mul(_940, fa_view_proj_eye());\n    float4 clip = _958;\n    float4 param_7 = _958;\n    float4 _964 = fa_retro_snap(param_7);\n    clip = _964;\n    float2 param_8 = _1155;\n    float4 param_9 = _964;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_1152, 1.0f), _119_fa_light_vp).z;\n    fa_pre_r0 = float3(_119_fa_light_vp[0].x, _119_fa_light_vp[1].x, _119_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_119_fa_light_vp[0].y, _119_fa_light_vp[1].y, _119_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_119_fa_light_vp[0].z, _119_fa_light_vp[1].z, _119_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_911)\n    {\n        fa_vtime.x = _907_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_940, _907_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _907_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(_454_fa_skin_info.w);\n    float4x4 _1115 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1115, _1101_fa_base_model);\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = false;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_429",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_882",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_1078",
            "hlsl_register_b_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_666",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _78_fa_view_proj : packoffset(c0);\n    row_major float4x4 _78_fa_light_vp : packoffset(c4);\n    float4 _78_fa_uv_scale : packoffset(c8);\n    float4 _78_fa_time : packoffset(c9);\n    float4 _78_fa_lm_so : packoffset(c10);\n    float4 _78_fa_retro : packoffset(c11);\n    float4 _78_fa_weather : packoffset(c12);\n    float4 _78_fa_weather2 : packoffset(c13);\n    float4 _78_fa_wind_a : packoffset(c14);\n    float4 _78_fa_wind_b : packoffset(c15);\n    row_major float4x4 _78_fa_view_proj_r : packoffset(c16);\n    float4 _78_fa_stereo : packoffset(c20);\n};\n\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _301_fa_skin_info : packoffset(c0);\n    float4 _301_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _532_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nint fa_morph_header()\n{\n    int _304 = int(_301_fa_skin_info.y);\n    return (_304 == (-2)) ? fa_anim_header : _304;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _314 = fa_morph_header();\n    if (_314 < 0)\n    {\n        return;\n    }\n    int param = _314;\n    float4 _323 = fa_pal_texel(param);\n    int _329 = min(int(_323.x), 64);\n    int _333 = int(_323.y);\n    int _338 = max(int(_323.z), 1);\n    int _342 = int(_323.w);\n    int _345 = _342 & 1;\n    int _346 = 1 + _345;\n    int _350 = _346 + ((_342 >> 1) & 1);\n    if (gl_VertexIndex >= _333)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _389;\n    for (int i = 0; i < _329; i++)\n    {\n        int param_1 = (_314 + 1) + (i >> 1);\n        float4 _384 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _389 = _384.xy;\n        }\n        else\n        {\n            _389 = _384.zw;\n        }\n        int _407 = ((int(_389.x) * _333) + gl_VertexIndex) * _350;\n        int param_2 = _407;\n        int param_3 = _338;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _389.y);\n        if (shading)\n        {\n            if (_345 != 0)\n            {\n                int param_4 = _407 + 1;\n                int param_5 = _338;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _389.y);\n            }\n            if ((_342 & 2) != 0)\n            {\n                int param_6 = _407 + _346;\n                int param_7 = _338;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _389.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _466 = tangent;\n    float3 _468 = _466.xyz + dt;\n    tangent.x = _468.x;\n    tangent.y = _468.y;\n    tangent.z = _468.z;\n    bool _482;\n    if (shading)\n    {\n        _482 = int(_301_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _482 = shading;\n    }\n    if (_482)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_342 & 2) != 0)\n        {\n            float4 _498 = tangent;\n            float4 _500 = tangent;\n            float4 _505 = tangent;\n            float3 _507 = _505.xyz * rsqrt(max(dot(_498.xyz, _500.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _507.x;\n            tangent.y = _507.y;\n            tangent.z = _507.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _184 = cross(model[1].xyz, model[2].xyz);\n    float _188 = (dot(model[0].xyz, _184) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _635 = { mul(float4(position, 1.0f), model).xyz, (((_184 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _188, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _188), texcoord0 * _78_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _635;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _86 = _78_fa_stereo.x > 0.5f;\n    int _87;\n    if (_86)\n    {\n        _87 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _87 = gl_InstanceIndex;\n    }\n    bool _105 = asfloat(fa_vs_points.Load4(_87 * 32 + 0)).w < 0.5f;\n    bool _129;\n    if (!_105)\n    {\n        int _117;\n        if (_86)\n        {\n            _117 = gl_InstanceIndex >> 1;\n        }\n        else\n        {\n            _117 = gl_InstanceIndex;\n        }\n        _129 = asfloat(fa_vs_extra.Load(_117 * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _129 = _105;\n    }\n    if (_129)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_87 * 32 + 0)).xyz;\n    int _146;\n    if (_86)\n    {\n        _146 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _146 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_146 * 32 + 16));\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(_301_fa_skin_info.w);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param = p;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    float4x4 param_3 = _532_fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _78_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "inst_name": "_301",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_532",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _94_fa_view_proj : packoffset(c0);\n    row_major float4x4 _94_fa_light_vp : packoffset(c4);\n    float4 _94_fa_uv_scale : packoffset(c8);\n    float4 _94_fa_time : packoffset(c9);\n    float4 _94_fa_lm_so : packoffset(c10);\n    float4 _94_fa_retro : packoffset(c11);\n    float4 _94_fa_weather : packoffset(c12);\n    float4 _94_fa_weather2 : packoffset(c13);\n    float4 _94_fa_wind_a : packoffset(c14);\n    float4 _94_fa_wind_b : packoffset(c15);\n    row_major float4x4 _94_fa_view_proj_r : packoffset(c16);\n    float4 _94_fa_stereo : packoffset(c20);\n};\n\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _338_fa_skin_info : packoffset(c0);\n    float4 _338_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _789_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _304 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _304) & 65535u);\n    return float((weights[i >> 1] >> _304) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_338_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _351 = int(_338_fa_skin_layout.x);\n    if (_351 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _368 = asfloat(weights[i]);\n            int _381 = base + ((int(joints[i]) + ((_368 < 0.0f) ? 256 : 0)) * 3);\n            float _384 = abs(_368);\n            int param = _381;\n            r0 += (fa_pal_texel(param) * _384);\n            int param_1 = _381 + 1;\n            r1 += (fa_pal_texel(param_1) * _384);\n            int param_2 = _381 + 2;\n            r2 += (fa_pal_texel(param_2) * _384);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _351)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _436 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_436 == 0.0f)\n            {\n                break;\n            }\n            int _447 = base + (param_6 * 3);\n            total += _436;\n            int param_7 = _447;\n            r0 += (fa_pal_texel(param_7) * _436);\n            int param_8 = _447 + 1;\n            r1 += (fa_pal_texel(param_8) * _436);\n            int param_9 = _447 + 2;\n            r2 += (fa_pal_texel(param_9) * _436);\n        }\n        if ((_351 < 8) && (total > 0.0f))\n        {\n            float4 _485 = total.xxxx;\n            r0 /= _485;\n            r1 /= _485;\n            r2 /= _485;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nint fa_morph_header()\n{\n    int _564 = int(_338_fa_skin_info.y);\n    return (_564 == (-2)) ? fa_anim_header : _564;\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _574 = fa_morph_header();\n    if (_574 < 0)\n    {\n        return;\n    }\n    int param = _574;\n    float4 _583 = fa_pal_texel(param);\n    int _589 = min(int(_583.x), 64);\n    int _593 = int(_583.y);\n    int _598 = max(int(_583.z), 1);\n    int _602 = int(_583.w);\n    int _605 = _602 & 1;\n    int _606 = 1 + _605;\n    int _610 = _606 + ((_602 >> 1) & 1);\n    if (gl_VertexIndex >= _593)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _649;\n    for (int i = 0; i < _589; i++)\n    {\n        int param_1 = (_574 + 1) + (i >> 1);\n        float4 _644 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _649 = _644.xy;\n        }\n        else\n        {\n            _649 = _644.zw;\n        }\n        int _667 = ((int(_649.x) * _593) + gl_VertexIndex) * _610;\n        int param_2 = _667;\n        int param_3 = _598;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _649.y);\n        if (shading)\n        {\n            if (_605 != 0)\n            {\n                int param_4 = _667 + 1;\n                int param_5 = _598;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _649.y);\n            }\n            if ((_602 & 2) != 0)\n            {\n                int param_6 = _667 + _606;\n                int param_7 = _598;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _649.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _726 = tangent;\n    float3 _728 = _726.xyz + dt;\n    tangent.x = _728.x;\n    tangent.y = _728.y;\n    tangent.z = _728.z;\n    bool _742;\n    if (shading)\n    {\n        _742 = int(_338_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _742 = shading;\n    }\n    if (_742)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_602 & 2) != 0)\n        {\n            float4 _758 = tangent;\n            float4 _760 = tangent;\n            float4 _765 = tangent;\n            float3 _767 = _765.xyz * rsqrt(max(dot(_758.xyz, _760.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _767.x;\n            tangent.y = _767.y;\n            tangent.z = _767.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _199 = cross(model[1].xyz, model[2].xyz);\n    float _203 = (dot(model[0].xyz, _199) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _905 = { mul(float4(position, 1.0f), model).xyz, (((_199 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _203, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _203), texcoord0 * _94_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _905;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _101 = _94_fa_stereo.x > 0.5f;\n    int _102;\n    if (_101)\n    {\n        _102 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _102 = gl_InstanceIndex;\n    }\n    bool _120 = asfloat(fa_vs_points.Load4(_102 * 32 + 0)).w < 0.5f;\n    bool _144;\n    if (!_120)\n    {\n        int _132;\n        if (_101)\n        {\n            _132 = gl_InstanceIndex >> 1;\n        }\n        else\n        {\n            _132 = gl_InstanceIndex;\n        }\n        _144 = asfloat(fa_vs_extra.Load(_132 * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _144 = _120;\n    }\n    if (_144)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(_102 * 32 + 0)).xyz;\n    int _161;\n    if (_101)\n    {\n        _161 = gl_InstanceIndex >> 1;\n    }\n    else\n    {\n        _161 = gl_InstanceIndex;\n    }\n    v.color = asfloat(fa_vs_points.Load4(_161 * 32 + 16));\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(_338_fa_skin_info.w);\n    float4x4 _804 = fa_skin_matrix(param, param_1, param_2);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param_3 = p;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    float4x4 param_6 = mul(_804, _789_fa_base_model);\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mul(float4(param_12.world_pos, 1.0f), _94_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "inst_name": "_338",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_789",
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
