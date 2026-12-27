{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "7f3b0b3d6bb5d58a4b783631f6bade96f0a022212560f4018ca1fa498a1894aa",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _7023[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _929_fa_camera_pos : packoffset(c0);\n    float4 _929_fa_ambient : packoffset(c1);\n    float4 _929_fa_base_color : packoffset(c2);\n    float4 _929_fa_emissive : packoffset(c3);\n    float4 _929_fa_model_emissive : packoffset(c4);\n    float4 _929_fa_pbr : packoffset(c5);\n    float4 _929_fa_maps : packoffset(c6);\n    float4 _929_fa_fog : packoffset(c7);\n    float4 _929_fa_fog_b : packoffset(c8);\n    float4 _929_fa_fog_c : packoffset(c9);\n    float4 _929_fa_counts : packoffset(c10);\n    float4 _929_fa_env_sky : packoffset(c11);\n    float4 _929_fa_env_horizon : packoffset(c12);\n    float4 _929_fa_time : packoffset(c13);\n    float4 _929_fa_cl_vpx : packoffset(c14);\n    float4 _929_fa_cl_vpy : packoffset(c15);\n    float4 _929_fa_cl_vpw : packoffset(c16);\n    float4 _929_fa_cl_fwd : packoffset(c17);\n    float4 _929_fa_cl_grid : packoffset(c18);\n    float4 _929_fa_cl_info : packoffset(c19);\n    float4 _929_fa_layers_a : packoffset(c20);\n    float4 _929_fa_layers_b : packoffset(c21);\n    float4 _929_fa_layers_c : packoffset(c22);\n    float4 _929_fa_layers_d : packoffset(c23);\n    float4 _929_fa_ct_a : packoffset(c24);\n    float4 _929_fa_ct_b : packoffset(c25);\n    float4 _929_fa_ct_vpx : packoffset(c26);\n    float4 _929_fa_ct_vpy : packoffset(c27);\n    float4 _929_fa_ct_vpw : packoffset(c28);\n    float4 _929_fa_ct_fwd : packoffset(c29);\n    float4 _929_fa_tr_a : packoffset(c30);\n    float4 _929_fa_tr_b : packoffset(c31);\n    float4 _929_fa_probe_sh[9] : packoffset(c32);\n    float4 _929_fa_atlas : packoffset(c41);\n    float4 _929_fa_rpa_tile : packoffset(c42);\n    float4 _929_fa_rpa_pos : packoffset(c43);\n    float4 _929_fa_rpa_bx : packoffset(c44);\n    float4 _929_fa_rpa_by : packoffset(c45);\n    float4 _929_fa_rpa_bz : packoffset(c46);\n    float4 _929_fa_rpb_tile : packoffset(c47);\n    float4 _929_fa_rpb_pos : packoffset(c48);\n    float4 _929_fa_rpb_bx : packoffset(c49);\n    float4 _929_fa_rpb_by : packoffset(c50);\n    float4 _929_fa_rpb_bz : packoffset(c51);\n    float4 _929_fa_gi : packoffset(c52);\n    float4 _929_fa_gi_px : packoffset(c53);\n    float4 _929_fa_pv : packoffset(c54);\n    float4 _929_fa_retro : packoffset(c55);\n    float4 _929_fa_retro_b : packoffset(c56);\n    float4 _929_fa_layers_e : packoffset(c57);\n    float4 _929_fa_layers_f : packoffset(c58);\n    float4 _929_fa_leaf_a : packoffset(c59);\n    float4 _929_fa_leaf_b : packoffset(c60);\n    float4 _929_fa_weather : packoffset(c61);\n    float4 _929_fa_weather2 : packoffset(c62);\n    float4 _929_fa_weather3 : packoffset(c63);\n    float4 _929_fa_weather4 : packoffset(c64);\n    float4 _929_fa_camera_pos_r : packoffset(c65);\n    float4 _929_fa_stereo_px : packoffset(c66);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2625_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2625_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2625_fa_shadow_info[4] : packoffset(c20);\n    float4 _2625_fa_shadow_split : packoffset(c24);\n    float4 _2625_fa_shadow_cfg : packoffset(c25);\n    float4 _2625_fa_shadow_bias : packoffset(c26);\n    float4 _2625_fa_shadow_eye : packoffset(c27);\n    float4 _2625_fa_shadow_fwd : packoffset(c28);\n    float4 _2625_fa_shadow_lcfg : packoffset(c29);\n    float4 _2625_fa_vsm_win[12] : packoffset(c30);\n    float4 _2625_fa_vsm_ax : packoffset(c42);\n    float4 _2625_fa_vsm_ay : packoffset(c43);\n    float4 _2625_fa_vsm_az : packoffset(c44);\n    float4 _2625_fa_vsm_sel : packoffset(c45);\n    float4 _2625_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _10254_boost : packoffset(c0);\n    float _10254_fa_pad0 : packoffset(c0.y);\n    float _10254_fa_pad1 : packoffset(c0.z);\n    float _10254_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float3 fa_lm : TEXCOORD7;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\nstatic float raise;\nstatic float4 tint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _10322;\n    if (_929_fa_retro_b.z > 0.5f)\n    {\n        _10322 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10322 = uv;\n    }\n    return _10322;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1887 = _929_fa_cl_info.x < 0.0f;\n    bool _1894;\n    if (!_1887)\n    {\n        _1894 = _929_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1894 = _1887;\n    }\n    bool _1902;\n    if (!_1894)\n    {\n        _1902 = _929_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1902 = _1894;\n    }\n    bool _1909;\n    if (!_1902)\n    {\n        _1909 = _929_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1909 = _1902;\n    }\n    bool _1916;\n    if (!_1909)\n    {\n        _1916 = _929_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1916 = _1909;\n    }\n    if (_1916)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1926 = float4(world_pos, 1.0f);\n    float _1932 = dot(_929_fa_cl_vpw, _1926);\n    if (!(_1932 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1954 = float2(dot(_929_fa_cl_vpx, _1926), dot(_929_fa_cl_vpy, _1926)) / _1932.xx;\n    int _1958 = int(_929_fa_cl_grid.x);\n    int _1962 = int(_929_fa_cl_grid.y);\n    int param = (int(_929_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_929_fa_cl_fwd.xyz, world_pos) + _929_fa_cl_fwd.w, _929_fa_cl_grid.w) / _929_fa_cl_grid.w) * _929_fa_cl_grid.z)), 0, int(_929_fa_cl_info.y) - 1) * _1962) + clamp(int(floor(((_1954.y * 0.5f) + 0.5f) * _929_fa_cl_grid.y)), 0, _1962 - 1)) * _1958)) + clamp(int(floor(((_1954.x * 0.5f) + 0.5f) * _929_fa_cl_grid.x)), 0, _1958 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _2038 = fa_cluster_texel(param);\n    return int2(int(_2038.x), int(_2038.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _9005 = dot(_929_fa_ct_fwd.xyz, world_pos) + _929_fa_ct_fwd.w;\n    float _9008 = fwidth(_9005);\n    bool _9011 = _929_fa_ct_b.y > 0.5f;\n    bool _9018;\n    if (!_9011)\n    {\n        _9018 = _929_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _9018 = _9011;\n    }\n    if (_9018)\n    {\n        fa_rt_slope = min(1.5f * _9008, 0.100000001490116119384765625f * _9005);\n    }\n    fa_cl_ndir = int(_929_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _9033 = fa_cluster_lookup(param);\n    fa_cl_slot = _9033.x;\n    fa_cl_local = _9033.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _10306 = fa_linear_to_srgb(param);\n        c = _10306;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _10314 = fa_srgb_to_linear(param_1);\n            c = _10314;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _738;\n    if (i.front_facing)\n    {\n        _738 = i.world_normal;\n    }\n    else\n    {\n        _738 = -i.world_normal;\n    }\n    float3 _762 = normalize(i.world_tangent.xyz - (_738 * dot(_738, i.world_tangent.xyz)));\n    float3 _789 = normalize(((_762 * m.x) + ((cross(_738, _762) * i.world_tangent.w) * m.y)) + (_738 * m.z));\n    float3 _792;\n    if (i.front_facing)\n    {\n        _792 = _789;\n    }\n    else\n    {\n        _792 = -_789;\n    }\n    return _792;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _929_fa_env_horizon.w);\n    float param = _929_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _10468 = fa_tex_fix(param_2, param_3);\n    float4 _15359 = base_t;\n    _15359.x = _10468.x;\n    _15359.y = _10468.y;\n    _15359.z = _10468.z;\n    base_t = _15359;\n    float4 _10482 = (_15359 * _929_fa_base_color) * i.vertex_color;\n    float3 _15019 = i.world_normal;\n    float2 _15042 = 0.0f.xx;\n    if (_929_fa_maps.z > 0.5f)\n    {\n        float param_4 = _929_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _929_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _10517 = fa_tex_fix(param_6, param_7);\n        float3 m = (_10517 * 2.0f) - 1.0f.xxx;\n        bool _10524 = _929_fa_layers_f.w > 0.5f;\n        bool _10531;\n        if (_10524)\n        {\n            _10531 = _929_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _10531 = _10524;\n        }\n        if (_10531)\n        {\n            _15042 = m.xy;\n        }\n        else\n        {\n            float3 _10540 = m;\n            float2 _10542 = _10540.xy * _929_fa_maps.x;\n            float3 _15367 = _10540;\n            _15367.x = _10542.x;\n            _15367.y = _10542.y;\n            m = _15367;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _15367;\n            _15019 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _929_fa_env_horizon.w);\n    float param_10 = _929_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _10572 = fa_tex_fix(param_12, param_13);\n    float4 _15370 = mrt;\n    _15370.x = _10572.x;\n    _15370.y = _10572.y;\n    _15370.z = _10572.z;\n    mrt = _15370;\n    float4 _10602 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _929_fa_env_horizon.w);\n    float param_14 = _929_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _10602.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _10613 = fa_tex_fix(param_16, param_17);\n    float param_18 = _929_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _929_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _10645 = fa_tex_fix(param_20, param_21);\n    float _15024 = _929_fa_layers_a.x;\n    float _15025 = _929_fa_layers_a.y;\n    float _15028 = _929_fa_layers_a.z;\n    float _15027 = _929_fa_layers_b.w;\n    float _15030 = _929_fa_layers_c.x;\n    if (_929_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_929_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _15024 *= _10613.y;\n            _15025 *= _10613.z;\n            _15027 *= _10602.w;\n        }\n        if (_929_fa_layers_c.z > 1.5f)\n        {\n            _15028 *= mrt.x;\n            _15030 *= mrt.w;\n        }\n    }\n    Surface _15069 = { _10482.xyz, _10482.w, _15019, clamp(_929_fa_pbr.x * _10572.z, 0.0f, 1.0f), clamp(_929_fa_pbr.y * _10572.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_929_fa_maps.y * (_10613.x - 1.0f)), _929_fa_emissive.xyz + (_929_fa_model_emissive.xyz * _10645), _15024, _15025, _929_fa_layers_b.xyz, _15027, _15028, _929_fa_layers_a.w, _15030, _929_fa_layers_c.y, _929_fa_layers_d.xyz, _929_fa_tr_a.x, _929_fa_tr_a.y, _929_fa_tr_b.xyz, _929_fa_tr_a.z, _929_fa_layers_e.x, _929_fa_layers_e.y, _929_fa_layers_e.z, _929_fa_layers_f.xyz, _929_fa_layers_e.w, _15042 };\n    return _15069;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * _10254_boost);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2118 = rect.zw - rect.xy;\n    float2 _2122 = _2118 * atlas;\n    float2 _2126 = ddx * _2122;\n    float2 _2130 = ddy * _2122;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2118), clamp(0.5f * log2(max(max(dot(_2126, _2126), dot(_2130, _2130)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2163 = _929_fa_counts.y < 0.5f;\n    bool _2170;\n    if (!_2163)\n    {\n        _2170 = _929_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2170 = _2163;\n    }\n    if (_2170)\n    {\n        return;\n    }\n    float3 _2176 = ddx(world_pos);\n    float3 _2179 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2183 = fa_cluster_texel(param);\n    int _2187 = int(_2183.w);\n    if (_2187 < 1)\n    {\n        return;\n    }\n    int _2197 = int(_929_fa_counts.y + 0.5f);\n    int param_1 = _2197;\n    float4 _2201 = fa_light_texel(param_1);\n    float2 _2204 = _2201.yz;\n    int _2208 = int(_2201.w);\n    int param_2 = _2197 + 1;\n    float4 _2213 = fa_light_texel(param_2);\n    float _2214 = _2213.x;\n    int _2220 = int(_929_fa_counts.w + 0.5f) - 1;\n    int _2224 = int(_2183.z);\n    float3 _2489;\n    for (int k = 0; k < _2187; k++)\n    {\n        int _2237 = _2224 + k;\n        int param_3 = _2208 + (_2237 >> 2);\n        int _2254 = (_2197 + 2) + (int(fa_light_texel(param_3)[_2237 & 3]) * 7);\n        int param_4 = _2254 + 6;\n        float4 _2259 = fa_light_texel(param_4);\n        if (((int(_2259.w + 0.5f) >> _2220) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2254;\n        float4 _2274 = fa_light_texel(param_5);\n        int param_6 = _2254 + 1;\n        float4 _2279 = fa_light_texel(param_6);\n        int param_7 = _2254 + 2;\n        float4 _2284 = fa_light_texel(param_7);\n        float3 _2287 = _2274.xyz;\n        float _2292 = dot(_2287, world_pos) + _2274.w;\n        float3 _2294 = _2279.xyz;\n        float _2299 = dot(_2294, world_pos) + _2279.w;\n        float3 _2301 = _2284.xyz;\n        float _2306 = dot(_2301, world_pos) + _2284.w;\n        bool _2311 = abs(_2292) > 0.5f;\n        bool _2319;\n        if (!_2311)\n        {\n            _2319 = abs(_2299) > 0.5f;\n        }\n        else\n        {\n            _2319 = _2311;\n        }\n        bool _2327;\n        if (!_2319)\n        {\n            _2327 = abs(_2306) > 0.5f;\n        }\n        else\n        {\n            _2327 = _2319;\n        }\n        if (_2327)\n        {\n            continue;\n        }\n        float _2342 = clamp(dot(geo_normal, normalize(_2301)) * _2259.z, 0.0f, 1.0f);\n        if (_2342 <= 0.0f)\n        {\n            continue;\n        }\n        float _2362 = (clamp((0.5f - abs(_2306)) * 10.0f, 0.0f, 1.0f) * _2342) * _2259.x;\n        float2 _2370 = float2(_2292 + 0.5f, 0.5f - _2299);\n        float2 _2380 = float2(dot(_2287, _2176), dot(_2294, _2176));\n        float2 _2390 = float2(dot(_2287, _2179), dot(_2294, _2179));\n        int param_8 = _2254 + 5;\n        float4 _2395 = fa_light_texel(param_8);\n        int param_9 = _2254 + 3;\n        float4 _2400 = fa_light_texel(param_9);\n        int param_10 = _2254 + 4;\n        float4 _2405 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2395.xyz;\n        bool _2415 = _2400.z > _2400.x;\n        if (_2415)\n        {\n            float4 param_11 = _2400;\n            float2 param_12 = _2370;\n            float2 param_13 = _2204;\n            float2 param_14 = _2380;\n            float2 param_15 = _2390;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2214 > 0.5f) && (_2214 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2441 = fa_dc_to_linear(param_16);\n                float4 _15120 = tx;\n                _15120.x = _2441.x;\n                _15120.y = _2441.y;\n                _15120.z = _2441.z;\n                tx = _15120;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2362 * tex_a) * _2395.w, 0.0f, 1.0f).xxx);\n        if (_2405.z > _2405.x)\n        {\n            float4 param_17 = _2405;\n            float2 param_18 = _2370;\n            float2 param_19 = _2204;\n            float2 param_20 = _2380;\n            float2 param_21 = _2390;\n            float4 _2485 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2214 > 1.5f)\n            {\n                float3 param_22 = _2485.xyz;\n                float3 _2495 = fa_dc_to_srgb(param_22);\n                _2489 = _2495;\n            }\n            else\n            {\n                _2489 = _2485.xyz;\n            }\n            float3 _2504 = (_2489 * 2.0f) - 1.0f.xxx;\n            float2 _2509 = _2504.xy * _2259.y;\n            float3 _2531 = (normalize(_2287) * _2509.x) + (normalize(_2294) * _2509.y);\n            float3 _2534 = normalize(normal);\n            normal = normalize(lerp(_2534, normalize((_2534 * max(_2504.z, 0.0500000007450580596923828125f)) + (_2531 - (_2534 * dot(_2534, _2531)))), clamp(_2362 * (_2415 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _10974 = ix < org.x;\n    bool _10983;\n    if (!_10974)\n    {\n        _10983 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10983 = _10974;\n    }\n    bool _10991;\n    if (!_10983)\n    {\n        _10991 = iz < org.y;\n    }\n    else\n    {\n        _10991 = _10983;\n    }\n    bool _11000;\n    if (!_10991)\n    {\n        _11000 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11000 = _10991;\n    }\n    if (_11000)\n    {\n        return 0.0f;\n    }\n    int _11010 = ((ix & 31) * 32) + (iz & 31);\n    int _11015 = base + (_11010 >> 2);\n    float4 _11026 = fa_light_tex.Load(int3(int2(_11015 & 1023, _11015 >> 10), 0));\n    int _11029 = _11010 & 3;\n    float _11033;\n    if (_11029 == 0)\n    {\n        _11033 = _11026.x;\n    }\n    else\n    {\n        float _11041;\n        if (_11029 == 1)\n        {\n            _11041 = _11026.y;\n        }\n        else\n        {\n            float _11049;\n            if (_11029 == 2)\n            {\n                _11049 = _11026.z;\n            }\n            else\n            {\n                _11049 = _11026.w;\n            }\n            _11041 = _11049;\n        }\n        _11033 = _11041;\n    }\n    return float(y < (_11033 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_929_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _11079 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _11084 = _11079.xz - 0.5f.xx;\n    float2 _11087 = floor(_11084);\n    float2 _11091 = _11084 - _11087;\n    int _11095 = int(_11087.x);\n    int _11099 = int(_11087.y);\n    int _11103 = int(_929_fa_weather3.x);\n    int2 _11111 = int2(int(_929_fa_weather3.y), int(_929_fa_weather3.z));\n    int param = _11095;\n    int param_1 = _11099;\n    float _11119 = _11079.y;\n    float param_2 = _11119;\n    int param_3 = _11103;\n    int2 param_4 = _11111;\n    int _11127 = _11095 + 1;\n    int param_5 = _11127;\n    int param_6 = _11099;\n    float param_7 = _11119;\n    int param_8 = _11103;\n    int2 param_9 = _11111;\n    int _11141 = _11099 + 1;\n    int param_10 = _11095;\n    int param_11 = _11141;\n    float param_12 = _11119;\n    int param_13 = _11103;\n    int2 param_14 = _11111;\n    int param_15 = _11127;\n    int param_16 = _11141;\n    float param_17 = _11119;\n    int param_18 = _11103;\n    int2 param_19 = _11111;\n    float _11171 = _11091.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _11171), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _11171), _11091.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _929_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _10761 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _10771 = _10761 + dot(_10761, _10761.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_10771.x + _10771.y) * _10771.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _10785 = floor(p);\n    float2 _10788 = frac(p);\n    float2 _10796 = (_10788 * _10788) * (3.0f.xx - (_10788 * 2.0f));\n    float2 _10801 = mod(_10785, period.xx);\n    float2 _10808 = mod(_10785 + 1.0f.xx, period.xx);\n    float2 param = _10801;\n    float2 param_1 = float2(_10808.x, _10801.y);\n    float _10820 = _10796.x;\n    float2 param_2 = float2(_10801.x, _10808.y);\n    float2 param_3 = _10808;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _10820), lerp(fa_hash21(param_2), fa_hash21(param_3), _10820), _10796.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _10863 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_10863 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _10871 = xz * 3.0f;\n    float2 _10877 = mod(floor(_10871), 3840.0f.xx);\n    float2 param = _10877 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _10895 = frac(_10871) - 0.5f.xx;\n    float2 param_1 = _10877 + 3.0f.xx;\n    float2 param_2 = _10877 + 29.0f.xx;\n    float2 _10913 = _10895 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _10877 + 17.0f.xx;\n    float _10925 = frac((_929_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _10928 = length(_10913);\n    float _10933 = _10928 - (_10925 * 0.3499999940395355224609375f);\n    return (_10913 / max(_10928, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_10933 * 70.0f) * (((1.0f - _10925) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_10933)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_10895.x), abs(_10895.y))))) * _10863);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _11187 = clamp(_929_fa_weather.x, 0.0f, 1.0f);\n    float wet = _11187;\n    float _11191 = clamp(_929_fa_weather.y, 0.0f, 1.0f);\n    float snow = _11191;\n    float _11195 = clamp(_929_fa_weather.w, 0.0f, 1.0f);\n    float pud = _11195;\n    if (((_11187 <= 0.0f) && (_11191 <= 0.0f)) && (_11195 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _11213 = 1.0f - fa_shelter(param);\n    float _11215 = wet;\n    float _11216 = _11215 * _11213;\n    wet = _11216;\n    float _11218 = snow;\n    float _11219 = _11218 * _11213;\n    snow = _11219;\n    float _11221 = pud;\n    float _11222 = _11221 * _11213;\n    pud = _11222;\n    if (((_11216 <= 0.0f) && (_11219 <= 0.0f)) && (_11222 <= 0.0f))\n    {\n        return;\n    }\n    float3 _11237 = s.normal;\n    float _11241 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_11237).y);\n    float _11244 = s.metallic;\n    float _11246 = 1.0f - clamp(_11244, 0.0f, 1.0f);\n    float _11250 = 1.0f - _11241;\n    float _11251 = wet * _11250;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _11251) * _11246));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _11251);\n    float _11274 = (0.300000011920928955078125f * _11251) * _11246;\n    if (_11274 > s.clearcoat)\n    {\n        s.clearcoat = _11274;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _11287;\n    if (pud > 0.0f)\n    {\n        _11287 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _11287 = 0.0f;\n    }\n    if (_11287 > 0.0f)\n    {\n        float2 _11305 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _11305 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_11305 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _11338 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _11287) * _11250;\n        if (_11338 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _11338.xxx);\n            float _11353 = clamp(_929_fa_weather2.x, 0.0f, 1.0f);\n            if (_11353 > 0.0f)\n            {\n                float2 param_5 = _11305;\n                float param_6 = _11353;\n                float param_7 = fa_footprint;\n                float2 _11365 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_11365.x, 0.0f, _11365.y) * _11338);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _11338));\n            s.metallic *= (1.0f - _11338);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _11338);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _11338);\n            s.clearcoat = max(s.clearcoat, _11338);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_929_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_11241 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _11250;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _11241);\n    s.clearcoat *= _11250;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _12067 = float(3 << rootLevel);\n    float span = _12067;\n    float3 _12073 = floor(rel / _12067.xxx);\n    bool _12076 = any(bool3(_12073.x < 0.0f.xxx.x, _12073.y < 0.0f.xxx.y, _12073.z < 0.0f.xxx.z));\n    bool _12084;\n    if (!_12076)\n    {\n        _12084 = any(bool3(_12073.x >= dims.x, _12073.y >= dims.y, _12073.z >= dims.z));\n    }\n    else\n    {\n        _12084 = _12076;\n    }\n    if (_12084)\n    {\n        return 0;\n    }\n    int _12104 = int((_12073.x + (dims.x * (_12073.y + (dims.y * _12073.z)))) + 0.5f);\n    int param = base + (_12104 / 4);\n    int code = int(fa_light_texel(param)[_12104 & 3]);\n    float3 org = _12073 * span;\n    int _12122 = rootLevel + 2;\n    for (int k = 0; (k < _12122) && (code > 0); k++)\n    {\n        float _12135 = span;\n        float _12136 = _12135 * 0.5f;\n        span = _12136;\n        float3 _12138 = org;\n        float3 _12143 = step(_12138 + _12136.xxx, rel);\n        org = _12138 + (_12143 * _12136);\n        int _12161 = int(((_12143.x + (2.0f * _12143.y)) + (4.0f * _12143.z)) + 0.5f);\n        int param_1 = (base + code) + (_12161 / 4);\n        code = int(fa_light_texel(param_1)[_12161 & 3]);\n    }\n    int _12178;\n    if (code < 0)\n    {\n        _12178 = -code;\n    }\n    else\n    {\n        _12178 = 0;\n    }\n    return _12178;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _6168_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _6168_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _6129 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _6132 = _6129.x;\n    float _6134 = _6129.z;\n    float2 e = float2(_6132, _6134);\n    if (_6129.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_6134)) * ((_6132 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_6132)) * ((_6134 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _12193 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _12201 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _12209 = fa_light_texel(param_2);\n    float _12213 = max(_12193.w, 9.9999997473787516355514526367188e-05f);\n    float3 _12221 = (fa_world_pos - _12193.xyz) / _12213.xxx;\n    int _12228 = region + int(_12209.x + 0.5f);\n    int param_3 = _12228;\n    float3 param_4 = _12221;\n    float3 param_5 = _12201.xyz;\n    int param_6 = int(_12201.w + 0.5f);\n    int _12242 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_12242 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _12256 = _12221 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _12260 = _12228 + _12242;\n    int param_7 = _12260;\n    float4 _12262 = fa_light_texel(param_7);\n    bool _12266 = _12262.x < 0.0f;\n    int _12269;\n    if (_12266)\n    {\n        _12269 = min(int(_12262.y + 0.5f), 8);\n    }\n    else\n    {\n        _12269 = 1;\n    }\n    float _12283 = 0.3257350027561187744140625f * n.y;\n    float _12287 = 0.3257350027561187744140625f * n.z;\n    float _12291 = 0.3257350027561187744140625f * n.x;\n    float _12298 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _12305 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _12314 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _12321 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _12334 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _12344 = 8 + int(_12209.w);\n    int _12356;\n    float _12512;\n    float _12525;\n    float _12539;\n    for (int i = 0; i < _12269; i++)\n    {\n        if (_12266)\n        {\n            int param_8 = (_12260 + 1) + (i / 4);\n            _12356 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _12356 = _12242;\n        }\n        float4 brick = _12262;\n        if (_12266)\n        {\n            int param_9 = _12228 + _12356;\n            brick = fa_light_texel(param_9);\n        }\n        int _12389 = int(brick.x + 0.5f);\n        int _12392 = _12389 & 15;\n        float _12396 = float(1 << _12392);\n        bool _12399 = !_12266;\n        bool _12405;\n        if (_12399)\n        {\n            _12405 = (_12389 & 16) != 0;\n        }\n        else\n        {\n            _12405 = _12399;\n        }\n        bool _12409 = (_12389 & 32) != 0;\n        float3 spot = _12221;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_12266)\n        {\n            float3 _12418 = spot;\n            float3 _12427 = clamp(_12418, brick.yzw, brick.yzw + (3.0f * _12396).xxx);\n            float _12434 = 1.0f - (length(_12418 - _12427) / _12396);\n            within = _12434;\n            spot = _12427;\n            if (!(_12434 > 0.0f))\n            {\n                continue;\n            }\n            float _12444 = 1.0f - within;\n            pull = within / max(_12444 * _12444, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _12213 * _12396;\n            info.x = float(_12392);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _12471 = (spot - brick.yzw) / _12396.xxx;\n        float3 _12474 = floor(_12471);\n        float3 _12475 = clamp(_12474, 0.0f.xxx, 2.0f.xxx);\n        float3 _12480 = clamp(_12471 - _12475, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _12344; k++)\n        {\n            float _12498 = float(k & 1);\n            float _12502 = float((k >> 1) & 1);\n            float _12506 = float((k >> 2) & 1);\n            if (_12498 > 0.5f)\n            {\n                _12512 = _12480.x;\n            }\n            else\n            {\n                _12512 = 1.0f - _12480.x;\n            }\n            if (_12502 > 0.5f)\n            {\n                _12525 = _12480.y;\n            }\n            else\n            {\n                _12525 = 1.0f - _12480.y;\n            }\n            if (_12506 > 0.5f)\n            {\n                _12539 = _12480.z;\n            }\n            else\n            {\n                _12539 = 1.0f - _12480.z;\n            }\n            float w = (_12512 * _12525) * _12539;\n            float3 _12553 = _12475 + float3(_12498, _12502, _12506);\n            int _12566 = int(((_12553.x + (4.0f * _12553.y)) + (16.0f * _12553.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_12228 + _12356) + 1) + (_12566 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _12586 = int(blocks[_12566 & 3]);\n            if (_12586 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_12586 < 0))\n            {\n                continue;\n            }\n            float2 _12613 = float2(float(_12586 % 102) * 10.0f, 1024.0f + (float(_12586 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_12409)\n            {\n                float2 param_11 = _12613 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _12636 = ((_12256 - (brick.yzw + (_12553 * _12396))) * _12213) - moved;\n            float _12639 = length(_12636);\n            if (_12639 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _12648 = _12636 / _12639.xxx;\n                float _12655 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_12648, n)) * 0.5f);\n                w *= (_12655 * _12655);\n                if (!_12405)\n                {\n                    float3 param_12 = _12648;\n                    float2 param_13 = (_12613 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _12676 = fa_gi_fetch(param_13);\n                    float _12683 = min(_12639 / _12209.y, 1.0f);\n                    float _12686 = _12676.x;\n                    if (_12683 > _12686)\n                    {\n                        float _12699 = max(_12676.y - (_12686 * _12686), 0.0f);\n                        float _12704 = _12683 - _12686;\n                        float _12713 = _12699 / max(_12699 + (_12704 * _12704), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_12713 * _12713) * _12713);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _12613 + float2(0.5f, 10.5f);\n            float4 _12733 = fa_gi_fetch(param_14);\n            float2 param_15 = _12613 + float2(1.5f, 10.5f);\n            float4 _12738 = fa_gi_fetch(param_15);\n            float2 param_16 = _12613 + float2(2.5f, 10.5f);\n            float4 _12743 = fa_gi_fetch(param_16);\n            float2 param_17 = _12613 + float2(3.5f, 10.5f);\n            float4 _12748 = fa_gi_fetch(param_17);\n            float2 param_18 = _12613 + float2(4.5f, 10.5f);\n            float4 _12753 = fa_gi_fetch(param_18);\n            float2 param_19 = _12613 + float2(5.5f, 10.5f);\n            float4 _12758 = fa_gi_fetch(param_19);\n            float2 param_20 = _12613 + float2(6.5f, 10.5f);\n            here += ((((((((((_12733.xyz * 0.2820948064327239990234375f) + (float3(_12733.w, _12738.xy) * _12283)) + (float3(_12738.zw, _12743.x) * _12287)) + (_12743.yzw * _12291)) + (_12748.xyz * _12298)) + (float3(_12748.w, _12753.xy) * _12305)) + (float3(_12753.zw, _12758.x) * _12314)) + (_12758.yzw * _12321)) + (fa_gi_fetch(param_20).xyz * _12334)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _12849 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_12849 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_12849 / total));\n        weights += _12849;\n        if (_12399 || (_12849 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_12474, 1.0f.xxx), 2.0f);\n        }\n        if (_12266 && (_12849 > strongest))\n        {\n            strongest = _12849;\n            spacing = _12213 * _12396;\n            info.x = float(_12392);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _12209.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _12923 = !moving;\n    bool _12930;\n    if (_12923)\n    {\n        _12930 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _12930 = _12923;\n    }\n    if (_12930)\n    {\n        return;\n    }\n    float4 _12935 = slot;\n    float _12937 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _12935;\n    spacing = _12937;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _12946 = left * layer.w;\n    bool _12949 = !(left > 0.001000000047497451305389404296875f);\n    bool _12956;\n    if (!_12949)\n    {\n        _12956 = !(_12946 > 0.0f);\n    }\n    else\n    {\n        _12956 = _12949;\n    }\n    if (_12956)\n    {\n        return;\n    }\n    acc += (layer.xyz * _12946);\n    left -= _12946;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _12974 = int(_929_fa_pv.x + 0.5f);\n    int _12979 = int(_929_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _12979) && (i < 8); i++)\n    {\n        int param = _12974;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _13021 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _13021;\n        if (!(_13021.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_12979 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6949 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6957 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6960 = int(_6949);\n    int _6963 = int(_6957);\n    float _6973 = _6957 - float(_6963);\n    int _7027 = (_6960 * 9) + _6963;\n    int _7047 = ((_6960 + 1) * 9) + _6963;\n    return lerp(lerp(_7023[_7027], _7023[_7027 + 1], _6973), lerp(_7023[_7047], _7023[_7047 + 1], _6973), _6949 - float(_6960));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _14928 = false;\n    float _14929 = 1.0f;\n    float _14930 = 1.0f;\n    float _14931 = 1.0f;\n    float _14932 = 0.0f;\n    float _14933 = 0.0f;\n    float _14934 = 0.0f;\n    float _14935 = 0.0f;\n    float _14937 = 1.0f;\n    bool _14938 = false;\n    float3 _14939 = 0.0f.xxx;\n    float _14940 = 1.0f;\n    float _14941 = 1.0f;\n    float _14942 = 1.0f;\n    float _14943 = 0.0f;\n    float _14944 = 0.0f;\n    float3 _14945 = float3(1.0f, 0.0f, 0.0f);\n    float3 _14946 = float3(0.0f, 0.0f, 1.0f);\n    float _14947 = 1.0f;\n    float _14948 = 1.0f;\n    bool _14949 = false;\n    float _14950 = 0.0f;\n    float3 _14951 = float3(1.0f, 0.0f, 0.0f);\n    float _14952 = 0.0f;\n    float _14953 = 0.0f;\n    float3 _14954 = 1.0f.xxx;\n    float _14955 = 0.0f;\n    float _7106 = clamp(s.specular, 0.0f, 1.0f);\n    float _7110 = clamp(s.ior, 1.0f, 3.0f);\n    bool _7115 = (_7106 != 1.0f) || (_7110 != 1.5f);\n    bool _7123;\n    if (!_7115)\n    {\n        _7123 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _7123 = _7115;\n    }\n    if (_7123)\n    {\n        float _7131 = (_7110 - 1.0f) / (_7110 + 1.0f);\n        f0 = lerp(min((_7131 * _7131).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _7106, s.albedo, metallic.xxx);\n        _14929 = lerp(_7106, 1.0f, metallic);\n        _14928 = true;\n    }\n    float _7158 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_7158 > 0.0f)\n    {\n        float _7166 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _14932 = _7158;\n        _14933 = _7166;\n        float _7173 = _7166 * _7166;\n        _14934 = _7173;\n        _14935 = _7173 * _7173;\n        float _7185 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _14937 = _7185;\n        _14930 = 1.0f - (_7158 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _7185, 0.0f, 1.0f), 5.0f))));\n        _14928 = true;\n    }\n    float3 _7204 = max(s.sheen_color, 0.0f.xxx);\n    float _7213 = max(_7204.x, max(_7204.y, _7204.z));\n    if (_7213 > 0.0f)\n    {\n        float _7221 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _14938 = true;\n        _14939 = _7204;\n        _14940 = _7221;\n        _14941 = _7221 * _7221;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _7221;\n        float _7238 = fa_sheen_albedo(param, param_1);\n        _14943 = _7238;\n        _14942 = 1.0f - min(_7213 * _7238, 1.0f);\n        _14928 = true;\n    }\n    _14931 = _14930 * _14942;\n    float _7257 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_7257 != 0.0f)\n    {\n        float3 _7272 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7272;\n        if (dot(_7272, _7272) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7284 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_7284.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7284.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7284.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7288 = t;\n        float3 _7289 = normalize(_7288);\n        t = _7289;\n        float3 _7314 = normalize((_7289 * cos(s.anisotropy_rotation)) + ((cross(n, _7289) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _14945 = _7314;\n        _14946 = cross(n, _7314);\n        float _7324 = roughness * roughness;\n        float _7330 = lerp(_7324, 1.0f, _7257 * _7257);\n        bool _7332 = _7257 > 0.0f;\n        _14947 = _7332 ? _7330 : _7324;\n        _14948 = _7332 ? _7324 : _7330;\n        _14944 = _7257;\n        _14928 = true;\n    }\n    float _7349 = clamp(s.hair, 0.0f, 1.0f);\n    if (_7349 > 0.0f)\n    {\n        float3 _7364 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7364;\n        if (dot(_7364, _7364) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7375 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_7375.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7375.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7375.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7379 = t_1;\n        float3 _7380 = normalize(_7379);\n        t_1 = _7380;\n        float3 _7389 = cross(n, _7380) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _14951 = normalize((t_1 * s.hair_flow.x) + (_7389 * s.hair_flow.y));\n        }\n        else\n        {\n            _14951 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7389 * sin(s.anisotropy_rotation)));\n        }\n        _14949 = true;\n        _14950 = _7349;\n        _14952 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _14953 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _14954 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _14955 = clamp(s.hair_wrap, 0.0f, 1.0f) * _7349;\n        _14928 = true;\n    }\n    FaLayers _14984 = { _14928, _14929, _14930, _14931, _14932, _14933, _14934, _14935, i.world_normal, _14937, _14938, _14939, _14940, _14941, _14942, _14943, _14944, _14945, _14946, _14947, _14948, _14949, _14950, _14951, _14952, _14953, _14954, _14955 };\n    return _14984;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_929_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _6109 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _6109;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_929_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6761 = (1.0f - _929_fa_rpa_tile.w) - _929_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6766 = _929_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6761 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6766)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _929_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6761;\n            }\n        }\n        else\n        {\n            amb = _929_fa_ambient.xyz * _6761;\n        }\n    }\n    bool _6816 = _929_fa_rpa_tile.w > 0.0f;\n    if (_6816)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _929_fa_rpa_tile.xy;\n            float param_4 = _929_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _929_fa_rpa_tile.w);\n        }\n    }\n    bool _6847 = _929_fa_rpb_tile.w > 0.0f;\n    if (_6847)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _929_fa_rpb_tile.xy;\n            float param_7 = _929_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _929_fa_rpb_tile.w);\n        }\n    }\n    if ((_6766 || _6816) || _6847)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _11453 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _11458 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _11463 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _11468 = fa_light_texel(param_3);\n    bool _11471 = _11468.z < 0.5f;\n    bool _11479;\n    if (!_11471)\n    {\n        _11479 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _11479 = _11471;\n    }\n    if (_11479)\n    {\n        return 0.0f.xxx;\n    }\n    float _11486 = max(_11453.w, 9.9999997473787516355514526367188e-05f);\n    float3 _11489 = _11458.xyz;\n    float3 _11493 = _11453.xyz;\n    float3 _11497 = (fa_world_pos - _11493) / _11486.xxx;\n    float3 _11506 = min(_11497 + 0.5f.xxx, (_11489 - 0.5f.xxx) - _11497);\n    float _11515 = min(_11506.x, min(_11506.y, _11506.z));\n    if (!(_11515 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _11530 = _11489 - 1.0f.xxx;\n    float3 _11531 = clamp(_11497, 0.0f.xxx, _11530);\n    float3 _11539 = min(floor(_11531), max(_11489 - 2.0f.xxx, 0.0f.xxx));\n    float3 _11543 = _11531 - _11539;\n    float3 _11554 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _11486));\n    int _11559 = int(_11463.y + 0.5f);\n    float _11564 = 0.3257350027561187744140625f * n.y;\n    float _11568 = 0.3257350027561187744140625f * n.z;\n    float _11572 = 0.3257350027561187744140625f * n.x;\n    float _11579 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _11586 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _11595 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _11602 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _11615 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _11622 = 8 + int(_11468.w);\n    float _11649;\n    float _11662;\n    float _11676;\n    for (int k = 0; k < _11622; k++)\n    {\n        float _11635 = float(k & 1);\n        float _11639 = float((k >> 1) & 1);\n        float _11643 = float((k >> 2) & 1);\n        if (_11635 > 0.5f)\n        {\n            _11649 = _11543.x;\n        }\n        else\n        {\n            _11649 = 1.0f - _11543.x;\n        }\n        if (_11639 > 0.5f)\n        {\n            _11662 = _11543.y;\n        }\n        else\n        {\n            _11662 = 1.0f - _11543.y;\n        }\n        if (_11643 > 0.5f)\n        {\n            _11676 = _11543.z;\n        }\n        else\n        {\n            _11676 = 1.0f - _11543.z;\n        }\n        float _11686 = (_11649 * _11662) * _11676;\n        if (!(_11686 > 0.0f))\n        {\n            continue;\n        }\n        float3 _11699 = min(_11539 + float3(_11635, _11639, _11643), _11530);\n        int _11719 = int(((_11463.x + _11699.x) + (_11458.x * (_11699.y + (_11458.y * _11699.z)))) + 0.5f);\n        float2 _11733 = float2(float(_11719 % _11559) * 10.0f, 1024.0f + (float(_11719 / _11559) * 11.0f));\n        float2 param_4 = _11733 + float2(9.5f, 10.5f);\n        float4 _11741 = fa_gi_fetch(param_4);\n        bool _11744 = _11741.y < 0.5f;\n        bool _11753;\n        if (!_11744)\n        {\n            _11753 = _11741.x > _11468.y;\n        }\n        else\n        {\n            _11753 = _11744;\n        }\n        if (_11753)\n        {\n            continue;\n        }\n        float3 _11765 = _11554 - (_11493 + (_11699 * _11486));\n        float _11768 = length(_11765);\n        float3 _11774 = _11765 / max(_11768, 9.9999997473787516355514526367188e-05f).xxx;\n        float _11784 = max(9.9999997473787516355514526367188e-05f, (dot(-_11774, n) + 1.0f) * 0.5f);\n        float w = _11686 * (_11784 * _11784);\n        float3 param_5 = _11774;\n        float2 param_6 = (_11733 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _11803 = fa_gi_fetch(param_6);\n        float _11810 = _11768 / max(_11463.z, 9.9999997473787516355514526367188e-05f);\n        float _11813 = _11803.x;\n        if (_11810 > _11813)\n        {\n            float _11826 = max(_11803.y - (_11813 * _11813), 0.0f);\n            float _11831 = _11810 - _11813;\n            float _11840 = _11826 / max(_11826 + (_11831 * _11831), 9.9999999600419720025001879548654e-13f);\n            w *= ((_11840 * _11840) * _11840);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _11733 + float2(0.5f, 10.5f);\n        float2 param_8 = _11733 + float2(1.5f, 10.5f);\n        float2 param_9 = _11733 + float2(2.5f, 10.5f);\n        float2 param_10 = _11733 + float2(3.5f, 10.5f);\n        float2 param_11 = _11733 + float2(4.5f, 10.5f);\n        float2 param_12 = _11733 + float2(5.5f, 10.5f);\n        float2 param_13 = _11733 + float2(6.5f, 10.5f);\n        float2 param_14 = _11733 + float2(7.5f, 10.5f);\n        float2 param_15 = _11733 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _11564)) + (fa_gi_fetch(param_9).xyz * _11568)) + (fa_gi_fetch(param_10).xyz * _11572)) + (fa_gi_fetch(param_11).xyz * _11579)) + (fa_gi_fetch(param_12).xyz * _11586)) + (fa_gi_fetch(param_13).xyz * _11595)) + (fa_gi_fetch(param_14).xyz * _11602)) + (fa_gi_fetch(param_15).xyz * _11615)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_11515 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _11964;\n    if (_929_fa_gi.z > 0.5f)\n    {\n        _11964 = _11468.x;\n    }\n    else\n    {\n        _11964 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_11463.w * _11964);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _11984 = _929_fa_stereo_px.x > 0.0f;\n    bool _11992;\n    if (_11984)\n    {\n        _11992 = gl_FragCoord.x >= _929_fa_stereo_px.x;\n    }\n    else\n    {\n        _11992 = _11984;\n    }\n    float4 _11993;\n    if (_11992)\n    {\n        _11993 = _929_fa_camera_pos_r;\n    }\n    else\n    {\n        _11993 = _929_fa_camera_pos;\n    }\n    float3 _12005 = normalize(_11993.xyz - fa_world_pos);\n    int _12010 = int(_929_fa_gi.x + 0.5f);\n    int _12015 = int(_929_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _12015) && (k < 8); k++)\n    {\n        int param = _12010 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _12005;\n        float3 _12040 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _12045 = param_3 * left;\n        acc += (_12040 * _12045);\n        left -= _12045;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _13358 = 1.0f - fa_pv_cover;\n    float left = _13358;\n    if ((_929_fa_gi.y > 0.5f) && (_13358 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _13373 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _13373;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_929_fa_gi_px.x > 0.5f)\n    {\n        float4 _13414 = float4(fa_world_pos, 1.0f);\n        float2 _13433 = float2(dot(_929_fa_ct_vpx, _13414), dot(_929_fa_ct_vpy, _13414)) / max(dot(_929_fa_ct_vpw, _13414), 9.9999997473787516355514526367188e-05f).xx;\n        float _13442;\n        if (_929_fa_ct_a.y > 0.5f)\n        {\n            _13442 = (_13433.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _13442 = 0.5f - (_13433.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_13433.x * 0.5f) + 0.5f, _13442) * _929_fa_ct_a.zw), int2(0, 0), int2(_929_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_929_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _929_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_929_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_929_fa_cl_info.x) + int(_929_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_929_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8935;\n    if (fa_lm.z > 0.5f)\n    {\n        _8935 = 0.0f;\n    }\n    else\n    {\n        _8935 = (1.0f - clamp(_929_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _8951 = _929_fa_gi_px.y > 0.5f;\n    if ((_8935 >= 1.0f) && (!_8951))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _8966 = fa_light_texel(param_1);\n    bool _8981;\n    if (_8951)\n    {\n        _8981 = (int(_8966.y + 0.5f) & (int(_929_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _8981 = _8951;\n    }\n    if (_8981)\n    {\n        return 0.0f;\n    }\n    bool _8986 = _8935 < 1.0f;\n    bool _8992;\n    if (_8986)\n    {\n        _8992 = _8966.w > 0.5f;\n    }\n    else\n    {\n        _8992 = _8986;\n    }\n    return _8992 ? _8935 : 1.0f;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _9254 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _9260;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _9260 = normalize(_9254);\n    }\n    else\n    {\n        _9260 = normalize(_9254 - world_pos);\n    }\n    float3 _9275;\n    if (dot(gn, _9260) < 0.0f)\n    {\n        _9275 = -gn;\n    }\n    else\n    {\n        _9275 = gn;\n    }\n    return _9275;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _997_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _997_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1116 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1129 = (c - (ru * hx)) - p;\n        float3 _1135 = ru * (2.0f * hx);\n        float _1141 = max(dot(_1135, _1135), 9.9999999392252902907785028219223e-09f);\n        float _1145 = dot(_1129, _1135);\n        float t = clamp((-_1145) / _1141, 0.0f, 1.0f);\n        if (_1116)\n        {\n            float _1160 = dot(r, _1135);\n            float _1166 = _1141 - (_1160 * _1160);\n            if (abs(_1166) > (9.9999997473787516355514526367188e-06f * _1141))\n            {\n                t = clamp(((dot(r, _1129) * _1160) - _1145) / _1166, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1129) + (_1135 * t);\n    }\n    float3 q = p;\n    float _1198 = dot(r, axis);\n    bool _1206;\n    if (_1116)\n    {\n        _1206 = abs(_1198) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1206 = _1116;\n    }\n    if (_1206)\n    {\n        float _1216 = dot(c - p, axis) / _1198;\n        if (_1216 > 0.0f)\n        {\n            q = p + (r * _1216);\n        }\n    }\n    float3 _1229 = q - c;\n    float2 xy = float2(dot(_1229, ru), dot(_1229, uu));\n    if (shape > 0.5f)\n    {\n        float _1244 = length(xy);\n        if (_1244 > hx)\n        {\n            xy *= (hx / _1244);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _804 = abs(d);\n    float _806 = _804.x;\n    float _808 = _804.y;\n    bool _809 = _806 >= _808;\n    bool _817;\n    if (_809)\n    {\n        _817 = _806 >= _804.z;\n    }\n    else\n    {\n        _817 = _809;\n    }\n    int _818;\n    if (_817)\n    {\n        _818 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _831;\n        if (_808 >= _804.z)\n        {\n            _831 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _831 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _818 = _831;\n    }\n    return _818;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _1035 = dot(d, right);\n    float _1039 = dot(d, up);\n    float _1050;\n    if (((_1035 * _1035) + (_1039 * _1039)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _1050 = atan2(_1039, _1035) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _1050 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_1050 - floor(_1050)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1282 = fa_light_base(param);\n    bool _1286 = _929_fa_ambient.w > 4.5f;\n    int param_1 = _1282;\n    float4 _1290 = fa_light_texel(param_1);\n    int param_2 = _1282 + 1;\n    float4 _1295 = fa_light_texel(param_2);\n    float _1298 = _1295.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1308 = _1286 && (_1298 > 2.5f);\n    fa_light_is_area = _1308;\n    bool _1310 = _1298 < 0.5f;\n    float3 l;\n    if (_1310)\n    {\n        l = normalize(_1290.xyz);\n        if (_1286)\n        {\n            int param_3 = _1282 + 6;\n            float4 _1324 = fa_light_texel(param_3);\n            if (_1324.z > 0.5f)\n            {\n                int param_4 = _1282 + 4;\n                float4 _1334 = fa_light_texel(param_4);\n                int param_5 = _1282 + 5;\n                float4 _1339 = fa_light_texel(param_5);\n                float2 param_6 = _1324.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1334.xyz) * _1334.w, (-dot(world_pos, _1339.xyz)) * _1339.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1369 = _1290.xyz;\n        float3 _1371 = _1369 - world_pos;\n        float3 to_light = _1371;\n        float _1374 = length(_1371);\n        float reach = _1374;\n        bool front = true;\n        if (_1308)\n        {\n            int param_8 = _1282 + 7;\n            reach = max(_1374 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1282 + 4;\n            float4 _1398 = fa_light_texel(param_9);\n            int param_10 = _1282 + 5;\n            float4 _1403 = fa_light_texel(param_10);\n            int param_11 = _1282 + 6;\n            float4 _1408 = fa_light_texel(param_11);\n            float _1409 = _1408.w;\n            int param_12 = _1282 + 2;\n            float3 _1416 = normalize(fa_light_texel(param_12).xyz);\n            bool _1418 = _1409 > 1.5f;\n            bool _1426;\n            if (!_1418)\n            {\n                _1426 = dot(_1416, to_light) < 0.0f;\n            }\n            else\n            {\n                _1426 = _1418;\n            }\n            front = _1426;\n            float3 r = 0.0f.xxx;\n            bool _1432 = _929_fa_stereo_px.x > 0.0f;\n            bool _1443;\n            if (_1432)\n            {\n                _1443 = gl_FragCoord.x >= _929_fa_stereo_px.x;\n            }\n            else\n            {\n                _1443 = _1432;\n            }\n            float4 _1444;\n            if (_1443)\n            {\n                _1444 = _929_fa_camera_pos_r;\n            }\n            else\n            {\n                _1444 = _929_fa_camera_pos;\n            }\n            float3 _1457 = _1444.xyz - world_pos;\n            bool _1461 = dot(n, n) > 0.5f;\n            bool _1469;\n            if (_1461)\n            {\n                _1469 = dot(_1457, _1457) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1469 = _1461;\n            }\n            if (_1469)\n            {\n                r = reflect(-normalize(_1457), normalize(n));\n            }\n            float3 param_13 = _1369;\n            float3 param_14 = _1416;\n            float3 param_15 = _1398.xyz;\n            float3 param_16 = _1403.xyz;\n            float param_17 = _1398.w;\n            float param_18 = _1403.w;\n            float param_19 = _1409;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1505 = length(to_light);\n        dist = _1505;\n        l = to_light / max(_1505, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1519 = reach / max(_1290.w, 0.001000000047497451305389404296875f);\n        float _1525 = clamp(1.0f - (_1519 * _1519), 0.0f, 1.0f);\n        float _1527;\n        if (front)\n        {\n            _1527 = _1525 * _1525;\n        }\n        else\n        {\n            _1527 = 0.0f;\n        }\n        atten = _1527;\n        bool _1538 = _1298 < 2.5f;\n        if ((_1298 > 1.5f) && _1538)\n        {\n            int param_22 = _1282 + 2;\n            float4 _1546 = fa_light_texel(param_22);\n            float _1556 = _1546.w;\n            int param_23 = _1282 + 3;\n            float4 _1561 = fa_light_texel(param_23);\n            float _1562 = _1561.x;\n            float cos_inner = _1562;\n            if (_1562 > 1.5f)\n            {\n                cos_inner = lerp(_1556, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1556, cos_inner, dot(-l, normalize(_1546.xyz)));\n        }\n        if (_1286 && (_1298 < 1.5f))\n        {\n            int param_24 = _1282 + 6;\n            float4 _1586 = fa_light_texel(param_24);\n            if (_1586.z > 0.5f)\n            {\n                float3 _1594 = -to_light;\n                int param_25 = _1282 + 4;\n                int param_26 = _1282 + 5;\n                float3 _1608 = fa_light_texel(param_25).xyz;\n                float3 _1612 = fa_light_texel(param_26).xyz;\n                float3 _1621 = float3(dot(_1594, _1608), dot(_1594, _1612), dot(_1594, cross(_1608, _1612)));\n                float3 param_27 = _1621;\n                int _1625 = fa_cube_face(param_27);\n                int param_28 = _1625;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1652 = float2(dot(_1621, cross(param_29, param_30)), dot(_1621, param_30)) / max(dot(_1621, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1656 = _1625 / 3;\n                float2 param_31 = _1586.xy + (float2(float(_1625 - (_1656 * 3)), float(_1656)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1652.x), 0.5f - (0.5f * _1652.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1282 + 7;\n            float4 _1686 = fa_light_texel(param_33);\n            if (_1686.z > 0.5f)\n            {\n                int param_34 = _1282 + 2;\n                int param_35 = _1282 + 4;\n                int param_36 = _1282 + 5;\n                float2 param_37 = _1686.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1286 && _1538)\n            {\n                int param_42 = _1282 + 6;\n                float4 _1733 = fa_light_texel(param_42);\n                int param_43 = _1282 + 7;\n                float4 _1738 = fa_light_texel(param_43);\n                bool _1741 = _1733.z > 0.5f;\n                bool _1748;\n                if (!_1741)\n                {\n                    _1748 = _1738.z > 0.5f;\n                }\n                else\n                {\n                    _1748 = _1741;\n                }\n                if (_1748)\n                {\n                    int param_44 = _1282 + 2;\n                    float4 _1755 = fa_light_texel(param_44);\n                    float3 _1759 = normalize(_1755.xyz);\n                    int param_45 = _1282 + 4;\n                    float4 _1764 = fa_light_texel(param_45);\n                    int param_46 = _1282 + 5;\n                    float4 _1769 = fa_light_texel(param_46);\n                    if (_1741)\n                    {\n                        float3 _1777 = -to_light;\n                        float _1784 = _1755.w;\n                        float _1800 = 0.5f / max(dot(_1777, _1759) * (sqrt(max(1.0f - (_1784 * _1784), 0.0f)) / max(_1784, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1733.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1777, _1764.xyz) * _1800), 0.5f - (dot(_1777, _1769.xyz) * _1800));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1738.z > 0.5f)\n                    {\n                        float2 param_49 = _1738.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1759;\n                        float3 param_52 = _1764.xyz;\n                        float3 param_53 = _1769.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _14916 = _1295.xyz * atten;\n    if (_1286)\n    {\n        _14916 *= fa_light_tint;\n    }\n    int _1869;\n    if (_1310)\n    {\n        _1869 = 0;\n    }\n    else\n    {\n        _1869 = ((_1298 > 1.5f) && (_1298 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _14927 = { l, _14916, atten, 1.0f, dist, _1869 };\n    return _14927;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2613;\n    if (i == 0)\n    {\n        _2613 = _2625_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2631;\n        if (i == 1)\n        {\n            _2631 = _2625_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2639;\n            if (i == 2)\n            {\n                _2639 = _2625_fa_shadow_split.z;\n            }\n            else\n            {\n                _2639 = _2625_fa_shadow_split.w;\n            }\n            _2631 = _2639;\n        }\n        _2613 = _2631;\n    }\n    return _2613;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2625_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3081 = fa_vsm_texel(param);\n    int _3084 = entry & 3;\n    float _3087;\n    if (_3084 == 0)\n    {\n        _3087 = _3081.x;\n    }\n    else\n    {\n        float _3095;\n        if (_3084 == 1)\n        {\n            _3095 = _3081.y;\n        }\n        else\n        {\n            float _3103;\n            if (_3084 == 2)\n            {\n                _3103 = _3081.z;\n            }\n            else\n            {\n                _3103 = _3081.w;\n            }\n            _3095 = _3103;\n        }\n        _3087 = _3095;\n    }\n    return _3087;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3130 = 0.125f * exp2(float(level));\n    float _3136 = exp2(float(got - level));\n    float _3159 = _3130 * _3136;\n    return float4(_2625_fa_vsm_win[got].xy + (floor((page + floor(((_2625_fa_vsm_win[level].xy - _2625_fa_vsm_win[got].xy) / _3130.xx) + 0.5f.xx)) / _3136.xx) * _3159), _3159, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3178 = 0.125f * exp2(float(level));\n    float2 _3187 = floor((at - _2625_fa_vsm_win[level].xy) / _3178.xx);\n    float _3189 = _3187.x;\n    bool _3190 = _3189 < 0.0f;\n    bool _3197;\n    if (!_3190)\n    {\n        _3197 = _3187.y < 0.0f;\n    }\n    else\n    {\n        _3197 = _3190;\n    }\n    bool _3204;\n    if (!_3197)\n    {\n        _3204 = _3189 >= 64.0f;\n    }\n    else\n    {\n        _3204 = _3197;\n    }\n    bool _3211;\n    if (!_3204)\n    {\n        _3211 = _3187.y >= 64.0f;\n    }\n    else\n    {\n        _3211 = _3204;\n    }\n    if (_3211)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3227 = (int2(_2625_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3187)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3227.y * 64) + _3227.x;\n    float _3239 = fa_vsm_entry(param, param_1);\n    if (_3239 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3251 = (int(_3239 + 0.5f) >> 14) & 15;\n    if (_3251 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3251;\n        float2 param_4 = _3187;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3239);\n    }\n    return float4(_2625_fa_vsm_win[level].xy + (_3187 * _3178), _3178, _3239);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3288 = int(found.w + 0.5f);\n    int _3296 = (_3288 & 16383) - 1;\n    int _3302 = int(_2625_fa_vsm_az.w + 0.5f);\n    float _3306 = found.z * 0.0078125f;\n    float _3311;\n    if (_2625_fa_shadow_bias.y > 0.0f)\n    {\n        _3311 = _2625_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3311 = found.z * 0.01171875f;\n    }\n    float _3324 = _3311 * b.z;\n    int _3350 = _3296 / _3302;\n    float2 _3361 = float2(float(_3296 - (_3350 * _3302)), float(_3350)) * 136.0f;\n    uv = ((_3361 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3324)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2625_fa_vsm_atlas.xy;\n    rect = float4((_3361 + 0.5f.xx) / _2625_fa_vsm_atlas.xy, (_3361 + 135.5f.xx) / _2625_fa_vsm_atlas.xy);\n    float _3395 = max(_2625_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3400;\n    if (_2625_fa_shadow_bias.x > 0.0f)\n    {\n        _3400 = _2625_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3400 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3324)) - _2625_fa_vsm_ax.w) * _2625_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3400 * (1.0f + (0.5f * b.w))) / _3395), _3306, _3395, ((_3306 * min(b.w, 3.0f)) * 0.5f) / _3395);\n    fa_vsm_fresh = float(_3288 >> 18);\n    return (_3288 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2928 = max(_2625_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2933 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2939 = sqrt(1.0f - (_2933 * _2933));\n    float _2947 = min(_2939 / max(_2933, 0.20000000298023223876953125f), 4.0f);\n    float _2952;\n    if (_2625_fa_shadow_bias.y > 0.0f)\n    {\n        _2952 = _2625_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2952 = 1.5f * _2625_fa_shadow_info[ci].x;\n    }\n    float4 _2977 = mul(float4(world + (n * (_2952 * _2939)), 1.0f), _2625_fa_shadow_mat[ci]);\n    rect = _2625_fa_shadow_rect[ci];\n    uv = _2977.xy;\n    z = 0.0f.xxxx;\n    float _2985 = _2977.x;\n    bool _2988 = _2985 < rect.x;\n    bool _2997;\n    if (!_2988)\n    {\n        _2997 = _2985 > rect.z;\n    }\n    else\n    {\n        _2997 = _2988;\n    }\n    bool _3006;\n    if (!_2997)\n    {\n        _3006 = _2977.y < rect.y;\n    }\n    else\n    {\n        _3006 = _2997;\n    }\n    bool _3015;\n    if (!_3006)\n    {\n        _3015 = _2977.y > rect.w;\n    }\n    else\n    {\n        _3015 = _3006;\n    }\n    bool _3022;\n    if (!_3015)\n    {\n        _3022 = _2977.z > 1.0f;\n    }\n    else\n    {\n        _3022 = _3015;\n    }\n    if (_3022)\n    {\n        return false;\n    }\n    float _3031;\n    if (_2625_fa_shadow_bias.x > 0.0f)\n    {\n        _3031 = _2625_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3031 = 1.5f * _2625_fa_shadow_info[ci].x;\n    }\n    z = float4(_2977.z - ((_3031 * (1.0f + (0.5f * _2947))) / _2928), _2625_fa_shadow_info[ci].x, _2928, ((_2625_fa_shadow_info[ci].x * min(_2947, 3.0f)) * 0.5f) / _2928);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2672 = fa_shadow_depth(param, param_1);\n    float _2676;\n    if (conv.x < 0.5f)\n    {\n        _2676 = _2672;\n    }\n    else\n    {\n        _2676 = (conv.y * conv.z) / (conv.z - (_2672 * (conv.z - conv.y)));\n    }\n    return _2676;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2574;\n    if (gl_FragCoord.x >= _929_fa_stereo_px.x)\n    {\n        _2574 = _929_fa_stereo_px.x;\n    }\n    else\n    {\n        _2574 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2574, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2722 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2728 = float2(cos(_2722), sin(_2722));\n    float2 dir = _2728;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2737;\n        if (k < 0.0f)\n        {\n            _2737 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2737 = k;\n        }\n        float _2759 = clamp((_2737 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2777 = sqrt((float(i) + 0.5f) * 0.0625f) * _2759;\n            float2 param_3 = uv + (dir * (_2625_fa_shadow_bias.zw * _2777));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2791 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2791 < (zr - (_2777 * plane)))\n            {\n                sum += _2791;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2819 = sum / cnt;\n        float _2829;\n        if (k < 0.0f)\n        {\n            _2829 = (-k) / max(_2819, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2829 = k;\n        }\n        fa_shadow_want = ((max(zr - _2819, 0.0f) * unit) * _2829) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2728;\n    }\n    float lit = 0.0f;\n    int _2863 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2863; i_1++)\n    {\n        float _2882 = sqrt((float(i_1) + 0.5f) / float(_2863)) * radius;\n        float2 param_7 = uv + (dir * (_2625_fa_shadow_bias.zw * _2882));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2882 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2863);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_929_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4384 = int(_2625_fa_shadow_cfg.x + 0.5f);\n    if (_4384 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4393 = _2625_fa_shadow_lcfg.y > 0.5f;\n    float _4403 = dot(world - _2625_fa_shadow_eye.xyz, _2625_fa_shadow_fwd.xyz);\n    float _4406;\n    if (_4393)\n    {\n        _4406 = _2625_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4384 - 1;\n        _4406 = fa_shadow_split_at(param);\n    }\n    if (_4403 > _4406)\n    {\n        return 1.0f;\n    }\n    int _4428 = int(_2625_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4393)\n    {\n        int _4445 = int(_2625_fa_vsm_sel.w + 0.5f);\n        float _4460 = log2(max(((_2625_fa_vsm_sel.x * _4403) + _2625_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2625_fa_vsm_sel.z;\n        int _4465 = clamp(int(floor(_4460)), 0, _4445);\n        own = _4465;\n        if (((_2625_fa_shadow_cfg.y > 0.0f) && (_4460 > 0.0f)) && (_4465 < _4445))\n        {\n            t = clamp((frac(_4460) - (1.0f - _2625_fa_shadow_cfg.y)) / _2625_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4490 = (_4428 == 2) && (own < _4445);\n        wide = _4490;\n        int _4492;\n        if (_4490)\n        {\n            _4492 = min((own + 2), _4445);\n        }\n        else\n        {\n            _4492 = own;\n        }\n        m = _4492;\n        end = _4445 + 1;\n        tries = _4445 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4508 = _4384 > 1;\n        bool _4515;\n        if (_4508)\n        {\n            _4515 = _4403 > _2625_fa_shadow_split.x;\n        }\n        else\n        {\n            _4515 = _4508;\n        }\n        if (_4515)\n        {\n            m = 1;\n        }\n        bool _4519 = _4384 > 2;\n        bool _4526;\n        if (_4519)\n        {\n            _4526 = _4403 > _2625_fa_shadow_split.y;\n        }\n        else\n        {\n            _4526 = _4519;\n        }\n        if (_4526)\n        {\n            m = 2;\n        }\n        bool _4530 = _4384 > 3;\n        bool _4537;\n        if (_4530)\n        {\n            _4537 = _4403 > _2625_fa_shadow_split.z;\n        }\n        else\n        {\n            _4537 = _4530;\n        }\n        if (_4537)\n        {\n            m = 3;\n        }\n        int _4541 = min(_4384, 4);\n        end = _4541;\n        tries = _4541;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4393)\n    {\n        pa = float4(dot(world, _2625_fa_vsm_ax.xyz), dot(world, _2625_fa_vsm_ay.xyz), dot(n, _2625_fa_vsm_ax.xyz), dot(n, _2625_fa_vsm_ay.xyz));\n        float _4577 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4583 = sqrt(1.0f - (_4577 * _4577));\n        pb = float4(dot(world, _2625_fa_vsm_az.xyz), dot(n, _2625_fa_vsm_az.xyz), _4583, min(_4583 / max(_4577, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4676;\n    int _4747;\n    float _4775;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4393)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4630 = fa_vsm_page_at(param_1, param_2);\n            float _4632 = _4630.w;\n            bool _4633 = _4632 >= 0.0f;\n            has = _4633;\n            none = (_4632 > (-1.5f)) && (!_4633);\n            if (_4633)\n            {\n                float4 param_3 = _4630;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4653 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4653;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4669 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4669;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4676 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4676 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4428;\n            float param_25 = _2625_fa_shadow_cfg.w;\n            float param_26 = _4676;\n            float _4718 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4718;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4747 = end;\n            }\n            else\n            {\n                _4747 = m + 1;\n            }\n            m = _4747;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4393)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2625_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4775 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4775 = _2625_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4794 = _2625_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4775, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4403 - (fa_shadow_split_at(param_29) - _4794)) / _4794, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4393)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4393)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4843 = max(_2625_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2625_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4403 - (_2625_fa_shadow_split.x - _4843)) / _4843, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4864;\n        if ((found + 1) < _4384)\n        {\n            _4864 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4864 = 1.0f;\n        }\n        s = lerp(s, _4864, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5054 = _929_fa_ct_b.y > 0.5f;\n    bool _5060;\n    if (_5054)\n    {\n        _5060 = _929_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5060 = _5054;\n    }\n    if (_5060)\n    {\n        float _5074 = dot(_929_fa_ct_fwd.xyz, fa_world_pos) + _929_fa_ct_fwd.w;\n        float4 _5082 = float4(fa_world_pos, 1.0f);\n        float _5088 = dot(_929_fa_ct_vpw, _5082);\n        if (_5088 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5107 = float2(dot(_929_fa_ct_vpx, _5082), dot(_929_fa_ct_vpy, _5082)) / _5088.xx;\n            float _5112 = (_5107.x * 0.5f) + 0.5f;\n            float _5116;\n            if (_929_fa_ct_a.y > 0.5f)\n            {\n                _5116 = (_5107.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5116 = 0.5f - (_5107.y * 0.5f);\n            }\n            bool _5132 = _5112 >= 0.0f;\n            bool _5138;\n            if (_5132)\n            {\n                _5138 = _5112 < 1.0f;\n            }\n            else\n            {\n                _5138 = _5132;\n            }\n            bool _5144;\n            if (_5138)\n            {\n                _5144 = _5116 >= 0.0f;\n            }\n            else\n            {\n                _5144 = _5138;\n            }\n            bool _5150;\n            if (_5144)\n            {\n                _5150 = _5116 < 1.0f;\n            }\n            else\n            {\n                _5150 = _5144;\n            }\n            if (_5150)\n            {\n                int2 _5166 = clamp(int2(float2(_5112, _5116) * _929_fa_ct_a.zw), int2(0, 0), int2(_929_fa_ct_a.zw) - int2(1, 1));\n                float4 _5174 = fa_screen_tex.Load(int3(_5166, 0));\n                bool _5177 = _5174.w > 0.5f;\n                bool _5193;\n                if (_5177)\n                {\n                    _5193 = abs(_5074 - _5174.x) <= (((0.00200000009499490261077880859375f * _5074) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5193 = _5177;\n                }\n                if (_5193)\n                {\n                    rt_hit = true;\n                    rt_vis = _5174.y;\n                    if (_929_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _5213 = fa_screen_tex.Load(int3(_5166 + int2(int(_929_fa_ct_a.z), 0), 0));\n                        float _5214 = _5213.x;\n                        if (_5214 < 16777214.0f)\n                        {\n                            float param = _5214;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5227 = _929_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _5227)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5240 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5240;\n    }\n    if (rt_hit)\n    {\n        float _5245;\n        if (_5227)\n        {\n            _5245 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5245 = rt_vis;\n        }\n        return _5245;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5263 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5270 = fa_screen_tex.Load(int3(_5263, 0));\n    bool _5273 = _5270.w > 0.5f;\n    bool _5283;\n    if (_5273)\n    {\n        _5283 = abs(d - _5270.x) <= tol;\n    }\n    else\n    {\n        _5283 = _5273;\n    }\n    if (_5283)\n    {\n        best = min(best, mod(floor(_5270.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5263;\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3459 = int(face.y + 0.5f);\n    int _3470 = 32 >> _3459;\n    int _3473 = 32 >> ((want < _3459) ? _3459 : want);\n    int n = _3473;\n    float2 _3485 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3497 = int2(clamp(floor(_3485 * float(_3473)), 0.0f.xx, float(_3473 - 1).xx));\n    int2 page = _3497;\n    int _3515 = (((((_3470 * _3470) - (_3473 * _3473)) * 4) / 3) + (_3497.y * _3473)) + _3497.x;\n    int param = int(face.x + 0.5f) + (_3515 >> 2);\n    float4 _3525 = fa_light_texel(param);\n    int _3528 = _3515 & 3;\n    float _3532;\n    if (_3528 == 0)\n    {\n        _3532 = _3525.x;\n    }\n    else\n    {\n        float _3540;\n        if (_3528 == 1)\n        {\n            _3540 = _3525.y;\n        }\n        else\n        {\n            float _3548;\n            if (_3528 == 2)\n            {\n                _3548 = _3525.z;\n            }\n            else\n            {\n                _3548 = _3525.w;\n            }\n            _3540 = _3548;\n        }\n        _3532 = _3540;\n    }\n    if (_3532 < 0.5f)\n    {\n        return -1;\n    }\n    int _3567 = int(_3532 + 0.5f);\n    int _3571 = (_3567 >> 14) & 15;\n    int _3573 = 32 >> _3571;\n    n = _3573;\n    float _3576 = float(_3573);\n    page = int2(clamp(floor(_3485 * _3576), 0.0f.xx, float(_3573 - 1).xx));\n    int _3588 = (_3567 & 16383) - 1;\n    int _3593 = int(_2625_fa_vsm_az.w + 0.5f);\n    float _3604 = ((2.0f * face.z) * q.z) / (_3576 * 128.0f);\n    float _3609;\n    if (biases.y > 0.0f)\n    {\n        _3609 = biases.y;\n    }\n    else\n    {\n        _3609 = 1.5f * _3604;\n    }\n    float3 _3623 = q + (dq * _3609);\n    float _3631 = _3623.z;\n    int _3651 = _3588 / _3593;\n    float2 _3661 = float2(float(_3588 - (_3651 * _3593)), float(_3651)) * 136.0f;\n    uv = ((_3661 + 4.0f.xx) + clamp(((((_3623.xy / ((2.0f * face.z) * max(_3631, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2625_fa_vsm_atlas.xy;\n    rect = float4((_3661 + 0.5f.xx) / _2625_fa_vsm_atlas.xy, (_3661 + 135.5f.xx) / _2625_fa_vsm_atlas.xy);\n    float _3691;\n    if (biases.x > 0.0f)\n    {\n        _3691 = biases.x;\n    }\n    else\n    {\n        _3691 = 1.5f * _3604;\n    }\n    z = float4(_3631 - (_3691 * (1.0f + (0.5f * biases.z))), _3604, (_3604 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3567 >> 18);\n    return _3571;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3725 = _929_fa_pbr.z < 0.5f;\n    bool _3732;\n    if (!_3725)\n    {\n        _3732 = _2625_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3732 = _3725;\n    }\n    if (_3732)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2625_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3745 = fa_light_texel(param);\n    float _3746 = _3745.x;\n    if (_3746 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3755 = int(_3746 + 0.5f);\n    int param_1 = _3755;\n    float4 _3759 = fa_light_texel(param_1);\n    int param_2 = _3755 + 1;\n    float4 _3764 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3767 = _3759.y;\n    if (_3767 > 0.0f)\n    {\n        float _3784 = 1.0f - smoothstep(0.75f * _3767, _3767, length(world - _2625_fa_shadow_eye.xyz));\n        fade = _3784;\n        if (_3784 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3792 = _3759.x;\n    bool _3793 = _3792 > 2.5f;\n    int face = 0;\n    bool _3797 = _3792 > 3.5f;\n    bool _3809;\n    if (!_3797)\n    {\n        bool _3802 = !_3793;\n        bool _3808;\n        if (_3802)\n        {\n            _3808 = _3792 > 1.5f;\n        }\n        else\n        {\n            _3808 = _3802;\n        }\n        _3809 = _3808;\n    }\n    else\n    {\n        _3809 = _3797;\n    }\n    if (_3809)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3823 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3829 = sqrt(1.0f - (_3823 * _3823));\n    int _3834 = int(_3759.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3793)\n    {\n        int param_4 = _3755 + 2;\n        float4 _3853 = fa_light_texel(param_4);\n        int param_5 = (_3755 + 3) + face;\n        float4 _3860 = fa_light_texel(param_5);\n        if (_3860.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3871 = world - lpos;\n        float3 axis;\n        if (_3797)\n        {\n            int param_6 = face;\n            float3 param_7 = _3871;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3829;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3755 + 4;\n            float3 _3901 = fa_light_texel(param_12).xyz;\n            int param_13 = _3755 + 5;\n            float3 _3907 = fa_light_texel(param_13).xyz;\n            int param_14 = _3755 + 6;\n            float3 _3913 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3871, _3901), dot(_3871, _3907), dot(_3871, _3913));\n            float3 _3933 = float3(dot(n, _3901), dot(n, _3907), dot(n, _3913));\n            axis = _3933;\n            dq = _3933 * _3829;\n        }\n        planes = _3853.xy;\n        bool _3943 = q.z < _3853.x;\n        bool _3952;\n        if (!_3943)\n        {\n            _3952 = q.z > planes.y;\n        }\n        else\n        {\n            _3952 = _3943;\n        }\n        bool _3965;\n        if (!_3952)\n        {\n            _3965 = abs(q.x) > (_3853.w * q.z);\n        }\n        else\n        {\n            _3965 = _3952;\n        }\n        bool _3978;\n        if (!_3965)\n        {\n            _3978 = abs(q.y) > (_3853.w * q.z);\n        }\n        else\n        {\n            _3978 = _3965;\n        }\n        if (_3978)\n        {\n            return 1.0f;\n        }\n        float _3985 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3764.xy, min(sqrt(1.0f - (_3985 * _3985)) / max(abs(dot(n, _3871)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3860.xy, _3853.w, 0.0f);\n        int _4058 = clamp(int(floor(log2(max(max((_2625_fa_vsm_sel.x * dot(world - _2625_fa_shadow_eye.xyz, _2625_fa_shadow_fwd.xyz)) + _2625_fa_vsm_sel.y, 0.0f) / max(_3853.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3764.z)), int(_3860.z + 0.5f), 5);\n        own = _4058;\n        bool _4063 = (_3834 == 2) && (_4058 < 5);\n        wide = _4063;\n        tries = _4063 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4072 = (_3755 + 2) + (face * 6);\n        int param_15 = _4072;\n        int param_16 = _4072 + 1;\n        int param_17 = _4072 + 3;\n        float4 _4086 = fa_light_texel(param_17);\n        int param_18 = _4072 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4072 + 5;\n        float4 _4095 = fa_light_texel(param_19);\n        float _4107 = _4095.x * max(dot(_4086, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4124 = clamp(dot(n, _4086.xyz), -1.0f, 1.0f);\n        float _4143 = min(sqrt(1.0f - (_4124 * _4124)) / max(abs(dot(n, world - lpos)) / max(dot(_4086, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4146 = _3764.y;\n        float _4148;\n        if (_4146 > 0.0f)\n        {\n            _4148 = _4146;\n        }\n        else\n        {\n            _4148 = 1.5f * _4107;\n        }\n        float4 _4168 = float4(world + (n * (_4148 * _3829)), 1.0f);\n        float _4172 = dot(_4086, _4168);\n        if (_4172 < _4095.y)\n        {\n            return 1.0f;\n        }\n        float2 _4189 = float2(dot(fa_light_texel(param_15), _4168), dot(fa_light_texel(param_16), _4168)) / _4172.xx;\n        uv = _4189;\n        bool _4194 = _4189.x < rect.x;\n        bool _4203;\n        if (!_4194)\n        {\n            _4203 = uv.x > rect.z;\n        }\n        else\n        {\n            _4203 = _4194;\n        }\n        bool _4212;\n        if (!_4203)\n        {\n            _4212 = uv.y < rect.y;\n        }\n        else\n        {\n            _4212 = _4203;\n        }\n        bool _4221;\n        if (!_4212)\n        {\n            _4221 = uv.y > rect.w;\n        }\n        else\n        {\n            _4221 = _4212;\n        }\n        if (_4221)\n        {\n            return 1.0f;\n        }\n        float _4227 = _3764.x;\n        float _4229;\n        if (_4227 > 0.0f)\n        {\n            _4229 = _4227;\n        }\n        else\n        {\n            _4229 = 1.5f * _4107;\n        }\n        z = float4(_4172 - (_4229 * (1.0f + (0.5f * _4143))), _4107, (_4107 * min(_4143, 3.0f)) * 0.5f, 0.0f);\n        planes = _4095.yz;\n    }\n    float s = -1.0f;\n    int _4269;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4301;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3793)\n        {\n            if (wide)\n            {\n                _4269 = min((own + 2), 5);\n            }\n            else\n            {\n                _4269 = own;\n            }\n            int param_20 = _4269;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4290 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4290;\n            if (_4290 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4301 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4301 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3834;\n        float param_37 = _3759.w;\n        float param_38 = _4301;\n        float _4344 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4344 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4344;\n        if (_3793)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4364;\n    if (s < 0.0f)\n    {\n        _4364 = 1.0f;\n    }\n    else\n    {\n        _4364 = lerp(1.0f, s, fade);\n    }\n    return _4364;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5646 = _929_fa_ct_b.w > 0.5f;\n    bool _5652;\n    if (_5646)\n    {\n        _5652 = _929_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5652 = _5646;\n    }\n    bool _5658;\n    if (_5652)\n    {\n        _5658 = _2625_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5658 = _5652;\n    }\n    if (_5658)\n    {\n        int param = (int(_2625_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5670 = fa_light_texel(param);\n        float _5671 = _5670.z;\n        if (_5671 > 0.5f)\n        {\n            traced = true;\n            float _5684 = dot(_929_fa_ct_fwd.xyz, world) + _929_fa_ct_fwd.w;\n            float _5689 = fa_rt_slope;\n            float _5690 = ((0.00200000009499490261077880859375f * _5684) + 0.00999999977648258209228515625f) + _5689;\n            float4 _5696 = float4(world, 1.0f);\n            float _5701 = dot(_929_fa_ct_vpw, _5696);\n            if (_5701 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5718 = float2(dot(_929_fa_ct_vpx, _5696), dot(_929_fa_ct_vpy, _5696)) / _5701.xx;\n                float _5723 = (_5718.x * 0.5f) + 0.5f;\n                float _5727;\n                if (_929_fa_ct_a.y > 0.5f)\n                {\n                    _5727 = (_5718.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5727 = 0.5f - (_5718.y * 0.5f);\n                }\n                bool _5743 = _5723 >= 0.0f;\n                bool _5749;\n                if (_5743)\n                {\n                    _5749 = _5723 < 1.0f;\n                }\n                else\n                {\n                    _5749 = _5743;\n                }\n                bool _5755;\n                if (_5749)\n                {\n                    _5755 = _5727 >= 0.0f;\n                }\n                else\n                {\n                    _5755 = _5749;\n                }\n                bool _5761;\n                if (_5755)\n                {\n                    _5761 = _5727 < 1.0f;\n                }\n                else\n                {\n                    _5761 = _5755;\n                }\n                if (_5761)\n                {\n                    int2 _5768 = int2(_929_fa_ct_a.zw);\n                    int2 _5779 = clamp(int2(float2(_5723, _5727) * _929_fa_ct_a.zw), int2(0, 0), _5768 - int2(1, 1));\n                    bool _5782 = _5671 < 1.5f;\n                    float _5783;\n                    if (_5782)\n                    {\n                        _5783 = 1.0f;\n                    }\n                    else\n                    {\n                        _5783 = (_5671 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5797 = fa_screen_tex.Load(int3(_5779, 0));\n                    bool _5800 = _5797.w > 0.5f;\n                    bool _5810;\n                    if (_5800)\n                    {\n                        _5810 = abs(_5684 - _5797.x) <= _5690;\n                    }\n                    else\n                    {\n                        _5810 = _5800;\n                    }\n                    if (_5810)\n                    {\n                        best = mod(floor(_5797.z / _5783), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5779;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5779 + int2(-1, -1);\n                        int2 param_2 = _5768;\n                        float param_3 = _5684;\n                        float param_4 = _5690;\n                        float param_5 = _5783;\n                        float param_6 = best;\n                        float _5835 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5835;\n                        int2 param_7 = _5779 + int2(0, -1);\n                        int2 param_8 = _5768;\n                        float param_9 = _5684;\n                        float param_10 = _5690;\n                        float param_11 = _5783;\n                        float param_12 = _5835;\n                        float _5849 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5849;\n                        int2 param_13 = _5779 + int2(1, -1);\n                        int2 param_14 = _5768;\n                        float param_15 = _5684;\n                        float param_16 = _5690;\n                        float param_17 = _5783;\n                        float param_18 = _5849;\n                        float _5863 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5863;\n                        int2 param_19 = _5779 + int2(-1, 0);\n                        int2 param_20 = _5768;\n                        float param_21 = _5684;\n                        float param_22 = _5690;\n                        float param_23 = _5783;\n                        float param_24 = _5863;\n                        float _5877 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5877;\n                        int2 param_25 = _5779 + int2(1, 0);\n                        int2 param_26 = _5768;\n                        float param_27 = _5684;\n                        float param_28 = _5690;\n                        float param_29 = _5783;\n                        float param_30 = _5877;\n                        float _5891 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5891;\n                        int2 param_31 = _5779 + int2(-1, 1);\n                        int2 param_32 = _5768;\n                        float param_33 = _5684;\n                        float param_34 = _5690;\n                        float param_35 = _5783;\n                        float param_36 = _5891;\n                        float _5905 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5905;\n                        int2 param_37 = _5779 + int2(0, 1);\n                        int2 param_38 = _5768;\n                        float param_39 = _5684;\n                        float param_40 = _5690;\n                        float param_41 = _5783;\n                        float param_42 = _5905;\n                        float _5919 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5919;\n                        int2 param_43 = _5779 + int2(1, 1);\n                        int2 param_44 = _5768;\n                        float param_45 = _5684;\n                        float param_46 = _5690;\n                        float param_47 = _5783;\n                        float param_48 = _5919;\n                        float _5933 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5933;\n                    }\n                    if ((_929_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _5952 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_5768.x, 0), 0));\n                        float _5956;\n                        if (_5782)\n                        {\n                            _5956 = _5952.y;\n                        }\n                        else\n                        {\n                            float _5964;\n                            if (_5671 < 2.5f)\n                            {\n                                _5964 = _5952.z;\n                            }\n                            else\n                            {\n                                _5964 = _5952.w;\n                            }\n                            _5956 = _5964;\n                        }\n                        if (_5956 < 16777214.0f)\n                        {\n                            float param_49 = _5956;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5983 = !traced;\n    bool _5990;\n    if (!_5983)\n    {\n        _5990 = _929_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5990 = _5983;\n    }\n    if (_5990)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _6003 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _6003;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _8134 = _929_fa_ct_a.x < 0.5f;\n    bool _8141;\n    if (!_8134)\n    {\n        _8141 = _2625_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _8141 = _8134;\n    }\n    if (_8141)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2625_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _8154 = fa_light_texel(param);\n    float _8155 = _8154.y;\n    float len = _8155;\n    if (_8155 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _8165 = _929_fa_stereo_px.x > 0.0f;\n    bool _8173;\n    if (_8165)\n    {\n        _8173 = gl_FragCoord.x >= _929_fa_stereo_px.x;\n    }\n    else\n    {\n        _8173 = _8165;\n    }\n    float4 _8174;\n    if (_8173)\n    {\n        _8174 = _929_fa_camera_pos_r;\n    }\n    else\n    {\n        _8174 = _929_fa_camera_pos;\n    }\n    float _8185 = length(world - _8174.xyz);\n    float _8194 = 1.0f - smoothstep(0.5f * _929_fa_ct_b.x, _929_fa_ct_b.x, _8185);\n    if (_8194 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _8200 = len;\n    float _8203 = min(_8200, 0.89999997615814208984375f * dist);\n    len = _8203;\n    float _8208 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _8185);\n    float _8213 = _8208 + (0.5f * _8203);\n    float3 _8219 = world + (gn * _8208);\n    float _8221 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _8282;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8236 = (float(k) + _8221) * 0.083333335816860198974609375f;\n        float3 _8244 = _8219 + (l * (_8236 * len));\n        float4 _8250 = float4(_8244, 1.0f);\n        float _8255 = dot(_929_fa_ct_vpw, _8250);\n        if (_8255 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _8273 = float2(dot(_929_fa_ct_vpx, _8250), dot(_929_fa_ct_vpy, _8250)) / _8255.xx;\n        float _8277 = _8273.x * 0.5f;\n        float _8278 = _8277 + 0.5f;\n        if (_929_fa_ct_a.y > 0.5f)\n        {\n            _8282 = (_8273.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8282 = 0.5f - (_8273.y * 0.5f);\n        }\n        bool _8298 = _8278 < 0.0f;\n        bool _8305;\n        if (!_8298)\n        {\n            _8305 = _8278 >= 1.0f;\n        }\n        else\n        {\n            _8305 = _8298;\n        }\n        bool _8312;\n        if (!_8305)\n        {\n            _8312 = _8282 < 0.0f;\n        }\n        else\n        {\n            _8312 = _8305;\n        }\n        bool _8319;\n        if (!_8312)\n        {\n            _8319 = _8282 >= 1.0f;\n        }\n        else\n        {\n            _8319 = _8312;\n        }\n        if (_8319)\n        {\n            break;\n        }\n        float4 _8343 = fa_screen_tex.Load(int3(clamp(int2(float2(_8278, _8282) * _929_fa_ct_a.zw), int2(0, 0), int2(_929_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_8343.w < 0.5f)\n        {\n            continue;\n        }\n        float _8361 = (dot(_929_fa_ct_fwd.xyz, _8244) + _929_fa_ct_fwd.w) - _8343.x;\n        if ((_8361 > _8208) && (_8361 < _8213))\n        {\n            occ = max(occ, (1.0f - (_8236 * _8236)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_8278, 0.5f - _8277), min(_8282, 1.0f - _8282))));\n        }\n    }\n    return 1.0f - (occ * _8194);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _9059 = fa_baked_keep(param);\n    if (_9059 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _14997 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _14997;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _9085 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _14999 = _9085.color;\n    float _15000 = _9085.attenuation;\n    float _15001 = _9085.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _9089 = shadow_always || fa_light_is_area;\n    bool _9096;\n    if (!_9089)\n    {\n        _9096 = _2625_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _9096 = _9089;\n    }\n    bool _9105;\n    if (!_9096)\n    {\n        _9105 = dot(seen, _9085.direction) > 0.0f;\n    }\n    else\n    {\n        _9105 = _9096;\n    }\n    bool _9114;\n    if (!_9105)\n    {\n        _9114 = dot(coat, _9085.direction) > 0.0f;\n    }\n    else\n    {\n        _9114 = _9105;\n    }\n    bool _9121;\n    if (_9114)\n    {\n        _9121 = _9085.type == 0;\n    }\n    else\n    {\n        _9121 = _9114;\n    }\n    if (_9121 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _9085.direction;\n        float _9132 = fa_shadow_factor(param_5, param_6);\n        _15001 = _9132;\n        _14999 = (_14999 * _9132) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9149;\n        if (_9114)\n        {\n            _9149 = _9085.type != 0;\n        }\n        else\n        {\n            _9149 = _9114;\n        }\n        bool _9155;\n        if (_9149)\n        {\n            _9155 = _15000 > 0.0f;\n        }\n        else\n        {\n            _9155 = _9149;\n        }\n        if (_9155)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _9085.direction;\n            float _9174 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _15001 = _9174;\n            _14999 = (_14999 * _9174) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9193;\n    if (_9114)\n    {\n        _9193 = _929_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _9193 = _9114;\n    }\n    bool _9199;\n    if (_9193)\n    {\n        _9199 = _15000 > 0.0f;\n    }\n    else\n    {\n        _9199 = _9193;\n    }\n    if (_9199)\n    {\n        float _9206;\n        if (_9085.type == 0)\n        {\n            _9206 = 1000000000.0f;\n        }\n        else\n        {\n            _9206 = _9085._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _9085.direction;\n        float param_18 = _9206;\n        float _9224 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _15001 *= _9224;\n        _14999 *= _9224;\n    }\n    float _9237 = _15000;\n    float _9238 = _9237 * _9059;\n    _15000 = _9238;\n    float3 _9242 = _14999;\n    float3 _9243 = _9242 * _9059;\n    _14999 = _9243;\n    LightSample _15016 = { _9085.direction, _9243, _9238, _15001, _9085._distance, _9085.type };\n    return _15016;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _9314 = v - (n * dot(v, n));\n    float3 t = _9314;\n    float _9318 = dot(_9314, _9314);\n    float l2 = _9318;\n    if (_9318 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _9328;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _9328 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _9328 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _9328;\n        l2 = dot(_9328, _9328);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _9715;\n    if ((j == 0) || (j == 7))\n    {\n        _9715 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9725;\n        if ((j == 3) || (j == 4))\n        {\n            _9725 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9725 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9715 = _9725;\n    }\n    float _9746;\n    if ((j == 1) || (j == 2))\n    {\n        _9746 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9755;\n        if ((j == 5) || (j == 6))\n        {\n            _9755 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9755 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9746 = _9755;\n    }\n    return (pc + (ex * _9715)) + (ey * _9746);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _9363 = dot(a, a);\n    float _9367 = dot(b, b);\n    if ((_9363 < 1.0000000195414813782625560981111e-24f) || (_9367 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9381 = a * rsqrt(_9363);\n    float3 _9386 = b * rsqrt(_9367);\n    float _9390 = dot(_9381, _9386);\n    float _9393 = abs(_9390);\n    float g = (((((((((((0.0416471660137176513671875f * _9393) - 0.1924748718738555908203125f) * _9393) + 0.4179156124591827392578125f) * _9393) - 0.616057217121124267578125f) * _9393) + 0.777722418308258056640625f) * _9393) - 0.999542415142059326171875f) * _9393) + 1.570791721343994140625f;\n    if (_9390 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_9390 * _9390), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_9381, _9386) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _9450 = a.z > 0.0f;\n    bool _9454 = b.z > 0.0f;\n    if (_9450 && _9454)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9450 != _9454)\n        {\n            float3 _9489 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9489.z = 0.0f;\n            if (_9450)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9489;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9489;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _9489;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9489;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _9538 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9564 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9590 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9616 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _9538;\n    float3 param_1 = _9564;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9564;\n    float3 param_7 = _9590;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9590;\n    float3 param_13 = _9616;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9616;\n    float3 param_19 = _9538;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _9784 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _9802;\n    for (int k = 0; k < (2 * _9784); k++)\n    {\n        bool _9799 = k >= _9784;\n        if (_9799)\n        {\n            _9802 = k - _9784;\n        }\n        else\n        {\n            _9802 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9784 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9848 = 2 * _9802;\n            int param_4 = _9848 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9848 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9848 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _9885 = _9799.xxxx;\n        float4 param_16 = float4(_9885.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _9885.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _9885.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _9885.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9896 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9799)\n        {\n            float2 _15336 = sum;\n            _15336.y = _15336.y + _9896;\n            sum = _15336;\n        }\n        else\n        {\n            float2 _15339 = sum;\n            _15339.x = _15339.x + _9896;\n            sum = _15339;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9920 = fa_light_base(param);\n    int param_1 = _9920;\n    int param_2 = _9920 + 1;\n    int param_3 = _9920 + 2;\n    int param_4 = _9920 + 4;\n    float4 _9942 = fa_light_texel(param_4);\n    int param_5 = _9920 + 5;\n    float4 _9947 = fa_light_texel(param_5);\n    int param_6 = _9920 + 6;\n    float4 _9952 = fa_light_texel(param_6);\n    float _9953 = _9952.w;\n    float3 _9958 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9960 = _9953 < 1.5f;\n    bool _9967;\n    if (_9960)\n    {\n        _9967 = dot(normalize(fa_light_texel(param_3).xyz), _9958) >= 0.0f;\n    }\n    else\n    {\n        _9967 = _9960;\n    }\n    if (_9967)\n    {\n        return 0.0f.xxx;\n    }\n    bool _9976 = (_9953 > 0.5f) && _9960;\n    float _9980 = _9976 ? 1.0539000034332275390625f : 1.0f;\n    float3 _9983 = _9942.xyz;\n    float _9985 = _9942.w;\n    float3 _9991 = _9947.xyz;\n    float _9993 = _9947.w;\n    float3 up = _9991 * (_9993 * _9980);\n    float _9999;\n    if (_9976)\n    {\n        _9999 = (3.1415927410125732421875f * _9985) * _9985;\n    }\n    else\n    {\n        _9999 = (4.0f * _9985) * _9993;\n    }\n    if (_9953 > 1.5f)\n    {\n        float3 _10025 = cross(_9983, -_9958);\n        float3 perp = _10025;\n        float _10029 = dot(_10025, _10025);\n        float3 _10032;\n        if (_10029 > 1.0000000133514319600180897396058e-10f)\n        {\n            _10032 = perp * rsqrt(_10029);\n        }\n        else\n        {\n            _10032 = _9991;\n        }\n        perp = _10032;\n        up = _10032 * _9993;\n    }\n    float _10053 = max(_9999, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _10063 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _10063;\n    float3 param_10 = n;\n    float3 param_11 = _9958;\n    float3 param_12 = _10063;\n    float3 param_13 = n;\n    float3 param_14 = _9983 * (_9985 * _9980);\n    float3 param_15 = _10063;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _10094 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _10094;\n    float2 param_21 = _10094 + float2(64.0f, 0.0f);\n    float4 _10104 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9953;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _10116 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10116.x) + (((f0 * _10104.x) + ((f90.xxx - f0) * _10104.y)) * _10116.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_9958, _9958)) + _10053) / _10053) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7745 = 1.0f / alpha;\n    return ((2.0f + _7745) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _7745)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _7780 = max(dot(L.nc, l), 0.0f);\n    float _7786 = max(dot(L.nc, h), 0.0f);\n    float _7795 = ((_7786 * _7786) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _7795) * _7795)) * (0.5f / max(lerp((2.0f * _7780) * L.coat_ndv, _7780 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _7780)) * _7780;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _10153;\n    if (L.sheen_on)\n    {\n        _10153 = L.sheen_scale;\n    }\n    else\n    {\n        _10153 = 1.0f;\n    }\n    float3 result = base * (L.keep * _10153);\n    float3 _10166 = normalize(l + v);\n    int param = li;\n    float3 _10177 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10186 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10166), 0.0f);\n        float param_3 = _10186;\n        float param_4 = ndv;\n        result += ((L.sheen * _10177) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _10186)) * _10186) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _10166;\n        float param_8 = max(dot(v, _10166), 0.0f);\n        result += (_10177 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7648 = tdh / at;\n    float _7652 = bdh / ab;\n    float _7664 = ((_7648 * _7648) + (_7652 * _7652)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _7664) * _7664);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _7848 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _7852 = max(_7848 * 0.25f, 1.0f);\n    float _7874 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7878 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _7874) * pow(sqrt(max(1.0f - (_7874 * _7874), 0.0f)), _7848)) * (_7848 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _7878) * pow(sqrt(max(1.0f - (_7878 * _7878), 0.0f)), _7852)) * (_7852 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7925 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _7938 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8004 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _8004) * _8004);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_7938 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7925);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7938;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_7938 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7925, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _7925));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(int2 p, int2 size, float d)\n{\n    int2 _5304 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5311 = fa_screen_tex.Load(int3(_5304, 0));\n    float _5317 = abs(d - _5311.x);\n    if ((_5311.w > 0.5f) && (_5317 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5317;\n        fa_rt_many_px = _5304;\n    }\n}\n\nfloat3 fa_rt_many(float3 world, float3 diffuse_color, float3 spec_color)\n{\n    float4 _5334 = float4(world, 1.0f);\n    float2 _5353 = float2(dot(_929_fa_ct_vpx, _5334), dot(_929_fa_ct_vpy, _5334)) / max(dot(_929_fa_ct_vpw, _5334), 9.9999997473787516355514526367188e-05f).xx;\n    float _5362;\n    if (_929_fa_ct_a.y > 0.5f)\n    {\n        _5362 = (_5353.y * 0.5f) + 0.5f;\n    }\n    else\n    {\n        _5362 = 0.5f - (_5353.y * 0.5f);\n    }\n    int2 _5380 = int2(_929_fa_ct_a.zw);\n    int2 _5391 = clamp(int2(float2((_5353.x * 0.5f) + 0.5f, _5362) * _929_fa_ct_a.zw), int2(0, 0), _5380 - int2(1, 1));\n    float _5400 = dot(_929_fa_ct_fwd.xyz, world) + _929_fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    int2 param = _5391;\n    int2 param_1 = _5380;\n    float param_2 = _5400;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625f + (0.0040000001899898052215576171875f * _5400)))\n    {\n        int2 param_3 = _5391 + int2(-1, 0);\n        int2 param_4 = _5380;\n        float param_5 = _5400;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        int2 param_6 = _5391 + int2(1, 0);\n        int2 param_7 = _5380;\n        float param_8 = _5400;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        int2 param_9 = _5391 + int2(0, -1);\n        int2 param_10 = _5380;\n        float param_11 = _5400;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        int2 param_12 = _5391 + int2(0, 1);\n        int2 param_13 = _5380;\n        float param_14 = _5400;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        int2 param_15 = _5391 + int2(-1, -1);\n        int2 param_16 = _5380;\n        float param_17 = _5400;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        int2 param_18 = _5391 + int2(1, -1);\n        int2 param_19 = _5380;\n        float param_20 = _5400;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        int2 param_21 = _5391 + int2(-1, 1);\n        int2 param_22 = _5380;\n        float param_23 = _5400;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        int2 param_24 = _5391 + int2(1, 1);\n        int2 param_25 = _5380;\n        float param_26 = _5400;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _5391 + int2(-2, 0);\n        int2 param_28 = _5380;\n        float param_29 = _5400;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        int2 param_30 = _5391 + int2(2, 0);\n        int2 param_31 = _5380;\n        float param_32 = _5400;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        int2 param_33 = _5391 + int2(0, -2);\n        int2 param_34 = _5380;\n        float param_35 = _5400;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        int2 param_36 = _5391 + int2(0, 2);\n        int2 param_37 = _5380;\n        float param_38 = _5400;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        int2 param_39 = _5391 + int2(-2, -2);\n        int2 param_40 = _5380;\n        float param_41 = _5400;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        int2 param_42 = _5391 + int2(2, -2);\n        int2 param_43 = _5380;\n        float param_44 = _5400;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        int2 param_45 = _5391 + int2(-2, 2);\n        int2 param_46 = _5380;\n        float param_47 = _5400;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        int2 param_48 = _5391 + int2(2, 2);\n        int2 param_49 = _5380;\n        float param_50 = _5400;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        int2 param_51 = _5391 + int2(-3, 0);\n        int2 param_52 = _5380;\n        float param_53 = _5400;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        int2 param_54 = _5391 + int2(3, 0);\n        int2 param_55 = _5380;\n        float param_56 = _5400;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        int2 param_57 = _5391 + int2(0, -3);\n        int2 param_58 = _5380;\n        float param_59 = _5400;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        int2 param_60 = _5391 + int2(0, 3);\n        int2 param_61 = _5380;\n        float param_62 = _5400;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int _5614 = _5380.x;\n    return (diffuse_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(2 * _5614, 0), 0)).xyz) + (spec_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(_5614, 0), 0)).yzw);\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6913 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6916 = _6913.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6916 * _6916, exp2((-9.27999973297119140625f) * ndv)) * _6916) + _6913.y)) + _6913.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _6348 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6355 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6362 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6368 = dot(bx.xyz, d);\n    float _6372 = dot(by.xyz, d);\n    float _6376 = dot(bz.xyz, d);\n    float _6382;\n    if (_6368 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6382 = (1.0f - _6348) / _6368;\n    }\n    else\n    {\n        float _6396;\n        if (_6368 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6396 = ((-1.0f) - _6348) / _6368;\n        }\n        else\n        {\n            _6396 = 1000000015047466219876688855040.0f;\n        }\n        _6382 = _6396;\n    }\n    float tx = _6382;\n    float _6413;\n    if (_6372 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6413 = (1.0f - _6355) / _6372;\n    }\n    else\n    {\n        float _6426;\n        if (_6372 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6426 = ((-1.0f) - _6355) / _6372;\n        }\n        else\n        {\n            _6426 = 1000000015047466219876688855040.0f;\n        }\n        _6413 = _6426;\n    }\n    float ty = _6413;\n    float _6442;\n    if (_6376 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6442 = (1.0f - _6362) / _6376;\n    }\n    else\n    {\n        float _6455;\n        if (_6376 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6455 = ((-1.0f) - _6362) / _6376;\n        }\n        else\n        {\n            _6455 = 1000000015047466219876688855040.0f;\n        }\n        _6442 = _6455;\n    }\n    float _6467 = tx;\n    float _6470 = (_6467 > 0.0f) ? _6467 : 1000000015047466219876688855040.0f;\n    tx = _6470;\n    float _6471 = ty;\n    float _6474 = (_6471 > 0.0f) ? _6471 : 1000000015047466219876688855040.0f;\n    ty = _6474;\n    float _6484 = min(_6470, min(_6474, (_6442 > 0.0f) ? _6442 : 1000000015047466219876688855040.0f));\n    if (_6484 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6500 = (fa_world_pos + (d * _6484)) - posw.xyz;\n    float3 _6505;\n    if (dot(_6500, _6500) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6505 = normalize(_6500);\n    }\n    else\n    {\n        _6505 = d;\n    }\n    return _6505;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _6181;\n    if (lv == 0)\n    {\n        _6181 = 0.0f;\n    }\n    else\n    {\n        _6181 = res + 2.0f;\n    }\n    float _6191;\n    if (lv == 0)\n    {\n        _6191 = 0.0f;\n    }\n    else\n    {\n        _6191 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_6181, _6191)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _6237;\n    if (res > 64.5f)\n    {\n        _6237 = 5.0f;\n    }\n    else\n    {\n        _6237 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _6252 = clamp(rough, 0.0f, 1.0f) * (_6237 - 1.0f);\n    int _6259 = int(min(floor(_6252), _6237 - 2.0f));\n    float _6264 = _6252 - float(_6259);\n    float3 param = d;\n    float2 _6268 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6259;\n    float2 param_4 = _6268;\n    float3 _6278 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6264 < 0.00200000009499490261077880859375f)\n    {\n        return _6278;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6259 + 1;\n    float2 param_8 = _6268;\n    return lerp(_6278, fa_probe_level(param_5, param_6, param_7, param_8), _6264.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6531 = (1.0f - _929_fa_rpa_tile.w) - _929_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6535 = _6531 > 0.0005000000237487256526947021484375f;\n    bool _6541;\n    if (_6535)\n    {\n        _6541 = _929_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6541 = _6535;\n    }\n    if (_6541)\n    {\n        float _6547 = rough * rough;\n        float _6576 = 0.60000002384185791015625f * _6547;\n        outc = lerp(lerp(_929_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_929_fa_env_horizon.xyz, _929_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6547)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6576, 0.0500000007450580596923828125f + _6576, d.y).xxx), ((_929_fa_env_sky.xyz + _929_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6547 * 0.60000002384185791015625f).xxx) * _6531;\n    }\n    float4 _6640;\n    float4 _6661;\n    float4 _6675;\n    float4 _6689;\n    float4 _6703;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _929_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6531;\n        bool _6630;\n        if (_6535)\n        {\n            _6630 = _929_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6630 = _6535;\n        }\n        bool run = _6630;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6640 = _929_fa_rpa_tile;\n            }\n            else\n            {\n                _6640 = _929_fa_rpb_tile;\n            }\n            origin = _6640.xy;\n            res = _6640.z;\n            wgt = _6640.w;\n            run = _6640.w > 0.0f;\n            if (t == 1)\n            {\n                _6661 = _929_fa_rpa_pos;\n            }\n            else\n            {\n                _6661 = _929_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6675 = _929_fa_rpa_bx;\n            }\n            else\n            {\n                _6675 = _929_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6689 = _929_fa_rpa_by;\n            }\n            else\n            {\n                _6689 = _929_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6703 = _929_fa_rpa_bz;\n            }\n            else\n            {\n                _6703 = _929_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6661;\n                float4 param_2 = _6675;\n                float4 param_3 = _6689;\n                float4 param_4 = _6703;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _7468 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7468, _7468) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_7468), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _7496;\n            if (L.aniso >= 0.0f)\n            {\n                _7496 = L.b;\n            }\n            else\n            {\n                _7496 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_7496, v), _7496), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7527 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7527.x) + (L.f90.xxx * _7527.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7597 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7597.x) + _7597.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(float3 n, float roughness)\n{\n    float _13255 = fa_pv_cover * smoothstep(0.20000000298023223876953125f, 0.699999988079071044921875f, roughness);\n    if (!(_13255 > 0.0f))\n    {\n        return 1.0f;\n    }\n    float3 param = n;\n    return lerp(1.0f, clamp((dot(fa_pv_light, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) / fa_pv_cover) / max(dot(fa_ambient_light(param), float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f), _13255);\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_929_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_929_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _8464 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _8468 = fa_xm_origin(param_1);\n    float2 _8474 = (uv * _8464) - 0.5f.xx;\n    float2 _8477 = frac(_8474);\n    float2 _8480 = floor(_8474);\n    float2 param_2 = _8464;\n    float2 param_3 = _8468;\n    float2 param_4 = _8480;\n    float2 param_5 = _8464;\n    float2 param_6 = _8468;\n    float2 param_7 = _8480 + float2(1.0f, 0.0f);\n    float2 param_8 = _8464;\n    float2 param_9 = _8468;\n    float2 param_10 = _8480 + float2(0.0f, 1.0f);\n    float2 param_11 = _8464;\n    float2 param_12 = _8468;\n    float2 param_13 = _8480 + 1.0f.xx;\n    float3 _8522 = _8477.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8522), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8522), _8477.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _8541 = max(_929_fa_tr_b.w - 1.0f, 0.0f);\n    float _8545 = clamp(lod, 0.0f, _8541);\n    int _8549 = int(floor(_8545));\n    int param = _8549;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _8559 = float(_8549);\n    float _8560 = _8545 - _8559;\n    bool _8562 = _8560 > 0.001000000047497451305389404296875f;\n    bool _8569;\n    if (_8562)\n    {\n        _8569 = _8559 < _8541;\n    }\n    else\n    {\n        _8569 = _8562;\n    }\n    if (_8569)\n    {\n        int param_2 = _8549 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _8560.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _8595 = fa_env_brdf(param, param_1);\n    float3 _8619 = ((1.0f.xxx - clamp((f0 * _8595.x) + (f90.xxx * _8595.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _8619;\n    float _8625 = max(s.thickness, 0.0f);\n    bool _8630 = _8625 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _8630)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _8625);\n    }\n    bool _8655 = _929_fa_tr_a.w > 1.5f;\n    bool _8661;\n    if (_8655)\n    {\n        _8661 = _929_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _8661 = _8655;\n    }\n    bool _8668;\n    if (!_8661)\n    {\n        _8668 = _929_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _8668 = _8661;\n    }\n    if (_8668)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _8683 = float4(fa_world_pos, 1.0f);\n    float _8688 = dot(_929_fa_ct_vpw, _8683);\n    float2 uv0 = 0.5f.xx;\n    if (_8688 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _8706 = float2(dot(_929_fa_ct_vpx, _8683), dot(_929_fa_ct_vpy, _8683)) / _8688.xx;\n        float _8714;\n        if (_929_fa_ct_a.y > 0.5f)\n        {\n            _8714 = (_8706.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8714 = 0.5f - (_8706.y * 0.5f);\n        }\n        uv0 = float2((_8706.x * 0.5f) + 0.5f, _8714);\n    }\n    if (_929_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _8735 = fa_xm_size(param_2);\n        float2 _8743 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _8735);\n        if (fa_screen_tex.Load(int3(int2(_8743), 0)).w > 0.5f)\n        {\n            int _8763 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8785 = abs(dx) > _8763;\n                    bool _8793;\n                    if (!_8785)\n                    {\n                        _8793 = abs(dy) > _8763;\n                    }\n                    else\n                    {\n                        _8793 = _8785;\n                    }\n                    if (_8793)\n                    {\n                        continue;\n                    }\n                    float4 _8814 = fa_screen_tex.Load(int3(int2(clamp(_8743 + float2(float(dx), float(dy)), 0.0f.xx, _8735 - 1.0f.xx)), 0));\n                    if (_8814.w > 0.5f)\n                    {\n                        acc += _8814.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _8619 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_8630)\n    {\n        float4 _8862 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _8625), 1.0f);\n        float _8867 = dot(_929_fa_ct_vpw, _8862);\n        uv = 0.5f.xx;\n        if (_8867 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _8884 = float2(dot(_929_fa_ct_vpx, _8862), dot(_929_fa_ct_vpy, _8862)) / _8867.xx;\n            float _8892;\n            if (_929_fa_ct_a.y > 0.5f)\n            {\n                _8892 = (_8884.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _8892 = 0.5f - (_8884.y * 0.5f);\n            }\n            uv = float2((_8884.x * 0.5f) + 0.5f, _8892);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_929_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2625_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2625_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4908 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4911;\n            if (_4908 == 0)\n            {\n                _4911 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4919;\n                if (_4908 == 1)\n                {\n                    _4919 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4927;\n                    if (_4908 == 2)\n                    {\n                        _4927 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4935;\n                        if (_4908 == 3)\n                        {\n                            _4935 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4945 = (_4908 == 4).xxx;\n                            _4935 = float3(_4945.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4945.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4945.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4927 = _4935;\n                    }\n                    _4919 = _4927;\n                }\n                _4911 = _4919;\n            }\n            paint = lerp(_4911, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4967 = int(_2625_fa_shadow_cfg.x + 0.5f);\n    float _4977 = dot(world - _2625_fa_shadow_eye.xyz, _2625_fa_shadow_fwd.xyz);\n    float3 tint_1 = 0.3499999940395355224609375f.xxx;\n    bool _4980 = _4967 > 0;\n    bool _4989;\n    if (_4980)\n    {\n        int param = _4967 - 1;\n        _4989 = _4977 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4989 = _4980;\n    }\n    if (_4989)\n    {\n        tint_1 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4993 = _4967 > 1;\n        bool _5000;\n        if (_4993)\n        {\n            _5000 = _4977 > _2625_fa_shadow_split.x;\n        }\n        else\n        {\n            _5000 = _4993;\n        }\n        if (_5000)\n        {\n            tint_1 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _5004 = _4967 > 2;\n        bool _5011;\n        if (_5004)\n        {\n            _5011 = _4977 > _2625_fa_shadow_split.y;\n        }\n        else\n        {\n            _5011 = _5004;\n        }\n        if (_5011)\n        {\n            tint_1 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _5015 = _4967 > 3;\n        bool _5022;\n        if (_5015)\n        {\n            _5022 = _4977 > _2625_fa_shadow_split.z;\n        }\n        else\n        {\n            _5022 = _5015;\n        }\n        if (_5022)\n        {\n            tint_1 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint_1, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_929_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _13307 = int(fa_pv_info.x + 0.5f);\n    float3 _13311;\n    if (_13307 == 0)\n    {\n        _13311 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _13318;\n        if (_13307 == 1)\n        {\n            _13318 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _13328 = (_13307 == 2).xxx;\n            _13318 = float3(_13328.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _13328.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _13328.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _13311 = _13318;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _13311 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _10338 = int2(frag) & int2(3, 3);\n    int _10341 = _10338.x;\n    int _10344 = _10338.y;\n    int _10345 = _10344 & 1;\n    int _10358 = _10344 >> 1;\n    return (float((4 * ((2 * ((_10341 & 1) ^ _10345)) + _10345)) + ((2 * ((_10341 >> 1) ^ _10358)) + _10358)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _10381 = _929_fa_retro.z > 0.5f;\n    if (_10381)\n    {\n        float3 param = c;\n        float3 _10386 = fa_linear_to_srgb(param);\n        c = _10386;\n    }\n    float _10391 = exp2(_929_fa_retro.x) - 1.0f;\n    float _10396;\n    if (_929_fa_retro.y > 0.5f)\n    {\n        float _10406;\n        if (gl_FragCoord.x >= _929_fa_stereo_px.x)\n        {\n            _10406 = _929_fa_stereo_px.x;\n        }\n        else\n        {\n            _10406 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_10406, 0.0f);\n        _10396 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10396 = 0.5f;\n    }\n    c = floor((c * _10391) + _10396.xxx) / _10391.xxx;\n    if (_10381)\n    {\n        float3 param_2 = c;\n        float3 _10436 = fa_srgb_to_linear(param_2);\n        c = _10436;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _14520 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _14520 = -_14520;\n    }\n    float2 param = fa_uv;\n    float2 _13560 = fa_retro_uv(param);\n    bool _13567 = _929_fa_stereo_px.x > 0.0f;\n    bool _13575;\n    if (_13567)\n    {\n        _13575 = gl_FragCoord.x >= _929_fa_stereo_px.x;\n    }\n    else\n    {\n        _13575 = _13567;\n    }\n    float4 _13576;\n    if (_13575)\n    {\n        _13576 = _929_fa_camera_pos_r;\n    }\n    else\n    {\n        _13576 = _929_fa_camera_pos;\n    }\n    float3 _13588 = normalize(_13576.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _14533 = { fa_world_pos, _14520, fa_world_tangent, _13560, fa_vertex_color, _13588, gl_FrontFacing };\n    SurfaceInput param_2 = _14533;\n    Surface _13596 = fa_standard_surface(param_2);\n    float3 _14551 = _13596.albedo;\n    float _14552 = _13596.alpha;\n    float3 _14553 = _13596.normal;\n    float _14554 = _13596.metallic;\n    float _14555 = _13596.roughness;\n    float _14556 = _13596.occlusion;\n    float3 _14557 = _13596.emission;\n    float _14558 = _13596.clearcoat;\n    float _14559 = _13596.clearcoat_roughness;\n    float3 _14560 = _13596.sheen_color;\n    float _14561 = _13596.sheen_roughness;\n    float _14562 = _13596.anisotropy;\n    float _14563 = _13596.anisotropy_rotation;\n    float _14564 = _13596.specular;\n    float _14565 = _13596.ior;\n    float3 _14566 = _13596.specular_color;\n    float _14567 = _13596.transmission;\n    float _14568 = _13596.thickness;\n    float3 _14569 = _13596.attenuation_color;\n    float _14570 = _13596.attenuation_distance;\n    float _14571 = _13596.hair;\n    float _14572 = _13596.hair_shift;\n    float _14573 = _13596.hair_secondary_shift;\n    float3 _14574 = _13596.hair_secondary_color;\n    float _14575 = _13596.hair_wrap;\n    float2 _14576 = _13596.hair_flow;\n    SurfaceInput _14541 = { fa_world_pos, _14520, fa_world_tangent, _13560, fa_vertex_color, _13588, gl_FrontFacing };\n    SurfaceInput param_3 = _14541;\n    Surface param_4 = _13596;\n    surface(param_3, param_4);\n    _14551 = param_4.albedo;\n    _14552 = param_4.alpha;\n    _14553 = param_4.normal;\n    _14554 = param_4.metallic;\n    _14555 = param_4.roughness;\n    _14556 = param_4.occlusion;\n    _14557 = param_4.emission;\n    _14558 = param_4.clearcoat;\n    _14559 = param_4.clearcoat_roughness;\n    _14560 = param_4.sheen_color;\n    _14561 = param_4.sheen_roughness;\n    _14562 = param_4.anisotropy;\n    _14563 = param_4.anisotropy_rotation;\n    _14564 = param_4.specular;\n    _14565 = param_4.ior;\n    _14566 = param_4.specular_color;\n    _14567 = param_4.transmission;\n    _14568 = param_4.thickness;\n    _14569 = param_4.attenuation_color;\n    _14570 = param_4.attenuation_distance;\n    _14571 = param_4.hair;\n    _14572 = param_4.hair_shift;\n    _14573 = param_4.hair_secondary_shift;\n    _14574 = param_4.hair_secondary_color;\n    _14575 = param_4.hair_wrap;\n    _14576 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _14520;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _14551 = param_7;\n    _14553 = param_8;\n    if (_929_fa_emissive.w < 0.5f)\n    {\n        Surface _14682 = { _14551, _14552, _14553, _14554, _14555, _14556, _14557, _14558, _14559, _14560, _14561, _14562, _14563, _14564, _14565, _14566, _14567, _14568, _14569, _14570, _14571, _14572, _14573, _14574, _14575, _14576 };\n        Surface param_9 = _14682;\n        float3 param_10 = _14520;\n        fa_apply_weather(param_9, param_10);\n        _14551 = param_9.albedo;\n        _14552 = param_9.alpha;\n        _14553 = param_9.normal;\n        _14554 = param_9.metallic;\n        _14555 = param_9.roughness;\n        _14556 = param_9.occlusion;\n        _14557 = param_9.emission;\n        _14558 = param_9.clearcoat;\n        _14559 = param_9.clearcoat_roughness;\n        _14560 = param_9.sheen_color;\n        _14561 = param_9.sheen_roughness;\n        _14562 = param_9.anisotropy;\n        _14563 = param_9.anisotropy_rotation;\n        _14564 = param_9.specular;\n        _14565 = param_9.ior;\n        _14566 = param_9.specular_color;\n        _14567 = param_9.transmission;\n        _14568 = param_9.thickness;\n        _14569 = param_9.attenuation_color;\n        _14570 = param_9.attenuation_distance;\n        _14571 = param_9.hair;\n        _14572 = param_9.hair_shift;\n        _14573 = param_9.hair_secondary_shift;\n        _14574 = param_9.hair_secondary_color;\n        _14575 = param_9.hair_wrap;\n        _14576 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_929_fa_emissive.w > 0.5f)\n    {\n        result = _14551;\n    }\n    else\n    {\n        float3 _13648 = normalize(_14553);\n        bool _13654 = _929_fa_pv.y > 0.5f;\n        bool _13660;\n        if (_13654)\n        {\n            _13660 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _13660 = _13654;\n        }\n        if (_13660)\n        {\n            float3 param_11 = _13648;\n            float3 param_12 = _13588;\n            fa_pv_apply(param_11, param_12);\n        }\n        float _13671 = clamp(_14554, 0.0f, 1.0f);\n        float _13675 = clamp(_14555, 0.0500000007450580596923828125f, 1.0f);\n        float _13679 = _13675 * _13675;\n        float _13683 = _13679 * _13679;\n        float _13688 = max(dot(_13648, _13588), 9.9999997473787516355514526367188e-05f);\n        float _13694 = 1.0f - _13671;\n        float _13695 = clamp(_14567, 0.0f, 1.0f) * _13694;\n        float3 _13704 = (_14551 * _13694) * (1.0f - _13695);\n        float3 _13711 = lerp(0.039999999105930328369140625f.xxx, _14551, _13671.xxx);\n        float3 f0 = _13711;\n        SurfaceInput _14549 = { fa_world_pos, _14520, fa_world_tangent, _13560, fa_vertex_color, _13588, gl_FrontFacing };\n        SurfaceInput param_13 = _14549;\n        Surface _14735 = { _14551, _14552, _14553, _14554, _14555, _14556, _14557, _14558, _14559, _14560, _14561, _14562, _14563, _14564, _14565, _14566, _14567, _14568, _14569, _14570, _14571, _14572, _14573, _14574, _14575, _14576 };\n        Surface param_14 = _14735;\n        float3 param_15 = _13648;\n        float3 param_16 = _13588;\n        float param_17 = _13671;\n        float param_18 = _13675;\n        float3 param_19 = _13711;\n        FaLayers _13727 = fa_layers_setup(param_13, param_14, param_15, param_16, param_17, param_18, param_19);\n        f0 = param_19;\n        float3 param_20 = _13648;\n        float3 lit = (fa_indirect_diffuse(param_20) * _13704) * _14556;\n        if (_13727.on)\n        {\n            lit *= _13727.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_929_fa_gi_px.z > 1.5f)\n        {\n            count = fa_cl_ndir;\n        }\n        float3 _13825;\n        float _13896;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_21 = ln;\n            int _13768 = fa_cl_light(param_21);\n            int param_22 = _13768;\n            if (fa_baked_keep(param_22) <= 0.0f)\n            {\n                continue;\n            }\n            bool _13782 = (_929_fa_gi_px.z > 0.5f) && (ln >= fa_cl_ndir);\n            bool _13789;\n            if (_13782)\n            {\n                int param_23 = _13768;\n                _13789 = !fa_light_looped(param_23);\n            }\n            else\n            {\n                _13789 = _13782;\n            }\n            if (_13789)\n            {\n                continue;\n            }\n            float3 sgn = _14520;\n            bool _13798 = _929_fa_leaf_a.x > 0.0f;\n            bool _13805;\n            if (_13798)\n            {\n                int param_24 = _13768;\n                _13805 = fa_light_type(param_24) < 2.5f;\n            }\n            else\n            {\n                _13805 = _13798;\n            }\n            if (_13805)\n            {\n                int param_25 = _13768;\n                float3 param_26 = fa_world_pos;\n                float3 param_27 = _14520;\n                sgn = fa_leaf_shadow_normal(param_25, param_26, param_27);\n            }\n            bool _13824;\n            if (_13727.on)\n            {\n                _13824 = _13727.coat > 0.0f;\n            }\n            else\n            {\n                _13824 = _13727.on;\n            }\n            if (_13824)\n            {\n                _13825 = _13727.nc;\n            }\n            else\n            {\n                _13825 = _13648;\n            }\n            bool _13845;\n            if (!_13798)\n            {\n                _13845 = _13727.on && _13727.hair_on;\n            }\n            else\n            {\n                _13845 = _13798;\n            }\n            int param_28 = _13768;\n            float3 param_29 = fa_world_pos;\n            float3 param_30 = sgn;\n            float3 param_31 = _13648;\n            float3 param_32 = _13825;\n            bool param_33 = _13845;\n            LightSample _13860 = fa_light_shadowed(param_28, param_29, param_30, param_31, param_32, param_33);\n            float _13867 = dot(_13648, _13860.direction);\n            float _13868 = max(_13867, 0.0f);\n            float _13874 = _13860.attenuation * _13860.shadow;\n            float3 _13879 = normalize(_13860.direction + _13588);\n            float _13884 = max(dot(_13648, _13879), 0.0f);\n            float _13889 = max(dot(_13588, _13879), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_13727.on)\n                {\n                    _13896 = _13727.f90;\n                }\n                else\n                {\n                    _13896 = 1.0f;\n                }\n                int param_34 = _13768;\n                float3 param_35 = fa_world_pos;\n                float3 param_36 = _13648;\n                float3 param_37 = _13588;\n                float3 param_38 = _13704;\n                float3 param_39 = f0;\n                float param_40 = _13896;\n                float param_41 = _13675;\n                float param_42 = _13688;\n                float param_43 = _13874;\n                float3 area = fa_area_shade(param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43);\n                if (_13727.on)\n                {\n                    FaLayers param_44 = _13727;\n                    float3 param_45 = area;\n                    int param_46 = _13768;\n                    float3 param_47 = _13648;\n                    float3 param_48 = _13588;\n                    float3 param_49 = _13860.direction;\n                    float param_50 = _13688;\n                    float param_51 = _13874;\n                    area = fa_area_layers(param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_13727.on)\n                {\n                    FaLayers param_52 = _13727;\n                    float3 param_53 = _13704;\n                    float3 param_54 = f0;\n                    float3 param_55 = _13648;\n                    float3 param_56 = _13588;\n                    float3 param_57 = _13860.direction;\n                    float3 param_58 = _13879;\n                    float param_59 = _13868;\n                    float param_60 = _13688;\n                    float param_61 = _13884;\n                    float param_62 = _13889;\n                    float param_63 = _13679;\n                    float param_64 = _13683;\n                    int param_65 = _13768;\n                    lit += (fa_layers_light(param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64) * ((fa_light_rgb(param_65) * fa_light_tint) * _13874));\n                }\n                else\n                {\n                    float _14000 = ((_13884 * _13884) * (_13683 - 1.0f)) + 1.0f;\n                    int param_66 = _13768;\n                    lit += (((_13704 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _13889, 5.0f))) * (((_13683 / ((3.1415927410125732421875f * _14000) * _14000)) * (0.5f / max(lerp((2.0f * _13868) * _13688, _13868 + _13688, _13679), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _13868))) * (fa_light_rgb(param_66) * fa_light_tint)) * (_13868 * _13874));\n                }\n            }\n            if (_13798 && (!fa_light_is_area))\n            {\n                float _14068 = clamp(-_13867, 0.0f, 1.0f);\n                if (_14068 > 0.0f)\n                {\n                    int param_67 = _13768;\n                    lit += (((_13704 * _929_fa_leaf_b.xyz) * (fa_light_rgb(param_67) * fa_light_tint)) * (((_13874 * _14068) * pow(clamp(dot(_13588, -_13860.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _929_fa_leaf_a.y)) * _929_fa_leaf_a.x));\n                }\n            }\n        }\n        if (_929_fa_gi_px.z > 0.5f)\n        {\n            float3 param_68 = fa_world_pos;\n            float3 param_69 = _13704;\n            float3 param_70 = max(f0, 0.039999999105930328369140625f.xxx);\n            float3 _14120 = fa_rt_many(param_68, param_69, param_70);\n            lit += _14120;\n        }\n        FaLayers param_71 = _13727;\n        float3 param_72 = _13648;\n        float3 param_73 = _13588;\n        float3 param_74 = f0;\n        float param_75 = _13675;\n        float param_76 = _14556;\n        float3 param_77 = _13648;\n        float param_78 = _13675;\n        lit += (fa_layers_ibl(param_71, param_72, param_73, param_74, param_75, param_76) * fa_pv_reflect(param_77, param_78));\n        if (_13695 > 0.0f)\n        {\n            float _14151;\n            if (_13727.on)\n            {\n                _14151 = _13727.f90;\n            }\n            else\n            {\n                _14151 = 1.0f;\n            }\n            float _14159;\n            if (_13727.on)\n            {\n                _14159 = _13727.base_scale;\n            }\n            else\n            {\n                _14159 = 1.0f;\n            }\n            Surface _14762 = { _14551, _14552, _14553, _14554, _14555, _14556, _14557, _14558, _14559, _14560, _14561, _14562, _14563, _14564, _14565, _14566, _14567, _14568, _14569, _14570, _14571, _14572, _14573, _14574, _14575, _14576 };\n            Surface param_79 = _14762;\n            float3 param_80 = _13648;\n            float3 param_81 = _13588;\n            float param_82 = _13675;\n            float3 param_83 = f0;\n            float param_84 = _14151;\n            float param_85 = _14159;\n            float param_86 = _13695;\n            float param_87 = fa_tr_blend;\n            float3 _14183 = fa_transmitted(param_79, param_80, param_81, param_82, param_83, param_84, param_85, param_86, param_87);\n            fa_tr_blend = param_87;\n            lit += _14183;\n        }\n        result = lit;\n    }\n    float3 _14190 = result;\n    float3 _14191 = _14190 + _14557;\n    result = _14191;\n    float3 param_88 = _14191;\n    float3 param_89 = fa_world_pos;\n    float3 _14197 = fa_shadow_debug(param_88, param_89);\n    result = _14197;\n    float3 param_90 = _14197;\n    result = fa_pv_debug(param_90);\n    bool _14203 = _929_fa_fog.w > 0.0f;\n    bool _14210;\n    if (!_14203)\n    {\n        _14210 = _929_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _14210 = _14203;\n    }\n    if (_14210)\n    {\n        bool _14226;\n        if (_13567)\n        {\n            _14226 = gl_FragCoord.x >= _929_fa_stereo_px.x;\n        }\n        else\n        {\n            _14226 = _13567;\n        }\n        float4 _14227;\n        if (_14226)\n        {\n            _14227 = _929_fa_camera_pos_r;\n        }\n        else\n        {\n            _14227 = _929_fa_camera_pos;\n        }\n        float3 _14237 = fa_world_pos - _14227.xyz;\n        float _14243 = dot(_14237, _929_fa_fog_c.xyz);\n        bool _14247 = _929_fa_fog_c.w > 0.5f;\n        float _14248;\n        if (_14247)\n        {\n            _14248 = _14243;\n        }\n        else\n        {\n            _14248 = length(_14237);\n        }\n        float _14260 = _14248 - _929_fa_fog_b.x;\n        if (_14260 > 0.0f)\n        {\n            float _14269 = _929_fa_fog.w * _14260;\n            float tau = _14269 * _14269;\n            if (_929_fa_fog_b.y > 0.0f)\n            {\n                float _14285;\n                if (_14247)\n                {\n                    _14285 = fa_world_pos.y - (_929_fa_fog_c.y * _14243);\n                }\n                else\n                {\n                    bool _14305;\n                    if (_13567)\n                    {\n                        _14305 = gl_FragCoord.x >= _929_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _14305 = _13567;\n                    }\n                    float4 _14306;\n                    if (_14305)\n                    {\n                        _14306 = _929_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _14306 = _929_fa_camera_pos;\n                    }\n                    _14285 = _14306.y;\n                }\n                float _14325 = lerp(_14285, fa_world_pos.y, clamp(_929_fa_fog_b.x / _14248, 0.0f, 1.0f));\n                float _14329 = fa_world_pos.y - _14325;\n                float _14334 = _14325 - _929_fa_fog_b.z;\n                float _14339 = fa_world_pos.y - _929_fa_fog_b.z;\n                bool _14342 = _14334 <= 0.0f;\n                bool _14343 = !_14342;\n                bool _14349;\n                if (_14343)\n                {\n                    _14349 = _929_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _14349 = _14342;\n                }\n                float _14350;\n                if (_14349)\n                {\n                    _14350 = _929_fa_fog_b.y;\n                }\n                else\n                {\n                    _14350 = _929_fa_fog_b.y * exp(-min(_929_fa_fog_b.w * _14334, 80.0f));\n                }\n                bool _14377;\n                if (_14343)\n                {\n                    _14377 = _929_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _14377 = _14342;\n                }\n                float _14378;\n                if (_14377)\n                {\n                    _14378 = _929_fa_fog_b.y * _14334;\n                }\n                else\n                {\n                    _14378 = (_929_fa_fog_b.y * (1.0f - exp(-min(_929_fa_fog_b.w * _14334, 80.0f)))) / _929_fa_fog_b.w;\n                }\n                bool _14403 = _14339 <= 0.0f;\n                bool _14410;\n                if (!_14403)\n                {\n                    _14410 = _929_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _14410 = _14403;\n                }\n                float _14411;\n                if (_14410)\n                {\n                    _14411 = _929_fa_fog_b.y * _14339;\n                }\n                else\n                {\n                    _14411 = (_929_fa_fog_b.y * (1.0f - exp(-min(_929_fa_fog_b.w * _14339, 80.0f)))) / _929_fa_fog_b.w;\n                }\n                float _14438;\n                if (abs(_14329) < 0.001000000047497451305389404296875f)\n                {\n                    _14438 = _14350;\n                }\n                else\n                {\n                    _14438 = (_14411 - _14378) / _14329;\n                }\n                tau += (_14260 * max(_14438, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_929_fa_retro.w > 0.5f)\n            {\n                f = clamp((_14248 - _929_fa_retro_b.x) / max(_929_fa_retro_b.y - _929_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _929_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _14491 = 1.0f - fa_tr_blend;\n        result /= _14491.xxx;\n        _14552 *= _14491;\n    }\n    if (_929_fa_retro.x > 0.0f)\n    {\n        float3 param_91 = result;\n        float3 _14508 = fa_retro_depth(param_91);\n        result = _14508;\n    }\n    fa_frag_color = float4(result, _14552);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_929",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2625",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10254",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_929",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2625",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10254",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_929",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2625",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10254",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_929",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2625",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10254",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _157_boost : packoffset(c0);\n    float _157_fa_pad0 : packoffset(c0.y);\n    float _157_fa_pad1 : packoffset(c0.z);\n    float _157_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _242_fa_camera_pos : packoffset(c0);\n    float4 _242_fa_ambient : packoffset(c1);\n    float4 _242_fa_base_color : packoffset(c2);\n    float4 _242_fa_emissive : packoffset(c3);\n    float4 _242_fa_model_emissive : packoffset(c4);\n    float4 _242_fa_pbr : packoffset(c5);\n    float4 _242_fa_maps : packoffset(c6);\n    float4 _242_fa_fog : packoffset(c7);\n    float4 _242_fa_fog_b : packoffset(c8);\n    float4 _242_fa_fog_c : packoffset(c9);\n    float4 _242_fa_counts : packoffset(c10);\n    float4 _242_fa_env_sky : packoffset(c11);\n    float4 _242_fa_env_horizon : packoffset(c12);\n    float4 _242_fa_time : packoffset(c13);\n    float4 _242_fa_cl_vpx : packoffset(c14);\n    float4 _242_fa_cl_vpy : packoffset(c15);\n    float4 _242_fa_cl_vpw : packoffset(c16);\n    float4 _242_fa_cl_fwd : packoffset(c17);\n    float4 _242_fa_cl_grid : packoffset(c18);\n    float4 _242_fa_cl_info : packoffset(c19);\n    float4 _242_fa_layers_a : packoffset(c20);\n    float4 _242_fa_layers_b : packoffset(c21);\n    float4 _242_fa_layers_c : packoffset(c22);\n    float4 _242_fa_layers_d : packoffset(c23);\n    float4 _242_fa_ct_a : packoffset(c24);\n    float4 _242_fa_ct_b : packoffset(c25);\n    float4 _242_fa_ct_vpx : packoffset(c26);\n    float4 _242_fa_ct_vpy : packoffset(c27);\n    float4 _242_fa_ct_vpw : packoffset(c28);\n    float4 _242_fa_ct_fwd : packoffset(c29);\n    float4 _242_fa_tr_a : packoffset(c30);\n    float4 _242_fa_tr_b : packoffset(c31);\n    float4 _242_fa_probe_sh[9] : packoffset(c32);\n    float4 _242_fa_atlas : packoffset(c41);\n    float4 _242_fa_rpa_tile : packoffset(c42);\n    float4 _242_fa_rpa_pos : packoffset(c43);\n    float4 _242_fa_rpa_bx : packoffset(c44);\n    float4 _242_fa_rpa_by : packoffset(c45);\n    float4 _242_fa_rpa_bz : packoffset(c46);\n    float4 _242_fa_rpb_tile : packoffset(c47);\n    float4 _242_fa_rpb_pos : packoffset(c48);\n    float4 _242_fa_rpb_bx : packoffset(c49);\n    float4 _242_fa_rpb_by : packoffset(c50);\n    float4 _242_fa_rpb_bz : packoffset(c51);\n    float4 _242_fa_gi : packoffset(c52);\n    float4 _242_fa_gi_px : packoffset(c53);\n    float4 _242_fa_pv : packoffset(c54);\n    float4 _242_fa_retro : packoffset(c55);\n    float4 _242_fa_retro_b : packoffset(c56);\n    float4 _242_fa_layers_e : packoffset(c57);\n    float4 _242_fa_layers_f : packoffset(c58);\n    float4 _242_fa_leaf_a : packoffset(c59);\n    float4 _242_fa_leaf_b : packoffset(c60);\n    float4 _242_fa_weather : packoffset(c61);\n    float4 _242_fa_weather2 : packoffset(c62);\n    float4 _242_fa_weather3 : packoffset(c63);\n    float4 _242_fa_weather4 : packoffset(c64);\n    float4 _242_fa_camera_pos_r : packoffset(c65);\n    float4 _242_fa_stereo_px : packoffset(c66);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float fa_pre_depth : TEXCOORD7;\n    float3 fa_pre_r0 : TEXCOORD8;\n    float3 fa_pre_r1 : TEXCOORD9;\n    float3 fa_pre_r2 : TEXCOORD10;\n    float3 fa_vel_cur : TEXCOORD11;\n    float3 fa_vel_prev : TEXCOORD12;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\nstatic float raise;\nstatic float4 tint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _247;\n    if (_242_fa_retro_b.z > 0.5f)\n    {\n        _247 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _247 = uv;\n    }\n    return _247;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _225 = fa_linear_to_srgb(param);\n        c = _225;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _234 = fa_srgb_to_linear(param_1);\n            c = _234;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _79;\n    if (i.front_facing)\n    {\n        _79 = i.world_normal;\n    }\n    else\n    {\n        _79 = -i.world_normal;\n    }\n    float3 _103 = normalize(i.world_tangent.xyz - (_79 * dot(_79, i.world_tangent.xyz)));\n    float3 _131 = normalize(((_103 * m.x) + ((cross(_79, _103) * i.world_tangent.w) * m.y)) + (_79 * m.z));\n    float3 _134;\n    if (i.front_facing)\n    {\n        _134 = _131;\n    }\n    else\n    {\n        _134 = -_131;\n    }\n    return _134;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _242_fa_env_horizon.w);\n    float param = _242_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _299 = fa_tex_fix(param_2, param_3);\n    float4 _1010 = base_t;\n    _1010.x = _299.x;\n    _1010.y = _299.y;\n    _1010.z = _299.z;\n    base_t = _1010;\n    float4 _315 = (_1010 * _242_fa_base_color) * i.vertex_color;\n    float3 _953 = i.world_normal;\n    float2 _976 = 0.0f.xx;\n    if (_242_fa_maps.z > 0.5f)\n    {\n        float param_4 = _242_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _242_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _353 = fa_tex_fix(param_6, param_7);\n        float3 m = (_353 * 2.0f) - 1.0f.xxx;\n        bool _361 = _242_fa_layers_f.w > 0.5f;\n        bool _368;\n        if (_361)\n        {\n            _368 = _242_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _368 = _361;\n        }\n        if (_368)\n        {\n            _976 = m.xy;\n        }\n        else\n        {\n            float3 _377 = m;\n            float2 _379 = _377.xy * _242_fa_maps.x;\n            float3 _1018 = _377;\n            _1018.x = _379.x;\n            _1018.y = _379.y;\n            m = _1018;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1018;\n            _953 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _242_fa_env_horizon.w);\n    float param_10 = _242_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _410 = fa_tex_fix(param_12, param_13);\n    float4 _1021 = mrt;\n    _1021.x = _410.x;\n    _1021.y = _410.y;\n    _1021.z = _410.z;\n    mrt = _1021;\n    float4 _442 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _242_fa_env_horizon.w);\n    float param_14 = _242_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _442.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _454 = fa_tex_fix(param_16, param_17);\n    float param_18 = _242_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _242_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _486 = fa_tex_fix(param_20, param_21);\n    float _958 = _242_fa_layers_a.x;\n    float _959 = _242_fa_layers_a.y;\n    float _962 = _242_fa_layers_a.z;\n    float _961 = _242_fa_layers_b.w;\n    float _964 = _242_fa_layers_c.x;\n    if (_242_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_242_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _958 *= _454.y;\n            _959 *= _454.z;\n            _961 *= _442.w;\n        }\n        if (_242_fa_layers_c.z > 1.5f)\n        {\n            _962 *= mrt.x;\n            _964 *= mrt.w;\n        }\n    }\n    Surface _1003 = { _315.xyz, _315.w, _953, clamp(_242_fa_pbr.x * _410.z, 0.0f, 1.0f), clamp(_242_fa_pbr.y * _410.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_242_fa_maps.y * (_454.x - 1.0f)), _242_fa_emissive.xyz + (_242_fa_model_emissive.xyz * _486), _958, _959, _242_fa_layers_b.xyz, _961, _962, _242_fa_layers_a.w, _964, _242_fa_layers_c.y, _242_fa_layers_d.xyz, _242_fa_tr_a.x, _242_fa_tr_a.y, _242_fa_tr_b.xyz, _242_fa_tr_a.z, _242_fa_layers_e.x, _242_fa_layers_e.y, _242_fa_layers_e.z, _242_fa_layers_f.xyz, _242_fa_layers_e.w, _976 };\n    return _1003;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * _157_boost);\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _824 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _824 = -_824;\n    }\n    float2 param = fa_uv;\n    float2 _656 = fa_retro_uv(param);\n    bool _664 = _242_fa_stereo_px.x > 0.0f;\n    bool _672;\n    if (_664)\n    {\n        _672 = gl_FragCoord.x >= _242_fa_stereo_px.x;\n    }\n    else\n    {\n        _672 = _664;\n    }\n    float4 _673;\n    if (_672)\n    {\n        _673 = _242_fa_camera_pos_r;\n    }\n    else\n    {\n        _673 = _242_fa_camera_pos;\n    }\n    float3 _686 = normalize(_673.xyz - fa_world_pos);\n    SurfaceInput _837 = { fa_world_pos, _824, fa_world_tangent, _656, fa_vertex_color, _686, gl_FrontFacing };\n    SurfaceInput param_1 = _837;\n    SurfaceInput _845 = { fa_world_pos, _824, fa_world_tangent, _656, fa_vertex_color, _686, gl_FrontFacing };\n    SurfaceInput param_2 = _845;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _701 = normalize(param_3.normal);\n    float3 _716 = normalize(float3(dot(fa_pre_r0, _701), dot(fa_pre_r1, _701), dot(fa_pre_r2, _701)));\n    float _728 = _716.z;\n    float2 e = _716.xy / ((abs(_716.x) + abs(_716.y)) + abs(_728)).xx;\n    if (_728 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _771 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _778;\n    if (_771)\n    {\n        _778 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _778 = _771;\n    }\n    if (_778)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 1072,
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
            "size": 1072,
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
            "size": 1072,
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
            "size": 1072,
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
