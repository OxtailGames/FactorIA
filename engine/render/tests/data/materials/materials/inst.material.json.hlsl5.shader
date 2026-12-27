{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "1ed2972b9098bc2793666fb23bd3f888310f1fddea3e7d367ad8ec2817c16370",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _7058[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _964_fa_camera_pos : packoffset(c0);\n    float4 _964_fa_ambient : packoffset(c1);\n    float4 _964_fa_base_color : packoffset(c2);\n    float4 _964_fa_emissive : packoffset(c3);\n    float4 _964_fa_model_emissive : packoffset(c4);\n    float4 _964_fa_pbr : packoffset(c5);\n    float4 _964_fa_maps : packoffset(c6);\n    float4 _964_fa_fog : packoffset(c7);\n    float4 _964_fa_fog_b : packoffset(c8);\n    float4 _964_fa_fog_c : packoffset(c9);\n    float4 _964_fa_counts : packoffset(c10);\n    float4 _964_fa_env_sky : packoffset(c11);\n    float4 _964_fa_env_horizon : packoffset(c12);\n    float4 _964_fa_time : packoffset(c13);\n    float4 _964_fa_cl_vpx : packoffset(c14);\n    float4 _964_fa_cl_vpy : packoffset(c15);\n    float4 _964_fa_cl_vpw : packoffset(c16);\n    float4 _964_fa_cl_fwd : packoffset(c17);\n    float4 _964_fa_cl_grid : packoffset(c18);\n    float4 _964_fa_cl_info : packoffset(c19);\n    float4 _964_fa_layers_a : packoffset(c20);\n    float4 _964_fa_layers_b : packoffset(c21);\n    float4 _964_fa_layers_c : packoffset(c22);\n    float4 _964_fa_layers_d : packoffset(c23);\n    float4 _964_fa_ct_a : packoffset(c24);\n    float4 _964_fa_ct_b : packoffset(c25);\n    float4 _964_fa_ct_vpx : packoffset(c26);\n    float4 _964_fa_ct_vpy : packoffset(c27);\n    float4 _964_fa_ct_vpw : packoffset(c28);\n    float4 _964_fa_ct_fwd : packoffset(c29);\n    float4 _964_fa_tr_a : packoffset(c30);\n    float4 _964_fa_tr_b : packoffset(c31);\n    float4 _964_fa_probe_sh[9] : packoffset(c32);\n    float4 _964_fa_atlas : packoffset(c41);\n    float4 _964_fa_rpa_tile : packoffset(c42);\n    float4 _964_fa_rpa_pos : packoffset(c43);\n    float4 _964_fa_rpa_bx : packoffset(c44);\n    float4 _964_fa_rpa_by : packoffset(c45);\n    float4 _964_fa_rpa_bz : packoffset(c46);\n    float4 _964_fa_rpb_tile : packoffset(c47);\n    float4 _964_fa_rpb_pos : packoffset(c48);\n    float4 _964_fa_rpb_bx : packoffset(c49);\n    float4 _964_fa_rpb_by : packoffset(c50);\n    float4 _964_fa_rpb_bz : packoffset(c51);\n    float4 _964_fa_gi : packoffset(c52);\n    float4 _964_fa_gi_px : packoffset(c53);\n    float4 _964_fa_pv : packoffset(c54);\n    float4 _964_fa_retro : packoffset(c55);\n    float4 _964_fa_retro_b : packoffset(c56);\n    float4 _964_fa_layers_e : packoffset(c57);\n    float4 _964_fa_layers_f : packoffset(c58);\n    float4 _964_fa_leaf_a : packoffset(c59);\n    float4 _964_fa_leaf_b : packoffset(c60);\n    float4 _964_fa_weather : packoffset(c61);\n    float4 _964_fa_weather2 : packoffset(c62);\n    float4 _964_fa_vt[5] : packoffset(c63);\n    float4 _964_fa_weather3 : packoffset(c68);\n    float4 _964_fa_weather4 : packoffset(c69);\n    float4 _964_fa_camera_pos_r : packoffset(c70);\n    float4 _964_fa_stereo_px : packoffset(c71);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2660_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2660_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2660_fa_shadow_info[4] : packoffset(c20);\n    float4 _2660_fa_shadow_split : packoffset(c24);\n    float4 _2660_fa_shadow_cfg : packoffset(c25);\n    float4 _2660_fa_shadow_bias : packoffset(c26);\n    float4 _2660_fa_shadow_eye : packoffset(c27);\n    float4 _2660_fa_shadow_fwd : packoffset(c28);\n    float4 _2660_fa_shadow_lcfg : packoffset(c29);\n    float4 _2660_fa_vsm_win[12] : packoffset(c30);\n    float4 _2660_fa_vsm_ax : packoffset(c42);\n    float4 _2660_fa_vsm_ay : packoffset(c43);\n    float4 _2660_fa_vsm_az : packoffset(c44);\n    float4 _2660_fa_vsm_sel : packoffset(c45);\n    float4 _2660_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _10289_boost : packoffset(c0);\n    float _10289_fa_pad0 : packoffset(c0.y);\n    float _10289_fa_pad1 : packoffset(c0.z);\n    float _10289_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float3 fa_lm : TEXCOORD7;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\nstatic float raise;\nstatic float4 tint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _10743;\n    if (_964_fa_retro_b.z > 0.5f)\n    {\n        _10743 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10743 = uv;\n    }\n    return _10743;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1922 = _964_fa_cl_info.x < 0.0f;\n    bool _1929;\n    if (!_1922)\n    {\n        _1929 = _964_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1929 = _1922;\n    }\n    bool _1937;\n    if (!_1929)\n    {\n        _1937 = _964_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1937 = _1929;\n    }\n    bool _1944;\n    if (!_1937)\n    {\n        _1944 = _964_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1944 = _1937;\n    }\n    bool _1951;\n    if (!_1944)\n    {\n        _1951 = _964_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1951 = _1944;\n    }\n    if (_1951)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1961 = float4(world_pos, 1.0f);\n    float _1967 = dot(_964_fa_cl_vpw, _1961);\n    if (!(_1967 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1989 = float2(dot(_964_fa_cl_vpx, _1961), dot(_964_fa_cl_vpy, _1961)) / _1967.xx;\n    int _1993 = int(_964_fa_cl_grid.x);\n    int _1997 = int(_964_fa_cl_grid.y);\n    int param = (int(_964_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_964_fa_cl_fwd.xyz, world_pos) + _964_fa_cl_fwd.w, _964_fa_cl_grid.w) / _964_fa_cl_grid.w) * _964_fa_cl_grid.z)), 0, int(_964_fa_cl_info.y) - 1) * _1997) + clamp(int(floor(((_1989.y * 0.5f) + 0.5f) * _964_fa_cl_grid.y)), 0, _1997 - 1)) * _1993)) + clamp(int(floor(((_1989.x * 0.5f) + 0.5f) * _964_fa_cl_grid.x)), 0, _1993 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _2073 = fa_cluster_texel(param);\n    return int2(int(_2073.x), int(_2073.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _9040 = dot(_964_fa_ct_fwd.xyz, world_pos) + _964_fa_ct_fwd.w;\n    float _9043 = fwidth(_9040);\n    bool _9046 = _964_fa_ct_b.y > 0.5f;\n    bool _9053;\n    if (!_9046)\n    {\n        _9053 = _964_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _9053 = _9046;\n    }\n    if (_9053)\n    {\n        fa_rt_slope = min(1.5f * _9043, 0.100000001490116119384765625f * _9040);\n    }\n    fa_cl_ndir = int(_964_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _9068 = fa_cluster_lookup(param);\n    fa_cl_slot = _9068.x;\n    fa_cl_local = _9068.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _10313;\n    if (info.x < 0.0f)\n    {\n        _10313 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _10313 = info.x;\n    }\n    int _10324 = int(_10313);\n    int param = _10324 + (level >> 1);\n    float4 _10331 = fa_vt_texel(param);\n    float2 _10336;\n    if ((level & 1) == 0)\n    {\n        _10336 = _10331.xy;\n    }\n    else\n    {\n        _10336 = _10331.zw;\n    }\n    float2 _10354 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _10357 = frac(uv);\n    float2 _10371 = min(floor((_10357 * _10354) * 0.0078125f.xx), ceil(_10354 * 0.0078125f.xx) - 1.0f.xx);\n    int _10387 = (int(_10336.x) + (int(_10371.y) * int(_10336.y))) + int(_10371.x);\n    int param_1 = (_10324 + 8) + (_10387 >> 2);\n    float4 _10395 = fa_vt_texel(param_1);\n    int _10398 = _10387 & 3;\n    float _10402;\n    if (_10398 == 0)\n    {\n        _10402 = _10395.x;\n    }\n    else\n    {\n        float _10410;\n        if (_10398 == 1)\n        {\n            _10410 = _10395.y;\n        }\n        else\n        {\n            float _10418;\n            if (_10398 == 2)\n            {\n                _10418 = _10395.z;\n            }\n            else\n            {\n                _10418 = _10395.w;\n            }\n            _10410 = _10418;\n        }\n        _10402 = _10410;\n    }\n    float _10432 = max(_10402 - 1.0f, 0.0f);\n    float _10437 = floor(_10432 * 0.000244140625f);\n    float _10442 = _10432 - (_10437 * 4096.0f);\n    float _10446 = floor(_10442 * 0.015625f);\n    float2 _10462 = max(floor(info.yz * exp2(-_10437)), 1.0f.xx);\n    return float4((((float2(_10442 - (_10446 * 64.0f), _10446) * 136.0f) + 4.0f.xx) + clamp((_10357 * _10462) - (min(floor(_10371 * exp2(float(level) - _10437)), ceil(_10462 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _10462 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _10515 = dx * info.yz;\n    float2 _10520 = dy * info.yz;\n    float _10524 = dot(_10515, _10515);\n    float _10528 = dot(_10520, _10520);\n    float _10549 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _10558 = clamp((0.5f * log2(max(max(min(_10524, _10528), max(_10524, _10528) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _10549);\n    float _10561 = floor(_10558);\n    weight = _10558 - _10561;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_10561);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_10561 + 1.0f, _10549));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _10588 = dx * tap.zw;\n    float2 _10593 = dy * tap.zw;\n    float _10601 = max(length(_10588), length(_10593)) * side;\n    float _10605;\n    if (_10601 > 4.0f)\n    {\n        _10605 = 4.0f / _10601;\n    }\n    else\n    {\n        _10605 = 1.0f;\n    }\n    return float4(_10588 * _10605, _10593 * _10605);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _10647 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _10653 = min(_10647, 128.0f.xx - _10647);\n    float3 _10666 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _10674 = (min(_10653.x, _10653.y) < 2.0f).xxx;\n    return float4(float3(_10674.x ? 0.0f.xxx.x : _10666.x, _10674.y ? 0.0f.xxx.y : _10666.y, _10674.z ? 0.0f.xxx.z : _10666.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _10727 = fa_linear_to_srgb(param);\n        c = _10727;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _10735 = fa_srgb_to_linear(param_1);\n            c = _10735;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _771;\n    if (i.front_facing)\n    {\n        _771 = i.world_normal;\n    }\n    else\n    {\n        _771 = -i.world_normal;\n    }\n    float3 _795 = normalize(i.world_tangent.xyz - (_771 * dot(_771, i.world_tangent.xyz)));\n    float3 _822 = normalize(((_795 * m.x) + ((cross(_771, _795) * i.world_tangent.w) * m.y)) + (_771 * m.z));\n    float3 _825;\n    if (i.front_facing)\n    {\n        _825 = _822;\n    }\n    else\n    {\n        _825 = -_822;\n    }\n    return _825;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _10872 = ddx(i.uv);\n    float2 _10876 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_964_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _964_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _10872;\n        float2 param_3 = _10876;\n        float param_4 = _964_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _10872;\n        float2 param_9 = _10876;\n        float4 param_10 = param_5;\n        float param_11 = _964_fa_vt[0].w;\n        float4 _10916 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _10872;\n        float2 param_13 = _10876;\n        float4 param_14 = param_6;\n        float param_15 = _964_fa_vt[0].w;\n        float4 _10927 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _10916.xy, _10916.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _10927.xy, _10927.zw), param_7.xxxx);\n        if (_964_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _964_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _964_fa_env_horizon.w);\n    }\n    float param_19 = _964_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _10986 = fa_tex_fix(param_21, param_22);\n    float4 _16276 = base_t;\n    _16276.x = _10986.x;\n    _16276.y = _10986.y;\n    _16276.z = _10986.z;\n    base_t = _16276;\n    float4 _11000 = (_16276 * _964_fa_base_color) * i.vertex_color;\n    float3 _15925 = i.world_normal;\n    float2 _15948 = 0.0f.xx;\n    if (_964_fa_maps.z > 0.5f)\n    {\n        float2 _11020 = ddx(i.uv);\n        float2 _11024 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_964_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _964_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _11020;\n            float2 param_26 = _11024;\n            float param_27 = _964_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _11020;\n            float2 param_32 = _11024;\n            float4 param_33 = param_28;\n            float param_34 = _964_fa_vt[1].w;\n            float4 _11063 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _11020;\n            float2 param_36 = _11024;\n            float4 param_37 = param_29;\n            float param_38 = _964_fa_vt[1].w;\n            float4 _11074 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _11063.xy, _11063.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _11074.xy, _11074.zw), param_30.xxxx);\n            if (_964_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _964_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _964_fa_env_horizon.w);\n        }\n        float param_42 = _964_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _11133 = fa_tex_fix(param_44, param_45);\n        float3 m = (_11133 * 2.0f) - 1.0f.xxx;\n        bool _11140 = _964_fa_layers_f.w > 0.5f;\n        bool _11147;\n        if (_11140)\n        {\n            _11147 = _964_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _11147 = _11140;\n        }\n        if (_11147)\n        {\n            _15948 = m.xy;\n        }\n        else\n        {\n            float3 _11156 = m;\n            float2 _11158 = _11156.xy * _964_fa_maps.x;\n            float3 _16285 = _11156;\n            _16285.x = _11158.x;\n            _16285.y = _11158.y;\n            m = _16285;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _16285;\n            _15925 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _11172 = ddx(i.uv);\n    float2 _11176 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_964_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _964_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _11172;\n        float2 param_51 = _11176;\n        float param_52 = _964_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _11172;\n        float2 param_57 = _11176;\n        float4 param_58 = param_53;\n        float param_59 = _964_fa_vt[2].w;\n        float4 _11215 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _11172;\n        float2 param_61 = _11176;\n        float4 param_62 = param_54;\n        float param_63 = _964_fa_vt[2].w;\n        float4 _11226 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _11215.xy, _11215.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _11226.xy, _11226.zw), param_55.xxxx);\n        if (_964_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _964_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _964_fa_env_horizon.w);\n    }\n    float param_67 = _964_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _11284 = fa_tex_fix(param_69, param_70);\n    float4 _16289 = mrt;\n    _16289.x = _11284.x;\n    _16289.y = _11284.y;\n    _16289.z = _11284.z;\n    mrt = _16289;\n    float2 _11308 = ddx(i.uv);\n    float2 _11312 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_964_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _964_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _11308;\n        float2 param_74 = _11312;\n        float param_75 = _964_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _11308;\n        float2 param_80 = _11312;\n        float4 param_81 = param_76;\n        float param_82 = _964_fa_vt[3].w;\n        float4 _11351 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _11308;\n        float2 param_84 = _11312;\n        float4 param_85 = param_77;\n        float param_86 = _964_fa_vt[3].w;\n        float4 _11362 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _11351.xy, _11351.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _11362.xy, _11362.zw), param_78.xxxx);\n        if (_964_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _964_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _964_fa_env_horizon.w);\n    }\n    float param_90 = _964_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _11421 = fa_tex_fix(param_92, param_93);\n    float2 _11433 = ddx(i.uv);\n    float2 _11437 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_964_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _964_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _11433;\n        float2 param_97 = _11437;\n        float param_98 = _964_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _11433;\n        float2 param_103 = _11437;\n        float4 param_104 = param_99;\n        float param_105 = _964_fa_vt[4].w;\n        float4 _11476 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _11433;\n        float2 param_107 = _11437;\n        float4 param_108 = param_100;\n        float param_109 = _964_fa_vt[4].w;\n        float4 _11487 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _11476.xy, _11476.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _11487.xy, _11487.zw), param_101.xxxx);\n        if (_964_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _964_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _964_fa_env_horizon.w);\n    }\n    float param_113 = _964_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _11551 = fa_tex_fix(param_115, param_116);\n    float _15930 = _964_fa_layers_a.x;\n    float _15931 = _964_fa_layers_a.y;\n    float _15934 = _964_fa_layers_a.z;\n    float _15933 = _964_fa_layers_b.w;\n    float _15936 = _964_fa_layers_c.x;\n    if (_964_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_964_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _15930 *= _11421.y;\n            _15931 *= _11421.z;\n            _15933 *= occ_t.w;\n        }\n        if (_964_fa_layers_c.z > 1.5f)\n        {\n            _15934 *= mrt.x;\n            _15936 *= mrt.w;\n        }\n    }\n    Surface _15975 = { _11000.xyz, _11000.w, _15925, clamp(_964_fa_pbr.x * _11284.z, 0.0f, 1.0f), clamp(_964_fa_pbr.y * _11284.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_964_fa_maps.y * (_11421.x - 1.0f)), _964_fa_emissive.xyz + (_964_fa_model_emissive.xyz * _11551), _15930, _15931, _964_fa_layers_b.xyz, _15933, _15934, _964_fa_layers_a.w, _15936, _964_fa_layers_c.y, _964_fa_layers_d.xyz, _964_fa_tr_a.x, _964_fa_tr_a.y, _964_fa_tr_b.xyz, _964_fa_tr_a.z, _964_fa_layers_e.x, _964_fa_layers_e.y, _964_fa_layers_e.z, _964_fa_layers_f.xyz, _964_fa_layers_e.w, _15948 };\n    return _15975;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * _10289_boost);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2153 = rect.zw - rect.xy;\n    float2 _2157 = _2153 * atlas;\n    float2 _2161 = ddx * _2157;\n    float2 _2165 = ddy * _2157;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2153), clamp(0.5f * log2(max(max(dot(_2161, _2161), dot(_2165, _2165)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2198 = _964_fa_counts.y < 0.5f;\n    bool _2205;\n    if (!_2198)\n    {\n        _2205 = _964_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2205 = _2198;\n    }\n    if (_2205)\n    {\n        return;\n    }\n    float3 _2211 = ddx(world_pos);\n    float3 _2214 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2218 = fa_cluster_texel(param);\n    int _2222 = int(_2218.w);\n    if (_2222 < 1)\n    {\n        return;\n    }\n    int _2232 = int(_964_fa_counts.y + 0.5f);\n    int param_1 = _2232;\n    float4 _2236 = fa_light_texel(param_1);\n    float2 _2239 = _2236.yz;\n    int _2243 = int(_2236.w);\n    int param_2 = _2232 + 1;\n    float4 _2248 = fa_light_texel(param_2);\n    float _2249 = _2248.x;\n    int _2255 = int(_964_fa_counts.w + 0.5f) - 1;\n    int _2259 = int(_2218.z);\n    float3 _2524;\n    for (int k = 0; k < _2222; k++)\n    {\n        int _2272 = _2259 + k;\n        int param_3 = _2243 + (_2272 >> 2);\n        int _2289 = (_2232 + 2) + (int(fa_light_texel(param_3)[_2272 & 3]) * 7);\n        int param_4 = _2289 + 6;\n        float4 _2294 = fa_light_texel(param_4);\n        if (((int(_2294.w + 0.5f) >> _2255) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2289;\n        float4 _2309 = fa_light_texel(param_5);\n        int param_6 = _2289 + 1;\n        float4 _2314 = fa_light_texel(param_6);\n        int param_7 = _2289 + 2;\n        float4 _2319 = fa_light_texel(param_7);\n        float3 _2322 = _2309.xyz;\n        float _2327 = dot(_2322, world_pos) + _2309.w;\n        float3 _2329 = _2314.xyz;\n        float _2334 = dot(_2329, world_pos) + _2314.w;\n        float3 _2336 = _2319.xyz;\n        float _2341 = dot(_2336, world_pos) + _2319.w;\n        bool _2346 = abs(_2327) > 0.5f;\n        bool _2354;\n        if (!_2346)\n        {\n            _2354 = abs(_2334) > 0.5f;\n        }\n        else\n        {\n            _2354 = _2346;\n        }\n        bool _2362;\n        if (!_2354)\n        {\n            _2362 = abs(_2341) > 0.5f;\n        }\n        else\n        {\n            _2362 = _2354;\n        }\n        if (_2362)\n        {\n            continue;\n        }\n        float _2377 = clamp(dot(geo_normal, normalize(_2336)) * _2294.z, 0.0f, 1.0f);\n        if (_2377 <= 0.0f)\n        {\n            continue;\n        }\n        float _2397 = (clamp((0.5f - abs(_2341)) * 10.0f, 0.0f, 1.0f) * _2377) * _2294.x;\n        float2 _2405 = float2(_2327 + 0.5f, 0.5f - _2334);\n        float2 _2415 = float2(dot(_2322, _2211), dot(_2329, _2211));\n        float2 _2425 = float2(dot(_2322, _2214), dot(_2329, _2214));\n        int param_8 = _2289 + 5;\n        float4 _2430 = fa_light_texel(param_8);\n        int param_9 = _2289 + 3;\n        float4 _2435 = fa_light_texel(param_9);\n        int param_10 = _2289 + 4;\n        float4 _2440 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2430.xyz;\n        bool _2450 = _2435.z > _2435.x;\n        if (_2450)\n        {\n            float4 param_11 = _2435;\n            float2 param_12 = _2405;\n            float2 param_13 = _2239;\n            float2 param_14 = _2415;\n            float2 param_15 = _2425;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2249 > 0.5f) && (_2249 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2476 = fa_dc_to_linear(param_16);\n                float4 _16026 = tx;\n                _16026.x = _2476.x;\n                _16026.y = _2476.y;\n                _16026.z = _2476.z;\n                tx = _16026;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2397 * tex_a) * _2430.w, 0.0f, 1.0f).xxx);\n        if (_2440.z > _2440.x)\n        {\n            float4 param_17 = _2440;\n            float2 param_18 = _2405;\n            float2 param_19 = _2239;\n            float2 param_20 = _2415;\n            float2 param_21 = _2425;\n            float4 _2520 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2249 > 1.5f)\n            {\n                float3 param_22 = _2520.xyz;\n                float3 _2530 = fa_dc_to_srgb(param_22);\n                _2524 = _2530;\n            }\n            else\n            {\n                _2524 = _2520.xyz;\n            }\n            float3 _2539 = (_2524 * 2.0f) - 1.0f.xxx;\n            float2 _2544 = _2539.xy * _2294.y;\n            float3 _2566 = (normalize(_2322) * _2544.x) + (normalize(_2329) * _2544.y);\n            float3 _2569 = normalize(normal);\n            normal = normalize(lerp(_2569, normalize((_2569 * max(_2539.z, 0.0500000007450580596923828125f)) + (_2566 - (_2569 * dot(_2569, _2566)))), clamp(_2397 * (_2450 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _11880 = ix < org.x;\n    bool _11889;\n    if (!_11880)\n    {\n        _11889 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _11889 = _11880;\n    }\n    bool _11897;\n    if (!_11889)\n    {\n        _11897 = iz < org.y;\n    }\n    else\n    {\n        _11897 = _11889;\n    }\n    bool _11906;\n    if (!_11897)\n    {\n        _11906 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11906 = _11897;\n    }\n    if (_11906)\n    {\n        return 0.0f;\n    }\n    int _11916 = ((ix & 31) * 32) + (iz & 31);\n    int _11921 = base + (_11916 >> 2);\n    float4 _11932 = fa_light_tex.Load(int3(int2(_11921 & 1023, _11921 >> 10), 0));\n    int _11935 = _11916 & 3;\n    float _11939;\n    if (_11935 == 0)\n    {\n        _11939 = _11932.x;\n    }\n    else\n    {\n        float _11947;\n        if (_11935 == 1)\n        {\n            _11947 = _11932.y;\n        }\n        else\n        {\n            float _11955;\n            if (_11935 == 2)\n            {\n                _11955 = _11932.z;\n            }\n            else\n            {\n                _11955 = _11932.w;\n            }\n            _11947 = _11955;\n        }\n        _11939 = _11947;\n    }\n    return float(y < (_11939 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_964_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _11985 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _11990 = _11985.xz - 0.5f.xx;\n    float2 _11993 = floor(_11990);\n    float2 _11997 = _11990 - _11993;\n    int _12001 = int(_11993.x);\n    int _12005 = int(_11993.y);\n    int _12009 = int(_964_fa_weather3.x);\n    int2 _12017 = int2(int(_964_fa_weather3.y), int(_964_fa_weather3.z));\n    int param = _12001;\n    int param_1 = _12005;\n    float _12025 = _11985.y;\n    float param_2 = _12025;\n    int param_3 = _12009;\n    int2 param_4 = _12017;\n    int _12033 = _12001 + 1;\n    int param_5 = _12033;\n    int param_6 = _12005;\n    float param_7 = _12025;\n    int param_8 = _12009;\n    int2 param_9 = _12017;\n    int _12047 = _12005 + 1;\n    int param_10 = _12001;\n    int param_11 = _12047;\n    float param_12 = _12025;\n    int param_13 = _12009;\n    int2 param_14 = _12017;\n    int param_15 = _12033;\n    int param_16 = _12047;\n    float param_17 = _12025;\n    int param_18 = _12009;\n    int2 param_19 = _12017;\n    float _12077 = _11997.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _12077), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _12077), _11997.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _964_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _11667 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _11677 = _11667 + dot(_11667, _11667.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_11677.x + _11677.y) * _11677.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _11691 = floor(p);\n    float2 _11694 = frac(p);\n    float2 _11702 = (_11694 * _11694) * (3.0f.xx - (_11694 * 2.0f));\n    float2 _11707 = mod(_11691, period.xx);\n    float2 _11714 = mod(_11691 + 1.0f.xx, period.xx);\n    float2 param = _11707;\n    float2 param_1 = float2(_11714.x, _11707.y);\n    float _11726 = _11702.x;\n    float2 param_2 = float2(_11707.x, _11714.y);\n    float2 param_3 = _11714;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _11726), lerp(fa_hash21(param_2), fa_hash21(param_3), _11726), _11702.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _11769 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_11769 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _11777 = xz * 3.0f;\n    float2 _11783 = mod(floor(_11777), 3840.0f.xx);\n    float2 param = _11783 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _11801 = frac(_11777) - 0.5f.xx;\n    float2 param_1 = _11783 + 3.0f.xx;\n    float2 param_2 = _11783 + 29.0f.xx;\n    float2 _11819 = _11801 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _11783 + 17.0f.xx;\n    float _11831 = frac((_964_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _11834 = length(_11819);\n    float _11839 = _11834 - (_11831 * 0.3499999940395355224609375f);\n    return (_11819 / max(_11834, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_11839 * 70.0f) * (((1.0f - _11831) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_11839)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_11801.x), abs(_11801.y))))) * _11769);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _12093 = clamp(_964_fa_weather.x, 0.0f, 1.0f);\n    float wet = _12093;\n    float _12097 = clamp(_964_fa_weather.y, 0.0f, 1.0f);\n    float snow = _12097;\n    float _12101 = clamp(_964_fa_weather.w, 0.0f, 1.0f);\n    float pud = _12101;\n    if (((_12093 <= 0.0f) && (_12097 <= 0.0f)) && (_12101 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _12119 = 1.0f - fa_shelter(param);\n    float _12121 = wet;\n    float _12122 = _12121 * _12119;\n    wet = _12122;\n    float _12124 = snow;\n    float _12125 = _12124 * _12119;\n    snow = _12125;\n    float _12127 = pud;\n    float _12128 = _12127 * _12119;\n    pud = _12128;\n    if (((_12122 <= 0.0f) && (_12125 <= 0.0f)) && (_12128 <= 0.0f))\n    {\n        return;\n    }\n    float3 _12143 = s.normal;\n    float _12147 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_12143).y);\n    float _12150 = s.metallic;\n    float _12152 = 1.0f - clamp(_12150, 0.0f, 1.0f);\n    float _12156 = 1.0f - _12147;\n    float _12157 = wet * _12156;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _12157) * _12152));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _12157);\n    float _12180 = (0.300000011920928955078125f * _12157) * _12152;\n    if (_12180 > s.clearcoat)\n    {\n        s.clearcoat = _12180;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _12193;\n    if (pud > 0.0f)\n    {\n        _12193 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _12193 = 0.0f;\n    }\n    if (_12193 > 0.0f)\n    {\n        float2 _12211 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _12211 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_12211 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _12244 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _12193) * _12156;\n        if (_12244 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _12244.xxx);\n            float _12259 = clamp(_964_fa_weather2.x, 0.0f, 1.0f);\n            if (_12259 > 0.0f)\n            {\n                float2 param_5 = _12211;\n                float param_6 = _12259;\n                float param_7 = fa_footprint;\n                float2 _12271 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_12271.x, 0.0f, _12271.y) * _12244);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _12244));\n            s.metallic *= (1.0f - _12244);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _12244);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _12244);\n            s.clearcoat = max(s.clearcoat, _12244);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_964_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_12147 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _12156;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _12147);\n    s.clearcoat *= _12156;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _12973 = float(3 << rootLevel);\n    float span = _12973;\n    float3 _12979 = floor(rel / _12973.xxx);\n    bool _12982 = any(bool3(_12979.x < 0.0f.xxx.x, _12979.y < 0.0f.xxx.y, _12979.z < 0.0f.xxx.z));\n    bool _12990;\n    if (!_12982)\n    {\n        _12990 = any(bool3(_12979.x >= dims.x, _12979.y >= dims.y, _12979.z >= dims.z));\n    }\n    else\n    {\n        _12990 = _12982;\n    }\n    if (_12990)\n    {\n        return 0;\n    }\n    int _13010 = int((_12979.x + (dims.x * (_12979.y + (dims.y * _12979.z)))) + 0.5f);\n    int param = base + (_13010 / 4);\n    int code = int(fa_light_texel(param)[_13010 & 3]);\n    float3 org = _12979 * span;\n    int _13028 = rootLevel + 2;\n    for (int k = 0; (k < _13028) && (code > 0); k++)\n    {\n        float _13041 = span;\n        float _13042 = _13041 * 0.5f;\n        span = _13042;\n        float3 _13044 = org;\n        float3 _13049 = step(_13044 + _13042.xxx, rel);\n        org = _13044 + (_13049 * _13042);\n        int _13067 = int(((_13049.x + (2.0f * _13049.y)) + (4.0f * _13049.z)) + 0.5f);\n        int param_1 = (base + code) + (_13067 / 4);\n        code = int(fa_light_texel(param_1)[_13067 & 3]);\n    }\n    int _13084;\n    if (code < 0)\n    {\n        _13084 = -code;\n    }\n    else\n    {\n        _13084 = 0;\n    }\n    return _13084;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _6203_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _6203_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _6164 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _6167 = _6164.x;\n    float _6169 = _6164.z;\n    float2 e = float2(_6167, _6169);\n    if (_6164.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_6169)) * ((_6167 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_6167)) * ((_6169 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _13099 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _13107 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _13115 = fa_light_texel(param_2);\n    float _13119 = max(_13099.w, 9.9999997473787516355514526367188e-05f);\n    float3 _13127 = (fa_world_pos - _13099.xyz) / _13119.xxx;\n    int _13134 = region + int(_13115.x + 0.5f);\n    int param_3 = _13134;\n    float3 param_4 = _13127;\n    float3 param_5 = _13107.xyz;\n    int param_6 = int(_13107.w + 0.5f);\n    int _13148 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_13148 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _13162 = _13127 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _13166 = _13134 + _13148;\n    int param_7 = _13166;\n    float4 _13168 = fa_light_texel(param_7);\n    bool _13172 = _13168.x < 0.0f;\n    int _13175;\n    if (_13172)\n    {\n        _13175 = min(int(_13168.y + 0.5f), 8);\n    }\n    else\n    {\n        _13175 = 1;\n    }\n    float _13189 = 0.3257350027561187744140625f * n.y;\n    float _13193 = 0.3257350027561187744140625f * n.z;\n    float _13197 = 0.3257350027561187744140625f * n.x;\n    float _13204 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _13211 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _13220 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _13227 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _13240 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _13250 = 8 + int(_13115.w);\n    int _13262;\n    float _13418;\n    float _13431;\n    float _13445;\n    for (int i = 0; i < _13175; i++)\n    {\n        if (_13172)\n        {\n            int param_8 = (_13166 + 1) + (i / 4);\n            _13262 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _13262 = _13148;\n        }\n        float4 brick = _13168;\n        if (_13172)\n        {\n            int param_9 = _13134 + _13262;\n            brick = fa_light_texel(param_9);\n        }\n        int _13295 = int(brick.x + 0.5f);\n        int _13298 = _13295 & 15;\n        float _13302 = float(1 << _13298);\n        bool _13305 = !_13172;\n        bool _13311;\n        if (_13305)\n        {\n            _13311 = (_13295 & 16) != 0;\n        }\n        else\n        {\n            _13311 = _13305;\n        }\n        bool _13315 = (_13295 & 32) != 0;\n        float3 spot = _13127;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_13172)\n        {\n            float3 _13324 = spot;\n            float3 _13333 = clamp(_13324, brick.yzw, brick.yzw + (3.0f * _13302).xxx);\n            float _13340 = 1.0f - (length(_13324 - _13333) / _13302);\n            within = _13340;\n            spot = _13333;\n            if (!(_13340 > 0.0f))\n            {\n                continue;\n            }\n            float _13350 = 1.0f - within;\n            pull = within / max(_13350 * _13350, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _13119 * _13302;\n            info.x = float(_13298);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _13377 = (spot - brick.yzw) / _13302.xxx;\n        float3 _13380 = floor(_13377);\n        float3 _13381 = clamp(_13380, 0.0f.xxx, 2.0f.xxx);\n        float3 _13386 = clamp(_13377 - _13381, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _13250; k++)\n        {\n            float _13404 = float(k & 1);\n            float _13408 = float((k >> 1) & 1);\n            float _13412 = float((k >> 2) & 1);\n            if (_13404 > 0.5f)\n            {\n                _13418 = _13386.x;\n            }\n            else\n            {\n                _13418 = 1.0f - _13386.x;\n            }\n            if (_13408 > 0.5f)\n            {\n                _13431 = _13386.y;\n            }\n            else\n            {\n                _13431 = 1.0f - _13386.y;\n            }\n            if (_13412 > 0.5f)\n            {\n                _13445 = _13386.z;\n            }\n            else\n            {\n                _13445 = 1.0f - _13386.z;\n            }\n            float w = (_13418 * _13431) * _13445;\n            float3 _13459 = _13381 + float3(_13404, _13408, _13412);\n            int _13472 = int(((_13459.x + (4.0f * _13459.y)) + (16.0f * _13459.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13134 + _13262) + 1) + (_13472 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _13492 = int(blocks[_13472 & 3]);\n            if (_13492 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_13492 < 0))\n            {\n                continue;\n            }\n            float2 _13519 = float2(float(_13492 % 102) * 10.0f, 1024.0f + (float(_13492 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_13315)\n            {\n                float2 param_11 = _13519 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _13542 = ((_13162 - (brick.yzw + (_13459 * _13302))) * _13119) - moved;\n            float _13545 = length(_13542);\n            if (_13545 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _13554 = _13542 / _13545.xxx;\n                float _13561 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_13554, n)) * 0.5f);\n                w *= (_13561 * _13561);\n                if (!_13311)\n                {\n                    float3 param_12 = _13554;\n                    float2 param_13 = (_13519 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _13582 = fa_gi_fetch(param_13);\n                    float _13589 = min(_13545 / _13115.y, 1.0f);\n                    float _13592 = _13582.x;\n                    if (_13589 > _13592)\n                    {\n                        float _13605 = max(_13582.y - (_13592 * _13592), 0.0f);\n                        float _13610 = _13589 - _13592;\n                        float _13619 = _13605 / max(_13605 + (_13610 * _13610), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_13619 * _13619) * _13619);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _13519 + float2(0.5f, 10.5f);\n            float4 _13639 = fa_gi_fetch(param_14);\n            float2 param_15 = _13519 + float2(1.5f, 10.5f);\n            float4 _13644 = fa_gi_fetch(param_15);\n            float2 param_16 = _13519 + float2(2.5f, 10.5f);\n            float4 _13649 = fa_gi_fetch(param_16);\n            float2 param_17 = _13519 + float2(3.5f, 10.5f);\n            float4 _13654 = fa_gi_fetch(param_17);\n            float2 param_18 = _13519 + float2(4.5f, 10.5f);\n            float4 _13659 = fa_gi_fetch(param_18);\n            float2 param_19 = _13519 + float2(5.5f, 10.5f);\n            float4 _13664 = fa_gi_fetch(param_19);\n            float2 param_20 = _13519 + float2(6.5f, 10.5f);\n            here += ((((((((((_13639.xyz * 0.2820948064327239990234375f) + (float3(_13639.w, _13644.xy) * _13189)) + (float3(_13644.zw, _13649.x) * _13193)) + (_13649.yzw * _13197)) + (_13654.xyz * _13204)) + (float3(_13654.w, _13659.xy) * _13211)) + (float3(_13659.zw, _13664.x) * _13220)) + (_13664.yzw * _13227)) + (fa_gi_fetch(param_20).xyz * _13240)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _13755 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_13755 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_13755 / total));\n        weights += _13755;\n        if (_13305 || (_13755 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13380, 1.0f.xxx), 2.0f);\n        }\n        if (_13172 && (_13755 > strongest))\n        {\n            strongest = _13755;\n            spacing = _13119 * _13302;\n            info.x = float(_13298);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _13115.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _13829 = !moving;\n    bool _13836;\n    if (_13829)\n    {\n        _13836 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _13836 = _13829;\n    }\n    if (_13836)\n    {\n        return;\n    }\n    float4 _13841 = slot;\n    float _13843 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _13841;\n    spacing = _13843;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _13852 = left * layer.w;\n    bool _13855 = !(left > 0.001000000047497451305389404296875f);\n    bool _13862;\n    if (!_13855)\n    {\n        _13862 = !(_13852 > 0.0f);\n    }\n    else\n    {\n        _13862 = _13855;\n    }\n    if (_13862)\n    {\n        return;\n    }\n    acc += (layer.xyz * _13852);\n    left -= _13852;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _13880 = int(_964_fa_pv.x + 0.5f);\n    int _13885 = int(_964_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _13885) && (i < 8); i++)\n    {\n        int param = _13880;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _13927 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _13927;\n        if (!(_13927.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_13885 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6984 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6992 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6995 = int(_6984);\n    int _6998 = int(_6992);\n    float _7008 = _6992 - float(_6998);\n    int _7062 = (_6995 * 9) + _6998;\n    int _7082 = ((_6995 + 1) * 9) + _6998;\n    return lerp(lerp(_7058[_7062], _7058[_7062 + 1], _7008), lerp(_7058[_7082], _7058[_7082 + 1], _7008), _6984 - float(_6995));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _15834 = false;\n    float _15835 = 1.0f;\n    float _15836 = 1.0f;\n    float _15837 = 1.0f;\n    float _15838 = 0.0f;\n    float _15839 = 0.0f;\n    float _15840 = 0.0f;\n    float _15841 = 0.0f;\n    float _15843 = 1.0f;\n    bool _15844 = false;\n    float3 _15845 = 0.0f.xxx;\n    float _15846 = 1.0f;\n    float _15847 = 1.0f;\n    float _15848 = 1.0f;\n    float _15849 = 0.0f;\n    float _15850 = 0.0f;\n    float3 _15851 = float3(1.0f, 0.0f, 0.0f);\n    float3 _15852 = float3(0.0f, 0.0f, 1.0f);\n    float _15853 = 1.0f;\n    float _15854 = 1.0f;\n    bool _15855 = false;\n    float _15856 = 0.0f;\n    float3 _15857 = float3(1.0f, 0.0f, 0.0f);\n    float _15858 = 0.0f;\n    float _15859 = 0.0f;\n    float3 _15860 = 1.0f.xxx;\n    float _15861 = 0.0f;\n    float _7141 = clamp(s.specular, 0.0f, 1.0f);\n    float _7145 = clamp(s.ior, 1.0f, 3.0f);\n    bool _7150 = (_7141 != 1.0f) || (_7145 != 1.5f);\n    bool _7158;\n    if (!_7150)\n    {\n        _7158 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _7158 = _7150;\n    }\n    if (_7158)\n    {\n        float _7166 = (_7145 - 1.0f) / (_7145 + 1.0f);\n        f0 = lerp(min((_7166 * _7166).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _7141, s.albedo, metallic.xxx);\n        _15835 = lerp(_7141, 1.0f, metallic);\n        _15834 = true;\n    }\n    float _7193 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_7193 > 0.0f)\n    {\n        float _7201 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _15838 = _7193;\n        _15839 = _7201;\n        float _7208 = _7201 * _7201;\n        _15840 = _7208;\n        _15841 = _7208 * _7208;\n        float _7220 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _15843 = _7220;\n        _15836 = 1.0f - (_7193 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _7220, 0.0f, 1.0f), 5.0f))));\n        _15834 = true;\n    }\n    float3 _7239 = max(s.sheen_color, 0.0f.xxx);\n    float _7248 = max(_7239.x, max(_7239.y, _7239.z));\n    if (_7248 > 0.0f)\n    {\n        float _7256 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _15844 = true;\n        _15845 = _7239;\n        _15846 = _7256;\n        _15847 = _7256 * _7256;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _7256;\n        float _7273 = fa_sheen_albedo(param, param_1);\n        _15849 = _7273;\n        _15848 = 1.0f - min(_7248 * _7273, 1.0f);\n        _15834 = true;\n    }\n    _15837 = _15836 * _15848;\n    float _7292 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_7292 != 0.0f)\n    {\n        float3 _7307 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7307;\n        if (dot(_7307, _7307) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7319 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_7319.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7319.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7319.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7323 = t;\n        float3 _7324 = normalize(_7323);\n        t = _7324;\n        float3 _7349 = normalize((_7324 * cos(s.anisotropy_rotation)) + ((cross(n, _7324) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _15851 = _7349;\n        _15852 = cross(n, _7349);\n        float _7359 = roughness * roughness;\n        float _7365 = lerp(_7359, 1.0f, _7292 * _7292);\n        bool _7367 = _7292 > 0.0f;\n        _15853 = _7367 ? _7365 : _7359;\n        _15854 = _7367 ? _7359 : _7365;\n        _15850 = _7292;\n        _15834 = true;\n    }\n    float _7384 = clamp(s.hair, 0.0f, 1.0f);\n    if (_7384 > 0.0f)\n    {\n        float3 _7399 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7399;\n        if (dot(_7399, _7399) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7410 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_7410.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7410.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7410.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7414 = t_1;\n        float3 _7415 = normalize(_7414);\n        t_1 = _7415;\n        float3 _7424 = cross(n, _7415) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _15857 = normalize((t_1 * s.hair_flow.x) + (_7424 * s.hair_flow.y));\n        }\n        else\n        {\n            _15857 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7424 * sin(s.anisotropy_rotation)));\n        }\n        _15855 = true;\n        _15856 = _7384;\n        _15858 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _15859 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _15860 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _15861 = clamp(s.hair_wrap, 0.0f, 1.0f) * _7384;\n        _15834 = true;\n    }\n    FaLayers _15890 = { _15834, _15835, _15836, _15837, _15838, _15839, _15840, _15841, i.world_normal, _15843, _15844, _15845, _15846, _15847, _15848, _15849, _15850, _15851, _15852, _15853, _15854, _15855, _15856, _15857, _15858, _15859, _15860, _15861 };\n    return _15890;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_964_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _6144 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _6144;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_964_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6796 = (1.0f - _964_fa_rpa_tile.w) - _964_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6801 = _964_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6796 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6801)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _964_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6796;\n            }\n        }\n        else\n        {\n            amb = _964_fa_ambient.xyz * _6796;\n        }\n    }\n    bool _6851 = _964_fa_rpa_tile.w > 0.0f;\n    if (_6851)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _964_fa_rpa_tile.xy;\n            float param_4 = _964_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _964_fa_rpa_tile.w);\n        }\n    }\n    bool _6882 = _964_fa_rpb_tile.w > 0.0f;\n    if (_6882)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _964_fa_rpb_tile.xy;\n            float param_7 = _964_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _964_fa_rpb_tile.w);\n        }\n    }\n    if ((_6801 || _6851) || _6882)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _12359 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _12364 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _12369 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _12374 = fa_light_texel(param_3);\n    bool _12377 = _12374.z < 0.5f;\n    bool _12385;\n    if (!_12377)\n    {\n        _12385 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _12385 = _12377;\n    }\n    if (_12385)\n    {\n        return 0.0f.xxx;\n    }\n    float _12392 = max(_12359.w, 9.9999997473787516355514526367188e-05f);\n    float3 _12395 = _12364.xyz;\n    float3 _12399 = _12359.xyz;\n    float3 _12403 = (fa_world_pos - _12399) / _12392.xxx;\n    float3 _12412 = min(_12403 + 0.5f.xxx, (_12395 - 0.5f.xxx) - _12403);\n    float _12421 = min(_12412.x, min(_12412.y, _12412.z));\n    if (!(_12421 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _12436 = _12395 - 1.0f.xxx;\n    float3 _12437 = clamp(_12403, 0.0f.xxx, _12436);\n    float3 _12445 = min(floor(_12437), max(_12395 - 2.0f.xxx, 0.0f.xxx));\n    float3 _12449 = _12437 - _12445;\n    float3 _12460 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _12392));\n    int _12465 = int(_12369.y + 0.5f);\n    float _12470 = 0.3257350027561187744140625f * n.y;\n    float _12474 = 0.3257350027561187744140625f * n.z;\n    float _12478 = 0.3257350027561187744140625f * n.x;\n    float _12485 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _12492 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _12501 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _12508 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _12521 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _12528 = 8 + int(_12374.w);\n    float _12555;\n    float _12568;\n    float _12582;\n    for (int k = 0; k < _12528; k++)\n    {\n        float _12541 = float(k & 1);\n        float _12545 = float((k >> 1) & 1);\n        float _12549 = float((k >> 2) & 1);\n        if (_12541 > 0.5f)\n        {\n            _12555 = _12449.x;\n        }\n        else\n        {\n            _12555 = 1.0f - _12449.x;\n        }\n        if (_12545 > 0.5f)\n        {\n            _12568 = _12449.y;\n        }\n        else\n        {\n            _12568 = 1.0f - _12449.y;\n        }\n        if (_12549 > 0.5f)\n        {\n            _12582 = _12449.z;\n        }\n        else\n        {\n            _12582 = 1.0f - _12449.z;\n        }\n        float _12592 = (_12555 * _12568) * _12582;\n        if (!(_12592 > 0.0f))\n        {\n            continue;\n        }\n        float3 _12605 = min(_12445 + float3(_12541, _12545, _12549), _12436);\n        int _12625 = int(((_12369.x + _12605.x) + (_12364.x * (_12605.y + (_12364.y * _12605.z)))) + 0.5f);\n        float2 _12639 = float2(float(_12625 % _12465) * 10.0f, 1024.0f + (float(_12625 / _12465) * 11.0f));\n        float2 param_4 = _12639 + float2(9.5f, 10.5f);\n        float4 _12647 = fa_gi_fetch(param_4);\n        bool _12650 = _12647.y < 0.5f;\n        bool _12659;\n        if (!_12650)\n        {\n            _12659 = _12647.x > _12374.y;\n        }\n        else\n        {\n            _12659 = _12650;\n        }\n        if (_12659)\n        {\n            continue;\n        }\n        float3 _12671 = _12460 - (_12399 + (_12605 * _12392));\n        float _12674 = length(_12671);\n        float3 _12680 = _12671 / max(_12674, 9.9999997473787516355514526367188e-05f).xxx;\n        float _12690 = max(9.9999997473787516355514526367188e-05f, (dot(-_12680, n) + 1.0f) * 0.5f);\n        float w = _12592 * (_12690 * _12690);\n        float3 param_5 = _12680;\n        float2 param_6 = (_12639 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _12709 = fa_gi_fetch(param_6);\n        float _12716 = _12674 / max(_12369.z, 9.9999997473787516355514526367188e-05f);\n        float _12719 = _12709.x;\n        if (_12716 > _12719)\n        {\n            float _12732 = max(_12709.y - (_12719 * _12719), 0.0f);\n            float _12737 = _12716 - _12719;\n            float _12746 = _12732 / max(_12732 + (_12737 * _12737), 9.9999999600419720025001879548654e-13f);\n            w *= ((_12746 * _12746) * _12746);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _12639 + float2(0.5f, 10.5f);\n        float2 param_8 = _12639 + float2(1.5f, 10.5f);\n        float2 param_9 = _12639 + float2(2.5f, 10.5f);\n        float2 param_10 = _12639 + float2(3.5f, 10.5f);\n        float2 param_11 = _12639 + float2(4.5f, 10.5f);\n        float2 param_12 = _12639 + float2(5.5f, 10.5f);\n        float2 param_13 = _12639 + float2(6.5f, 10.5f);\n        float2 param_14 = _12639 + float2(7.5f, 10.5f);\n        float2 param_15 = _12639 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _12470)) + (fa_gi_fetch(param_9).xyz * _12474)) + (fa_gi_fetch(param_10).xyz * _12478)) + (fa_gi_fetch(param_11).xyz * _12485)) + (fa_gi_fetch(param_12).xyz * _12492)) + (fa_gi_fetch(param_13).xyz * _12501)) + (fa_gi_fetch(param_14).xyz * _12508)) + (fa_gi_fetch(param_15).xyz * _12521)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_12421 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _12870;\n    if (_964_fa_gi.z > 0.5f)\n    {\n        _12870 = _12374.x;\n    }\n    else\n    {\n        _12870 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_12369.w * _12870);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _12890 = _964_fa_stereo_px.x > 0.0f;\n    bool _12898;\n    if (_12890)\n    {\n        _12898 = gl_FragCoord.x >= _964_fa_stereo_px.x;\n    }\n    else\n    {\n        _12898 = _12890;\n    }\n    float4 _12899;\n    if (_12898)\n    {\n        _12899 = _964_fa_camera_pos_r;\n    }\n    else\n    {\n        _12899 = _964_fa_camera_pos;\n    }\n    float3 _12911 = normalize(_12899.xyz - fa_world_pos);\n    int _12916 = int(_964_fa_gi.x + 0.5f);\n    int _12921 = int(_964_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _12921) && (k < 8); k++)\n    {\n        int param = _12916 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _12911;\n        float3 _12946 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _12951 = param_3 * left;\n        acc += (_12946 * _12951);\n        left -= _12951;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _14264 = 1.0f - fa_pv_cover;\n    float left = _14264;\n    if ((_964_fa_gi.y > 0.5f) && (_14264 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _14279 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _14279;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_964_fa_gi_px.x > 0.5f)\n    {\n        float4 _14320 = float4(fa_world_pos, 1.0f);\n        float2 _14339 = float2(dot(_964_fa_ct_vpx, _14320), dot(_964_fa_ct_vpy, _14320)) / max(dot(_964_fa_ct_vpw, _14320), 9.9999997473787516355514526367188e-05f).xx;\n        float _14348;\n        if (_964_fa_ct_a.y > 0.5f)\n        {\n            _14348 = (_14339.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _14348 = 0.5f - (_14339.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_14339.x * 0.5f) + 0.5f, _14348) * _964_fa_ct_a.zw), int2(0, 0), int2(_964_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_964_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _964_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_964_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_964_fa_cl_info.x) + int(_964_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_964_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8970;\n    if (fa_lm.z > 0.5f)\n    {\n        _8970 = 0.0f;\n    }\n    else\n    {\n        _8970 = (1.0f - clamp(_964_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _8986 = _964_fa_gi_px.y > 0.5f;\n    if ((_8970 >= 1.0f) && (!_8986))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _9001 = fa_light_texel(param_1);\n    bool _9016;\n    if (_8986)\n    {\n        _9016 = (int(_9001.y + 0.5f) & (int(_964_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _9016 = _8986;\n    }\n    if (_9016)\n    {\n        return 0.0f;\n    }\n    bool _9021 = _8970 < 1.0f;\n    bool _9027;\n    if (_9021)\n    {\n        _9027 = _9001.w > 0.5f;\n    }\n    else\n    {\n        _9027 = _9021;\n    }\n    return _9027 ? _8970 : 1.0f;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _9289 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _9295;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _9295 = normalize(_9289);\n    }\n    else\n    {\n        _9295 = normalize(_9289 - world_pos);\n    }\n    float3 _9310;\n    if (dot(gn, _9295) < 0.0f)\n    {\n        _9310 = -gn;\n    }\n    else\n    {\n        _9310 = gn;\n    }\n    return _9310;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _1032_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _1032_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1151 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1164 = (c - (ru * hx)) - p;\n        float3 _1170 = ru * (2.0f * hx);\n        float _1176 = max(dot(_1170, _1170), 9.9999999392252902907785028219223e-09f);\n        float _1180 = dot(_1164, _1170);\n        float t = clamp((-_1180) / _1176, 0.0f, 1.0f);\n        if (_1151)\n        {\n            float _1195 = dot(r, _1170);\n            float _1201 = _1176 - (_1195 * _1195);\n            if (abs(_1201) > (9.9999997473787516355514526367188e-06f * _1176))\n            {\n                t = clamp(((dot(r, _1164) * _1195) - _1180) / _1201, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1164) + (_1170 * t);\n    }\n    float3 q = p;\n    float _1233 = dot(r, axis);\n    bool _1241;\n    if (_1151)\n    {\n        _1241 = abs(_1233) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1241 = _1151;\n    }\n    if (_1241)\n    {\n        float _1251 = dot(c - p, axis) / _1233;\n        if (_1251 > 0.0f)\n        {\n            q = p + (r * _1251);\n        }\n    }\n    float3 _1264 = q - c;\n    float2 xy = float2(dot(_1264, ru), dot(_1264, uu));\n    if (shape > 0.5f)\n    {\n        float _1279 = length(xy);\n        if (_1279 > hx)\n        {\n            xy *= (hx / _1279);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _837 = abs(d);\n    float _839 = _837.x;\n    float _841 = _837.y;\n    bool _842 = _839 >= _841;\n    bool _850;\n    if (_842)\n    {\n        _850 = _839 >= _837.z;\n    }\n    else\n    {\n        _850 = _842;\n    }\n    int _851;\n    if (_850)\n    {\n        _851 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _864;\n        if (_841 >= _837.z)\n        {\n            _864 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _864 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _851 = _864;\n    }\n    return _851;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _1070 = dot(d, right);\n    float _1074 = dot(d, up);\n    float _1085;\n    if (((_1070 * _1070) + (_1074 * _1074)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _1085 = atan2(_1074, _1070) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _1085 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_1085 - floor(_1085)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1317 = fa_light_base(param);\n    bool _1321 = _964_fa_ambient.w > 4.5f;\n    int param_1 = _1317;\n    float4 _1325 = fa_light_texel(param_1);\n    int param_2 = _1317 + 1;\n    float4 _1330 = fa_light_texel(param_2);\n    float _1333 = _1330.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1343 = _1321 && (_1333 > 2.5f);\n    fa_light_is_area = _1343;\n    bool _1345 = _1333 < 0.5f;\n    float3 l;\n    if (_1345)\n    {\n        l = normalize(_1325.xyz);\n        if (_1321)\n        {\n            int param_3 = _1317 + 6;\n            float4 _1359 = fa_light_texel(param_3);\n            if (_1359.z > 0.5f)\n            {\n                int param_4 = _1317 + 4;\n                float4 _1369 = fa_light_texel(param_4);\n                int param_5 = _1317 + 5;\n                float4 _1374 = fa_light_texel(param_5);\n                float2 param_6 = _1359.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1369.xyz) * _1369.w, (-dot(world_pos, _1374.xyz)) * _1374.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1404 = _1325.xyz;\n        float3 _1406 = _1404 - world_pos;\n        float3 to_light = _1406;\n        float _1409 = length(_1406);\n        float reach = _1409;\n        bool front = true;\n        if (_1343)\n        {\n            int param_8 = _1317 + 7;\n            reach = max(_1409 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1317 + 4;\n            float4 _1433 = fa_light_texel(param_9);\n            int param_10 = _1317 + 5;\n            float4 _1438 = fa_light_texel(param_10);\n            int param_11 = _1317 + 6;\n            float4 _1443 = fa_light_texel(param_11);\n            float _1444 = _1443.w;\n            int param_12 = _1317 + 2;\n            float3 _1451 = normalize(fa_light_texel(param_12).xyz);\n            bool _1453 = _1444 > 1.5f;\n            bool _1461;\n            if (!_1453)\n            {\n                _1461 = dot(_1451, to_light) < 0.0f;\n            }\n            else\n            {\n                _1461 = _1453;\n            }\n            front = _1461;\n            float3 r = 0.0f.xxx;\n            bool _1467 = _964_fa_stereo_px.x > 0.0f;\n            bool _1478;\n            if (_1467)\n            {\n                _1478 = gl_FragCoord.x >= _964_fa_stereo_px.x;\n            }\n            else\n            {\n                _1478 = _1467;\n            }\n            float4 _1479;\n            if (_1478)\n            {\n                _1479 = _964_fa_camera_pos_r;\n            }\n            else\n            {\n                _1479 = _964_fa_camera_pos;\n            }\n            float3 _1492 = _1479.xyz - world_pos;\n            bool _1496 = dot(n, n) > 0.5f;\n            bool _1504;\n            if (_1496)\n            {\n                _1504 = dot(_1492, _1492) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1504 = _1496;\n            }\n            if (_1504)\n            {\n                r = reflect(-normalize(_1492), normalize(n));\n            }\n            float3 param_13 = _1404;\n            float3 param_14 = _1451;\n            float3 param_15 = _1433.xyz;\n            float3 param_16 = _1438.xyz;\n            float param_17 = _1433.w;\n            float param_18 = _1438.w;\n            float param_19 = _1444;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1540 = length(to_light);\n        dist = _1540;\n        l = to_light / max(_1540, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1554 = reach / max(_1325.w, 0.001000000047497451305389404296875f);\n        float _1560 = clamp(1.0f - (_1554 * _1554), 0.0f, 1.0f);\n        float _1562;\n        if (front)\n        {\n            _1562 = _1560 * _1560;\n        }\n        else\n        {\n            _1562 = 0.0f;\n        }\n        atten = _1562;\n        bool _1573 = _1333 < 2.5f;\n        if ((_1333 > 1.5f) && _1573)\n        {\n            int param_22 = _1317 + 2;\n            float4 _1581 = fa_light_texel(param_22);\n            float _1591 = _1581.w;\n            int param_23 = _1317 + 3;\n            float4 _1596 = fa_light_texel(param_23);\n            float _1597 = _1596.x;\n            float cos_inner = _1597;\n            if (_1597 > 1.5f)\n            {\n                cos_inner = lerp(_1591, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1591, cos_inner, dot(-l, normalize(_1581.xyz)));\n        }\n        if (_1321 && (_1333 < 1.5f))\n        {\n            int param_24 = _1317 + 6;\n            float4 _1621 = fa_light_texel(param_24);\n            if (_1621.z > 0.5f)\n            {\n                float3 _1629 = -to_light;\n                int param_25 = _1317 + 4;\n                int param_26 = _1317 + 5;\n                float3 _1643 = fa_light_texel(param_25).xyz;\n                float3 _1647 = fa_light_texel(param_26).xyz;\n                float3 _1656 = float3(dot(_1629, _1643), dot(_1629, _1647), dot(_1629, cross(_1643, _1647)));\n                float3 param_27 = _1656;\n                int _1660 = fa_cube_face(param_27);\n                int param_28 = _1660;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1687 = float2(dot(_1656, cross(param_29, param_30)), dot(_1656, param_30)) / max(dot(_1656, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1691 = _1660 / 3;\n                float2 param_31 = _1621.xy + (float2(float(_1660 - (_1691 * 3)), float(_1691)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1687.x), 0.5f - (0.5f * _1687.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1317 + 7;\n            float4 _1721 = fa_light_texel(param_33);\n            if (_1721.z > 0.5f)\n            {\n                int param_34 = _1317 + 2;\n                int param_35 = _1317 + 4;\n                int param_36 = _1317 + 5;\n                float2 param_37 = _1721.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1321 && _1573)\n            {\n                int param_42 = _1317 + 6;\n                float4 _1768 = fa_light_texel(param_42);\n                int param_43 = _1317 + 7;\n                float4 _1773 = fa_light_texel(param_43);\n                bool _1776 = _1768.z > 0.5f;\n                bool _1783;\n                if (!_1776)\n                {\n                    _1783 = _1773.z > 0.5f;\n                }\n                else\n                {\n                    _1783 = _1776;\n                }\n                if (_1783)\n                {\n                    int param_44 = _1317 + 2;\n                    float4 _1790 = fa_light_texel(param_44);\n                    float3 _1794 = normalize(_1790.xyz);\n                    int param_45 = _1317 + 4;\n                    float4 _1799 = fa_light_texel(param_45);\n                    int param_46 = _1317 + 5;\n                    float4 _1804 = fa_light_texel(param_46);\n                    if (_1776)\n                    {\n                        float3 _1812 = -to_light;\n                        float _1819 = _1790.w;\n                        float _1835 = 0.5f / max(dot(_1812, _1794) * (sqrt(max(1.0f - (_1819 * _1819), 0.0f)) / max(_1819, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1768.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1812, _1799.xyz) * _1835), 0.5f - (dot(_1812, _1804.xyz) * _1835));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1773.z > 0.5f)\n                    {\n                        float2 param_49 = _1773.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1794;\n                        float3 param_52 = _1799.xyz;\n                        float3 param_53 = _1804.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _15822 = _1330.xyz * atten;\n    if (_1321)\n    {\n        _15822 *= fa_light_tint;\n    }\n    int _1904;\n    if (_1345)\n    {\n        _1904 = 0;\n    }\n    else\n    {\n        _1904 = ((_1333 > 1.5f) && (_1333 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _15833 = { l, _15822, atten, 1.0f, dist, _1904 };\n    return _15833;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2648;\n    if (i == 0)\n    {\n        _2648 = _2660_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2666;\n        if (i == 1)\n        {\n            _2666 = _2660_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2674;\n            if (i == 2)\n            {\n                _2674 = _2660_fa_shadow_split.z;\n            }\n            else\n            {\n                _2674 = _2660_fa_shadow_split.w;\n            }\n            _2666 = _2674;\n        }\n        _2648 = _2666;\n    }\n    return _2648;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2660_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3116 = fa_vsm_texel(param);\n    int _3119 = entry & 3;\n    float _3122;\n    if (_3119 == 0)\n    {\n        _3122 = _3116.x;\n    }\n    else\n    {\n        float _3130;\n        if (_3119 == 1)\n        {\n            _3130 = _3116.y;\n        }\n        else\n        {\n            float _3138;\n            if (_3119 == 2)\n            {\n                _3138 = _3116.z;\n            }\n            else\n            {\n                _3138 = _3116.w;\n            }\n            _3130 = _3138;\n        }\n        _3122 = _3130;\n    }\n    return _3122;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3165 = 0.125f * exp2(float(level));\n    float _3171 = exp2(float(got - level));\n    float _3194 = _3165 * _3171;\n    return float4(_2660_fa_vsm_win[got].xy + (floor((page + floor(((_2660_fa_vsm_win[level].xy - _2660_fa_vsm_win[got].xy) / _3165.xx) + 0.5f.xx)) / _3171.xx) * _3194), _3194, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3213 = 0.125f * exp2(float(level));\n    float2 _3222 = floor((at - _2660_fa_vsm_win[level].xy) / _3213.xx);\n    float _3224 = _3222.x;\n    bool _3225 = _3224 < 0.0f;\n    bool _3232;\n    if (!_3225)\n    {\n        _3232 = _3222.y < 0.0f;\n    }\n    else\n    {\n        _3232 = _3225;\n    }\n    bool _3239;\n    if (!_3232)\n    {\n        _3239 = _3224 >= 64.0f;\n    }\n    else\n    {\n        _3239 = _3232;\n    }\n    bool _3246;\n    if (!_3239)\n    {\n        _3246 = _3222.y >= 64.0f;\n    }\n    else\n    {\n        _3246 = _3239;\n    }\n    if (_3246)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3262 = (int2(_2660_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3222)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3262.y * 64) + _3262.x;\n    float _3274 = fa_vsm_entry(param, param_1);\n    if (_3274 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3286 = (int(_3274 + 0.5f) >> 14) & 15;\n    if (_3286 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3286;\n        float2 param_4 = _3222;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3274);\n    }\n    return float4(_2660_fa_vsm_win[level].xy + (_3222 * _3213), _3213, _3274);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3323 = int(found.w + 0.5f);\n    int _3331 = (_3323 & 16383) - 1;\n    int _3337 = int(_2660_fa_vsm_az.w + 0.5f);\n    float _3341 = found.z * 0.0078125f;\n    float _3346;\n    if (_2660_fa_shadow_bias.y > 0.0f)\n    {\n        _3346 = _2660_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3346 = found.z * 0.01171875f;\n    }\n    float _3359 = _3346 * b.z;\n    int _3385 = _3331 / _3337;\n    float2 _3396 = float2(float(_3331 - (_3385 * _3337)), float(_3385)) * 136.0f;\n    uv = ((_3396 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3359)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2660_fa_vsm_atlas.xy;\n    rect = float4((_3396 + 0.5f.xx) / _2660_fa_vsm_atlas.xy, (_3396 + 135.5f.xx) / _2660_fa_vsm_atlas.xy);\n    float _3430 = max(_2660_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3435;\n    if (_2660_fa_shadow_bias.x > 0.0f)\n    {\n        _3435 = _2660_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3435 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3359)) - _2660_fa_vsm_ax.w) * _2660_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3435 * (1.0f + (0.5f * b.w))) / _3430), _3341, _3430, ((_3341 * min(b.w, 3.0f)) * 0.5f) / _3430);\n    fa_vsm_fresh = float(_3323 >> 18);\n    return (_3323 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2963 = max(_2660_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2968 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2974 = sqrt(1.0f - (_2968 * _2968));\n    float _2982 = min(_2974 / max(_2968, 0.20000000298023223876953125f), 4.0f);\n    float _2987;\n    if (_2660_fa_shadow_bias.y > 0.0f)\n    {\n        _2987 = _2660_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2987 = 1.5f * _2660_fa_shadow_info[ci].x;\n    }\n    float4 _3012 = mul(float4(world + (n * (_2987 * _2974)), 1.0f), _2660_fa_shadow_mat[ci]);\n    rect = _2660_fa_shadow_rect[ci];\n    uv = _3012.xy;\n    z = 0.0f.xxxx;\n    float _3020 = _3012.x;\n    bool _3023 = _3020 < rect.x;\n    bool _3032;\n    if (!_3023)\n    {\n        _3032 = _3020 > rect.z;\n    }\n    else\n    {\n        _3032 = _3023;\n    }\n    bool _3041;\n    if (!_3032)\n    {\n        _3041 = _3012.y < rect.y;\n    }\n    else\n    {\n        _3041 = _3032;\n    }\n    bool _3050;\n    if (!_3041)\n    {\n        _3050 = _3012.y > rect.w;\n    }\n    else\n    {\n        _3050 = _3041;\n    }\n    bool _3057;\n    if (!_3050)\n    {\n        _3057 = _3012.z > 1.0f;\n    }\n    else\n    {\n        _3057 = _3050;\n    }\n    if (_3057)\n    {\n        return false;\n    }\n    float _3066;\n    if (_2660_fa_shadow_bias.x > 0.0f)\n    {\n        _3066 = _2660_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3066 = 1.5f * _2660_fa_shadow_info[ci].x;\n    }\n    z = float4(_3012.z - ((_3066 * (1.0f + (0.5f * _2982))) / _2963), _2660_fa_shadow_info[ci].x, _2963, ((_2660_fa_shadow_info[ci].x * min(_2982, 3.0f)) * 0.5f) / _2963);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2707 = fa_shadow_depth(param, param_1);\n    float _2711;\n    if (conv.x < 0.5f)\n    {\n        _2711 = _2707;\n    }\n    else\n    {\n        _2711 = (conv.y * conv.z) / (conv.z - (_2707 * (conv.z - conv.y)));\n    }\n    return _2711;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2609;\n    if (gl_FragCoord.x >= _964_fa_stereo_px.x)\n    {\n        _2609 = _964_fa_stereo_px.x;\n    }\n    else\n    {\n        _2609 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2609, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2757 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2763 = float2(cos(_2757), sin(_2757));\n    float2 dir = _2763;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2772;\n        if (k < 0.0f)\n        {\n            _2772 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2772 = k;\n        }\n        float _2794 = clamp((_2772 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2812 = sqrt((float(i) + 0.5f) * 0.0625f) * _2794;\n            float2 param_3 = uv + (dir * (_2660_fa_shadow_bias.zw * _2812));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2826 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2826 < (zr - (_2812 * plane)))\n            {\n                sum += _2826;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2854 = sum / cnt;\n        float _2864;\n        if (k < 0.0f)\n        {\n            _2864 = (-k) / max(_2854, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2864 = k;\n        }\n        fa_shadow_want = ((max(zr - _2854, 0.0f) * unit) * _2864) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2763;\n    }\n    float lit = 0.0f;\n    int _2898 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2898; i_1++)\n    {\n        float _2917 = sqrt((float(i_1) + 0.5f) / float(_2898)) * radius;\n        float2 param_7 = uv + (dir * (_2660_fa_shadow_bias.zw * _2917));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2917 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2898);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_964_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4419 = int(_2660_fa_shadow_cfg.x + 0.5f);\n    if (_4419 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4428 = _2660_fa_shadow_lcfg.y > 0.5f;\n    float _4438 = dot(world - _2660_fa_shadow_eye.xyz, _2660_fa_shadow_fwd.xyz);\n    float _4441;\n    if (_4428)\n    {\n        _4441 = _2660_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4419 - 1;\n        _4441 = fa_shadow_split_at(param);\n    }\n    if (_4438 > _4441)\n    {\n        return 1.0f;\n    }\n    int _4463 = int(_2660_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4428)\n    {\n        int _4480 = int(_2660_fa_vsm_sel.w + 0.5f);\n        float _4495 = log2(max(((_2660_fa_vsm_sel.x * _4438) + _2660_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2660_fa_vsm_sel.z;\n        int _4500 = clamp(int(floor(_4495)), 0, _4480);\n        own = _4500;\n        if (((_2660_fa_shadow_cfg.y > 0.0f) && (_4495 > 0.0f)) && (_4500 < _4480))\n        {\n            t = clamp((frac(_4495) - (1.0f - _2660_fa_shadow_cfg.y)) / _2660_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4525 = (_4463 == 2) && (own < _4480);\n        wide = _4525;\n        int _4527;\n        if (_4525)\n        {\n            _4527 = min((own + 2), _4480);\n        }\n        else\n        {\n            _4527 = own;\n        }\n        m = _4527;\n        end = _4480 + 1;\n        tries = _4480 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4543 = _4419 > 1;\n        bool _4550;\n        if (_4543)\n        {\n            _4550 = _4438 > _2660_fa_shadow_split.x;\n        }\n        else\n        {\n            _4550 = _4543;\n        }\n        if (_4550)\n        {\n            m = 1;\n        }\n        bool _4554 = _4419 > 2;\n        bool _4561;\n        if (_4554)\n        {\n            _4561 = _4438 > _2660_fa_shadow_split.y;\n        }\n        else\n        {\n            _4561 = _4554;\n        }\n        if (_4561)\n        {\n            m = 2;\n        }\n        bool _4565 = _4419 > 3;\n        bool _4572;\n        if (_4565)\n        {\n            _4572 = _4438 > _2660_fa_shadow_split.z;\n        }\n        else\n        {\n            _4572 = _4565;\n        }\n        if (_4572)\n        {\n            m = 3;\n        }\n        int _4576 = min(_4419, 4);\n        end = _4576;\n        tries = _4576;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4428)\n    {\n        pa = float4(dot(world, _2660_fa_vsm_ax.xyz), dot(world, _2660_fa_vsm_ay.xyz), dot(n, _2660_fa_vsm_ax.xyz), dot(n, _2660_fa_vsm_ay.xyz));\n        float _4612 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4618 = sqrt(1.0f - (_4612 * _4612));\n        pb = float4(dot(world, _2660_fa_vsm_az.xyz), dot(n, _2660_fa_vsm_az.xyz), _4618, min(_4618 / max(_4612, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4711;\n    int _4782;\n    float _4810;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4428)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4665 = fa_vsm_page_at(param_1, param_2);\n            float _4667 = _4665.w;\n            bool _4668 = _4667 >= 0.0f;\n            has = _4668;\n            none = (_4667 > (-1.5f)) && (!_4668);\n            if (_4668)\n            {\n                float4 param_3 = _4665;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4688 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4688;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4704 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4704;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4711 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4711 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4463;\n            float param_25 = _2660_fa_shadow_cfg.w;\n            float param_26 = _4711;\n            float _4753 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4753;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4782 = end;\n            }\n            else\n            {\n                _4782 = m + 1;\n            }\n            m = _4782;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4428)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2660_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4810 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4810 = _2660_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4829 = _2660_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4810, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4438 - (fa_shadow_split_at(param_29) - _4829)) / _4829, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4428)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4428)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4878 = max(_2660_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2660_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4438 - (_2660_fa_shadow_split.x - _4878)) / _4878, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4899;\n        if ((found + 1) < _4419)\n        {\n            _4899 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4899 = 1.0f;\n        }\n        s = lerp(s, _4899, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5089 = _964_fa_ct_b.y > 0.5f;\n    bool _5095;\n    if (_5089)\n    {\n        _5095 = _964_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5095 = _5089;\n    }\n    if (_5095)\n    {\n        float _5109 = dot(_964_fa_ct_fwd.xyz, fa_world_pos) + _964_fa_ct_fwd.w;\n        float4 _5117 = float4(fa_world_pos, 1.0f);\n        float _5123 = dot(_964_fa_ct_vpw, _5117);\n        if (_5123 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5142 = float2(dot(_964_fa_ct_vpx, _5117), dot(_964_fa_ct_vpy, _5117)) / _5123.xx;\n            float _5147 = (_5142.x * 0.5f) + 0.5f;\n            float _5151;\n            if (_964_fa_ct_a.y > 0.5f)\n            {\n                _5151 = (_5142.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5151 = 0.5f - (_5142.y * 0.5f);\n            }\n            bool _5167 = _5147 >= 0.0f;\n            bool _5173;\n            if (_5167)\n            {\n                _5173 = _5147 < 1.0f;\n            }\n            else\n            {\n                _5173 = _5167;\n            }\n            bool _5179;\n            if (_5173)\n            {\n                _5179 = _5151 >= 0.0f;\n            }\n            else\n            {\n                _5179 = _5173;\n            }\n            bool _5185;\n            if (_5179)\n            {\n                _5185 = _5151 < 1.0f;\n            }\n            else\n            {\n                _5185 = _5179;\n            }\n            if (_5185)\n            {\n                int2 _5201 = clamp(int2(float2(_5147, _5151) * _964_fa_ct_a.zw), int2(0, 0), int2(_964_fa_ct_a.zw) - int2(1, 1));\n                float4 _5209 = fa_screen_tex.Load(int3(_5201, 0));\n                bool _5212 = _5209.w > 0.5f;\n                bool _5228;\n                if (_5212)\n                {\n                    _5228 = abs(_5109 - _5209.x) <= (((0.00200000009499490261077880859375f * _5109) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5228 = _5212;\n                }\n                if (_5228)\n                {\n                    rt_hit = true;\n                    rt_vis = _5209.y;\n                    if (_964_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _5248 = fa_screen_tex.Load(int3(_5201 + int2(int(_964_fa_ct_a.z), 0), 0));\n                        float _5249 = _5248.x;\n                        if (_5249 < 16777214.0f)\n                        {\n                            float param = _5249;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5262 = _964_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _5262)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5275 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5275;\n    }\n    if (rt_hit)\n    {\n        float _5280;\n        if (_5262)\n        {\n            _5280 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5280 = rt_vis;\n        }\n        return _5280;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5298 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5305 = fa_screen_tex.Load(int3(_5298, 0));\n    bool _5308 = _5305.w > 0.5f;\n    bool _5318;\n    if (_5308)\n    {\n        _5318 = abs(d - _5305.x) <= tol;\n    }\n    else\n    {\n        _5318 = _5308;\n    }\n    if (_5318)\n    {\n        best = min(best, mod(floor(_5305.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5298;\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3494 = int(face.y + 0.5f);\n    int _3505 = 32 >> _3494;\n    int _3508 = 32 >> ((want < _3494) ? _3494 : want);\n    int n = _3508;\n    float2 _3520 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3532 = int2(clamp(floor(_3520 * float(_3508)), 0.0f.xx, float(_3508 - 1).xx));\n    int2 page = _3532;\n    int _3550 = (((((_3505 * _3505) - (_3508 * _3508)) * 4) / 3) + (_3532.y * _3508)) + _3532.x;\n    int param = int(face.x + 0.5f) + (_3550 >> 2);\n    float4 _3560 = fa_light_texel(param);\n    int _3563 = _3550 & 3;\n    float _3567;\n    if (_3563 == 0)\n    {\n        _3567 = _3560.x;\n    }\n    else\n    {\n        float _3575;\n        if (_3563 == 1)\n        {\n            _3575 = _3560.y;\n        }\n        else\n        {\n            float _3583;\n            if (_3563 == 2)\n            {\n                _3583 = _3560.z;\n            }\n            else\n            {\n                _3583 = _3560.w;\n            }\n            _3575 = _3583;\n        }\n        _3567 = _3575;\n    }\n    if (_3567 < 0.5f)\n    {\n        return -1;\n    }\n    int _3602 = int(_3567 + 0.5f);\n    int _3606 = (_3602 >> 14) & 15;\n    int _3608 = 32 >> _3606;\n    n = _3608;\n    float _3611 = float(_3608);\n    page = int2(clamp(floor(_3520 * _3611), 0.0f.xx, float(_3608 - 1).xx));\n    int _3623 = (_3602 & 16383) - 1;\n    int _3628 = int(_2660_fa_vsm_az.w + 0.5f);\n    float _3639 = ((2.0f * face.z) * q.z) / (_3611 * 128.0f);\n    float _3644;\n    if (biases.y > 0.0f)\n    {\n        _3644 = biases.y;\n    }\n    else\n    {\n        _3644 = 1.5f * _3639;\n    }\n    float3 _3658 = q + (dq * _3644);\n    float _3666 = _3658.z;\n    int _3686 = _3623 / _3628;\n    float2 _3696 = float2(float(_3623 - (_3686 * _3628)), float(_3686)) * 136.0f;\n    uv = ((_3696 + 4.0f.xx) + clamp(((((_3658.xy / ((2.0f * face.z) * max(_3666, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2660_fa_vsm_atlas.xy;\n    rect = float4((_3696 + 0.5f.xx) / _2660_fa_vsm_atlas.xy, (_3696 + 135.5f.xx) / _2660_fa_vsm_atlas.xy);\n    float _3726;\n    if (biases.x > 0.0f)\n    {\n        _3726 = biases.x;\n    }\n    else\n    {\n        _3726 = 1.5f * _3639;\n    }\n    z = float4(_3666 - (_3726 * (1.0f + (0.5f * biases.z))), _3639, (_3639 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3602 >> 18);\n    return _3606;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3760 = _964_fa_pbr.z < 0.5f;\n    bool _3767;\n    if (!_3760)\n    {\n        _3767 = _2660_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3767 = _3760;\n    }\n    if (_3767)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2660_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3780 = fa_light_texel(param);\n    float _3781 = _3780.x;\n    if (_3781 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3790 = int(_3781 + 0.5f);\n    int param_1 = _3790;\n    float4 _3794 = fa_light_texel(param_1);\n    int param_2 = _3790 + 1;\n    float4 _3799 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3802 = _3794.y;\n    if (_3802 > 0.0f)\n    {\n        float _3819 = 1.0f - smoothstep(0.75f * _3802, _3802, length(world - _2660_fa_shadow_eye.xyz));\n        fade = _3819;\n        if (_3819 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3827 = _3794.x;\n    bool _3828 = _3827 > 2.5f;\n    int face = 0;\n    bool _3832 = _3827 > 3.5f;\n    bool _3844;\n    if (!_3832)\n    {\n        bool _3837 = !_3828;\n        bool _3843;\n        if (_3837)\n        {\n            _3843 = _3827 > 1.5f;\n        }\n        else\n        {\n            _3843 = _3837;\n        }\n        _3844 = _3843;\n    }\n    else\n    {\n        _3844 = _3832;\n    }\n    if (_3844)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3858 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3864 = sqrt(1.0f - (_3858 * _3858));\n    int _3869 = int(_3794.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3828)\n    {\n        int param_4 = _3790 + 2;\n        float4 _3888 = fa_light_texel(param_4);\n        int param_5 = (_3790 + 3) + face;\n        float4 _3895 = fa_light_texel(param_5);\n        if (_3895.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3906 = world - lpos;\n        float3 axis;\n        if (_3832)\n        {\n            int param_6 = face;\n            float3 param_7 = _3906;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3864;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3790 + 4;\n            float3 _3936 = fa_light_texel(param_12).xyz;\n            int param_13 = _3790 + 5;\n            float3 _3942 = fa_light_texel(param_13).xyz;\n            int param_14 = _3790 + 6;\n            float3 _3948 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3906, _3936), dot(_3906, _3942), dot(_3906, _3948));\n            float3 _3968 = float3(dot(n, _3936), dot(n, _3942), dot(n, _3948));\n            axis = _3968;\n            dq = _3968 * _3864;\n        }\n        planes = _3888.xy;\n        bool _3978 = q.z < _3888.x;\n        bool _3987;\n        if (!_3978)\n        {\n            _3987 = q.z > planes.y;\n        }\n        else\n        {\n            _3987 = _3978;\n        }\n        bool _4000;\n        if (!_3987)\n        {\n            _4000 = abs(q.x) > (_3888.w * q.z);\n        }\n        else\n        {\n            _4000 = _3987;\n        }\n        bool _4013;\n        if (!_4000)\n        {\n            _4013 = abs(q.y) > (_3888.w * q.z);\n        }\n        else\n        {\n            _4013 = _4000;\n        }\n        if (_4013)\n        {\n            return 1.0f;\n        }\n        float _4020 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3799.xy, min(sqrt(1.0f - (_4020 * _4020)) / max(abs(dot(n, _3906)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3895.xy, _3888.w, 0.0f);\n        int _4093 = clamp(int(floor(log2(max(max((_2660_fa_vsm_sel.x * dot(world - _2660_fa_shadow_eye.xyz, _2660_fa_shadow_fwd.xyz)) + _2660_fa_vsm_sel.y, 0.0f) / max(_3888.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3799.z)), int(_3895.z + 0.5f), 5);\n        own = _4093;\n        bool _4098 = (_3869 == 2) && (_4093 < 5);\n        wide = _4098;\n        tries = _4098 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4107 = (_3790 + 2) + (face * 6);\n        int param_15 = _4107;\n        int param_16 = _4107 + 1;\n        int param_17 = _4107 + 3;\n        float4 _4121 = fa_light_texel(param_17);\n        int param_18 = _4107 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4107 + 5;\n        float4 _4130 = fa_light_texel(param_19);\n        float _4142 = _4130.x * max(dot(_4121, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4159 = clamp(dot(n, _4121.xyz), -1.0f, 1.0f);\n        float _4178 = min(sqrt(1.0f - (_4159 * _4159)) / max(abs(dot(n, world - lpos)) / max(dot(_4121, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4181 = _3799.y;\n        float _4183;\n        if (_4181 > 0.0f)\n        {\n            _4183 = _4181;\n        }\n        else\n        {\n            _4183 = 1.5f * _4142;\n        }\n        float4 _4203 = float4(world + (n * (_4183 * _3864)), 1.0f);\n        float _4207 = dot(_4121, _4203);\n        if (_4207 < _4130.y)\n        {\n            return 1.0f;\n        }\n        float2 _4224 = float2(dot(fa_light_texel(param_15), _4203), dot(fa_light_texel(param_16), _4203)) / _4207.xx;\n        uv = _4224;\n        bool _4229 = _4224.x < rect.x;\n        bool _4238;\n        if (!_4229)\n        {\n            _4238 = uv.x > rect.z;\n        }\n        else\n        {\n            _4238 = _4229;\n        }\n        bool _4247;\n        if (!_4238)\n        {\n            _4247 = uv.y < rect.y;\n        }\n        else\n        {\n            _4247 = _4238;\n        }\n        bool _4256;\n        if (!_4247)\n        {\n            _4256 = uv.y > rect.w;\n        }\n        else\n        {\n            _4256 = _4247;\n        }\n        if (_4256)\n        {\n            return 1.0f;\n        }\n        float _4262 = _3799.x;\n        float _4264;\n        if (_4262 > 0.0f)\n        {\n            _4264 = _4262;\n        }\n        else\n        {\n            _4264 = 1.5f * _4142;\n        }\n        z = float4(_4207 - (_4264 * (1.0f + (0.5f * _4178))), _4142, (_4142 * min(_4178, 3.0f)) * 0.5f, 0.0f);\n        planes = _4130.yz;\n    }\n    float s = -1.0f;\n    int _4304;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4336;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3828)\n        {\n            if (wide)\n            {\n                _4304 = min((own + 2), 5);\n            }\n            else\n            {\n                _4304 = own;\n            }\n            int param_20 = _4304;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4325 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4325;\n            if (_4325 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4336 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4336 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3869;\n        float param_37 = _3794.w;\n        float param_38 = _4336;\n        float _4379 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4379 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4379;\n        if (_3828)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4399;\n    if (s < 0.0f)\n    {\n        _4399 = 1.0f;\n    }\n    else\n    {\n        _4399 = lerp(1.0f, s, fade);\n    }\n    return _4399;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5681 = _964_fa_ct_b.w > 0.5f;\n    bool _5687;\n    if (_5681)\n    {\n        _5687 = _964_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5687 = _5681;\n    }\n    bool _5693;\n    if (_5687)\n    {\n        _5693 = _2660_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5693 = _5687;\n    }\n    if (_5693)\n    {\n        int param = (int(_2660_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5705 = fa_light_texel(param);\n        float _5706 = _5705.z;\n        if (_5706 > 0.5f)\n        {\n            traced = true;\n            float _5719 = dot(_964_fa_ct_fwd.xyz, world) + _964_fa_ct_fwd.w;\n            float _5724 = fa_rt_slope;\n            float _5725 = ((0.00200000009499490261077880859375f * _5719) + 0.00999999977648258209228515625f) + _5724;\n            float4 _5731 = float4(world, 1.0f);\n            float _5736 = dot(_964_fa_ct_vpw, _5731);\n            if (_5736 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5753 = float2(dot(_964_fa_ct_vpx, _5731), dot(_964_fa_ct_vpy, _5731)) / _5736.xx;\n                float _5758 = (_5753.x * 0.5f) + 0.5f;\n                float _5762;\n                if (_964_fa_ct_a.y > 0.5f)\n                {\n                    _5762 = (_5753.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5762 = 0.5f - (_5753.y * 0.5f);\n                }\n                bool _5778 = _5758 >= 0.0f;\n                bool _5784;\n                if (_5778)\n                {\n                    _5784 = _5758 < 1.0f;\n                }\n                else\n                {\n                    _5784 = _5778;\n                }\n                bool _5790;\n                if (_5784)\n                {\n                    _5790 = _5762 >= 0.0f;\n                }\n                else\n                {\n                    _5790 = _5784;\n                }\n                bool _5796;\n                if (_5790)\n                {\n                    _5796 = _5762 < 1.0f;\n                }\n                else\n                {\n                    _5796 = _5790;\n                }\n                if (_5796)\n                {\n                    int2 _5803 = int2(_964_fa_ct_a.zw);\n                    int2 _5814 = clamp(int2(float2(_5758, _5762) * _964_fa_ct_a.zw), int2(0, 0), _5803 - int2(1, 1));\n                    bool _5817 = _5706 < 1.5f;\n                    float _5818;\n                    if (_5817)\n                    {\n                        _5818 = 1.0f;\n                    }\n                    else\n                    {\n                        _5818 = (_5706 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5832 = fa_screen_tex.Load(int3(_5814, 0));\n                    bool _5835 = _5832.w > 0.5f;\n                    bool _5845;\n                    if (_5835)\n                    {\n                        _5845 = abs(_5719 - _5832.x) <= _5725;\n                    }\n                    else\n                    {\n                        _5845 = _5835;\n                    }\n                    if (_5845)\n                    {\n                        best = mod(floor(_5832.z / _5818), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5814;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5814 + int2(-1, -1);\n                        int2 param_2 = _5803;\n                        float param_3 = _5719;\n                        float param_4 = _5725;\n                        float param_5 = _5818;\n                        float param_6 = best;\n                        float _5870 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5870;\n                        int2 param_7 = _5814 + int2(0, -1);\n                        int2 param_8 = _5803;\n                        float param_9 = _5719;\n                        float param_10 = _5725;\n                        float param_11 = _5818;\n                        float param_12 = _5870;\n                        float _5884 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5884;\n                        int2 param_13 = _5814 + int2(1, -1);\n                        int2 param_14 = _5803;\n                        float param_15 = _5719;\n                        float param_16 = _5725;\n                        float param_17 = _5818;\n                        float param_18 = _5884;\n                        float _5898 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5898;\n                        int2 param_19 = _5814 + int2(-1, 0);\n                        int2 param_20 = _5803;\n                        float param_21 = _5719;\n                        float param_22 = _5725;\n                        float param_23 = _5818;\n                        float param_24 = _5898;\n                        float _5912 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5912;\n                        int2 param_25 = _5814 + int2(1, 0);\n                        int2 param_26 = _5803;\n                        float param_27 = _5719;\n                        float param_28 = _5725;\n                        float param_29 = _5818;\n                        float param_30 = _5912;\n                        float _5926 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5926;\n                        int2 param_31 = _5814 + int2(-1, 1);\n                        int2 param_32 = _5803;\n                        float param_33 = _5719;\n                        float param_34 = _5725;\n                        float param_35 = _5818;\n                        float param_36 = _5926;\n                        float _5940 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5940;\n                        int2 param_37 = _5814 + int2(0, 1);\n                        int2 param_38 = _5803;\n                        float param_39 = _5719;\n                        float param_40 = _5725;\n                        float param_41 = _5818;\n                        float param_42 = _5940;\n                        float _5954 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5954;\n                        int2 param_43 = _5814 + int2(1, 1);\n                        int2 param_44 = _5803;\n                        float param_45 = _5719;\n                        float param_46 = _5725;\n                        float param_47 = _5818;\n                        float param_48 = _5954;\n                        float _5968 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5968;\n                    }\n                    if ((_964_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _5987 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_5803.x, 0), 0));\n                        float _5991;\n                        if (_5817)\n                        {\n                            _5991 = _5987.y;\n                        }\n                        else\n                        {\n                            float _5999;\n                            if (_5706 < 2.5f)\n                            {\n                                _5999 = _5987.z;\n                            }\n                            else\n                            {\n                                _5999 = _5987.w;\n                            }\n                            _5991 = _5999;\n                        }\n                        if (_5991 < 16777214.0f)\n                        {\n                            float param_49 = _5991;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _6018 = !traced;\n    bool _6025;\n    if (!_6018)\n    {\n        _6025 = _964_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _6025 = _6018;\n    }\n    if (_6025)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _6038 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _6038;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _8169 = _964_fa_ct_a.x < 0.5f;\n    bool _8176;\n    if (!_8169)\n    {\n        _8176 = _2660_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _8176 = _8169;\n    }\n    if (_8176)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2660_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _8189 = fa_light_texel(param);\n    float _8190 = _8189.y;\n    float len = _8190;\n    if (_8190 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _8200 = _964_fa_stereo_px.x > 0.0f;\n    bool _8208;\n    if (_8200)\n    {\n        _8208 = gl_FragCoord.x >= _964_fa_stereo_px.x;\n    }\n    else\n    {\n        _8208 = _8200;\n    }\n    float4 _8209;\n    if (_8208)\n    {\n        _8209 = _964_fa_camera_pos_r;\n    }\n    else\n    {\n        _8209 = _964_fa_camera_pos;\n    }\n    float _8220 = length(world - _8209.xyz);\n    float _8229 = 1.0f - smoothstep(0.5f * _964_fa_ct_b.x, _964_fa_ct_b.x, _8220);\n    if (_8229 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _8235 = len;\n    float _8238 = min(_8235, 0.89999997615814208984375f * dist);\n    len = _8238;\n    float _8243 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _8220);\n    float _8248 = _8243 + (0.5f * _8238);\n    float3 _8254 = world + (gn * _8243);\n    float _8256 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _8317;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8271 = (float(k) + _8256) * 0.083333335816860198974609375f;\n        float3 _8279 = _8254 + (l * (_8271 * len));\n        float4 _8285 = float4(_8279, 1.0f);\n        float _8290 = dot(_964_fa_ct_vpw, _8285);\n        if (_8290 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _8308 = float2(dot(_964_fa_ct_vpx, _8285), dot(_964_fa_ct_vpy, _8285)) / _8290.xx;\n        float _8312 = _8308.x * 0.5f;\n        float _8313 = _8312 + 0.5f;\n        if (_964_fa_ct_a.y > 0.5f)\n        {\n            _8317 = (_8308.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8317 = 0.5f - (_8308.y * 0.5f);\n        }\n        bool _8333 = _8313 < 0.0f;\n        bool _8340;\n        if (!_8333)\n        {\n            _8340 = _8313 >= 1.0f;\n        }\n        else\n        {\n            _8340 = _8333;\n        }\n        bool _8347;\n        if (!_8340)\n        {\n            _8347 = _8317 < 0.0f;\n        }\n        else\n        {\n            _8347 = _8340;\n        }\n        bool _8354;\n        if (!_8347)\n        {\n            _8354 = _8317 >= 1.0f;\n        }\n        else\n        {\n            _8354 = _8347;\n        }\n        if (_8354)\n        {\n            break;\n        }\n        float4 _8378 = fa_screen_tex.Load(int3(clamp(int2(float2(_8313, _8317) * _964_fa_ct_a.zw), int2(0, 0), int2(_964_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_8378.w < 0.5f)\n        {\n            continue;\n        }\n        float _8396 = (dot(_964_fa_ct_fwd.xyz, _8279) + _964_fa_ct_fwd.w) - _8378.x;\n        if ((_8396 > _8243) && (_8396 < _8248))\n        {\n            occ = max(occ, (1.0f - (_8271 * _8271)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_8313, 0.5f - _8312), min(_8317, 1.0f - _8317))));\n        }\n    }\n    return 1.0f - (occ * _8229);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _9094 = fa_baked_keep(param);\n    if (_9094 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _15903 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _15903;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _9120 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _15905 = _9120.color;\n    float _15906 = _9120.attenuation;\n    float _15907 = _9120.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _9124 = shadow_always || fa_light_is_area;\n    bool _9131;\n    if (!_9124)\n    {\n        _9131 = _2660_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _9131 = _9124;\n    }\n    bool _9140;\n    if (!_9131)\n    {\n        _9140 = dot(seen, _9120.direction) > 0.0f;\n    }\n    else\n    {\n        _9140 = _9131;\n    }\n    bool _9149;\n    if (!_9140)\n    {\n        _9149 = dot(coat, _9120.direction) > 0.0f;\n    }\n    else\n    {\n        _9149 = _9140;\n    }\n    bool _9156;\n    if (_9149)\n    {\n        _9156 = _9120.type == 0;\n    }\n    else\n    {\n        _9156 = _9149;\n    }\n    if (_9156 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _9120.direction;\n        float _9167 = fa_shadow_factor(param_5, param_6);\n        _15907 = _9167;\n        _15905 = (_15905 * _9167) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9184;\n        if (_9149)\n        {\n            _9184 = _9120.type != 0;\n        }\n        else\n        {\n            _9184 = _9149;\n        }\n        bool _9190;\n        if (_9184)\n        {\n            _9190 = _15906 > 0.0f;\n        }\n        else\n        {\n            _9190 = _9184;\n        }\n        if (_9190)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _9120.direction;\n            float _9209 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _15907 = _9209;\n            _15905 = (_15905 * _9209) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9228;\n    if (_9149)\n    {\n        _9228 = _964_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _9228 = _9149;\n    }\n    bool _9234;\n    if (_9228)\n    {\n        _9234 = _15906 > 0.0f;\n    }\n    else\n    {\n        _9234 = _9228;\n    }\n    if (_9234)\n    {\n        float _9241;\n        if (_9120.type == 0)\n        {\n            _9241 = 1000000000.0f;\n        }\n        else\n        {\n            _9241 = _9120._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _9120.direction;\n        float param_18 = _9241;\n        float _9259 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _15907 *= _9259;\n        _15905 *= _9259;\n    }\n    float _9272 = _15906;\n    float _9273 = _9272 * _9094;\n    _15906 = _9273;\n    float3 _9277 = _15905;\n    float3 _9278 = _9277 * _9094;\n    _15905 = _9278;\n    LightSample _15922 = { _9120.direction, _9278, _9273, _15907, _9120._distance, _9120.type };\n    return _15922;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _9349 = v - (n * dot(v, n));\n    float3 t = _9349;\n    float _9353 = dot(_9349, _9349);\n    float l2 = _9353;\n    if (_9353 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _9363;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _9363 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _9363 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _9363;\n        l2 = dot(_9363, _9363);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _9750;\n    if ((j == 0) || (j == 7))\n    {\n        _9750 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9760;\n        if ((j == 3) || (j == 4))\n        {\n            _9760 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9760 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9750 = _9760;\n    }\n    float _9781;\n    if ((j == 1) || (j == 2))\n    {\n        _9781 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9790;\n        if ((j == 5) || (j == 6))\n        {\n            _9790 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9790 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9781 = _9790;\n    }\n    return (pc + (ex * _9750)) + (ey * _9781);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _9398 = dot(a, a);\n    float _9402 = dot(b, b);\n    if ((_9398 < 1.0000000195414813782625560981111e-24f) || (_9402 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9416 = a * rsqrt(_9398);\n    float3 _9421 = b * rsqrt(_9402);\n    float _9425 = dot(_9416, _9421);\n    float _9428 = abs(_9425);\n    float g = (((((((((((0.0416471660137176513671875f * _9428) - 0.1924748718738555908203125f) * _9428) + 0.4179156124591827392578125f) * _9428) - 0.616057217121124267578125f) * _9428) + 0.777722418308258056640625f) * _9428) - 0.999542415142059326171875f) * _9428) + 1.570791721343994140625f;\n    if (_9425 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_9425 * _9425), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_9416, _9421) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _9485 = a.z > 0.0f;\n    bool _9489 = b.z > 0.0f;\n    if (_9485 && _9489)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9485 != _9489)\n        {\n            float3 _9524 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9524.z = 0.0f;\n            if (_9485)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9524;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9524;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _9524;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9524;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _9573 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9599 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9625 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9651 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _9573;\n    float3 param_1 = _9599;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9599;\n    float3 param_7 = _9625;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9625;\n    float3 param_13 = _9651;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9651;\n    float3 param_19 = _9573;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _9819 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _9837;\n    for (int k = 0; k < (2 * _9819); k++)\n    {\n        bool _9834 = k >= _9819;\n        if (_9834)\n        {\n            _9837 = k - _9819;\n        }\n        else\n        {\n            _9837 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9819 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9883 = 2 * _9837;\n            int param_4 = _9883 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9883 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9883 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _9920 = _9834.xxxx;\n        float4 param_16 = float4(_9920.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _9920.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _9920.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _9920.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9931 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9834)\n        {\n            float2 _16242 = sum;\n            _16242.y = _16242.y + _9931;\n            sum = _16242;\n        }\n        else\n        {\n            float2 _16245 = sum;\n            _16245.x = _16245.x + _9931;\n            sum = _16245;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9955 = fa_light_base(param);\n    int param_1 = _9955;\n    int param_2 = _9955 + 1;\n    int param_3 = _9955 + 2;\n    int param_4 = _9955 + 4;\n    float4 _9977 = fa_light_texel(param_4);\n    int param_5 = _9955 + 5;\n    float4 _9982 = fa_light_texel(param_5);\n    int param_6 = _9955 + 6;\n    float4 _9987 = fa_light_texel(param_6);\n    float _9988 = _9987.w;\n    float3 _9993 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9995 = _9988 < 1.5f;\n    bool _10002;\n    if (_9995)\n    {\n        _10002 = dot(normalize(fa_light_texel(param_3).xyz), _9993) >= 0.0f;\n    }\n    else\n    {\n        _10002 = _9995;\n    }\n    if (_10002)\n    {\n        return 0.0f.xxx;\n    }\n    bool _10011 = (_9988 > 0.5f) && _9995;\n    float _10015 = _10011 ? 1.0539000034332275390625f : 1.0f;\n    float3 _10018 = _9977.xyz;\n    float _10020 = _9977.w;\n    float3 _10026 = _9982.xyz;\n    float _10028 = _9982.w;\n    float3 up = _10026 * (_10028 * _10015);\n    float _10034;\n    if (_10011)\n    {\n        _10034 = (3.1415927410125732421875f * _10020) * _10020;\n    }\n    else\n    {\n        _10034 = (4.0f * _10020) * _10028;\n    }\n    if (_9988 > 1.5f)\n    {\n        float3 _10060 = cross(_10018, -_9993);\n        float3 perp = _10060;\n        float _10064 = dot(_10060, _10060);\n        float3 _10067;\n        if (_10064 > 1.0000000133514319600180897396058e-10f)\n        {\n            _10067 = perp * rsqrt(_10064);\n        }\n        else\n        {\n            _10067 = _10026;\n        }\n        perp = _10067;\n        up = _10067 * _10028;\n    }\n    float _10088 = max(_10034, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _10098 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _10098;\n    float3 param_10 = n;\n    float3 param_11 = _9993;\n    float3 param_12 = _10098;\n    float3 param_13 = n;\n    float3 param_14 = _10018 * (_10020 * _10015);\n    float3 param_15 = _10098;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _10129 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _10129;\n    float2 param_21 = _10129 + float2(64.0f, 0.0f);\n    float4 _10139 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9988;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _10151 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10151.x) + (((f0 * _10139.x) + ((f90.xxx - f0) * _10139.y)) * _10151.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_9993, _9993)) + _10088) / _10088) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7780 = 1.0f / alpha;\n    return ((2.0f + _7780) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _7780)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _7815 = max(dot(L.nc, l), 0.0f);\n    float _7821 = max(dot(L.nc, h), 0.0f);\n    float _7830 = ((_7821 * _7821) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _7830) * _7830)) * (0.5f / max(lerp((2.0f * _7815) * L.coat_ndv, _7815 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _7815)) * _7815;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _10188;\n    if (L.sheen_on)\n    {\n        _10188 = L.sheen_scale;\n    }\n    else\n    {\n        _10188 = 1.0f;\n    }\n    float3 result = base * (L.keep * _10188);\n    float3 _10201 = normalize(l + v);\n    int param = li;\n    float3 _10212 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10221 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10201), 0.0f);\n        float param_3 = _10221;\n        float param_4 = ndv;\n        result += ((L.sheen * _10212) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _10221)) * _10221) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _10201;\n        float param_8 = max(dot(v, _10201), 0.0f);\n        result += (_10212 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7683 = tdh / at;\n    float _7687 = bdh / ab;\n    float _7699 = ((_7683 * _7683) + (_7687 * _7687)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _7699) * _7699);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _7883 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _7887 = max(_7883 * 0.25f, 1.0f);\n    float _7909 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7913 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _7909) * pow(sqrt(max(1.0f - (_7909 * _7909), 0.0f)), _7883)) * (_7883 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _7913) * pow(sqrt(max(1.0f - (_7913 * _7913), 0.0f)), _7887)) * (_7887 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7960 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _7973 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8039 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _8039) * _8039);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_7973 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7960);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7973;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_7973 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7960, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _7960));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(int2 p, int2 size, float d)\n{\n    int2 _5339 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5346 = fa_screen_tex.Load(int3(_5339, 0));\n    float _5352 = abs(d - _5346.x);\n    if ((_5346.w > 0.5f) && (_5352 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5352;\n        fa_rt_many_px = _5339;\n    }\n}\n\nfloat3 fa_rt_many(float3 world, float3 diffuse_color, float3 spec_color)\n{\n    float4 _5369 = float4(world, 1.0f);\n    float2 _5388 = float2(dot(_964_fa_ct_vpx, _5369), dot(_964_fa_ct_vpy, _5369)) / max(dot(_964_fa_ct_vpw, _5369), 9.9999997473787516355514526367188e-05f).xx;\n    float _5397;\n    if (_964_fa_ct_a.y > 0.5f)\n    {\n        _5397 = (_5388.y * 0.5f) + 0.5f;\n    }\n    else\n    {\n        _5397 = 0.5f - (_5388.y * 0.5f);\n    }\n    int2 _5415 = int2(_964_fa_ct_a.zw);\n    int2 _5426 = clamp(int2(float2((_5388.x * 0.5f) + 0.5f, _5397) * _964_fa_ct_a.zw), int2(0, 0), _5415 - int2(1, 1));\n    float _5435 = dot(_964_fa_ct_fwd.xyz, world) + _964_fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    int2 param = _5426;\n    int2 param_1 = _5415;\n    float param_2 = _5435;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625f + (0.0040000001899898052215576171875f * _5435)))\n    {\n        int2 param_3 = _5426 + int2(-1, 0);\n        int2 param_4 = _5415;\n        float param_5 = _5435;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        int2 param_6 = _5426 + int2(1, 0);\n        int2 param_7 = _5415;\n        float param_8 = _5435;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        int2 param_9 = _5426 + int2(0, -1);\n        int2 param_10 = _5415;\n        float param_11 = _5435;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        int2 param_12 = _5426 + int2(0, 1);\n        int2 param_13 = _5415;\n        float param_14 = _5435;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        int2 param_15 = _5426 + int2(-1, -1);\n        int2 param_16 = _5415;\n        float param_17 = _5435;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        int2 param_18 = _5426 + int2(1, -1);\n        int2 param_19 = _5415;\n        float param_20 = _5435;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        int2 param_21 = _5426 + int2(-1, 1);\n        int2 param_22 = _5415;\n        float param_23 = _5435;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        int2 param_24 = _5426 + int2(1, 1);\n        int2 param_25 = _5415;\n        float param_26 = _5435;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _5426 + int2(-2, 0);\n        int2 param_28 = _5415;\n        float param_29 = _5435;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        int2 param_30 = _5426 + int2(2, 0);\n        int2 param_31 = _5415;\n        float param_32 = _5435;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        int2 param_33 = _5426 + int2(0, -2);\n        int2 param_34 = _5415;\n        float param_35 = _5435;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        int2 param_36 = _5426 + int2(0, 2);\n        int2 param_37 = _5415;\n        float param_38 = _5435;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        int2 param_39 = _5426 + int2(-2, -2);\n        int2 param_40 = _5415;\n        float param_41 = _5435;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        int2 param_42 = _5426 + int2(2, -2);\n        int2 param_43 = _5415;\n        float param_44 = _5435;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        int2 param_45 = _5426 + int2(-2, 2);\n        int2 param_46 = _5415;\n        float param_47 = _5435;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        int2 param_48 = _5426 + int2(2, 2);\n        int2 param_49 = _5415;\n        float param_50 = _5435;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        int2 param_51 = _5426 + int2(-3, 0);\n        int2 param_52 = _5415;\n        float param_53 = _5435;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        int2 param_54 = _5426 + int2(3, 0);\n        int2 param_55 = _5415;\n        float param_56 = _5435;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        int2 param_57 = _5426 + int2(0, -3);\n        int2 param_58 = _5415;\n        float param_59 = _5435;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        int2 param_60 = _5426 + int2(0, 3);\n        int2 param_61 = _5415;\n        float param_62 = _5435;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int _5649 = _5415.x;\n    return (diffuse_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(2 * _5649, 0), 0)).xyz) + (spec_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(_5649, 0), 0)).yzw);\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6948 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6951 = _6948.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6951 * _6951, exp2((-9.27999973297119140625f) * ndv)) * _6951) + _6948.y)) + _6948.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _6383 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6390 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6397 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6403 = dot(bx.xyz, d);\n    float _6407 = dot(by.xyz, d);\n    float _6411 = dot(bz.xyz, d);\n    float _6417;\n    if (_6403 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6417 = (1.0f - _6383) / _6403;\n    }\n    else\n    {\n        float _6431;\n        if (_6403 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6431 = ((-1.0f) - _6383) / _6403;\n        }\n        else\n        {\n            _6431 = 1000000015047466219876688855040.0f;\n        }\n        _6417 = _6431;\n    }\n    float tx = _6417;\n    float _6448;\n    if (_6407 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6448 = (1.0f - _6390) / _6407;\n    }\n    else\n    {\n        float _6461;\n        if (_6407 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6461 = ((-1.0f) - _6390) / _6407;\n        }\n        else\n        {\n            _6461 = 1000000015047466219876688855040.0f;\n        }\n        _6448 = _6461;\n    }\n    float ty = _6448;\n    float _6477;\n    if (_6411 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6477 = (1.0f - _6397) / _6411;\n    }\n    else\n    {\n        float _6490;\n        if (_6411 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6490 = ((-1.0f) - _6397) / _6411;\n        }\n        else\n        {\n            _6490 = 1000000015047466219876688855040.0f;\n        }\n        _6477 = _6490;\n    }\n    float _6502 = tx;\n    float _6505 = (_6502 > 0.0f) ? _6502 : 1000000015047466219876688855040.0f;\n    tx = _6505;\n    float _6506 = ty;\n    float _6509 = (_6506 > 0.0f) ? _6506 : 1000000015047466219876688855040.0f;\n    ty = _6509;\n    float _6519 = min(_6505, min(_6509, (_6477 > 0.0f) ? _6477 : 1000000015047466219876688855040.0f));\n    if (_6519 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6535 = (fa_world_pos + (d * _6519)) - posw.xyz;\n    float3 _6540;\n    if (dot(_6535, _6535) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6540 = normalize(_6535);\n    }\n    else\n    {\n        _6540 = d;\n    }\n    return _6540;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _6216;\n    if (lv == 0)\n    {\n        _6216 = 0.0f;\n    }\n    else\n    {\n        _6216 = res + 2.0f;\n    }\n    float _6226;\n    if (lv == 0)\n    {\n        _6226 = 0.0f;\n    }\n    else\n    {\n        _6226 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_6216, _6226)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _6272;\n    if (res > 64.5f)\n    {\n        _6272 = 5.0f;\n    }\n    else\n    {\n        _6272 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _6287 = clamp(rough, 0.0f, 1.0f) * (_6272 - 1.0f);\n    int _6294 = int(min(floor(_6287), _6272 - 2.0f));\n    float _6299 = _6287 - float(_6294);\n    float3 param = d;\n    float2 _6303 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6294;\n    float2 param_4 = _6303;\n    float3 _6313 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6299 < 0.00200000009499490261077880859375f)\n    {\n        return _6313;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6294 + 1;\n    float2 param_8 = _6303;\n    return lerp(_6313, fa_probe_level(param_5, param_6, param_7, param_8), _6299.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6566 = (1.0f - _964_fa_rpa_tile.w) - _964_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6570 = _6566 > 0.0005000000237487256526947021484375f;\n    bool _6576;\n    if (_6570)\n    {\n        _6576 = _964_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6576 = _6570;\n    }\n    if (_6576)\n    {\n        float _6582 = rough * rough;\n        float _6611 = 0.60000002384185791015625f * _6582;\n        outc = lerp(lerp(_964_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_964_fa_env_horizon.xyz, _964_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6582)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6611, 0.0500000007450580596923828125f + _6611, d.y).xxx), ((_964_fa_env_sky.xyz + _964_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6582 * 0.60000002384185791015625f).xxx) * _6566;\n    }\n    float4 _6675;\n    float4 _6696;\n    float4 _6710;\n    float4 _6724;\n    float4 _6738;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _964_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6566;\n        bool _6665;\n        if (_6570)\n        {\n            _6665 = _964_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6665 = _6570;\n        }\n        bool run = _6665;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6675 = _964_fa_rpa_tile;\n            }\n            else\n            {\n                _6675 = _964_fa_rpb_tile;\n            }\n            origin = _6675.xy;\n            res = _6675.z;\n            wgt = _6675.w;\n            run = _6675.w > 0.0f;\n            if (t == 1)\n            {\n                _6696 = _964_fa_rpa_pos;\n            }\n            else\n            {\n                _6696 = _964_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6710 = _964_fa_rpa_bx;\n            }\n            else\n            {\n                _6710 = _964_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6724 = _964_fa_rpa_by;\n            }\n            else\n            {\n                _6724 = _964_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6738 = _964_fa_rpa_bz;\n            }\n            else\n            {\n                _6738 = _964_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6696;\n                float4 param_2 = _6710;\n                float4 param_3 = _6724;\n                float4 param_4 = _6738;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _7503 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7503, _7503) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_7503), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _7531;\n            if (L.aniso >= 0.0f)\n            {\n                _7531 = L.b;\n            }\n            else\n            {\n                _7531 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_7531, v), _7531), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7562 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7562.x) + (L.f90.xxx * _7562.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7632 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7632.x) + _7632.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(float3 n, float roughness)\n{\n    float _14161 = fa_pv_cover * smoothstep(0.20000000298023223876953125f, 0.699999988079071044921875f, roughness);\n    if (!(_14161 > 0.0f))\n    {\n        return 1.0f;\n    }\n    float3 param = n;\n    return lerp(1.0f, clamp((dot(fa_pv_light, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) / fa_pv_cover) / max(dot(fa_ambient_light(param), float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f), _14161);\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_964_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_964_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _8499 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _8503 = fa_xm_origin(param_1);\n    float2 _8509 = (uv * _8499) - 0.5f.xx;\n    float2 _8512 = frac(_8509);\n    float2 _8515 = floor(_8509);\n    float2 param_2 = _8499;\n    float2 param_3 = _8503;\n    float2 param_4 = _8515;\n    float2 param_5 = _8499;\n    float2 param_6 = _8503;\n    float2 param_7 = _8515 + float2(1.0f, 0.0f);\n    float2 param_8 = _8499;\n    float2 param_9 = _8503;\n    float2 param_10 = _8515 + float2(0.0f, 1.0f);\n    float2 param_11 = _8499;\n    float2 param_12 = _8503;\n    float2 param_13 = _8515 + 1.0f.xx;\n    float3 _8557 = _8512.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8557), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8557), _8512.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _8576 = max(_964_fa_tr_b.w - 1.0f, 0.0f);\n    float _8580 = clamp(lod, 0.0f, _8576);\n    int _8584 = int(floor(_8580));\n    int param = _8584;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _8594 = float(_8584);\n    float _8595 = _8580 - _8594;\n    bool _8597 = _8595 > 0.001000000047497451305389404296875f;\n    bool _8604;\n    if (_8597)\n    {\n        _8604 = _8594 < _8576;\n    }\n    else\n    {\n        _8604 = _8597;\n    }\n    if (_8604)\n    {\n        int param_2 = _8584 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _8595.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _8630 = fa_env_brdf(param, param_1);\n    float3 _8654 = ((1.0f.xxx - clamp((f0 * _8630.x) + (f90.xxx * _8630.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _8654;\n    float _8660 = max(s.thickness, 0.0f);\n    bool _8665 = _8660 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _8665)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _8660);\n    }\n    bool _8690 = _964_fa_tr_a.w > 1.5f;\n    bool _8696;\n    if (_8690)\n    {\n        _8696 = _964_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _8696 = _8690;\n    }\n    bool _8703;\n    if (!_8696)\n    {\n        _8703 = _964_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _8703 = _8696;\n    }\n    if (_8703)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _8718 = float4(fa_world_pos, 1.0f);\n    float _8723 = dot(_964_fa_ct_vpw, _8718);\n    float2 uv0 = 0.5f.xx;\n    if (_8723 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _8741 = float2(dot(_964_fa_ct_vpx, _8718), dot(_964_fa_ct_vpy, _8718)) / _8723.xx;\n        float _8749;\n        if (_964_fa_ct_a.y > 0.5f)\n        {\n            _8749 = (_8741.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8749 = 0.5f - (_8741.y * 0.5f);\n        }\n        uv0 = float2((_8741.x * 0.5f) + 0.5f, _8749);\n    }\n    if (_964_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _8770 = fa_xm_size(param_2);\n        float2 _8778 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _8770);\n        if (fa_screen_tex.Load(int3(int2(_8778), 0)).w > 0.5f)\n        {\n            int _8798 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8820 = abs(dx) > _8798;\n                    bool _8828;\n                    if (!_8820)\n                    {\n                        _8828 = abs(dy) > _8798;\n                    }\n                    else\n                    {\n                        _8828 = _8820;\n                    }\n                    if (_8828)\n                    {\n                        continue;\n                    }\n                    float4 _8849 = fa_screen_tex.Load(int3(int2(clamp(_8778 + float2(float(dx), float(dy)), 0.0f.xx, _8770 - 1.0f.xx)), 0));\n                    if (_8849.w > 0.5f)\n                    {\n                        acc += _8849.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _8654 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_8665)\n    {\n        float4 _8897 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _8660), 1.0f);\n        float _8902 = dot(_964_fa_ct_vpw, _8897);\n        uv = 0.5f.xx;\n        if (_8902 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _8919 = float2(dot(_964_fa_ct_vpx, _8897), dot(_964_fa_ct_vpy, _8897)) / _8902.xx;\n            float _8927;\n            if (_964_fa_ct_a.y > 0.5f)\n            {\n                _8927 = (_8919.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _8927 = 0.5f - (_8919.y * 0.5f);\n            }\n            uv = float2((_8919.x * 0.5f) + 0.5f, _8927);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_964_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2660_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2660_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4943 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4946;\n            if (_4943 == 0)\n            {\n                _4946 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4954;\n                if (_4943 == 1)\n                {\n                    _4954 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4962;\n                    if (_4943 == 2)\n                    {\n                        _4962 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4970;\n                        if (_4943 == 3)\n                        {\n                            _4970 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4980 = (_4943 == 4).xxx;\n                            _4970 = float3(_4980.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4980.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4980.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4962 = _4970;\n                    }\n                    _4954 = _4962;\n                }\n                _4946 = _4954;\n            }\n            paint = lerp(_4946, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _5002 = int(_2660_fa_shadow_cfg.x + 0.5f);\n    float _5012 = dot(world - _2660_fa_shadow_eye.xyz, _2660_fa_shadow_fwd.xyz);\n    float3 tint_1 = 0.3499999940395355224609375f.xxx;\n    bool _5015 = _5002 > 0;\n    bool _5024;\n    if (_5015)\n    {\n        int param = _5002 - 1;\n        _5024 = _5012 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5024 = _5015;\n    }\n    if (_5024)\n    {\n        tint_1 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _5028 = _5002 > 1;\n        bool _5035;\n        if (_5028)\n        {\n            _5035 = _5012 > _2660_fa_shadow_split.x;\n        }\n        else\n        {\n            _5035 = _5028;\n        }\n        if (_5035)\n        {\n            tint_1 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _5039 = _5002 > 2;\n        bool _5046;\n        if (_5039)\n        {\n            _5046 = _5012 > _2660_fa_shadow_split.y;\n        }\n        else\n        {\n            _5046 = _5039;\n        }\n        if (_5046)\n        {\n            tint_1 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _5050 = _5002 > 3;\n        bool _5057;\n        if (_5050)\n        {\n            _5057 = _5012 > _2660_fa_shadow_split.z;\n        }\n        else\n        {\n            _5057 = _5050;\n        }\n        if (_5057)\n        {\n            tint_1 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint_1, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_964_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _14213 = int(fa_pv_info.x + 0.5f);\n    float3 _14217;\n    if (_14213 == 0)\n    {\n        _14217 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _14224;\n        if (_14213 == 1)\n        {\n            _14224 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _14234 = (_14213 == 2).xxx;\n            _14224 = float3(_14234.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _14234.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _14234.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _14217 = _14224;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _14217 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _10759 = int2(frag) & int2(3, 3);\n    int _10762 = _10759.x;\n    int _10765 = _10759.y;\n    int _10766 = _10765 & 1;\n    int _10779 = _10765 >> 1;\n    return (float((4 * ((2 * ((_10762 & 1) ^ _10766)) + _10766)) + ((2 * ((_10762 >> 1) ^ _10779)) + _10779)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _10802 = _964_fa_retro.z > 0.5f;\n    if (_10802)\n    {\n        float3 param = c;\n        float3 _10807 = fa_linear_to_srgb(param);\n        c = _10807;\n    }\n    float _10812 = exp2(_964_fa_retro.x) - 1.0f;\n    float _10817;\n    if (_964_fa_retro.y > 0.5f)\n    {\n        float _10827;\n        if (gl_FragCoord.x >= _964_fa_stereo_px.x)\n        {\n            _10827 = _964_fa_stereo_px.x;\n        }\n        else\n        {\n            _10827 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_10827, 0.0f);\n        _10817 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10817 = 0.5f;\n    }\n    c = floor((c * _10812) + _10817.xxx) / _10812.xxx;\n    if (_10802)\n    {\n        float3 param_2 = c;\n        float3 _10857 = fa_srgb_to_linear(param_2);\n        c = _10857;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _15426 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _15426 = -_15426;\n    }\n    float2 param = fa_uv;\n    float2 _14466 = fa_retro_uv(param);\n    bool _14473 = _964_fa_stereo_px.x > 0.0f;\n    bool _14481;\n    if (_14473)\n    {\n        _14481 = gl_FragCoord.x >= _964_fa_stereo_px.x;\n    }\n    else\n    {\n        _14481 = _14473;\n    }\n    float4 _14482;\n    if (_14481)\n    {\n        _14482 = _964_fa_camera_pos_r;\n    }\n    else\n    {\n        _14482 = _964_fa_camera_pos;\n    }\n    float3 _14494 = normalize(_14482.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _15439 = { fa_world_pos, _15426, fa_world_tangent, _14466, fa_vertex_color, _14494, gl_FrontFacing };\n    SurfaceInput param_2 = _15439;\n    Surface _14502 = fa_standard_surface(param_2);\n    float3 _15457 = _14502.albedo;\n    float _15458 = _14502.alpha;\n    float3 _15459 = _14502.normal;\n    float _15460 = _14502.metallic;\n    float _15461 = _14502.roughness;\n    float _15462 = _14502.occlusion;\n    float3 _15463 = _14502.emission;\n    float _15464 = _14502.clearcoat;\n    float _15465 = _14502.clearcoat_roughness;\n    float3 _15466 = _14502.sheen_color;\n    float _15467 = _14502.sheen_roughness;\n    float _15468 = _14502.anisotropy;\n    float _15469 = _14502.anisotropy_rotation;\n    float _15470 = _14502.specular;\n    float _15471 = _14502.ior;\n    float3 _15472 = _14502.specular_color;\n    float _15473 = _14502.transmission;\n    float _15474 = _14502.thickness;\n    float3 _15475 = _14502.attenuation_color;\n    float _15476 = _14502.attenuation_distance;\n    float _15477 = _14502.hair;\n    float _15478 = _14502.hair_shift;\n    float _15479 = _14502.hair_secondary_shift;\n    float3 _15480 = _14502.hair_secondary_color;\n    float _15481 = _14502.hair_wrap;\n    float2 _15482 = _14502.hair_flow;\n    SurfaceInput _15447 = { fa_world_pos, _15426, fa_world_tangent, _14466, fa_vertex_color, _14494, gl_FrontFacing };\n    SurfaceInput param_3 = _15447;\n    Surface param_4 = _14502;\n    surface(param_3, param_4);\n    _15457 = param_4.albedo;\n    _15458 = param_4.alpha;\n    _15459 = param_4.normal;\n    _15460 = param_4.metallic;\n    _15461 = param_4.roughness;\n    _15462 = param_4.occlusion;\n    _15463 = param_4.emission;\n    _15464 = param_4.clearcoat;\n    _15465 = param_4.clearcoat_roughness;\n    _15466 = param_4.sheen_color;\n    _15467 = param_4.sheen_roughness;\n    _15468 = param_4.anisotropy;\n    _15469 = param_4.anisotropy_rotation;\n    _15470 = param_4.specular;\n    _15471 = param_4.ior;\n    _15472 = param_4.specular_color;\n    _15473 = param_4.transmission;\n    _15474 = param_4.thickness;\n    _15475 = param_4.attenuation_color;\n    _15476 = param_4.attenuation_distance;\n    _15477 = param_4.hair;\n    _15478 = param_4.hair_shift;\n    _15479 = param_4.hair_secondary_shift;\n    _15480 = param_4.hair_secondary_color;\n    _15481 = param_4.hair_wrap;\n    _15482 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _15426;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _15457 = param_7;\n    _15459 = param_8;\n    if (_964_fa_emissive.w < 0.5f)\n    {\n        Surface _15588 = { _15457, _15458, _15459, _15460, _15461, _15462, _15463, _15464, _15465, _15466, _15467, _15468, _15469, _15470, _15471, _15472, _15473, _15474, _15475, _15476, _15477, _15478, _15479, _15480, _15481, _15482 };\n        Surface param_9 = _15588;\n        float3 param_10 = _15426;\n        fa_apply_weather(param_9, param_10);\n        _15457 = param_9.albedo;\n        _15458 = param_9.alpha;\n        _15459 = param_9.normal;\n        _15460 = param_9.metallic;\n        _15461 = param_9.roughness;\n        _15462 = param_9.occlusion;\n        _15463 = param_9.emission;\n        _15464 = param_9.clearcoat;\n        _15465 = param_9.clearcoat_roughness;\n        _15466 = param_9.sheen_color;\n        _15467 = param_9.sheen_roughness;\n        _15468 = param_9.anisotropy;\n        _15469 = param_9.anisotropy_rotation;\n        _15470 = param_9.specular;\n        _15471 = param_9.ior;\n        _15472 = param_9.specular_color;\n        _15473 = param_9.transmission;\n        _15474 = param_9.thickness;\n        _15475 = param_9.attenuation_color;\n        _15476 = param_9.attenuation_distance;\n        _15477 = param_9.hair;\n        _15478 = param_9.hair_shift;\n        _15479 = param_9.hair_secondary_shift;\n        _15480 = param_9.hair_secondary_color;\n        _15481 = param_9.hair_wrap;\n        _15482 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_964_fa_emissive.w > 0.5f)\n    {\n        result = _15457;\n    }\n    else\n    {\n        float3 _14554 = normalize(_15459);\n        bool _14560 = _964_fa_pv.y > 0.5f;\n        bool _14566;\n        if (_14560)\n        {\n            _14566 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _14566 = _14560;\n        }\n        if (_14566)\n        {\n            float3 param_11 = _14554;\n            float3 param_12 = _14494;\n            fa_pv_apply(param_11, param_12);\n        }\n        float _14577 = clamp(_15460, 0.0f, 1.0f);\n        float _14581 = clamp(_15461, 0.0500000007450580596923828125f, 1.0f);\n        float _14585 = _14581 * _14581;\n        float _14589 = _14585 * _14585;\n        float _14594 = max(dot(_14554, _14494), 9.9999997473787516355514526367188e-05f);\n        float _14600 = 1.0f - _14577;\n        float _14601 = clamp(_15473, 0.0f, 1.0f) * _14600;\n        float3 _14610 = (_15457 * _14600) * (1.0f - _14601);\n        float3 _14617 = lerp(0.039999999105930328369140625f.xxx, _15457, _14577.xxx);\n        float3 f0 = _14617;\n        SurfaceInput _15455 = { fa_world_pos, _15426, fa_world_tangent, _14466, fa_vertex_color, _14494, gl_FrontFacing };\n        SurfaceInput param_13 = _15455;\n        Surface _15641 = { _15457, _15458, _15459, _15460, _15461, _15462, _15463, _15464, _15465, _15466, _15467, _15468, _15469, _15470, _15471, _15472, _15473, _15474, _15475, _15476, _15477, _15478, _15479, _15480, _15481, _15482 };\n        Surface param_14 = _15641;\n        float3 param_15 = _14554;\n        float3 param_16 = _14494;\n        float param_17 = _14577;\n        float param_18 = _14581;\n        float3 param_19 = _14617;\n        FaLayers _14633 = fa_layers_setup(param_13, param_14, param_15, param_16, param_17, param_18, param_19);\n        f0 = param_19;\n        float3 param_20 = _14554;\n        float3 lit = (fa_indirect_diffuse(param_20) * _14610) * _15462;\n        if (_14633.on)\n        {\n            lit *= _14633.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_964_fa_gi_px.z > 1.5f)\n        {\n            count = fa_cl_ndir;\n        }\n        float3 _14731;\n        float _14802;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_21 = ln;\n            int _14674 = fa_cl_light(param_21);\n            int param_22 = _14674;\n            if (fa_baked_keep(param_22) <= 0.0f)\n            {\n                continue;\n            }\n            bool _14688 = (_964_fa_gi_px.z > 0.5f) && (ln >= fa_cl_ndir);\n            bool _14695;\n            if (_14688)\n            {\n                int param_23 = _14674;\n                _14695 = !fa_light_looped(param_23);\n            }\n            else\n            {\n                _14695 = _14688;\n            }\n            if (_14695)\n            {\n                continue;\n            }\n            float3 sgn = _15426;\n            bool _14704 = _964_fa_leaf_a.x > 0.0f;\n            bool _14711;\n            if (_14704)\n            {\n                int param_24 = _14674;\n                _14711 = fa_light_type(param_24) < 2.5f;\n            }\n            else\n            {\n                _14711 = _14704;\n            }\n            if (_14711)\n            {\n                int param_25 = _14674;\n                float3 param_26 = fa_world_pos;\n                float3 param_27 = _15426;\n                sgn = fa_leaf_shadow_normal(param_25, param_26, param_27);\n            }\n            bool _14730;\n            if (_14633.on)\n            {\n                _14730 = _14633.coat > 0.0f;\n            }\n            else\n            {\n                _14730 = _14633.on;\n            }\n            if (_14730)\n            {\n                _14731 = _14633.nc;\n            }\n            else\n            {\n                _14731 = _14554;\n            }\n            bool _14751;\n            if (!_14704)\n            {\n                _14751 = _14633.on && _14633.hair_on;\n            }\n            else\n            {\n                _14751 = _14704;\n            }\n            int param_28 = _14674;\n            float3 param_29 = fa_world_pos;\n            float3 param_30 = sgn;\n            float3 param_31 = _14554;\n            float3 param_32 = _14731;\n            bool param_33 = _14751;\n            LightSample _14766 = fa_light_shadowed(param_28, param_29, param_30, param_31, param_32, param_33);\n            float _14773 = dot(_14554, _14766.direction);\n            float _14774 = max(_14773, 0.0f);\n            float _14780 = _14766.attenuation * _14766.shadow;\n            float3 _14785 = normalize(_14766.direction + _14494);\n            float _14790 = max(dot(_14554, _14785), 0.0f);\n            float _14795 = max(dot(_14494, _14785), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_14633.on)\n                {\n                    _14802 = _14633.f90;\n                }\n                else\n                {\n                    _14802 = 1.0f;\n                }\n                int param_34 = _14674;\n                float3 param_35 = fa_world_pos;\n                float3 param_36 = _14554;\n                float3 param_37 = _14494;\n                float3 param_38 = _14610;\n                float3 param_39 = f0;\n                float param_40 = _14802;\n                float param_41 = _14581;\n                float param_42 = _14594;\n                float param_43 = _14780;\n                float3 area = fa_area_shade(param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43);\n                if (_14633.on)\n                {\n                    FaLayers param_44 = _14633;\n                    float3 param_45 = area;\n                    int param_46 = _14674;\n                    float3 param_47 = _14554;\n                    float3 param_48 = _14494;\n                    float3 param_49 = _14766.direction;\n                    float param_50 = _14594;\n                    float param_51 = _14780;\n                    area = fa_area_layers(param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_14633.on)\n                {\n                    FaLayers param_52 = _14633;\n                    float3 param_53 = _14610;\n                    float3 param_54 = f0;\n                    float3 param_55 = _14554;\n                    float3 param_56 = _14494;\n                    float3 param_57 = _14766.direction;\n                    float3 param_58 = _14785;\n                    float param_59 = _14774;\n                    float param_60 = _14594;\n                    float param_61 = _14790;\n                    float param_62 = _14795;\n                    float param_63 = _14585;\n                    float param_64 = _14589;\n                    int param_65 = _14674;\n                    lit += (fa_layers_light(param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64) * ((fa_light_rgb(param_65) * fa_light_tint) * _14780));\n                }\n                else\n                {\n                    float _14906 = ((_14790 * _14790) * (_14589 - 1.0f)) + 1.0f;\n                    int param_66 = _14674;\n                    lit += (((_14610 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _14795, 5.0f))) * (((_14589 / ((3.1415927410125732421875f * _14906) * _14906)) * (0.5f / max(lerp((2.0f * _14774) * _14594, _14774 + _14594, _14585), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _14774))) * (fa_light_rgb(param_66) * fa_light_tint)) * (_14774 * _14780));\n                }\n            }\n            if (_14704 && (!fa_light_is_area))\n            {\n                float _14974 = clamp(-_14773, 0.0f, 1.0f);\n                if (_14974 > 0.0f)\n                {\n                    int param_67 = _14674;\n                    lit += (((_14610 * _964_fa_leaf_b.xyz) * (fa_light_rgb(param_67) * fa_light_tint)) * (((_14780 * _14974) * pow(clamp(dot(_14494, -_14766.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _964_fa_leaf_a.y)) * _964_fa_leaf_a.x));\n                }\n            }\n        }\n        if (_964_fa_gi_px.z > 0.5f)\n        {\n            float3 param_68 = fa_world_pos;\n            float3 param_69 = _14610;\n            float3 param_70 = max(f0, 0.039999999105930328369140625f.xxx);\n            float3 _15026 = fa_rt_many(param_68, param_69, param_70);\n            lit += _15026;\n        }\n        FaLayers param_71 = _14633;\n        float3 param_72 = _14554;\n        float3 param_73 = _14494;\n        float3 param_74 = f0;\n        float param_75 = _14581;\n        float param_76 = _15462;\n        float3 param_77 = _14554;\n        float param_78 = _14581;\n        lit += (fa_layers_ibl(param_71, param_72, param_73, param_74, param_75, param_76) * fa_pv_reflect(param_77, param_78));\n        if (_14601 > 0.0f)\n        {\n            float _15057;\n            if (_14633.on)\n            {\n                _15057 = _14633.f90;\n            }\n            else\n            {\n                _15057 = 1.0f;\n            }\n            float _15065;\n            if (_14633.on)\n            {\n                _15065 = _14633.base_scale;\n            }\n            else\n            {\n                _15065 = 1.0f;\n            }\n            Surface _15668 = { _15457, _15458, _15459, _15460, _15461, _15462, _15463, _15464, _15465, _15466, _15467, _15468, _15469, _15470, _15471, _15472, _15473, _15474, _15475, _15476, _15477, _15478, _15479, _15480, _15481, _15482 };\n            Surface param_79 = _15668;\n            float3 param_80 = _14554;\n            float3 param_81 = _14494;\n            float param_82 = _14581;\n            float3 param_83 = f0;\n            float param_84 = _15057;\n            float param_85 = _15065;\n            float param_86 = _14601;\n            float param_87 = fa_tr_blend;\n            float3 _15089 = fa_transmitted(param_79, param_80, param_81, param_82, param_83, param_84, param_85, param_86, param_87);\n            fa_tr_blend = param_87;\n            lit += _15089;\n        }\n        result = lit;\n    }\n    float3 _15096 = result;\n    float3 _15097 = _15096 + _15463;\n    result = _15097;\n    float3 param_88 = _15097;\n    float3 param_89 = fa_world_pos;\n    float3 _15103 = fa_shadow_debug(param_88, param_89);\n    result = _15103;\n    float3 param_90 = _15103;\n    result = fa_pv_debug(param_90);\n    bool _15109 = _964_fa_fog.w > 0.0f;\n    bool _15116;\n    if (!_15109)\n    {\n        _15116 = _964_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _15116 = _15109;\n    }\n    if (_15116)\n    {\n        bool _15132;\n        if (_14473)\n        {\n            _15132 = gl_FragCoord.x >= _964_fa_stereo_px.x;\n        }\n        else\n        {\n            _15132 = _14473;\n        }\n        float4 _15133;\n        if (_15132)\n        {\n            _15133 = _964_fa_camera_pos_r;\n        }\n        else\n        {\n            _15133 = _964_fa_camera_pos;\n        }\n        float3 _15143 = fa_world_pos - _15133.xyz;\n        float _15149 = dot(_15143, _964_fa_fog_c.xyz);\n        bool _15153 = _964_fa_fog_c.w > 0.5f;\n        float _15154;\n        if (_15153)\n        {\n            _15154 = _15149;\n        }\n        else\n        {\n            _15154 = length(_15143);\n        }\n        float _15166 = _15154 - _964_fa_fog_b.x;\n        if (_15166 > 0.0f)\n        {\n            float _15175 = _964_fa_fog.w * _15166;\n            float tau = _15175 * _15175;\n            if (_964_fa_fog_b.y > 0.0f)\n            {\n                float _15191;\n                if (_15153)\n                {\n                    _15191 = fa_world_pos.y - (_964_fa_fog_c.y * _15149);\n                }\n                else\n                {\n                    bool _15211;\n                    if (_14473)\n                    {\n                        _15211 = gl_FragCoord.x >= _964_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _15211 = _14473;\n                    }\n                    float4 _15212;\n                    if (_15211)\n                    {\n                        _15212 = _964_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _15212 = _964_fa_camera_pos;\n                    }\n                    _15191 = _15212.y;\n                }\n                float _15231 = lerp(_15191, fa_world_pos.y, clamp(_964_fa_fog_b.x / _15154, 0.0f, 1.0f));\n                float _15235 = fa_world_pos.y - _15231;\n                float _15240 = _15231 - _964_fa_fog_b.z;\n                float _15245 = fa_world_pos.y - _964_fa_fog_b.z;\n                bool _15248 = _15240 <= 0.0f;\n                bool _15249 = !_15248;\n                bool _15255;\n                if (_15249)\n                {\n                    _15255 = _964_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _15255 = _15248;\n                }\n                float _15256;\n                if (_15255)\n                {\n                    _15256 = _964_fa_fog_b.y;\n                }\n                else\n                {\n                    _15256 = _964_fa_fog_b.y * exp(-min(_964_fa_fog_b.w * _15240, 80.0f));\n                }\n                bool _15283;\n                if (_15249)\n                {\n                    _15283 = _964_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _15283 = _15248;\n                }\n                float _15284;\n                if (_15283)\n                {\n                    _15284 = _964_fa_fog_b.y * _15240;\n                }\n                else\n                {\n                    _15284 = (_964_fa_fog_b.y * (1.0f - exp(-min(_964_fa_fog_b.w * _15240, 80.0f)))) / _964_fa_fog_b.w;\n                }\n                bool _15309 = _15245 <= 0.0f;\n                bool _15316;\n                if (!_15309)\n                {\n                    _15316 = _964_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _15316 = _15309;\n                }\n                float _15317;\n                if (_15316)\n                {\n                    _15317 = _964_fa_fog_b.y * _15245;\n                }\n                else\n                {\n                    _15317 = (_964_fa_fog_b.y * (1.0f - exp(-min(_964_fa_fog_b.w * _15245, 80.0f)))) / _964_fa_fog_b.w;\n                }\n                float _15344;\n                if (abs(_15235) < 0.001000000047497451305389404296875f)\n                {\n                    _15344 = _15256;\n                }\n                else\n                {\n                    _15344 = (_15317 - _15284) / _15235;\n                }\n                tau += (_15166 * max(_15344, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_964_fa_retro.w > 0.5f)\n            {\n                f = clamp((_15154 - _964_fa_retro_b.x) / max(_964_fa_retro_b.y - _964_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _964_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _15397 = 1.0f - fa_tr_blend;\n        result /= _15397.xxx;\n        _15458 *= _15397;\n    }\n    if (_964_fa_retro.x > 0.0f)\n    {\n        float3 param_91 = result;\n        float3 _15414 = fa_retro_depth(param_91);\n        result = _15414;\n    }\n    fa_frag_color = float4(result, _15458);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_964",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2660",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10289",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_964",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2660",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10289",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_964",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2660",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10289",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_964",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2660",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10289",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _192_boost : packoffset(c0);\n    float _192_fa_pad0 : packoffset(c0.y);\n    float _192_fa_pad1 : packoffset(c0.z);\n    float _192_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _691_fa_camera_pos : packoffset(c0);\n    float4 _691_fa_ambient : packoffset(c1);\n    float4 _691_fa_base_color : packoffset(c2);\n    float4 _691_fa_emissive : packoffset(c3);\n    float4 _691_fa_model_emissive : packoffset(c4);\n    float4 _691_fa_pbr : packoffset(c5);\n    float4 _691_fa_maps : packoffset(c6);\n    float4 _691_fa_fog : packoffset(c7);\n    float4 _691_fa_fog_b : packoffset(c8);\n    float4 _691_fa_fog_c : packoffset(c9);\n    float4 _691_fa_counts : packoffset(c10);\n    float4 _691_fa_env_sky : packoffset(c11);\n    float4 _691_fa_env_horizon : packoffset(c12);\n    float4 _691_fa_time : packoffset(c13);\n    float4 _691_fa_cl_vpx : packoffset(c14);\n    float4 _691_fa_cl_vpy : packoffset(c15);\n    float4 _691_fa_cl_vpw : packoffset(c16);\n    float4 _691_fa_cl_fwd : packoffset(c17);\n    float4 _691_fa_cl_grid : packoffset(c18);\n    float4 _691_fa_cl_info : packoffset(c19);\n    float4 _691_fa_layers_a : packoffset(c20);\n    float4 _691_fa_layers_b : packoffset(c21);\n    float4 _691_fa_layers_c : packoffset(c22);\n    float4 _691_fa_layers_d : packoffset(c23);\n    float4 _691_fa_ct_a : packoffset(c24);\n    float4 _691_fa_ct_b : packoffset(c25);\n    float4 _691_fa_ct_vpx : packoffset(c26);\n    float4 _691_fa_ct_vpy : packoffset(c27);\n    float4 _691_fa_ct_vpw : packoffset(c28);\n    float4 _691_fa_ct_fwd : packoffset(c29);\n    float4 _691_fa_tr_a : packoffset(c30);\n    float4 _691_fa_tr_b : packoffset(c31);\n    float4 _691_fa_probe_sh[9] : packoffset(c32);\n    float4 _691_fa_atlas : packoffset(c41);\n    float4 _691_fa_rpa_tile : packoffset(c42);\n    float4 _691_fa_rpa_pos : packoffset(c43);\n    float4 _691_fa_rpa_bx : packoffset(c44);\n    float4 _691_fa_rpa_by : packoffset(c45);\n    float4 _691_fa_rpa_bz : packoffset(c46);\n    float4 _691_fa_rpb_tile : packoffset(c47);\n    float4 _691_fa_rpb_pos : packoffset(c48);\n    float4 _691_fa_rpb_bx : packoffset(c49);\n    float4 _691_fa_rpb_by : packoffset(c50);\n    float4 _691_fa_rpb_bz : packoffset(c51);\n    float4 _691_fa_gi : packoffset(c52);\n    float4 _691_fa_gi_px : packoffset(c53);\n    float4 _691_fa_pv : packoffset(c54);\n    float4 _691_fa_retro : packoffset(c55);\n    float4 _691_fa_retro_b : packoffset(c56);\n    float4 _691_fa_layers_e : packoffset(c57);\n    float4 _691_fa_layers_f : packoffset(c58);\n    float4 _691_fa_leaf_a : packoffset(c59);\n    float4 _691_fa_leaf_b : packoffset(c60);\n    float4 _691_fa_weather : packoffset(c61);\n    float4 _691_fa_weather2 : packoffset(c62);\n    float4 _691_fa_vt[5] : packoffset(c63);\n    float4 _691_fa_weather3 : packoffset(c68);\n    float4 _691_fa_weather4 : packoffset(c69);\n    float4 _691_fa_camera_pos_r : packoffset(c70);\n    float4 _691_fa_stereo_px : packoffset(c71);\n};\n\nTexture2D<float4> fa_light_tex : register(t5);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float fa_pre_depth : TEXCOORD7;\n    float3 fa_pre_r0 : TEXCOORD8;\n    float3 fa_pre_r1 : TEXCOORD9;\n    float3 fa_pre_r2 : TEXCOORD10;\n    float3 fa_vel_cur : TEXCOORD11;\n    float3 fa_vel_prev : TEXCOORD12;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\nstatic float raise;\nstatic float4 tint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _696;\n    if (_691_fa_retro_b.z > 0.5f)\n    {\n        _696 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _696 = uv;\n    }\n    return _696;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _228;\n    if (info.x < 0.0f)\n    {\n        _228 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _228 = info.x;\n    }\n    int _240 = int(_228);\n    int param = _240 + (level >> 1);\n    float4 _247 = fa_vt_texel(param);\n    float2 _252;\n    if ((level & 1) == 0)\n    {\n        _252 = _247.xy;\n    }\n    else\n    {\n        _252 = _247.zw;\n    }\n    float2 _271 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _274 = frac(uv);\n    float2 _289 = min(floor((_274 * _271) * 0.0078125f.xx), ceil(_271 * 0.0078125f.xx) - 1.0f.xx);\n    int _305 = (int(_252.x) + (int(_289.y) * int(_252.y))) + int(_289.x);\n    int param_1 = (_240 + 8) + (_305 >> 2);\n    float4 _314 = fa_vt_texel(param_1);\n    int _318 = _305 & 3;\n    float _322;\n    if (_318 == 0)\n    {\n        _322 = _314.x;\n    }\n    else\n    {\n        float _330;\n        if (_318 == 1)\n        {\n            _330 = _314.y;\n        }\n        else\n        {\n            float _338;\n            if (_318 == 2)\n            {\n                _338 = _314.z;\n            }\n            else\n            {\n                _338 = _314.w;\n            }\n            _330 = _338;\n        }\n        _322 = _330;\n    }\n    float _352 = max(_322 - 1.0f, 0.0f);\n    float _357 = floor(_352 * 0.000244140625f);\n    float _362 = _352 - (_357 * 4096.0f);\n    float _367 = floor(_362 * 0.015625f);\n    float2 _383 = max(floor(info.yz * exp2(-_357)), 1.0f.xx);\n    return float4((((float2(_362 - (_367 * 64.0f), _367) * 136.0f) + 4.0f.xx) + clamp((_274 * _383) - (min(floor(_289 * exp2(float(level) - _357)), ceil(_383 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _383 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _440 = dx * info.yz;\n    float2 _445 = dy * info.yz;\n    float _449 = dot(_440, _440);\n    float _453 = dot(_445, _445);\n    float _475 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _486 = clamp((0.5f * log2(max(max(min(_449, _453), max(_449, _453) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _475);\n    float _489 = floor(_486);\n    weight = _486 - _489;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_489);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_489 + 1.0f, _475));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _516 = dx * tap.zw;\n    float2 _521 = dy * tap.zw;\n    float _529 = max(length(_516), length(_521)) * side;\n    float _533;\n    if (_529 > 4.0f)\n    {\n        _533 = 4.0f / _529;\n    }\n    else\n    {\n        _533 = 1.0f;\n    }\n    return float4(_516 * _533, _521 * _533);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _575 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _581 = min(_575, 128.0f.xx - _575);\n    float3 _596 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _606 = (min(_581.x, _581.y) < 2.0f).xxx;\n    return float4(float3(_606.x ? 0.0f.xxx.x : _596.x, _606.y ? 0.0f.xxx.y : _596.y, _606.z ? 0.0f.xxx.z : _596.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _673 = fa_linear_to_srgb(param);\n        c = _673;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _681 = fa_srgb_to_linear(param_1);\n            c = _681;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _114;\n    if (i.front_facing)\n    {\n        _114 = i.world_normal;\n    }\n    else\n    {\n        _114 = -i.world_normal;\n    }\n    float3 _138 = normalize(i.world_tangent.xyz - (_114 * dot(_114, i.world_tangent.xyz)));\n    float3 _166 = normalize(((_138 * m.x) + ((cross(_114, _138) * i.world_tangent.w) * m.y)) + (_114 * m.z));\n    float3 _169;\n    if (i.front_facing)\n    {\n        _169 = _166;\n    }\n    else\n    {\n        _169 = -_166;\n    }\n    return _169;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _722 = ddx(i.uv);\n    float2 _726 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_691_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _691_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _722;\n        float2 param_3 = _726;\n        float param_4 = _691_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _722;\n        float2 param_9 = _726;\n        float4 param_10 = param_5;\n        float param_11 = _691_fa_vt[0].w;\n        float4 _768 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _722;\n        float2 param_13 = _726;\n        float4 param_14 = param_6;\n        float param_15 = _691_fa_vt[0].w;\n        float4 _779 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _768.xy, _768.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _779.xy, _779.zw), param_7.xxxx);\n        if (_691_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _691_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _691_fa_env_horizon.w);\n    }\n    float param_19 = _691_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _838 = fa_tex_fix(param_21, param_22);\n    float4 _1940 = base_t;\n    _1940.x = _838.x;\n    _1940.y = _838.y;\n    _1940.z = _838.z;\n    base_t = _1940;\n    float4 _853 = (_1940 * _691_fa_base_color) * i.vertex_color;\n    float3 _1872 = i.world_normal;\n    float2 _1895 = 0.0f.xx;\n    if (_691_fa_maps.z > 0.5f)\n    {\n        float2 _875 = ddx(i.uv);\n        float2 _879 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_691_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _691_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _875;\n            float2 param_26 = _879;\n            float param_27 = _691_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _875;\n            float2 param_32 = _879;\n            float4 param_33 = param_28;\n            float param_34 = _691_fa_vt[1].w;\n            float4 _918 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _875;\n            float2 param_36 = _879;\n            float4 param_37 = param_29;\n            float param_38 = _691_fa_vt[1].w;\n            float4 _929 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _918.xy, _918.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _929.xy, _929.zw), param_30.xxxx);\n            if (_691_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _691_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _691_fa_env_horizon.w);\n        }\n        float param_42 = _691_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _988 = fa_tex_fix(param_44, param_45);\n        float3 m = (_988 * 2.0f) - 1.0f.xxx;\n        bool _995 = _691_fa_layers_f.w > 0.5f;\n        bool _1002;\n        if (_995)\n        {\n            _1002 = _691_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _1002 = _995;\n        }\n        if (_1002)\n        {\n            _1895 = m.xy;\n        }\n        else\n        {\n            float3 _1011 = m;\n            float2 _1013 = _1011.xy * _691_fa_maps.x;\n            float3 _1949 = _1011;\n            _1949.x = _1013.x;\n            _1949.y = _1013.y;\n            m = _1949;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1949;\n            _1872 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1027 = ddx(i.uv);\n    float2 _1031 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_691_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _691_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1027;\n        float2 param_51 = _1031;\n        float param_52 = _691_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _1027;\n        float2 param_57 = _1031;\n        float4 param_58 = param_53;\n        float param_59 = _691_fa_vt[2].w;\n        float4 _1070 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1027;\n        float2 param_61 = _1031;\n        float4 param_62 = param_54;\n        float param_63 = _691_fa_vt[2].w;\n        float4 _1081 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1070.xy, _1070.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1081.xy, _1081.zw), param_55.xxxx);\n        if (_691_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _691_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _691_fa_env_horizon.w);\n    }\n    float param_67 = _691_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1139 = fa_tex_fix(param_69, param_70);\n    float4 _1953 = mrt;\n    _1953.x = _1139.x;\n    _1953.y = _1139.y;\n    _1953.z = _1139.z;\n    mrt = _1953;\n    float2 _1165 = ddx(i.uv);\n    float2 _1169 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_691_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _691_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1165;\n        float2 param_74 = _1169;\n        float param_75 = _691_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1165;\n        float2 param_80 = _1169;\n        float4 param_81 = param_76;\n        float param_82 = _691_fa_vt[3].w;\n        float4 _1208 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1165;\n        float2 param_84 = _1169;\n        float4 param_85 = param_77;\n        float param_86 = _691_fa_vt[3].w;\n        float4 _1219 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1208.xy, _1208.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1219.xy, _1219.zw), param_78.xxxx);\n        if (_691_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _691_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _691_fa_env_horizon.w);\n    }\n    float param_90 = _691_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1279 = fa_tex_fix(param_92, param_93);\n    float2 _1291 = ddx(i.uv);\n    float2 _1295 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_691_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _691_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1291;\n        float2 param_97 = _1295;\n        float param_98 = _691_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1291;\n        float2 param_103 = _1295;\n        float4 param_104 = param_99;\n        float param_105 = _691_fa_vt[4].w;\n        float4 _1334 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1291;\n        float2 param_107 = _1295;\n        float4 param_108 = param_100;\n        float param_109 = _691_fa_vt[4].w;\n        float4 _1345 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1334.xy, _1334.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1345.xy, _1345.zw), param_101.xxxx);\n        if (_691_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _691_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _691_fa_env_horizon.w);\n    }\n    float param_113 = _691_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1409 = fa_tex_fix(param_115, param_116);\n    float _1877 = _691_fa_layers_a.x;\n    float _1878 = _691_fa_layers_a.y;\n    float _1881 = _691_fa_layers_a.z;\n    float _1880 = _691_fa_layers_b.w;\n    float _1883 = _691_fa_layers_c.x;\n    if (_691_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_691_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1877 *= _1279.y;\n            _1878 *= _1279.z;\n            _1880 *= occ_t.w;\n        }\n        if (_691_fa_layers_c.z > 1.5f)\n        {\n            _1881 *= mrt.x;\n            _1883 *= mrt.w;\n        }\n    }\n    Surface _1922 = { _853.xyz, _853.w, _1872, clamp(_691_fa_pbr.x * _1139.z, 0.0f, 1.0f), clamp(_691_fa_pbr.y * _1139.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_691_fa_maps.y * (_1279.x - 1.0f)), _691_fa_emissive.xyz + (_691_fa_model_emissive.xyz * _1409), _1877, _1878, _691_fa_layers_b.xyz, _1880, _1881, _691_fa_layers_a.w, _1883, _691_fa_layers_c.y, _691_fa_layers_d.xyz, _691_fa_tr_a.x, _691_fa_tr_a.y, _691_fa_tr_b.xyz, _691_fa_tr_a.z, _691_fa_layers_e.x, _691_fa_layers_e.y, _691_fa_layers_e.z, _691_fa_layers_f.xyz, _691_fa_layers_e.w, _1895 };\n    return _1922;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * _192_boost);\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _1743 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1743 = -_1743;\n    }\n    float2 param = fa_uv;\n    float2 _1577 = fa_retro_uv(param);\n    bool _1585 = _691_fa_stereo_px.x > 0.0f;\n    bool _1593;\n    if (_1585)\n    {\n        _1593 = gl_FragCoord.x >= _691_fa_stereo_px.x;\n    }\n    else\n    {\n        _1593 = _1585;\n    }\n    float4 _1594;\n    if (_1593)\n    {\n        _1594 = _691_fa_camera_pos_r;\n    }\n    else\n    {\n        _1594 = _691_fa_camera_pos;\n    }\n    float3 _1607 = normalize(_1594.xyz - fa_world_pos);\n    SurfaceInput _1756 = { fa_world_pos, _1743, fa_world_tangent, _1577, fa_vertex_color, _1607, gl_FrontFacing };\n    SurfaceInput param_1 = _1756;\n    SurfaceInput _1764 = { fa_world_pos, _1743, fa_world_tangent, _1577, fa_vertex_color, _1607, gl_FrontFacing };\n    SurfaceInput param_2 = _1764;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _1622 = normalize(param_3.normal);\n    float3 _1637 = normalize(float3(dot(fa_pre_r0, _1622), dot(fa_pre_r1, _1622), dot(fa_pre_r2, _1622)));\n    float _1649 = _1637.z;\n    float2 e = _1637.xy / ((abs(_1637.x) + abs(_1637.y)) + abs(_1649)).xx;\n    if (_1649 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _1692 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _1699;\n    if (_1692)\n    {\n        _1699 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _1699 = _1692;\n    }\n    if (_1699)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_192",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_691",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "hlsl_register_t_n": 5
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
            "inst_name": "_192",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_691",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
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
            "inst_name": "_192",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_691",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "hlsl_register_t_n": 5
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
            "name": "fa_prev_pal_tex_fa_pal_smp",
            "view_name": "fa_prev_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 29,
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
            "inst_name": "_192",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_691",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "hlsl_register_t_n": 5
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
