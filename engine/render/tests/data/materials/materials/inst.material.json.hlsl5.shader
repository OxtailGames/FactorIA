{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "5f2db08f44a3252c0f73314675e5b456247d8a75f9c1e69f7456a0b6644cdc2d",
  "slang": "hlsl5",
  "params": [
    "boost"
  ],
  "textures": [],
  "instanced": [
    {
      "name": "raise",
      "vec4": 0,
      "offset": 0,
      "components": 1
    },
    {
      "name": "tint",
      "vec4": 1,
      "offset": 0,
      "components": 4
    }
  ],
  "instanceVec4": 2,
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _73_fa_view_proj : packoffset(c0);\n    row_major float4x4 _73_fa_light_vp : packoffset(c4);\n    float4 _73_fa_uv_scale : packoffset(c8);\n    float4 _73_fa_time : packoffset(c9);\n    float4 _73_fa_lm_so : packoffset(c10);\n    float4 _73_fa_retro : packoffset(c11);\n    float4 _73_fa_weather : packoffset(c12);\n    float4 _73_fa_weather2 : packoffset(c13);\n    float4 _73_fa_wind_a : packoffset(c14);\n    float4 _73_fa_wind_b : packoffset(c15);\n    row_major float4x4 _73_fa_view_proj_r : packoffset(c16);\n    float4 _73_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_inst_d0 : TEXCOORD9;\n    float4 fa_inst_d1 : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float3 fa_lm : TEXCOORD7;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic float raise;\nstatic float4 tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _182 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_182 >> 16) & 255), float((_182 >> 8) & 255), float(_182 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _242 = cross(model[1].xyz, model[2].xyz);\n    float _246 = (dot(model[0].xyz, _242) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _514 = { mul(float4(position, 1.0f), model).xyz, (((_242 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _246, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _246), texcoord0 * _73_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _514;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _82 = _73_fa_stereo.x > 0.5f;\n    bool _92;\n    if (_82)\n    {\n        _92 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _92 = _82;\n    }\n    float4x4 _94;\n    if (_92)\n    {\n        _94 = _73_fa_view_proj_r;\n    }\n    else\n    {\n        _94 = _73_fa_view_proj;\n    }\n    return _94;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _111 = _73_fa_retro.x > 0.0f;\n    bool _118;\n    if (_111)\n    {\n        _118 = p.w > 0.0f;\n    }\n    else\n    {\n        _118 = _111;\n    }\n    if (_118)\n    {\n        float2 _131 = float2(_73_fa_retro.x * _73_fa_retro.y, _73_fa_retro.x) * 0.5f;\n        float4 _132 = p;\n        float _135 = p.w;\n        float _146 = p.w;\n        float2 _147 = (floor(((_132.xy / _135.xx) * _131) + 0.5f.xx) / _131) * _146;\n        p.x = _147.x;\n        p.y = _147.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _159;\n    if (_73_fa_retro.z > 0.5f)\n    {\n        _159 = uv * p.w;\n    }\n    else\n    {\n        _159 = uv;\n    }\n    return _159;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _331 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _518 = _331.uv;\n    VertexData param_6 = _331;\n    vertex(param_6);\n    _518 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _360 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _360;\n    float4 param_7 = _360;\n    float4 _363 = fa_retro_snap(param_7);\n    clip = _363;\n    float2 param_8 = _518;\n    float4 param_9 = _363;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_73_fa_stereo.x > 0.5f)\n    {\n        float _382 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _540 = clip;\n        inside = _540.w + (_382 * _540.x);\n        _540.x = (0.5f * _540.x) + ((0.5f * _382) * _540.w);\n        clip = _540;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_inst_v0 = fa_inst_v0;\n    stage_output.fa_inst_v1 = fa_inst_v1;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6578[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _904_fa_camera_pos : packoffset(c0);\n    float4 _904_fa_ambient : packoffset(c1);\n    float4 _904_fa_base_color : packoffset(c2);\n    float4 _904_fa_emissive : packoffset(c3);\n    float4 _904_fa_model_emissive : packoffset(c4);\n    float4 _904_fa_pbr : packoffset(c5);\n    float4 _904_fa_maps : packoffset(c6);\n    float4 _904_fa_fog : packoffset(c7);\n    float4 _904_fa_fog_b : packoffset(c8);\n    float4 _904_fa_fog_c : packoffset(c9);\n    float4 _904_fa_counts : packoffset(c10);\n    float4 _904_fa_env_sky : packoffset(c11);\n    float4 _904_fa_env_horizon : packoffset(c12);\n    float4 _904_fa_time : packoffset(c13);\n    float4 _904_fa_cl_vpx : packoffset(c14);\n    float4 _904_fa_cl_vpy : packoffset(c15);\n    float4 _904_fa_cl_vpw : packoffset(c16);\n    float4 _904_fa_cl_fwd : packoffset(c17);\n    float4 _904_fa_cl_grid : packoffset(c18);\n    float4 _904_fa_cl_info : packoffset(c19);\n    float4 _904_fa_layers_a : packoffset(c20);\n    float4 _904_fa_layers_b : packoffset(c21);\n    float4 _904_fa_layers_c : packoffset(c22);\n    float4 _904_fa_layers_d : packoffset(c23);\n    float4 _904_fa_ct_a : packoffset(c24);\n    float4 _904_fa_ct_b : packoffset(c25);\n    float4 _904_fa_ct_vpx : packoffset(c26);\n    float4 _904_fa_ct_vpy : packoffset(c27);\n    float4 _904_fa_ct_vpw : packoffset(c28);\n    float4 _904_fa_ct_fwd : packoffset(c29);\n    float4 _904_fa_tr_a : packoffset(c30);\n    float4 _904_fa_tr_b : packoffset(c31);\n    float4 _904_fa_probe_sh[9] : packoffset(c32);\n    float4 _904_fa_atlas : packoffset(c41);\n    float4 _904_fa_rpa_tile : packoffset(c42);\n    float4 _904_fa_rpa_pos : packoffset(c43);\n    float4 _904_fa_rpa_bx : packoffset(c44);\n    float4 _904_fa_rpa_by : packoffset(c45);\n    float4 _904_fa_rpa_bz : packoffset(c46);\n    float4 _904_fa_rpb_tile : packoffset(c47);\n    float4 _904_fa_rpb_pos : packoffset(c48);\n    float4 _904_fa_rpb_bx : packoffset(c49);\n    float4 _904_fa_rpb_by : packoffset(c50);\n    float4 _904_fa_rpb_bz : packoffset(c51);\n    float4 _904_fa_gi : packoffset(c52);\n    float4 _904_fa_gi_px : packoffset(c53);\n    float4 _904_fa_retro : packoffset(c54);\n    float4 _904_fa_retro_b : packoffset(c55);\n    float4 _904_fa_layers_e : packoffset(c56);\n    float4 _904_fa_layers_f : packoffset(c57);\n    float4 _904_fa_leaf_a : packoffset(c58);\n    float4 _904_fa_leaf_b : packoffset(c59);\n    float4 _904_fa_weather : packoffset(c60);\n    float4 _904_fa_weather2 : packoffset(c61);\n    float4 _904_fa_weather3 : packoffset(c62);\n    float4 _904_fa_weather4 : packoffset(c63);\n    float4 _904_fa_camera_pos_r : packoffset(c64);\n    float4 _904_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2601_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2601_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2601_fa_shadow_info[4] : packoffset(c20);\n    float4 _2601_fa_shadow_split : packoffset(c24);\n    float4 _2601_fa_shadow_cfg : packoffset(c25);\n    float4 _2601_fa_shadow_bias : packoffset(c26);\n    float4 _2601_fa_shadow_eye : packoffset(c27);\n    float4 _2601_fa_shadow_fwd : packoffset(c28);\n    float4 _2601_fa_shadow_lcfg : packoffset(c29);\n    float4 _2601_fa_vsm_win[12] : packoffset(c30);\n    float4 _2601_fa_vsm_ax : packoffset(c42);\n    float4 _2601_fa_vsm_ay : packoffset(c43);\n    float4 _2601_fa_vsm_az : packoffset(c44);\n    float4 _2601_fa_vsm_sel : packoffset(c45);\n    float4 _2601_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _9765_boost : packoffset(c0);\n    float _9765_fa_pad0 : packoffset(c0.y);\n    float _9765_fa_pad1 : packoffset(c0.z);\n    float _9765_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float3 fa_lm : TEXCOORD7;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\nstatic float raise;\nstatic float4 tint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _9833;\n    if (_904_fa_retro_b.z > 0.5f)\n    {\n        _9833 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9833 = uv;\n    }\n    return _9833;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1863 = _904_fa_cl_info.x < 0.0f;\n    bool _1870;\n    if (!_1863)\n    {\n        _1870 = _904_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1870 = _1863;\n    }\n    bool _1878;\n    if (!_1870)\n    {\n        _1878 = _904_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1878 = _1870;\n    }\n    bool _1885;\n    if (!_1878)\n    {\n        _1885 = _904_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1885 = _1878;\n    }\n    bool _1892;\n    if (!_1885)\n    {\n        _1892 = _904_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1892 = _1885;\n    }\n    if (_1892)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1902 = float4(world_pos, 1.0f);\n    float _1908 = dot(_904_fa_cl_vpw, _1902);\n    if (!(_1908 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1930 = float2(dot(_904_fa_cl_vpx, _1902), dot(_904_fa_cl_vpy, _1902)) / _1908.xx;\n    int _1934 = int(_904_fa_cl_grid.x);\n    int _1938 = int(_904_fa_cl_grid.y);\n    int param = (int(_904_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_904_fa_cl_fwd.xyz, world_pos) + _904_fa_cl_fwd.w, _904_fa_cl_grid.w) / _904_fa_cl_grid.w) * _904_fa_cl_grid.z)), 0, int(_904_fa_cl_info.y) - 1) * _1938) + clamp(int(floor(((_1930.y * 0.5f) + 0.5f) * _904_fa_cl_grid.y)), 0, _1938 - 1)) * _1934)) + clamp(int(floor(((_1930.x * 0.5f) + 0.5f) * _904_fa_cl_grid.x)), 0, _1934 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _2014 = fa_cluster_texel(param);\n    return int2(int(_2014.x), int(_2014.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _8523 = dot(_904_fa_ct_fwd.xyz, world_pos) + _904_fa_ct_fwd.w;\n    float _8526 = fwidth(_8523);\n    bool _8529 = _904_fa_ct_b.y > 0.5f;\n    bool _8536;\n    if (!_8529)\n    {\n        _8536 = _904_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _8536 = _8529;\n    }\n    if (_8536)\n    {\n        fa_rt_slope = min(1.5f * _8526, 0.100000001490116119384765625f * _8523);\n    }\n    fa_cl_ndir = int(_904_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8551 = fa_cluster_lookup(param);\n    fa_cl_slot = _8551.x;\n    fa_cl_local = _8551.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _9817 = fa_linear_to_srgb(param);\n        c = _9817;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _9825 = fa_srgb_to_linear(param_1);\n            c = _9825;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _712;\n    if (i.front_facing)\n    {\n        _712 = i.world_normal;\n    }\n    else\n    {\n        _712 = -i.world_normal;\n    }\n    float3 _736 = normalize(i.world_tangent.xyz - (_712 * dot(_712, i.world_tangent.xyz)));\n    float3 _763 = normalize(((_736 * m.x) + ((cross(_712, _736) * i.world_tangent.w) * m.y)) + (_712 * m.z));\n    float3 _766;\n    if (i.front_facing)\n    {\n        _766 = _763;\n    }\n    else\n    {\n        _766 = -_763;\n    }\n    return _766;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _904_fa_env_horizon.w);\n    float param = _904_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _9979 = fa_tex_fix(param_2, param_3);\n    float4 _14816 = base_t;\n    _14816.x = _9979.x;\n    _14816.y = _9979.y;\n    _14816.z = _9979.z;\n    base_t = _14816;\n    float4 _9993 = (_14816 * _904_fa_base_color) * i.vertex_color;\n    float3 _14489 = i.world_normal;\n    float2 _14512 = 0.0f.xx;\n    if (_904_fa_maps.z > 0.5f)\n    {\n        float param_4 = _904_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _904_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _10028 = fa_tex_fix(param_6, param_7);\n        float3 m = (_10028 * 2.0f) - 1.0f.xxx;\n        bool _10035 = _904_fa_layers_f.w > 0.5f;\n        bool _10042;\n        if (_10035)\n        {\n            _10042 = _904_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _10042 = _10035;\n        }\n        if (_10042)\n        {\n            _14512 = m.xy;\n        }\n        else\n        {\n            float3 _10051 = m;\n            float2 _10053 = _10051.xy * _904_fa_maps.x;\n            float3 _14824 = _10051;\n            _14824.x = _10053.x;\n            _14824.y = _10053.y;\n            m = _14824;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _14824;\n            _14489 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _904_fa_env_horizon.w);\n    float param_10 = _904_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _10083 = fa_tex_fix(param_12, param_13);\n    float4 _14827 = mrt;\n    _14827.x = _10083.x;\n    _14827.y = _10083.y;\n    _14827.z = _10083.z;\n    mrt = _14827;\n    float4 _10113 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _904_fa_env_horizon.w);\n    float param_14 = _904_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _10113.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _10124 = fa_tex_fix(param_16, param_17);\n    float param_18 = _904_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _904_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _10156 = fa_tex_fix(param_20, param_21);\n    float _14494 = _904_fa_layers_a.x;\n    float _14495 = _904_fa_layers_a.y;\n    float _14498 = _904_fa_layers_a.z;\n    float _14497 = _904_fa_layers_b.w;\n    float _14500 = _904_fa_layers_c.x;\n    if (_904_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_904_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _14494 *= _10124.y;\n            _14495 *= _10124.z;\n            _14497 *= _10113.w;\n        }\n        if (_904_fa_layers_c.z > 1.5f)\n        {\n            _14498 *= mrt.x;\n            _14500 *= mrt.w;\n        }\n    }\n    Surface _14539 = { _9993.xyz, _9993.w, _14489, clamp(_904_fa_pbr.x * _10083.z, 0.0f, 1.0f), clamp(_904_fa_pbr.y * _10083.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_904_fa_maps.y * (_10124.x - 1.0f)), _904_fa_emissive.xyz + (_904_fa_model_emissive.xyz * _10156), _14494, _14495, _904_fa_layers_b.xyz, _14497, _14498, _904_fa_layers_a.w, _14500, _904_fa_layers_c.y, _904_fa_layers_d.xyz, _904_fa_tr_a.x, _904_fa_tr_a.y, _904_fa_tr_b.xyz, _904_fa_tr_a.z, _904_fa_layers_e.x, _904_fa_layers_e.y, _904_fa_layers_e.z, _904_fa_layers_f.xyz, _904_fa_layers_e.w, _14512 };\n    return _14539;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * _9765_boost);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2094 = rect.zw - rect.xy;\n    float2 _2098 = _2094 * atlas;\n    float2 _2102 = ddx * _2098;\n    float2 _2106 = ddy * _2098;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2094), clamp(0.5f * log2(max(max(dot(_2102, _2102), dot(_2106, _2106)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2139 = _904_fa_counts.y < 0.5f;\n    bool _2146;\n    if (!_2139)\n    {\n        _2146 = _904_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2146 = _2139;\n    }\n    if (_2146)\n    {\n        return;\n    }\n    float3 _2152 = ddx(world_pos);\n    float3 _2155 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2159 = fa_cluster_texel(param);\n    int _2163 = int(_2159.w);\n    if (_2163 < 1)\n    {\n        return;\n    }\n    int _2173 = int(_904_fa_counts.y + 0.5f);\n    int param_1 = _2173;\n    float4 _2177 = fa_light_texel(param_1);\n    float2 _2180 = _2177.yz;\n    int _2184 = int(_2177.w);\n    int param_2 = _2173 + 1;\n    float4 _2189 = fa_light_texel(param_2);\n    float _2190 = _2189.x;\n    int _2196 = int(_904_fa_counts.w + 0.5f) - 1;\n    int _2200 = int(_2159.z);\n    float3 _2465;\n    for (int k = 0; k < _2163; k++)\n    {\n        int _2213 = _2200 + k;\n        int param_3 = _2184 + (_2213 >> 2);\n        int _2230 = (_2173 + 2) + (int(fa_light_texel(param_3)[_2213 & 3]) * 7);\n        int param_4 = _2230 + 6;\n        float4 _2235 = fa_light_texel(param_4);\n        if (((int(_2235.w + 0.5f) >> _2196) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2230;\n        float4 _2250 = fa_light_texel(param_5);\n        int param_6 = _2230 + 1;\n        float4 _2255 = fa_light_texel(param_6);\n        int param_7 = _2230 + 2;\n        float4 _2260 = fa_light_texel(param_7);\n        float3 _2263 = _2250.xyz;\n        float _2268 = dot(_2263, world_pos) + _2250.w;\n        float3 _2270 = _2255.xyz;\n        float _2275 = dot(_2270, world_pos) + _2255.w;\n        float3 _2277 = _2260.xyz;\n        float _2282 = dot(_2277, world_pos) + _2260.w;\n        bool _2287 = abs(_2268) > 0.5f;\n        bool _2295;\n        if (!_2287)\n        {\n            _2295 = abs(_2275) > 0.5f;\n        }\n        else\n        {\n            _2295 = _2287;\n        }\n        bool _2303;\n        if (!_2295)\n        {\n            _2303 = abs(_2282) > 0.5f;\n        }\n        else\n        {\n            _2303 = _2295;\n        }\n        if (_2303)\n        {\n            continue;\n        }\n        float _2318 = clamp(dot(geo_normal, normalize(_2277)) * _2235.z, 0.0f, 1.0f);\n        if (_2318 <= 0.0f)\n        {\n            continue;\n        }\n        float _2338 = (clamp((0.5f - abs(_2282)) * 10.0f, 0.0f, 1.0f) * _2318) * _2235.x;\n        float2 _2346 = float2(_2268 + 0.5f, 0.5f - _2275);\n        float2 _2356 = float2(dot(_2263, _2152), dot(_2270, _2152));\n        float2 _2366 = float2(dot(_2263, _2155), dot(_2270, _2155));\n        int param_8 = _2230 + 5;\n        float4 _2371 = fa_light_texel(param_8);\n        int param_9 = _2230 + 3;\n        float4 _2376 = fa_light_texel(param_9);\n        int param_10 = _2230 + 4;\n        float4 _2381 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2371.xyz;\n        bool _2391 = _2376.z > _2376.x;\n        if (_2391)\n        {\n            float4 param_11 = _2376;\n            float2 param_12 = _2346;\n            float2 param_13 = _2180;\n            float2 param_14 = _2356;\n            float2 param_15 = _2366;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2190 > 0.5f) && (_2190 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2417 = fa_dc_to_linear(param_16);\n                float4 _14590 = tx;\n                _14590.x = _2417.x;\n                _14590.y = _2417.y;\n                _14590.z = _2417.z;\n                tx = _14590;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2338 * tex_a) * _2371.w, 0.0f, 1.0f).xxx);\n        if (_2381.z > _2381.x)\n        {\n            float4 param_17 = _2381;\n            float2 param_18 = _2346;\n            float2 param_19 = _2180;\n            float2 param_20 = _2356;\n            float2 param_21 = _2366;\n            float4 _2461 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2190 > 1.5f)\n            {\n                float3 param_22 = _2461.xyz;\n                float3 _2471 = fa_dc_to_srgb(param_22);\n                _2465 = _2471;\n            }\n            else\n            {\n                _2465 = _2461.xyz;\n            }\n            float3 _2480 = (_2465 * 2.0f) - 1.0f.xxx;\n            float2 _2485 = _2480.xy * _2235.y;\n            float3 _2507 = (normalize(_2263) * _2485.x) + (normalize(_2270) * _2485.y);\n            float3 _2510 = normalize(normal);\n            normal = normalize(lerp(_2510, normalize((_2510 * max(_2480.z, 0.0500000007450580596923828125f)) + (_2507 - (_2510 * dot(_2510, _2507)))), clamp(_2338 * (_2391 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _10485 = ix < org.x;\n    bool _10494;\n    if (!_10485)\n    {\n        _10494 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10494 = _10485;\n    }\n    bool _10502;\n    if (!_10494)\n    {\n        _10502 = iz < org.y;\n    }\n    else\n    {\n        _10502 = _10494;\n    }\n    bool _10511;\n    if (!_10502)\n    {\n        _10511 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10511 = _10502;\n    }\n    if (_10511)\n    {\n        return 0.0f;\n    }\n    int _10521 = ((ix & 31) * 32) + (iz & 31);\n    int _10526 = base + (_10521 >> 2);\n    float4 _10537 = fa_light_tex.Load(int3(int2(_10526 & 1023, _10526 >> 10), 0));\n    int _10540 = _10521 & 3;\n    float _10544;\n    if (_10540 == 0)\n    {\n        _10544 = _10537.x;\n    }\n    else\n    {\n        float _10552;\n        if (_10540 == 1)\n        {\n            _10552 = _10537.y;\n        }\n        else\n        {\n            float _10560;\n            if (_10540 == 2)\n            {\n                _10560 = _10537.z;\n            }\n            else\n            {\n                _10560 = _10537.w;\n            }\n            _10552 = _10560;\n        }\n        _10544 = _10552;\n    }\n    return float(y < (_10544 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_904_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _10590 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _10595 = _10590.xz - 0.5f.xx;\n    float2 _10598 = floor(_10595);\n    float2 _10602 = _10595 - _10598;\n    int _10606 = int(_10598.x);\n    int _10610 = int(_10598.y);\n    int _10614 = int(_904_fa_weather3.x);\n    int2 _10622 = int2(int(_904_fa_weather3.y), int(_904_fa_weather3.z));\n    int param = _10606;\n    int param_1 = _10610;\n    float _10630 = _10590.y;\n    float param_2 = _10630;\n    int param_3 = _10614;\n    int2 param_4 = _10622;\n    int _10638 = _10606 + 1;\n    int param_5 = _10638;\n    int param_6 = _10610;\n    float param_7 = _10630;\n    int param_8 = _10614;\n    int2 param_9 = _10622;\n    int _10652 = _10610 + 1;\n    int param_10 = _10606;\n    int param_11 = _10652;\n    float param_12 = _10630;\n    int param_13 = _10614;\n    int2 param_14 = _10622;\n    int param_15 = _10638;\n    int param_16 = _10652;\n    float param_17 = _10630;\n    int param_18 = _10614;\n    int2 param_19 = _10622;\n    float _10682 = _10602.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _10682), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _10682), _10602.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _904_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _10272 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _10282 = _10272 + dot(_10272, _10272.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_10282.x + _10282.y) * _10282.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _10296 = floor(p);\n    float2 _10299 = frac(p);\n    float2 _10307 = (_10299 * _10299) * (3.0f.xx - (_10299 * 2.0f));\n    float2 _10312 = mod(_10296, period.xx);\n    float2 _10319 = mod(_10296 + 1.0f.xx, period.xx);\n    float2 param = _10312;\n    float2 param_1 = float2(_10319.x, _10312.y);\n    float _10331 = _10307.x;\n    float2 param_2 = float2(_10312.x, _10319.y);\n    float2 param_3 = _10319;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _10331), lerp(fa_hash21(param_2), fa_hash21(param_3), _10331), _10307.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _10374 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_10374 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _10382 = xz * 3.0f;\n    float2 _10388 = mod(floor(_10382), 3840.0f.xx);\n    float2 param = _10388 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _10406 = frac(_10382) - 0.5f.xx;\n    float2 param_1 = _10388 + 3.0f.xx;\n    float2 param_2 = _10388 + 29.0f.xx;\n    float2 _10424 = _10406 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _10388 + 17.0f.xx;\n    float _10436 = frac((_904_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _10439 = length(_10424);\n    float _10444 = _10439 - (_10436 * 0.3499999940395355224609375f);\n    return (_10424 / max(_10439, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_10444 * 70.0f) * (((1.0f - _10436) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_10444)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_10406.x), abs(_10406.y))))) * _10374);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _10698 = clamp(_904_fa_weather.x, 0.0f, 1.0f);\n    float wet = _10698;\n    float _10702 = clamp(_904_fa_weather.y, 0.0f, 1.0f);\n    float snow = _10702;\n    float _10706 = clamp(_904_fa_weather.w, 0.0f, 1.0f);\n    float pud = _10706;\n    if (((_10698 <= 0.0f) && (_10702 <= 0.0f)) && (_10706 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _10724 = 1.0f - fa_shelter(param);\n    float _10726 = wet;\n    float _10727 = _10726 * _10724;\n    wet = _10727;\n    float _10729 = snow;\n    float _10730 = _10729 * _10724;\n    snow = _10730;\n    float _10732 = pud;\n    float _10733 = _10732 * _10724;\n    pud = _10733;\n    if (((_10727 <= 0.0f) && (_10730 <= 0.0f)) && (_10733 <= 0.0f))\n    {\n        return;\n    }\n    float3 _10748 = s.normal;\n    float _10752 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_10748).y);\n    float _10755 = s.metallic;\n    float _10757 = 1.0f - clamp(_10755, 0.0f, 1.0f);\n    float _10761 = 1.0f - _10752;\n    float _10762 = wet * _10761;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _10762) * _10757));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _10762);\n    float _10785 = (0.300000011920928955078125f * _10762) * _10757;\n    if (_10785 > s.clearcoat)\n    {\n        s.clearcoat = _10785;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _10798;\n    if (pud > 0.0f)\n    {\n        _10798 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _10798 = 0.0f;\n    }\n    if (_10798 > 0.0f)\n    {\n        float2 _10816 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _10816 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_10816 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _10849 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _10798) * _10761;\n        if (_10849 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _10849.xxx);\n            float _10864 = clamp(_904_fa_weather2.x, 0.0f, 1.0f);\n            if (_10864 > 0.0f)\n            {\n                float2 param_5 = _10816;\n                float param_6 = _10864;\n                float param_7 = fa_footprint;\n                float2 _10876 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_10876.x, 0.0f, _10876.y) * _10849);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _10849));\n            s.metallic *= (1.0f - _10849);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _10849);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _10849);\n            s.clearcoat = max(s.clearcoat, _10849);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_904_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_10752 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _10761;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _10752);\n    s.clearcoat *= _10761;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _11578 = float(3 << rootLevel);\n    float span = _11578;\n    float3 _11584 = floor(rel / _11578.xxx);\n    bool _11587 = any(bool3(_11584.x < 0.0f.xxx.x, _11584.y < 0.0f.xxx.y, _11584.z < 0.0f.xxx.z));\n    bool _11595;\n    if (!_11587)\n    {\n        _11595 = any(bool3(_11584.x >= dims.x, _11584.y >= dims.y, _11584.z >= dims.z));\n    }\n    else\n    {\n        _11595 = _11587;\n    }\n    if (_11595)\n    {\n        return 0;\n    }\n    int _11615 = int((_11584.x + (dims.x * (_11584.y + (dims.y * _11584.z)))) + 0.5f);\n    int param = base + (_11615 / 4);\n    int code = int(fa_light_texel(param)[_11615 & 3]);\n    float3 org = _11584 * span;\n    int _11633 = rootLevel + 2;\n    for (int k = 0; (k < _11633) && (code > 0); k++)\n    {\n        float _11646 = span;\n        float _11647 = _11646 * 0.5f;\n        span = _11647;\n        float3 _11649 = org;\n        float3 _11654 = step(_11649 + _11647.xxx, rel);\n        org = _11649 + (_11654 * _11647);\n        int _11672 = int(((_11654.x + (2.0f * _11654.y)) + (4.0f * _11654.z)) + 0.5f);\n        int param_1 = (base + code) + (_11672 / 4);\n        code = int(fa_light_texel(param_1)[_11672 & 3]);\n    }\n    int _11689;\n    if (code < 0)\n    {\n        _11689 = -code;\n    }\n    else\n    {\n        _11689 = 0;\n    }\n    return _11689;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5722_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5722_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5683 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5686 = _5683.x;\n    float _5688 = _5683.z;\n    float2 e = float2(_5686, _5688);\n    if (_5683.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5688)) * ((_5686 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5686)) * ((_5688 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _11704 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _11712 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _11720 = fa_light_texel(param_2);\n    float _11724 = max(_11704.w, 9.9999997473787516355514526367188e-05f);\n    float3 _11732 = (fa_world_pos - _11704.xyz) / _11724.xxx;\n    int _11739 = region + int(_11720.x + 0.5f);\n    int param_3 = _11739;\n    float3 param_4 = _11732;\n    float3 param_5 = _11712.xyz;\n    int param_6 = int(_11712.w + 0.5f);\n    int _11753 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_11753 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _11767 = _11732 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _11771 = _11739 + _11753;\n    int param_7 = _11771;\n    float4 _11773 = fa_light_texel(param_7);\n    bool _11777 = _11773.x < 0.0f;\n    int _11780;\n    if (_11777)\n    {\n        _11780 = min(int(_11773.y + 0.5f), 8);\n    }\n    else\n    {\n        _11780 = 1;\n    }\n    float _11794 = 0.3257350027561187744140625f * n.y;\n    float _11798 = 0.3257350027561187744140625f * n.z;\n    float _11802 = 0.3257350027561187744140625f * n.x;\n    float _11809 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _11816 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _11825 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _11832 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _11845 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _11855 = 8 + int(_11720.w);\n    int _11867;\n    float _12023;\n    float _12036;\n    float _12050;\n    for (int i = 0; i < _11780; i++)\n    {\n        if (_11777)\n        {\n            int param_8 = (_11771 + 1) + (i / 4);\n            _11867 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _11867 = _11753;\n        }\n        float4 brick = _11773;\n        if (_11777)\n        {\n            int param_9 = _11739 + _11867;\n            brick = fa_light_texel(param_9);\n        }\n        int _11900 = int(brick.x + 0.5f);\n        int _11903 = _11900 & 15;\n        float _11907 = float(1 << _11903);\n        bool _11910 = !_11777;\n        bool _11916;\n        if (_11910)\n        {\n            _11916 = (_11900 & 16) != 0;\n        }\n        else\n        {\n            _11916 = _11910;\n        }\n        bool _11920 = (_11900 & 32) != 0;\n        float3 spot = _11732;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_11777)\n        {\n            float3 _11929 = spot;\n            float3 _11938 = clamp(_11929, brick.yzw, brick.yzw + (3.0f * _11907).xxx);\n            float _11945 = 1.0f - (length(_11929 - _11938) / _11907);\n            within = _11945;\n            spot = _11938;\n            if (!(_11945 > 0.0f))\n            {\n                continue;\n            }\n            float _11955 = 1.0f - within;\n            pull = within / max(_11955 * _11955, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _11724 * _11907;\n            info.x = float(_11903);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _11982 = (spot - brick.yzw) / _11907.xxx;\n        float3 _11985 = floor(_11982);\n        float3 _11986 = clamp(_11985, 0.0f.xxx, 2.0f.xxx);\n        float3 _11991 = clamp(_11982 - _11986, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _11855; k++)\n        {\n            float _12009 = float(k & 1);\n            float _12013 = float((k >> 1) & 1);\n            float _12017 = float((k >> 2) & 1);\n            if (_12009 > 0.5f)\n            {\n                _12023 = _11991.x;\n            }\n            else\n            {\n                _12023 = 1.0f - _11991.x;\n            }\n            if (_12013 > 0.5f)\n            {\n                _12036 = _11991.y;\n            }\n            else\n            {\n                _12036 = 1.0f - _11991.y;\n            }\n            if (_12017 > 0.5f)\n            {\n                _12050 = _11991.z;\n            }\n            else\n            {\n                _12050 = 1.0f - _11991.z;\n            }\n            float w = (_12023 * _12036) * _12050;\n            float3 _12064 = _11986 + float3(_12009, _12013, _12017);\n            int _12077 = int(((_12064.x + (4.0f * _12064.y)) + (16.0f * _12064.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_11739 + _11867) + 1) + (_12077 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _12097 = int(blocks[_12077 & 3]);\n            if (_12097 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_12097 < 0))\n            {\n                continue;\n            }\n            float2 _12124 = float2(float(_12097 % 102) * 10.0f, 1024.0f + (float(_12097 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_11920)\n            {\n                float2 param_11 = _12124 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _12147 = ((_11767 - (brick.yzw + (_12064 * _11907))) * _11724) - moved;\n            float _12150 = length(_12147);\n            if (_12150 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _12159 = _12147 / _12150.xxx;\n                float _12166 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_12159, n)) * 0.5f);\n                w *= (_12166 * _12166);\n                if (!_11916)\n                {\n                    float3 param_12 = _12159;\n                    float2 param_13 = (_12124 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _12187 = fa_gi_fetch(param_13);\n                    float _12194 = min(_12150 / _11720.y, 1.0f);\n                    float _12197 = _12187.x;\n                    if (_12194 > _12197)\n                    {\n                        float _12210 = max(_12187.y - (_12197 * _12197), 0.0f);\n                        float _12215 = _12194 - _12197;\n                        float _12224 = _12210 / max(_12210 + (_12215 * _12215), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_12224 * _12224) * _12224);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _12124 + float2(0.5f, 10.5f);\n            float4 _12244 = fa_gi_fetch(param_14);\n            float2 param_15 = _12124 + float2(1.5f, 10.5f);\n            float4 _12249 = fa_gi_fetch(param_15);\n            float2 param_16 = _12124 + float2(2.5f, 10.5f);\n            float4 _12254 = fa_gi_fetch(param_16);\n            float2 param_17 = _12124 + float2(3.5f, 10.5f);\n            float4 _12259 = fa_gi_fetch(param_17);\n            float2 param_18 = _12124 + float2(4.5f, 10.5f);\n            float4 _12264 = fa_gi_fetch(param_18);\n            float2 param_19 = _12124 + float2(5.5f, 10.5f);\n            float4 _12269 = fa_gi_fetch(param_19);\n            float2 param_20 = _12124 + float2(6.5f, 10.5f);\n            here += ((((((((((_12244.xyz * 0.2820948064327239990234375f) + (float3(_12244.w, _12249.xy) * _11794)) + (float3(_12249.zw, _12254.x) * _11798)) + (_12254.yzw * _11802)) + (_12259.xyz * _11809)) + (float3(_12259.w, _12264.xy) * _11816)) + (float3(_12264.zw, _12269.x) * _11825)) + (_12269.yzw * _11832)) + (fa_gi_fetch(param_20).xyz * _11845)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _12360 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_12360 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_12360 / total));\n        weights += _12360;\n        if (_11910 || (_12360 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_11985, 1.0f.xxx), 2.0f);\n        }\n        if (_11777 && (_12360 > strongest))\n        {\n            strongest = _12360;\n            spacing = _11724 * _11907;\n            info.x = float(_11903);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _11720.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _12434 = !moving;\n    bool _12441;\n    if (_12434)\n    {\n        _12441 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _12441 = _12434;\n    }\n    if (_12441)\n    {\n        return;\n    }\n    float4 _12446 = slot;\n    float _12448 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _12446;\n    spacing = _12448;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _12457 = left * layer.w;\n    bool _12460 = !(left > 0.001000000047497451305389404296875f);\n    bool _12467;\n    if (!_12460)\n    {\n        _12467 = !(_12457 > 0.0f);\n    }\n    else\n    {\n        _12467 = _12460;\n    }\n    if (_12467)\n    {\n        return;\n    }\n    acc += (layer.xyz * _12457);\n    left -= _12457;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _12485 = int(_904_fa_gi_px.y + 0.5f);\n    int _12490 = int(_904_fa_gi_px.z + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _12490) && (i < 8); i++)\n    {\n        int param = _12485;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _12532 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _12532;\n        if (!(_12532.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_12490 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6503 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6511 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6514 = int(_6503);\n    int _6517 = int(_6511);\n    float _6527 = _6511 - float(_6517);\n    int _6582 = (_6514 * 9) + _6517;\n    int _6602 = ((_6514 + 1) * 9) + _6517;\n    return lerp(lerp(_6578[_6582], _6578[_6582 + 1], _6527), lerp(_6578[_6602], _6578[_6602 + 1], _6527), _6503 - float(_6514));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _14398 = false;\n    float _14399 = 1.0f;\n    float _14400 = 1.0f;\n    float _14401 = 1.0f;\n    float _14402 = 0.0f;\n    float _14403 = 0.0f;\n    float _14404 = 0.0f;\n    float _14405 = 0.0f;\n    float _14407 = 1.0f;\n    bool _14408 = false;\n    float3 _14409 = 0.0f.xxx;\n    float _14410 = 1.0f;\n    float _14411 = 1.0f;\n    float _14412 = 1.0f;\n    float _14413 = 0.0f;\n    float _14414 = 0.0f;\n    float3 _14415 = float3(1.0f, 0.0f, 0.0f);\n    float3 _14416 = float3(0.0f, 0.0f, 1.0f);\n    float _14417 = 1.0f;\n    float _14418 = 1.0f;\n    bool _14419 = false;\n    float _14420 = 0.0f;\n    float3 _14421 = float3(1.0f, 0.0f, 0.0f);\n    float _14422 = 0.0f;\n    float _14423 = 0.0f;\n    float3 _14424 = 1.0f.xxx;\n    float _14425 = 0.0f;\n    float _6661 = clamp(s.specular, 0.0f, 1.0f);\n    float _6665 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6670 = (_6661 != 1.0f) || (_6665 != 1.5f);\n    bool _6678;\n    if (!_6670)\n    {\n        _6678 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6678 = _6670;\n    }\n    if (_6678)\n    {\n        float _6686 = (_6665 - 1.0f) / (_6665 + 1.0f);\n        f0 = lerp(min((_6686 * _6686).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6661, s.albedo, metallic.xxx);\n        _14399 = lerp(_6661, 1.0f, metallic);\n        _14398 = true;\n    }\n    float _6713 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6713 > 0.0f)\n    {\n        float _6721 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _14402 = _6713;\n        _14403 = _6721;\n        float _6728 = _6721 * _6721;\n        _14404 = _6728;\n        _14405 = _6728 * _6728;\n        float _6740 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _14407 = _6740;\n        _14400 = 1.0f - (_6713 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6740, 0.0f, 1.0f), 5.0f))));\n        _14398 = true;\n    }\n    float3 _6759 = max(s.sheen_color, 0.0f.xxx);\n    float _6768 = max(_6759.x, max(_6759.y, _6759.z));\n    if (_6768 > 0.0f)\n    {\n        float _6776 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _14408 = true;\n        _14409 = _6759;\n        _14410 = _6776;\n        _14411 = _6776 * _6776;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6776;\n        float _6793 = fa_sheen_albedo(param, param_1);\n        _14413 = _6793;\n        _14412 = 1.0f - min(_6768 * _6793, 1.0f);\n        _14398 = true;\n    }\n    _14401 = _14400 * _14412;\n    float _6812 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6812 != 0.0f)\n    {\n        float3 _6827 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6827;\n        if (dot(_6827, _6827) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6839 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6839.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6839.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6839.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6843 = t;\n        float3 _6844 = normalize(_6843);\n        t = _6844;\n        float3 _6869 = normalize((_6844 * cos(s.anisotropy_rotation)) + ((cross(n, _6844) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _14415 = _6869;\n        _14416 = cross(n, _6869);\n        float _6879 = roughness * roughness;\n        float _6885 = lerp(_6879, 1.0f, _6812 * _6812);\n        bool _6887 = _6812 > 0.0f;\n        _14417 = _6887 ? _6885 : _6879;\n        _14418 = _6887 ? _6879 : _6885;\n        _14414 = _6812;\n        _14398 = true;\n    }\n    float _6904 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6904 > 0.0f)\n    {\n        float3 _6919 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6919;\n        if (dot(_6919, _6919) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6930 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6930.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6930.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6930.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6934 = t_1;\n        float3 _6935 = normalize(_6934);\n        t_1 = _6935;\n        float3 _6944 = cross(n, _6935) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _14421 = normalize((t_1 * s.hair_flow.x) + (_6944 * s.hair_flow.y));\n        }\n        else\n        {\n            _14421 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6944 * sin(s.anisotropy_rotation)));\n        }\n        _14419 = true;\n        _14420 = _6904;\n        _14422 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _14423 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _14424 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _14425 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6904;\n        _14398 = true;\n    }\n    FaLayers _14454 = { _14398, _14399, _14400, _14401, _14402, _14403, _14404, _14405, i.world_normal, _14407, _14408, _14409, _14410, _14411, _14412, _14413, _14414, _14415, _14416, _14417, _14418, _14419, _14420, _14421, _14422, _14423, _14424, _14425 };\n    return _14454;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_904_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5663 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5663;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_904_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6315 = (1.0f - _904_fa_rpa_tile.w) - _904_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6320 = _904_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6315 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6320)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _904_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6315;\n            }\n        }\n        else\n        {\n            amb = _904_fa_ambient.xyz * _6315;\n        }\n    }\n    bool _6370 = _904_fa_rpa_tile.w > 0.0f;\n    if (_6370)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _904_fa_rpa_tile.xy;\n            float param_4 = _904_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _904_fa_rpa_tile.w);\n        }\n    }\n    bool _6401 = _904_fa_rpb_tile.w > 0.0f;\n    if (_6401)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _904_fa_rpb_tile.xy;\n            float param_7 = _904_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _904_fa_rpb_tile.w);\n        }\n    }\n    if ((_6320 || _6370) || _6401)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _10964 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _10969 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _10974 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _10979 = fa_light_texel(param_3);\n    bool _10982 = _10979.z < 0.5f;\n    bool _10990;\n    if (!_10982)\n    {\n        _10990 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _10990 = _10982;\n    }\n    if (_10990)\n    {\n        return 0.0f.xxx;\n    }\n    float _10997 = max(_10964.w, 9.9999997473787516355514526367188e-05f);\n    float3 _11000 = _10969.xyz;\n    float3 _11004 = _10964.xyz;\n    float3 _11008 = (fa_world_pos - _11004) / _10997.xxx;\n    float3 _11017 = min(_11008 + 0.5f.xxx, (_11000 - 0.5f.xxx) - _11008);\n    float _11026 = min(_11017.x, min(_11017.y, _11017.z));\n    if (!(_11026 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _11041 = _11000 - 1.0f.xxx;\n    float3 _11042 = clamp(_11008, 0.0f.xxx, _11041);\n    float3 _11050 = min(floor(_11042), max(_11000 - 2.0f.xxx, 0.0f.xxx));\n    float3 _11054 = _11042 - _11050;\n    float3 _11065 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _10997));\n    int _11070 = int(_10974.y + 0.5f);\n    float _11075 = 0.3257350027561187744140625f * n.y;\n    float _11079 = 0.3257350027561187744140625f * n.z;\n    float _11083 = 0.3257350027561187744140625f * n.x;\n    float _11090 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _11097 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _11106 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _11113 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _11126 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _11133 = 8 + int(_10979.w);\n    float _11160;\n    float _11173;\n    float _11187;\n    for (int k = 0; k < _11133; k++)\n    {\n        float _11146 = float(k & 1);\n        float _11150 = float((k >> 1) & 1);\n        float _11154 = float((k >> 2) & 1);\n        if (_11146 > 0.5f)\n        {\n            _11160 = _11054.x;\n        }\n        else\n        {\n            _11160 = 1.0f - _11054.x;\n        }\n        if (_11150 > 0.5f)\n        {\n            _11173 = _11054.y;\n        }\n        else\n        {\n            _11173 = 1.0f - _11054.y;\n        }\n        if (_11154 > 0.5f)\n        {\n            _11187 = _11054.z;\n        }\n        else\n        {\n            _11187 = 1.0f - _11054.z;\n        }\n        float _11197 = (_11160 * _11173) * _11187;\n        if (!(_11197 > 0.0f))\n        {\n            continue;\n        }\n        float3 _11210 = min(_11050 + float3(_11146, _11150, _11154), _11041);\n        int _11230 = int(((_10974.x + _11210.x) + (_10969.x * (_11210.y + (_10969.y * _11210.z)))) + 0.5f);\n        float2 _11244 = float2(float(_11230 % _11070) * 10.0f, 1024.0f + (float(_11230 / _11070) * 11.0f));\n        float2 param_4 = _11244 + float2(9.5f, 10.5f);\n        float4 _11252 = fa_gi_fetch(param_4);\n        bool _11255 = _11252.y < 0.5f;\n        bool _11264;\n        if (!_11255)\n        {\n            _11264 = _11252.x > _10979.y;\n        }\n        else\n        {\n            _11264 = _11255;\n        }\n        if (_11264)\n        {\n            continue;\n        }\n        float3 _11276 = _11065 - (_11004 + (_11210 * _10997));\n        float _11279 = length(_11276);\n        float3 _11285 = _11276 / max(_11279, 9.9999997473787516355514526367188e-05f).xxx;\n        float _11295 = max(9.9999997473787516355514526367188e-05f, (dot(-_11285, n) + 1.0f) * 0.5f);\n        float w = _11197 * (_11295 * _11295);\n        float3 param_5 = _11285;\n        float2 param_6 = (_11244 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _11314 = fa_gi_fetch(param_6);\n        float _11321 = _11279 / max(_10974.z, 9.9999997473787516355514526367188e-05f);\n        float _11324 = _11314.x;\n        if (_11321 > _11324)\n        {\n            float _11337 = max(_11314.y - (_11324 * _11324), 0.0f);\n            float _11342 = _11321 - _11324;\n            float _11351 = _11337 / max(_11337 + (_11342 * _11342), 9.9999999600419720025001879548654e-13f);\n            w *= ((_11351 * _11351) * _11351);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _11244 + float2(0.5f, 10.5f);\n        float2 param_8 = _11244 + float2(1.5f, 10.5f);\n        float2 param_9 = _11244 + float2(2.5f, 10.5f);\n        float2 param_10 = _11244 + float2(3.5f, 10.5f);\n        float2 param_11 = _11244 + float2(4.5f, 10.5f);\n        float2 param_12 = _11244 + float2(5.5f, 10.5f);\n        float2 param_13 = _11244 + float2(6.5f, 10.5f);\n        float2 param_14 = _11244 + float2(7.5f, 10.5f);\n        float2 param_15 = _11244 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _11075)) + (fa_gi_fetch(param_9).xyz * _11079)) + (fa_gi_fetch(param_10).xyz * _11083)) + (fa_gi_fetch(param_11).xyz * _11090)) + (fa_gi_fetch(param_12).xyz * _11097)) + (fa_gi_fetch(param_13).xyz * _11106)) + (fa_gi_fetch(param_14).xyz * _11113)) + (fa_gi_fetch(param_15).xyz * _11126)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_11026 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _11475;\n    if (_904_fa_gi.z > 0.5f)\n    {\n        _11475 = _10979.x;\n    }\n    else\n    {\n        _11475 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_10974.w * _11475);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _11495 = _904_fa_stereo_px.x > 0.0f;\n    bool _11503;\n    if (_11495)\n    {\n        _11503 = gl_FragCoord.x >= _904_fa_stereo_px.x;\n    }\n    else\n    {\n        _11503 = _11495;\n    }\n    float4 _11504;\n    if (_11503)\n    {\n        _11504 = _904_fa_camera_pos_r;\n    }\n    else\n    {\n        _11504 = _904_fa_camera_pos;\n    }\n    float3 _11516 = normalize(_11504.xyz - fa_world_pos);\n    int _11521 = int(_904_fa_gi.x + 0.5f);\n    int _11526 = int(_904_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _11526) && (k < 8); k++)\n    {\n        int param = _11521 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _11516;\n        float3 _11551 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _11556 = param_3 * left;\n        acc += (_11551 * _11556);\n        left -= _11556;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _12869 = 1.0f - fa_pv_cover;\n    float left = _12869;\n    if ((_904_fa_gi.y > 0.5f) && (_12869 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _12884 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _12884;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_904_fa_gi_px.x > 0.5f)\n    {\n        float4 _12925 = float4(fa_world_pos, 1.0f);\n        float2 _12944 = float2(dot(_904_fa_ct_vpx, _12925), dot(_904_fa_ct_vpy, _12925)) / max(dot(_904_fa_ct_vpw, _12925), 9.9999997473787516355514526367188e-05f).xx;\n        float _12953;\n        if (_904_fa_ct_a.y > 0.5f)\n        {\n            _12953 = (_12944.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _12953 = 0.5f - (_12944.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_12944.x * 0.5f) + 0.5f, _12953) * _904_fa_ct_a.zw), int2(0, 0), int2(_904_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_904_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _904_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_904_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_904_fa_cl_info.x) + int(_904_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_904_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8491;\n    if (fa_lm.z > 0.5f)\n    {\n        _8491 = 0.0f;\n    }\n    else\n    {\n        _8491 = (1.0f - clamp(_904_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _8504 = _8491 < 1.0f;\n    bool _8510;\n    if (_8504)\n    {\n        int param = li;\n        _8510 = fa_light_baked(param);\n    }\n    else\n    {\n        _8510 = _8504;\n    }\n    return _8510 ? _8491 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _8765 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _8771;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _8771 = normalize(_8765);\n    }\n    else\n    {\n        _8771 = normalize(_8765 - world_pos);\n    }\n    float3 _8786;\n    if (dot(gn, _8771) < 0.0f)\n    {\n        _8786 = -gn;\n    }\n    else\n    {\n        _8786 = gn;\n    }\n    return _8786;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _972_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _972_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1091 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1104 = (c - (ru * hx)) - p;\n        float3 _1110 = ru * (2.0f * hx);\n        float _1116 = max(dot(_1110, _1110), 9.9999999392252902907785028219223e-09f);\n        float _1120 = dot(_1104, _1110);\n        float t = clamp((-_1120) / _1116, 0.0f, 1.0f);\n        if (_1091)\n        {\n            float _1135 = dot(r, _1110);\n            float _1141 = _1116 - (_1135 * _1135);\n            if (abs(_1141) > (9.9999997473787516355514526367188e-06f * _1116))\n            {\n                t = clamp(((dot(r, _1104) * _1135) - _1120) / _1141, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1104) + (_1110 * t);\n    }\n    float3 q = p;\n    float _1173 = dot(r, axis);\n    bool _1181;\n    if (_1091)\n    {\n        _1181 = abs(_1173) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1181 = _1091;\n    }\n    if (_1181)\n    {\n        float _1191 = dot(c - p, axis) / _1173;\n        if (_1191 > 0.0f)\n        {\n            q = p + (r * _1191);\n        }\n    }\n    float3 _1204 = q - c;\n    float2 xy = float2(dot(_1204, ru), dot(_1204, uu));\n    if (shape > 0.5f)\n    {\n        float _1219 = length(xy);\n        if (_1219 > hx)\n        {\n            xy *= (hx / _1219);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _778 = abs(d);\n    float _780 = _778.x;\n    float _782 = _778.y;\n    bool _783 = _780 >= _782;\n    bool _791;\n    if (_783)\n    {\n        _791 = _780 >= _778.z;\n    }\n    else\n    {\n        _791 = _783;\n    }\n    int _792;\n    if (_791)\n    {\n        _792 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _806;\n        if (_782 >= _778.z)\n        {\n            _806 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _806 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _792 = _806;\n    }\n    return _792;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _1011 = dot(d, right);\n    float _1015 = dot(d, up);\n    float _1026;\n    if (((_1011 * _1011) + (_1015 * _1015)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _1026 = atan2(_1015, _1011) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _1026 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_1026 - floor(_1026)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1257 = fa_light_base(param);\n    bool _1261 = _904_fa_ambient.w > 4.5f;\n    int param_1 = _1257;\n    float4 _1265 = fa_light_texel(param_1);\n    int param_2 = _1257 + 1;\n    float4 _1270 = fa_light_texel(param_2);\n    float _1273 = _1270.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1284 = _1261 && (_1273 > 2.5f);\n    fa_light_is_area = _1284;\n    bool _1286 = _1273 < 0.5f;\n    float3 l;\n    if (_1286)\n    {\n        l = normalize(_1265.xyz);\n        if (_1261)\n        {\n            int param_3 = _1257 + 6;\n            float4 _1300 = fa_light_texel(param_3);\n            if (_1300.z > 0.5f)\n            {\n                int param_4 = _1257 + 4;\n                float4 _1310 = fa_light_texel(param_4);\n                int param_5 = _1257 + 5;\n                float4 _1315 = fa_light_texel(param_5);\n                float2 param_6 = _1300.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1310.xyz) * _1310.w, (-dot(world_pos, _1315.xyz)) * _1315.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1345 = _1265.xyz;\n        float3 _1347 = _1345 - world_pos;\n        float3 to_light = _1347;\n        float _1350 = length(_1347);\n        float reach = _1350;\n        bool front = true;\n        if (_1284)\n        {\n            int param_8 = _1257 + 7;\n            reach = max(_1350 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1257 + 4;\n            float4 _1374 = fa_light_texel(param_9);\n            int param_10 = _1257 + 5;\n            float4 _1379 = fa_light_texel(param_10);\n            int param_11 = _1257 + 6;\n            float4 _1384 = fa_light_texel(param_11);\n            float _1385 = _1384.w;\n            int param_12 = _1257 + 2;\n            float3 _1392 = normalize(fa_light_texel(param_12).xyz);\n            bool _1394 = _1385 > 1.5f;\n            bool _1402;\n            if (!_1394)\n            {\n                _1402 = dot(_1392, to_light) < 0.0f;\n            }\n            else\n            {\n                _1402 = _1394;\n            }\n            front = _1402;\n            float3 r = 0.0f.xxx;\n            bool _1408 = _904_fa_stereo_px.x > 0.0f;\n            bool _1419;\n            if (_1408)\n            {\n                _1419 = gl_FragCoord.x >= _904_fa_stereo_px.x;\n            }\n            else\n            {\n                _1419 = _1408;\n            }\n            float4 _1420;\n            if (_1419)\n            {\n                _1420 = _904_fa_camera_pos_r;\n            }\n            else\n            {\n                _1420 = _904_fa_camera_pos;\n            }\n            float3 _1433 = _1420.xyz - world_pos;\n            bool _1437 = dot(n, n) > 0.5f;\n            bool _1445;\n            if (_1437)\n            {\n                _1445 = dot(_1433, _1433) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1445 = _1437;\n            }\n            if (_1445)\n            {\n                r = reflect(-normalize(_1433), normalize(n));\n            }\n            float3 param_13 = _1345;\n            float3 param_14 = _1392;\n            float3 param_15 = _1374.xyz;\n            float3 param_16 = _1379.xyz;\n            float param_17 = _1374.w;\n            float param_18 = _1379.w;\n            float param_19 = _1385;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1481 = length(to_light);\n        dist = _1481;\n        l = to_light / max(_1481, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1495 = reach / max(_1265.w, 0.001000000047497451305389404296875f);\n        float _1501 = clamp(1.0f - (_1495 * _1495), 0.0f, 1.0f);\n        float _1503;\n        if (front)\n        {\n            _1503 = _1501 * _1501;\n        }\n        else\n        {\n            _1503 = 0.0f;\n        }\n        atten = _1503;\n        bool _1514 = _1273 < 2.5f;\n        if ((_1273 > 1.5f) && _1514)\n        {\n            int param_22 = _1257 + 2;\n            float4 _1522 = fa_light_texel(param_22);\n            float _1532 = _1522.w;\n            int param_23 = _1257 + 3;\n            float4 _1537 = fa_light_texel(param_23);\n            float _1538 = _1537.x;\n            float cos_inner = _1538;\n            if (_1538 > 1.5f)\n            {\n                cos_inner = lerp(_1532, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1532, cos_inner, dot(-l, normalize(_1522.xyz)));\n        }\n        if (_1261 && (_1273 < 1.5f))\n        {\n            int param_24 = _1257 + 6;\n            float4 _1562 = fa_light_texel(param_24);\n            if (_1562.z > 0.5f)\n            {\n                float3 _1570 = -to_light;\n                int param_25 = _1257 + 4;\n                int param_26 = _1257 + 5;\n                float3 _1584 = fa_light_texel(param_25).xyz;\n                float3 _1588 = fa_light_texel(param_26).xyz;\n                float3 _1597 = float3(dot(_1570, _1584), dot(_1570, _1588), dot(_1570, cross(_1584, _1588)));\n                float3 param_27 = _1597;\n                int _1601 = fa_cube_face(param_27);\n                int param_28 = _1601;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1628 = float2(dot(_1597, cross(param_29, param_30)), dot(_1597, param_30)) / max(dot(_1597, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1632 = _1601 / 3;\n                float2 param_31 = _1562.xy + (float2(float(_1601 - (_1632 * 3)), float(_1632)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1628.x), 0.5f - (0.5f * _1628.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1257 + 7;\n            float4 _1662 = fa_light_texel(param_33);\n            if (_1662.z > 0.5f)\n            {\n                int param_34 = _1257 + 2;\n                int param_35 = _1257 + 4;\n                int param_36 = _1257 + 5;\n                float2 param_37 = _1662.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1261 && _1514)\n            {\n                int param_42 = _1257 + 6;\n                float4 _1709 = fa_light_texel(param_42);\n                int param_43 = _1257 + 7;\n                float4 _1714 = fa_light_texel(param_43);\n                bool _1717 = _1709.z > 0.5f;\n                bool _1724;\n                if (!_1717)\n                {\n                    _1724 = _1714.z > 0.5f;\n                }\n                else\n                {\n                    _1724 = _1717;\n                }\n                if (_1724)\n                {\n                    int param_44 = _1257 + 2;\n                    float4 _1731 = fa_light_texel(param_44);\n                    float3 _1735 = normalize(_1731.xyz);\n                    int param_45 = _1257 + 4;\n                    float4 _1740 = fa_light_texel(param_45);\n                    int param_46 = _1257 + 5;\n                    float4 _1745 = fa_light_texel(param_46);\n                    if (_1717)\n                    {\n                        float3 _1753 = -to_light;\n                        float _1760 = _1731.w;\n                        float _1776 = 0.5f / max(dot(_1753, _1735) * (sqrt(max(1.0f - (_1760 * _1760), 0.0f)) / max(_1760, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1709.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1753, _1740.xyz) * _1776), 0.5f - (dot(_1753, _1745.xyz) * _1776));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1714.z > 0.5f)\n                    {\n                        float2 param_49 = _1714.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1735;\n                        float3 param_52 = _1740.xyz;\n                        float3 param_53 = _1745.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _14386 = _1270.xyz * atten;\n    if (_1261)\n    {\n        _14386 *= fa_light_tint;\n    }\n    int _1845;\n    if (_1286)\n    {\n        _1845 = 0;\n    }\n    else\n    {\n        _1845 = ((_1273 > 1.5f) && (_1273 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _14397 = { l, _14386, atten, 1.0f, dist, _1845 };\n    return _14397;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2589;\n    if (i == 0)\n    {\n        _2589 = _2601_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2607;\n        if (i == 1)\n        {\n            _2607 = _2601_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2615;\n            if (i == 2)\n            {\n                _2615 = _2601_fa_shadow_split.z;\n            }\n            else\n            {\n                _2615 = _2601_fa_shadow_split.w;\n            }\n            _2607 = _2615;\n        }\n        _2589 = _2607;\n    }\n    return _2589;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2601_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3058 = fa_vsm_texel(param);\n    int _3061 = entry & 3;\n    float _3064;\n    if (_3061 == 0)\n    {\n        _3064 = _3058.x;\n    }\n    else\n    {\n        float _3072;\n        if (_3061 == 1)\n        {\n            _3072 = _3058.y;\n        }\n        else\n        {\n            float _3080;\n            if (_3061 == 2)\n            {\n                _3080 = _3058.z;\n            }\n            else\n            {\n                _3080 = _3058.w;\n            }\n            _3072 = _3080;\n        }\n        _3064 = _3072;\n    }\n    return _3064;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3107 = 0.125f * exp2(float(level));\n    float _3113 = exp2(float(got - level));\n    float _3136 = _3107 * _3113;\n    return float4(_2601_fa_vsm_win[got].xy + (floor((page + floor(((_2601_fa_vsm_win[level].xy - _2601_fa_vsm_win[got].xy) / _3107.xx) + 0.5f.xx)) / _3113.xx) * _3136), _3136, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3155 = 0.125f * exp2(float(level));\n    float2 _3164 = floor((at - _2601_fa_vsm_win[level].xy) / _3155.xx);\n    float _3166 = _3164.x;\n    bool _3167 = _3166 < 0.0f;\n    bool _3174;\n    if (!_3167)\n    {\n        _3174 = _3164.y < 0.0f;\n    }\n    else\n    {\n        _3174 = _3167;\n    }\n    bool _3181;\n    if (!_3174)\n    {\n        _3181 = _3166 >= 64.0f;\n    }\n    else\n    {\n        _3181 = _3174;\n    }\n    bool _3188;\n    if (!_3181)\n    {\n        _3188 = _3164.y >= 64.0f;\n    }\n    else\n    {\n        _3188 = _3181;\n    }\n    if (_3188)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3204 = (int2(_2601_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3164)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3204.y * 64) + _3204.x;\n    float _3216 = fa_vsm_entry(param, param_1);\n    if (_3216 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3228 = (int(_3216 + 0.5f) >> 14) & 15;\n    if (_3228 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3228;\n        float2 param_4 = _3164;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3216);\n    }\n    return float4(_2601_fa_vsm_win[level].xy + (_3164 * _3155), _3155, _3216);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3265 = int(found.w + 0.5f);\n    int _3273 = (_3265 & 16383) - 1;\n    int _3279 = int(_2601_fa_vsm_az.w + 0.5f);\n    float _3283 = found.z * 0.0078125f;\n    float _3288;\n    if (_2601_fa_shadow_bias.y > 0.0f)\n    {\n        _3288 = _2601_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3288 = found.z * 0.01171875f;\n    }\n    float _3301 = _3288 * b.z;\n    int _3327 = _3273 / _3279;\n    float2 _3338 = float2(float(_3273 - (_3327 * _3279)), float(_3327)) * 136.0f;\n    uv = ((_3338 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3301)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2601_fa_vsm_atlas.xy;\n    rect = float4((_3338 + 0.5f.xx) / _2601_fa_vsm_atlas.xy, (_3338 + 135.5f.xx) / _2601_fa_vsm_atlas.xy);\n    float _3372 = max(_2601_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3377;\n    if (_2601_fa_shadow_bias.x > 0.0f)\n    {\n        _3377 = _2601_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3377 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3301)) - _2601_fa_vsm_ax.w) * _2601_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3377 * (1.0f + (0.5f * b.w))) / _3372), _3283, _3372, ((_3283 * min(b.w, 3.0f)) * 0.5f) / _3372);\n    fa_vsm_fresh = float(_3265 >> 18);\n    return (_3265 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2905 = max(_2601_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2910 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2916 = sqrt(1.0f - (_2910 * _2910));\n    float _2924 = min(_2916 / max(_2910, 0.20000000298023223876953125f), 4.0f);\n    float _2929;\n    if (_2601_fa_shadow_bias.y > 0.0f)\n    {\n        _2929 = _2601_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2929 = 1.5f * _2601_fa_shadow_info[ci].x;\n    }\n    float4 _2954 = mul(float4(world + (n * (_2929 * _2916)), 1.0f), _2601_fa_shadow_mat[ci]);\n    rect = _2601_fa_shadow_rect[ci];\n    uv = _2954.xy;\n    z = 0.0f.xxxx;\n    float _2962 = _2954.x;\n    bool _2965 = _2962 < rect.x;\n    bool _2974;\n    if (!_2965)\n    {\n        _2974 = _2962 > rect.z;\n    }\n    else\n    {\n        _2974 = _2965;\n    }\n    bool _2983;\n    if (!_2974)\n    {\n        _2983 = _2954.y < rect.y;\n    }\n    else\n    {\n        _2983 = _2974;\n    }\n    bool _2992;\n    if (!_2983)\n    {\n        _2992 = _2954.y > rect.w;\n    }\n    else\n    {\n        _2992 = _2983;\n    }\n    bool _2999;\n    if (!_2992)\n    {\n        _2999 = _2954.z > 1.0f;\n    }\n    else\n    {\n        _2999 = _2992;\n    }\n    if (_2999)\n    {\n        return false;\n    }\n    float _3008;\n    if (_2601_fa_shadow_bias.x > 0.0f)\n    {\n        _3008 = _2601_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3008 = 1.5f * _2601_fa_shadow_info[ci].x;\n    }\n    z = float4(_2954.z - ((_3008 * (1.0f + (0.5f * _2924))) / _2905), _2601_fa_shadow_info[ci].x, _2905, ((_2601_fa_shadow_info[ci].x * min(_2924, 3.0f)) * 0.5f) / _2905);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2648 = fa_shadow_depth(param, param_1);\n    float _2652;\n    if (conv.x < 0.5f)\n    {\n        _2652 = _2648;\n    }\n    else\n    {\n        _2652 = (conv.y * conv.z) / (conv.z - (_2648 * (conv.z - conv.y)));\n    }\n    return _2652;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2550;\n    if (gl_FragCoord.x >= _904_fa_stereo_px.x)\n    {\n        _2550 = _904_fa_stereo_px.x;\n    }\n    else\n    {\n        _2550 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2550, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2698 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2704 = float2(cos(_2698), sin(_2698));\n    float2 dir = _2704;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2713;\n        if (k < 0.0f)\n        {\n            _2713 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2713 = k;\n        }\n        float _2736 = clamp((_2713 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2754 = sqrt((float(i) + 0.5f) * 0.0625f) * _2736;\n            float2 param_3 = uv + (dir * (_2601_fa_shadow_bias.zw * _2754));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2768 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2768 < (zr - (_2754 * plane)))\n            {\n                sum += _2768;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2796 = sum / cnt;\n        float _2806;\n        if (k < 0.0f)\n        {\n            _2806 = (-k) / max(_2796, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2806 = k;\n        }\n        fa_shadow_want = ((max(zr - _2796, 0.0f) * unit) * _2806) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2704;\n    }\n    float lit = 0.0f;\n    int _2840 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2840; i_1++)\n    {\n        float _2859 = sqrt((float(i_1) + 0.5f) / float(_2840)) * radius;\n        float2 param_7 = uv + (dir * (_2601_fa_shadow_bias.zw * _2859));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2859 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2840);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_904_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4361 = int(_2601_fa_shadow_cfg.x + 0.5f);\n    if (_4361 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4370 = _2601_fa_shadow_lcfg.y > 0.5f;\n    float _4380 = dot(world - _2601_fa_shadow_eye.xyz, _2601_fa_shadow_fwd.xyz);\n    float _4383;\n    if (_4370)\n    {\n        _4383 = _2601_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4361 - 1;\n        _4383 = fa_shadow_split_at(param);\n    }\n    if (_4380 > _4383)\n    {\n        return 1.0f;\n    }\n    int _4405 = int(_2601_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4370)\n    {\n        int _4422 = int(_2601_fa_vsm_sel.w + 0.5f);\n        float _4437 = log2(max(((_2601_fa_vsm_sel.x * _4380) + _2601_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2601_fa_vsm_sel.z;\n        int _4442 = clamp(int(floor(_4437)), 0, _4422);\n        own = _4442;\n        if (((_2601_fa_shadow_cfg.y > 0.0f) && (_4437 > 0.0f)) && (_4442 < _4422))\n        {\n            t = clamp((frac(_4437) - (1.0f - _2601_fa_shadow_cfg.y)) / _2601_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4467 = (_4405 == 2) && (own < _4422);\n        wide = _4467;\n        int _4469;\n        if (_4467)\n        {\n            _4469 = min((own + 2), _4422);\n        }\n        else\n        {\n            _4469 = own;\n        }\n        m = _4469;\n        end = _4422 + 1;\n        tries = _4422 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4485 = _4361 > 1;\n        bool _4492;\n        if (_4485)\n        {\n            _4492 = _4380 > _2601_fa_shadow_split.x;\n        }\n        else\n        {\n            _4492 = _4485;\n        }\n        if (_4492)\n        {\n            m = 1;\n        }\n        bool _4496 = _4361 > 2;\n        bool _4503;\n        if (_4496)\n        {\n            _4503 = _4380 > _2601_fa_shadow_split.y;\n        }\n        else\n        {\n            _4503 = _4496;\n        }\n        if (_4503)\n        {\n            m = 2;\n        }\n        bool _4507 = _4361 > 3;\n        bool _4514;\n        if (_4507)\n        {\n            _4514 = _4380 > _2601_fa_shadow_split.z;\n        }\n        else\n        {\n            _4514 = _4507;\n        }\n        if (_4514)\n        {\n            m = 3;\n        }\n        int _4518 = min(_4361, 4);\n        end = _4518;\n        tries = _4518;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4370)\n    {\n        pa = float4(dot(world, _2601_fa_vsm_ax.xyz), dot(world, _2601_fa_vsm_ay.xyz), dot(n, _2601_fa_vsm_ax.xyz), dot(n, _2601_fa_vsm_ay.xyz));\n        float _4554 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4560 = sqrt(1.0f - (_4554 * _4554));\n        pb = float4(dot(world, _2601_fa_vsm_az.xyz), dot(n, _2601_fa_vsm_az.xyz), _4560, min(_4560 / max(_4554, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4653;\n    int _4724;\n    float _4752;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4370)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4607 = fa_vsm_page_at(param_1, param_2);\n            float _4609 = _4607.w;\n            bool _4610 = _4609 >= 0.0f;\n            has = _4610;\n            none = (_4609 > (-1.5f)) && (!_4610);\n            if (_4610)\n            {\n                float4 param_3 = _4607;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4630 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4630;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4646 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4646;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4653 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4653 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4405;\n            float param_25 = _2601_fa_shadow_cfg.w;\n            float param_26 = _4653;\n            float _4695 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4695;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4724 = end;\n            }\n            else\n            {\n                _4724 = m + 1;\n            }\n            m = _4724;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4370)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2601_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4752 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4752 = _2601_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4771 = _2601_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4752, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4380 - (fa_shadow_split_at(param_29) - _4771)) / _4771, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4370)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4370)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4820 = max(_2601_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2601_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4380 - (_2601_fa_shadow_split.x - _4820)) / _4820, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4841;\n        if ((found + 1) < _4361)\n        {\n            _4841 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4841 = 1.0f;\n        }\n        s = lerp(s, _4841, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _5013 = _904_fa_ct_b.y > 0.5f;\n    bool _5019;\n    if (_5013)\n    {\n        _5019 = _904_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5019 = _5013;\n    }\n    if (_5019)\n    {\n        float _5033 = dot(_904_fa_ct_fwd.xyz, fa_world_pos) + _904_fa_ct_fwd.w;\n        float4 _5041 = float4(fa_world_pos, 1.0f);\n        float _5047 = dot(_904_fa_ct_vpw, _5041);\n        if (_5047 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5066 = float2(dot(_904_fa_ct_vpx, _5041), dot(_904_fa_ct_vpy, _5041)) / _5047.xx;\n            float _5071 = (_5066.x * 0.5f) + 0.5f;\n            float _5075;\n            if (_904_fa_ct_a.y > 0.5f)\n            {\n                _5075 = (_5066.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5075 = 0.5f - (_5066.y * 0.5f);\n            }\n            bool _5091 = _5071 >= 0.0f;\n            bool _5097;\n            if (_5091)\n            {\n                _5097 = _5071 < 1.0f;\n            }\n            else\n            {\n                _5097 = _5091;\n            }\n            bool _5103;\n            if (_5097)\n            {\n                _5103 = _5075 >= 0.0f;\n            }\n            else\n            {\n                _5103 = _5097;\n            }\n            bool _5109;\n            if (_5103)\n            {\n                _5109 = _5075 < 1.0f;\n            }\n            else\n            {\n                _5109 = _5103;\n            }\n            if (_5109)\n            {\n                float4 _5134 = fa_screen_tex.Load(int3(clamp(int2(float2(_5071, _5075) * _904_fa_ct_a.zw), int2(0, 0), int2(_904_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _5137 = _5134.w > 0.5f;\n                bool _5153;\n                if (_5137)\n                {\n                    _5153 = abs(_5033 - _5134.x) <= (((0.00200000009499490261077880859375f * _5033) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5153 = _5137;\n                }\n                if (_5153)\n                {\n                    rt_hit = true;\n                    rt_vis = _5134.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5160 = !rt_hit;\n    bool _5167;\n    if (!_5160)\n    {\n        _5167 = _904_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5167 = _5160;\n    }\n    if (_5167)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5176 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5176;\n    }\n    if (rt_hit)\n    {\n        float _5183;\n        if (_904_fa_ct_b.z > 0.5f)\n        {\n            _5183 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5183 = rt_vis;\n        }\n        return _5183;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _5206 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _5209 = _5206.w > 0.5f;\n    bool _5219;\n    if (_5209)\n    {\n        _5219 = abs(d - _5206.x) <= tol;\n    }\n    else\n    {\n        _5219 = _5209;\n    }\n    if (_5219)\n    {\n        best = min(best, mod(floor(_5206.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3436 = int(face.y + 0.5f);\n    int _3447 = 32 >> _3436;\n    int _3450 = 32 >> ((want < _3436) ? _3436 : want);\n    int n = _3450;\n    float2 _3462 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3474 = int2(clamp(floor(_3462 * float(_3450)), 0.0f.xx, float(_3450 - 1).xx));\n    int2 page = _3474;\n    int _3492 = (((((_3447 * _3447) - (_3450 * _3450)) * 4) / 3) + (_3474.y * _3450)) + _3474.x;\n    int param = int(face.x + 0.5f) + (_3492 >> 2);\n    float4 _3502 = fa_light_texel(param);\n    int _3505 = _3492 & 3;\n    float _3509;\n    if (_3505 == 0)\n    {\n        _3509 = _3502.x;\n    }\n    else\n    {\n        float _3517;\n        if (_3505 == 1)\n        {\n            _3517 = _3502.y;\n        }\n        else\n        {\n            float _3525;\n            if (_3505 == 2)\n            {\n                _3525 = _3502.z;\n            }\n            else\n            {\n                _3525 = _3502.w;\n            }\n            _3517 = _3525;\n        }\n        _3509 = _3517;\n    }\n    if (_3509 < 0.5f)\n    {\n        return -1;\n    }\n    int _3544 = int(_3509 + 0.5f);\n    int _3548 = (_3544 >> 14) & 15;\n    int _3550 = 32 >> _3548;\n    n = _3550;\n    float _3553 = float(_3550);\n    page = int2(clamp(floor(_3462 * _3553), 0.0f.xx, float(_3550 - 1).xx));\n    int _3565 = (_3544 & 16383) - 1;\n    int _3570 = int(_2601_fa_vsm_az.w + 0.5f);\n    float _3581 = ((2.0f * face.z) * q.z) / (_3553 * 128.0f);\n    float _3586;\n    if (biases.y > 0.0f)\n    {\n        _3586 = biases.y;\n    }\n    else\n    {\n        _3586 = 1.5f * _3581;\n    }\n    float3 _3600 = q + (dq * _3586);\n    float _3608 = _3600.z;\n    int _3628 = _3565 / _3570;\n    float2 _3638 = float2(float(_3565 - (_3628 * _3570)), float(_3628)) * 136.0f;\n    uv = ((_3638 + 4.0f.xx) + clamp(((((_3600.xy / ((2.0f * face.z) * max(_3608, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2601_fa_vsm_atlas.xy;\n    rect = float4((_3638 + 0.5f.xx) / _2601_fa_vsm_atlas.xy, (_3638 + 135.5f.xx) / _2601_fa_vsm_atlas.xy);\n    float _3668;\n    if (biases.x > 0.0f)\n    {\n        _3668 = biases.x;\n    }\n    else\n    {\n        _3668 = 1.5f * _3581;\n    }\n    z = float4(_3608 - (_3668 * (1.0f + (0.5f * biases.z))), _3581, (_3581 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3544 >> 18);\n    return _3548;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3702 = _904_fa_pbr.z < 0.5f;\n    bool _3709;\n    if (!_3702)\n    {\n        _3709 = _2601_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3709 = _3702;\n    }\n    if (_3709)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2601_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3722 = fa_light_texel(param);\n    float _3723 = _3722.x;\n    if (_3723 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3732 = int(_3723 + 0.5f);\n    int param_1 = _3732;\n    float4 _3736 = fa_light_texel(param_1);\n    int param_2 = _3732 + 1;\n    float4 _3741 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3744 = _3736.y;\n    if (_3744 > 0.0f)\n    {\n        float _3761 = 1.0f - smoothstep(0.75f * _3744, _3744, length(world - _2601_fa_shadow_eye.xyz));\n        fade = _3761;\n        if (_3761 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3769 = _3736.x;\n    bool _3770 = _3769 > 2.5f;\n    int face = 0;\n    bool _3774 = _3769 > 3.5f;\n    bool _3786;\n    if (!_3774)\n    {\n        bool _3779 = !_3770;\n        bool _3785;\n        if (_3779)\n        {\n            _3785 = _3769 > 1.5f;\n        }\n        else\n        {\n            _3785 = _3779;\n        }\n        _3786 = _3785;\n    }\n    else\n    {\n        _3786 = _3774;\n    }\n    if (_3786)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3800 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3806 = sqrt(1.0f - (_3800 * _3800));\n    int _3811 = int(_3736.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3770)\n    {\n        int param_4 = _3732 + 2;\n        float4 _3830 = fa_light_texel(param_4);\n        int param_5 = (_3732 + 3) + face;\n        float4 _3837 = fa_light_texel(param_5);\n        if (_3837.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3848 = world - lpos;\n        float3 axis;\n        if (_3774)\n        {\n            int param_6 = face;\n            float3 param_7 = _3848;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3806;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3732 + 4;\n            float3 _3878 = fa_light_texel(param_12).xyz;\n            int param_13 = _3732 + 5;\n            float3 _3884 = fa_light_texel(param_13).xyz;\n            int param_14 = _3732 + 6;\n            float3 _3890 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3848, _3878), dot(_3848, _3884), dot(_3848, _3890));\n            float3 _3910 = float3(dot(n, _3878), dot(n, _3884), dot(n, _3890));\n            axis = _3910;\n            dq = _3910 * _3806;\n        }\n        planes = _3830.xy;\n        bool _3920 = q.z < _3830.x;\n        bool _3929;\n        if (!_3920)\n        {\n            _3929 = q.z > planes.y;\n        }\n        else\n        {\n            _3929 = _3920;\n        }\n        bool _3942;\n        if (!_3929)\n        {\n            _3942 = abs(q.x) > (_3830.w * q.z);\n        }\n        else\n        {\n            _3942 = _3929;\n        }\n        bool _3955;\n        if (!_3942)\n        {\n            _3955 = abs(q.y) > (_3830.w * q.z);\n        }\n        else\n        {\n            _3955 = _3942;\n        }\n        if (_3955)\n        {\n            return 1.0f;\n        }\n        float _3962 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3741.xy, min(sqrt(1.0f - (_3962 * _3962)) / max(abs(dot(n, _3848)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3837.xy, _3830.w, 0.0f);\n        int _4035 = clamp(int(floor(log2(max(max((_2601_fa_vsm_sel.x * dot(world - _2601_fa_shadow_eye.xyz, _2601_fa_shadow_fwd.xyz)) + _2601_fa_vsm_sel.y, 0.0f) / max(_3830.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3741.z)), int(_3837.z + 0.5f), 5);\n        own = _4035;\n        bool _4040 = (_3811 == 2) && (_4035 < 5);\n        wide = _4040;\n        tries = _4040 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4049 = (_3732 + 2) + (face * 6);\n        int param_15 = _4049;\n        int param_16 = _4049 + 1;\n        int param_17 = _4049 + 3;\n        float4 _4063 = fa_light_texel(param_17);\n        int param_18 = _4049 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4049 + 5;\n        float4 _4072 = fa_light_texel(param_19);\n        float _4084 = _4072.x * max(dot(_4063, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4101 = clamp(dot(n, _4063.xyz), -1.0f, 1.0f);\n        float _4120 = min(sqrt(1.0f - (_4101 * _4101)) / max(abs(dot(n, world - lpos)) / max(dot(_4063, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4123 = _3741.y;\n        float _4125;\n        if (_4123 > 0.0f)\n        {\n            _4125 = _4123;\n        }\n        else\n        {\n            _4125 = 1.5f * _4084;\n        }\n        float4 _4145 = float4(world + (n * (_4125 * _3806)), 1.0f);\n        float _4149 = dot(_4063, _4145);\n        if (_4149 < _4072.y)\n        {\n            return 1.0f;\n        }\n        float2 _4166 = float2(dot(fa_light_texel(param_15), _4145), dot(fa_light_texel(param_16), _4145)) / _4149.xx;\n        uv = _4166;\n        bool _4171 = _4166.x < rect.x;\n        bool _4180;\n        if (!_4171)\n        {\n            _4180 = uv.x > rect.z;\n        }\n        else\n        {\n            _4180 = _4171;\n        }\n        bool _4189;\n        if (!_4180)\n        {\n            _4189 = uv.y < rect.y;\n        }\n        else\n        {\n            _4189 = _4180;\n        }\n        bool _4198;\n        if (!_4189)\n        {\n            _4198 = uv.y > rect.w;\n        }\n        else\n        {\n            _4198 = _4189;\n        }\n        if (_4198)\n        {\n            return 1.0f;\n        }\n        float _4204 = _3741.x;\n        float _4206;\n        if (_4204 > 0.0f)\n        {\n            _4206 = _4204;\n        }\n        else\n        {\n            _4206 = 1.5f * _4084;\n        }\n        z = float4(_4149 - (_4206 * (1.0f + (0.5f * _4120))), _4084, (_4084 * min(_4120, 3.0f)) * 0.5f, 0.0f);\n        planes = _4072.yz;\n    }\n    float s = -1.0f;\n    int _4246;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4278;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3770)\n        {\n            if (wide)\n            {\n                _4246 = min((own + 2), 5);\n            }\n            else\n            {\n                _4246 = own;\n            }\n            int param_20 = _4246;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4267 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4267;\n            if (_4267 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4278 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4278 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3811;\n        float param_37 = _3736.w;\n        float param_38 = _4278;\n        float _4321 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4321 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4321;\n        if (_3770)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4341;\n    if (s < 0.0f)\n    {\n        _4341 = 1.0f;\n    }\n    else\n    {\n        _4341 = lerp(1.0f, s, fade);\n    }\n    return _4341;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _5239 = _904_fa_ct_b.w > 0.5f;\n    bool _5245;\n    if (_5239)\n    {\n        _5245 = _904_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5245 = _5239;\n    }\n    bool _5251;\n    if (_5245)\n    {\n        _5251 = _2601_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5251 = _5245;\n    }\n    if (_5251)\n    {\n        int param = (int(_2601_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5263 = fa_light_texel(param);\n        float _5264 = _5263.z;\n        if (_5264 > 0.5f)\n        {\n            traced = true;\n            float _5277 = dot(_904_fa_ct_fwd.xyz, world) + _904_fa_ct_fwd.w;\n            float _5283 = ((0.00200000009499490261077880859375f * _5277) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _5289 = float4(world, 1.0f);\n            float _5294 = dot(_904_fa_ct_vpw, _5289);\n            if (_5294 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5311 = float2(dot(_904_fa_ct_vpx, _5289), dot(_904_fa_ct_vpy, _5289)) / _5294.xx;\n                float _5316 = (_5311.x * 0.5f) + 0.5f;\n                float _5320;\n                if (_904_fa_ct_a.y > 0.5f)\n                {\n                    _5320 = (_5311.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5320 = 0.5f - (_5311.y * 0.5f);\n                }\n                bool _5336 = _5316 >= 0.0f;\n                bool _5342;\n                if (_5336)\n                {\n                    _5342 = _5316 < 1.0f;\n                }\n                else\n                {\n                    _5342 = _5336;\n                }\n                bool _5348;\n                if (_5342)\n                {\n                    _5348 = _5320 >= 0.0f;\n                }\n                else\n                {\n                    _5348 = _5342;\n                }\n                bool _5354;\n                if (_5348)\n                {\n                    _5354 = _5320 < 1.0f;\n                }\n                else\n                {\n                    _5354 = _5348;\n                }\n                if (_5354)\n                {\n                    int2 _5361 = int2(_904_fa_ct_a.zw);\n                    int2 _5372 = clamp(int2(float2(_5316, _5320) * _904_fa_ct_a.zw), int2(0, 0), _5361 - int2(1, 1));\n                    float _5376;\n                    if (_5264 < 1.5f)\n                    {\n                        _5376 = 1.0f;\n                    }\n                    else\n                    {\n                        _5376 = (_5264 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5391 = fa_screen_tex.Load(int3(_5372, 0));\n                    bool _5394 = _5391.w > 0.5f;\n                    bool _5404;\n                    if (_5394)\n                    {\n                        _5404 = abs(_5277 - _5391.x) <= _5283;\n                    }\n                    else\n                    {\n                        _5404 = _5394;\n                    }\n                    if (_5404)\n                    {\n                        best = mod(floor(_5391.z / _5376), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5372 + int2(-1, -1);\n                        int2 param_2 = _5361;\n                        float param_3 = _5277;\n                        float param_4 = _5283;\n                        float param_5 = _5376;\n                        float param_6 = best;\n                        float _5429 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5429;\n                        int2 param_7 = _5372 + int2(0, -1);\n                        int2 param_8 = _5361;\n                        float param_9 = _5277;\n                        float param_10 = _5283;\n                        float param_11 = _5376;\n                        float param_12 = _5429;\n                        float _5444 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5444;\n                        int2 param_13 = _5372 + int2(1, -1);\n                        int2 param_14 = _5361;\n                        float param_15 = _5277;\n                        float param_16 = _5283;\n                        float param_17 = _5376;\n                        float param_18 = _5444;\n                        float _5459 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5459;\n                        int2 param_19 = _5372 + int2(-1, 0);\n                        int2 param_20 = _5361;\n                        float param_21 = _5277;\n                        float param_22 = _5283;\n                        float param_23 = _5376;\n                        float param_24 = _5459;\n                        float _5474 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5474;\n                        int2 param_25 = _5372 + int2(1, 0);\n                        int2 param_26 = _5361;\n                        float param_27 = _5277;\n                        float param_28 = _5283;\n                        float param_29 = _5376;\n                        float param_30 = _5474;\n                        float _5489 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5489;\n                        int2 param_31 = _5372 + int2(-1, 1);\n                        int2 param_32 = _5361;\n                        float param_33 = _5277;\n                        float param_34 = _5283;\n                        float param_35 = _5376;\n                        float param_36 = _5489;\n                        float _5504 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5504;\n                        int2 param_37 = _5372 + int2(0, 1);\n                        int2 param_38 = _5361;\n                        float param_39 = _5277;\n                        float param_40 = _5283;\n                        float param_41 = _5376;\n                        float param_42 = _5504;\n                        float _5519 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5519;\n                        int2 param_43 = _5372 + int2(1, 1);\n                        int2 param_44 = _5361;\n                        float param_45 = _5277;\n                        float param_46 = _5283;\n                        float param_47 = _5376;\n                        float param_48 = _5519;\n                        float _5534 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5534;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5537 = !traced;\n    bool _5544;\n    if (!_5537)\n    {\n        _5544 = _904_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5544 = _5537;\n    }\n    if (_5544)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5557 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5557;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _7689 = _904_fa_ct_a.x < 0.5f;\n    bool _7696;\n    if (!_7689)\n    {\n        _7696 = _2601_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _7696 = _7689;\n    }\n    if (_7696)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2601_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _7709 = fa_light_texel(param);\n    float _7710 = _7709.y;\n    float len = _7710;\n    if (_7710 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _7720 = _904_fa_stereo_px.x > 0.0f;\n    bool _7728;\n    if (_7720)\n    {\n        _7728 = gl_FragCoord.x >= _904_fa_stereo_px.x;\n    }\n    else\n    {\n        _7728 = _7720;\n    }\n    float4 _7729;\n    if (_7728)\n    {\n        _7729 = _904_fa_camera_pos_r;\n    }\n    else\n    {\n        _7729 = _904_fa_camera_pos;\n    }\n    float _7740 = length(world - _7729.xyz);\n    float _7749 = 1.0f - smoothstep(0.5f * _904_fa_ct_b.x, _904_fa_ct_b.x, _7740);\n    if (_7749 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _7755 = len;\n    float _7758 = min(_7755, 0.89999997615814208984375f * dist);\n    len = _7758;\n    float _7763 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _7740);\n    float _7768 = _7763 + (0.5f * _7758);\n    float3 _7774 = world + (gn * _7763);\n    float _7776 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _7837;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7791 = (float(k) + _7776) * 0.083333335816860198974609375f;\n        float3 _7799 = _7774 + (l * (_7791 * len));\n        float4 _7805 = float4(_7799, 1.0f);\n        float _7810 = dot(_904_fa_ct_vpw, _7805);\n        if (_7810 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _7828 = float2(dot(_904_fa_ct_vpx, _7805), dot(_904_fa_ct_vpy, _7805)) / _7810.xx;\n        float _7832 = _7828.x * 0.5f;\n        float _7833 = _7832 + 0.5f;\n        if (_904_fa_ct_a.y > 0.5f)\n        {\n            _7837 = (_7828.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7837 = 0.5f - (_7828.y * 0.5f);\n        }\n        bool _7853 = _7833 < 0.0f;\n        bool _7860;\n        if (!_7853)\n        {\n            _7860 = _7833 >= 1.0f;\n        }\n        else\n        {\n            _7860 = _7853;\n        }\n        bool _7867;\n        if (!_7860)\n        {\n            _7867 = _7837 < 0.0f;\n        }\n        else\n        {\n            _7867 = _7860;\n        }\n        bool _7874;\n        if (!_7867)\n        {\n            _7874 = _7837 >= 1.0f;\n        }\n        else\n        {\n            _7874 = _7867;\n        }\n        if (_7874)\n        {\n            break;\n        }\n        float4 _7898 = fa_screen_tex.Load(int3(clamp(int2(float2(_7833, _7837) * _904_fa_ct_a.zw), int2(0, 0), int2(_904_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_7898.w < 0.5f)\n        {\n            continue;\n        }\n        float _7916 = (dot(_904_fa_ct_fwd.xyz, _7799) + _904_fa_ct_fwd.w) - _7898.x;\n        if ((_7916 > _7763) && (_7916 < _7768))\n        {\n            occ = max(occ, (1.0f - (_7791 * _7791)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_7833, 0.5f - _7832), min(_7837, 1.0f - _7837))));\n        }\n    }\n    return 1.0f - (occ * _7749);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _8577 = fa_baked_keep(param);\n    if (_8577 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _14467 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _14467;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8603 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _14469 = _8603.color;\n    float _14470 = _8603.attenuation;\n    float _14471 = _8603.shadow;\n    bool _8607 = shadow_always || fa_light_is_area;\n    bool _8614;\n    if (!_8607)\n    {\n        _8614 = _2601_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _8614 = _8607;\n    }\n    bool _8623;\n    if (!_8614)\n    {\n        _8623 = dot(seen, _8603.direction) > 0.0f;\n    }\n    else\n    {\n        _8623 = _8614;\n    }\n    bool _8632;\n    if (!_8623)\n    {\n        _8632 = dot(coat, _8603.direction) > 0.0f;\n    }\n    else\n    {\n        _8632 = _8623;\n    }\n    bool _8639;\n    if (_8632)\n    {\n        _8639 = _8603.type == 0;\n    }\n    else\n    {\n        _8639 = _8632;\n    }\n    if (_8639 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8603.direction;\n        float _8650 = fa_shadow_factor(param_5, param_6);\n        _14471 = _8650;\n        _14469 *= _8650;\n    }\n    else\n    {\n        bool _8665;\n        if (_8632)\n        {\n            _8665 = _8603.type != 0;\n        }\n        else\n        {\n            _8665 = _8632;\n        }\n        bool _8671;\n        if (_8665)\n        {\n            _8671 = _14470 > 0.0f;\n        }\n        else\n        {\n            _8671 = _8665;\n        }\n        if (_8671)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8603.direction;\n            float _8690 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _14471 = _8690;\n            _14469 *= _8690;\n        }\n    }\n    bool _8704;\n    if (_8632)\n    {\n        _8704 = _904_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _8704 = _8632;\n    }\n    bool _8710;\n    if (_8704)\n    {\n        _8710 = _14470 > 0.0f;\n    }\n    else\n    {\n        _8710 = _8704;\n    }\n    if (_8710)\n    {\n        float _8717;\n        if (_8603.type == 0)\n        {\n            _8717 = 1000000000.0f;\n        }\n        else\n        {\n            _8717 = _8603._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8603.direction;\n        float param_18 = _8717;\n        float _8735 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _14471 *= _8735;\n        _14469 *= _8735;\n    }\n    float _8748 = _14470;\n    float _8749 = _8748 * _8577;\n    _14470 = _8749;\n    float3 _8753 = _14469;\n    float3 _8754 = _8753 * _8577;\n    _14469 = _8754;\n    LightSample _14486 = { _8603.direction, _8754, _8749, _14471, _8603._distance, _8603.type };\n    return _14486;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _8825 = v - (n * dot(v, n));\n    float3 t = _8825;\n    float _8829 = dot(_8825, _8825);\n    float l2 = _8829;\n    if (_8829 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _8839;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _8839 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _8839 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _8839;\n        l2 = dot(_8839, _8839);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _9226;\n    if ((j == 0) || (j == 7))\n    {\n        _9226 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9236;\n        if ((j == 3) || (j == 4))\n        {\n            _9236 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9236 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9226 = _9236;\n    }\n    float _9257;\n    if ((j == 1) || (j == 2))\n    {\n        _9257 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9266;\n        if ((j == 5) || (j == 6))\n        {\n            _9266 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9266 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9257 = _9266;\n    }\n    return (pc + (ex * _9226)) + (ey * _9257);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _8874 = dot(a, a);\n    float _8878 = dot(b, b);\n    if ((_8874 < 1.0000000195414813782625560981111e-24f) || (_8878 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8892 = a * rsqrt(_8874);\n    float3 _8897 = b * rsqrt(_8878);\n    float _8901 = dot(_8892, _8897);\n    float _8904 = abs(_8901);\n    float g = (((((((((((0.0416471660137176513671875f * _8904) - 0.1924748718738555908203125f) * _8904) + 0.4179156124591827392578125f) * _8904) - 0.616057217121124267578125f) * _8904) + 0.777722418308258056640625f) * _8904) - 0.999542415142059326171875f) * _8904) + 1.570791721343994140625f;\n    if (_8901 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_8901 * _8901), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_8892, _8897) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _8961 = a.z > 0.0f;\n    bool _8965 = b.z > 0.0f;\n    if (_8961 && _8965)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8961 != _8965)\n        {\n            float3 _9000 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9000.z = 0.0f;\n            if (_8961)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9000;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9000;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _9000;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9000;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _9049 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9075 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9101 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9127 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _9049;\n    float3 param_1 = _9075;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9075;\n    float3 param_7 = _9101;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9101;\n    float3 param_13 = _9127;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9127;\n    float3 param_19 = _9049;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _9295 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _9313;\n    for (int k = 0; k < (2 * _9295); k++)\n    {\n        bool _9310 = k >= _9295;\n        if (_9310)\n        {\n            _9313 = k - _9295;\n        }\n        else\n        {\n            _9313 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9295 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9359 = 2 * _9313;\n            int param_4 = _9359 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9359 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9359 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _9396 = _9310.xxxx;\n        float4 param_16 = float4(_9396.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _9396.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _9396.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _9396.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9407 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9310)\n        {\n            float2 _14793 = sum;\n            _14793.y = _14793.y + _9407;\n            sum = _14793;\n        }\n        else\n        {\n            float2 _14796 = sum;\n            _14796.x = _14796.x + _9407;\n            sum = _14796;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9431 = fa_light_base(param);\n    int param_1 = _9431;\n    int param_2 = _9431 + 1;\n    int param_3 = _9431 + 2;\n    int param_4 = _9431 + 4;\n    float4 _9453 = fa_light_texel(param_4);\n    int param_5 = _9431 + 5;\n    float4 _9458 = fa_light_texel(param_5);\n    int param_6 = _9431 + 6;\n    float4 _9463 = fa_light_texel(param_6);\n    float _9464 = _9463.w;\n    float3 _9469 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9471 = _9464 < 1.5f;\n    bool _9478;\n    if (_9471)\n    {\n        _9478 = dot(normalize(fa_light_texel(param_3).xyz), _9469) >= 0.0f;\n    }\n    else\n    {\n        _9478 = _9471;\n    }\n    if (_9478)\n    {\n        return 0.0f.xxx;\n    }\n    bool _9487 = (_9464 > 0.5f) && _9471;\n    float _9491 = _9487 ? 1.0539000034332275390625f : 1.0f;\n    float3 _9494 = _9453.xyz;\n    float _9496 = _9453.w;\n    float3 _9502 = _9458.xyz;\n    float _9504 = _9458.w;\n    float3 up = _9502 * (_9504 * _9491);\n    float _9510;\n    if (_9487)\n    {\n        _9510 = (3.1415927410125732421875f * _9496) * _9496;\n    }\n    else\n    {\n        _9510 = (4.0f * _9496) * _9504;\n    }\n    if (_9464 > 1.5f)\n    {\n        float3 _9536 = cross(_9494, -_9469);\n        float3 perp = _9536;\n        float _9540 = dot(_9536, _9536);\n        float3 _9543;\n        if (_9540 > 1.0000000133514319600180897396058e-10f)\n        {\n            _9543 = perp * rsqrt(_9540);\n        }\n        else\n        {\n            _9543 = _9502;\n        }\n        perp = _9543;\n        up = _9543 * _9504;\n    }\n    float _9564 = max(_9510, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _9574 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _9574;\n    float3 param_10 = n;\n    float3 param_11 = _9469;\n    float3 param_12 = _9574;\n    float3 param_13 = n;\n    float3 param_14 = _9494 * (_9496 * _9491);\n    float3 param_15 = _9574;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _9605 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _9605;\n    float2 param_21 = _9605 + float2(64.0f, 0.0f);\n    float4 _9615 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9464;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _9627 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9627.x) + (((f0 * _9615.x) + ((f90.xxx - f0) * _9615.y)) * _9627.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_9469, _9469)) + _9564) / _9564) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7300 = 1.0f / alpha;\n    return ((2.0f + _7300) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _7300)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _7335 = max(dot(L.nc, l), 0.0f);\n    float _7341 = max(dot(L.nc, h), 0.0f);\n    float _7350 = ((_7341 * _7341) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _7350) * _7350)) * (0.5f / max(lerp((2.0f * _7335) * L.coat_ndv, _7335 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _7335)) * _7335;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _9664;\n    if (L.sheen_on)\n    {\n        _9664 = L.sheen_scale;\n    }\n    else\n    {\n        _9664 = 1.0f;\n    }\n    float3 result = base * (L.keep * _9664);\n    float3 _9677 = normalize(l + v);\n    int param = li;\n    float3 _9688 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _9697 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _9677), 0.0f);\n        float param_3 = _9697;\n        float param_4 = ndv;\n        result += ((L.sheen * _9688) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _9697)) * _9697) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _9677;\n        float param_8 = max(dot(v, _9677), 0.0f);\n        result += (_9688 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7203 = tdh / at;\n    float _7207 = bdh / ab;\n    float _7219 = ((_7203 * _7203) + (_7207 * _7207)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _7219) * _7219);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _7403 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _7407 = max(_7403 * 0.25f, 1.0f);\n    float _7429 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7433 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _7429) * pow(sqrt(max(1.0f - (_7429 * _7429), 0.0f)), _7403)) * (_7403 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _7433) * pow(sqrt(max(1.0f - (_7433 * _7433), 0.0f)), _7407)) * (_7407 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7480 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _7493 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7559 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _7559) * _7559);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_7493 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7480);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7493;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_7493 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7480, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _7480));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6467 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6470 = _6467.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6470 * _6470, exp2((-9.27999973297119140625f) * ndv)) * _6470) + _6467.y)) + _6467.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5902 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5909 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5916 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5922 = dot(bx.xyz, d);\n    float _5926 = dot(by.xyz, d);\n    float _5930 = dot(bz.xyz, d);\n    float _5936;\n    if (_5922 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5936 = (1.0f - _5902) / _5922;\n    }\n    else\n    {\n        float _5950;\n        if (_5922 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5950 = ((-1.0f) - _5902) / _5922;\n        }\n        else\n        {\n            _5950 = 1000000015047466219876688855040.0f;\n        }\n        _5936 = _5950;\n    }\n    float tx = _5936;\n    float _5967;\n    if (_5926 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5967 = (1.0f - _5909) / _5926;\n    }\n    else\n    {\n        float _5980;\n        if (_5926 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5980 = ((-1.0f) - _5909) / _5926;\n        }\n        else\n        {\n            _5980 = 1000000015047466219876688855040.0f;\n        }\n        _5967 = _5980;\n    }\n    float ty = _5967;\n    float _5996;\n    if (_5930 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5996 = (1.0f - _5916) / _5930;\n    }\n    else\n    {\n        float _6009;\n        if (_5930 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6009 = ((-1.0f) - _5916) / _5930;\n        }\n        else\n        {\n            _6009 = 1000000015047466219876688855040.0f;\n        }\n        _5996 = _6009;\n    }\n    float _6021 = tx;\n    float _6024 = (_6021 > 0.0f) ? _6021 : 1000000015047466219876688855040.0f;\n    tx = _6024;\n    float _6025 = ty;\n    float _6028 = (_6025 > 0.0f) ? _6025 : 1000000015047466219876688855040.0f;\n    ty = _6028;\n    float _6038 = min(_6024, min(_6028, (_5996 > 0.0f) ? _5996 : 1000000015047466219876688855040.0f));\n    if (_6038 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6054 = (fa_world_pos + (d * _6038)) - posw.xyz;\n    float3 _6059;\n    if (dot(_6054, _6054) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6059 = normalize(_6054);\n    }\n    else\n    {\n        _6059 = d;\n    }\n    return _6059;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5735;\n    if (lv == 0)\n    {\n        _5735 = 0.0f;\n    }\n    else\n    {\n        _5735 = res + 2.0f;\n    }\n    float _5745;\n    if (lv == 0)\n    {\n        _5745 = 0.0f;\n    }\n    else\n    {\n        _5745 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5735, _5745)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5791;\n    if (res > 64.5f)\n    {\n        _5791 = 5.0f;\n    }\n    else\n    {\n        _5791 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5806 = clamp(rough, 0.0f, 1.0f) * (_5791 - 1.0f);\n    int _5813 = int(min(floor(_5806), _5791 - 2.0f));\n    float _5818 = _5806 - float(_5813);\n    float3 param = d;\n    float2 _5822 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5813;\n    float2 param_4 = _5822;\n    float3 _5832 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5818 < 0.00200000009499490261077880859375f)\n    {\n        return _5832;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5813 + 1;\n    float2 param_8 = _5822;\n    return lerp(_5832, fa_probe_level(param_5, param_6, param_7, param_8), _5818.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6085 = (1.0f - _904_fa_rpa_tile.w) - _904_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6089 = _6085 > 0.0005000000237487256526947021484375f;\n    bool _6095;\n    if (_6089)\n    {\n        _6095 = _904_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6095 = _6089;\n    }\n    if (_6095)\n    {\n        float _6101 = rough * rough;\n        float _6130 = 0.60000002384185791015625f * _6101;\n        outc = lerp(lerp(_904_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_904_fa_env_horizon.xyz, _904_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6101)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6130, 0.0500000007450580596923828125f + _6130, d.y).xxx), ((_904_fa_env_sky.xyz + _904_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6101 * 0.60000002384185791015625f).xxx) * _6085;\n    }\n    float4 _6194;\n    float4 _6215;\n    float4 _6229;\n    float4 _6243;\n    float4 _6257;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _904_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6085;\n        bool _6184;\n        if (_6089)\n        {\n            _6184 = _904_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6184 = _6089;\n        }\n        bool run = _6184;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6194 = _904_fa_rpa_tile;\n            }\n            else\n            {\n                _6194 = _904_fa_rpb_tile;\n            }\n            origin = _6194.xy;\n            res = _6194.z;\n            wgt = _6194.w;\n            run = _6194.w > 0.0f;\n            if (t == 1)\n            {\n                _6215 = _904_fa_rpa_pos;\n            }\n            else\n            {\n                _6215 = _904_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6229 = _904_fa_rpa_bx;\n            }\n            else\n            {\n                _6229 = _904_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6243 = _904_fa_rpa_by;\n            }\n            else\n            {\n                _6243 = _904_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6257 = _904_fa_rpa_bz;\n            }\n            else\n            {\n                _6257 = _904_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6215;\n                float4 param_2 = _6229;\n                float4 param_3 = _6243;\n                float4 param_4 = _6257;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _7023 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7023, _7023) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_7023), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _7051;\n            if (L.aniso >= 0.0f)\n            {\n                _7051 = L.b;\n            }\n            else\n            {\n                _7051 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_7051, v), _7051), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7082 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7082.x) + (L.f90.xxx * _7082.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7152 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7152.x) + _7152.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(float3 n, float roughness)\n{\n    float _12766 = fa_pv_cover * smoothstep(0.20000000298023223876953125f, 0.699999988079071044921875f, roughness);\n    if (!(_12766 > 0.0f))\n    {\n        return 1.0f;\n    }\n    float3 param = n;\n    return lerp(1.0f, clamp((dot(fa_pv_light, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) / fa_pv_cover) / max(dot(fa_ambient_light(param), float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f), _12766);\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_904_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_904_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _8019 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _8023 = fa_xm_origin(param_1);\n    float2 _8029 = (uv * _8019) - 0.5f.xx;\n    float2 _8032 = frac(_8029);\n    float2 _8035 = floor(_8029);\n    float2 param_2 = _8019;\n    float2 param_3 = _8023;\n    float2 param_4 = _8035;\n    float2 param_5 = _8019;\n    float2 param_6 = _8023;\n    float2 param_7 = _8035 + float2(1.0f, 0.0f);\n    float2 param_8 = _8019;\n    float2 param_9 = _8023;\n    float2 param_10 = _8035 + float2(0.0f, 1.0f);\n    float2 param_11 = _8019;\n    float2 param_12 = _8023;\n    float2 param_13 = _8035 + 1.0f.xx;\n    float3 _8077 = _8032.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8077), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8077), _8032.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _8096 = max(_904_fa_tr_b.w - 1.0f, 0.0f);\n    float _8100 = clamp(lod, 0.0f, _8096);\n    int _8104 = int(floor(_8100));\n    int param = _8104;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _8114 = float(_8104);\n    float _8115 = _8100 - _8114;\n    bool _8117 = _8115 > 0.001000000047497451305389404296875f;\n    bool _8124;\n    if (_8117)\n    {\n        _8124 = _8114 < _8096;\n    }\n    else\n    {\n        _8124 = _8117;\n    }\n    if (_8124)\n    {\n        int param_2 = _8104 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _8115.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _8150 = fa_env_brdf(param, param_1);\n    float3 _8174 = ((1.0f.xxx - clamp((f0 * _8150.x) + (f90.xxx * _8150.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _8174;\n    float _8180 = max(s.thickness, 0.0f);\n    bool _8185 = _8180 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _8185)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _8180);\n    }\n    bool _8210 = _904_fa_tr_a.w > 1.5f;\n    bool _8216;\n    if (_8210)\n    {\n        _8216 = _904_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _8216 = _8210;\n    }\n    bool _8223;\n    if (!_8216)\n    {\n        _8223 = _904_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _8223 = _8216;\n    }\n    if (_8223)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _8238 = float4(fa_world_pos, 1.0f);\n    float _8243 = dot(_904_fa_ct_vpw, _8238);\n    float2 uv0 = 0.5f.xx;\n    if (_8243 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _8261 = float2(dot(_904_fa_ct_vpx, _8238), dot(_904_fa_ct_vpy, _8238)) / _8243.xx;\n        float _8269;\n        if (_904_fa_ct_a.y > 0.5f)\n        {\n            _8269 = (_8261.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8269 = 0.5f - (_8261.y * 0.5f);\n        }\n        uv0 = float2((_8261.x * 0.5f) + 0.5f, _8269);\n    }\n    if (_904_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _8290 = fa_xm_size(param_2);\n        float2 _8298 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _8290);\n        if (fa_screen_tex.Load(int3(int2(_8298), 0)).w > 0.5f)\n        {\n            int _8318 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8341 = abs(dx) > _8318;\n                    bool _8349;\n                    if (!_8341)\n                    {\n                        _8349 = abs(dy) > _8318;\n                    }\n                    else\n                    {\n                        _8349 = _8341;\n                    }\n                    if (_8349)\n                    {\n                        continue;\n                    }\n                    float4 _8370 = fa_screen_tex.Load(int3(int2(clamp(_8298 + float2(float(dx), float(dy)), 0.0f.xx, _8290 - 1.0f.xx)), 0));\n                    if (_8370.w > 0.5f)\n                    {\n                        acc += _8370.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _8174 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_8185)\n    {\n        float4 _8418 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _8180), 1.0f);\n        float _8423 = dot(_904_fa_ct_vpw, _8418);\n        uv = 0.5f.xx;\n        if (_8423 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _8440 = float2(dot(_904_fa_ct_vpx, _8418), dot(_904_fa_ct_vpy, _8418)) / _8423.xx;\n            float _8448;\n            if (_904_fa_ct_a.y > 0.5f)\n            {\n                _8448 = (_8440.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _8448 = 0.5f - (_8440.y * 0.5f);\n            }\n            uv = float2((_8440.x * 0.5f) + 0.5f, _8448);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_904_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2601_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2601_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4885 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4888;\n            if (_4885 == 0)\n            {\n                _4888 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4896;\n                if (_4885 == 1)\n                {\n                    _4896 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4904;\n                    if (_4885 == 2)\n                    {\n                        _4904 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4912;\n                        if (_4885 == 3)\n                        {\n                            _4912 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4922 = (_4885 == 4).xxx;\n                            _4912 = float3(_4922.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4922.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4922.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4904 = _4912;\n                    }\n                    _4896 = _4904;\n                }\n                _4888 = _4896;\n            }\n            paint = lerp(_4888, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4944 = int(_2601_fa_shadow_cfg.x + 0.5f);\n    float _4954 = dot(world - _2601_fa_shadow_eye.xyz, _2601_fa_shadow_fwd.xyz);\n    float3 tint_1 = 0.3499999940395355224609375f.xxx;\n    bool _4957 = _4944 > 0;\n    bool _4966;\n    if (_4957)\n    {\n        int param = _4944 - 1;\n        _4966 = _4954 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4966 = _4957;\n    }\n    if (_4966)\n    {\n        tint_1 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4970 = _4944 > 1;\n        bool _4977;\n        if (_4970)\n        {\n            _4977 = _4954 > _2601_fa_shadow_split.x;\n        }\n        else\n        {\n            _4977 = _4970;\n        }\n        if (_4977)\n        {\n            tint_1 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4981 = _4944 > 2;\n        bool _4988;\n        if (_4981)\n        {\n            _4988 = _4954 > _2601_fa_shadow_split.y;\n        }\n        else\n        {\n            _4988 = _4981;\n        }\n        if (_4988)\n        {\n            tint_1 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4992 = _4944 > 3;\n        bool _4999;\n        if (_4992)\n        {\n            _4999 = _4954 > _2601_fa_shadow_split.z;\n        }\n        else\n        {\n            _4999 = _4992;\n        }\n        if (_4999)\n        {\n            tint_1 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint_1, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_904_fa_gi_px.w < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _12818 = int(fa_pv_info.x + 0.5f);\n    float3 _12822;\n    if (_12818 == 0)\n    {\n        _12822 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _12829;\n        if (_12818 == 1)\n        {\n            _12829 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _12839 = (_12818 == 2).xxx;\n            _12829 = float3(_12839.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _12839.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _12839.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _12822 = _12829;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _12822 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _9849 = int2(frag) & int2(3, 3);\n    int _9852 = _9849.x;\n    int _9855 = _9849.y;\n    int _9856 = _9855 & 1;\n    int _9869 = _9855 >> 1;\n    return (float((4 * ((2 * ((_9852 & 1) ^ _9856)) + _9856)) + ((2 * ((_9852 >> 1) ^ _9869)) + _9869)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _9892 = _904_fa_retro.z > 0.5f;\n    if (_9892)\n    {\n        float3 param = c;\n        float3 _9897 = fa_linear_to_srgb(param);\n        c = _9897;\n    }\n    float _9902 = exp2(_904_fa_retro.x) - 1.0f;\n    float _9907;\n    if (_904_fa_retro.y > 0.5f)\n    {\n        float _9917;\n        if (gl_FragCoord.x >= _904_fa_stereo_px.x)\n        {\n            _9917 = _904_fa_stereo_px.x;\n        }\n        else\n        {\n            _9917 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_9917, 0.0f);\n        _9907 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9907 = 0.5f;\n    }\n    c = floor((c * _9902) + _9907.xxx) / _9902.xxx;\n    if (_9892)\n    {\n        float3 param_2 = c;\n        float3 _9947 = fa_srgb_to_linear(param_2);\n        c = _9947;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _13990 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _13990 = -_13990;\n    }\n    float2 param = fa_uv;\n    float2 _13071 = fa_retro_uv(param);\n    bool _13078 = _904_fa_stereo_px.x > 0.0f;\n    bool _13086;\n    if (_13078)\n    {\n        _13086 = gl_FragCoord.x >= _904_fa_stereo_px.x;\n    }\n    else\n    {\n        _13086 = _13078;\n    }\n    float4 _13087;\n    if (_13086)\n    {\n        _13087 = _904_fa_camera_pos_r;\n    }\n    else\n    {\n        _13087 = _904_fa_camera_pos;\n    }\n    float3 _13099 = normalize(_13087.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _14003 = { fa_world_pos, _13990, fa_world_tangent, _13071, fa_vertex_color, _13099, gl_FrontFacing };\n    SurfaceInput param_2 = _14003;\n    Surface _13107 = fa_standard_surface(param_2);\n    float3 _14021 = _13107.albedo;\n    float _14022 = _13107.alpha;\n    float3 _14023 = _13107.normal;\n    float _14024 = _13107.metallic;\n    float _14025 = _13107.roughness;\n    float _14026 = _13107.occlusion;\n    float3 _14027 = _13107.emission;\n    float _14028 = _13107.clearcoat;\n    float _14029 = _13107.clearcoat_roughness;\n    float3 _14030 = _13107.sheen_color;\n    float _14031 = _13107.sheen_roughness;\n    float _14032 = _13107.anisotropy;\n    float _14033 = _13107.anisotropy_rotation;\n    float _14034 = _13107.specular;\n    float _14035 = _13107.ior;\n    float3 _14036 = _13107.specular_color;\n    float _14037 = _13107.transmission;\n    float _14038 = _13107.thickness;\n    float3 _14039 = _13107.attenuation_color;\n    float _14040 = _13107.attenuation_distance;\n    float _14041 = _13107.hair;\n    float _14042 = _13107.hair_shift;\n    float _14043 = _13107.hair_secondary_shift;\n    float3 _14044 = _13107.hair_secondary_color;\n    float _14045 = _13107.hair_wrap;\n    float2 _14046 = _13107.hair_flow;\n    SurfaceInput _14011 = { fa_world_pos, _13990, fa_world_tangent, _13071, fa_vertex_color, _13099, gl_FrontFacing };\n    SurfaceInput param_3 = _14011;\n    Surface param_4 = _13107;\n    surface(param_3, param_4);\n    _14021 = param_4.albedo;\n    _14022 = param_4.alpha;\n    _14023 = param_4.normal;\n    _14024 = param_4.metallic;\n    _14025 = param_4.roughness;\n    _14026 = param_4.occlusion;\n    _14027 = param_4.emission;\n    _14028 = param_4.clearcoat;\n    _14029 = param_4.clearcoat_roughness;\n    _14030 = param_4.sheen_color;\n    _14031 = param_4.sheen_roughness;\n    _14032 = param_4.anisotropy;\n    _14033 = param_4.anisotropy_rotation;\n    _14034 = param_4.specular;\n    _14035 = param_4.ior;\n    _14036 = param_4.specular_color;\n    _14037 = param_4.transmission;\n    _14038 = param_4.thickness;\n    _14039 = param_4.attenuation_color;\n    _14040 = param_4.attenuation_distance;\n    _14041 = param_4.hair;\n    _14042 = param_4.hair_shift;\n    _14043 = param_4.hair_secondary_shift;\n    _14044 = param_4.hair_secondary_color;\n    _14045 = param_4.hair_wrap;\n    _14046 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _13990;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _14021 = param_7;\n    _14023 = param_8;\n    if (_904_fa_emissive.w < 0.5f)\n    {\n        Surface _14152 = { _14021, _14022, _14023, _14024, _14025, _14026, _14027, _14028, _14029, _14030, _14031, _14032, _14033, _14034, _14035, _14036, _14037, _14038, _14039, _14040, _14041, _14042, _14043, _14044, _14045, _14046 };\n        Surface param_9 = _14152;\n        float3 param_10 = _13990;\n        fa_apply_weather(param_9, param_10);\n        _14021 = param_9.albedo;\n        _14022 = param_9.alpha;\n        _14023 = param_9.normal;\n        _14024 = param_9.metallic;\n        _14025 = param_9.roughness;\n        _14026 = param_9.occlusion;\n        _14027 = param_9.emission;\n        _14028 = param_9.clearcoat;\n        _14029 = param_9.clearcoat_roughness;\n        _14030 = param_9.sheen_color;\n        _14031 = param_9.sheen_roughness;\n        _14032 = param_9.anisotropy;\n        _14033 = param_9.anisotropy_rotation;\n        _14034 = param_9.specular;\n        _14035 = param_9.ior;\n        _14036 = param_9.specular_color;\n        _14037 = param_9.transmission;\n        _14038 = param_9.thickness;\n        _14039 = param_9.attenuation_color;\n        _14040 = param_9.attenuation_distance;\n        _14041 = param_9.hair;\n        _14042 = param_9.hair_shift;\n        _14043 = param_9.hair_secondary_shift;\n        _14044 = param_9.hair_secondary_color;\n        _14045 = param_9.hair_wrap;\n        _14046 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_904_fa_emissive.w > 0.5f)\n    {\n        result = _14021;\n    }\n    else\n    {\n        float3 _13159 = normalize(_14023);\n        bool _13165 = _904_fa_gi_px.z > 0.5f;\n        bool _13171;\n        if (_13165)\n        {\n            _13171 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _13171 = _13165;\n        }\n        if (_13171)\n        {\n            float3 param_11 = _13159;\n            float3 param_12 = _13099;\n            fa_pv_apply(param_11, param_12);\n        }\n        float _13182 = clamp(_14024, 0.0f, 1.0f);\n        float _13186 = clamp(_14025, 0.0500000007450580596923828125f, 1.0f);\n        float _13190 = _13186 * _13186;\n        float _13194 = _13190 * _13190;\n        float _13199 = max(dot(_13159, _13099), 9.9999997473787516355514526367188e-05f);\n        float _13205 = 1.0f - _13182;\n        float _13206 = clamp(_14037, 0.0f, 1.0f) * _13205;\n        float3 _13215 = (_14021 * _13205) * (1.0f - _13206);\n        float3 _13222 = lerp(0.039999999105930328369140625f.xxx, _14021, _13182.xxx);\n        float3 f0 = _13222;\n        SurfaceInput _14019 = { fa_world_pos, _13990, fa_world_tangent, _13071, fa_vertex_color, _13099, gl_FrontFacing };\n        SurfaceInput param_13 = _14019;\n        Surface _14205 = { _14021, _14022, _14023, _14024, _14025, _14026, _14027, _14028, _14029, _14030, _14031, _14032, _14033, _14034, _14035, _14036, _14037, _14038, _14039, _14040, _14041, _14042, _14043, _14044, _14045, _14046 };\n        Surface param_14 = _14205;\n        float3 param_15 = _13159;\n        float3 param_16 = _13099;\n        float param_17 = _13182;\n        float param_18 = _13186;\n        float3 param_19 = _13222;\n        FaLayers _13238 = fa_layers_setup(param_13, param_14, param_15, param_16, param_17, param_18, param_19);\n        f0 = param_19;\n        float3 param_20 = _13159;\n        float3 lit = (fa_indirect_diffuse(param_20) * _13215) * _14026;\n        if (_13238.on)\n        {\n            lit *= _13238.base_scale;\n        }\n        int _13260 = fa_cl_ndir + fa_cl_local;\n        float3 _13313;\n        float _13384;\n        for (int ln = 0; ln < _13260; ln++)\n        {\n            int param_21 = ln;\n            int _13273 = fa_cl_light(param_21);\n            int param_22 = _13273;\n            if (fa_baked_keep(param_22) <= 0.0f)\n            {\n                continue;\n            }\n            float3 sgn = _13990;\n            bool _13286 = _904_fa_leaf_a.x > 0.0f;\n            bool _13293;\n            if (_13286)\n            {\n                int param_23 = _13273;\n                _13293 = fa_light_type(param_23) < 2.5f;\n            }\n            else\n            {\n                _13293 = _13286;\n            }\n            if (_13293)\n            {\n                int param_24 = _13273;\n                float3 param_25 = fa_world_pos;\n                float3 param_26 = _13990;\n                sgn = fa_leaf_shadow_normal(param_24, param_25, param_26);\n            }\n            bool _13312;\n            if (_13238.on)\n            {\n                _13312 = _13238.coat > 0.0f;\n            }\n            else\n            {\n                _13312 = _13238.on;\n            }\n            if (_13312)\n            {\n                _13313 = _13238.nc;\n            }\n            else\n            {\n                _13313 = _13159;\n            }\n            bool _13333;\n            if (!_13286)\n            {\n                _13333 = _13238.on && _13238.hair_on;\n            }\n            else\n            {\n                _13333 = _13286;\n            }\n            int param_27 = _13273;\n            float3 param_28 = fa_world_pos;\n            float3 param_29 = sgn;\n            float3 param_30 = _13159;\n            float3 param_31 = _13313;\n            bool param_32 = _13333;\n            LightSample _13348 = fa_light_shadowed(param_27, param_28, param_29, param_30, param_31, param_32);\n            float _13355 = dot(_13159, _13348.direction);\n            float _13356 = max(_13355, 0.0f);\n            float _13362 = _13348.attenuation * _13348.shadow;\n            float3 _13367 = normalize(_13348.direction + _13099);\n            float _13372 = max(dot(_13159, _13367), 0.0f);\n            float _13377 = max(dot(_13099, _13367), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_13238.on)\n                {\n                    _13384 = _13238.f90;\n                }\n                else\n                {\n                    _13384 = 1.0f;\n                }\n                int param_33 = _13273;\n                float3 param_34 = fa_world_pos;\n                float3 param_35 = _13159;\n                float3 param_36 = _13099;\n                float3 param_37 = _13215;\n                float3 param_38 = f0;\n                float param_39 = _13384;\n                float param_40 = _13186;\n                float param_41 = _13199;\n                float param_42 = _13362;\n                float3 area = fa_area_shade(param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42);\n                if (_13238.on)\n                {\n                    FaLayers param_43 = _13238;\n                    float3 param_44 = area;\n                    int param_45 = _13273;\n                    float3 param_46 = _13159;\n                    float3 param_47 = _13099;\n                    float3 param_48 = _13348.direction;\n                    float param_49 = _13199;\n                    float param_50 = _13362;\n                    area = fa_area_layers(param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_13238.on)\n                {\n                    FaLayers param_51 = _13238;\n                    float3 param_52 = _13215;\n                    float3 param_53 = f0;\n                    float3 param_54 = _13159;\n                    float3 param_55 = _13099;\n                    float3 param_56 = _13348.direction;\n                    float3 param_57 = _13367;\n                    float param_58 = _13356;\n                    float param_59 = _13199;\n                    float param_60 = _13372;\n                    float param_61 = _13377;\n                    float param_62 = _13190;\n                    float param_63 = _13194;\n                    int param_64 = _13273;\n                    lit += (fa_layers_light(param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63) * ((fa_light_rgb(param_64) * fa_light_tint) * _13362));\n                }\n                else\n                {\n                    float _13486 = ((_13372 * _13372) * (_13194 - 1.0f)) + 1.0f;\n                    int param_65 = _13273;\n                    lit += (((_13215 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _13377, 5.0f))) * (((_13194 / ((3.1415927410125732421875f * _13486) * _13486)) * (0.5f / max(lerp((2.0f * _13356) * _13199, _13356 + _13199, _13190), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _13356))) * (fa_light_rgb(param_65) * fa_light_tint)) * (_13356 * _13362));\n                }\n            }\n            if (_13286 && (!fa_light_is_area))\n            {\n                float _13554 = clamp(-_13355, 0.0f, 1.0f);\n                if (_13554 > 0.0f)\n                {\n                    int param_66 = _13273;\n                    lit += (((_13215 * _904_fa_leaf_b.xyz) * (fa_light_rgb(param_66) * fa_light_tint)) * (((_13362 * _13554) * pow(clamp(dot(_13099, -_13348.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _904_fa_leaf_a.y)) * _904_fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_67 = _13238;\n        float3 param_68 = _13159;\n        float3 param_69 = _13099;\n        float3 param_70 = f0;\n        float param_71 = _13186;\n        float param_72 = _14026;\n        float3 param_73 = _13159;\n        float param_74 = _13186;\n        lit += (fa_layers_ibl(param_67, param_68, param_69, param_70, param_71, param_72) * fa_pv_reflect(param_73, param_74));\n        if (_13206 > 0.0f)\n        {\n            float _13621;\n            if (_13238.on)\n            {\n                _13621 = _13238.f90;\n            }\n            else\n            {\n                _13621 = 1.0f;\n            }\n            float _13629;\n            if (_13238.on)\n            {\n                _13629 = _13238.base_scale;\n            }\n            else\n            {\n                _13629 = 1.0f;\n            }\n            Surface _14232 = { _14021, _14022, _14023, _14024, _14025, _14026, _14027, _14028, _14029, _14030, _14031, _14032, _14033, _14034, _14035, _14036, _14037, _14038, _14039, _14040, _14041, _14042, _14043, _14044, _14045, _14046 };\n            Surface param_75 = _14232;\n            float3 param_76 = _13159;\n            float3 param_77 = _13099;\n            float param_78 = _13186;\n            float3 param_79 = f0;\n            float param_80 = _13621;\n            float param_81 = _13629;\n            float param_82 = _13206;\n            float param_83 = fa_tr_blend;\n            float3 _13653 = fa_transmitted(param_75, param_76, param_77, param_78, param_79, param_80, param_81, param_82, param_83);\n            fa_tr_blend = param_83;\n            lit += _13653;\n        }\n        result = lit;\n    }\n    float3 _13660 = result;\n    float3 _13661 = _13660 + _14027;\n    result = _13661;\n    float3 param_84 = _13661;\n    float3 param_85 = fa_world_pos;\n    float3 _13667 = fa_shadow_debug(param_84, param_85);\n    result = _13667;\n    float3 param_86 = _13667;\n    result = fa_pv_debug(param_86);\n    bool _13673 = _904_fa_fog.w > 0.0f;\n    bool _13680;\n    if (!_13673)\n    {\n        _13680 = _904_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _13680 = _13673;\n    }\n    if (_13680)\n    {\n        bool _13696;\n        if (_13078)\n        {\n            _13696 = gl_FragCoord.x >= _904_fa_stereo_px.x;\n        }\n        else\n        {\n            _13696 = _13078;\n        }\n        float4 _13697;\n        if (_13696)\n        {\n            _13697 = _904_fa_camera_pos_r;\n        }\n        else\n        {\n            _13697 = _904_fa_camera_pos;\n        }\n        float3 _13707 = fa_world_pos - _13697.xyz;\n        float _13713 = dot(_13707, _904_fa_fog_c.xyz);\n        bool _13717 = _904_fa_fog_c.w > 0.5f;\n        float _13718;\n        if (_13717)\n        {\n            _13718 = _13713;\n        }\n        else\n        {\n            _13718 = length(_13707);\n        }\n        float _13730 = _13718 - _904_fa_fog_b.x;\n        if (_13730 > 0.0f)\n        {\n            float _13739 = _904_fa_fog.w * _13730;\n            float tau = _13739 * _13739;\n            if (_904_fa_fog_b.y > 0.0f)\n            {\n                float _13755;\n                if (_13717)\n                {\n                    _13755 = fa_world_pos.y - (_904_fa_fog_c.y * _13713);\n                }\n                else\n                {\n                    bool _13775;\n                    if (_13078)\n                    {\n                        _13775 = gl_FragCoord.x >= _904_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _13775 = _13078;\n                    }\n                    float4 _13776;\n                    if (_13775)\n                    {\n                        _13776 = _904_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _13776 = _904_fa_camera_pos;\n                    }\n                    _13755 = _13776.y;\n                }\n                float _13795 = lerp(_13755, fa_world_pos.y, clamp(_904_fa_fog_b.x / _13718, 0.0f, 1.0f));\n                float _13799 = fa_world_pos.y - _13795;\n                float _13804 = _13795 - _904_fa_fog_b.z;\n                float _13809 = fa_world_pos.y - _904_fa_fog_b.z;\n                bool _13812 = _13804 <= 0.0f;\n                bool _13813 = !_13812;\n                bool _13819;\n                if (_13813)\n                {\n                    _13819 = _904_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13819 = _13812;\n                }\n                float _13820;\n                if (_13819)\n                {\n                    _13820 = _904_fa_fog_b.y;\n                }\n                else\n                {\n                    _13820 = _904_fa_fog_b.y * exp(-min(_904_fa_fog_b.w * _13804, 80.0f));\n                }\n                bool _13847;\n                if (_13813)\n                {\n                    _13847 = _904_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13847 = _13812;\n                }\n                float _13848;\n                if (_13847)\n                {\n                    _13848 = _904_fa_fog_b.y * _13804;\n                }\n                else\n                {\n                    _13848 = (_904_fa_fog_b.y * (1.0f - exp(-min(_904_fa_fog_b.w * _13804, 80.0f)))) / _904_fa_fog_b.w;\n                }\n                bool _13873 = _13809 <= 0.0f;\n                bool _13880;\n                if (!_13873)\n                {\n                    _13880 = _904_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13880 = _13873;\n                }\n                float _13881;\n                if (_13880)\n                {\n                    _13881 = _904_fa_fog_b.y * _13809;\n                }\n                else\n                {\n                    _13881 = (_904_fa_fog_b.y * (1.0f - exp(-min(_904_fa_fog_b.w * _13809, 80.0f)))) / _904_fa_fog_b.w;\n                }\n                float _13908;\n                if (abs(_13799) < 0.001000000047497451305389404296875f)\n                {\n                    _13908 = _13820;\n                }\n                else\n                {\n                    _13908 = (_13881 - _13848) / _13799;\n                }\n                tau += (_13730 * max(_13908, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_904_fa_retro.w > 0.5f)\n            {\n                f = clamp((_13718 - _904_fa_retro_b.x) / max(_904_fa_retro_b.y - _904_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _904_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _13961 = 1.0f - fa_tr_blend;\n        result /= _13961.xxx;\n        _14022 *= _13961;\n    }\n    if (_904_fa_retro.x > 0.0f)\n    {\n        float3 param_87 = result;\n        float3 _13978 = fa_retro_depth(param_87);\n        result = _13978;\n    }\n    fa_frag_color = float4(result, _14022);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_68",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_904",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2601",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9765",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _104_fa_view_proj : packoffset(c0);\n    row_major float4x4 _104_fa_light_vp : packoffset(c4);\n    float4 _104_fa_uv_scale : packoffset(c8);\n    float4 _104_fa_time : packoffset(c9);\n    float4 _104_fa_lm_so : packoffset(c10);\n    float4 _104_fa_retro : packoffset(c11);\n    float4 _104_fa_weather : packoffset(c12);\n    float4 _104_fa_weather2 : packoffset(c13);\n    float4 _104_fa_wind_a : packoffset(c14);\n    float4 _104_fa_wind_b : packoffset(c15);\n    row_major float4x4 _104_fa_view_proj_r : packoffset(c16);\n    float4 _104_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _386_fa_skin_info : packoffset(c0);\n    float4 _386_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_inst_d0 : TEXCOORD9;\n    float4 fa_inst_d1 : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float3 fa_lm : TEXCOORD7;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\nstatic float raise;\nstatic float4 tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _211 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_211 >> 16) & 255), float((_211 >> 8) & 255), float(_211 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nint fa_morph_header()\n{\n    int _389 = int(_386_fa_skin_info.y);\n    return (_389 == (-2)) ? fa_anim_header : _389;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _399 = fa_morph_header();\n    if (_399 < 0)\n    {\n        return;\n    }\n    int param = _399;\n    float4 _408 = fa_pal_texel(param);\n    int _414 = min(int(_408.x), 64);\n    int _418 = int(_408.y);\n    int _423 = max(int(_408.z), 1);\n    int _427 = int(_408.w);\n    int _430 = _427 & 1;\n    int _431 = 1 + _430;\n    int _435 = _431 + ((_427 >> 1) & 1);\n    if (gl_VertexIndex >= _418)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _474;\n    for (int i = 0; i < _414; i++)\n    {\n        int param_1 = (_399 + 1) + (i >> 1);\n        float4 _469 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _474 = _469.xy;\n        }\n        else\n        {\n            _474 = _469.zw;\n        }\n        int _492 = ((int(_474.x) * _418) + gl_VertexIndex) * _435;\n        int param_2 = _492;\n        int param_3 = _423;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _474.y);\n        if (shading)\n        {\n            if (_430 != 0)\n            {\n                int param_4 = _492 + 1;\n                int param_5 = _423;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _474.y);\n            }\n            if ((_427 & 2) != 0)\n            {\n                int param_6 = _492 + _431;\n                int param_7 = _423;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _474.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _551 = tangent;\n    float3 _553 = _551.xyz + dt;\n    tangent.x = _553.x;\n    tangent.y = _553.y;\n    tangent.z = _553.z;\n    bool _567;\n    if (shading)\n    {\n        _567 = int(_386_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _567 = shading;\n    }\n    if (_567)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_427 & 2) != 0)\n        {\n            float4 _583 = tangent;\n            float4 _585 = tangent;\n            float4 _590 = tangent;\n            float3 _592 = _590.xyz * rsqrt(max(dot(_583.xyz, _585.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _592.x;\n            tangent.y = _592.y;\n            tangent.z = _592.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _271 = cross(model[1].xyz, model[2].xyz);\n    float _275 = (dot(model[0].xyz, _271) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _825 = { mul(float4(position, 1.0f), model).xyz, (((_271 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _275, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _275), texcoord0 * _104_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _825;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _112 = _104_fa_stereo.x > 0.5f;\n    bool _122;\n    if (_112)\n    {\n        _122 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _122 = _112;\n    }\n    float4x4 _124;\n    if (_122)\n    {\n        _124 = _104_fa_view_proj_r;\n    }\n    else\n    {\n        _124 = _104_fa_view_proj;\n    }\n    return _124;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _141 = _104_fa_retro.x > 0.0f;\n    bool _148;\n    if (_141)\n    {\n        _148 = p.w > 0.0f;\n    }\n    else\n    {\n        _148 = _141;\n    }\n    if (_148)\n    {\n        float2 _161 = float2(_104_fa_retro.x * _104_fa_retro.y, _104_fa_retro.x) * 0.5f;\n        float4 _162 = p;\n        float _165 = p.w;\n        float _176 = p.w;\n        float2 _177 = (floor(((_162.xy / _165.xx) * _161) + 0.5f.xx) / _161) * _176;\n        p.x = _177.x;\n        p.y = _177.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _189;\n    if (_104_fa_retro.z > 0.5f)\n    {\n        _189 = uv * p.w;\n    }\n    else\n    {\n        _189 = uv;\n    }\n    return _189;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _624 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _829 = _624.uv;\n    VertexData param_6 = _624;\n    vertex(param_6);\n    _829 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _653 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _653;\n    float4 param_7 = _653;\n    float4 _656 = fa_retro_snap(param_7);\n    clip = _656;\n    float2 param_8 = _829;\n    float4 param_9 = _656;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_104_fa_stereo.x > 0.5f)\n    {\n        float _675 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _859 = clip;\n        inside = _859.w + (_675 * _859.x);\n        _859.x = (0.5f * _859.x) + ((0.5f * _675) * _859.w);\n        clip = _859;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_inst_v0 = fa_inst_v0;\n    stage_output.fa_inst_v1 = fa_inst_v1;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_357",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_904",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2601",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9765",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _95_fa_view_proj : packoffset(c0);\n    row_major float4x4 _95_fa_light_vp : packoffset(c4);\n    float4 _95_fa_uv_scale : packoffset(c8);\n    float4 _95_fa_time : packoffset(c9);\n    float4 _95_fa_lm_so : packoffset(c10);\n    float4 _95_fa_retro : packoffset(c11);\n    float4 _95_fa_weather : packoffset(c12);\n    float4 _95_fa_weather2 : packoffset(c13);\n    float4 _95_fa_wind_a : packoffset(c14);\n    float4 _95_fa_wind_b : packoffset(c15);\n    row_major float4x4 _95_fa_view_proj_r : packoffset(c16);\n    float4 _95_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _398_fa_skin_info : packoffset(c0);\n    float4 _398_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_inst_d0 : TEXCOORD11;\n    float4 fa_inst_d1 : TEXCOORD12;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float3 fa_lm : TEXCOORD7;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic float raise;\nstatic float4 tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _201 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_201 >> 16) & 255), float((_201 >> 8) & 255), float(_201 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _364 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _364) & 65535u);\n    return float((weights[i >> 1] >> _364) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_398_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _411 = int(_398_fa_skin_layout.x);\n    if (_411 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _428 = asfloat(weights[i]);\n            int _441 = base + ((int(joints[i]) + ((_428 < 0.0f) ? 256 : 0)) * 3);\n            float _444 = abs(_428);\n            int param = _441;\n            r0 += (fa_pal_texel(param) * _444);\n            int param_1 = _441 + 1;\n            r1 += (fa_pal_texel(param_1) * _444);\n            int param_2 = _441 + 2;\n            r2 += (fa_pal_texel(param_2) * _444);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _411)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _495 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_495 == 0.0f)\n            {\n                break;\n            }\n            int _506 = base + (param_6 * 3);\n            total += _495;\n            int param_7 = _506;\n            r0 += (fa_pal_texel(param_7) * _495);\n            int param_8 = _506 + 1;\n            r1 += (fa_pal_texel(param_8) * _495);\n            int param_9 = _506 + 2;\n            r2 += (fa_pal_texel(param_9) * _495);\n        }\n        if ((_411 < 8) && (total > 0.0f))\n        {\n            float4 _544 = total.xxxx;\n            r0 /= _544;\n            r1 /= _544;\n            r2 /= _544;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _261 = cross(model[1].xyz, model[2].xyz);\n    float _265 = (dot(model[0].xyz, _261) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _813 = { mul(float4(position, 1.0f), model).xyz, (((_261 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _265, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _265), texcoord0 * _95_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _813;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _102 = _95_fa_stereo.x > 0.5f;\n    bool _112;\n    if (_102)\n    {\n        _112 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _112 = _102;\n    }\n    float4x4 _114;\n    if (_112)\n    {\n        _114 = _95_fa_view_proj_r;\n    }\n    else\n    {\n        _114 = _95_fa_view_proj;\n    }\n    return _114;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _131 = _95_fa_retro.x > 0.0f;\n    bool _138;\n    if (_131)\n    {\n        _138 = p.w > 0.0f;\n    }\n    else\n    {\n        _138 = _131;\n    }\n    if (_138)\n    {\n        float2 _151 = float2(_95_fa_retro.x * _95_fa_retro.y, _95_fa_retro.x) * 0.5f;\n        float4 _152 = p;\n        float _155 = p.w;\n        float _166 = p.w;\n        float2 _167 = (floor(((_152.xy / _155.xx) * _151) + 0.5f.xx) / _151) * _166;\n        p.x = _167.x;\n        p.y = _167.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _179;\n    if (_95_fa_retro.z > 0.5f)\n    {\n        _179 = uv * p.w;\n    }\n    else\n    {\n        _179 = uv;\n    }\n    return _179;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _618 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _817 = _618.uv;\n    VertexData param_6 = _618;\n    vertex(param_6);\n    _817 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _647 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _647;\n    float4 param_7 = _647;\n    float4 _650 = fa_retro_snap(param_7);\n    clip = _650;\n    float2 param_8 = _817;\n    float4 param_9 = _650;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_95_fa_stereo.x > 0.5f)\n    {\n        float _669 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _851 = clip;\n        inside = _851.w + (_669 * _851.x);\n        _851.x = (0.5f * _851.x) + ((0.5f * _669) * _851.w);\n        clip = _851;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _775 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_775, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_inst_v0 = fa_inst_v0;\n    stage_output.fa_inst_v1 = fa_inst_v1;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_90",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_368",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_904",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2601",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9765",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _120_fa_view_proj : packoffset(c0);\n    row_major float4x4 _120_fa_light_vp : packoffset(c4);\n    float4 _120_fa_uv_scale : packoffset(c8);\n    float4 _120_fa_time : packoffset(c9);\n    float4 _120_fa_lm_so : packoffset(c10);\n    float4 _120_fa_retro : packoffset(c11);\n    float4 _120_fa_weather : packoffset(c12);\n    float4 _120_fa_weather2 : packoffset(c13);\n    float4 _120_fa_wind_a : packoffset(c14);\n    float4 _120_fa_wind_b : packoffset(c15);\n    row_major float4x4 _120_fa_view_proj_r : packoffset(c16);\n    float4 _120_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _423_fa_skin_info : packoffset(c0);\n    float4 _423_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_inst_d0 : TEXCOORD11;\n    float4 fa_inst_d1 : TEXCOORD12;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float3 fa_lm : TEXCOORD7;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\nstatic float raise;\nstatic float4 tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _226 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_226 >> 16) & 255), float((_226 >> 8) & 255), float(_226 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nint fa_morph_header()\n{\n    int _648 = int(_423_fa_skin_info.y);\n    return (_648 == (-2)) ? fa_anim_header : _648;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _658 = fa_morph_header();\n    if (_658 < 0)\n    {\n        return;\n    }\n    int param = _658;\n    float4 _667 = fa_pal_texel(param);\n    int _673 = min(int(_667.x), 64);\n    int _677 = int(_667.y);\n    int _682 = max(int(_667.z), 1);\n    int _686 = int(_667.w);\n    int _689 = _686 & 1;\n    int _690 = 1 + _689;\n    int _694 = _690 + ((_686 >> 1) & 1);\n    if (gl_VertexIndex >= _677)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _733;\n    for (int i = 0; i < _673; i++)\n    {\n        int param_1 = (_658 + 1) + (i >> 1);\n        float4 _728 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _733 = _728.xy;\n        }\n        else\n        {\n            _733 = _728.zw;\n        }\n        int _751 = ((int(_733.x) * _677) + gl_VertexIndex) * _694;\n        int param_2 = _751;\n        int param_3 = _682;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _733.y);\n        if (shading)\n        {\n            if (_689 != 0)\n            {\n                int param_4 = _751 + 1;\n                int param_5 = _682;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _733.y);\n            }\n            if ((_686 & 2) != 0)\n            {\n                int param_6 = _751 + _690;\n                int param_7 = _682;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _733.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _810 = tangent;\n    float3 _812 = _810.xyz + dt;\n    tangent.x = _812.x;\n    tangent.y = _812.y;\n    tangent.z = _812.z;\n    bool _826;\n    if (shading)\n    {\n        _826 = int(_423_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _826 = shading;\n    }\n    if (_826)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_686 & 2) != 0)\n        {\n            float4 _842 = tangent;\n            float4 _844 = tangent;\n            float4 _849 = tangent;\n            float3 _851 = _849.xyz * rsqrt(max(dot(_842.xyz, _844.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _851.x;\n            tangent.y = _851.y;\n            tangent.z = _851.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _389 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _389) & 65535u);\n    return float((weights[i >> 1] >> _389) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_423_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _436 = int(_423_fa_skin_layout.x);\n    if (_436 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _453 = asfloat(weights[i]);\n            int _466 = base + ((int(joints[i]) + ((_453 < 0.0f) ? 256 : 0)) * 3);\n            float _469 = abs(_453);\n            int param = _466;\n            r0 += (fa_pal_texel(param) * _469);\n            int param_1 = _466 + 1;\n            r1 += (fa_pal_texel(param_1) * _469);\n            int param_2 = _466 + 2;\n            r2 += (fa_pal_texel(param_2) * _469);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _436)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _520 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_520 == 0.0f)\n            {\n                break;\n            }\n            int _531 = base + (param_6 * 3);\n            total += _520;\n            int param_7 = _531;\n            r0 += (fa_pal_texel(param_7) * _520);\n            int param_8 = _531 + 1;\n            r1 += (fa_pal_texel(param_8) * _520);\n            int param_9 = _531 + 2;\n            r2 += (fa_pal_texel(param_9) * _520);\n        }\n        if ((_436 < 8) && (total > 0.0f))\n        {\n            float4 _569 = total.xxxx;\n            r0 /= _569;\n            r1 /= _569;\n            r2 /= _569;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _286 = cross(model[1].xyz, model[2].xyz);\n    float _290 = (dot(model[0].xyz, _286) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1093 = { mul(float4(position, 1.0f), model).xyz, (((_286 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _290, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _290), texcoord0 * _120_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1093;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _127 = _120_fa_stereo.x > 0.5f;\n    bool _137;\n    if (_127)\n    {\n        _137 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _137 = _127;\n    }\n    float4x4 _139;\n    if (_137)\n    {\n        _139 = _120_fa_view_proj_r;\n    }\n    else\n    {\n        _139 = _120_fa_view_proj;\n    }\n    return _139;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _156 = _120_fa_retro.x > 0.0f;\n    bool _163;\n    if (_156)\n    {\n        _163 = p.w > 0.0f;\n    }\n    else\n    {\n        _163 = _156;\n    }\n    if (_163)\n    {\n        float2 _176 = float2(_120_fa_retro.x * _120_fa_retro.y, _120_fa_retro.x) * 0.5f;\n        float4 _177 = p;\n        float _180 = p.w;\n        float _191 = p.w;\n        float2 _192 = (floor(((_177.xy / _180.xx) * _176) + 0.5f.xx) / _176) * _191;\n        p.x = _192.x;\n        p.y = _192.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _204;\n    if (_120_fa_retro.z > 0.5f)\n    {\n        _204 = uv * p.w;\n    }\n    else\n    {\n        _204 = uv;\n    }\n    return _204;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _883 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _1097 = _883.uv;\n    VertexData param_6 = _883;\n    vertex(param_6);\n    _1097 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _912 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _912;\n    float4 param_7 = _912;\n    float4 _915 = fa_retro_snap(param_7);\n    clip = _915;\n    float2 param_8 = _1097;\n    float4 param_9 = _915;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_120_fa_stereo.x > 0.5f)\n    {\n        float _934 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _1139 = clip;\n        inside = _1139.w + (_934 * _1139.x);\n        _1139.x = (0.5f * _1139.x) + ((0.5f * _934) * _1139.w);\n        clip = _1139;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1060 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1060, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_inst_v0 = fa_inst_v0;\n    stage_output.fa_inst_v1 = fa_inst_v1;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_394",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_904",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2601",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9765",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _89_fa_view_proj : packoffset(c0);\n    row_major float4x4 _89_fa_light_vp : packoffset(c4);\n    float4 _89_fa_uv_scale : packoffset(c8);\n    float4 _89_fa_time : packoffset(c9);\n    float4 _89_fa_lm_so : packoffset(c10);\n    float4 _89_fa_retro : packoffset(c11);\n    float4 _89_fa_weather : packoffset(c12);\n    float4 _89_fa_weather2 : packoffset(c13);\n    float4 _89_fa_wind_a : packoffset(c14);\n    float4 _89_fa_wind_b : packoffset(c15);\n    row_major float4x4 _89_fa_view_proj_r : packoffset(c16);\n    float4 _89_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _393_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _393_fa_vel_prev_vp : packoffset(c4);\n    float4 _393_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_inst_d0 : TEXCOORD9;\n    float4 fa_inst_d1 : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float fa_pre_depth : TEXCOORD7;\n    float3 fa_pre_r0 : TEXCOORD8;\n    float3 fa_pre_r1 : TEXCOORD9;\n    float3 fa_pre_r2 : TEXCOORD10;\n    float3 fa_vel_cur : TEXCOORD11;\n    float3 fa_vel_prev : TEXCOORD12;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic float raise;\nstatic float4 tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _197 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_197 >> 16) & 255), float((_197 >> 8) & 255), float(_197 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nfloat4 fa_time_now()\n{\n    return _89_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _262 = cross(model[1].xyz, model[2].xyz);\n    float _266 = (dot(model[0].xyz, _262) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _677 = { mul(float4(position, 1.0f), model).xyz, (((_262 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _266, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _266), texcoord0 * _89_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _677;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _98 = _89_fa_stereo.x > 0.5f;\n    bool _108;\n    if (_98)\n    {\n        _108 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _108 = _98;\n    }\n    float4x4 _110;\n    if (_108)\n    {\n        _110 = _89_fa_view_proj_r;\n    }\n    else\n    {\n        _110 = _89_fa_view_proj;\n    }\n    return _110;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _126 = _89_fa_retro.x > 0.0f;\n    bool _133;\n    if (_126)\n    {\n        _133 = p.w > 0.0f;\n    }\n    else\n    {\n        _133 = _126;\n    }\n    if (_133)\n    {\n        float2 _146 = float2(_89_fa_retro.x * _89_fa_retro.y, _89_fa_retro.x) * 0.5f;\n        float4 _147 = p;\n        float _150 = p.w;\n        float _161 = p.w;\n        float2 _162 = (floor(((_147.xy / _150.xx) * _146) + 0.5f.xx) / _146) * _161;\n        p.x = _162.x;\n        p.y = _162.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _174;\n    if (_89_fa_retro.z > 0.5f)\n    {\n        _174 = uv * p.w;\n    }\n    else\n    {\n        _174 = uv;\n    }\n    return _174;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _397;\n    if (has_prev)\n    {\n        _397 = _393_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _397 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _412 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _678 = _412.world_pos;\n    float2 _681 = _412.uv;\n    VertexData param_6 = _412;\n    vertex(param_6);\n    _678 = param_6.world_pos;\n    _681 = param_6.uv;\n    float4 _426 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _444 = mul(_426, fa_view_proj_eye());\n    float4 clip = _444;\n    float4 param_7 = _444;\n    float4 _450 = fa_retro_snap(param_7);\n    clip = _450;\n    float2 param_8 = _681;\n    float4 param_9 = _450;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_678, 1.0f), _89_fa_light_vp).z;\n    fa_pre_r0 = float3(_89_fa_light_vp[0].x, _89_fa_light_vp[1].x, _89_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_89_fa_light_vp[0].y, _89_fa_light_vp[1].y, _89_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_89_fa_light_vp[0].z, _89_fa_light_vp[1].z, _89_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_397)\n    {\n        fa_vtime.x = _393_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_426, _393_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _393_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    stage_output.fa_inst_v0 = fa_inst_v0;\n    stage_output.fa_inst_v1 = fa_inst_v1;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _157_boost : packoffset(c0);\n    float _157_fa_pad0 : packoffset(c0.y);\n    float _157_fa_pad1 : packoffset(c0.z);\n    float _157_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _242_fa_camera_pos : packoffset(c0);\n    float4 _242_fa_ambient : packoffset(c1);\n    float4 _242_fa_base_color : packoffset(c2);\n    float4 _242_fa_emissive : packoffset(c3);\n    float4 _242_fa_model_emissive : packoffset(c4);\n    float4 _242_fa_pbr : packoffset(c5);\n    float4 _242_fa_maps : packoffset(c6);\n    float4 _242_fa_fog : packoffset(c7);\n    float4 _242_fa_fog_b : packoffset(c8);\n    float4 _242_fa_fog_c : packoffset(c9);\n    float4 _242_fa_counts : packoffset(c10);\n    float4 _242_fa_env_sky : packoffset(c11);\n    float4 _242_fa_env_horizon : packoffset(c12);\n    float4 _242_fa_time : packoffset(c13);\n    float4 _242_fa_cl_vpx : packoffset(c14);\n    float4 _242_fa_cl_vpy : packoffset(c15);\n    float4 _242_fa_cl_vpw : packoffset(c16);\n    float4 _242_fa_cl_fwd : packoffset(c17);\n    float4 _242_fa_cl_grid : packoffset(c18);\n    float4 _242_fa_cl_info : packoffset(c19);\n    float4 _242_fa_layers_a : packoffset(c20);\n    float4 _242_fa_layers_b : packoffset(c21);\n    float4 _242_fa_layers_c : packoffset(c22);\n    float4 _242_fa_layers_d : packoffset(c23);\n    float4 _242_fa_ct_a : packoffset(c24);\n    float4 _242_fa_ct_b : packoffset(c25);\n    float4 _242_fa_ct_vpx : packoffset(c26);\n    float4 _242_fa_ct_vpy : packoffset(c27);\n    float4 _242_fa_ct_vpw : packoffset(c28);\n    float4 _242_fa_ct_fwd : packoffset(c29);\n    float4 _242_fa_tr_a : packoffset(c30);\n    float4 _242_fa_tr_b : packoffset(c31);\n    float4 _242_fa_probe_sh[9] : packoffset(c32);\n    float4 _242_fa_atlas : packoffset(c41);\n    float4 _242_fa_rpa_tile : packoffset(c42);\n    float4 _242_fa_rpa_pos : packoffset(c43);\n    float4 _242_fa_rpa_bx : packoffset(c44);\n    float4 _242_fa_rpa_by : packoffset(c45);\n    float4 _242_fa_rpa_bz : packoffset(c46);\n    float4 _242_fa_rpb_tile : packoffset(c47);\n    float4 _242_fa_rpb_pos : packoffset(c48);\n    float4 _242_fa_rpb_bx : packoffset(c49);\n    float4 _242_fa_rpb_by : packoffset(c50);\n    float4 _242_fa_rpb_bz : packoffset(c51);\n    float4 _242_fa_gi : packoffset(c52);\n    float4 _242_fa_gi_px : packoffset(c53);\n    float4 _242_fa_retro : packoffset(c54);\n    float4 _242_fa_retro_b : packoffset(c55);\n    float4 _242_fa_layers_e : packoffset(c56);\n    float4 _242_fa_layers_f : packoffset(c57);\n    float4 _242_fa_leaf_a : packoffset(c58);\n    float4 _242_fa_leaf_b : packoffset(c59);\n    float4 _242_fa_weather : packoffset(c60);\n    float4 _242_fa_weather2 : packoffset(c61);\n    float4 _242_fa_weather3 : packoffset(c62);\n    float4 _242_fa_weather4 : packoffset(c63);\n    float4 _242_fa_camera_pos_r : packoffset(c64);\n    float4 _242_fa_stereo_px : packoffset(c65);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float fa_pre_depth : TEXCOORD7;\n    float3 fa_pre_r0 : TEXCOORD8;\n    float3 fa_pre_r1 : TEXCOORD9;\n    float3 fa_pre_r2 : TEXCOORD10;\n    float3 fa_vel_cur : TEXCOORD11;\n    float3 fa_vel_prev : TEXCOORD12;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\nstatic float raise;\nstatic float4 tint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _247;\n    if (_242_fa_retro_b.z > 0.5f)\n    {\n        _247 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _247 = uv;\n    }\n    return _247;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _225 = fa_linear_to_srgb(param);\n        c = _225;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _234 = fa_srgb_to_linear(param_1);\n            c = _234;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _79;\n    if (i.front_facing)\n    {\n        _79 = i.world_normal;\n    }\n    else\n    {\n        _79 = -i.world_normal;\n    }\n    float3 _103 = normalize(i.world_tangent.xyz - (_79 * dot(_79, i.world_tangent.xyz)));\n    float3 _131 = normalize(((_103 * m.x) + ((cross(_79, _103) * i.world_tangent.w) * m.y)) + (_79 * m.z));\n    float3 _134;\n    if (i.front_facing)\n    {\n        _134 = _131;\n    }\n    else\n    {\n        _134 = -_131;\n    }\n    return _134;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _242_fa_env_horizon.w);\n    float param = _242_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _299 = fa_tex_fix(param_2, param_3);\n    float4 _1010 = base_t;\n    _1010.x = _299.x;\n    _1010.y = _299.y;\n    _1010.z = _299.z;\n    base_t = _1010;\n    float4 _315 = (_1010 * _242_fa_base_color) * i.vertex_color;\n    float3 _953 = i.world_normal;\n    float2 _976 = 0.0f.xx;\n    if (_242_fa_maps.z > 0.5f)\n    {\n        float param_4 = _242_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _242_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _353 = fa_tex_fix(param_6, param_7);\n        float3 m = (_353 * 2.0f) - 1.0f.xxx;\n        bool _361 = _242_fa_layers_f.w > 0.5f;\n        bool _368;\n        if (_361)\n        {\n            _368 = _242_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _368 = _361;\n        }\n        if (_368)\n        {\n            _976 = m.xy;\n        }\n        else\n        {\n            float3 _377 = m;\n            float2 _379 = _377.xy * _242_fa_maps.x;\n            float3 _1018 = _377;\n            _1018.x = _379.x;\n            _1018.y = _379.y;\n            m = _1018;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1018;\n            _953 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _242_fa_env_horizon.w);\n    float param_10 = _242_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _410 = fa_tex_fix(param_12, param_13);\n    float4 _1021 = mrt;\n    _1021.x = _410.x;\n    _1021.y = _410.y;\n    _1021.z = _410.z;\n    mrt = _1021;\n    float4 _442 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _242_fa_env_horizon.w);\n    float param_14 = _242_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _442.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _454 = fa_tex_fix(param_16, param_17);\n    float param_18 = _242_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _242_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _486 = fa_tex_fix(param_20, param_21);\n    float _958 = _242_fa_layers_a.x;\n    float _959 = _242_fa_layers_a.y;\n    float _962 = _242_fa_layers_a.z;\n    float _961 = _242_fa_layers_b.w;\n    float _964 = _242_fa_layers_c.x;\n    if (_242_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_242_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _958 *= _454.y;\n            _959 *= _454.z;\n            _961 *= _442.w;\n        }\n        if (_242_fa_layers_c.z > 1.5f)\n        {\n            _962 *= mrt.x;\n            _964 *= mrt.w;\n        }\n    }\n    Surface _1003 = { _315.xyz, _315.w, _953, clamp(_242_fa_pbr.x * _410.z, 0.0f, 1.0f), clamp(_242_fa_pbr.y * _410.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_242_fa_maps.y * (_454.x - 1.0f)), _242_fa_emissive.xyz + (_242_fa_model_emissive.xyz * _486), _958, _959, _242_fa_layers_b.xyz, _961, _962, _242_fa_layers_a.w, _964, _242_fa_layers_c.y, _242_fa_layers_d.xyz, _242_fa_tr_a.x, _242_fa_tr_a.y, _242_fa_tr_b.xyz, _242_fa_tr_a.z, _242_fa_layers_e.x, _242_fa_layers_e.y, _242_fa_layers_e.z, _242_fa_layers_f.xyz, _242_fa_layers_e.w, _976 };\n    return _1003;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * _157_boost);\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _824 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _824 = -_824;\n    }\n    float2 param = fa_uv;\n    float2 _656 = fa_retro_uv(param);\n    bool _664 = _242_fa_stereo_px.x > 0.0f;\n    bool _672;\n    if (_664)\n    {\n        _672 = gl_FragCoord.x >= _242_fa_stereo_px.x;\n    }\n    else\n    {\n        _672 = _664;\n    }\n    float4 _673;\n    if (_672)\n    {\n        _673 = _242_fa_camera_pos_r;\n    }\n    else\n    {\n        _673 = _242_fa_camera_pos;\n    }\n    float3 _686 = normalize(_673.xyz - fa_world_pos);\n    SurfaceInput _837 = { fa_world_pos, _824, fa_world_tangent, _656, fa_vertex_color, _686, gl_FrontFacing };\n    SurfaceInput param_1 = _837;\n    SurfaceInput _845 = { fa_world_pos, _824, fa_world_tangent, _656, fa_vertex_color, _686, gl_FrontFacing };\n    SurfaceInput param_2 = _845;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _701 = normalize(param_3.normal);\n    float3 _716 = normalize(float3(dot(fa_pre_r0, _701), dot(fa_pre_r1, _701), dot(fa_pre_r2, _701)));\n    float _728 = _716.z;\n    float2 e = _716.xy / ((abs(_716.x) + abs(_716.y)) + abs(_728)).xx;\n    if (_728 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _771 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _778;\n    if (_771)\n    {\n        _778 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _778 = _771;\n    }\n    if (_778)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_86",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_364",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_157",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_242",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _126_fa_view_proj : packoffset(c0);\n    row_major float4x4 _126_fa_light_vp : packoffset(c4);\n    float4 _126_fa_uv_scale : packoffset(c8);\n    float4 _126_fa_time : packoffset(c9);\n    float4 _126_fa_lm_so : packoffset(c10);\n    float4 _126_fa_retro : packoffset(c11);\n    float4 _126_fa_weather : packoffset(c12);\n    float4 _126_fa_weather2 : packoffset(c13);\n    float4 _126_fa_wind_a : packoffset(c14);\n    float4 _126_fa_wind_b : packoffset(c15);\n    row_major float4x4 _126_fa_view_proj_r : packoffset(c16);\n    float4 _126_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _410_fa_skin_info : packoffset(c0);\n    float4 _410_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _845_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _845_fa_vel_prev_vp : packoffset(c4);\n    float4 _845_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_inst_d0 : TEXCOORD9;\n    float4 fa_inst_d1 : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float fa_pre_depth : TEXCOORD7;\n    float3 fa_pre_r0 : TEXCOORD8;\n    float3 fa_pre_r1 : TEXCOORD9;\n    float3 fa_pre_r2 : TEXCOORD10;\n    float3 fa_vel_cur : TEXCOORD11;\n    float3 fa_vel_prev : TEXCOORD12;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\nstatic float raise;\nstatic float4 tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _232 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_232 >> 16) & 255), float((_232 >> 8) & 255), float(_232 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nint fa_morph_header()\n{\n    int _413 = int(_410_fa_skin_info.y);\n    return (_413 == (-2)) ? fa_anim_header : _413;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _423 = fa_morph_header();\n    if (_423 < 0)\n    {\n        return;\n    }\n    int param = _423;\n    float4 _432 = fa_pal_texel(param);\n    int _438 = min(int(_432.x), 64);\n    int _442 = int(_432.y);\n    int _447 = max(int(_432.z), 1);\n    int _451 = int(_432.w);\n    int _454 = _451 & 1;\n    int _455 = 1 + _454;\n    int _459 = _455 + ((_451 >> 1) & 1);\n    if (gl_VertexIndex >= _442)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _498;\n    for (int i = 0; i < _438; i++)\n    {\n        int param_1 = (_423 + 1) + (i >> 1);\n        float4 _493 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _498 = _493.xy;\n        }\n        else\n        {\n            _498 = _493.zw;\n        }\n        int _516 = ((int(_498.x) * _442) + gl_VertexIndex) * _459;\n        int param_2 = _516;\n        int param_3 = _447;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _498.y);\n        if (shading)\n        {\n            if (_454 != 0)\n            {\n                int param_4 = _516 + 1;\n                int param_5 = _447;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _498.y);\n            }\n            if ((_451 & 2) != 0)\n            {\n                int param_6 = _516 + _455;\n                int param_7 = _447;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _498.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _575 = tangent;\n    float3 _577 = _575.xyz + dt;\n    tangent.x = _577.x;\n    tangent.y = _577.y;\n    tangent.z = _577.z;\n    bool _591;\n    if (shading)\n    {\n        _591 = int(_410_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _591 = shading;\n    }\n    if (_591)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_451 & 2) != 0)\n        {\n            float4 _607 = tangent;\n            float4 _609 = tangent;\n            float4 _614 = tangent;\n            float3 _616 = _614.xyz * rsqrt(max(dot(_607.xyz, _609.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _616.x;\n            tangent.y = _616.y;\n            tangent.z = _616.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _126_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _297 = cross(model[1].xyz, model[2].xyz);\n    float _301 = (dot(model[0].xyz, _297) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1151 = { mul(float4(position, 1.0f), model).xyz, (((_297 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _301, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _301), texcoord0 * _126_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1151;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _134 = _126_fa_stereo.x > 0.5f;\n    bool _144;\n    if (_134)\n    {\n        _144 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _144 = _134;\n    }\n    float4x4 _146;\n    if (_144)\n    {\n        _146 = _126_fa_view_proj_r;\n    }\n    else\n    {\n        _146 = _126_fa_view_proj;\n    }\n    return _146;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _162 = _126_fa_retro.x > 0.0f;\n    bool _169;\n    if (_162)\n    {\n        _169 = p.w > 0.0f;\n    }\n    else\n    {\n        _169 = _162;\n    }\n    if (_169)\n    {\n        float2 _182 = float2(_126_fa_retro.x * _126_fa_retro.y, _126_fa_retro.x) * 0.5f;\n        float4 _183 = p;\n        float _186 = p.w;\n        float _197 = p.w;\n        float2 _198 = (floor(((_183.xy / _186.xx) * _182) + 0.5f.xx) / _182) * _197;\n        p.x = _198.x;\n        p.y = _198.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _210;\n    if (_126_fa_retro.z > 0.5f)\n    {\n        _210 = uv * p.w;\n    }\n    else\n    {\n        _210 = uv;\n    }\n    return _210;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _643 = fa_pal_texel(param);\n    int _648 = min(int(_643.x), 64);\n    int _652 = int(_643.y);\n    int _657 = max(int(_643.z), 1);\n    int _661 = int(_643.w);\n    int _669 = (1 + (_661 & 1)) + ((_661 >> 1) & 1);\n    if (gl_VertexIndex >= _652)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _700;\n    for (int i = 0; i < _648; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _695 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _700 = _695.xy;\n        }\n        else\n        {\n            _700 = _695.zw;\n        }\n        int param_2 = ((int(_700.x) * _652) + gl_VertexIndex) * _669;\n        int param_3 = _657;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _700.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _736 = int(_410_fa_skin_info.z);\n    int hp = _736;\n    if (_736 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _849;\n    if (has_prev)\n    {\n        _849 = _845_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _849 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _864 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1152 = _864.world_pos;\n    float2 _1155 = _864.uv;\n    VertexData param_6 = _864;\n    vertex(param_6);\n    _1152 = param_6.world_pos;\n    _1155 = param_6.uv;\n    float4 _878 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _896 = mul(_878, fa_view_proj_eye());\n    float4 clip = _896;\n    float4 param_7 = _896;\n    float4 _902 = fa_retro_snap(param_7);\n    clip = _902;\n    float2 param_8 = _1155;\n    float4 param_9 = _902;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_1152, 1.0f), _126_fa_light_vp).z;\n    fa_pre_r0 = float3(_126_fa_light_vp[0].x, _126_fa_light_vp[1].x, _126_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_126_fa_light_vp[0].y, _126_fa_light_vp[1].y, _126_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_126_fa_light_vp[0].z, _126_fa_light_vp[1].z, _126_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_849)\n    {\n        fa_vtime.x = _845_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_878, _845_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _845_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    stage_output.fa_inst_v0 = fa_inst_v0;\n    stage_output.fa_inst_v1 = fa_inst_v1;\n    return stage_output;\n}\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_123",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_382",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_818",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_157",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_242",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _119_fa_view_proj : packoffset(c0);\n    row_major float4x4 _119_fa_light_vp : packoffset(c4);\n    float4 _119_fa_uv_scale : packoffset(c8);\n    float4 _119_fa_time : packoffset(c9);\n    float4 _119_fa_lm_so : packoffset(c10);\n    float4 _119_fa_retro : packoffset(c11);\n    float4 _119_fa_weather : packoffset(c12);\n    float4 _119_fa_weather2 : packoffset(c13);\n    float4 _119_fa_wind_a : packoffset(c14);\n    float4 _119_fa_wind_b : packoffset(c15);\n    row_major float4x4 _119_fa_view_proj_r : packoffset(c16);\n    float4 _119_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _424_fa_skin_info : packoffset(c0);\n    float4 _424_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _904_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _904_fa_vel_prev_vp : packoffset(c4);\n    float4 _904_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_inst_d0 : TEXCOORD11;\n    float4 fa_inst_d1 : TEXCOORD12;\n    float4 fa_prev_r0 : TEXCOORD13;\n    float4 fa_prev_r1 : TEXCOORD14;\n    float4 fa_prev_r2 : TEXCOORD15;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float fa_pre_depth : TEXCOORD7;\n    float3 fa_pre_r0 : TEXCOORD8;\n    float3 fa_pre_r1 : TEXCOORD9;\n    float3 fa_pre_r2 : TEXCOORD10;\n    float3 fa_vel_cur : TEXCOORD11;\n    float3 fa_vel_prev : TEXCOORD12;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic float raise;\nstatic float4 tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _224 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_224 >> 16) & 255), float((_224 >> 8) & 255), float(_224 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _390 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _390) & 65535u);\n    return float((weights[i >> 1] >> _390) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_424_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _436 = int(_424_fa_skin_layout.x);\n    if (_436 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _453 = asfloat(weights[i]);\n            int _466 = base + ((int(joints[i]) + ((_453 < 0.0f) ? 256 : 0)) * 3);\n            float _469 = abs(_453);\n            int param = _466;\n            r0 += (fa_pal_texel(param) * _469);\n            int param_1 = _466 + 1;\n            r1 += (fa_pal_texel(param_1) * _469);\n            int param_2 = _466 + 2;\n            r2 += (fa_pal_texel(param_2) * _469);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _436)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _520 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_520 == 0.0f)\n            {\n                break;\n            }\n            int _531 = base + (param_6 * 3);\n            total += _520;\n            int param_7 = _531;\n            r0 += (fa_pal_texel(param_7) * _520);\n            int param_8 = _531 + 1;\n            r1 += (fa_pal_texel(param_8) * _520);\n            int param_9 = _531 + 2;\n            r2 += (fa_pal_texel(param_9) * _520);\n        }\n        if ((_436 < 8) && (total > 0.0f))\n        {\n            float4 _569 = total.xxxx;\n            r0 /= _569;\n            r1 /= _569;\n            r2 /= _569;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _119_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _289 = cross(model[1].xyz, model[2].xyz);\n    float _293 = (dot(model[0].xyz, _289) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1214 = { mul(float4(position, 1.0f), model).xyz, (((_289 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _293, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _293), texcoord0 * _119_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1214;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _126 = _119_fa_stereo.x > 0.5f;\n    bool _136;\n    if (_126)\n    {\n        _136 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _136 = _126;\n    }\n    float4x4 _138;\n    if (_136)\n    {\n        _138 = _119_fa_view_proj_r;\n    }\n    else\n    {\n        _138 = _119_fa_view_proj;\n    }\n    return _138;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _154 = _119_fa_retro.x > 0.0f;\n    bool _161;\n    if (_154)\n    {\n        _161 = p.w > 0.0f;\n    }\n    else\n    {\n        _161 = _154;\n    }\n    if (_161)\n    {\n        float2 _174 = float2(_119_fa_retro.x * _119_fa_retro.y, _119_fa_retro.x) * 0.5f;\n        float4 _175 = p;\n        float _178 = p.w;\n        float _189 = p.w;\n        float2 _190 = (floor(((_175.xy / _178.xx) * _174) + 0.5f.xx) / _174) * _189;\n        p.x = _190.x;\n        p.y = _190.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _202;\n    if (_119_fa_retro.z > 0.5f)\n    {\n        _202 = uv * p.w;\n    }\n    else\n    {\n        _202 = uv;\n    }\n    return _202;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_424_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _654 = int(_424_fa_skin_layout.x);\n    if (_654 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _671 = asfloat(weights[i]);\n            int _683 = base + ((int(joints[i]) + ((_671 < 0.0f) ? 256 : 0)) * 3);\n            float _686 = abs(_671);\n            int param = _683;\n            r0 += (fa_prev_pal_texel(param) * _686);\n            int param_1 = _683 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _686);\n            int param_2 = _683 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _686);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _654)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _737 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_737 == 0.0f)\n            {\n                break;\n            }\n            int _748 = base + (param_6 * 3);\n            total += _737;\n            int param_7 = _748;\n            r0 += (fa_prev_pal_texel(param_7) * _737);\n            int param_8 = _748 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _737);\n            int param_9 = _748 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _737);\n        }\n        if ((_654 < 8) && (total > 0.0f))\n        {\n            float4 _786 = total.xxxx;\n            r0 /= _786;\n            r1 /= _786;\n            r2 /= _786;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1113 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(_1113, fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _908;\n    if (has_prev)\n    {\n        _908 = _904_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _908 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _923 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1215 = _923.world_pos;\n    float2 _1218 = _923.uv;\n    VertexData param_6 = _923;\n    vertex(param_6);\n    _1215 = param_6.world_pos;\n    _1218 = param_6.uv;\n    float4 _937 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _955 = mul(_937, fa_view_proj_eye());\n    float4 clip = _955;\n    float4 param_7 = _955;\n    float4 _961 = fa_retro_snap(param_7);\n    clip = _961;\n    float2 param_8 = _1218;\n    float4 param_9 = _961;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_1215, 1.0f), _119_fa_light_vp).z;\n    fa_pre_r0 = float3(_119_fa_light_vp[0].x, _119_fa_light_vp[1].x, _119_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_119_fa_light_vp[0].y, _119_fa_light_vp[1].y, _119_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_119_fa_light_vp[0].z, _119_fa_light_vp[1].z, _119_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_908)\n    {\n        fa_vtime.x = _904_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_937, _904_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _904_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _1173 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_1173, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    stage_output.fa_inst_v0 = fa_inst_v0;\n    stage_output.fa_inst_v1 = fa_inst_v1;\n    return stage_output;\n}\n",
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
          },
          {
            "slot": 14,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 14
          },
          {
            "slot": 15,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 15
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
            "inst_name": "_396",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_876",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_157",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_242",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _150_fa_view_proj : packoffset(c0);\n    row_major float4x4 _150_fa_light_vp : packoffset(c4);\n    float4 _150_fa_uv_scale : packoffset(c8);\n    float4 _150_fa_time : packoffset(c9);\n    float4 _150_fa_lm_so : packoffset(c10);\n    float4 _150_fa_retro : packoffset(c11);\n    float4 _150_fa_weather : packoffset(c12);\n    float4 _150_fa_weather2 : packoffset(c13);\n    float4 _150_fa_wind_a : packoffset(c14);\n    float4 _150_fa_wind_b : packoffset(c15);\n    row_major float4x4 _150_fa_view_proj_r : packoffset(c16);\n    float4 _150_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _455_fa_skin_info : packoffset(c0);\n    float4 _455_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1323_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1323_fa_vel_prev_vp : packoffset(c4);\n    float4 _1323_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_inst_d0 : TEXCOORD11;\n    float4 fa_inst_d1 : TEXCOORD12;\n    float4 fa_prev_r0 : TEXCOORD13;\n    float4 fa_prev_r1 : TEXCOORD14;\n    float4 fa_prev_r2 : TEXCOORD15;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float fa_pre_depth : TEXCOORD7;\n    float3 fa_pre_r0 : TEXCOORD8;\n    float3 fa_pre_r1 : TEXCOORD9;\n    float3 fa_pre_r2 : TEXCOORD10;\n    float3 fa_vel_cur : TEXCOORD11;\n    float3 fa_vel_prev : TEXCOORD12;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\nstatic float raise;\nstatic float4 tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _255 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_255 >> 16) & 255), float((_255 >> 8) & 255), float(_255 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nint fa_morph_header()\n{\n    int _896 = int(_455_fa_skin_info.y);\n    return (_896 == (-2)) ? fa_anim_header : _896;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _906 = fa_morph_header();\n    if (_906 < 0)\n    {\n        return;\n    }\n    int param = _906;\n    float4 _915 = fa_pal_texel(param);\n    int _921 = min(int(_915.x), 64);\n    int _925 = int(_915.y);\n    int _930 = max(int(_915.z), 1);\n    int _934 = int(_915.w);\n    int _937 = _934 & 1;\n    int _938 = 1 + _937;\n    int _942 = _938 + ((_934 >> 1) & 1);\n    if (gl_VertexIndex >= _925)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _981;\n    for (int i = 0; i < _921; i++)\n    {\n        int param_1 = (_906 + 1) + (i >> 1);\n        float4 _976 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _981 = _976.xy;\n        }\n        else\n        {\n            _981 = _976.zw;\n        }\n        int _999 = ((int(_981.x) * _925) + gl_VertexIndex) * _942;\n        int param_2 = _999;\n        int param_3 = _930;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _981.y);\n        if (shading)\n        {\n            if (_937 != 0)\n            {\n                int param_4 = _999 + 1;\n                int param_5 = _930;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _981.y);\n            }\n            if ((_934 & 2) != 0)\n            {\n                int param_6 = _999 + _938;\n                int param_7 = _930;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _981.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1058 = tangent;\n    float3 _1060 = _1058.xyz + dt;\n    tangent.x = _1060.x;\n    tangent.y = _1060.y;\n    tangent.z = _1060.z;\n    bool _1074;\n    if (shading)\n    {\n        _1074 = int(_455_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1074 = shading;\n    }\n    if (_1074)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_934 & 2) != 0)\n        {\n            float4 _1090 = tangent;\n            float4 _1092 = tangent;\n            float4 _1097 = tangent;\n            float3 _1099 = _1097.xyz * rsqrt(max(dot(_1090.xyz, _1092.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _1099.x;\n            tangent.y = _1099.y;\n            tangent.z = _1099.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _421 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _421) & 65535u);\n    return float((weights[i >> 1] >> _421) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_455_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _467 = int(_455_fa_skin_layout.x);\n    if (_467 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _484 = asfloat(weights[i]);\n            int _497 = base + ((int(joints[i]) + ((_484 < 0.0f) ? 256 : 0)) * 3);\n            float _500 = abs(_484);\n            int param = _497;\n            r0 += (fa_pal_texel(param) * _500);\n            int param_1 = _497 + 1;\n            r1 += (fa_pal_texel(param_1) * _500);\n            int param_2 = _497 + 2;\n            r2 += (fa_pal_texel(param_2) * _500);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _467)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _551 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_551 == 0.0f)\n            {\n                break;\n            }\n            int _562 = base + (param_6 * 3);\n            total += _551;\n            int param_7 = _562;\n            r0 += (fa_pal_texel(param_7) * _551);\n            int param_8 = _562 + 1;\n            r1 += (fa_pal_texel(param_8) * _551);\n            int param_9 = _562 + 2;\n            r2 += (fa_pal_texel(param_9) * _551);\n        }\n        if ((_467 < 8) && (total > 0.0f))\n        {\n            float4 _600 = total.xxxx;\n            r0 /= _600;\n            r1 /= _600;\n            r2 /= _600;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _150_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _320 = cross(model[1].xyz, model[2].xyz);\n    float _324 = (dot(model[0].xyz, _320) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1650 = { mul(float4(position, 1.0f), model).xyz, (((_320 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _324, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _324), texcoord0 * _150_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1650;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _157 = _150_fa_stereo.x > 0.5f;\n    bool _167;\n    if (_157)\n    {\n        _167 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _167 = _157;\n    }\n    float4x4 _169;\n    if (_167)\n    {\n        _169 = _150_fa_view_proj_r;\n    }\n    else\n    {\n        _169 = _150_fa_view_proj;\n    }\n    return _169;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _185 = _150_fa_retro.x > 0.0f;\n    bool _192;\n    if (_185)\n    {\n        _192 = p.w > 0.0f;\n    }\n    else\n    {\n        _192 = _185;\n    }\n    if (_192)\n    {\n        float2 _205 = float2(_150_fa_retro.x * _150_fa_retro.y, _150_fa_retro.x) * 0.5f;\n        float4 _206 = p;\n        float _209 = p.w;\n        float _220 = p.w;\n        float2 _221 = (floor(((_206.xy / _209.xx) * _205) + 0.5f.xx) / _205) * _220;\n        p.x = _221.x;\n        p.y = _221.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _233;\n    if (_150_fa_retro.z > 0.5f)\n    {\n        _233 = uv * p.w;\n    }\n    else\n    {\n        _233 = uv;\n    }\n    return _233;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_455_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _685 = int(_455_fa_skin_layout.x);\n    if (_685 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _702 = asfloat(weights[i]);\n            int _714 = base + ((int(joints[i]) + ((_702 < 0.0f) ? 256 : 0)) * 3);\n            float _717 = abs(_702);\n            int param = _714;\n            r0 += (fa_prev_pal_texel(param) * _717);\n            int param_1 = _714 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _717);\n            int param_2 = _714 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _717);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _685)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _768 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_768 == 0.0f)\n            {\n                break;\n            }\n            int _779 = base + (param_6 * 3);\n            total += _768;\n            int param_7 = _779;\n            r0 += (fa_prev_pal_texel(param_7) * _768);\n            int param_8 = _779 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _768);\n            int param_9 = _779 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _768);\n        }\n        if ((_685 < 8) && (total > 0.0f))\n        {\n            float4 _817 = total.xxxx;\n            r0 /= _817;\n            r1 /= _817;\n            r2 /= _817;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _1126 = fa_pal_texel(param);\n    int _1131 = min(int(_1126.x), 64);\n    int _1135 = int(_1126.y);\n    int _1140 = max(int(_1126.z), 1);\n    int _1144 = int(_1126.w);\n    int _1152 = (1 + (_1144 & 1)) + ((_1144 >> 1) & 1);\n    if (gl_VertexIndex >= _1135)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _1183;\n    for (int i = 0; i < _1131; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1178 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1183 = _1178.xy;\n        }\n        else\n        {\n            _1183 = _1178.zw;\n        }\n        int param_2 = ((int(_1183.x) * _1135) + gl_VertexIndex) * _1152;\n        int param_3 = _1140;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1183.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _1219 = int(_455_fa_skin_info.z);\n    int hp = _1219;\n    if (_1219 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1531 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1531, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1327;\n    if (has_prev)\n    {\n        _1327 = _1323_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1327 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1342 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1651 = _1342.world_pos;\n    float2 _1654 = _1342.uv;\n    VertexData param_6 = _1342;\n    vertex(param_6);\n    _1651 = param_6.world_pos;\n    _1654 = param_6.uv;\n    float4 _1356 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _1374 = mul(_1356, fa_view_proj_eye());\n    float4 clip = _1374;\n    float4 param_7 = _1374;\n    float4 _1380 = fa_retro_snap(param_7);\n    clip = _1380;\n    float2 param_8 = _1654;\n    float4 param_9 = _1380;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_1651, 1.0f), _150_fa_light_vp).z;\n    fa_pre_r0 = float3(_150_fa_light_vp[0].x, _150_fa_light_vp[1].x, _150_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_150_fa_light_vp[0].y, _150_fa_light_vp[1].y, _150_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_150_fa_light_vp[0].z, _150_fa_light_vp[1].z, _150_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1327)\n    {\n        fa_vtime.x = _1323_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_1356, _1323_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _1323_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1613 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1613, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    stage_output.fa_inst_v0 = fa_inst_v0;\n    stage_output.fa_inst_v1 = fa_inst_v1;\n    return stage_output;\n}\n",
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
          },
          {
            "slot": 14,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 14
          },
          {
            "slot": 15,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 15
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_147",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_427",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1296",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_157",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_242",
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
    },
    "shadow": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _184_fa_view_proj : packoffset(c0);\n    row_major float4x4 _184_fa_light_vp : packoffset(c4);\n    float4 _184_fa_uv_scale : packoffset(c8);\n    float4 _184_fa_time : packoffset(c9);\n    float4 _184_fa_lm_so : packoffset(c10);\n    float4 _184_fa_retro : packoffset(c11);\n    float4 _184_fa_weather : packoffset(c12);\n    float4 _184_fa_weather2 : packoffset(c13);\n    float4 _184_fa_wind_a : packoffset(c14);\n    float4 _184_fa_wind_b : packoffset(c15);\n    row_major float4x4 _184_fa_view_proj_r : packoffset(c16);\n    float4 _184_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    float4 fa_inst_d0 : TEXCOORD9;\n    float4 fa_inst_d1 : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float raise;\nstatic float4 tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _62 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_62 >> 16) & 255), float((_62 >> 8) & 255), float(_62 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _126 = cross(model[1].xyz, model[2].xyz);\n    float _131 = (dot(model[0].xyz, _126) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _356 = { mul(float4(position, 1.0f), model).xyz, (((_126 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _131, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _131), texcoord0 * _184_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _356;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mul(float4(param_6.world_pos, 1.0f), _184_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "inst_name": "_184",
            "hlsl_register_b_n": 0
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _214_fa_view_proj : packoffset(c0);\n    row_major float4x4 _214_fa_light_vp : packoffset(c4);\n    float4 _214_fa_uv_scale : packoffset(c8);\n    float4 _214_fa_time : packoffset(c9);\n    float4 _214_fa_lm_so : packoffset(c10);\n    float4 _214_fa_retro : packoffset(c11);\n    float4 _214_fa_weather : packoffset(c12);\n    float4 _214_fa_weather2 : packoffset(c13);\n    float4 _214_fa_wind_a : packoffset(c14);\n    float4 _214_fa_wind_b : packoffset(c15);\n    row_major float4x4 _214_fa_view_proj_r : packoffset(c16);\n    float4 _214_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _279_fa_skin_info : packoffset(c0);\n    float4 _279_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    float4 fa_inst_d0 : TEXCOORD9;\n    float4 fa_inst_d1 : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\nstatic float raise;\nstatic float4 tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _92 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_92 >> 16) & 255), float((_92 >> 8) & 255), float(_92 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n}\n\nint fa_morph_header()\n{\n    int _283 = int(_279_fa_skin_info.y);\n    return (_283 == (-2)) ? fa_anim_header : _283;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _293 = fa_morph_header();\n    if (_293 < 0)\n    {\n        return;\n    }\n    int param = _293;\n    float4 _302 = fa_pal_texel(param);\n    int _308 = min(int(_302.x), 64);\n    int _312 = int(_302.y);\n    int _317 = max(int(_302.z), 1);\n    int _321 = int(_302.w);\n    int _324 = _321 & 1;\n    int _325 = 1 + _324;\n    int _329 = _325 + ((_321 >> 1) & 1);\n    if (gl_VertexIndex >= _312)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _369;\n    for (int i = 0; i < _308; i++)\n    {\n        int param_1 = (_293 + 1) + (i >> 1);\n        float4 _364 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _369 = _364.xy;\n        }\n        else\n        {\n            _369 = _364.zw;\n        }\n        int _387 = ((int(_369.x) * _312) + gl_VertexIndex) * _329;\n        int param_2 = _387;\n        int param_3 = _317;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _369.y);\n        if (shading)\n        {\n            if (_324 != 0)\n            {\n                int param_4 = _387 + 1;\n                int param_5 = _317;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _369.y);\n            }\n            if ((_321 & 2) != 0)\n            {\n                int param_6 = _387 + _325;\n                int param_7 = _317;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _369.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _446 = tangent;\n    float3 _448 = _446.xyz + dt;\n    tangent.x = _448.x;\n    tangent.y = _448.y;\n    tangent.z = _448.z;\n    bool _462;\n    if (shading)\n    {\n        _462 = int(_279_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _462 = shading;\n    }\n    if (_462)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_321 & 2) != 0)\n        {\n            float4 _478 = tangent;\n            float4 _480 = tangent;\n            float4 _485 = tangent;\n            float3 _487 = _485.xyz * rsqrt(max(dot(_478.xyz, _480.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _487.x;\n            tangent.y = _487.y;\n            tangent.z = _487.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _156 = cross(model[1].xyz, model[2].xyz);\n    float _161 = (dot(model[0].xyz, _156) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _672 = { mul(float4(position, 1.0f), model).xyz, (((_156 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _161, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _161), texcoord0 * _214_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _672;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param = p;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _214_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "inst_name": "_214",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_279",
            "hlsl_register_b_n": 3
          }
        ],
        "views": [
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _203_fa_view_proj : packoffset(c0);\n    row_major float4x4 _203_fa_light_vp : packoffset(c4);\n    float4 _203_fa_uv_scale : packoffset(c8);\n    float4 _203_fa_time : packoffset(c9);\n    float4 _203_fa_lm_so : packoffset(c10);\n    float4 _203_fa_retro : packoffset(c11);\n    float4 _203_fa_weather : packoffset(c12);\n    float4 _203_fa_weather2 : packoffset(c13);\n    float4 _203_fa_wind_a : packoffset(c14);\n    float4 _203_fa_wind_b : packoffset(c15);\n    row_major float4x4 _203_fa_view_proj_r : packoffset(c16);\n    float4 _203_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _290_fa_skin_info : packoffset(c0);\n    float4 _290_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    float4 fa_inst_d0 : TEXCOORD11;\n    float4 fa_inst_d1 : TEXCOORD12;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float raise;\nstatic float4 tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _256 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _256) & 65535u);\n    return float((weights[i >> 1] >> _256) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_290_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _304 = int(_290_fa_skin_layout.x);\n    if (_304 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _321 = asfloat(weights[i]);\n            int _334 = base + ((int(joints[i]) + ((_321 < 0.0f) ? 256 : 0)) * 3);\n            float _337 = abs(_321);\n            int param = _334;\n            r0 += (fa_pal_texel(param) * _337);\n            int param_1 = _334 + 1;\n            r1 += (fa_pal_texel(param_1) * _337);\n            int param_2 = _334 + 2;\n            r2 += (fa_pal_texel(param_2) * _337);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _304)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _388 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_388 == 0.0f)\n            {\n                break;\n            }\n            int _399 = base + (param_6 * 3);\n            total += _388;\n            int param_7 = _399;\n            r0 += (fa_pal_texel(param_7) * _388);\n            int param_8 = _399 + 1;\n            r1 += (fa_pal_texel(param_8) * _388);\n            int param_9 = _399 + 2;\n            r2 += (fa_pal_texel(param_9) * _388);\n        }\n        if ((_304 < 8) && (total > 0.0f))\n        {\n            float4 _437 = total.xxxx;\n            r0 /= _437;\n            r1 /= _437;\n            r2 /= _437;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _82 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_82 >> 16) & 255), float((_82 >> 8) & 255), float(_82 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _145 = cross(model[1].xyz, model[2].xyz);\n    float _150 = (dot(model[0].xyz, _145) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _657 = { mul(float4(position, 1.0f), model).xyz, (((_145 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _150, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _150), texcoord0 * _203_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _657;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _573 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    float4x4 param_3 = mul(_573, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _203_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_203",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_290",
            "hlsl_register_b_n": 3
          }
        ],
        "views": [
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _229_fa_view_proj : packoffset(c0);\n    row_major float4x4 _229_fa_light_vp : packoffset(c4);\n    float4 _229_fa_uv_scale : packoffset(c8);\n    float4 _229_fa_time : packoffset(c9);\n    float4 _229_fa_lm_so : packoffset(c10);\n    float4 _229_fa_retro : packoffset(c11);\n    float4 _229_fa_weather : packoffset(c12);\n    float4 _229_fa_weather2 : packoffset(c13);\n    float4 _229_fa_wind_a : packoffset(c14);\n    float4 _229_fa_wind_b : packoffset(c15);\n    row_major float4x4 _229_fa_view_proj_r : packoffset(c16);\n    float4 _229_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _316_fa_skin_info : packoffset(c0);\n    float4 _316_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    float4 fa_inst_d0 : TEXCOORD11;\n    float4 fa_inst_d1 : TEXCOORD12;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\nstatic float raise;\nstatic float4 tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _282 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _282) & 65535u);\n    return float((weights[i >> 1] >> _282) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_316_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _330 = int(_316_fa_skin_layout.x);\n    if (_330 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _347 = asfloat(weights[i]);\n            int _360 = base + ((int(joints[i]) + ((_347 < 0.0f) ? 256 : 0)) * 3);\n            float _363 = abs(_347);\n            int param = _360;\n            r0 += (fa_pal_texel(param) * _363);\n            int param_1 = _360 + 1;\n            r1 += (fa_pal_texel(param_1) * _363);\n            int param_2 = _360 + 2;\n            r2 += (fa_pal_texel(param_2) * _363);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _330)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _414 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_414 == 0.0f)\n            {\n                break;\n            }\n            int _425 = base + (param_6 * 3);\n            total += _414;\n            int param_7 = _425;\n            r0 += (fa_pal_texel(param_7) * _414);\n            int param_8 = _425 + 1;\n            r1 += (fa_pal_texel(param_8) * _414);\n            int param_9 = _425 + 2;\n            r2 += (fa_pal_texel(param_9) * _414);\n        }\n        if ((_330 < 8) && (total > 0.0f))\n        {\n            float4 _463 = total.xxxx;\n            r0 /= _463;\n            r1 /= _463;\n            r2 /= _463;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _108 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_108 >> 16) & 255), float((_108 >> 8) & 255), float(_108 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n}\n\nint fa_morph_header()\n{\n    int _542 = int(_316_fa_skin_info.y);\n    return (_542 == (-2)) ? fa_anim_header : _542;\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _552 = fa_morph_header();\n    if (_552 < 0)\n    {\n        return;\n    }\n    int param = _552;\n    float4 _561 = fa_pal_texel(param);\n    int _567 = min(int(_561.x), 64);\n    int _571 = int(_561.y);\n    int _576 = max(int(_561.z), 1);\n    int _580 = int(_561.w);\n    int _583 = _580 & 1;\n    int _584 = 1 + _583;\n    int _588 = _584 + ((_580 >> 1) & 1);\n    if (gl_VertexIndex >= _571)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _628;\n    for (int i = 0; i < _567; i++)\n    {\n        int param_1 = (_552 + 1) + (i >> 1);\n        float4 _623 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _628 = _623.xy;\n        }\n        else\n        {\n            _628 = _623.zw;\n        }\n        int _646 = ((int(_628.x) * _571) + gl_VertexIndex) * _588;\n        int param_2 = _646;\n        int param_3 = _576;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _628.y);\n        if (shading)\n        {\n            if (_583 != 0)\n            {\n                int param_4 = _646 + 1;\n                int param_5 = _576;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _628.y);\n            }\n            if ((_580 & 2) != 0)\n            {\n                int param_6 = _646 + _584;\n                int param_7 = _576;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _628.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _705 = tangent;\n    float3 _707 = _705.xyz + dt;\n    tangent.x = _707.x;\n    tangent.y = _707.y;\n    tangent.z = _707.z;\n    bool _721;\n    if (shading)\n    {\n        _721 = int(_316_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _721 = shading;\n    }\n    if (_721)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_580 & 2) != 0)\n        {\n            float4 _737 = tangent;\n            float4 _739 = tangent;\n            float4 _744 = tangent;\n            float3 _746 = _744.xyz * rsqrt(max(dot(_737.xyz, _739.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _746.x;\n            tangent.y = _746.y;\n            tangent.z = _746.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _171 = cross(model[1].xyz, model[2].xyz);\n    float _176 = (dot(model[0].xyz, _171) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _940 = { mul(float4(position, 1.0f), model).xyz, (((_171 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _176, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _176), texcoord0 * _229_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _940;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _840 = fa_skin_matrix(param, param_1, param_2);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param_3 = p;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    float4x4 param_6 = mul(_840, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mul(float4(param_12.world_pos, 1.0f), _229_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_229",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_316",
            "hlsl_register_b_n": 3
          }
        ],
        "views": [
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
