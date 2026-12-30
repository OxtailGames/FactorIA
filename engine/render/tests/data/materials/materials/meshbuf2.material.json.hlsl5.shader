{
  "format": "factoria.shader/1",
  "engine": "0.79.0",
  "template": "b08eda4ce4e93a2ecd4b2179d3374bcce0a0ff7afcab0ef3c778db4304328105",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstatic const float _5022[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _715_fa_camera_pos : packoffset(c0);\n    float4 _715_fa_ambient : packoffset(c1);\n    float4 _715_fa_base_color : packoffset(c2);\n    float4 _715_fa_emissive : packoffset(c3);\n    float4 _715_fa_model_emissive : packoffset(c4);\n    float4 _715_fa_pbr : packoffset(c5);\n    float4 _715_fa_maps : packoffset(c6);\n    float4 _715_fa_fog : packoffset(c7);\n    float4 _715_fa_fog_b : packoffset(c8);\n    float4 _715_fa_fog_c : packoffset(c9);\n    float4 _715_fa_counts : packoffset(c10);\n    float4 _715_fa_env_sky : packoffset(c11);\n    float4 _715_fa_env_horizon : packoffset(c12);\n    float4 _715_fa_time : packoffset(c13);\n    float4 _715_fa_cl_vpx : packoffset(c14);\n    float4 _715_fa_cl_vpy : packoffset(c15);\n    float4 _715_fa_cl_vpw : packoffset(c16);\n    float4 _715_fa_cl_fwd : packoffset(c17);\n    float4 _715_fa_cl_grid : packoffset(c18);\n    float4 _715_fa_cl_info : packoffset(c19);\n    float4 _715_fa_layers_a : packoffset(c20);\n    float4 _715_fa_layers_b : packoffset(c21);\n    float4 _715_fa_layers_c : packoffset(c22);\n    float4 _715_fa_layers_d : packoffset(c23);\n    float4 _715_fa_ct_a : packoffset(c24);\n    float4 _715_fa_ct_b : packoffset(c25);\n    float4 _715_fa_ct_vpx : packoffset(c26);\n    float4 _715_fa_ct_vpy : packoffset(c27);\n    float4 _715_fa_ct_vpw : packoffset(c28);\n    float4 _715_fa_ct_fwd : packoffset(c29);\n    float4 _715_fa_tr_a : packoffset(c30);\n    float4 _715_fa_tr_b : packoffset(c31);\n    float4 _715_fa_probe_sh[9] : packoffset(c32);\n    float4 _715_fa_atlas : packoffset(c41);\n    float4 _715_fa_rpa_tile : packoffset(c42);\n    float4 _715_fa_rpa_pos : packoffset(c43);\n    float4 _715_fa_rpa_bx : packoffset(c44);\n    float4 _715_fa_rpa_by : packoffset(c45);\n    float4 _715_fa_rpa_bz : packoffset(c46);\n    float4 _715_fa_rpb_tile : packoffset(c47);\n    float4 _715_fa_rpb_pos : packoffset(c48);\n    float4 _715_fa_rpb_bx : packoffset(c49);\n    float4 _715_fa_rpb_by : packoffset(c50);\n    float4 _715_fa_rpb_bz : packoffset(c51);\n    float4 _715_fa_gi : packoffset(c52);\n    float4 _715_fa_gi_px : packoffset(c53);\n    float4 _715_fa_retro : packoffset(c54);\n    float4 _715_fa_retro_b : packoffset(c55);\n    float4 _715_fa_layers_e : packoffset(c56);\n    float4 _715_fa_layers_f : packoffset(c57);\n    float4 _715_fa_leaf_a : packoffset(c58);\n    float4 _715_fa_leaf_b : packoffset(c59);\n    float4 _715_fa_weather : packoffset(c60);\n    float4 _715_fa_weather2 : packoffset(c61);\n    float4 _715_fa_weather3 : packoffset(c62);\n    float4 _715_fa_weather4 : packoffset(c63);\n    float4 _715_fa_camera_pos_r : packoffset(c64);\n    float4 _715_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2412_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2412_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2412_fa_shadow_info[4] : packoffset(c20);\n    float4 _2412_fa_shadow_split : packoffset(c24);\n    float4 _2412_fa_shadow_cfg : packoffset(c25);\n    float4 _2412_fa_shadow_bias : packoffset(c26);\n    float4 _2412_fa_shadow_eye : packoffset(c27);\n    float4 _2412_fa_shadow_fwd : packoffset(c28);\n    float4 _2412_fa_shadow_lcfg : packoffset(c29);\n};\n\nByteAddressBuffer points : register(t7);\nTexture2D<float4> fa_light_tex : register(t8);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t9);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t11);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t12);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t10);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_water_see;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8246;\n    if (_715_fa_retro_b.z > 0.5f)\n    {\n        _8246 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8246 = uv;\n    }\n    return _8246;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1676 = _715_fa_cl_info.x < 0.0f;\n    bool _1683;\n    if (!_1676)\n    {\n        _1683 = _715_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1683 = _1676;\n    }\n    bool _1691;\n    if (!_1683)\n    {\n        _1691 = _715_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1691 = _1683;\n    }\n    bool _1698;\n    if (!_1691)\n    {\n        _1698 = _715_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1698 = _1691;\n    }\n    bool _1705;\n    if (!_1698)\n    {\n        _1705 = _715_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1705 = _1698;\n    }\n    if (_1705)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1715 = float4(world_pos, 1.0f);\n    float _1721 = dot(_715_fa_cl_vpw, _1715);\n    if (!(_1721 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1743 = float2(dot(_715_fa_cl_vpx, _1715), dot(_715_fa_cl_vpy, _1715)) / _1721.xx;\n    int _1747 = int(_715_fa_cl_grid.x);\n    int _1751 = int(_715_fa_cl_grid.y);\n    int param = (int(_715_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_715_fa_cl_fwd.xyz, world_pos) + _715_fa_cl_fwd.w, _715_fa_cl_grid.w) / _715_fa_cl_grid.w) * _715_fa_cl_grid.z)), 0, int(_715_fa_cl_info.y) - 1) * _1751) + clamp(int(floor(((_1743.y * 0.5f) + 0.5f) * _715_fa_cl_grid.y)), 0, _1751 - 1)) * _1747)) + clamp(int(floor(((_1743.x * 0.5f) + 0.5f) * _715_fa_cl_grid.x)), 0, _1747 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1827 = fa_cluster_texel(param);\n    return int2(int(_1827.x), int(_1827.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _6990 = dot(_715_fa_ct_fwd.xyz, world_pos) + _715_fa_ct_fwd.w;\n    float _6993 = fwidth(_6990);\n    bool _6996 = _715_fa_ct_b.y > 0.5f;\n    bool _7003;\n    if (!_6996)\n    {\n        _7003 = _715_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7003 = _6996;\n    }\n    if (_7003)\n    {\n        fa_rt_slope = min(1.5f * _6993, 0.100000001490116119384765625f * _6990);\n    }\n    fa_cl_ndir = int(_715_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7019 = fa_cluster_lookup(param);\n    fa_cl_slot = _7019.x;\n    fa_cl_local = _7019.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8230 = fa_linear_to_srgb(param);\n        c = _8230;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8238 = fa_srgb_to_linear(param_1);\n            c = _8238;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _598;\n    if (i.front_facing)\n    {\n        _598 = i.world_normal;\n    }\n    else\n    {\n        _598 = -i.world_normal;\n    }\n    float3 _622 = normalize(i.world_tangent.xyz - (_598 * dot(_598, i.world_tangent.xyz)));\n    float3 _649 = normalize(((_622 * m.x) + ((cross(_598, _622) * i.world_tangent.w) * m.y)) + (_598 * m.z));\n    float3 _652;\n    if (i.front_facing)\n    {\n        _652 = _649;\n    }\n    else\n    {\n        _652 = -_649;\n    }\n    return _652;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _715_fa_env_horizon.w);\n    float param = _715_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8392 = fa_tex_fix(param_2, param_3);\n    float4 _11818 = base_t;\n    _11818.x = _8392.x;\n    _11818.y = _8392.y;\n    _11818.z = _8392.z;\n    base_t = _11818;\n    float4 _8406 = (_11818 * _715_fa_base_color) * i.vertex_color;\n    float3 _11543 = i.world_normal;\n    float2 _11566 = 0.0f.xx;\n    if (_715_fa_maps.z > 0.5f)\n    {\n        float param_4 = _715_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _715_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8441 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8441 * 2.0f) - 1.0f.xxx;\n        bool _8448 = _715_fa_layers_f.w > 0.5f;\n        bool _8455;\n        if (_8448)\n        {\n            _8455 = _715_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8455 = _8448;\n        }\n        if (_8455)\n        {\n            _11566 = m.xy;\n        }\n        else\n        {\n            float3 _8464 = m;\n            float2 _8466 = _8464.xy * _715_fa_maps.x;\n            float3 _11826 = _8464;\n            _11826.x = _8466.x;\n            _11826.y = _8466.y;\n            m = _11826;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _11826;\n            _11543 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _715_fa_env_horizon.w);\n    float param_10 = _715_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8496 = fa_tex_fix(param_12, param_13);\n    float4 _11829 = mrt;\n    _11829.x = _8496.x;\n    _11829.y = _8496.y;\n    _11829.z = _8496.z;\n    mrt = _11829;\n    float4 _8526 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _715_fa_env_horizon.w);\n    float param_14 = _715_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _8526.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8537 = fa_tex_fix(param_16, param_17);\n    float param_18 = _715_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _715_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8569 = fa_tex_fix(param_20, param_21);\n    float _11548 = _715_fa_layers_a.x;\n    float _11549 = _715_fa_layers_a.y;\n    float _11552 = _715_fa_layers_a.z;\n    float _11551 = _715_fa_layers_b.w;\n    float _11554 = _715_fa_layers_c.x;\n    if (_715_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_715_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _11548 *= _8537.y;\n            _11549 *= _8537.z;\n            _11551 *= _8526.w;\n        }\n        if (_715_fa_layers_c.z > 1.5f)\n        {\n            _11552 *= mrt.x;\n            _11554 *= mrt.w;\n        }\n    }\n    Surface _11593 = { _8406.xyz, _8406.w, _11543, clamp(_715_fa_pbr.x * _8496.z, 0.0f, 1.0f), clamp(_715_fa_pbr.y * _8496.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_715_fa_maps.y * (_8537.x - 1.0f)), _715_fa_emissive.xyz + (_715_fa_model_emissive.xyz * _8569), _11548, _11549, _715_fa_layers_b.xyz, _11551, _11552, _715_fa_layers_a.w, _11554, _715_fa_layers_c.y, _715_fa_layers_d.xyz, _715_fa_tr_a.x, _715_fa_tr_a.y, _715_fa_tr_b.xyz, _715_fa_tr_a.z, _715_fa_layers_e.x, _715_fa_layers_e.y, _715_fa_layers_e.z, _715_fa_layers_f.xyz, _715_fa_layers_e.w, _11566 };\n    return _11593;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * asfloat(points.Load(28)));\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1907 = rect.zw - rect.xy;\n    float2 _1911 = _1907 * atlas;\n    float2 _1915 = ddx * _1911;\n    float2 _1919 = ddy * _1911;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1907), clamp(0.5f * log2(max(max(dot(_1915, _1915), dot(_1919, _1919)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1952 = _715_fa_counts.y < 0.5f;\n    bool _1959;\n    if (!_1952)\n    {\n        _1959 = _715_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1959 = _1952;\n    }\n    if (_1959)\n    {\n        return;\n    }\n    float3 _1965 = ddx(world_pos);\n    float3 _1968 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1972 = fa_cluster_texel(param);\n    int _1976 = int(_1972.w);\n    if (_1976 < 1)\n    {\n        return;\n    }\n    int _1986 = int(_715_fa_counts.y + 0.5f);\n    int param_1 = _1986;\n    float4 _1990 = fa_light_texel(param_1);\n    float2 _1993 = _1990.yz;\n    int _1997 = int(_1990.w);\n    int param_2 = _1986 + 1;\n    float4 _2002 = fa_light_texel(param_2);\n    float _2003 = _2002.x;\n    int _2009 = int(_715_fa_counts.w + 0.5f) - 1;\n    int _2013 = int(_1972.z);\n    float3 _2278;\n    for (int k = 0; k < _1976; k++)\n    {\n        int _2026 = _2013 + k;\n        int param_3 = _1997 + (_2026 >> 2);\n        int _2043 = (_1986 + 2) + (int(fa_light_texel(param_3)[_2026 & 3]) * 7);\n        int param_4 = _2043 + 6;\n        float4 _2048 = fa_light_texel(param_4);\n        if (((int(_2048.w + 0.5f) >> _2009) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2043;\n        float4 _2063 = fa_light_texel(param_5);\n        int param_6 = _2043 + 1;\n        float4 _2068 = fa_light_texel(param_6);\n        int param_7 = _2043 + 2;\n        float4 _2073 = fa_light_texel(param_7);\n        float3 _2076 = _2063.xyz;\n        float _2081 = dot(_2076, world_pos) + _2063.w;\n        float3 _2083 = _2068.xyz;\n        float _2088 = dot(_2083, world_pos) + _2068.w;\n        float3 _2090 = _2073.xyz;\n        float _2095 = dot(_2090, world_pos) + _2073.w;\n        bool _2100 = abs(_2081) > 0.5f;\n        bool _2108;\n        if (!_2100)\n        {\n            _2108 = abs(_2088) > 0.5f;\n        }\n        else\n        {\n            _2108 = _2100;\n        }\n        bool _2116;\n        if (!_2108)\n        {\n            _2116 = abs(_2095) > 0.5f;\n        }\n        else\n        {\n            _2116 = _2108;\n        }\n        if (_2116)\n        {\n            continue;\n        }\n        float _2131 = clamp(dot(geo_normal, normalize(_2090)) * _2048.z, 0.0f, 1.0f);\n        if (_2131 <= 0.0f)\n        {\n            continue;\n        }\n        float _2151 = (clamp((0.5f - abs(_2095)) * 10.0f, 0.0f, 1.0f) * _2131) * _2048.x;\n        float2 _2159 = float2(_2081 + 0.5f, 0.5f - _2088);\n        float2 _2169 = float2(dot(_2076, _1965), dot(_2083, _1965));\n        float2 _2179 = float2(dot(_2076, _1968), dot(_2083, _1968));\n        int param_8 = _2043 + 5;\n        float4 _2184 = fa_light_texel(param_8);\n        int param_9 = _2043 + 3;\n        float4 _2189 = fa_light_texel(param_9);\n        int param_10 = _2043 + 4;\n        float4 _2194 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2184.xyz;\n        bool _2204 = _2189.z > _2189.x;\n        if (_2204)\n        {\n            float4 param_11 = _2189;\n            float2 param_12 = _2159;\n            float2 param_13 = _1993;\n            float2 param_14 = _2169;\n            float2 param_15 = _2179;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2003 > 0.5f) && (_2003 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2230 = fa_dc_to_linear(param_16);\n                float4 _11644 = tx;\n                _11644.x = _2230.x;\n                _11644.y = _2230.y;\n                _11644.z = _2230.z;\n                tx = _11644;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2151 * tex_a) * _2184.w, 0.0f, 1.0f).xxx);\n        if (_2194.z > _2194.x)\n        {\n            float4 param_17 = _2194;\n            float2 param_18 = _2159;\n            float2 param_19 = _1993;\n            float2 param_20 = _2169;\n            float2 param_21 = _2179;\n            float4 _2274 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2003 > 1.5f)\n            {\n                float3 param_22 = _2274.xyz;\n                float3 _2284 = fa_dc_to_srgb(param_22);\n                _2278 = _2284;\n            }\n            else\n            {\n                _2278 = _2274.xyz;\n            }\n            float3 _2293 = (_2278 * 2.0f) - 1.0f.xxx;\n            float2 _2298 = _2293.xy * _2048.y;\n            float3 _2320 = (normalize(_2076) * _2298.x) + (normalize(_2083) * _2298.y);\n            float3 _2323 = normalize(normal);\n            normal = normalize(lerp(_2323, normalize((_2323 * max(_2293.z, 0.0500000007450580596923828125f)) + (_2320 - (_2323 * dot(_2323, _2320)))), clamp(_2151 * (_2204 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _8898 = ix < org.x;\n    bool _8907;\n    if (!_8898)\n    {\n        _8907 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8907 = _8898;\n    }\n    bool _8915;\n    if (!_8907)\n    {\n        _8915 = iz < org.y;\n    }\n    else\n    {\n        _8915 = _8907;\n    }\n    bool _8924;\n    if (!_8915)\n    {\n        _8924 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8924 = _8915;\n    }\n    if (_8924)\n    {\n        return 0.0f;\n    }\n    int _8934 = ((ix & 31) * 32) + (iz & 31);\n    int _8939 = base + (_8934 >> 2);\n    float4 _8950 = fa_light_tex.Load(int3(int2(_8939 & 1023, _8939 >> 10), 0));\n    int _8953 = _8934 & 3;\n    float _8957;\n    if (_8953 == 0)\n    {\n        _8957 = _8950.x;\n    }\n    else\n    {\n        float _8965;\n        if (_8953 == 1)\n        {\n            _8965 = _8950.y;\n        }\n        else\n        {\n            float _8973;\n            if (_8953 == 2)\n            {\n                _8973 = _8950.z;\n            }\n            else\n            {\n                _8973 = _8950.w;\n            }\n            _8965 = _8973;\n        }\n        _8957 = _8965;\n    }\n    return float(y < (_8957 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_715_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _9003 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _9008 = _9003.xz - 0.5f.xx;\n    float2 _9011 = floor(_9008);\n    float2 _9015 = _9008 - _9011;\n    int _9019 = int(_9011.x);\n    int _9023 = int(_9011.y);\n    int _9027 = int(_715_fa_weather3.x);\n    int2 _9035 = int2(int(_715_fa_weather3.y), int(_715_fa_weather3.z));\n    int param = _9019;\n    int param_1 = _9023;\n    float _9043 = _9003.y;\n    float param_2 = _9043;\n    int param_3 = _9027;\n    int2 param_4 = _9035;\n    int _9051 = _9019 + 1;\n    int param_5 = _9051;\n    int param_6 = _9023;\n    float param_7 = _9043;\n    int param_8 = _9027;\n    int2 param_9 = _9035;\n    int _9065 = _9023 + 1;\n    int param_10 = _9019;\n    int param_11 = _9065;\n    float param_12 = _9043;\n    int param_13 = _9027;\n    int2 param_14 = _9035;\n    int param_15 = _9051;\n    int param_16 = _9065;\n    float param_17 = _9043;\n    int param_18 = _9027;\n    int2 param_19 = _9035;\n    float _9095 = _9015.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9095), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9095), _9015.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _715_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _8685 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _8695 = _8685 + dot(_8685, _8685.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_8695.x + _8695.y) * _8695.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _8709 = floor(p);\n    float2 _8712 = frac(p);\n    float2 _8720 = (_8712 * _8712) * (3.0f.xx - (_8712 * 2.0f));\n    float2 _8725 = mod(_8709, period.xx);\n    float2 _8732 = mod(_8709 + 1.0f.xx, period.xx);\n    float2 param = _8725;\n    float2 param_1 = float2(_8732.x, _8725.y);\n    float _8744 = _8720.x;\n    float2 param_2 = float2(_8725.x, _8732.y);\n    float2 param_3 = _8732;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _8744), lerp(fa_hash21(param_2), fa_hash21(param_3), _8744), _8720.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _8787 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_8787 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _8795 = xz * 3.0f;\n    float2 _8801 = mod(floor(_8795), 3840.0f.xx);\n    float2 param = _8801 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _8819 = frac(_8795) - 0.5f.xx;\n    float2 param_1 = _8801 + 3.0f.xx;\n    float2 param_2 = _8801 + 29.0f.xx;\n    float2 _8837 = _8819 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _8801 + 17.0f.xx;\n    float _8849 = frac((_715_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _8852 = length(_8837);\n    float _8857 = _8852 - (_8849 * 0.3499999940395355224609375f);\n    return (_8837 / max(_8852, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_8857 * 70.0f) * (((1.0f - _8849) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_8857)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_8819.x), abs(_8819.y))))) * _8787);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _9111 = clamp(_715_fa_weather.x, 0.0f, 1.0f);\n    float wet = _9111;\n    float _9115 = clamp(_715_fa_weather.y, 0.0f, 1.0f);\n    float snow = _9115;\n    float _9119 = clamp(_715_fa_weather.w, 0.0f, 1.0f);\n    float pud = _9119;\n    if (((_9111 <= 0.0f) && (_9115 <= 0.0f)) && (_9119 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9137 = 1.0f - fa_shelter(param);\n    float _9139 = wet;\n    float _9140 = _9139 * _9137;\n    wet = _9140;\n    float _9142 = snow;\n    float _9143 = _9142 * _9137;\n    snow = _9143;\n    float _9145 = pud;\n    float _9146 = _9145 * _9137;\n    pud = _9146;\n    if (((_9140 <= 0.0f) && (_9143 <= 0.0f)) && (_9146 <= 0.0f))\n    {\n        return;\n    }\n    float3 _9161 = s.normal;\n    float _9165 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_9161).y);\n    float _9168 = s.metallic;\n    float _9170 = 1.0f - clamp(_9168, 0.0f, 1.0f);\n    float _9174 = 1.0f - _9165;\n    float _9175 = wet * _9174;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9175) * _9170));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9175);\n    float _9198 = (0.300000011920928955078125f * _9175) * _9170;\n    if (_9198 > s.clearcoat)\n    {\n        s.clearcoat = _9198;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9211;\n    if (pud > 0.0f)\n    {\n        _9211 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9211 = 0.0f;\n    }\n    if (_9211 > 0.0f)\n    {\n        float2 _9229 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _9229 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_9229 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _9262 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _9211) * _9174;\n        if (_9262 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _9262.xxx);\n            float _9277 = clamp(_715_fa_weather2.x, 0.0f, 1.0f);\n            if (_9277 > 0.0f)\n            {\n                float2 param_5 = _9229;\n                float param_6 = _9277;\n                float param_7 = fa_footprint;\n                float2 _9289 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_9289.x, 0.0f, _9289.y) * _9262);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _9262));\n            s.metallic *= (1.0f - _9262);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _9262);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _9262);\n            s.clearcoat = max(s.clearcoat, _9262);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_715_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_9165 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9174;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _9165);\n    s.clearcoat *= _9174;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4947 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _4955 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _4958 = int(_4947);\n    int _4961 = int(_4955);\n    float _4971 = _4955 - float(_4961);\n    int _5026 = (_4958 * 9) + _4961;\n    int _5046 = ((_4958 + 1) * 9) + _4961;\n    return lerp(lerp(_5022[_5026], _5022[_5026 + 1], _4971), lerp(_5022[_5046], _5022[_5046 + 1], _4971), _4947 - float(_4958));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _11452 = false;\n    float _11453 = 1.0f;\n    float _11454 = 1.0f;\n    float _11455 = 1.0f;\n    float _11456 = 0.0f;\n    float _11457 = 0.0f;\n    float _11458 = 0.0f;\n    float _11459 = 0.0f;\n    float _11461 = 1.0f;\n    bool _11462 = false;\n    float3 _11463 = 0.0f.xxx;\n    float _11464 = 1.0f;\n    float _11465 = 1.0f;\n    float _11466 = 1.0f;\n    float _11467 = 0.0f;\n    float _11468 = 0.0f;\n    float3 _11469 = float3(1.0f, 0.0f, 0.0f);\n    float3 _11470 = float3(0.0f, 0.0f, 1.0f);\n    float _11471 = 1.0f;\n    float _11472 = 1.0f;\n    bool _11473 = false;\n    float _11474 = 0.0f;\n    float3 _11475 = float3(1.0f, 0.0f, 0.0f);\n    float _11476 = 0.0f;\n    float _11477 = 0.0f;\n    float3 _11478 = 1.0f.xxx;\n    float _11479 = 0.0f;\n    float _5106 = clamp(s.specular, 0.0f, 1.0f);\n    float _5110 = clamp(s.ior, 1.0f, 3.0f);\n    bool _5115 = (_5106 != 1.0f) || (_5110 != 1.5f);\n    bool _5124;\n    if (!_5115)\n    {\n        _5124 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _5124 = _5115;\n    }\n    if (_5124)\n    {\n        float _5132 = (_5110 - 1.0f) / (_5110 + 1.0f);\n        f0 = lerp(min((_5132 * _5132).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _5106, s.albedo, metallic.xxx);\n        _11453 = lerp(_5106, 1.0f, metallic);\n        _11452 = true;\n    }\n    float _5159 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_5159 > 0.0f)\n    {\n        float _5167 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _11456 = _5159;\n        _11457 = _5167;\n        float _5174 = _5167 * _5167;\n        _11458 = _5174;\n        _11459 = _5174 * _5174;\n        float _5186 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _11461 = _5186;\n        _11454 = 1.0f - (_5159 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5186, 0.0f, 1.0f), 5.0f))));\n        _11452 = true;\n    }\n    float3 _5205 = max(s.sheen_color, 0.0f.xxx);\n    float _5214 = max(_5205.x, max(_5205.y, _5205.z));\n    if (_5214 > 0.0f)\n    {\n        float _5222 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _11462 = true;\n        _11463 = _5205;\n        _11464 = _5222;\n        _11465 = _5222 * _5222;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _5222;\n        float _5239 = fa_sheen_albedo(param, param_1);\n        _11467 = _5239;\n        _11466 = 1.0f - min(_5214 * _5239, 1.0f);\n        _11452 = true;\n    }\n    _11455 = _11454 * _11466;\n    float _5258 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5258 != 0.0f)\n    {\n        float3 _5273 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5273;\n        if (dot(_5273, _5273) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5285 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5285.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5285.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5285.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5289 = t;\n        float3 _5290 = normalize(_5289);\n        t = _5290;\n        float3 _5315 = normalize((_5290 * cos(s.anisotropy_rotation)) + ((cross(n, _5290) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _11469 = _5315;\n        _11470 = cross(n, _5315);\n        float _5325 = roughness * roughness;\n        float _5331 = lerp(_5325, 1.0f, _5258 * _5258);\n        bool _5333 = _5258 > 0.0f;\n        _11471 = _5333 ? _5331 : _5325;\n        _11472 = _5333 ? _5325 : _5331;\n        _11468 = _5258;\n        _11452 = true;\n    }\n    float _5350 = clamp(s.hair, 0.0f, 1.0f);\n    if (_5350 > 0.0f)\n    {\n        float3 _5365 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5365;\n        if (dot(_5365, _5365) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5376 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_5376.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5376.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5376.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5380 = t_1;\n        float3 _5381 = normalize(_5380);\n        t_1 = _5381;\n        float3 _5390 = cross(n, _5381) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _11475 = normalize((t_1 * s.hair_flow.x) + (_5390 * s.hair_flow.y));\n        }\n        else\n        {\n            _11475 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5390 * sin(s.anisotropy_rotation)));\n        }\n        _11473 = true;\n        _11474 = _5350;\n        _11476 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _11477 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _11478 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _11479 = clamp(s.hair_wrap, 0.0f, 1.0f) * _5350;\n        _11452 = true;\n    }\n    FaLayers _11508 = { _11452, _11453, _11454, _11455, _11456, _11457, _11458, _11459, i.world_normal, _11461, _11462, _11463, _11464, _11465, _11466, _11467, _11468, _11469, _11470, _11471, _11472, _11473, _11474, _11475, _11476, _11477, _11478, _11479 };\n    return _11508;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4161_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4161_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_715_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4102 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4102;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_715_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _4758 = (1.0f - _715_fa_rpa_tile.w) - _715_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _4763 = _715_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_4758 > 0.0005000000237487256526947021484375f)\n    {\n        if (_4763)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _715_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4758;\n            }\n        }\n        else\n        {\n            amb = _715_fa_ambient.xyz * _4758;\n        }\n    }\n    bool _4814 = _715_fa_rpa_tile.w > 0.0f;\n    if (_4814)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _715_fa_rpa_tile.xy;\n            float param_4 = _715_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _715_fa_rpa_tile.w);\n        }\n    }\n    bool _4845 = _715_fa_rpb_tile.w > 0.0f;\n    if (_4845)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _715_fa_rpb_tile.xy;\n            float param_7 = _715_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _715_fa_rpb_tile.w);\n        }\n    }\n    if ((_4763 || _4814) || _4845)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _4122 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _4125 = _4122.x;\n    float _4127 = _4122.z;\n    float2 e = float2(_4125, _4127);\n    if (_4122.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_4127)) * ((_4125 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_4125)) * ((_4127 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _9378 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _9383 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _9388 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _9393 = fa_light_texel(param_3);\n    bool _9396 = _9393.z < 0.5f;\n    bool _9404;\n    if (!_9396)\n    {\n        _9404 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _9404 = _9396;\n    }\n    if (_9404)\n    {\n        return 0.0f.xxx;\n    }\n    float _9411 = max(_9378.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9414 = _9383.xyz;\n    float3 _9418 = _9378.xyz;\n    float3 _9422 = (fa_world_pos - _9418) / _9411.xxx;\n    float3 _9431 = min(_9422 + 0.5f.xxx, (_9414 - 0.5f.xxx) - _9422);\n    float _9440 = min(_9431.x, min(_9431.y, _9431.z));\n    if (!(_9440 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9455 = _9414 - 1.0f.xxx;\n    float3 _9456 = clamp(_9422, 0.0f.xxx, _9455);\n    float3 _9464 = min(floor(_9456), max(_9414 - 2.0f.xxx, 0.0f.xxx));\n    float3 _9468 = _9456 - _9464;\n    float3 _9479 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _9411));\n    int _9484 = int(_9388.y + 0.5f);\n    float _9489 = 0.3257350027561187744140625f * n.y;\n    float _9493 = 0.3257350027561187744140625f * n.z;\n    float _9497 = 0.3257350027561187744140625f * n.x;\n    float _9504 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9511 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9520 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9527 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9540 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _9547 = 8 + int(_9393.w);\n    float _9574;\n    float _9587;\n    float _9601;\n    for (int k = 0; k < _9547; k++)\n    {\n        float _9560 = float(k & 1);\n        float _9564 = float((k >> 1) & 1);\n        float _9568 = float((k >> 2) & 1);\n        if (_9560 > 0.5f)\n        {\n            _9574 = _9468.x;\n        }\n        else\n        {\n            _9574 = 1.0f - _9468.x;\n        }\n        if (_9564 > 0.5f)\n        {\n            _9587 = _9468.y;\n        }\n        else\n        {\n            _9587 = 1.0f - _9468.y;\n        }\n        if (_9568 > 0.5f)\n        {\n            _9601 = _9468.z;\n        }\n        else\n        {\n            _9601 = 1.0f - _9468.z;\n        }\n        float _9611 = (_9574 * _9587) * _9601;\n        if (!(_9611 > 0.0f))\n        {\n            continue;\n        }\n        float3 _9624 = min(_9464 + float3(_9560, _9564, _9568), _9455);\n        int _9644 = int(((_9388.x + _9624.x) + (_9383.x * (_9624.y + (_9383.y * _9624.z)))) + 0.5f);\n        float2 _9659 = float2(float(_9644 % _9484) * 10.0f, 1024.0f + (float(_9644 / _9484) * 11.0f));\n        float2 param_4 = _9659 + float2(9.5f, 10.5f);\n        float4 _9667 = fa_gi_fetch(param_4);\n        bool _9670 = _9667.y < 0.5f;\n        bool _9679;\n        if (!_9670)\n        {\n            _9679 = _9667.x > _9393.y;\n        }\n        else\n        {\n            _9679 = _9670;\n        }\n        if (_9679)\n        {\n            continue;\n        }\n        float3 _9691 = _9479 - (_9418 + (_9624 * _9411));\n        float _9694 = length(_9691);\n        float3 _9700 = _9691 / max(_9694, 9.9999997473787516355514526367188e-05f).xxx;\n        float _9710 = max(9.9999997473787516355514526367188e-05f, (dot(-_9700, n) + 1.0f) * 0.5f);\n        float w = _9611 * (_9710 * _9710);\n        float3 param_5 = _9700;\n        float2 param_6 = (_9659 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _9729 = fa_gi_fetch(param_6);\n        float _9736 = _9694 / max(_9388.z, 9.9999997473787516355514526367188e-05f);\n        float _9739 = _9729.x;\n        if (_9736 > _9739)\n        {\n            float _9752 = max(_9729.y - (_9739 * _9739), 0.0f);\n            float _9757 = _9736 - _9739;\n            float _9766 = _9752 / max(_9752 + (_9757 * _9757), 9.9999999600419720025001879548654e-13f);\n            w *= ((_9766 * _9766) * _9766);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _9659 + float2(0.5f, 10.5f);\n        float2 param_8 = _9659 + float2(1.5f, 10.5f);\n        float2 param_9 = _9659 + float2(2.5f, 10.5f);\n        float2 param_10 = _9659 + float2(3.5f, 10.5f);\n        float2 param_11 = _9659 + float2(4.5f, 10.5f);\n        float2 param_12 = _9659 + float2(5.5f, 10.5f);\n        float2 param_13 = _9659 + float2(6.5f, 10.5f);\n        float2 param_14 = _9659 + float2(7.5f, 10.5f);\n        float2 param_15 = _9659 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _9489)) + (fa_gi_fetch(param_9).xyz * _9493)) + (fa_gi_fetch(param_10).xyz * _9497)) + (fa_gi_fetch(param_11).xyz * _9504)) + (fa_gi_fetch(param_12).xyz * _9511)) + (fa_gi_fetch(param_13).xyz * _9520)) + (fa_gi_fetch(param_14).xyz * _9527)) + (fa_gi_fetch(param_15).xyz * _9540)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_9440 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _9890;\n    if (_715_fa_gi.z > 0.5f)\n    {\n        _9890 = _9393.x;\n    }\n    else\n    {\n        _9890 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_9388.w * _9890);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _9911 = _715_fa_stereo_px.x > 0.0f;\n    bool _9919;\n    if (_9911)\n    {\n        _9919 = gl_FragCoord.x >= _715_fa_stereo_px.x;\n    }\n    else\n    {\n        _9919 = _9911;\n    }\n    float4 _9920;\n    if (_9919)\n    {\n        _9920 = _715_fa_camera_pos_r;\n    }\n    else\n    {\n        _9920 = _715_fa_camera_pos;\n    }\n    float3 _9932 = normalize(_9920.xyz - fa_world_pos);\n    int _9937 = int(_715_fa_gi.x + 0.5f);\n    int _9942 = int(_715_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _9942) && (k < 8); k++)\n    {\n        int param = _9937 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9932;\n        float3 _9967 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9972 = param_3 * left;\n        acc += (_9967 * _9972);\n        left -= _9972;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_715_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _10001 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _10001;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_715_fa_gi_px.x > 0.5f)\n    {\n        float4 _10043 = float4(fa_world_pos, 1.0f);\n        float2 _10062 = float2(dot(_715_fa_ct_vpx, _10043), dot(_715_fa_ct_vpy, _10043)) / max(dot(_715_fa_ct_vpw, _10043), 9.9999997473787516355514526367188e-05f).xx;\n        float _10071;\n        if (_715_fa_ct_a.y > 0.5f)\n        {\n            _10071 = (_10062.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _10071 = 0.5f - (_10062.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_10062.x * 0.5f) + 0.5f, _10071) * _715_fa_ct_a.zw), int2(0, 0), int2(_715_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_715_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _715_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_715_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_715_fa_cl_info.x) + int(_715_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_715_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6960;\n    if (fa_lm.z > 0.5f)\n    {\n        _6960 = 0.0f;\n    }\n    else\n    {\n        _6960 = 1.0f - clamp(_715_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _6971 = _6960 < 1.0f;\n    bool _6977;\n    if (_6971)\n    {\n        int param = li;\n        _6977 = fa_light_baked(param);\n    }\n    else\n    {\n        _6977 = _6971;\n    }\n    return _6977 ? _6960 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _7192 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _7198;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _7198 = normalize(_7192);\n    }\n    else\n    {\n        _7198 = normalize(_7192 - world_pos);\n    }\n    float3 _7213;\n    if (dot(gn, _7198) < 0.0f)\n    {\n        _7213 = -gn;\n    }\n    else\n    {\n        _7213 = gn;\n    }\n    return _7213;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _783_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _783_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _902 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _915 = (c - (ru * hx)) - p;\n        float3 _921 = ru * (2.0f * hx);\n        float _927 = max(dot(_921, _921), 9.9999999392252902907785028219223e-09f);\n        float _931 = dot(_915, _921);\n        float t = clamp((-_931) / _927, 0.0f, 1.0f);\n        if (_902)\n        {\n            float _946 = dot(r, _921);\n            float _952 = _927 - (_946 * _946);\n            if (abs(_952) > (9.9999997473787516355514526367188e-06f * _927))\n            {\n                t = clamp(((dot(r, _915) * _946) - _931) / _952, 0.0f, 1.0f);\n            }\n        }\n        return (p + _915) + (_921 * t);\n    }\n    float3 q = p;\n    float _984 = dot(r, axis);\n    bool _992;\n    if (_902)\n    {\n        _992 = abs(_984) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _992 = _902;\n    }\n    if (_992)\n    {\n        float _1002 = dot(c - p, axis) / _984;\n        if (_1002 > 0.0f)\n        {\n            q = p + (r * _1002);\n        }\n    }\n    float3 _1015 = q - c;\n    float2 xy = float2(dot(_1015, ru), dot(_1015, uu));\n    if (shape > 0.5f)\n    {\n        float _1030 = length(xy);\n        if (_1030 > hx)\n        {\n            xy *= (hx / _1030);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _664 = abs(d);\n    float _666 = _664.x;\n    float _668 = _664.y;\n    bool _669 = _666 >= _668;\n    bool _677;\n    if (_669)\n    {\n        _677 = _666 >= _664.z;\n    }\n    else\n    {\n        _677 = _669;\n    }\n    int _678;\n    if (_677)\n    {\n        _678 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _692;\n        if (_668 >= _664.z)\n        {\n            _692 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _692 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _678 = _692;\n    }\n    return _678;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _822 = dot(d, right);\n    float _826 = dot(d, up);\n    float _837;\n    if (((_822 * _822) + (_826 * _826)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _837 = atan2(_826, _822) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _837 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_837 - floor(_837)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1068 = fa_light_base(param);\n    bool _1072 = _715_fa_ambient.w > 4.5f;\n    int param_1 = _1068;\n    float4 _1076 = fa_light_texel(param_1);\n    int param_2 = _1068 + 1;\n    float4 _1081 = fa_light_texel(param_2);\n    float _1084 = _1081.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1096 = _1072 && (_1084 > 2.5f);\n    fa_light_is_area = _1096;\n    bool _1098 = _1084 < 0.5f;\n    float3 l;\n    if (_1098)\n    {\n        l = normalize(_1076.xyz);\n        if (_1072)\n        {\n            int param_3 = _1068 + 6;\n            float4 _1112 = fa_light_texel(param_3);\n            if (_1112.z > 0.5f)\n            {\n                int param_4 = _1068 + 4;\n                float4 _1122 = fa_light_texel(param_4);\n                int param_5 = _1068 + 5;\n                float4 _1127 = fa_light_texel(param_5);\n                float2 param_6 = _1112.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1122.xyz) * _1122.w, (-dot(world_pos, _1127.xyz)) * _1127.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1157 = _1076.xyz;\n        float3 _1159 = _1157 - world_pos;\n        float3 to_light = _1159;\n        float _1162 = length(_1159);\n        float reach = _1162;\n        bool front = true;\n        if (_1096)\n        {\n            int param_8 = _1068 + 7;\n            reach = max(_1162 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1068 + 4;\n            float4 _1186 = fa_light_texel(param_9);\n            int param_10 = _1068 + 5;\n            float4 _1191 = fa_light_texel(param_10);\n            int param_11 = _1068 + 6;\n            float4 _1196 = fa_light_texel(param_11);\n            float _1197 = _1196.w;\n            int param_12 = _1068 + 2;\n            float3 _1204 = normalize(fa_light_texel(param_12).xyz);\n            bool _1206 = _1197 > 1.5f;\n            bool _1214;\n            if (!_1206)\n            {\n                _1214 = dot(_1204, to_light) < 0.0f;\n            }\n            else\n            {\n                _1214 = _1206;\n            }\n            front = _1214;\n            float3 r = 0.0f.xxx;\n            bool _1221 = _715_fa_stereo_px.x > 0.0f;\n            bool _1232;\n            if (_1221)\n            {\n                _1232 = gl_FragCoord.x >= _715_fa_stereo_px.x;\n            }\n            else\n            {\n                _1232 = _1221;\n            }\n            float4 _1233;\n            if (_1232)\n            {\n                _1233 = _715_fa_camera_pos_r;\n            }\n            else\n            {\n                _1233 = _715_fa_camera_pos;\n            }\n            float3 _1246 = _1233.xyz - world_pos;\n            bool _1250 = dot(n, n) > 0.5f;\n            bool _1258;\n            if (_1250)\n            {\n                _1258 = dot(_1246, _1246) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1258 = _1250;\n            }\n            if (_1258)\n            {\n                r = reflect(-normalize(_1246), normalize(n));\n            }\n            float3 param_13 = _1157;\n            float3 param_14 = _1204;\n            float3 param_15 = _1186.xyz;\n            float3 param_16 = _1191.xyz;\n            float param_17 = _1186.w;\n            float param_18 = _1191.w;\n            float param_19 = _1197;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1294 = length(to_light);\n        dist = _1294;\n        l = to_light / max(_1294, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1308 = reach / max(_1076.w, 0.001000000047497451305389404296875f);\n        float _1314 = clamp(1.0f - (_1308 * _1308), 0.0f, 1.0f);\n        float _1316;\n        if (front)\n        {\n            _1316 = _1314 * _1314;\n        }\n        else\n        {\n            _1316 = 0.0f;\n        }\n        atten = _1316;\n        bool _1327 = _1084 < 2.5f;\n        if ((_1084 > 1.5f) && _1327)\n        {\n            int param_22 = _1068 + 2;\n            float4 _1335 = fa_light_texel(param_22);\n            float _1345 = _1335.w;\n            int param_23 = _1068 + 3;\n            float4 _1350 = fa_light_texel(param_23);\n            float _1351 = _1350.x;\n            float cos_inner = _1351;\n            if (_1351 > 1.5f)\n            {\n                cos_inner = lerp(_1345, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1345, cos_inner, dot(-l, normalize(_1335.xyz)));\n        }\n        if (_1072 && (_1084 < 1.5f))\n        {\n            int param_24 = _1068 + 6;\n            float4 _1375 = fa_light_texel(param_24);\n            if (_1375.z > 0.5f)\n            {\n                float3 _1383 = -to_light;\n                int param_25 = _1068 + 4;\n                int param_26 = _1068 + 5;\n                float3 _1397 = fa_light_texel(param_25).xyz;\n                float3 _1401 = fa_light_texel(param_26).xyz;\n                float3 _1410 = float3(dot(_1383, _1397), dot(_1383, _1401), dot(_1383, cross(_1397, _1401)));\n                float3 param_27 = _1410;\n                int _1414 = fa_cube_face(param_27);\n                int param_28 = _1414;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1441 = float2(dot(_1410, cross(param_29, param_30)), dot(_1410, param_30)) / max(dot(_1410, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1445 = _1414 / 3;\n                float2 param_31 = _1375.xy + (float2(float(_1414 - (_1445 * 3)), float(_1445)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1441.x), 0.5f - (0.5f * _1441.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1068 + 7;\n            float4 _1475 = fa_light_texel(param_33);\n            if (_1475.z > 0.5f)\n            {\n                int param_34 = _1068 + 2;\n                int param_35 = _1068 + 4;\n                int param_36 = _1068 + 5;\n                float2 param_37 = _1475.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1072 && _1327)\n            {\n                int param_42 = _1068 + 6;\n                float4 _1522 = fa_light_texel(param_42);\n                int param_43 = _1068 + 7;\n                float4 _1527 = fa_light_texel(param_43);\n                bool _1530 = _1522.z > 0.5f;\n                bool _1537;\n                if (!_1530)\n                {\n                    _1537 = _1527.z > 0.5f;\n                }\n                else\n                {\n                    _1537 = _1530;\n                }\n                if (_1537)\n                {\n                    int param_44 = _1068 + 2;\n                    float4 _1544 = fa_light_texel(param_44);\n                    float3 _1548 = normalize(_1544.xyz);\n                    int param_45 = _1068 + 4;\n                    float4 _1553 = fa_light_texel(param_45);\n                    int param_46 = _1068 + 5;\n                    float4 _1558 = fa_light_texel(param_46);\n                    if (_1530)\n                    {\n                        float3 _1566 = -to_light;\n                        float _1573 = _1544.w;\n                        float _1589 = 0.5f / max(dot(_1566, _1548) * (sqrt(max(1.0f - (_1573 * _1573), 0.0f)) / max(_1573, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1522.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1566, _1553.xyz) * _1589), 0.5f - (dot(_1566, _1558.xyz) * _1589));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1527.z > 0.5f)\n                    {\n                        float2 param_49 = _1527.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1548;\n                        float3 param_52 = _1553.xyz;\n                        float3 param_53 = _1558.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11440 = _1081.xyz * atten;\n    if (_1072)\n    {\n        _11440 *= fa_light_tint;\n    }\n    int _1658;\n    if (_1098)\n    {\n        _1658 = 0;\n    }\n    else\n    {\n        _1658 = ((_1084 > 1.5f) && (_1084 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _11451 = { l, _11440, atten, 1.0f, dist, _1658 };\n    return _11451;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2402;\n    if (i == 0)\n    {\n        _2402 = _2412_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2418;\n        if (i == 1)\n        {\n            _2418 = _2412_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2426;\n            if (i == 2)\n            {\n                _2426 = _2412_fa_shadow_split.z;\n            }\n            else\n            {\n                _2426 = _2412_fa_shadow_split.w;\n            }\n            _2418 = _2426;\n        }\n        _2402 = _2418;\n    }\n    return _2402;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2459 = fa_shadow_depth(param, param_1);\n    float _2463;\n    if (conv.x < 0.5f)\n    {\n        _2463 = _2459;\n    }\n    else\n    {\n        _2463 = (conv.y * conv.z) / (conv.z - (_2459 * (conv.z - conv.y)));\n    }\n    return _2463;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2363;\n    if (gl_FragCoord.x >= _715_fa_stereo_px.x)\n    {\n        _2363 = _715_fa_stereo_px.x;\n    }\n    else\n    {\n        _2363 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2363, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2509 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2515 = float2(cos(_2509), sin(_2509));\n    float2 dir = _2515;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2524;\n        if (k < 0.0f)\n        {\n            _2524 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2524 = k;\n        }\n        float _2543 = clamp((_2524 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2562 = sqrt((float(i) + 0.5f) * 0.0625f) * _2543;\n            float2 param_3 = uv + (dir * (_2412_fa_shadow_bias.zw * _2562));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2576 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2576 < (zr - (_2562 * plane)))\n            {\n                sum += _2576;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2604 = sum / cnt;\n        float _2614;\n        if (k < 0.0f)\n        {\n            _2614 = (-k) / max(_2604, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2614 = k;\n        }\n        radius = clamp(((max(zr - _2604, 0.0f) * unit) * _2614) / texel_m, 1.5f, 16.0f);\n        dir = _2515;\n    }\n    float lit = 0.0f;\n    int _2640 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2640; i_1++)\n    {\n        float _2659 = sqrt((float(i_1) + 0.5f) / float(_2640)) * radius;\n        float2 param_7 = uv + (dir * (_2412_fa_shadow_bias.zw * _2659));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2659 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2640);\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2705 = max(_2412_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2710 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2716 = sqrt(1.0f - (_2710 * _2710));\n    float _2724 = min(_2716 / max(_2710, 0.20000000298023223876953125f), 4.0f);\n    float _2729;\n    if (_2412_fa_shadow_bias.y > 0.0f)\n    {\n        _2729 = _2412_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2729 = 1.5f * _2412_fa_shadow_info[ci].x;\n    }\n    float4 _2754 = mul(float4(world + (n * (_2729 * _2716)), 1.0f), _2412_fa_shadow_mat[ci]);\n    float _2761 = _2754.x;\n    bool _2764 = _2761 < _2412_fa_shadow_rect[ci].x;\n    bool _2773;\n    if (!_2764)\n    {\n        _2773 = _2761 > _2412_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2773 = _2764;\n    }\n    bool _2782;\n    if (!_2773)\n    {\n        _2782 = _2754.y < _2412_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2782 = _2773;\n    }\n    bool _2791;\n    if (!_2782)\n    {\n        _2791 = _2754.y > _2412_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2791 = _2782;\n    }\n    bool _2798;\n    if (!_2791)\n    {\n        _2798 = _2754.z > 1.0f;\n    }\n    else\n    {\n        _2798 = _2791;\n    }\n    if (_2798)\n    {\n        return -1.0f;\n    }\n    float _2806;\n    if (_2412_fa_shadow_bias.x > 0.0f)\n    {\n        _2806 = _2412_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2806 = 1.5f * _2412_fa_shadow_info[ci].x;\n    }\n    float2 param = _2754.xy;\n    float4 param_1 = _2412_fa_shadow_rect[ci];\n    float param_2 = _2754.z - ((_2806 * (1.0f + (0.5f * _2724))) / _2705);\n    float param_3 = _2412_fa_shadow_info[ci].x;\n    float param_4 = _2705;\n    float param_5 = _2705 * 0.25f;\n    float param_6 = ((_2412_fa_shadow_info[ci].x * min(_2724, 3.0f)) * 0.5f) / _2705;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2412_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2412_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_715_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3184 = int(_2412_fa_shadow_cfg.x + 0.5f);\n    if (_3184 < 1)\n    {\n        return 1.0f;\n    }\n    float _3199 = dot(world - _2412_fa_shadow_eye.xyz, _2412_fa_shadow_fwd.xyz);\n    int param = _3184 - 1;\n    if (_3199 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _3211 = _3184 > 1;\n    bool _3218;\n    if (_3211)\n    {\n        _3218 = _3199 > _2412_fa_shadow_split.x;\n    }\n    else\n    {\n        _3218 = _3211;\n    }\n    if (_3218)\n    {\n        ci = 1;\n    }\n    bool _3222 = _3184 > 2;\n    bool _3229;\n    if (_3222)\n    {\n        _3229 = _3199 > _2412_fa_shadow_split.y;\n    }\n    else\n    {\n        _3229 = _3222;\n    }\n    if (_3229)\n    {\n        ci = 2;\n    }\n    bool _3233 = _3184 > 3;\n    bool _3240;\n    if (_3233)\n    {\n        _3240 = _3199 > _2412_fa_shadow_split.z;\n    }\n    else\n    {\n        _3240 = _3233;\n    }\n    if (_3240)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3251 = min(_3184, 4);\n    float _3292;\n    for (int c = ci; c < _3251; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3271 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3271;\n            break;\n        }\n        if (_3271 < 0.0f)\n        {\n            continue;\n        }\n        s = _3271;\n        ci = c;\n        if (_2412_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3292 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3292 = _2412_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3311 = _2412_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3292, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_3199 - (fa_shadow_split_at(param_7) - _3311)) / _3311, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3343;\n        if ((ci + 1) < _3184)\n        {\n            _3343 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3343 = 1.0f;\n        }\n        s = lerp(s, _3343, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _3451 = _715_fa_ct_b.y > 0.5f;\n    bool _3457;\n    if (_3451)\n    {\n        _3457 = _715_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3457 = _3451;\n    }\n    if (_3457)\n    {\n        float _3471 = dot(_715_fa_ct_fwd.xyz, fa_world_pos) + _715_fa_ct_fwd.w;\n        float4 _3479 = float4(fa_world_pos, 1.0f);\n        float _3485 = dot(_715_fa_ct_vpw, _3479);\n        if (_3485 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3504 = float2(dot(_715_fa_ct_vpx, _3479), dot(_715_fa_ct_vpy, _3479)) / _3485.xx;\n            float _3509 = (_3504.x * 0.5f) + 0.5f;\n            float _3513;\n            if (_715_fa_ct_a.y > 0.5f)\n            {\n                _3513 = (_3504.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3513 = 0.5f - (_3504.y * 0.5f);\n            }\n            bool _3529 = _3509 >= 0.0f;\n            bool _3535;\n            if (_3529)\n            {\n                _3535 = _3509 < 1.0f;\n            }\n            else\n            {\n                _3535 = _3529;\n            }\n            bool _3541;\n            if (_3535)\n            {\n                _3541 = _3513 >= 0.0f;\n            }\n            else\n            {\n                _3541 = _3535;\n            }\n            bool _3547;\n            if (_3541)\n            {\n                _3547 = _3513 < 1.0f;\n            }\n            else\n            {\n                _3547 = _3541;\n            }\n            if (_3547)\n            {\n                float4 _3572 = fa_screen_tex.Load(int3(clamp(int2(float2(_3509, _3513) * _715_fa_ct_a.zw), int2(0, 0), int2(_715_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3575 = _3572.w > 0.5f;\n                bool _3591;\n                if (_3575)\n                {\n                    _3591 = abs(_3471 - _3572.x) <= (((0.00200000009499490261077880859375f * _3471) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3591 = _3575;\n                }\n                if (_3591)\n                {\n                    rt_hit = true;\n                    rt_vis = _3572.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3598 = !rt_hit;\n    bool _3605;\n    if (!_3598)\n    {\n        _3605 = _715_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3605 = _3598;\n    }\n    if (_3605)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3621;\n        if (_715_fa_ct_b.z > 0.5f)\n        {\n            _3621 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3621 = rt_vis;\n        }\n        return _3621;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _3644 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _3647 = _3644.w > 0.5f;\n    bool _3657;\n    if (_3647)\n    {\n        _3657 = abs(d - _3644.x) <= tol;\n    }\n    else\n    {\n        _3657 = _3647;\n    }\n    if (_3657)\n    {\n        best = min(best, mod(floor(_3644.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2864 = _715_fa_pbr.z < 0.5f;\n    bool _2871;\n    if (!_2864)\n    {\n        _2871 = _2412_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2871 = _2864;\n    }\n    if (_2871)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2412_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2884 = fa_light_texel(param);\n    float _2885 = _2884.x;\n    if (_2885 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2894 = int(_2885 + 0.5f);\n    int param_1 = _2894;\n    float4 _2898 = fa_light_texel(param_1);\n    int param_2 = _2894 + 1;\n    float4 _2903 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2906 = _2898.y;\n    if (_2906 > 0.0f)\n    {\n        float _2923 = 1.0f - smoothstep(0.75f * _2906, _2906, length(world - _2412_fa_shadow_eye.xyz));\n        fade = _2923;\n        if (_2923 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2898.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2947 = (_2894 + 2) + (face * 6);\n    int param_4 = _2947;\n    int param_5 = _2947 + 1;\n    int param_6 = _2947 + 3;\n    float4 _2961 = fa_light_texel(param_6);\n    int param_7 = _2947 + 4;\n    float4 _2966 = fa_light_texel(param_7);\n    int param_8 = _2947 + 5;\n    float4 _2971 = fa_light_texel(param_8);\n    float _2983 = _2971.x * max(dot(_2961, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2988 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3011 = clamp(dot(n, _2961.xyz), -1.0f, 1.0f);\n    float _3030 = min(sqrt(1.0f - (_3011 * _3011)) / max(abs(dot(n, world - lpos)) / max(dot(_2961, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _3033 = _2903.y;\n    float _3035;\n    if (_3033 > 0.0f)\n    {\n        _3035 = _3033;\n    }\n    else\n    {\n        _3035 = 1.5f * _2983;\n    }\n    float4 _3055 = float4(world + (n * (_3035 * sqrt(1.0f - (_2988 * _2988)))), 1.0f);\n    float _3059 = dot(_2961, _3055);\n    float _3062 = _2971.y;\n    if (_3059 < _3062)\n    {\n        return 1.0f;\n    }\n    float2 _3077 = float2(dot(fa_light_texel(param_4), _3055), dot(fa_light_texel(param_5), _3055)) / _3059.xx;\n    float _3079 = _3077.x;\n    bool _3082 = _3079 < _2966.x;\n    bool _3091;\n    if (!_3082)\n    {\n        _3091 = _3079 > _2966.z;\n    }\n    else\n    {\n        _3091 = _3082;\n    }\n    bool _3100;\n    if (!_3091)\n    {\n        _3100 = _3077.y < _2966.y;\n    }\n    else\n    {\n        _3100 = _3091;\n    }\n    bool _3109;\n    if (!_3100)\n    {\n        _3109 = _3077.y > _2966.w;\n    }\n    else\n    {\n        _3109 = _3100;\n    }\n    if (_3109)\n    {\n        return 1.0f;\n    }\n    float _3115 = _2903.x;\n    float _3117;\n    if (_3115 > 0.0f)\n    {\n        _3117 = _3115;\n    }\n    else\n    {\n        _3117 = 1.5f * _2983;\n    }\n    float2 param_9 = _3077;\n    float4 param_10 = _2966;\n    float param_11 = _3059 - (_3117 * (1.0f + (0.5f * _3030)));\n    float param_12 = _2983;\n    float param_13 = 1.0f;\n    float param_14 = _2971.z * 0.25f;\n    float param_15 = (_2983 * min(_3030, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _3062, _2971.z);\n    int param_17 = int(_2898.z + 0.5f);\n    float param_18 = _2898.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _3677 = _715_fa_ct_b.w > 0.5f;\n    bool _3683;\n    if (_3677)\n    {\n        _3683 = _715_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3683 = _3677;\n    }\n    bool _3689;\n    if (_3683)\n    {\n        _3689 = _2412_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3689 = _3683;\n    }\n    if (_3689)\n    {\n        int param = (int(_2412_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3701 = fa_light_texel(param);\n        float _3702 = _3701.z;\n        if (_3702 > 0.5f)\n        {\n            traced = true;\n            float _3715 = dot(_715_fa_ct_fwd.xyz, world) + _715_fa_ct_fwd.w;\n            float _3721 = ((0.00200000009499490261077880859375f * _3715) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _3727 = float4(world, 1.0f);\n            float _3732 = dot(_715_fa_ct_vpw, _3727);\n            if (_3732 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3749 = float2(dot(_715_fa_ct_vpx, _3727), dot(_715_fa_ct_vpy, _3727)) / _3732.xx;\n                float _3754 = (_3749.x * 0.5f) + 0.5f;\n                float _3758;\n                if (_715_fa_ct_a.y > 0.5f)\n                {\n                    _3758 = (_3749.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3758 = 0.5f - (_3749.y * 0.5f);\n                }\n                bool _3774 = _3754 >= 0.0f;\n                bool _3780;\n                if (_3774)\n                {\n                    _3780 = _3754 < 1.0f;\n                }\n                else\n                {\n                    _3780 = _3774;\n                }\n                bool _3786;\n                if (_3780)\n                {\n                    _3786 = _3758 >= 0.0f;\n                }\n                else\n                {\n                    _3786 = _3780;\n                }\n                bool _3792;\n                if (_3786)\n                {\n                    _3792 = _3758 < 1.0f;\n                }\n                else\n                {\n                    _3792 = _3786;\n                }\n                if (_3792)\n                {\n                    int2 _3799 = int2(_715_fa_ct_a.zw);\n                    int2 _3810 = clamp(int2(float2(_3754, _3758) * _715_fa_ct_a.zw), int2(0, 0), _3799 - int2(1, 1));\n                    float _3814;\n                    if (_3702 < 1.5f)\n                    {\n                        _3814 = 1.0f;\n                    }\n                    else\n                    {\n                        _3814 = (_3702 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3829 = fa_screen_tex.Load(int3(_3810, 0));\n                    bool _3832 = _3829.w > 0.5f;\n                    bool _3842;\n                    if (_3832)\n                    {\n                        _3842 = abs(_3715 - _3829.x) <= _3721;\n                    }\n                    else\n                    {\n                        _3842 = _3832;\n                    }\n                    if (_3842)\n                    {\n                        best = mod(floor(_3829.z / _3814), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3810 + int2(-1, -1);\n                        int2 param_2 = _3799;\n                        float param_3 = _3715;\n                        float param_4 = _3721;\n                        float param_5 = _3814;\n                        float param_6 = best;\n                        float _3868 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3868;\n                        int2 param_7 = _3810 + int2(0, -1);\n                        int2 param_8 = _3799;\n                        float param_9 = _3715;\n                        float param_10 = _3721;\n                        float param_11 = _3814;\n                        float param_12 = _3868;\n                        float _3883 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3883;\n                        int2 param_13 = _3810 + int2(1, -1);\n                        int2 param_14 = _3799;\n                        float param_15 = _3715;\n                        float param_16 = _3721;\n                        float param_17 = _3814;\n                        float param_18 = _3883;\n                        float _3898 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3898;\n                        int2 param_19 = _3810 + int2(-1, 0);\n                        int2 param_20 = _3799;\n                        float param_21 = _3715;\n                        float param_22 = _3721;\n                        float param_23 = _3814;\n                        float param_24 = _3898;\n                        float _3913 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3913;\n                        int2 param_25 = _3810 + int2(1, 0);\n                        int2 param_26 = _3799;\n                        float param_27 = _3715;\n                        float param_28 = _3721;\n                        float param_29 = _3814;\n                        float param_30 = _3913;\n                        float _3928 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3928;\n                        int2 param_31 = _3810 + int2(-1, 1);\n                        int2 param_32 = _3799;\n                        float param_33 = _3715;\n                        float param_34 = _3721;\n                        float param_35 = _3814;\n                        float param_36 = _3928;\n                        float _3943 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3943;\n                        int2 param_37 = _3810 + int2(0, 1);\n                        int2 param_38 = _3799;\n                        float param_39 = _3715;\n                        float param_40 = _3721;\n                        float param_41 = _3814;\n                        float param_42 = _3943;\n                        float _3958 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3958;\n                        int2 param_43 = _3810 + int2(1, 1);\n                        int2 param_44 = _3799;\n                        float param_45 = _3715;\n                        float param_46 = _3721;\n                        float param_47 = _3814;\n                        float param_48 = _3958;\n                        float _3973 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3973;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _3976 = !traced;\n    bool _3983;\n    if (!_3976)\n    {\n        _3983 = _715_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3983 = _3976;\n    }\n    if (_3983)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6135 = _715_fa_ct_a.x < 0.5f;\n    bool _6142;\n    if (!_6135)\n    {\n        _6142 = _2412_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6142 = _6135;\n    }\n    if (_6142)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2412_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6155 = fa_light_texel(param);\n    float _6156 = _6155.y;\n    float len = _6156;\n    if (_6156 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _6166 = _715_fa_stereo_px.x > 0.0f;\n    bool _6174;\n    if (_6166)\n    {\n        _6174 = gl_FragCoord.x >= _715_fa_stereo_px.x;\n    }\n    else\n    {\n        _6174 = _6166;\n    }\n    float4 _6175;\n    if (_6174)\n    {\n        _6175 = _715_fa_camera_pos_r;\n    }\n    else\n    {\n        _6175 = _715_fa_camera_pos;\n    }\n    float _6186 = length(world - _6175.xyz);\n    float _6195 = 1.0f - smoothstep(0.5f * _715_fa_ct_b.x, _715_fa_ct_b.x, _6186);\n    if (_6195 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6201 = len;\n    float _6204 = min(_6201, 0.89999997615814208984375f * dist);\n    len = _6204;\n    float _6209 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6186);\n    float _6214 = _6209 + (0.5f * _6204);\n    float3 _6220 = world + (gn * _6209);\n    float _6222 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6283;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6237 = (float(k) + _6222) * 0.083333335816860198974609375f;\n        float3 _6245 = _6220 + (l * (_6237 * len));\n        float4 _6251 = float4(_6245, 1.0f);\n        float _6256 = dot(_715_fa_ct_vpw, _6251);\n        if (_6256 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6274 = float2(dot(_715_fa_ct_vpx, _6251), dot(_715_fa_ct_vpy, _6251)) / _6256.xx;\n        float _6278 = _6274.x * 0.5f;\n        float _6279 = _6278 + 0.5f;\n        if (_715_fa_ct_a.y > 0.5f)\n        {\n            _6283 = (_6274.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6283 = 0.5f - (_6274.y * 0.5f);\n        }\n        bool _6299 = _6279 < 0.0f;\n        bool _6306;\n        if (!_6299)\n        {\n            _6306 = _6279 >= 1.0f;\n        }\n        else\n        {\n            _6306 = _6299;\n        }\n        bool _6313;\n        if (!_6306)\n        {\n            _6313 = _6283 < 0.0f;\n        }\n        else\n        {\n            _6313 = _6306;\n        }\n        bool _6320;\n        if (!_6313)\n        {\n            _6320 = _6283 >= 1.0f;\n        }\n        else\n        {\n            _6320 = _6313;\n        }\n        if (_6320)\n        {\n            break;\n        }\n        float4 _6344 = fa_screen_tex.Load(int3(clamp(int2(float2(_6279, _6283) * _715_fa_ct_a.zw), int2(0, 0), int2(_715_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6344.w < 0.5f)\n        {\n            continue;\n        }\n        float _6362 = (dot(_715_fa_ct_fwd.xyz, _6245) + _715_fa_ct_fwd.w) - _6344.x;\n        if ((_6362 > _6209) && (_6362 < _6214))\n        {\n            occ = max(occ, (1.0f - (_6237 * _6237)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6279, 0.5f - _6278), min(_6283, 1.0f - _6283))));\n        }\n    }\n    return 1.0f - (occ * _6195);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _7045 = fa_baked_keep(param);\n    if (_7045 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _11521 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _11521;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7071 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _11523 = _7071.color;\n    float _11524 = _7071.attenuation;\n    float _11525 = _7071.shadow;\n    bool _7074 = _7071.type == 0;\n    if (_7074 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7071.direction;\n        float _7085 = fa_shadow_factor(param_5, param_6);\n        _11525 = _7085;\n        _11523 *= _7085;\n    }\n    else\n    {\n        bool _7096 = _7071.type != 0;\n        bool _7102;\n        if (_7096)\n        {\n            _7102 = _11524 > 0.0f;\n        }\n        else\n        {\n            _7102 = _7096;\n        }\n        if (_7102)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7071.direction;\n            float _7121 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11525 = _7121;\n            _11523 *= _7121;\n        }\n    }\n    bool _7131 = _715_fa_ct_a.x > 0.5f;\n    bool _7137;\n    if (_7131)\n    {\n        _7137 = _11524 > 0.0f;\n    }\n    else\n    {\n        _7137 = _7131;\n    }\n    if (_7137)\n    {\n        float _7144;\n        if (_7074)\n        {\n            _7144 = 1000000000.0f;\n        }\n        else\n        {\n            _7144 = _7071._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7071.direction;\n        float param_18 = _7144;\n        float _7162 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11525 *= _7162;\n        _11523 *= _7162;\n    }\n    float _7175 = _11524;\n    float _7176 = _7175 * _7045;\n    _11524 = _7176;\n    float3 _7180 = _11523;\n    float3 _7181 = _7180 * _7045;\n    _11523 = _7181;\n    LightSample _11540 = { _7071.direction, _7181, _7176, _11525, _7071._distance, _7071.type };\n    return _11540;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _7252 = v - (n * dot(v, n));\n    float3 t = _7252;\n    float _7256 = dot(_7252, _7252);\n    float l2 = _7256;\n    if (_7256 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _7266;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _7266 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _7266 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _7266;\n        l2 = dot(_7266, _7266);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _7653;\n    if ((j == 0) || (j == 7))\n    {\n        _7653 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7663;\n        if ((j == 3) || (j == 4))\n        {\n            _7663 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7663 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7653 = _7663;\n    }\n    float _7684;\n    if ((j == 1) || (j == 2))\n    {\n        _7684 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7693;\n        if ((j == 5) || (j == 6))\n        {\n            _7693 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7693 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7684 = _7693;\n    }\n    return (pc + (ex * _7653)) + (ey * _7684);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _7301 = dot(a, a);\n    float _7305 = dot(b, b);\n    if ((_7301 < 1.0000000195414813782625560981111e-24f) || (_7305 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7319 = a * rsqrt(_7301);\n    float3 _7324 = b * rsqrt(_7305);\n    float _7328 = dot(_7319, _7324);\n    float _7331 = abs(_7328);\n    float g = (((((((((((0.0416471660137176513671875f * _7331) - 0.1924748718738555908203125f) * _7331) + 0.4179156124591827392578125f) * _7331) - 0.616057217121124267578125f) * _7331) + 0.777722418308258056640625f) * _7331) - 0.999542415142059326171875f) * _7331) + 1.570791721343994140625f;\n    if (_7328 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_7328 * _7328), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_7319, _7324) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _7388 = a.z > 0.0f;\n    bool _7392 = b.z > 0.0f;\n    if (_7388 && _7392)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7388 != _7392)\n        {\n            float3 _7427 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7427.z = 0.0f;\n            if (_7388)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7427;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7427;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _7427;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7427;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _7476 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7502 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7528 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7554 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _7476;\n    float3 param_1 = _7502;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7502;\n    float3 param_7 = _7528;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7528;\n    float3 param_13 = _7554;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7554;\n    float3 param_19 = _7476;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _7722 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _7740;\n    for (int k = 0; k < (2 * _7722); k++)\n    {\n        bool _7737 = k >= _7722;\n        if (_7737)\n        {\n            _7740 = k - _7722;\n        }\n        else\n        {\n            _7740 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7722 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7786 = 2 * _7740;\n            int param_4 = _7786 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7786 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7786 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _7823 = _7737.xxxx;\n        float4 param_16 = float4(_7823.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _7823.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _7823.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _7823.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7834 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7737)\n        {\n            float2 _11795 = sum;\n            _11795.y = _11795.y + _7834;\n            sum = _11795;\n        }\n        else\n        {\n            float2 _11798 = sum;\n            _11798.x = _11798.x + _7834;\n            sum = _11798;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7858 = fa_light_base(param);\n    int param_1 = _7858;\n    int param_2 = _7858 + 1;\n    int param_3 = _7858 + 2;\n    int param_4 = _7858 + 4;\n    float4 _7880 = fa_light_texel(param_4);\n    int param_5 = _7858 + 5;\n    float4 _7885 = fa_light_texel(param_5);\n    int param_6 = _7858 + 6;\n    float4 _7890 = fa_light_texel(param_6);\n    float _7891 = _7890.w;\n    float3 _7896 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7898 = _7891 < 1.5f;\n    bool _7905;\n    if (_7898)\n    {\n        _7905 = dot(normalize(fa_light_texel(param_3).xyz), _7896) >= 0.0f;\n    }\n    else\n    {\n        _7905 = _7898;\n    }\n    if (_7905)\n    {\n        return 0.0f.xxx;\n    }\n    bool _7914 = (_7891 > 0.5f) && _7898;\n    float _7918 = _7914 ? 1.0539000034332275390625f : 1.0f;\n    float3 _7921 = _7880.xyz;\n    float _7923 = _7880.w;\n    float3 _7929 = _7885.xyz;\n    float _7931 = _7885.w;\n    float3 up = _7929 * (_7931 * _7918);\n    float _7937;\n    if (_7914)\n    {\n        _7937 = (3.1415927410125732421875f * _7923) * _7923;\n    }\n    else\n    {\n        _7937 = (4.0f * _7923) * _7931;\n    }\n    if (_7891 > 1.5f)\n    {\n        float3 _7963 = cross(_7921, -_7896);\n        float3 perp = _7963;\n        float _7967 = dot(_7963, _7963);\n        float3 _7970;\n        if (_7967 > 1.0000000133514319600180897396058e-10f)\n        {\n            _7970 = perp * rsqrt(_7967);\n        }\n        else\n        {\n            _7970 = _7929;\n        }\n        perp = _7970;\n        up = _7970 * _7931;\n    }\n    float _7991 = max(_7937, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _8001 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _8001;\n    float3 param_10 = n;\n    float3 param_11 = _7896;\n    float3 param_12 = _8001;\n    float3 param_13 = n;\n    float3 param_14 = _7921 * (_7923 * _7918);\n    float3 param_15 = _8001;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _8032 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _8032;\n    float2 param_21 = _8032 + float2(64.0f, 0.0f);\n    float4 _8042 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7891;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _8054 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8054.x) + (((f0 * _8042.x) + ((f90.xxx - f0) * _8042.y)) * _8054.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_7896, _7896)) + _7991) / _7991) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5746 = 1.0f / alpha;\n    return ((2.0f + _5746) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _5746)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _5781 = max(dot(L.nc, l), 0.0f);\n    float _5787 = max(dot(L.nc, h), 0.0f);\n    float _5796 = ((_5787 * _5787) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _5796) * _5796)) * (0.5f / max(lerp((2.0f * _5781) * L.coat_ndv, _5781 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _5781)) * _5781;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _8091;\n    if (L.sheen_on)\n    {\n        _8091 = L.sheen_scale;\n    }\n    else\n    {\n        _8091 = 1.0f;\n    }\n    float3 result = base * (L.keep * _8091);\n    float3 _8104 = normalize(l + v);\n    int param = li;\n    float3 _8115 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8124 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8104), 0.0f);\n        float param_3 = _8124;\n        float param_4 = ndv;\n        result += ((L.sheen * _8115) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _8124)) * _8124) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _8104;\n        float param_8 = max(dot(v, _8104), 0.0f);\n        result += (_8115 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5649 = tdh / at;\n    float _5653 = bdh / ab;\n    float _5665 = ((_5649 * _5649) + (_5653 * _5653)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _5665) * _5665);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _5849 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _5853 = max(_5849 * 0.25f, 1.0f);\n    float _5875 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5879 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _5875) * pow(sqrt(max(1.0f - (_5875 * _5875), 0.0f)), _5849)) * (_5849 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _5879) * pow(sqrt(max(1.0f - (_5879 * _5879), 0.0f)), _5853)) * (_5853 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5926 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _5939 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6005 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _6005) * _6005);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_5939 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5926);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _5939;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_5939 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5926, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _5926));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _4911 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _4914 = _4911.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_4914 * _4914, exp2((-9.27999973297119140625f) * ndv)) * _4914) + _4911.y)) + _4911.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _4342 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4349 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4356 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4362 = dot(bx.xyz, d);\n    float _4366 = dot(by.xyz, d);\n    float _4370 = dot(bz.xyz, d);\n    float _4376;\n    if (_4362 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4376 = (1.0f - _4342) / _4362;\n    }\n    else\n    {\n        float _4390;\n        if (_4362 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4390 = ((-1.0f) - _4342) / _4362;\n        }\n        else\n        {\n            _4390 = 1000000015047466219876688855040.0f;\n        }\n        _4376 = _4390;\n    }\n    float tx = _4376;\n    float _4407;\n    if (_4366 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4407 = (1.0f - _4349) / _4366;\n    }\n    else\n    {\n        float _4420;\n        if (_4366 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4420 = ((-1.0f) - _4349) / _4366;\n        }\n        else\n        {\n            _4420 = 1000000015047466219876688855040.0f;\n        }\n        _4407 = _4420;\n    }\n    float ty = _4407;\n    float _4436;\n    if (_4370 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4436 = (1.0f - _4356) / _4370;\n    }\n    else\n    {\n        float _4449;\n        if (_4370 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4449 = ((-1.0f) - _4356) / _4370;\n        }\n        else\n        {\n            _4449 = 1000000015047466219876688855040.0f;\n        }\n        _4436 = _4449;\n    }\n    float _4461 = tx;\n    float _4464 = (_4461 > 0.0f) ? _4461 : 1000000015047466219876688855040.0f;\n    tx = _4464;\n    float _4465 = ty;\n    float _4468 = (_4465 > 0.0f) ? _4465 : 1000000015047466219876688855040.0f;\n    ty = _4468;\n    float _4478 = min(_4464, min(_4468, (_4436 > 0.0f) ? _4436 : 1000000015047466219876688855040.0f));\n    if (_4478 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _4494 = (fa_world_pos + (d * _4478)) - posw.xyz;\n    float3 _4499;\n    if (dot(_4494, _4494) > 1.0000000133514319600180897396058e-10f)\n    {\n        _4499 = normalize(_4494);\n    }\n    else\n    {\n        _4499 = d;\n    }\n    return _4499;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _4174;\n    if (lv == 0)\n    {\n        _4174 = 0.0f;\n    }\n    else\n    {\n        _4174 = res + 2.0f;\n    }\n    float _4184;\n    if (lv == 0)\n    {\n        _4184 = 0.0f;\n    }\n    else\n    {\n        _4184 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_4174, _4184)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _4230;\n    if (res > 64.5f)\n    {\n        _4230 = 5.0f;\n    }\n    else\n    {\n        _4230 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4245 = clamp(rough, 0.0f, 1.0f) * (_4230 - 1.0f);\n    int _4252 = int(min(floor(_4245), _4230 - 2.0f));\n    float _4257 = _4245 - float(_4252);\n    float3 param = d;\n    float2 _4261 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4252;\n    float2 param_4 = _4261;\n    float3 _4271 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4257 < 0.00200000009499490261077880859375f)\n    {\n        return _4271;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4252 + 1;\n    float2 param_8 = _4261;\n    return lerp(_4271, fa_probe_level(param_5, param_6, param_7, param_8), _4257.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _4525 = (1.0f - _715_fa_rpa_tile.w) - _715_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _4529 = _4525 > 0.0005000000237487256526947021484375f;\n    bool _4536;\n    if (_4529)\n    {\n        _4536 = _715_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _4536 = _4529;\n    }\n    if (_4536)\n    {\n        float _4542 = rough * rough;\n        float _4573 = 0.60000002384185791015625f * _4542;\n        outc = lerp(lerp(_715_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_715_fa_env_horizon.xyz, _715_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _4542)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _4573, 0.0500000007450580596923828125f + _4573, d.y).xxx), ((_715_fa_env_sky.xyz + _715_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_4542 * 0.60000002384185791015625f).xxx) * _4525;\n    }\n    float4 _4637;\n    float4 _4658;\n    float4 _4672;\n    float4 _4686;\n    float4 _4700;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _715_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _4525;\n        bool _4627;\n        if (_4529)\n        {\n            _4627 = _715_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _4627 = _4529;\n        }\n        bool run = _4627;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4637 = _715_fa_rpa_tile;\n            }\n            else\n            {\n                _4637 = _715_fa_rpb_tile;\n            }\n            origin = _4637.xy;\n            res = _4637.z;\n            wgt = _4637.w;\n            run = _4637.w > 0.0f;\n            if (t == 1)\n            {\n                _4658 = _715_fa_rpa_pos;\n            }\n            else\n            {\n                _4658 = _715_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4672 = _715_fa_rpa_bx;\n            }\n            else\n            {\n                _4672 = _715_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4686 = _715_fa_rpa_by;\n            }\n            else\n            {\n                _4686 = _715_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4700 = _715_fa_rpa_bz;\n            }\n            else\n            {\n                _4700 = _715_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4658;\n                float4 param_2 = _4672;\n                float4 param_3 = _4686;\n                float4 param_4 = _4700;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _5469 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5469, _5469) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_5469), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _5497;\n            if (L.aniso >= 0.0f)\n            {\n                _5497 = L.b;\n            }\n            else\n            {\n                _5497 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_5497, v), _5497), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _5528 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5528.x) + (L.f90.xxx * _5528.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5598 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _5598.x) + _5598.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_715_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_715_fa_ct_a.z, y);\n}\n\nfloat4 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0));\n}\n\nfloat4 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _6465 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _6469 = fa_xm_origin(param_1);\n    float2 _6475 = (uv * _6465) - 0.5f.xx;\n    float2 _6478 = frac(_6475);\n    float2 _6481 = floor(_6475);\n    float2 param_2 = _6465;\n    float2 param_3 = _6469;\n    float2 param_4 = _6481;\n    float2 param_5 = _6465;\n    float2 param_6 = _6469;\n    float2 param_7 = _6481 + float2(1.0f, 0.0f);\n    float2 param_8 = _6465;\n    float2 param_9 = _6469;\n    float2 param_10 = _6481 + float2(0.0f, 1.0f);\n    float2 param_11 = _6465;\n    float2 param_12 = _6469;\n    float2 param_13 = _6481 + 1.0f.xx;\n    float4 _6523 = _6478.x.xxxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6523), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6523), _6478.y.xxxx);\n}\n\nfloat4 fa_xm_sample(float2 uv, float lod)\n{\n    float _6542 = max(_715_fa_tr_b.w - 1.0f, 0.0f);\n    float _6546 = clamp(lod, 0.0f, _6542);\n    int _6550 = int(floor(_6546));\n    int param = _6550;\n    float2 param_1 = uv;\n    float4 c = fa_xm_level(param, param_1);\n    float _6560 = float(_6550);\n    float _6561 = _6546 - _6560;\n    bool _6563 = _6561 > 0.001000000047497451305389404296875f;\n    bool _6570;\n    if (_6563)\n    {\n        _6570 = _6560 < _6542;\n    }\n    else\n    {\n        _6570 = _6563;\n    }\n    if (_6570)\n    {\n        int param_2 = _6550 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _6561.xxxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6596 = fa_env_brdf(param, param_1);\n    float3 _6620 = ((1.0f.xxx - clamp((f0 * _6596.x) + (f90.xxx * _6596.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _6620;\n    float _6626 = max(s.thickness, 0.0f);\n    bool _6631 = _6626 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _6631)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _6626);\n    }\n    bool _6656 = _715_fa_tr_a.w > 1.5f;\n    bool _6662;\n    if (_6656)\n    {\n        _6662 = _715_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _6662 = _6656;\n    }\n    bool _6669;\n    if (!_6662)\n    {\n        _6669 = _715_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _6669 = _6662;\n    }\n    if (_6669)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _6684 = float4(fa_world_pos, 1.0f);\n    float _6689 = dot(_715_fa_ct_vpw, _6684);\n    float2 uv0 = 0.5f.xx;\n    if (_6689 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _6707 = float2(dot(_715_fa_ct_vpx, _6684), dot(_715_fa_ct_vpy, _6684)) / _6689.xx;\n        float _6715;\n        if (_715_fa_ct_a.y > 0.5f)\n        {\n            _6715 = (_6707.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6715 = 0.5f - (_6707.y * 0.5f);\n        }\n        uv0 = float2((_6707.x * 0.5f) + 0.5f, _6715);\n    }\n    if (_715_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _6736 = fa_xm_size(param_2);\n        float2 _6744 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _6736);\n        if (fa_screen_tex.Load(int3(int2(_6744), 0)).w > 0.5f)\n        {\n            int _6764 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6787 = abs(dx) > _6764;\n                    bool _6795;\n                    if (!_6787)\n                    {\n                        _6795 = abs(dy) > _6764;\n                    }\n                    else\n                    {\n                        _6795 = _6787;\n                    }\n                    if (_6795)\n                    {\n                        continue;\n                    }\n                    float4 _6816 = fa_screen_tex.Load(int3(int2(clamp(_6744 + float2(float(dx), float(dy)), 0.0f.xx, _6736 - 1.0f.xx)), 0));\n                    if (_6816.w > 0.5f)\n                    {\n                        acc += _6816.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _6620 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_6631)\n    {\n        float4 _6864 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _6626), 1.0f);\n        float _6869 = dot(_715_fa_ct_vpw, _6864);\n        uv = 0.5f.xx;\n        if (_6869 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _6886 = float2(dot(_715_fa_ct_vpx, _6864), dot(_715_fa_ct_vpy, _6864)) / _6869.xx;\n            float _6894;\n            if (_715_fa_ct_a.y > 0.5f)\n            {\n                _6894 = (_6886.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _6894 = 0.5f - (_6886.y * 0.5f);\n            }\n            uv = float2((_6886.x * 0.5f) + 0.5f, _6894);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_715_fa_tr_b.w - 1.0f, 0.0f);\n    float4 _6928 = fa_xm_sample(param_3, param_4);\n    bool _6932 = _715_fa_tr_a.w > 1.10000002384185791015625f;\n    bool _6938;\n    if (_6932)\n    {\n        _6938 = _715_fa_tr_a.w < 1.5f;\n    }\n    else\n    {\n        _6938 = _6932;\n    }\n    if (_6938)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx) * (1.0f - clamp(_6928.w, 0.0f, 1.0f)), 0.0f, 0.980000019073486328125f);\n    }\n    return through * _6928.xyz;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2412_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3371 = int(_2412_fa_shadow_cfg.x + 0.5f);\n    float _3381 = dot(world - _2412_fa_shadow_eye.xyz, _2412_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3386 = _3371 > 0;\n    bool _3395;\n    if (_3386)\n    {\n        int param = _3371 - 1;\n        _3395 = _3381 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3395 = _3386;\n    }\n    if (_3395)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3401 = _3371 > 1;\n        bool _3408;\n        if (_3401)\n        {\n            _3408 = _3381 > _2412_fa_shadow_split.x;\n        }\n        else\n        {\n            _3408 = _3401;\n        }\n        if (_3408)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3414 = _3371 > 2;\n        bool _3421;\n        if (_3414)\n        {\n            _3421 = _3381 > _2412_fa_shadow_split.y;\n        }\n        else\n        {\n            _3421 = _3414;\n        }\n        if (_3421)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3427 = _3371 > 3;\n        bool _3434;\n        if (_3427)\n        {\n            _3434 = _3381 > _2412_fa_shadow_split.z;\n        }\n        else\n        {\n            _3434 = _3427;\n        }\n        if (_3434)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8262 = int2(frag) & int2(3, 3);\n    int _8265 = _8262.x;\n    int _8268 = _8262.y;\n    int _8269 = _8268 & 1;\n    int _8282 = _8268 >> 1;\n    return (float((4 * ((2 * ((_8265 & 1) ^ _8269)) + _8269)) + ((2 * ((_8265 >> 1) ^ _8282)) + _8282)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8305 = _715_fa_retro.z > 0.5f;\n    if (_8305)\n    {\n        float3 param = c;\n        float3 _8310 = fa_linear_to_srgb(param);\n        c = _8310;\n    }\n    float _8315 = exp2(_715_fa_retro.x) - 1.0f;\n    float _8320;\n    if (_715_fa_retro.y > 0.5f)\n    {\n        float _8330;\n        if (gl_FragCoord.x >= _715_fa_stereo_px.x)\n        {\n            _8330 = _715_fa_stereo_px.x;\n        }\n        else\n        {\n            _8330 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8330, 0.0f);\n        _8320 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8320 = 0.5f;\n    }\n    c = floor((c * _8315) + _8320.xxx) / _8315.xxx;\n    if (_8305)\n    {\n        float3 param_2 = c;\n        float3 _8360 = fa_srgb_to_linear(param_2);\n        c = _8360;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _11044 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11044 = -_11044;\n    }\n    float2 param = fa_uv;\n    float2 _10177 = fa_retro_uv(param);\n    bool _10184 = _715_fa_stereo_px.x > 0.0f;\n    bool _10192;\n    if (_10184)\n    {\n        _10192 = gl_FragCoord.x >= _715_fa_stereo_px.x;\n    }\n    else\n    {\n        _10192 = _10184;\n    }\n    float4 _10193;\n    if (_10192)\n    {\n        _10193 = _715_fa_camera_pos_r;\n    }\n    else\n    {\n        _10193 = _715_fa_camera_pos;\n    }\n    float3 _10205 = normalize(_10193.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _11057 = { fa_world_pos, _11044, fa_world_tangent, _10177, fa_vertex_color, _10205, gl_FrontFacing };\n    SurfaceInput param_2 = _11057;\n    Surface _10213 = fa_standard_surface(param_2);\n    float3 _11075 = _10213.albedo;\n    float _11076 = _10213.alpha;\n    float3 _11077 = _10213.normal;\n    float _11078 = _10213.metallic;\n    float _11079 = _10213.roughness;\n    float _11080 = _10213.occlusion;\n    float3 _11081 = _10213.emission;\n    float _11082 = _10213.clearcoat;\n    float _11083 = _10213.clearcoat_roughness;\n    float3 _11084 = _10213.sheen_color;\n    float _11085 = _10213.sheen_roughness;\n    float _11086 = _10213.anisotropy;\n    float _11087 = _10213.anisotropy_rotation;\n    float _11088 = _10213.specular;\n    float _11089 = _10213.ior;\n    float3 _11090 = _10213.specular_color;\n    float _11091 = _10213.transmission;\n    float _11092 = _10213.thickness;\n    float3 _11093 = _10213.attenuation_color;\n    float _11094 = _10213.attenuation_distance;\n    float _11095 = _10213.hair;\n    float _11096 = _10213.hair_shift;\n    float _11097 = _10213.hair_secondary_shift;\n    float3 _11098 = _10213.hair_secondary_color;\n    float _11099 = _10213.hair_wrap;\n    float2 _11100 = _10213.hair_flow;\n    SurfaceInput _11065 = { fa_world_pos, _11044, fa_world_tangent, _10177, fa_vertex_color, _10205, gl_FrontFacing };\n    SurfaceInput param_3 = _11065;\n    Surface param_4 = _10213;\n    surface(param_3, param_4);\n    _11075 = param_4.albedo;\n    _11076 = param_4.alpha;\n    _11077 = param_4.normal;\n    _11078 = param_4.metallic;\n    _11079 = param_4.roughness;\n    _11080 = param_4.occlusion;\n    _11081 = param_4.emission;\n    _11082 = param_4.clearcoat;\n    _11083 = param_4.clearcoat_roughness;\n    _11084 = param_4.sheen_color;\n    _11085 = param_4.sheen_roughness;\n    _11086 = param_4.anisotropy;\n    _11087 = param_4.anisotropy_rotation;\n    _11088 = param_4.specular;\n    _11089 = param_4.ior;\n    _11090 = param_4.specular_color;\n    _11091 = param_4.transmission;\n    _11092 = param_4.thickness;\n    _11093 = param_4.attenuation_color;\n    _11094 = param_4.attenuation_distance;\n    _11095 = param_4.hair;\n    _11096 = param_4.hair_shift;\n    _11097 = param_4.hair_secondary_shift;\n    _11098 = param_4.hair_secondary_color;\n    _11099 = param_4.hair_wrap;\n    _11100 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _11044;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11075 = param_7;\n    _11077 = param_8;\n    if (_715_fa_emissive.w < 0.5f)\n    {\n        Surface _11206 = { _11075, _11076, _11077, _11078, _11079, _11080, _11081, _11082, _11083, _11084, _11085, _11086, _11087, _11088, _11089, _11090, _11091, _11092, _11093, _11094, _11095, _11096, _11097, _11098, _11099, _11100 };\n        Surface param_9 = _11206;\n        float3 param_10 = _11044;\n        fa_apply_weather(param_9, param_10);\n        _11075 = param_9.albedo;\n        _11076 = param_9.alpha;\n        _11077 = param_9.normal;\n        _11078 = param_9.metallic;\n        _11079 = param_9.roughness;\n        _11080 = param_9.occlusion;\n        _11081 = param_9.emission;\n        _11082 = param_9.clearcoat;\n        _11083 = param_9.clearcoat_roughness;\n        _11084 = param_9.sheen_color;\n        _11085 = param_9.sheen_roughness;\n        _11086 = param_9.anisotropy;\n        _11087 = param_9.anisotropy_rotation;\n        _11088 = param_9.specular;\n        _11089 = param_9.ior;\n        _11090 = param_9.specular_color;\n        _11091 = param_9.transmission;\n        _11092 = param_9.thickness;\n        _11093 = param_9.attenuation_color;\n        _11094 = param_9.attenuation_distance;\n        _11095 = param_9.hair;\n        _11096 = param_9.hair_shift;\n        _11097 = param_9.hair_secondary_shift;\n        _11098 = param_9.hair_secondary_color;\n        _11099 = param_9.hair_wrap;\n        _11100 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_715_fa_emissive.w > 0.5f)\n    {\n        result = _11075;\n    }\n    else\n    {\n        float3 _10265 = normalize(_11077);\n        float _10272 = clamp(_11078, 0.0f, 1.0f);\n        float _10276 = clamp(_11079, 0.0500000007450580596923828125f, 1.0f);\n        float _10280 = _10276 * _10276;\n        float _10284 = _10280 * _10280;\n        float _10289 = max(dot(_10265, _10205), 9.9999997473787516355514526367188e-05f);\n        float _10295 = 1.0f - _10272;\n        float _10296 = clamp(_11091, 0.0f, 1.0f) * _10295;\n        float3 _10305 = (_11075 * _10295) * (1.0f - _10296);\n        float3 _10312 = lerp(0.039999999105930328369140625f.xxx, _11075, _10272.xxx);\n        float3 f0 = _10312;\n        SurfaceInput _11073 = { fa_world_pos, _11044, fa_world_tangent, _10177, fa_vertex_color, _10205, gl_FrontFacing };\n        SurfaceInput param_11 = _11073;\n        Surface _11259 = { _11075, _11076, _11077, _11078, _11079, _11080, _11081, _11082, _11083, _11084, _11085, _11086, _11087, _11088, _11089, _11090, _11091, _11092, _11093, _11094, _11095, _11096, _11097, _11098, _11099, _11100 };\n        Surface param_12 = _11259;\n        float3 param_13 = _10265;\n        float3 param_14 = _10205;\n        float param_15 = _10272;\n        float param_16 = _10276;\n        float3 param_17 = _10312;\n        FaLayers _10328 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _10265;\n        float3 lit = (fa_indirect_diffuse(param_18) * _10305) * _11080;\n        if (_10328.on)\n        {\n            lit *= _10328.base_scale;\n        }\n        int _10350 = fa_cl_ndir + fa_cl_local;\n        float _10438;\n        for (int ln = 0; ln < _10350; ln++)\n        {\n            int param_19 = ln;\n            int _10363 = fa_cl_light(param_19);\n            int param_20 = _10363;\n            if (fa_baked_keep(param_20) <= 0.0f)\n            {\n                continue;\n            }\n            float3 sgn = _11044;\n            bool _10376 = _715_fa_leaf_a.x > 0.0f;\n            bool _10383;\n            if (_10376)\n            {\n                int param_21 = _10363;\n                _10383 = fa_light_type(param_21) < 2.5f;\n            }\n            else\n            {\n                _10383 = _10376;\n            }\n            if (_10383)\n            {\n                int param_22 = _10363;\n                float3 param_23 = fa_world_pos;\n                float3 param_24 = _11044;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24);\n            }\n            int param_25 = _10363;\n            float3 param_26 = fa_world_pos;\n            float3 param_27 = sgn;\n            LightSample _10402 = fa_light_shadowed(param_25, param_26, param_27);\n            float _10409 = dot(_10265, _10402.direction);\n            float _10410 = max(_10409, 0.0f);\n            float _10416 = _10402.attenuation * _10402.shadow;\n            float3 _10421 = normalize(_10402.direction + _10205);\n            float _10426 = max(dot(_10265, _10421), 0.0f);\n            float _10431 = max(dot(_10205, _10421), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_10328.on)\n                {\n                    _10438 = _10328.f90;\n                }\n                else\n                {\n                    _10438 = 1.0f;\n                }\n                int param_28 = _10363;\n                float3 param_29 = fa_world_pos;\n                float3 param_30 = _10265;\n                float3 param_31 = _10205;\n                float3 param_32 = _10305;\n                float3 param_33 = f0;\n                float param_34 = _10438;\n                float param_35 = _10276;\n                float param_36 = _10289;\n                float param_37 = _10416;\n                float3 area = fa_area_shade(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37);\n                if (_10328.on)\n                {\n                    FaLayers param_38 = _10328;\n                    float3 param_39 = area;\n                    int param_40 = _10363;\n                    float3 param_41 = _10265;\n                    float3 param_42 = _10205;\n                    float3 param_43 = _10402.direction;\n                    float param_44 = _10289;\n                    float param_45 = _10416;\n                    area = fa_area_layers(param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10328.on)\n                {\n                    FaLayers param_46 = _10328;\n                    float3 param_47 = _10305;\n                    float3 param_48 = f0;\n                    float3 param_49 = _10265;\n                    float3 param_50 = _10205;\n                    float3 param_51 = _10402.direction;\n                    float3 param_52 = _10421;\n                    float param_53 = _10410;\n                    float param_54 = _10289;\n                    float param_55 = _10426;\n                    float param_56 = _10431;\n                    float param_57 = _10280;\n                    float param_58 = _10284;\n                    int param_59 = _10363;\n                    lit += (fa_layers_light(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58) * ((fa_light_rgb(param_59) * fa_light_tint) * _10416));\n                }\n                else\n                {\n                    float _10540 = ((_10426 * _10426) * (_10284 - 1.0f)) + 1.0f;\n                    int param_60 = _10363;\n                    lit += (((_10305 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _10431, 5.0f))) * (((_10284 / ((3.1415927410125732421875f * _10540) * _10540)) * (0.5f / max(lerp((2.0f * _10410) * _10289, _10410 + _10289, _10280), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _10410))) * (fa_light_rgb(param_60) * fa_light_tint)) * (_10410 * _10416));\n                }\n            }\n            if (_10376 && (!fa_light_is_area))\n            {\n                float _10608 = clamp(-_10409, 0.0f, 1.0f);\n                if (_10608 > 0.0f)\n                {\n                    int param_61 = _10363;\n                    lit += (((_10305 * _715_fa_leaf_b.xyz) * (fa_light_rgb(param_61) * fa_light_tint)) * (((_10416 * _10608) * pow(clamp(dot(_10205, -_10402.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _715_fa_leaf_a.y)) * _715_fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_62 = _10328;\n        float3 param_63 = _10265;\n        float3 param_64 = _10205;\n        float3 param_65 = f0;\n        float param_66 = _10276;\n        float param_67 = _11080;\n        lit += fa_layers_ibl(param_62, param_63, param_64, param_65, param_66, param_67);\n        if (_10296 > 0.0f)\n        {\n            float _10669;\n            if (_10328.on)\n            {\n                _10669 = _10328.f90;\n            }\n            else\n            {\n                _10669 = 1.0f;\n            }\n            float _10677;\n            if (_10328.on)\n            {\n                _10677 = _10328.base_scale;\n            }\n            else\n            {\n                _10677 = 1.0f;\n            }\n            Surface _11286 = { _11075, _11076, _11077, _11078, _11079, _11080, _11081, _11082, _11083, _11084, _11085, _11086, _11087, _11088, _11089, _11090, _11091, _11092, _11093, _11094, _11095, _11096, _11097, _11098, _11099, _11100 };\n            Surface param_68 = _11286;\n            float3 param_69 = _10265;\n            float3 param_70 = _10205;\n            float param_71 = _10276;\n            float3 param_72 = f0;\n            float param_73 = _10669;\n            float param_74 = _10677;\n            float param_75 = _10296;\n            float param_76 = fa_tr_blend;\n            float3 _10701 = fa_transmitted(param_68, param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76);\n            fa_tr_blend = param_76;\n            lit += _10701;\n        }\n        result = lit;\n    }\n    float3 _10708 = result;\n    float3 _10709 = _10708 + _11081;\n    result = _10709;\n    float3 param_77 = _10709;\n    float3 param_78 = fa_world_pos;\n    result = fa_shadow_debug(param_77, param_78);\n    bool _10718 = _715_fa_fog.w > 0.0f;\n    bool _10725;\n    if (!_10718)\n    {\n        _10725 = _715_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _10725 = _10718;\n    }\n    if (_10725)\n    {\n        bool _10741;\n        if (_10184)\n        {\n            _10741 = gl_FragCoord.x >= _715_fa_stereo_px.x;\n        }\n        else\n        {\n            _10741 = _10184;\n        }\n        float4 _10742;\n        if (_10741)\n        {\n            _10742 = _715_fa_camera_pos_r;\n        }\n        else\n        {\n            _10742 = _715_fa_camera_pos;\n        }\n        float3 _10752 = fa_world_pos - _10742.xyz;\n        float _10758 = dot(_10752, _715_fa_fog_c.xyz);\n        bool _10762 = _715_fa_fog_c.w > 0.5f;\n        float _10763;\n        if (_10762)\n        {\n            _10763 = _10758;\n        }\n        else\n        {\n            _10763 = length(_10752);\n        }\n        float _10775 = _10763 - _715_fa_fog_b.x;\n        if (_10775 > 0.0f)\n        {\n            float _10784 = _715_fa_fog.w * _10775;\n            float tau = _10784 * _10784;\n            if (_715_fa_fog_b.y > 0.0f)\n            {\n                float _10800;\n                if (_10762)\n                {\n                    _10800 = fa_world_pos.y - (_715_fa_fog_c.y * _10758);\n                }\n                else\n                {\n                    bool _10820;\n                    if (_10184)\n                    {\n                        _10820 = gl_FragCoord.x >= _715_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _10820 = _10184;\n                    }\n                    float4 _10821;\n                    if (_10820)\n                    {\n                        _10821 = _715_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _10821 = _715_fa_camera_pos;\n                    }\n                    _10800 = _10821.y;\n                }\n                float _10840 = lerp(_10800, fa_world_pos.y, clamp(_715_fa_fog_b.x / _10763, 0.0f, 1.0f));\n                float _10844 = fa_world_pos.y - _10840;\n                float _10849 = _10840 - _715_fa_fog_b.z;\n                float _10854 = fa_world_pos.y - _715_fa_fog_b.z;\n                bool _10857 = _10849 <= 0.0f;\n                bool _10858 = !_10857;\n                bool _10864;\n                if (_10858)\n                {\n                    _10864 = _715_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10864 = _10857;\n                }\n                float _10865;\n                if (_10864)\n                {\n                    _10865 = _715_fa_fog_b.y;\n                }\n                else\n                {\n                    _10865 = _715_fa_fog_b.y * exp(-min(_715_fa_fog_b.w * _10849, 80.0f));\n                }\n                bool _10892;\n                if (_10858)\n                {\n                    _10892 = _715_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10892 = _10857;\n                }\n                float _10893;\n                if (_10892)\n                {\n                    _10893 = _715_fa_fog_b.y * _10849;\n                }\n                else\n                {\n                    _10893 = (_715_fa_fog_b.y * (1.0f - exp(-min(_715_fa_fog_b.w * _10849, 80.0f)))) / _715_fa_fog_b.w;\n                }\n                bool _10918 = _10854 <= 0.0f;\n                bool _10925;\n                if (!_10918)\n                {\n                    _10925 = _715_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10925 = _10918;\n                }\n                float _10926;\n                if (_10925)\n                {\n                    _10926 = _715_fa_fog_b.y * _10854;\n                }\n                else\n                {\n                    _10926 = (_715_fa_fog_b.y * (1.0f - exp(-min(_715_fa_fog_b.w * _10854, 80.0f)))) / _715_fa_fog_b.w;\n                }\n                float _10953;\n                if (abs(_10844) < 0.001000000047497451305389404296875f)\n                {\n                    _10953 = _10865;\n                }\n                else\n                {\n                    _10953 = (_10926 - _10893) / _10844;\n                }\n                tau += (_10775 * max(_10953, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_715_fa_retro.w > 0.5f)\n            {\n                f = clamp((_10763 - _715_fa_retro_b.x) / max(_715_fa_retro_b.y - _715_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _715_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    float _11001 = fa_tr_blend;\n    float _11004 = max(_11001, min(fa_water_see, 0.980000019073486328125f));\n    fa_tr_blend = _11004;\n    if (_11004 > 0.0f)\n    {\n        float _11010 = 1.0f - fa_tr_blend;\n        result /= _11010.xxx;\n        _11076 *= _11010;\n    }\n    if (_715_fa_retro.x > 0.0f)\n    {\n        float3 param_79 = result;\n        float3 _11027 = fa_retro_depth(param_79);\n        result = _11027;\n    }\n    fa_frag_color = float4(result, _11076);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_715",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2412",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_715",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2412",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_715",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2412",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_715",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2412",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer points : register(t5);\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _218_fa_camera_pos : packoffset(c0);\n    float4 _218_fa_ambient : packoffset(c1);\n    float4 _218_fa_base_color : packoffset(c2);\n    float4 _218_fa_emissive : packoffset(c3);\n    float4 _218_fa_model_emissive : packoffset(c4);\n    float4 _218_fa_pbr : packoffset(c5);\n    float4 _218_fa_maps : packoffset(c6);\n    float4 _218_fa_fog : packoffset(c7);\n    float4 _218_fa_fog_b : packoffset(c8);\n    float4 _218_fa_fog_c : packoffset(c9);\n    float4 _218_fa_counts : packoffset(c10);\n    float4 _218_fa_env_sky : packoffset(c11);\n    float4 _218_fa_env_horizon : packoffset(c12);\n    float4 _218_fa_time : packoffset(c13);\n    float4 _218_fa_cl_vpx : packoffset(c14);\n    float4 _218_fa_cl_vpy : packoffset(c15);\n    float4 _218_fa_cl_vpw : packoffset(c16);\n    float4 _218_fa_cl_fwd : packoffset(c17);\n    float4 _218_fa_cl_grid : packoffset(c18);\n    float4 _218_fa_cl_info : packoffset(c19);\n    float4 _218_fa_layers_a : packoffset(c20);\n    float4 _218_fa_layers_b : packoffset(c21);\n    float4 _218_fa_layers_c : packoffset(c22);\n    float4 _218_fa_layers_d : packoffset(c23);\n    float4 _218_fa_ct_a : packoffset(c24);\n    float4 _218_fa_ct_b : packoffset(c25);\n    float4 _218_fa_ct_vpx : packoffset(c26);\n    float4 _218_fa_ct_vpy : packoffset(c27);\n    float4 _218_fa_ct_vpw : packoffset(c28);\n    float4 _218_fa_ct_fwd : packoffset(c29);\n    float4 _218_fa_tr_a : packoffset(c30);\n    float4 _218_fa_tr_b : packoffset(c31);\n    float4 _218_fa_probe_sh[9] : packoffset(c32);\n    float4 _218_fa_atlas : packoffset(c41);\n    float4 _218_fa_rpa_tile : packoffset(c42);\n    float4 _218_fa_rpa_pos : packoffset(c43);\n    float4 _218_fa_rpa_bx : packoffset(c44);\n    float4 _218_fa_rpa_by : packoffset(c45);\n    float4 _218_fa_rpa_bz : packoffset(c46);\n    float4 _218_fa_rpb_tile : packoffset(c47);\n    float4 _218_fa_rpb_pos : packoffset(c48);\n    float4 _218_fa_rpb_bx : packoffset(c49);\n    float4 _218_fa_rpb_by : packoffset(c50);\n    float4 _218_fa_rpb_bz : packoffset(c51);\n    float4 _218_fa_gi : packoffset(c52);\n    float4 _218_fa_gi_px : packoffset(c53);\n    float4 _218_fa_retro : packoffset(c54);\n    float4 _218_fa_retro_b : packoffset(c55);\n    float4 _218_fa_layers_e : packoffset(c56);\n    float4 _218_fa_layers_f : packoffset(c57);\n    float4 _218_fa_leaf_a : packoffset(c58);\n    float4 _218_fa_leaf_b : packoffset(c59);\n    float4 _218_fa_weather : packoffset(c60);\n    float4 _218_fa_weather2 : packoffset(c61);\n    float4 _218_fa_weather3 : packoffset(c62);\n    float4 _218_fa_weather4 : packoffset(c63);\n    float4 _218_fa_camera_pos_r : packoffset(c64);\n    float4 _218_fa_stereo_px : packoffset(c65);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_water_see;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _223;\n    if (_218_fa_retro_b.z > 0.5f)\n    {\n        _223 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _223 = uv;\n    }\n    return _223;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _201 = fa_linear_to_srgb(param);\n        c = _201;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _210 = fa_srgb_to_linear(param_1);\n            c = _210;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _68;\n    if (i.front_facing)\n    {\n        _68 = i.world_normal;\n    }\n    else\n    {\n        _68 = -i.world_normal;\n    }\n    float3 _93 = normalize(i.world_tangent.xyz - (_68 * dot(_68, i.world_tangent.xyz)));\n    float3 _121 = normalize(((_93 * m.x) + ((cross(_68, _93) * i.world_tangent.w) * m.y)) + (_68 * m.z));\n    float3 _124;\n    if (i.front_facing)\n    {\n        _124 = _121;\n    }\n    else\n    {\n        _124 = -_121;\n    }\n    return _124;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _218_fa_env_horizon.w);\n    float param = _218_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _276 = fa_tex_fix(param_2, param_3);\n    float4 _991 = base_t;\n    _991.x = _276.x;\n    _991.y = _276.y;\n    _991.z = _276.z;\n    base_t = _991;\n    float4 _291 = (_991 * _218_fa_base_color) * i.vertex_color;\n    float3 _934 = i.world_normal;\n    float2 _957 = 0.0f.xx;\n    if (_218_fa_maps.z > 0.5f)\n    {\n        float param_4 = _218_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _218_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _329 = fa_tex_fix(param_6, param_7);\n        float3 m = (_329 * 2.0f) - 1.0f.xxx;\n        bool _337 = _218_fa_layers_f.w > 0.5f;\n        bool _344;\n        if (_337)\n        {\n            _344 = _218_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _344 = _337;\n        }\n        if (_344)\n        {\n            _957 = m.xy;\n        }\n        else\n        {\n            float3 _353 = m;\n            float2 _355 = _353.xy * _218_fa_maps.x;\n            float3 _999 = _353;\n            _999.x = _355.x;\n            _999.y = _355.y;\n            m = _999;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _999;\n            _934 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _218_fa_env_horizon.w);\n    float param_10 = _218_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _386 = fa_tex_fix(param_12, param_13);\n    float4 _1002 = mrt;\n    _1002.x = _386.x;\n    _1002.y = _386.y;\n    _1002.z = _386.z;\n    mrt = _1002;\n    float4 _418 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _218_fa_env_horizon.w);\n    float param_14 = _218_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _418.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _430 = fa_tex_fix(param_16, param_17);\n    float param_18 = _218_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _218_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _462 = fa_tex_fix(param_20, param_21);\n    float _939 = _218_fa_layers_a.x;\n    float _940 = _218_fa_layers_a.y;\n    float _943 = _218_fa_layers_a.z;\n    float _942 = _218_fa_layers_b.w;\n    float _945 = _218_fa_layers_c.x;\n    if (_218_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_218_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _939 *= _430.y;\n            _940 *= _430.z;\n            _942 *= _418.w;\n        }\n        if (_218_fa_layers_c.z > 1.5f)\n        {\n            _943 *= mrt.x;\n            _945 *= mrt.w;\n        }\n    }\n    Surface _984 = { _291.xyz, _291.w, _934, clamp(_218_fa_pbr.x * _386.z, 0.0f, 1.0f), clamp(_218_fa_pbr.y * _386.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_218_fa_maps.y * (_430.x - 1.0f)), _218_fa_emissive.xyz + (_218_fa_model_emissive.xyz * _462), _939, _940, _218_fa_layers_b.xyz, _942, _943, _218_fa_layers_a.w, _945, _218_fa_layers_c.y, _218_fa_layers_d.xyz, _218_fa_tr_a.x, _218_fa_tr_a.y, _218_fa_tr_b.xyz, _218_fa_tr_a.z, _218_fa_layers_e.x, _218_fa_layers_e.y, _218_fa_layers_e.z, _218_fa_layers_f.xyz, _218_fa_layers_e.w, _957 };\n    return _984;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * asfloat(points.Load(28)));\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _805 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _805 = -_805;\n    }\n    float2 param = fa_uv;\n    float2 _632 = fa_retro_uv(param);\n    bool _640 = _218_fa_stereo_px.x > 0.0f;\n    bool _648;\n    if (_640)\n    {\n        _648 = gl_FragCoord.x >= _218_fa_stereo_px.x;\n    }\n    else\n    {\n        _648 = _640;\n    }\n    float4 _649;\n    if (_648)\n    {\n        _649 = _218_fa_camera_pos_r;\n    }\n    else\n    {\n        _649 = _218_fa_camera_pos;\n    }\n    float3 _662 = normalize(_649.xyz - fa_world_pos);\n    SurfaceInput _818 = { fa_world_pos, _805, fa_world_tangent, _632, fa_vertex_color, _662, gl_FrontFacing };\n    SurfaceInput param_1 = _818;\n    SurfaceInput _826 = { fa_world_pos, _805, fa_world_tangent, _632, fa_vertex_color, _662, gl_FrontFacing };\n    SurfaceInput param_2 = _826;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _677 = normalize(param_3.normal);\n    float3 _692 = normalize(float3(dot(fa_pre_r0, _677), dot(fa_pre_r1, _677), dot(fa_pre_r2, _677)));\n    float _704 = _692.z;\n    float2 e = _692.xy / ((abs(_692.x) + abs(_692.y)) + abs(_704)).xx;\n    if (_704 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _747 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _754;\n    if (_747)\n    {\n        _754 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _754 = _747;\n    }\n    if (_754)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_218",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_218",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_218",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_218",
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
