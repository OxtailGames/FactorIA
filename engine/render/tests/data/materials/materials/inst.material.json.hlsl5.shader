{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "dc56803b60578d3063d7b5cbffa18f395ed5eb28e9797dc9c5f6ff3584c12019",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _7490[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _1283_fa_camera_pos : packoffset(c0);\n    float4 _1283_fa_ambient : packoffset(c1);\n    float4 _1283_fa_base_color : packoffset(c2);\n    float4 _1283_fa_emissive : packoffset(c3);\n    float4 _1283_fa_model_emissive : packoffset(c4);\n    float4 _1283_fa_pbr : packoffset(c5);\n    float4 _1283_fa_maps : packoffset(c6);\n    float4 _1283_fa_fog : packoffset(c7);\n    float4 _1283_fa_fog_b : packoffset(c8);\n    float4 _1283_fa_fog_c : packoffset(c9);\n    float4 _1283_fa_counts : packoffset(c10);\n    float4 _1283_fa_env_sky : packoffset(c11);\n    float4 _1283_fa_env_horizon : packoffset(c12);\n    float4 _1283_fa_time : packoffset(c13);\n    float4 _1283_fa_cl_vpx : packoffset(c14);\n    float4 _1283_fa_cl_vpy : packoffset(c15);\n    float4 _1283_fa_cl_vpw : packoffset(c16);\n    float4 _1283_fa_cl_fwd : packoffset(c17);\n    float4 _1283_fa_cl_grid : packoffset(c18);\n    float4 _1283_fa_cl_info : packoffset(c19);\n    float4 _1283_fa_layers_a : packoffset(c20);\n    float4 _1283_fa_layers_b : packoffset(c21);\n    float4 _1283_fa_layers_c : packoffset(c22);\n    float4 _1283_fa_layers_d : packoffset(c23);\n    float4 _1283_fa_ct_a : packoffset(c24);\n    float4 _1283_fa_ct_b : packoffset(c25);\n    float4 _1283_fa_ct_vpx : packoffset(c26);\n    float4 _1283_fa_ct_vpy : packoffset(c27);\n    float4 _1283_fa_ct_vpw : packoffset(c28);\n    float4 _1283_fa_ct_fwd : packoffset(c29);\n    float4 _1283_fa_tr_a : packoffset(c30);\n    float4 _1283_fa_tr_b : packoffset(c31);\n    float4 _1283_fa_probe_sh[9] : packoffset(c32);\n    float4 _1283_fa_atlas : packoffset(c41);\n    float4 _1283_fa_rpa_tile : packoffset(c42);\n    float4 _1283_fa_rpa_pos : packoffset(c43);\n    float4 _1283_fa_rpa_bx : packoffset(c44);\n    float4 _1283_fa_rpa_by : packoffset(c45);\n    float4 _1283_fa_rpa_bz : packoffset(c46);\n    float4 _1283_fa_rpb_tile : packoffset(c47);\n    float4 _1283_fa_rpb_pos : packoffset(c48);\n    float4 _1283_fa_rpb_bx : packoffset(c49);\n    float4 _1283_fa_rpb_by : packoffset(c50);\n    float4 _1283_fa_rpb_bz : packoffset(c51);\n    float4 _1283_fa_gi : packoffset(c52);\n    float4 _1283_fa_gi_px : packoffset(c53);\n    float4 _1283_fa_pv : packoffset(c54);\n    float4 _1283_fa_retro : packoffset(c55);\n    float4 _1283_fa_retro_b : packoffset(c56);\n    float4 _1283_fa_layers_e : packoffset(c57);\n    float4 _1283_fa_layers_f : packoffset(c58);\n    float4 _1283_fa_leaf_a : packoffset(c59);\n    float4 _1283_fa_leaf_b : packoffset(c60);\n    float4 _1283_fa_weather : packoffset(c61);\n    float4 _1283_fa_weather2 : packoffset(c62);\n    float4 _1283_fa_vt[5] : packoffset(c63);\n    float4 _1283_fa_weather3 : packoffset(c68);\n    float4 _1283_fa_weather4 : packoffset(c69);\n    float4 _1283_fa_camera_pos_r : packoffset(c70);\n    float4 _1283_fa_stereo_px : packoffset(c71);\n    float4 _1283_fa_fg0 : packoffset(c72);\n    float4 _1283_fa_fg1 : packoffset(c73);\n    float4 _1283_fa_fg_rect : packoffset(c74);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _3094_fa_shadow_mat[4] : packoffset(c0);\n    float4 _3094_fa_shadow_rect[4] : packoffset(c16);\n    float4 _3094_fa_shadow_info[4] : packoffset(c20);\n    float4 _3094_fa_shadow_split : packoffset(c24);\n    float4 _3094_fa_shadow_cfg : packoffset(c25);\n    float4 _3094_fa_shadow_bias : packoffset(c26);\n    float4 _3094_fa_shadow_eye : packoffset(c27);\n    float4 _3094_fa_shadow_fwd : packoffset(c28);\n    float4 _3094_fa_shadow_lcfg : packoffset(c29);\n    float4 _3094_fa_vsm_win[12] : packoffset(c30);\n    float4 _3094_fa_vsm_ax : packoffset(c42);\n    float4 _3094_fa_vsm_ay : packoffset(c43);\n    float4 _3094_fa_vsm_az : packoffset(c44);\n    float4 _3094_fa_vsm_sel : packoffset(c45);\n    float4 _3094_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _10721_boost : packoffset(c0);\n    float _10721_fa_pad0 : packoffset(c0.y);\n    float _10721_fa_pad1 : packoffset(c0.z);\n    float _10721_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_screen_tex : register(t11);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_tex : register(t7);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float3 fa_lm : TEXCOORD7;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_fog_behind;\nstatic float fa_fog_behind_k;\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\nstatic float raise;\nstatic float4 tint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _11174;\n    if (_1283_fa_retro_b.z > 0.5f)\n    {\n        _11174 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _11174 = uv;\n    }\n    return _11174;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _2357 = _1283_fa_cl_info.x < 0.0f;\n    bool _2364;\n    if (!_2357)\n    {\n        _2364 = _1283_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _2364 = _2357;\n    }\n    bool _2372;\n    if (!_2364)\n    {\n        _2372 = _1283_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _2372 = _2364;\n    }\n    bool _2379;\n    if (!_2372)\n    {\n        _2379 = _1283_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _2379 = _2372;\n    }\n    bool _2386;\n    if (!_2379)\n    {\n        _2386 = _1283_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _2386 = _2379;\n    }\n    if (_2386)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _2395 = float4(world_pos, 1.0f);\n    float _2401 = dot(_1283_fa_cl_vpw, _2395);\n    if (!(_2401 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _2423 = float2(dot(_1283_fa_cl_vpx, _2395), dot(_1283_fa_cl_vpy, _2395)) / _2401.xx;\n    int _2427 = int(_1283_fa_cl_grid.x);\n    int _2431 = int(_1283_fa_cl_grid.y);\n    int param = (int(_1283_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_1283_fa_cl_fwd.xyz, world_pos) + _1283_fa_cl_fwd.w, _1283_fa_cl_grid.w) / _1283_fa_cl_grid.w) * _1283_fa_cl_grid.z)), 0, int(_1283_fa_cl_info.y) - 1) * _2431) + clamp(int(floor(((_2423.y * 0.5f) + 0.5f) * _1283_fa_cl_grid.y)), 0, _2431 - 1)) * _2427)) + clamp(int(floor(((_2423.x * 0.5f) + 0.5f) * _1283_fa_cl_grid.x)), 0, _2427 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _2507 = fa_cluster_texel(param);\n    return int2(int(_2507.x), int(_2507.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _9472 = dot(_1283_fa_ct_fwd.xyz, world_pos) + _1283_fa_ct_fwd.w;\n    float _9475 = fwidth(_9472);\n    bool _9478 = _1283_fa_ct_b.y > 0.5f;\n    bool _9485;\n    if (!_9478)\n    {\n        _9485 = _1283_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _9485 = _9478;\n    }\n    if (_9485)\n    {\n        fa_rt_slope = min(1.5f * _9475, 0.100000001490116119384765625f * _9472);\n    }\n    fa_cl_ndir = int(_1283_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _9500 = fa_cluster_lookup(param);\n    fa_cl_slot = _9500.x;\n    fa_cl_local = _9500.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _10745;\n    if (info.x < 0.0f)\n    {\n        _10745 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _10745 = info.x;\n    }\n    int _10756 = int(_10745);\n    int param = _10756 + (level >> 1);\n    float4 _10763 = fa_vt_texel(param);\n    float2 _10768;\n    if ((level & 1) == 0)\n    {\n        _10768 = _10763.xy;\n    }\n    else\n    {\n        _10768 = _10763.zw;\n    }\n    float2 _10786 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _10789 = frac(uv);\n    float2 _10803 = min(floor((_10789 * _10786) * 0.0078125f.xx), ceil(_10786 * 0.0078125f.xx) - 1.0f.xx);\n    int _10819 = (int(_10768.x) + (int(_10803.y) * int(_10768.y))) + int(_10803.x);\n    int param_1 = (_10756 + 8) + (_10819 >> 2);\n    float4 _10827 = fa_vt_texel(param_1);\n    int _10830 = _10819 & 3;\n    float _10834;\n    if (_10830 == 0)\n    {\n        _10834 = _10827.x;\n    }\n    else\n    {\n        float _10842;\n        if (_10830 == 1)\n        {\n            _10842 = _10827.y;\n        }\n        else\n        {\n            float _10850;\n            if (_10830 == 2)\n            {\n                _10850 = _10827.z;\n            }\n            else\n            {\n                _10850 = _10827.w;\n            }\n            _10842 = _10850;\n        }\n        _10834 = _10842;\n    }\n    float _10864 = max(_10834 - 1.0f, 0.0f);\n    float _10868 = floor(_10864 * 0.000244140625f);\n    float _10873 = _10864 - (_10868 * 4096.0f);\n    float _10877 = floor(_10873 * 0.015625f);\n    float2 _10893 = max(floor(info.yz * exp2(-_10868)), 1.0f.xx);\n    return float4((((float2(_10873 - (_10877 * 64.0f), _10877) * 136.0f) + 4.0f.xx) + clamp((_10789 * _10893) - (min(floor(_10803 * exp2(float(level) - _10868)), ceil(_10893 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _10893 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _10946 = dx * info.yz;\n    float2 _10951 = dy * info.yz;\n    float _10955 = dot(_10946, _10946);\n    float _10959 = dot(_10951, _10951);\n    float _10980 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _10989 = clamp((0.5f * log2(max(max(min(_10955, _10959), max(_10955, _10959) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _10980);\n    float _10992 = floor(_10989);\n    weight = _10989 - _10992;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_10992);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_10992 + 1.0f, _10980));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _11019 = dx * tap.zw;\n    float2 _11024 = dy * tap.zw;\n    float _11032 = max(length(_11019), length(_11024)) * side;\n    float _11036;\n    if (_11032 > 4.0f)\n    {\n        _11036 = 4.0f / _11032;\n    }\n    else\n    {\n        _11036 = 1.0f;\n    }\n    return float4(_11019 * _11036, _11024 * _11036);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _11078 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _11084 = min(_11078, 128.0f.xx - _11078);\n    float3 _11097 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _11105 = (min(_11084.x, _11084.y) < 2.0f).xxx;\n    return float4(float3(_11105.x ? 0.0f.xxx.x : _11097.x, _11105.y ? 0.0f.xxx.y : _11097.y, _11105.z ? 0.0f.xxx.z : _11097.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _11158 = fa_linear_to_srgb(param);\n        c = _11158;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _11166 = fa_srgb_to_linear(param_1);\n            c = _11166;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _1095;\n    if (i.front_facing)\n    {\n        _1095 = i.world_normal;\n    }\n    else\n    {\n        _1095 = -i.world_normal;\n    }\n    float3 _1118 = normalize(i.world_tangent.xyz - (_1095 * dot(_1095, i.world_tangent.xyz)));\n    float3 _1141 = normalize(((_1118 * m.x) + ((cross(_1095, _1118) * i.world_tangent.w) * m.y)) + (_1095 * m.z));\n    float3 _1144;\n    if (i.front_facing)\n    {\n        _1144 = _1141;\n    }\n    else\n    {\n        _1144 = -_1141;\n    }\n    return _1144;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _11303 = ddx(i.uv);\n    float2 _11307 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_1283_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _1283_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _11303;\n        float2 param_3 = _11307;\n        float param_4 = _1283_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _11303;\n        float2 param_9 = _11307;\n        float4 param_10 = param_5;\n        float param_11 = _1283_fa_vt[0].w;\n        float4 _11347 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _11303;\n        float2 param_13 = _11307;\n        float4 param_14 = param_6;\n        float param_15 = _1283_fa_vt[0].w;\n        float4 _11358 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _11347.xy, _11347.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _11358.xy, _11358.zw), param_7.xxxx);\n        if (_1283_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _1283_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _1283_fa_env_horizon.w);\n    }\n    float param_19 = _1283_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _11417 = fa_tex_fix(param_21, param_22);\n    float4 _17527 = base_t;\n    _17527.x = _11417.x;\n    _17527.y = _11417.y;\n    _17527.z = _11417.z;\n    base_t = _17527;\n    float4 _11431 = (_17527 * _1283_fa_base_color) * i.vertex_color;\n    float3 _17158 = i.world_normal;\n    float2 _17181 = 0.0f.xx;\n    if (_1283_fa_maps.z > 0.5f)\n    {\n        float2 _11451 = ddx(i.uv);\n        float2 _11455 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_1283_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _1283_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _11451;\n            float2 param_26 = _11455;\n            float param_27 = _1283_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _11451;\n            float2 param_32 = _11455;\n            float4 param_33 = param_28;\n            float param_34 = _1283_fa_vt[1].w;\n            float4 _11494 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _11451;\n            float2 param_36 = _11455;\n            float4 param_37 = param_29;\n            float param_38 = _1283_fa_vt[1].w;\n            float4 _11505 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _11494.xy, _11494.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _11505.xy, _11505.zw), param_30.xxxx);\n            if (_1283_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _1283_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _1283_fa_env_horizon.w);\n        }\n        float param_42 = _1283_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _11564 = fa_tex_fix(param_44, param_45);\n        float3 m = (_11564 * 2.0f) - 1.0f.xxx;\n        bool _11571 = _1283_fa_layers_f.w > 0.5f;\n        bool _11578;\n        if (_11571)\n        {\n            _11578 = _1283_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _11578 = _11571;\n        }\n        if (_11578)\n        {\n            _17181 = m.xy;\n        }\n        else\n        {\n            float3 _11587 = m;\n            float2 _11589 = _11587.xy * _1283_fa_maps.x;\n            float3 _17536 = _11587;\n            _17536.x = _11589.x;\n            _17536.y = _11589.y;\n            m = _17536;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _17536;\n            _17158 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _11603 = ddx(i.uv);\n    float2 _11607 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_1283_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _1283_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _11603;\n        float2 param_51 = _11607;\n        float param_52 = _1283_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _11603;\n        float2 param_57 = _11607;\n        float4 param_58 = param_53;\n        float param_59 = _1283_fa_vt[2].w;\n        float4 _11646 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _11603;\n        float2 param_61 = _11607;\n        float4 param_62 = param_54;\n        float param_63 = _1283_fa_vt[2].w;\n        float4 _11657 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _11646.xy, _11646.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _11657.xy, _11657.zw), param_55.xxxx);\n        if (_1283_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _1283_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _1283_fa_env_horizon.w);\n    }\n    float param_67 = _1283_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _11715 = fa_tex_fix(param_69, param_70);\n    float4 _17540 = mrt;\n    _17540.x = _11715.x;\n    _17540.y = _11715.y;\n    _17540.z = _11715.z;\n    mrt = _17540;\n    float2 _11739 = ddx(i.uv);\n    float2 _11743 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_1283_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _1283_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _11739;\n        float2 param_74 = _11743;\n        float param_75 = _1283_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _11739;\n        float2 param_80 = _11743;\n        float4 param_81 = param_76;\n        float param_82 = _1283_fa_vt[3].w;\n        float4 _11782 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _11739;\n        float2 param_84 = _11743;\n        float4 param_85 = param_77;\n        float param_86 = _1283_fa_vt[3].w;\n        float4 _11793 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _11782.xy, _11782.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _11793.xy, _11793.zw), param_78.xxxx);\n        if (_1283_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _1283_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _1283_fa_env_horizon.w);\n    }\n    float param_90 = _1283_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _11852 = fa_tex_fix(param_92, param_93);\n    float2 _11864 = ddx(i.uv);\n    float2 _11868 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_1283_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _1283_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _11864;\n        float2 param_97 = _11868;\n        float param_98 = _1283_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _11864;\n        float2 param_103 = _11868;\n        float4 param_104 = param_99;\n        float param_105 = _1283_fa_vt[4].w;\n        float4 _11907 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _11864;\n        float2 param_107 = _11868;\n        float4 param_108 = param_100;\n        float param_109 = _1283_fa_vt[4].w;\n        float4 _11918 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _11907.xy, _11907.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _11918.xy, _11918.zw), param_101.xxxx);\n        if (_1283_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _1283_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _1283_fa_env_horizon.w);\n    }\n    if (_1283_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _1283_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _11988 = fa_tex_fix(param_115, param_116);\n    float _17163 = _1283_fa_layers_a.x;\n    float _17164 = _1283_fa_layers_a.y;\n    float _17167 = _1283_fa_layers_a.z;\n    float _17166 = _1283_fa_layers_b.w;\n    float _17169 = _1283_fa_layers_c.x;\n    if (_1283_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_1283_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _17163 *= _11852.y;\n            _17164 *= _11852.z;\n            _17166 *= occ_t.w;\n        }\n        if (_1283_fa_layers_c.z > 1.5f)\n        {\n            _17167 *= mrt.x;\n            _17169 *= mrt.w;\n        }\n    }\n    Surface _17208 = { _11431.xyz, _11431.w, _17158, clamp(_1283_fa_pbr.x * _11715.z, 0.0f, 1.0f), clamp(_1283_fa_pbr.y * _11715.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_1283_fa_maps.y * (_11852.x - 1.0f)), _1283_fa_emissive.xyz + (_1283_fa_model_emissive.xyz * _11988), _17163, _17164, _1283_fa_layers_b.xyz, _17166, _17167, _1283_fa_layers_a.w, _17169, _1283_fa_layers_c.y, _1283_fa_layers_d.xyz, _1283_fa_tr_a.x, _1283_fa_tr_a.y, _1283_fa_tr_b.xyz, _1283_fa_tr_a.z, _1283_fa_layers_e.x, _1283_fa_layers_e.y, _1283_fa_layers_e.z, _1283_fa_layers_f.xyz, _1283_fa_layers_e.w, _17181 };\n    return _17208;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * _10721_boost);\n}\n\nfloat4 fa_ground_page(float4 g0, int base_levels, float2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    float4 _14881 = fa_light_texel(param);\n    float2 _14886;\n    if ((level & 1) == 0)\n    {\n        _14886 = _14881.xy;\n    }\n    else\n    {\n        _14886 = _14881.zw;\n    }\n    float2 _14904 = max(floor(g0.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _14918 = min(floor((uv * _14904) * 0.0078125f.xx), ceil(_14904 * 0.0078125f.xx) - 1.0f.xx);\n    int _14934 = (int(_14886.x) + (int(_14918.y) * int(_14886.y))) + int(_14918.x);\n    int param_1 = (base_levels + 8) + (_14934 >> 2);\n    float4 _14942 = fa_light_texel(param_1);\n    int _14945 = _14934 & 3;\n    float _14949;\n    if (_14945 == 0)\n    {\n        _14949 = _14942.x;\n    }\n    else\n    {\n        float _14957;\n        if (_14945 == 1)\n        {\n            _14957 = _14942.y;\n        }\n        else\n        {\n            float _14965;\n            if (_14945 == 2)\n            {\n                _14965 = _14942.z;\n            }\n            else\n            {\n                _14965 = _14942.w;\n            }\n            _14957 = _14965;\n        }\n        _14949 = _14957;\n    }\n    float _14979 = max(_14949 - 1.0f, 0.0f);\n    float _14983 = floor(_14979 * 0.000244140625f);\n    float _14988 = _14979 - (_14983 * 4096.0f);\n    float _14992 = floor(_14988 * 0.015625f);\n    float2 _15008 = max(floor(g0.yz * exp2(-_14983)), 1.0f.xx);\n    return float4(((float2(_14988 - (_14992 * 64.0f), _14992) * 136.0f) + 4.0f.xx) + clamp((uv * _15008) - (min(floor(_14918 * exp2(float(level) - _14983)), ceil(_15008 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.0f).xx, 131.0f.xx), _15008);\n}\n\nvoid fa_ground_blend(float3 world, inout Surface s)\n{\n    int _15055 = int(_1283_fa_retro_b.w + 0.5f);\n    int param = _15055 - 1;\n    float4 _15060 = fa_light_texel(param);\n    int param_1 = _15055;\n    float4 _15065 = fa_light_texel(param_1);\n    int param_2 = _15055 + 1;\n    float4 _15070 = fa_light_texel(param_2);\n    int param_3 = _15055 + 2;\n    float4 _15075 = fa_light_texel(param_3);\n    int param_4 = _15055 + 3;\n    float4 _15080 = fa_light_texel(param_4);\n    int param_5 = _15055 + 4;\n    float4 _15085 = fa_light_texel(param_5);\n    float4 _15091 = float4(world, 1.0f);\n    float _15098 = dot(_15065, _15091);\n    float3 _15105 = ddx(world);\n    float3 _15108 = ddy(world);\n    float2 _15113 = _15080.xy;\n    float2 _15116 = (float3(dot(_15060, _15091), _15098, dot(_15070, _15091)).xz * _15113) + 0.5f.xx;\n    bool _15120 = any(bool2(_15116.x < 0.0f.xx.x, _15116.y < 0.0f.xx.y));\n    bool _15127;\n    if (!_15120)\n    {\n        _15127 = any(bool2(_15116.x > 1.0f.xx.x, _15116.y > 1.0f.xx.y));\n    }\n    else\n    {\n        _15127 = _15120;\n    }\n    if (_15127)\n    {\n        return;\n    }\n    float3 _15133 = _15060.xyz;\n    float3 _15137 = _15070.xyz;\n    float2 _15145 = _15075.yz;\n    float2 _15146 = (float2(dot(_15133, _15105), dot(_15137, _15105)) * _15113) * _15145;\n    float2 _15162 = (float2(dot(_15133, _15108), dot(_15137, _15108)) * _15113) * _15145;\n    float _15166 = dot(_15146, _15146);\n    float _15170 = dot(_15162, _15162);\n    float4 param_6 = _15075;\n    int param_7 = int(_15075.x + 0.5f);\n    float2 param_8 = _15116;\n    int param_9 = int(clamp((0.5f * log2(max(max(min(_15166, _15170), max(_15166, _15170) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + 0.5f, 0.0f, _15080.z - 1.0f));\n    float4 _15203 = fa_ground_page(param_6, param_7, param_8, param_9);\n    float2 _15208 = _15203.xy - 0.5f.xx;\n    float2 _15211 = floor(_15208);\n    int2 _15212 = int2(_15211);\n    float2 _15223 = _15208 - _15211;\n    float4 _15230 = fa_emissive_tex.Load(int3(_15212, 0));\n    float4 _15238 = fa_emissive_tex.Load(int3(_15212 + int2(1, 0), 0));\n    float4 _15246 = fa_emissive_tex.Load(int3(_15212 + int2(0, 1), 0));\n    float4 _15254 = fa_emissive_tex.Load(int3(_15212 + int2(1, 1), 0));\n    int2 _15261 = _15212 + int2(int(_15075.w + 0.5f), 0);\n    float4 _15263 = fa_emissive_tex.Load(int3(_15261, 0));\n    float4 _15273 = fa_emissive_tex.Load(int3(_15261 + int2(1, 0), 0));\n    float4 _15283 = fa_emissive_tex.Load(int3(_15261 + int2(0, 1), 0));\n    float4 _15293 = fa_emissive_tex.Load(int3(_15261 + int2(1, 1), 0));\n    float _15304 = ((_15230.w * 65280.0f) + (_15263.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _15313 = ((_15238.w * 65280.0f) + (_15273.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _15322 = ((_15246.w * 65280.0f) + (_15283.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _15331 = ((_15254.w * 65280.0f) + (_15293.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _15338 = _15223.x;\n    float _15346 = _15223.y;\n    float _15349 = _15085.y;\n    float _15364 = 1.0f - smoothstep(0.0f, _1283_fa_leaf_b.w, (_15098 - (_15085.x + (lerp(lerp(_15304, _15313, _15338), lerp(_15322, _15331, _15338), _15346) * _15349))) * _15085.z);\n    if (_15364 <= 0.0f)\n    {\n        return;\n    }\n    float4 _15375 = _15338.xxxx;\n    float4 _15385 = _15346.xxxx;\n    float4 _15386 = lerp(lerp(_15230, _15238, _15375), lerp(_15246, _15254, _15375), _15385);\n    float4 _15403 = lerp(lerp(_15263, _15273, _15375), lerp(_15283, _15293, _15375), _15385);\n    float2 _15413 = 1.0f.xx / max(_15113 * _15203.zw, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _15451 = (_15403.xy * 2.0f) - 1.0f.xx;\n    float3 _15471 = (normalize(float3(-((lerp(_15313 - _15304, _15331 - _15322, _15346) * _15349) / _15413.x), 1.0f, -((lerp(_15322 - _15304, _15331 - _15313, _15338) * _15349) / _15413.y))) * sqrt(max(1.0f - dot(_15451, _15451), 0.0f))) + float3(_15451.x, 0.0f, _15451.y);\n    float3 _15496;\n    if (_15080.w > 0.5f)\n    {\n        float3 param_10 = _15386.xyz;\n        float param_11 = 1.0f;\n        float3 _15503 = fa_tex_fix(param_10, param_11);\n        _15496 = _15503;\n    }\n    else\n    {\n        _15496 = _15386.xyz;\n    }\n    float3 _15509 = _15364.xxx;\n    s.albedo = lerp(s.albedo, _15496, _15509);\n    s.normal = normalize(lerp(s.normal, normalize(((_15133 * _15471.x) + (_15065.xyz * _15471.y)) + (_15137 * _15471.z)), _15509));\n    s.roughness = lerp(s.roughness, _15403.z, _15364);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2587 = rect.zw - rect.xy;\n    float2 _2591 = _2587 * atlas;\n    float2 _2595 = ddx * _2591;\n    float2 _2599 = ddy * _2591;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2587), clamp(0.5f * log2(max(max(dot(_2595, _2595), dot(_2599, _2599)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2632 = _1283_fa_counts.y < 0.5f;\n    bool _2639;\n    if (!_2632)\n    {\n        _2639 = _1283_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2639 = _2632;\n    }\n    if (_2639)\n    {\n        return;\n    }\n    float3 _2645 = ddx(world_pos);\n    float3 _2648 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2652 = fa_cluster_texel(param);\n    int _2656 = int(_2652.w);\n    if (_2656 < 1)\n    {\n        return;\n    }\n    int _2666 = int(_1283_fa_counts.y + 0.5f);\n    int param_1 = _2666;\n    float4 _2670 = fa_light_texel(param_1);\n    float2 _2673 = _2670.yz;\n    int _2677 = int(_2670.w);\n    int param_2 = _2666 + 1;\n    float4 _2682 = fa_light_texel(param_2);\n    float _2683 = _2682.x;\n    int _2689 = int(_1283_fa_counts.w + 0.5f) - 1;\n    int _2693 = int(_2652.z);\n    float3 _2958;\n    for (int k = 0; k < _2656; k++)\n    {\n        int _2706 = _2693 + k;\n        int param_3 = _2677 + (_2706 >> 2);\n        int _2723 = (_2666 + 2) + (int(fa_light_texel(param_3)[_2706 & 3]) * 7);\n        int param_4 = _2723 + 6;\n        float4 _2728 = fa_light_texel(param_4);\n        if (((int(_2728.w + 0.5f) >> _2689) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2723;\n        float4 _2743 = fa_light_texel(param_5);\n        int param_6 = _2723 + 1;\n        float4 _2748 = fa_light_texel(param_6);\n        int param_7 = _2723 + 2;\n        float4 _2753 = fa_light_texel(param_7);\n        float3 _2756 = _2743.xyz;\n        float _2761 = dot(_2756, world_pos) + _2743.w;\n        float3 _2763 = _2748.xyz;\n        float _2768 = dot(_2763, world_pos) + _2748.w;\n        float3 _2770 = _2753.xyz;\n        float _2775 = dot(_2770, world_pos) + _2753.w;\n        bool _2780 = abs(_2761) > 0.5f;\n        bool _2788;\n        if (!_2780)\n        {\n            _2788 = abs(_2768) > 0.5f;\n        }\n        else\n        {\n            _2788 = _2780;\n        }\n        bool _2796;\n        if (!_2788)\n        {\n            _2796 = abs(_2775) > 0.5f;\n        }\n        else\n        {\n            _2796 = _2788;\n        }\n        if (_2796)\n        {\n            continue;\n        }\n        float _2811 = clamp(dot(geo_normal, normalize(_2770)) * _2728.z, 0.0f, 1.0f);\n        if (_2811 <= 0.0f)\n        {\n            continue;\n        }\n        float _2831 = (clamp((0.5f - abs(_2775)) * 10.0f, 0.0f, 1.0f) * _2811) * _2728.x;\n        float2 _2839 = float2(_2761 + 0.5f, 0.5f - _2768);\n        float2 _2849 = float2(dot(_2756, _2645), dot(_2763, _2645));\n        float2 _2859 = float2(dot(_2756, _2648), dot(_2763, _2648));\n        int param_8 = _2723 + 5;\n        float4 _2864 = fa_light_texel(param_8);\n        int param_9 = _2723 + 3;\n        float4 _2869 = fa_light_texel(param_9);\n        int param_10 = _2723 + 4;\n        float4 _2874 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2864.xyz;\n        bool _2884 = _2869.z > _2869.x;\n        if (_2884)\n        {\n            float4 param_11 = _2869;\n            float2 param_12 = _2839;\n            float2 param_13 = _2673;\n            float2 param_14 = _2849;\n            float2 param_15 = _2859;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2683 > 0.5f) && (_2683 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2910 = fa_dc_to_linear(param_16);\n                float4 _17277 = tx;\n                _17277.x = _2910.x;\n                _17277.y = _2910.y;\n                _17277.z = _2910.z;\n                tx = _17277;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2831 * tex_a) * _2864.w, 0.0f, 1.0f).xxx);\n        if (_2874.z > _2874.x)\n        {\n            float4 param_17 = _2874;\n            float2 param_18 = _2839;\n            float2 param_19 = _2673;\n            float2 param_20 = _2849;\n            float2 param_21 = _2859;\n            float4 _2954 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2683 > 1.5f)\n            {\n                float3 param_22 = _2954.xyz;\n                float3 _2964 = fa_dc_to_srgb(param_22);\n                _2958 = _2964;\n            }\n            else\n            {\n                _2958 = _2954.xyz;\n            }\n            float3 _2973 = (_2958 * 2.0f) - 1.0f.xxx;\n            float2 _2978 = _2973.xy * _2728.y;\n            float3 _3000 = (normalize(_2756) * _2978.x) + (normalize(_2763) * _2978.y);\n            float3 _3003 = normalize(normal);\n            normal = normalize(lerp(_3003, normalize((_3003 * max(_2973.z, 0.0500000007450580596923828125f)) + (_3000 - (_3003 * dot(_3003, _3000)))), clamp(_2831 * (_2884 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _12317 = ix < org.x;\n    bool _12326;\n    if (!_12317)\n    {\n        _12326 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _12326 = _12317;\n    }\n    bool _12334;\n    if (!_12326)\n    {\n        _12334 = iz < org.y;\n    }\n    else\n    {\n        _12334 = _12326;\n    }\n    bool _12343;\n    if (!_12334)\n    {\n        _12343 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _12343 = _12334;\n    }\n    if (_12343)\n    {\n        return 0.0f;\n    }\n    int _12353 = ((ix & 31) * 32) + (iz & 31);\n    int _12358 = base + (_12353 >> 2);\n    float4 _12369 = fa_light_tex.Load(int3(int2(_12358 & 1023, _12358 >> 10), 0));\n    int _12372 = _12353 & 3;\n    float _12376;\n    if (_12372 == 0)\n    {\n        _12376 = _12369.x;\n    }\n    else\n    {\n        float _12384;\n        if (_12372 == 1)\n        {\n            _12384 = _12369.y;\n        }\n        else\n        {\n            float _12392;\n            if (_12372 == 2)\n            {\n                _12392 = _12369.z;\n            }\n            else\n            {\n                _12392 = _12369.w;\n            }\n            _12384 = _12392;\n        }\n        _12376 = _12384;\n    }\n    return float(y < (_12376 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_1283_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _12422 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _12427 = _12422.xz - 0.5f.xx;\n    float2 _12430 = floor(_12427);\n    float2 _12434 = _12427 - _12430;\n    int _12438 = int(_12430.x);\n    int _12442 = int(_12430.y);\n    int _12446 = int(_1283_fa_weather3.x);\n    int2 _12454 = int2(int(_1283_fa_weather3.y), int(_1283_fa_weather3.z));\n    int param = _12438;\n    int param_1 = _12442;\n    float _12462 = _12422.y;\n    float param_2 = _12462;\n    int param_3 = _12446;\n    int2 param_4 = _12454;\n    int _12470 = _12438 + 1;\n    int param_5 = _12470;\n    int param_6 = _12442;\n    float param_7 = _12462;\n    int param_8 = _12446;\n    int2 param_9 = _12454;\n    int _12484 = _12442 + 1;\n    int param_10 = _12438;\n    int param_11 = _12484;\n    float param_12 = _12462;\n    int param_13 = _12446;\n    int2 param_14 = _12454;\n    int param_15 = _12470;\n    int param_16 = _12484;\n    float param_17 = _12462;\n    int param_18 = _12446;\n    int2 param_19 = _12454;\n    float _12514 = _12434.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _12514), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _12514), _12434.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _1283_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _12104 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _12114 = _12104 + dot(_12104, _12104.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_12114.x + _12114.y) * _12114.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _12128 = floor(p);\n    float2 _12131 = frac(p);\n    float2 _12139 = (_12131 * _12131) * (3.0f.xx - (_12131 * 2.0f));\n    float2 _12144 = mod(_12128, period.xx);\n    float2 _12151 = mod(_12128 + 1.0f.xx, period.xx);\n    float2 param = _12144;\n    float2 param_1 = float2(_12151.x, _12144.y);\n    float _12163 = _12139.x;\n    float2 param_2 = float2(_12144.x, _12151.y);\n    float2 param_3 = _12151;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _12163), lerp(fa_hash21(param_2), fa_hash21(param_3), _12163), _12139.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _12206 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_12206 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _12214 = xz * 3.0f;\n    float2 _12220 = mod(floor(_12214), 3840.0f.xx);\n    float2 param = _12220 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _12238 = frac(_12214) - 0.5f.xx;\n    float2 param_1 = _12220 + 3.0f.xx;\n    float2 param_2 = _12220 + 29.0f.xx;\n    float2 _12256 = _12238 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _12220 + 17.0f.xx;\n    float _12268 = frac((_1283_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _12271 = length(_12256);\n    float _12276 = _12271 - (_12268 * 0.3499999940395355224609375f);\n    return (_12256 / max(_12271, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_12276 * 70.0f) * (((1.0f - _12268) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_12276)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_12238.x), abs(_12238.y))))) * _12206);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _12530 = clamp(_1283_fa_weather.x, 0.0f, 1.0f);\n    float wet = _12530;\n    float _12534 = clamp(_1283_fa_weather.y, 0.0f, 1.0f);\n    float snow = _12534;\n    float _12538 = clamp(_1283_fa_weather.w, 0.0f, 1.0f);\n    float pud = _12538;\n    if (((_12530 <= 0.0f) && (_12534 <= 0.0f)) && (_12538 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _12556 = 1.0f - fa_shelter(param);\n    float _12558 = wet;\n    float _12559 = _12558 * _12556;\n    wet = _12559;\n    float _12561 = snow;\n    float _12562 = _12561 * _12556;\n    snow = _12562;\n    float _12564 = pud;\n    float _12565 = _12564 * _12556;\n    pud = _12565;\n    if (((_12559 <= 0.0f) && (_12562 <= 0.0f)) && (_12565 <= 0.0f))\n    {\n        return;\n    }\n    float3 _12580 = s.normal;\n    float _12584 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_12580).y);\n    float _12587 = s.metallic;\n    float _12589 = 1.0f - clamp(_12587, 0.0f, 1.0f);\n    float _12593 = 1.0f - _12584;\n    float _12594 = wet * _12593;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _12594) * _12589));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _12594);\n    float _12617 = (0.300000011920928955078125f * _12594) * _12589;\n    if (_12617 > s.clearcoat)\n    {\n        s.clearcoat = _12617;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _12630;\n    if (pud > 0.0f)\n    {\n        _12630 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _12630 = 0.0f;\n    }\n    if (_12630 > 0.0f)\n    {\n        float2 _12648 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _12648 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_12648 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _12680 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _12630) * _12593;\n        if (_12680 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _12680.xxx);\n            float _12695 = clamp(_1283_fa_weather2.x, 0.0f, 1.0f);\n            if (_12695 > 0.0f)\n            {\n                float2 param_5 = _12648;\n                float param_6 = _12695;\n                float param_7 = fa_footprint;\n                float2 _12707 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_12707.x, 0.0f, _12707.y) * _12680);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _12680));\n            s.metallic *= (1.0f - _12680);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _12680);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _12680);\n            s.clearcoat = max(s.clearcoat, _12680);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_1283_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_12584 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _12593;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _12584);\n    s.clearcoat *= _12593;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _13409 = float(3 << rootLevel);\n    float span = _13409;\n    float3 _13415 = floor(rel / _13409.xxx);\n    bool _13418 = any(bool3(_13415.x < 0.0f.xxx.x, _13415.y < 0.0f.xxx.y, _13415.z < 0.0f.xxx.z));\n    bool _13426;\n    if (!_13418)\n    {\n        _13426 = any(bool3(_13415.x >= dims.x, _13415.y >= dims.y, _13415.z >= dims.z));\n    }\n    else\n    {\n        _13426 = _13418;\n    }\n    if (_13426)\n    {\n        return 0;\n    }\n    int _13446 = int((_13415.x + (dims.x * (_13415.y + (dims.y * _13415.z)))) + 0.5f);\n    int param = base + (_13446 / 4);\n    int code = int(fa_light_texel(param)[_13446 & 3]);\n    float3 org = _13415 * span;\n    int _13464 = rootLevel + 2;\n    for (int k = 0; (k < _13464) && (code > 0); k++)\n    {\n        float _13477 = span;\n        float _13478 = _13477 * 0.5f;\n        span = _13478;\n        float3 _13480 = org;\n        float3 _13485 = step(_13480 + _13478.xxx, rel);\n        org = _13480 + (_13485 * _13478);\n        int _13503 = int(((_13485.x + (2.0f * _13485.y)) + (4.0f * _13485.z)) + 0.5f);\n        int param_1 = (base + code) + (_13503 / 4);\n        code = int(fa_light_texel(param_1)[_13503 & 3]);\n    }\n    int _13520;\n    if (code < 0)\n    {\n        _13520 = -code;\n    }\n    else\n    {\n        _13520 = 0;\n    }\n    return _13520;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _6635_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _6635_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _6596 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _6599 = _6596.x;\n    float _6601 = _6596.z;\n    float2 e = float2(_6599, _6601);\n    if (_6596.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_6601)) * ((_6599 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_6599)) * ((_6601 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _13535 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _13543 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _13551 = fa_light_texel(param_2);\n    float _13555 = max(_13535.w, 9.9999997473787516355514526367188e-05f);\n    float3 _13563 = (fa_world_pos - _13535.xyz) / _13555.xxx;\n    int _13570 = region + int(_13551.x + 0.5f);\n    int param_3 = _13570;\n    float3 param_4 = _13563;\n    float3 param_5 = _13543.xyz;\n    int param_6 = int(_13543.w + 0.5f);\n    int _13584 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_13584 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _13598 = _13563 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _13602 = _13570 + _13584;\n    int param_7 = _13602;\n    float4 _13604 = fa_light_texel(param_7);\n    bool _13608 = _13604.x < 0.0f;\n    int _13611;\n    if (_13608)\n    {\n        _13611 = min(int(_13604.y + 0.5f), 8);\n    }\n    else\n    {\n        _13611 = 1;\n    }\n    float _13625 = 0.3257350027561187744140625f * n.y;\n    float _13629 = 0.3257350027561187744140625f * n.z;\n    float _13633 = 0.3257350027561187744140625f * n.x;\n    float _13640 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _13647 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _13656 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _13663 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _13676 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _13686 = 8 + int(_13551.w);\n    int _13698;\n    float _13854;\n    float _13867;\n    float _13881;\n    for (int i = 0; i < _13611; i++)\n    {\n        if (_13608)\n        {\n            int param_8 = (_13602 + 1) + (i / 4);\n            _13698 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _13698 = _13584;\n        }\n        float4 brick = _13604;\n        if (_13608)\n        {\n            int param_9 = _13570 + _13698;\n            brick = fa_light_texel(param_9);\n        }\n        int _13731 = int(brick.x + 0.5f);\n        int _13734 = _13731 & 15;\n        float _13738 = float(1 << _13734);\n        bool _13741 = !_13608;\n        bool _13747;\n        if (_13741)\n        {\n            _13747 = (_13731 & 16) != 0;\n        }\n        else\n        {\n            _13747 = _13741;\n        }\n        bool _13751 = (_13731 & 32) != 0;\n        float3 spot = _13563;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_13608)\n        {\n            float3 _13760 = spot;\n            float3 _13769 = clamp(_13760, brick.yzw, brick.yzw + (3.0f * _13738).xxx);\n            float _13776 = 1.0f - (length(_13760 - _13769) / _13738);\n            within = _13776;\n            spot = _13769;\n            if (!(_13776 > 0.0f))\n            {\n                continue;\n            }\n            float _13786 = 1.0f - within;\n            pull = within / max(_13786 * _13786, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _13555 * _13738;\n            info.x = float(_13734);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _13813 = (spot - brick.yzw) / _13738.xxx;\n        float3 _13816 = floor(_13813);\n        float3 _13817 = clamp(_13816, 0.0f.xxx, 2.0f.xxx);\n        float3 _13822 = clamp(_13813 - _13817, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _13686; k++)\n        {\n            float _13840 = float(k & 1);\n            float _13844 = float((k >> 1) & 1);\n            float _13848 = float((k >> 2) & 1);\n            if (_13840 > 0.5f)\n            {\n                _13854 = _13822.x;\n            }\n            else\n            {\n                _13854 = 1.0f - _13822.x;\n            }\n            if (_13844 > 0.5f)\n            {\n                _13867 = _13822.y;\n            }\n            else\n            {\n                _13867 = 1.0f - _13822.y;\n            }\n            if (_13848 > 0.5f)\n            {\n                _13881 = _13822.z;\n            }\n            else\n            {\n                _13881 = 1.0f - _13822.z;\n            }\n            float w = (_13854 * _13867) * _13881;\n            float3 _13895 = _13817 + float3(_13840, _13844, _13848);\n            int _13908 = int(((_13895.x + (4.0f * _13895.y)) + (16.0f * _13895.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13570 + _13698) + 1) + (_13908 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _13928 = int(blocks[_13908 & 3]);\n            if (_13928 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_13928 < 0))\n            {\n                continue;\n            }\n            float2 _13955 = float2(float(_13928 % 102) * 10.0f, 1024.0f + (float(_13928 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_13751)\n            {\n                float2 param_11 = _13955 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _13978 = ((_13598 - (brick.yzw + (_13895 * _13738))) * _13555) - moved;\n            float _13981 = length(_13978);\n            if (_13981 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _13990 = _13978 / _13981.xxx;\n                float _13997 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_13990, n)) * 0.5f);\n                w *= (_13997 * _13997);\n                if (!_13747)\n                {\n                    float3 param_12 = _13990;\n                    float2 param_13 = (_13955 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _14018 = fa_gi_fetch(param_13);\n                    float _14025 = min(_13981 / _13551.y, 1.0f);\n                    float _14028 = _14018.x;\n                    if (_14025 > _14028)\n                    {\n                        float _14041 = max(_14018.y - (_14028 * _14028), 0.0f);\n                        float _14046 = _14025 - _14028;\n                        float _14055 = _14041 / max(_14041 + (_14046 * _14046), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_14055 * _14055) * _14055);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _13955 + float2(0.5f, 10.5f);\n            float4 _14075 = fa_gi_fetch(param_14);\n            float2 param_15 = _13955 + float2(1.5f, 10.5f);\n            float4 _14080 = fa_gi_fetch(param_15);\n            float2 param_16 = _13955 + float2(2.5f, 10.5f);\n            float4 _14085 = fa_gi_fetch(param_16);\n            float2 param_17 = _13955 + float2(3.5f, 10.5f);\n            float4 _14090 = fa_gi_fetch(param_17);\n            float2 param_18 = _13955 + float2(4.5f, 10.5f);\n            float4 _14095 = fa_gi_fetch(param_18);\n            float2 param_19 = _13955 + float2(5.5f, 10.5f);\n            float4 _14100 = fa_gi_fetch(param_19);\n            float2 param_20 = _13955 + float2(6.5f, 10.5f);\n            here += ((((((((((_14075.xyz * 0.2820948064327239990234375f) + (float3(_14075.w, _14080.xy) * _13625)) + (float3(_14080.zw, _14085.x) * _13629)) + (_14085.yzw * _13633)) + (_14090.xyz * _13640)) + (float3(_14090.w, _14095.xy) * _13647)) + (float3(_14095.zw, _14100.x) * _13656)) + (_14100.yzw * _13663)) + (fa_gi_fetch(param_20).xyz * _13676)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _14191 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_14191 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_14191 / total));\n        weights += _14191;\n        if (_13741 || (_14191 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13816, 1.0f.xxx), 2.0f);\n        }\n        if (_13608 && (_14191 > strongest))\n        {\n            strongest = _14191;\n            spacing = _13555 * _13738;\n            info.x = float(_13734);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _13551.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _14265 = !moving;\n    bool _14272;\n    if (_14265)\n    {\n        _14272 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _14272 = _14265;\n    }\n    if (_14272)\n    {\n        return;\n    }\n    float4 _14277 = slot;\n    float _14279 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _14277;\n    spacing = _14279;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _14288 = left * layer.w;\n    bool _14291 = !(left > 0.001000000047497451305389404296875f);\n    bool _14298;\n    if (!_14291)\n    {\n        _14298 = !(_14288 > 0.0f);\n    }\n    else\n    {\n        _14298 = _14291;\n    }\n    if (_14298)\n    {\n        return;\n    }\n    acc += (layer.xyz * _14288);\n    left -= _14288;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _14316 = int(_1283_fa_pv.x + 0.5f);\n    int _14321 = int(_1283_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _14321) && (i < 8); i++)\n    {\n        int param = _14316;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _14363 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _14363;\n        if (!(_14363.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_14321 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _7416 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _7424 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _7427 = int(_7416);\n    int _7430 = int(_7424);\n    float _7440 = _7424 - float(_7430);\n    int _7494 = (_7427 * 9) + _7430;\n    int _7514 = ((_7427 + 1) * 9) + _7430;\n    return lerp(lerp(_7490[_7494], _7490[_7494 + 1], _7440), lerp(_7490[_7514], _7490[_7514 + 1], _7440), _7416 - float(_7427));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _17067 = false;\n    float _17068 = 1.0f;\n    float _17069 = 1.0f;\n    float _17070 = 1.0f;\n    float _17071 = 0.0f;\n    float _17072 = 0.0f;\n    float _17073 = 0.0f;\n    float _17074 = 0.0f;\n    float _17076 = 1.0f;\n    bool _17077 = false;\n    float3 _17078 = 0.0f.xxx;\n    float _17079 = 1.0f;\n    float _17080 = 1.0f;\n    float _17081 = 1.0f;\n    float _17082 = 0.0f;\n    float _17083 = 0.0f;\n    float3 _17084 = float3(1.0f, 0.0f, 0.0f);\n    float3 _17085 = float3(0.0f, 0.0f, 1.0f);\n    float _17086 = 1.0f;\n    float _17087 = 1.0f;\n    bool _17088 = false;\n    float _17089 = 0.0f;\n    float3 _17090 = float3(1.0f, 0.0f, 0.0f);\n    float _17091 = 0.0f;\n    float _17092 = 0.0f;\n    float3 _17093 = 1.0f.xxx;\n    float _17094 = 0.0f;\n    float _7573 = clamp(s.specular, 0.0f, 1.0f);\n    float _7577 = clamp(s.ior, 1.0f, 3.0f);\n    bool _7582 = (_7573 != 1.0f) || (_7577 != 1.5f);\n    bool _7590;\n    if (!_7582)\n    {\n        _7590 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _7590 = _7582;\n    }\n    if (_7590)\n    {\n        float _7598 = (_7577 - 1.0f) / (_7577 + 1.0f);\n        f0 = lerp(min((_7598 * _7598).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _7573, s.albedo, metallic.xxx);\n        _17068 = lerp(_7573, 1.0f, metallic);\n        _17067 = true;\n    }\n    float _7625 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_7625 > 0.0f)\n    {\n        float _7633 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _17071 = _7625;\n        _17072 = _7633;\n        float _7640 = _7633 * _7633;\n        _17073 = _7640;\n        _17074 = _7640 * _7640;\n        float _7652 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _17076 = _7652;\n        _17069 = 1.0f - (_7625 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _7652, 0.0f, 1.0f), 5.0f))));\n        _17067 = true;\n    }\n    float3 _7671 = max(s.sheen_color, 0.0f.xxx);\n    float _7680 = max(_7671.x, max(_7671.y, _7671.z));\n    if (_7680 > 0.0f)\n    {\n        float _7688 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _17077 = true;\n        _17078 = _7671;\n        _17079 = _7688;\n        _17080 = _7688 * _7688;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _7688;\n        float _7705 = fa_sheen_albedo(param, param_1);\n        _17082 = _7705;\n        _17081 = 1.0f - min(_7680 * _7705, 1.0f);\n        _17067 = true;\n    }\n    _17070 = _17069 * _17081;\n    float _7724 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_7724 != 0.0f)\n    {\n        float3 _7739 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7739;\n        if (dot(_7739, _7739) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7751 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_7751.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7751.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7751.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7755 = t;\n        float3 _7756 = normalize(_7755);\n        t = _7756;\n        float3 _7781 = normalize((_7756 * cos(s.anisotropy_rotation)) + ((cross(n, _7756) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _17084 = _7781;\n        _17085 = cross(n, _7781);\n        float _7791 = roughness * roughness;\n        float _7797 = lerp(_7791, 1.0f, _7724 * _7724);\n        bool _7799 = _7724 > 0.0f;\n        _17086 = _7799 ? _7797 : _7791;\n        _17087 = _7799 ? _7791 : _7797;\n        _17083 = _7724;\n        _17067 = true;\n    }\n    float _7816 = clamp(s.hair, 0.0f, 1.0f);\n    if (_7816 > 0.0f)\n    {\n        float3 _7831 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7831;\n        if (dot(_7831, _7831) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7842 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_7842.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7842.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7842.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7846 = t_1;\n        float3 _7847 = normalize(_7846);\n        t_1 = _7847;\n        float3 _7856 = cross(n, _7847) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _17090 = normalize((t_1 * s.hair_flow.x) + (_7856 * s.hair_flow.y));\n        }\n        else\n        {\n            _17090 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7856 * sin(s.anisotropy_rotation)));\n        }\n        _17088 = true;\n        _17089 = _7816;\n        _17091 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _17092 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _17093 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _17094 = clamp(s.hair_wrap, 0.0f, 1.0f) * _7816;\n        _17067 = true;\n    }\n    FaLayers _17123 = { _17067, _17068, _17069, _17070, _17071, _17072, _17073, _17074, i.world_normal, _17076, _17077, _17078, _17079, _17080, _17081, _17082, _17083, _17084, _17085, _17086, _17087, _17088, _17089, _17090, _17091, _17092, _17093, _17094 };\n    return _17123;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_1283_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _6576 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _6576;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_1283_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _7228 = (1.0f - _1283_fa_rpa_tile.w) - _1283_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _7233 = _1283_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_7228 > 0.0005000000237487256526947021484375f)\n    {\n        if (_7233)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _1283_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _7228;\n            }\n        }\n        else\n        {\n            amb = _1283_fa_ambient.xyz * _7228;\n        }\n    }\n    bool _7283 = _1283_fa_rpa_tile.w > 0.0f;\n    if (_7283)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _1283_fa_rpa_tile.xy;\n            float param_4 = _1283_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _1283_fa_rpa_tile.w);\n        }\n    }\n    bool _7314 = _1283_fa_rpb_tile.w > 0.0f;\n    if (_7314)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _1283_fa_rpb_tile.xy;\n            float param_7 = _1283_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _1283_fa_rpb_tile.w);\n        }\n    }\n    if ((_7233 || _7283) || _7314)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _12795 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _12800 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _12805 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _12810 = fa_light_texel(param_3);\n    bool _12813 = _12810.z < 0.5f;\n    bool _12821;\n    if (!_12813)\n    {\n        _12821 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _12821 = _12813;\n    }\n    if (_12821)\n    {\n        return 0.0f.xxx;\n    }\n    float _12828 = max(_12795.w, 9.9999997473787516355514526367188e-05f);\n    float3 _12831 = _12800.xyz;\n    float3 _12835 = _12795.xyz;\n    float3 _12839 = (fa_world_pos - _12835) / _12828.xxx;\n    float3 _12848 = min(_12839 + 0.5f.xxx, (_12831 - 0.5f.xxx) - _12839);\n    float _12857 = min(_12848.x, min(_12848.y, _12848.z));\n    if (!(_12857 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _12872 = _12831 - 1.0f.xxx;\n    float3 _12873 = clamp(_12839, 0.0f.xxx, _12872);\n    float3 _12881 = min(floor(_12873), max(_12831 - 2.0f.xxx, 0.0f.xxx));\n    float3 _12885 = _12873 - _12881;\n    float3 _12896 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _12828));\n    int _12901 = int(_12805.y + 0.5f);\n    float _12906 = 0.3257350027561187744140625f * n.y;\n    float _12910 = 0.3257350027561187744140625f * n.z;\n    float _12914 = 0.3257350027561187744140625f * n.x;\n    float _12921 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _12928 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _12937 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _12944 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _12957 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _12964 = 8 + int(_12810.w);\n    float _12991;\n    float _13004;\n    float _13018;\n    for (int k = 0; k < _12964; k++)\n    {\n        float _12977 = float(k & 1);\n        float _12981 = float((k >> 1) & 1);\n        float _12985 = float((k >> 2) & 1);\n        if (_12977 > 0.5f)\n        {\n            _12991 = _12885.x;\n        }\n        else\n        {\n            _12991 = 1.0f - _12885.x;\n        }\n        if (_12981 > 0.5f)\n        {\n            _13004 = _12885.y;\n        }\n        else\n        {\n            _13004 = 1.0f - _12885.y;\n        }\n        if (_12985 > 0.5f)\n        {\n            _13018 = _12885.z;\n        }\n        else\n        {\n            _13018 = 1.0f - _12885.z;\n        }\n        float _13028 = (_12991 * _13004) * _13018;\n        if (!(_13028 > 0.0f))\n        {\n            continue;\n        }\n        float3 _13041 = min(_12881 + float3(_12977, _12981, _12985), _12872);\n        int _13061 = int(((_12805.x + _13041.x) + (_12800.x * (_13041.y + (_12800.y * _13041.z)))) + 0.5f);\n        float2 _13075 = float2(float(_13061 % _12901) * 10.0f, 1024.0f + (float(_13061 / _12901) * 11.0f));\n        float2 param_4 = _13075 + float2(9.5f, 10.5f);\n        float4 _13083 = fa_gi_fetch(param_4);\n        bool _13086 = _13083.y < 0.5f;\n        bool _13095;\n        if (!_13086)\n        {\n            _13095 = _13083.x > _12810.y;\n        }\n        else\n        {\n            _13095 = _13086;\n        }\n        if (_13095)\n        {\n            continue;\n        }\n        float3 _13107 = _12896 - (_12835 + (_13041 * _12828));\n        float _13110 = length(_13107);\n        float3 _13116 = _13107 / max(_13110, 9.9999997473787516355514526367188e-05f).xxx;\n        float _13126 = max(9.9999997473787516355514526367188e-05f, (dot(-_13116, n) + 1.0f) * 0.5f);\n        float w = _13028 * (_13126 * _13126);\n        float3 param_5 = _13116;\n        float2 param_6 = (_13075 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _13145 = fa_gi_fetch(param_6);\n        float _13152 = _13110 / max(_12805.z, 9.9999997473787516355514526367188e-05f);\n        float _13155 = _13145.x;\n        if (_13152 > _13155)\n        {\n            float _13168 = max(_13145.y - (_13155 * _13155), 0.0f);\n            float _13173 = _13152 - _13155;\n            float _13182 = _13168 / max(_13168 + (_13173 * _13173), 9.9999999600419720025001879548654e-13f);\n            w *= ((_13182 * _13182) * _13182);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _13075 + float2(0.5f, 10.5f);\n        float2 param_8 = _13075 + float2(1.5f, 10.5f);\n        float2 param_9 = _13075 + float2(2.5f, 10.5f);\n        float2 param_10 = _13075 + float2(3.5f, 10.5f);\n        float2 param_11 = _13075 + float2(4.5f, 10.5f);\n        float2 param_12 = _13075 + float2(5.5f, 10.5f);\n        float2 param_13 = _13075 + float2(6.5f, 10.5f);\n        float2 param_14 = _13075 + float2(7.5f, 10.5f);\n        float2 param_15 = _13075 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _12906)) + (fa_gi_fetch(param_9).xyz * _12910)) + (fa_gi_fetch(param_10).xyz * _12914)) + (fa_gi_fetch(param_11).xyz * _12921)) + (fa_gi_fetch(param_12).xyz * _12928)) + (fa_gi_fetch(param_13).xyz * _12937)) + (fa_gi_fetch(param_14).xyz * _12944)) + (fa_gi_fetch(param_15).xyz * _12957)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_12857 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _13306;\n    if (_1283_fa_gi.z > 0.5f)\n    {\n        _13306 = _12810.x;\n    }\n    else\n    {\n        _13306 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_12805.w * _13306);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _13326 = _1283_fa_stereo_px.x > 0.0f;\n    bool _13334;\n    if (_13326)\n    {\n        _13334 = gl_FragCoord.x >= _1283_fa_stereo_px.x;\n    }\n    else\n    {\n        _13334 = _13326;\n    }\n    float4 _13335;\n    if (_13334)\n    {\n        _13335 = _1283_fa_camera_pos_r;\n    }\n    else\n    {\n        _13335 = _1283_fa_camera_pos;\n    }\n    float3 _13347 = normalize(_13335.xyz - fa_world_pos);\n    int _13352 = int(_1283_fa_gi.x + 0.5f);\n    int _13357 = int(_1283_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _13357) && (k < 8); k++)\n    {\n        int param = _13352 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _13347;\n        float3 _13382 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _13387 = param_3 * left;\n        acc += (_13382 * _13387);\n        left -= _13387;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _14700 = 1.0f - fa_pv_cover;\n    float left = _14700;\n    if ((_1283_fa_gi.y > 0.5f) && (_14700 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _14715 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _14715;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_1283_fa_gi_px.x > 0.5f)\n    {\n        float4 _14756 = float4(fa_world_pos, 1.0f);\n        float2 _14775 = float2(dot(_1283_fa_ct_vpx, _14756), dot(_1283_fa_ct_vpy, _14756)) / max(dot(_1283_fa_ct_vpw, _14756), 9.9999997473787516355514526367188e-05f).xx;\n        float _14784;\n        if (_1283_fa_ct_a.y > 0.5f)\n        {\n            _14784 = (_14775.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _14784 = 0.5f - (_14775.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_14775.x * 0.5f) + 0.5f, _14784) * _1283_fa_ct_a.zw), int2(0, 0), int2(_1283_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_1283_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _1283_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_1283_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_1283_fa_cl_info.x) + int(_1283_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_1283_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _9402;\n    if (fa_lm.z > 0.5f)\n    {\n        _9402 = 0.0f;\n    }\n    else\n    {\n        _9402 = (1.0f - clamp(_1283_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _9418 = _1283_fa_gi_px.y > 0.5f;\n    if ((_9402 >= 1.0f) && (!_9418))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _9433 = fa_light_texel(param_1);\n    bool _9448;\n    if (_9418)\n    {\n        _9448 = (int(_9433.y + 0.5f) & (int(_1283_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _9448 = _9418;\n    }\n    if (_9448)\n    {\n        return 0.0f;\n    }\n    bool _9453 = _9402 < 1.0f;\n    bool _9459;\n    if (_9453)\n    {\n        _9459 = _9433.w > 0.5f;\n    }\n    else\n    {\n        _9459 = _9453;\n    }\n    return _9459 ? _9402 : 1.0f;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _9721 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _9727;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _9727 = normalize(_9721);\n    }\n    else\n    {\n        _9727 = normalize(_9721 - world_pos);\n    }\n    float3 _9742;\n    if (dot(gn, _9727) < 0.0f)\n    {\n        _9742 = -gn;\n    }\n    else\n    {\n        _9742 = gn;\n    }\n    return _9742;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _1345_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _1345_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_cloud_shadow(float4 e, float2 centre, float3 p, float3 l)\n{\n    float2 _1396 = ((p.xz - ((l.xz / max(l.y, 0.07999999821186065673828125f).xx) * p.y)) * float2(e.w, -e.w)) + 0.5f.xx;\n    float2 _1409 = abs(_1396 - ((centre * float2(e.w, -e.w)) + 0.5f.xx));\n    float _1415 = floor(e.z * 0.000244140625f);\n    float2 param = float2(e.z - (_1415 * 4096.0f), _1415);\n    float2 param_1 = frac(_1396);\n    return lerp(lerp(fa_cookie_sample(param, param_1), e.x.xxx, clamp((max(_1409.x, _1409.y) - 0.4199999868869781494140625f) * 12.5f, 0.0f, 1.0f).xxx), 1.0f.xxx, clamp((p.y - e.y) * 0.0024999999441206455230712890625f, 0.0f, 1.0f).xxx);\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1550 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1563 = (c - (ru * hx)) - p;\n        float3 _1569 = ru * (2.0f * hx);\n        float _1575 = max(dot(_1569, _1569), 9.9999999392252902907785028219223e-09f);\n        float _1579 = dot(_1563, _1569);\n        float t = clamp((-_1579) / _1575, 0.0f, 1.0f);\n        if (_1550)\n        {\n            float _1594 = dot(r, _1569);\n            float _1600 = _1575 - (_1594 * _1594);\n            if (abs(_1600) > (9.9999997473787516355514526367188e-06f * _1575))\n            {\n                t = clamp(((dot(r, _1563) * _1594) - _1579) / _1600, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1563) + (_1569 * t);\n    }\n    float3 q = p;\n    float _1632 = dot(r, axis);\n    bool _1639;\n    if (_1550)\n    {\n        _1639 = abs(_1632) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1639 = _1550;\n    }\n    if (_1639)\n    {\n        float _1649 = dot(c - p, axis) / _1632;\n        if (_1649 > 0.0f)\n        {\n            q = p + (r * _1649);\n        }\n    }\n    float3 _1662 = q - c;\n    float2 xy = float2(dot(_1662, ru), dot(_1662, uu));\n    if (shape > 0.5f)\n    {\n        float _1677 = length(xy);\n        if (_1677 > hx)\n        {\n            xy *= (hx / _1677);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _1156 = abs(d);\n    float _1158 = _1156.x;\n    float _1160 = _1156.y;\n    bool _1161 = _1158 >= _1160;\n    bool _1169;\n    if (_1161)\n    {\n        _1169 = _1158 >= _1156.z;\n    }\n    else\n    {\n        _1169 = _1161;\n    }\n    int _1170;\n    if (_1169)\n    {\n        _1170 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _1183;\n        if (_1160 >= _1156.z)\n        {\n            _1183 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _1183 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _1170 = _1183;\n    }\n    return _1170;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _1470 = dot(d, right);\n    float _1474 = dot(d, up);\n    float _1485;\n    if (((_1470 * _1470) + (_1474 * _1474)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _1485 = atan2(_1474, _1470) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _1485 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_1485 - floor(_1485)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1715 = fa_light_base(param);\n    bool _1719 = _1283_fa_ambient.w > 4.5f;\n    int param_1 = _1715;\n    float4 _1723 = fa_light_texel(param_1);\n    int param_2 = _1715 + 1;\n    float4 _1728 = fa_light_texel(param_2);\n    float _1731 = _1728.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1741 = _1719 && (_1731 > 2.5f);\n    fa_light_is_area = _1741;\n    bool _1743 = _1731 < 0.5f;\n    float3 l;\n    if (_1743)\n    {\n        l = normalize(_1723.xyz);\n        if (_1719)\n        {\n            int param_3 = _1715 + 6;\n            float4 _1757 = fa_light_texel(param_3);\n            float _1759 = _1757.z;\n            if (_1759 > 0.5f)\n            {\n                int param_4 = _1715 + 4;\n                float4 _1767 = fa_light_texel(param_4);\n                int param_5 = _1715 + 5;\n                float4 _1772 = fa_light_texel(param_5);\n                bool _1793 = _1759 < 1.5f;\n                bool _1800;\n                if (!_1793)\n                {\n                    _1800 = _1759 > 2.5f;\n                }\n                else\n                {\n                    _1800 = _1793;\n                }\n                if (_1800)\n                {\n                    float2 param_6 = _1757.xy;\n                    float2 param_7 = frac(float2(dot(world_pos, _1767.xyz) * _1767.w, (-dot(world_pos, _1772.xyz)) * _1772.w) + 0.5f.xx);\n                    fa_light_tint = fa_cookie_sample(param_6, param_7);\n                }\n                if (_1759 > 1.5f)\n                {\n                    int param_8 = _1715 + 7;\n                    int param_9 = _1715 + 2;\n                    float4 param_10 = fa_light_texel(param_8);\n                    float2 param_11 = float2(_1757.w, fa_light_texel(param_9).w);\n                    float3 param_12 = world_pos;\n                    float3 param_13 = l;\n                    fa_light_tint *= fa_cloud_shadow(param_10, param_11, param_12, param_13);\n                }\n            }\n        }\n    }\n    else\n    {\n        float3 _1840 = _1723.xyz;\n        float3 _1842 = _1840 - world_pos;\n        float3 to_light = _1842;\n        float _1845 = length(_1842);\n        float reach = _1845;\n        bool front = true;\n        if (_1741)\n        {\n            int param_14 = _1715 + 7;\n            reach = max(_1845 - fa_light_texel(param_14).w, 0.0f);\n            int param_15 = _1715 + 4;\n            float4 _1868 = fa_light_texel(param_15);\n            int param_16 = _1715 + 5;\n            float4 _1873 = fa_light_texel(param_16);\n            int param_17 = _1715 + 6;\n            float4 _1878 = fa_light_texel(param_17);\n            float _1879 = _1878.w;\n            int param_18 = _1715 + 2;\n            float3 _1886 = normalize(fa_light_texel(param_18).xyz);\n            bool _1888 = _1879 > 1.5f;\n            bool _1896;\n            if (!_1888)\n            {\n                _1896 = dot(_1886, to_light) < 0.0f;\n            }\n            else\n            {\n                _1896 = _1888;\n            }\n            front = _1896;\n            float3 r = 0.0f.xxx;\n            bool _1902 = _1283_fa_stereo_px.x > 0.0f;\n            bool _1913;\n            if (_1902)\n            {\n                _1913 = gl_FragCoord.x >= _1283_fa_stereo_px.x;\n            }\n            else\n            {\n                _1913 = _1902;\n            }\n            float4 _1914;\n            if (_1913)\n            {\n                _1914 = _1283_fa_camera_pos_r;\n            }\n            else\n            {\n                _1914 = _1283_fa_camera_pos;\n            }\n            float3 _1927 = _1914.xyz - world_pos;\n            bool _1931 = dot(n, n) > 0.5f;\n            bool _1939;\n            if (_1931)\n            {\n                _1939 = dot(_1927, _1927) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1939 = _1931;\n            }\n            if (_1939)\n            {\n                r = reflect(-normalize(_1927), normalize(n));\n            }\n            float3 param_19 = _1840;\n            float3 param_20 = _1886;\n            float3 param_21 = _1868.xyz;\n            float3 param_22 = _1873.xyz;\n            float param_23 = _1868.w;\n            float param_24 = _1873.w;\n            float param_25 = _1879;\n            float3 param_26 = world_pos;\n            float3 param_27 = r;\n            to_light = fa_area_point(param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27) - world_pos;\n        }\n        float _1975 = length(to_light);\n        dist = _1975;\n        l = to_light / max(_1975, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1989 = reach / max(_1723.w, 0.001000000047497451305389404296875f);\n        float _1995 = clamp(1.0f - (_1989 * _1989), 0.0f, 1.0f);\n        float _1997;\n        if (front)\n        {\n            _1997 = _1995 * _1995;\n        }\n        else\n        {\n            _1997 = 0.0f;\n        }\n        atten = _1997;\n        bool _2008 = _1731 < 2.5f;\n        if ((_1731 > 1.5f) && _2008)\n        {\n            int param_28 = _1715 + 2;\n            float4 _2016 = fa_light_texel(param_28);\n            float _2026 = _2016.w;\n            int param_29 = _1715 + 3;\n            float4 _2031 = fa_light_texel(param_29);\n            float _2032 = _2031.x;\n            float cos_inner = _2032;\n            if (_2032 > 1.5f)\n            {\n                cos_inner = lerp(_2026, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_2026, cos_inner, dot(-l, normalize(_2016.xyz)));\n        }\n        if (_1719 && (_1731 < 1.5f))\n        {\n            int param_30 = _1715 + 6;\n            float4 _2056 = fa_light_texel(param_30);\n            if (_2056.z > 0.5f)\n            {\n                float3 _2064 = -to_light;\n                int param_31 = _1715 + 4;\n                int param_32 = _1715 + 5;\n                float3 _2078 = fa_light_texel(param_31).xyz;\n                float3 _2082 = fa_light_texel(param_32).xyz;\n                float3 _2091 = float3(dot(_2064, _2078), dot(_2064, _2082), dot(_2064, cross(_2078, _2082)));\n                float3 param_33 = _2091;\n                int _2095 = fa_cube_face(param_33);\n                int param_34 = _2095;\n                float3 param_35;\n                float3 param_36;\n                fa_cube_face_basis(param_34, param_35, param_36);\n                float2 _2122 = float2(dot(_2091, cross(param_35, param_36)), dot(_2091, param_36)) / max(dot(_2091, param_35), 9.9999997473787516355514526367188e-05f).xx;\n                int _2126 = _2095 / 3;\n                float2 param_37 = _2056.xy + (float2(float(_2095 - (_2126 * 3)), float(_2126)) * 256.0f);\n                float2 param_38 = float2(0.5f + (0.5f * _2122.x), 0.5f - (0.5f * _2122.y));\n                fa_light_tint = fa_cookie_sample(param_37, param_38);\n            }\n            int param_39 = _1715 + 7;\n            float4 _2156 = fa_light_texel(param_39);\n            if (_2156.z > 0.5f)\n            {\n                int param_40 = _1715 + 2;\n                int param_41 = _1715 + 4;\n                int param_42 = _1715 + 5;\n                float2 param_43 = _2156.xy;\n                float3 param_44 = -l;\n                float3 param_45 = normalize(fa_light_texel(param_40).xyz);\n                float3 param_46 = fa_light_texel(param_41).xyz;\n                float3 param_47 = fa_light_texel(param_42).xyz;\n                atten *= fa_ies_sample(param_43, param_44, param_45, param_46, param_47);\n            }\n        }\n        else\n        {\n            if (_1719 && _2008)\n            {\n                int param_48 = _1715 + 6;\n                float4 _2203 = fa_light_texel(param_48);\n                int param_49 = _1715 + 7;\n                float4 _2208 = fa_light_texel(param_49);\n                bool _2211 = _2203.z > 0.5f;\n                bool _2218;\n                if (!_2211)\n                {\n                    _2218 = _2208.z > 0.5f;\n                }\n                else\n                {\n                    _2218 = _2211;\n                }\n                if (_2218)\n                {\n                    int param_50 = _1715 + 2;\n                    float4 _2225 = fa_light_texel(param_50);\n                    float3 _2229 = normalize(_2225.xyz);\n                    int param_51 = _1715 + 4;\n                    float4 _2234 = fa_light_texel(param_51);\n                    int param_52 = _1715 + 5;\n                    float4 _2239 = fa_light_texel(param_52);\n                    if (_2211)\n                    {\n                        float3 _2247 = -to_light;\n                        float _2254 = _2225.w;\n                        float _2270 = 0.5f / max(dot(_2247, _2229) * (sqrt(max(1.0f - (_2254 * _2254), 0.0f)) / max(_2254, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_53 = _2203.xy;\n                        float2 param_54 = float2(0.5f + (dot(_2247, _2234.xyz) * _2270), 0.5f - (dot(_2247, _2239.xyz) * _2270));\n                        fa_light_tint = fa_cookie_sample(param_53, param_54);\n                    }\n                    if (_2208.z > 0.5f)\n                    {\n                        float2 param_55 = _2208.xy;\n                        float3 param_56 = -l;\n                        float3 param_57 = _2229;\n                        float3 param_58 = _2234.xyz;\n                        float3 param_59 = _2239.xyz;\n                        atten *= fa_ies_sample(param_55, param_56, param_57, param_58, param_59);\n                    }\n                }\n            }\n        }\n    }\n    float3 _17055 = _1728.xyz * atten;\n    if (_1719)\n    {\n        _17055 *= fa_light_tint;\n    }\n    int _2339;\n    if (_1743)\n    {\n        _2339 = 0;\n    }\n    else\n    {\n        _2339 = ((_1731 > 1.5f) && (_1731 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _17066 = { l, _17055, atten, 1.0f, dist, _2339 };\n    return _17066;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _3082;\n    if (i == 0)\n    {\n        _3082 = _3094_fa_shadow_split.x;\n    }\n    else\n    {\n        float _3100;\n        if (i == 1)\n        {\n            _3100 = _3094_fa_shadow_split.y;\n        }\n        else\n        {\n            float _3108;\n            if (i == 2)\n            {\n                _3108 = _3094_fa_shadow_split.z;\n            }\n            else\n            {\n                _3108 = _3094_fa_shadow_split.w;\n            }\n            _3100 = _3108;\n        }\n        _3082 = _3100;\n    }\n    return _3082;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_3094_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3550 = fa_vsm_texel(param);\n    int _3553 = entry & 3;\n    float _3556;\n    if (_3553 == 0)\n    {\n        _3556 = _3550.x;\n    }\n    else\n    {\n        float _3564;\n        if (_3553 == 1)\n        {\n            _3564 = _3550.y;\n        }\n        else\n        {\n            float _3572;\n            if (_3553 == 2)\n            {\n                _3572 = _3550.z;\n            }\n            else\n            {\n                _3572 = _3550.w;\n            }\n            _3564 = _3572;\n        }\n        _3556 = _3564;\n    }\n    return _3556;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3599 = 0.125f * exp2(float(level));\n    float _3605 = exp2(float(got - level));\n    float _3628 = _3599 * _3605;\n    return float4(_3094_fa_vsm_win[got].xy + (floor((page + floor(((_3094_fa_vsm_win[level].xy - _3094_fa_vsm_win[got].xy) / _3599.xx) + 0.5f.xx)) / _3605.xx) * _3628), _3628, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3647 = 0.125f * exp2(float(level));\n    float2 _3656 = floor((at - _3094_fa_vsm_win[level].xy) / _3647.xx);\n    float _3658 = _3656.x;\n    bool _3659 = _3658 < 0.0f;\n    bool _3666;\n    if (!_3659)\n    {\n        _3666 = _3656.y < 0.0f;\n    }\n    else\n    {\n        _3666 = _3659;\n    }\n    bool _3673;\n    if (!_3666)\n    {\n        _3673 = _3658 >= 64.0f;\n    }\n    else\n    {\n        _3673 = _3666;\n    }\n    bool _3680;\n    if (!_3673)\n    {\n        _3680 = _3656.y >= 64.0f;\n    }\n    else\n    {\n        _3680 = _3673;\n    }\n    if (_3680)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3696 = (int2(_3094_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3656)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3696.y * 64) + _3696.x;\n    float _3708 = fa_vsm_entry(param, param_1);\n    if (_3708 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3720 = (int(_3708 + 0.5f) >> 14) & 15;\n    if (_3720 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3720;\n        float2 param_4 = _3656;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3708);\n    }\n    return float4(_3094_fa_vsm_win[level].xy + (_3656 * _3647), _3647, _3708);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3757 = int(found.w + 0.5f);\n    int _3765 = (_3757 & 16383) - 1;\n    int _3771 = int(_3094_fa_vsm_az.w + 0.5f);\n    float _3775 = found.z * 0.0078125f;\n    float _3780;\n    if (_3094_fa_shadow_bias.y > 0.0f)\n    {\n        _3780 = _3094_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3780 = found.z * 0.01171875f;\n    }\n    float _3793 = _3780 * b.z;\n    int _3819 = _3765 / _3771;\n    float2 _3830 = float2(float(_3765 - (_3819 * _3771)), float(_3819)) * 136.0f;\n    uv = ((_3830 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3793)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _3094_fa_vsm_atlas.xy;\n    rect = float4((_3830 + 0.5f.xx) / _3094_fa_vsm_atlas.xy, (_3830 + 135.5f.xx) / _3094_fa_vsm_atlas.xy);\n    float _3864 = max(_3094_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3869;\n    if (_3094_fa_shadow_bias.x > 0.0f)\n    {\n        _3869 = _3094_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3869 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3793)) - _3094_fa_vsm_ax.w) * _3094_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3869 * (1.0f + (0.5f * b.w))) / _3864), _3775, _3864, ((_3775 * min(b.w, 3.0f)) * 0.5f) / _3864);\n    fa_vsm_fresh = float(_3757 >> 18);\n    return (_3757 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _3397 = max(_3094_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _3402 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3408 = sqrt(1.0f - (_3402 * _3402));\n    float _3416 = min(_3408 / max(_3402, 0.20000000298023223876953125f), 4.0f);\n    float _3421;\n    if (_3094_fa_shadow_bias.y > 0.0f)\n    {\n        _3421 = _3094_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3421 = 1.5f * _3094_fa_shadow_info[ci].x;\n    }\n    float4 _3446 = mul(float4(world + (n * (_3421 * _3408)), 1.0f), _3094_fa_shadow_mat[ci]);\n    rect = _3094_fa_shadow_rect[ci];\n    uv = _3446.xy;\n    z = 0.0f.xxxx;\n    float _3454 = _3446.x;\n    bool _3457 = _3454 < rect.x;\n    bool _3466;\n    if (!_3457)\n    {\n        _3466 = _3454 > rect.z;\n    }\n    else\n    {\n        _3466 = _3457;\n    }\n    bool _3475;\n    if (!_3466)\n    {\n        _3475 = _3446.y < rect.y;\n    }\n    else\n    {\n        _3475 = _3466;\n    }\n    bool _3484;\n    if (!_3475)\n    {\n        _3484 = _3446.y > rect.w;\n    }\n    else\n    {\n        _3484 = _3475;\n    }\n    bool _3491;\n    if (!_3484)\n    {\n        _3491 = _3446.z > 1.0f;\n    }\n    else\n    {\n        _3491 = _3484;\n    }\n    if (_3491)\n    {\n        return false;\n    }\n    float _3500;\n    if (_3094_fa_shadow_bias.x > 0.0f)\n    {\n        _3500 = _3094_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3500 = 1.5f * _3094_fa_shadow_info[ci].x;\n    }\n    z = float4(_3446.z - ((_3500 * (1.0f + (0.5f * _3416))) / _3397), _3094_fa_shadow_info[ci].x, _3397, ((_3094_fa_shadow_info[ci].x * min(_3416, 3.0f)) * 0.5f) / _3397);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _3141 = fa_shadow_depth(param, param_1);\n    float _3145;\n    if (conv.x < 0.5f)\n    {\n        _3145 = _3141;\n    }\n    else\n    {\n        _3145 = (conv.y * conv.z) / (conv.z - (_3141 * (conv.z - conv.y)));\n    }\n    return _3145;\n}\n\nfloat fa_shadow_noise()\n{\n    float _3043;\n    if (gl_FragCoord.x >= _1283_fa_stereo_px.x)\n    {\n        _3043 = _1283_fa_stereo_px.x;\n    }\n    else\n    {\n        _3043 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_3043, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _3191 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _3197 = float2(cos(_3191), sin(_3191));\n    float2 dir = _3197;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _3206;\n        if (k < 0.0f)\n        {\n            _3206 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _3206 = k;\n        }\n        float _3228 = clamp((_3206 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _3246 = sqrt((float(i) + 0.5f) * 0.0625f) * _3228;\n            float2 param_3 = uv + (dir * (_3094_fa_shadow_bias.zw * _3246));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _3260 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_3260 < (zr - (_3246 * plane)))\n            {\n                sum += _3260;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _3288 = sum / cnt;\n        float _3298;\n        if (k < 0.0f)\n        {\n            _3298 = (-k) / max(_3288, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _3298 = k;\n        }\n        fa_shadow_want = ((max(zr - _3288, 0.0f) * unit) * _3298) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _3197;\n    }\n    float lit = 0.0f;\n    int _3332 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _3332; i_1++)\n    {\n        float _3351 = sqrt((float(i_1) + 0.5f) / float(_3332)) * radius;\n        float2 param_7 = uv + (dir * (_3094_fa_shadow_bias.zw * _3351));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_3351 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_3332);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_1283_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4852 = int(_3094_fa_shadow_cfg.x + 0.5f);\n    if (_4852 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4861 = _3094_fa_shadow_lcfg.y > 0.5f;\n    float _4871 = dot(world - _3094_fa_shadow_eye.xyz, _3094_fa_shadow_fwd.xyz);\n    float _4874;\n    if (_4861)\n    {\n        _4874 = _3094_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4852 - 1;\n        _4874 = fa_shadow_split_at(param);\n    }\n    if (_4871 > _4874)\n    {\n        return 1.0f;\n    }\n    int _4896 = int(_3094_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4861)\n    {\n        int _4913 = int(_3094_fa_vsm_sel.w + 0.5f);\n        float _4928 = log2(max(((_3094_fa_vsm_sel.x * _4871) + _3094_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _3094_fa_vsm_sel.z;\n        int _4933 = clamp(int(floor(_4928)), 0, _4913);\n        own = _4933;\n        if (((_3094_fa_shadow_cfg.y > 0.0f) && (_4928 > 0.0f)) && (_4933 < _4913))\n        {\n            t = clamp((frac(_4928) - (1.0f - _3094_fa_shadow_cfg.y)) / _3094_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4958 = (_4896 == 2) && (own < _4913);\n        wide = _4958;\n        int _4960;\n        if (_4958)\n        {\n            _4960 = min((own + 2), _4913);\n        }\n        else\n        {\n            _4960 = own;\n        }\n        m = _4960;\n        end = _4913 + 1;\n        tries = _4913 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4976 = _4852 > 1;\n        bool _4983;\n        if (_4976)\n        {\n            _4983 = _4871 > _3094_fa_shadow_split.x;\n        }\n        else\n        {\n            _4983 = _4976;\n        }\n        if (_4983)\n        {\n            m = 1;\n        }\n        bool _4987 = _4852 > 2;\n        bool _4994;\n        if (_4987)\n        {\n            _4994 = _4871 > _3094_fa_shadow_split.y;\n        }\n        else\n        {\n            _4994 = _4987;\n        }\n        if (_4994)\n        {\n            m = 2;\n        }\n        bool _4998 = _4852 > 3;\n        bool _5005;\n        if (_4998)\n        {\n            _5005 = _4871 > _3094_fa_shadow_split.z;\n        }\n        else\n        {\n            _5005 = _4998;\n        }\n        if (_5005)\n        {\n            m = 3;\n        }\n        int _5009 = min(_4852, 4);\n        end = _5009;\n        tries = _5009;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4861)\n    {\n        pa = float4(dot(world, _3094_fa_vsm_ax.xyz), dot(world, _3094_fa_vsm_ay.xyz), dot(n, _3094_fa_vsm_ax.xyz), dot(n, _3094_fa_vsm_ay.xyz));\n        float _5045 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _5051 = sqrt(1.0f - (_5045 * _5045));\n        pb = float4(dot(world, _3094_fa_vsm_az.xyz), dot(n, _3094_fa_vsm_az.xyz), _5051, min(_5051 / max(_5045, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _5144;\n    int _5215;\n    float _5243;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4861)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _5098 = fa_vsm_page_at(param_1, param_2);\n            float _5100 = _5098.w;\n            bool _5101 = _5100 >= 0.0f;\n            has = _5101;\n            none = (_5100 > (-1.5f)) && (!_5101);\n            if (_5101)\n            {\n                float4 param_3 = _5098;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _5121 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _5121;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _5137 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _5137;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _5144 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _5144 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4896;\n            float param_25 = _3094_fa_shadow_cfg.w;\n            float param_26 = _5144;\n            float _5186 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _5186;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _5215 = end;\n            }\n            else\n            {\n                _5215 = m + 1;\n            }\n            m = _5215;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4861)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_3094_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _5243 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _5243 = _3094_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _5262 = _3094_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _5243, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4871 - (fa_shadow_split_at(param_29) - _5262)) / _5262, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4861)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4861)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _5311 = max(_3094_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _3094_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4871 - (_3094_fa_shadow_split.x - _5311)) / _5311, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _5332;\n        if ((found + 1) < _4852)\n        {\n            _5332 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _5332 = 1.0f;\n        }\n        s = lerp(s, _5332, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5522 = _1283_fa_ct_b.y > 0.5f;\n    bool _5528;\n    if (_5522)\n    {\n        _5528 = _1283_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5528 = _5522;\n    }\n    if (_5528)\n    {\n        float _5542 = dot(_1283_fa_ct_fwd.xyz, fa_world_pos) + _1283_fa_ct_fwd.w;\n        float4 _5550 = float4(fa_world_pos, 1.0f);\n        float _5556 = dot(_1283_fa_ct_vpw, _5550);\n        if (_5556 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5575 = float2(dot(_1283_fa_ct_vpx, _5550), dot(_1283_fa_ct_vpy, _5550)) / _5556.xx;\n            float _5580 = (_5575.x * 0.5f) + 0.5f;\n            float _5584;\n            if (_1283_fa_ct_a.y > 0.5f)\n            {\n                _5584 = (_5575.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5584 = 0.5f - (_5575.y * 0.5f);\n            }\n            bool _5600 = _5580 >= 0.0f;\n            bool _5606;\n            if (_5600)\n            {\n                _5606 = _5580 < 1.0f;\n            }\n            else\n            {\n                _5606 = _5600;\n            }\n            bool _5612;\n            if (_5606)\n            {\n                _5612 = _5584 >= 0.0f;\n            }\n            else\n            {\n                _5612 = _5606;\n            }\n            bool _5618;\n            if (_5612)\n            {\n                _5618 = _5584 < 1.0f;\n            }\n            else\n            {\n                _5618 = _5612;\n            }\n            if (_5618)\n            {\n                int2 _5634 = clamp(int2(float2(_5580, _5584) * _1283_fa_ct_a.zw), int2(0, 0), int2(_1283_fa_ct_a.zw) - int2(1, 1));\n                float4 _5641 = fa_screen_tex.Load(int3(_5634, 0));\n                bool _5644 = _5641.w > 0.5f;\n                bool _5660;\n                if (_5644)\n                {\n                    _5660 = abs(_5542 - _5641.x) <= (((0.00200000009499490261077880859375f * _5542) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5660 = _5644;\n                }\n                if (_5660)\n                {\n                    rt_hit = true;\n                    rt_vis = _5641.y;\n                    if (_1283_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _5680 = fa_screen_tex.Load(int3(_5634 + int2(int(_1283_fa_ct_a.z), 0), 0));\n                        float _5681 = _5680.x;\n                        if (_5681 < 16777214.0f)\n                        {\n                            float param = _5681;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5694 = _1283_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _5694)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5707 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5707;\n    }\n    if (rt_hit)\n    {\n        float _5712;\n        if (_5694)\n        {\n            _5712 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5712 = rt_vis;\n        }\n        return _5712;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5730 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5737 = fa_screen_tex.Load(int3(_5730, 0));\n    bool _5740 = _5737.w > 0.5f;\n    bool _5750;\n    if (_5740)\n    {\n        _5750 = abs(d - _5737.x) <= tol;\n    }\n    else\n    {\n        _5750 = _5740;\n    }\n    if (_5750)\n    {\n        best = min(best, mod(floor(_5737.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5730;\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3927 = int(face.y + 0.5f);\n    int _3938 = 32 >> _3927;\n    int _3941 = 32 >> ((want < _3927) ? _3927 : want);\n    int n = _3941;\n    float2 _3953 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3965 = int2(clamp(floor(_3953 * float(_3941)), 0.0f.xx, float(_3941 - 1).xx));\n    int2 page = _3965;\n    int _3983 = (((((_3938 * _3938) - (_3941 * _3941)) * 4) / 3) + (_3965.y * _3941)) + _3965.x;\n    int param = int(face.x + 0.5f) + (_3983 >> 2);\n    float4 _3993 = fa_light_texel(param);\n    int _3996 = _3983 & 3;\n    float _4000;\n    if (_3996 == 0)\n    {\n        _4000 = _3993.x;\n    }\n    else\n    {\n        float _4008;\n        if (_3996 == 1)\n        {\n            _4008 = _3993.y;\n        }\n        else\n        {\n            float _4016;\n            if (_3996 == 2)\n            {\n                _4016 = _3993.z;\n            }\n            else\n            {\n                _4016 = _3993.w;\n            }\n            _4008 = _4016;\n        }\n        _4000 = _4008;\n    }\n    if (_4000 < 0.5f)\n    {\n        return -1;\n    }\n    int _4035 = int(_4000 + 0.5f);\n    int _4039 = (_4035 >> 14) & 15;\n    int _4041 = 32 >> _4039;\n    n = _4041;\n    float _4044 = float(_4041);\n    page = int2(clamp(floor(_3953 * _4044), 0.0f.xx, float(_4041 - 1).xx));\n    int _4056 = (_4035 & 16383) - 1;\n    int _4061 = int(_3094_fa_vsm_az.w + 0.5f);\n    float _4072 = ((2.0f * face.z) * q.z) / (_4044 * 128.0f);\n    float _4077;\n    if (biases.y > 0.0f)\n    {\n        _4077 = biases.y;\n    }\n    else\n    {\n        _4077 = 1.5f * _4072;\n    }\n    float3 _4091 = q + (dq * _4077);\n    float _4099 = _4091.z;\n    int _4119 = _4056 / _4061;\n    float2 _4129 = float2(float(_4056 - (_4119 * _4061)), float(_4119)) * 136.0f;\n    uv = ((_4129 + 4.0f.xx) + clamp(((((_4091.xy / ((2.0f * face.z) * max(_4099, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _3094_fa_vsm_atlas.xy;\n    rect = float4((_4129 + 0.5f.xx) / _3094_fa_vsm_atlas.xy, (_4129 + 135.5f.xx) / _3094_fa_vsm_atlas.xy);\n    float _4159;\n    if (biases.x > 0.0f)\n    {\n        _4159 = biases.x;\n    }\n    else\n    {\n        _4159 = 1.5f * _4072;\n    }\n    z = float4(_4099 - (_4159 * (1.0f + (0.5f * biases.z))), _4072, (_4072 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_4035 >> 18);\n    return _4039;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _4193 = _1283_fa_pbr.z < 0.5f;\n    bool _4200;\n    if (!_4193)\n    {\n        _4200 = _3094_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _4200 = _4193;\n    }\n    if (_4200)\n    {\n        return 1.0f;\n    }\n    int param = (int(_3094_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _4213 = fa_light_texel(param);\n    float _4214 = _4213.x;\n    if (_4214 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _4223 = int(_4214 + 0.5f);\n    int param_1 = _4223;\n    float4 _4227 = fa_light_texel(param_1);\n    int param_2 = _4223 + 1;\n    float4 _4232 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _4235 = _4227.y;\n    if (_4235 > 0.0f)\n    {\n        float _4252 = 1.0f - smoothstep(0.75f * _4235, _4235, length(world - _3094_fa_shadow_eye.xyz));\n        fade = _4252;\n        if (_4252 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _4260 = _4227.x;\n    bool _4261 = _4260 > 2.5f;\n    int face = 0;\n    bool _4265 = _4260 > 3.5f;\n    bool _4277;\n    if (!_4265)\n    {\n        bool _4270 = !_4261;\n        bool _4276;\n        if (_4270)\n        {\n            _4276 = _4260 > 1.5f;\n        }\n        else\n        {\n            _4276 = _4270;\n        }\n        _4277 = _4276;\n    }\n    else\n    {\n        _4277 = _4265;\n    }\n    if (_4277)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _4291 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _4297 = sqrt(1.0f - (_4291 * _4291));\n    int _4302 = int(_4227.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_4261)\n    {\n        int param_4 = _4223 + 2;\n        float4 _4321 = fa_light_texel(param_4);\n        int param_5 = (_4223 + 3) + face;\n        float4 _4328 = fa_light_texel(param_5);\n        if (_4328.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _4339 = world - lpos;\n        float3 axis;\n        if (_4265)\n        {\n            int param_6 = face;\n            float3 param_7 = _4339;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _4297;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _4223 + 4;\n            float3 _4369 = fa_light_texel(param_12).xyz;\n            int param_13 = _4223 + 5;\n            float3 _4375 = fa_light_texel(param_13).xyz;\n            int param_14 = _4223 + 6;\n            float3 _4381 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_4339, _4369), dot(_4339, _4375), dot(_4339, _4381));\n            float3 _4401 = float3(dot(n, _4369), dot(n, _4375), dot(n, _4381));\n            axis = _4401;\n            dq = _4401 * _4297;\n        }\n        planes = _4321.xy;\n        bool _4411 = q.z < _4321.x;\n        bool _4420;\n        if (!_4411)\n        {\n            _4420 = q.z > planes.y;\n        }\n        else\n        {\n            _4420 = _4411;\n        }\n        bool _4433;\n        if (!_4420)\n        {\n            _4433 = abs(q.x) > (_4321.w * q.z);\n        }\n        else\n        {\n            _4433 = _4420;\n        }\n        bool _4446;\n        if (!_4433)\n        {\n            _4446 = abs(q.y) > (_4321.w * q.z);\n        }\n        else\n        {\n            _4446 = _4433;\n        }\n        if (_4446)\n        {\n            return 1.0f;\n        }\n        float _4453 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_4232.xy, min(sqrt(1.0f - (_4453 * _4453)) / max(abs(dot(n, _4339)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_4328.xy, _4321.w, 0.0f);\n        int _4526 = clamp(int(floor(log2(max(max((_3094_fa_vsm_sel.x * dot(world - _3094_fa_shadow_eye.xyz, _3094_fa_shadow_fwd.xyz)) + _3094_fa_vsm_sel.y, 0.0f) / max(_4321.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _4232.z)), int(_4328.z + 0.5f), 5);\n        own = _4526;\n        bool _4531 = (_4302 == 2) && (_4526 < 5);\n        wide = _4531;\n        tries = _4531 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4540 = (_4223 + 2) + (face * 6);\n        int param_15 = _4540;\n        int param_16 = _4540 + 1;\n        int param_17 = _4540 + 3;\n        float4 _4554 = fa_light_texel(param_17);\n        int param_18 = _4540 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4540 + 5;\n        float4 _4563 = fa_light_texel(param_19);\n        float _4575 = _4563.x * max(dot(_4554, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4592 = clamp(dot(n, _4554.xyz), -1.0f, 1.0f);\n        float _4611 = min(sqrt(1.0f - (_4592 * _4592)) / max(abs(dot(n, world - lpos)) / max(dot(_4554, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4614 = _4232.y;\n        float _4616;\n        if (_4614 > 0.0f)\n        {\n            _4616 = _4614;\n        }\n        else\n        {\n            _4616 = 1.5f * _4575;\n        }\n        float4 _4636 = float4(world + (n * (_4616 * _4297)), 1.0f);\n        float _4640 = dot(_4554, _4636);\n        if (_4640 < _4563.y)\n        {\n            return 1.0f;\n        }\n        float2 _4657 = float2(dot(fa_light_texel(param_15), _4636), dot(fa_light_texel(param_16), _4636)) / _4640.xx;\n        uv = _4657;\n        bool _4662 = _4657.x < rect.x;\n        bool _4671;\n        if (!_4662)\n        {\n            _4671 = uv.x > rect.z;\n        }\n        else\n        {\n            _4671 = _4662;\n        }\n        bool _4680;\n        if (!_4671)\n        {\n            _4680 = uv.y < rect.y;\n        }\n        else\n        {\n            _4680 = _4671;\n        }\n        bool _4689;\n        if (!_4680)\n        {\n            _4689 = uv.y > rect.w;\n        }\n        else\n        {\n            _4689 = _4680;\n        }\n        if (_4689)\n        {\n            return 1.0f;\n        }\n        float _4695 = _4232.x;\n        float _4697;\n        if (_4695 > 0.0f)\n        {\n            _4697 = _4695;\n        }\n        else\n        {\n            _4697 = 1.5f * _4575;\n        }\n        z = float4(_4640 - (_4697 * (1.0f + (0.5f * _4611))), _4575, (_4575 * min(_4611, 3.0f)) * 0.5f, 0.0f);\n        planes = _4563.yz;\n    }\n    float s = -1.0f;\n    int _4737;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4769;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_4261)\n        {\n            if (wide)\n            {\n                _4737 = min((own + 2), 5);\n            }\n            else\n            {\n                _4737 = own;\n            }\n            int param_20 = _4737;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4758 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4758;\n            if (_4758 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4769 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4769 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _4302;\n        float param_37 = _4227.w;\n        float param_38 = _4769;\n        float _4812 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4812 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4812;\n        if (_4261)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4832;\n    if (s < 0.0f)\n    {\n        _4832 = 1.0f;\n    }\n    else\n    {\n        _4832 = lerp(1.0f, s, fade);\n    }\n    return _4832;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _6113 = _1283_fa_ct_b.w > 0.5f;\n    bool _6119;\n    if (_6113)\n    {\n        _6119 = _1283_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _6119 = _6113;\n    }\n    bool _6125;\n    if (_6119)\n    {\n        _6125 = _3094_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _6125 = _6119;\n    }\n    if (_6125)\n    {\n        int param = (int(_3094_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _6137 = fa_light_texel(param);\n        float _6138 = _6137.z;\n        if (_6138 > 0.5f)\n        {\n            traced = true;\n            float _6151 = dot(_1283_fa_ct_fwd.xyz, world) + _1283_fa_ct_fwd.w;\n            float _6156 = fa_rt_slope;\n            float _6157 = ((0.00200000009499490261077880859375f * _6151) + 0.00999999977648258209228515625f) + _6156;\n            float4 _6163 = float4(world, 1.0f);\n            float _6168 = dot(_1283_fa_ct_vpw, _6163);\n            if (_6168 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _6185 = float2(dot(_1283_fa_ct_vpx, _6163), dot(_1283_fa_ct_vpy, _6163)) / _6168.xx;\n                float _6190 = (_6185.x * 0.5f) + 0.5f;\n                float _6194;\n                if (_1283_fa_ct_a.y > 0.5f)\n                {\n                    _6194 = (_6185.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _6194 = 0.5f - (_6185.y * 0.5f);\n                }\n                bool _6210 = _6190 >= 0.0f;\n                bool _6216;\n                if (_6210)\n                {\n                    _6216 = _6190 < 1.0f;\n                }\n                else\n                {\n                    _6216 = _6210;\n                }\n                bool _6222;\n                if (_6216)\n                {\n                    _6222 = _6194 >= 0.0f;\n                }\n                else\n                {\n                    _6222 = _6216;\n                }\n                bool _6228;\n                if (_6222)\n                {\n                    _6228 = _6194 < 1.0f;\n                }\n                else\n                {\n                    _6228 = _6222;\n                }\n                if (_6228)\n                {\n                    int2 _6235 = int2(_1283_fa_ct_a.zw);\n                    int2 _6246 = clamp(int2(float2(_6190, _6194) * _1283_fa_ct_a.zw), int2(0, 0), _6235 - int2(1, 1));\n                    bool _6249 = _6138 < 1.5f;\n                    float _6250;\n                    if (_6249)\n                    {\n                        _6250 = 1.0f;\n                    }\n                    else\n                    {\n                        _6250 = (_6138 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _6264 = fa_screen_tex.Load(int3(_6246, 0));\n                    bool _6267 = _6264.w > 0.5f;\n                    bool _6277;\n                    if (_6267)\n                    {\n                        _6277 = abs(_6151 - _6264.x) <= _6157;\n                    }\n                    else\n                    {\n                        _6277 = _6267;\n                    }\n                    if (_6277)\n                    {\n                        best = mod(floor(_6264.z / _6250), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _6246;\n                    }\n                    else\n                    {\n                        int2 param_1 = _6246 + int2(-1, -1);\n                        int2 param_2 = _6235;\n                        float param_3 = _6151;\n                        float param_4 = _6157;\n                        float param_5 = _6250;\n                        float param_6 = best;\n                        float _6302 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _6302;\n                        int2 param_7 = _6246 + int2(0, -1);\n                        int2 param_8 = _6235;\n                        float param_9 = _6151;\n                        float param_10 = _6157;\n                        float param_11 = _6250;\n                        float param_12 = _6302;\n                        float _6316 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _6316;\n                        int2 param_13 = _6246 + int2(1, -1);\n                        int2 param_14 = _6235;\n                        float param_15 = _6151;\n                        float param_16 = _6157;\n                        float param_17 = _6250;\n                        float param_18 = _6316;\n                        float _6330 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _6330;\n                        int2 param_19 = _6246 + int2(-1, 0);\n                        int2 param_20 = _6235;\n                        float param_21 = _6151;\n                        float param_22 = _6157;\n                        float param_23 = _6250;\n                        float param_24 = _6330;\n                        float _6344 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _6344;\n                        int2 param_25 = _6246 + int2(1, 0);\n                        int2 param_26 = _6235;\n                        float param_27 = _6151;\n                        float param_28 = _6157;\n                        float param_29 = _6250;\n                        float param_30 = _6344;\n                        float _6358 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _6358;\n                        int2 param_31 = _6246 + int2(-1, 1);\n                        int2 param_32 = _6235;\n                        float param_33 = _6151;\n                        float param_34 = _6157;\n                        float param_35 = _6250;\n                        float param_36 = _6358;\n                        float _6372 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _6372;\n                        int2 param_37 = _6246 + int2(0, 1);\n                        int2 param_38 = _6235;\n                        float param_39 = _6151;\n                        float param_40 = _6157;\n                        float param_41 = _6250;\n                        float param_42 = _6372;\n                        float _6386 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _6386;\n                        int2 param_43 = _6246 + int2(1, 1);\n                        int2 param_44 = _6235;\n                        float param_45 = _6151;\n                        float param_46 = _6157;\n                        float param_47 = _6250;\n                        float param_48 = _6386;\n                        float _6400 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _6400;\n                    }\n                    if ((_1283_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _6419 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_6235.x, 0), 0));\n                        float _6423;\n                        if (_6249)\n                        {\n                            _6423 = _6419.y;\n                        }\n                        else\n                        {\n                            float _6431;\n                            if (_6138 < 2.5f)\n                            {\n                                _6431 = _6419.z;\n                            }\n                            else\n                            {\n                                _6431 = _6419.w;\n                            }\n                            _6423 = _6431;\n                        }\n                        if (_6423 < 16777214.0f)\n                        {\n                            float param_49 = _6423;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _6450 = !traced;\n    bool _6457;\n    if (!_6450)\n    {\n        _6457 = _1283_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _6457 = _6450;\n    }\n    if (_6457)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _6470 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _6470;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _8601 = _1283_fa_ct_a.x < 0.5f;\n    bool _8608;\n    if (!_8601)\n    {\n        _8608 = _3094_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _8608 = _8601;\n    }\n    if (_8608)\n    {\n        return 1.0f;\n    }\n    int param = (int(_3094_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _8621 = fa_light_texel(param);\n    float _8622 = _8621.y;\n    float len = _8622;\n    if (_8622 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _8632 = _1283_fa_stereo_px.x > 0.0f;\n    bool _8640;\n    if (_8632)\n    {\n        _8640 = gl_FragCoord.x >= _1283_fa_stereo_px.x;\n    }\n    else\n    {\n        _8640 = _8632;\n    }\n    float4 _8641;\n    if (_8640)\n    {\n        _8641 = _1283_fa_camera_pos_r;\n    }\n    else\n    {\n        _8641 = _1283_fa_camera_pos;\n    }\n    float _8652 = length(world - _8641.xyz);\n    float _8661 = 1.0f - smoothstep(0.5f * _1283_fa_ct_b.x, _1283_fa_ct_b.x, _8652);\n    if (_8661 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _8667 = len;\n    float _8670 = min(_8667, 0.89999997615814208984375f * dist);\n    len = _8670;\n    float _8675 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _8652);\n    float _8680 = _8675 + (0.5f * _8670);\n    float3 _8686 = world + (gn * _8675);\n    float _8688 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _8749;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8703 = (float(k) + _8688) * 0.083333335816860198974609375f;\n        float3 _8711 = _8686 + (l * (_8703 * len));\n        float4 _8717 = float4(_8711, 1.0f);\n        float _8722 = dot(_1283_fa_ct_vpw, _8717);\n        if (_8722 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _8740 = float2(dot(_1283_fa_ct_vpx, _8717), dot(_1283_fa_ct_vpy, _8717)) / _8722.xx;\n        float _8744 = _8740.x * 0.5f;\n        float _8745 = _8744 + 0.5f;\n        if (_1283_fa_ct_a.y > 0.5f)\n        {\n            _8749 = (_8740.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8749 = 0.5f - (_8740.y * 0.5f);\n        }\n        bool _8765 = _8745 < 0.0f;\n        bool _8772;\n        if (!_8765)\n        {\n            _8772 = _8745 >= 1.0f;\n        }\n        else\n        {\n            _8772 = _8765;\n        }\n        bool _8779;\n        if (!_8772)\n        {\n            _8779 = _8749 < 0.0f;\n        }\n        else\n        {\n            _8779 = _8772;\n        }\n        bool _8786;\n        if (!_8779)\n        {\n            _8786 = _8749 >= 1.0f;\n        }\n        else\n        {\n            _8786 = _8779;\n        }\n        if (_8786)\n        {\n            break;\n        }\n        float4 _8810 = fa_screen_tex.Load(int3(clamp(int2(float2(_8745, _8749) * _1283_fa_ct_a.zw), int2(0, 0), int2(_1283_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_8810.w < 0.5f)\n        {\n            continue;\n        }\n        float _8828 = (dot(_1283_fa_ct_fwd.xyz, _8711) + _1283_fa_ct_fwd.w) - _8810.x;\n        if ((_8828 > _8675) && (_8828 < _8680))\n        {\n            occ = max(occ, (1.0f - (_8703 * _8703)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_8745, 0.5f - _8744), min(_8749, 1.0f - _8749))));\n        }\n    }\n    return 1.0f - (occ * _8661);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _9526 = fa_baked_keep(param);\n    if (_9526 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _17136 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _17136;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _9552 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _17138 = _9552.color;\n    float _17139 = _9552.attenuation;\n    float _17140 = _9552.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _9556 = shadow_always || fa_light_is_area;\n    bool _9563;\n    if (!_9556)\n    {\n        _9563 = _3094_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _9563 = _9556;\n    }\n    bool _9572;\n    if (!_9563)\n    {\n        _9572 = dot(seen, _9552.direction) > 0.0f;\n    }\n    else\n    {\n        _9572 = _9563;\n    }\n    bool _9581;\n    if (!_9572)\n    {\n        _9581 = dot(coat, _9552.direction) > 0.0f;\n    }\n    else\n    {\n        _9581 = _9572;\n    }\n    bool _9588;\n    if (_9581)\n    {\n        _9588 = _9552.type == 0;\n    }\n    else\n    {\n        _9588 = _9581;\n    }\n    if (_9588 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _9552.direction;\n        float _9599 = fa_shadow_factor(param_5, param_6);\n        _17140 = _9599;\n        _17138 = (_17138 * _9599) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9616;\n        if (_9581)\n        {\n            _9616 = _9552.type != 0;\n        }\n        else\n        {\n            _9616 = _9581;\n        }\n        bool _9622;\n        if (_9616)\n        {\n            _9622 = _17139 > 0.0f;\n        }\n        else\n        {\n            _9622 = _9616;\n        }\n        if (_9622)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _9552.direction;\n            float _9641 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _17140 = _9641;\n            _17138 = (_17138 * _9641) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9660;\n    if (_9581)\n    {\n        _9660 = _1283_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _9660 = _9581;\n    }\n    bool _9666;\n    if (_9660)\n    {\n        _9666 = _17139 > 0.0f;\n    }\n    else\n    {\n        _9666 = _9660;\n    }\n    if (_9666)\n    {\n        float _9673;\n        if (_9552.type == 0)\n        {\n            _9673 = 1000000000.0f;\n        }\n        else\n        {\n            _9673 = _9552._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _9552.direction;\n        float param_18 = _9673;\n        float _9691 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _17140 *= _9691;\n        _17138 *= _9691;\n    }\n    float _9704 = _17139;\n    float _9705 = _9704 * _9526;\n    _17139 = _9705;\n    float3 _9709 = _17138;\n    float3 _9710 = _9709 * _9526;\n    _17138 = _9710;\n    LightSample _17155 = { _9552.direction, _9710, _9705, _17140, _9552._distance, _9552.type };\n    return _17155;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _9781 = v - (n * dot(v, n));\n    float3 t = _9781;\n    float _9785 = dot(_9781, _9781);\n    float l2 = _9785;\n    if (_9785 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _9795;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _9795 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _9795 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _9795;\n        l2 = dot(_9795, _9795);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _10182;\n    if ((j == 0) || (j == 7))\n    {\n        _10182 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _10192;\n        if ((j == 3) || (j == 4))\n        {\n            _10192 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _10192 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _10182 = _10192;\n    }\n    float _10213;\n    if ((j == 1) || (j == 2))\n    {\n        _10213 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _10222;\n        if ((j == 5) || (j == 6))\n        {\n            _10222 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _10222 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _10213 = _10222;\n    }\n    return (pc + (ex * _10182)) + (ey * _10213);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _9830 = dot(a, a);\n    float _9834 = dot(b, b);\n    if ((_9830 < 1.0000000195414813782625560981111e-24f) || (_9834 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9848 = a * rsqrt(_9830);\n    float3 _9853 = b * rsqrt(_9834);\n    float _9857 = dot(_9848, _9853);\n    float _9860 = abs(_9857);\n    float g = (((((((((((0.0416471660137176513671875f * _9860) - 0.1924748718738555908203125f) * _9860) + 0.4179156124591827392578125f) * _9860) - 0.616057217121124267578125f) * _9860) + 0.777722418308258056640625f) * _9860) - 0.999542415142059326171875f) * _9860) + 1.570791721343994140625f;\n    if (_9857 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_9857 * _9857), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_9848, _9853) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _9917 = a.z > 0.0f;\n    bool _9921 = b.z > 0.0f;\n    if (_9917 && _9921)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9917 != _9921)\n        {\n            float3 _9956 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9956.z = 0.0f;\n            if (_9917)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9956;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9956;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _9956;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9956;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _10005 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _10031 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _10057 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _10083 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _10005;\n    float3 param_1 = _10031;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _10031;\n    float3 param_7 = _10057;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _10057;\n    float3 param_13 = _10083;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _10083;\n    float3 param_19 = _10005;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _10251 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _10269;\n    for (int k = 0; k < (2 * _10251); k++)\n    {\n        bool _10266 = k >= _10251;\n        if (_10266)\n        {\n            _10269 = k - _10251;\n        }\n        else\n        {\n            _10269 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_10251 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _10315 = 2 * _10269;\n            int param_4 = _10315 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _10315 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _10315 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _10352 = _10266.xxxx;\n        float4 param_16 = float4(_10352.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _10352.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _10352.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _10352.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _10363 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_10266)\n        {\n            float2 _17493 = sum;\n            _17493.y = _17493.y + _10363;\n            sum = _17493;\n        }\n        else\n        {\n            float2 _17496 = sum;\n            _17496.x = _17496.x + _10363;\n            sum = _17496;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _10387 = fa_light_base(param);\n    int param_1 = _10387;\n    int param_2 = _10387 + 1;\n    int param_3 = _10387 + 2;\n    int param_4 = _10387 + 4;\n    float4 _10409 = fa_light_texel(param_4);\n    int param_5 = _10387 + 5;\n    float4 _10414 = fa_light_texel(param_5);\n    int param_6 = _10387 + 6;\n    float4 _10419 = fa_light_texel(param_6);\n    float _10420 = _10419.w;\n    float3 _10425 = fa_light_texel(param_1).xyz - world_pos;\n    bool _10427 = _10420 < 1.5f;\n    bool _10434;\n    if (_10427)\n    {\n        _10434 = dot(normalize(fa_light_texel(param_3).xyz), _10425) >= 0.0f;\n    }\n    else\n    {\n        _10434 = _10427;\n    }\n    if (_10434)\n    {\n        return 0.0f.xxx;\n    }\n    bool _10443 = (_10420 > 0.5f) && _10427;\n    float _10447 = _10443 ? 1.0539000034332275390625f : 1.0f;\n    float3 _10450 = _10409.xyz;\n    float _10452 = _10409.w;\n    float3 _10458 = _10414.xyz;\n    float _10460 = _10414.w;\n    float3 up = _10458 * (_10460 * _10447);\n    float _10466;\n    if (_10443)\n    {\n        _10466 = (3.1415927410125732421875f * _10452) * _10452;\n    }\n    else\n    {\n        _10466 = (4.0f * _10452) * _10460;\n    }\n    if (_10420 > 1.5f)\n    {\n        float3 _10492 = cross(_10450, -_10425);\n        float3 perp = _10492;\n        float _10496 = dot(_10492, _10492);\n        float3 _10499;\n        if (_10496 > 1.0000000133514319600180897396058e-10f)\n        {\n            _10499 = perp * rsqrt(_10496);\n        }\n        else\n        {\n            _10499 = _10458;\n        }\n        perp = _10499;\n        up = _10499 * _10460;\n    }\n    float _10520 = max(_10466, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _10530 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _10530;\n    float3 param_10 = n;\n    float3 param_11 = _10425;\n    float3 param_12 = _10530;\n    float3 param_13 = n;\n    float3 param_14 = _10450 * (_10452 * _10447);\n    float3 param_15 = _10530;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _10561 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _10561;\n    float2 param_21 = _10561 + float2(64.0f, 0.0f);\n    float4 _10571 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _10420;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _10583 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10583.x) + (((f0 * _10571.x) + ((f90.xxx - f0) * _10571.y)) * _10583.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_10425, _10425)) + _10520) / _10520) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _8212 = 1.0f / alpha;\n    return ((2.0f + _8212) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _8212)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _8247 = max(dot(L.nc, l), 0.0f);\n    float _8253 = max(dot(L.nc, h), 0.0f);\n    float _8262 = ((_8253 * _8253) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _8262) * _8262)) * (0.5f / max(lerp((2.0f * _8247) * L.coat_ndv, _8247 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _8247)) * _8247;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _10620;\n    if (L.sheen_on)\n    {\n        _10620 = L.sheen_scale;\n    }\n    else\n    {\n        _10620 = 1.0f;\n    }\n    float3 result = base * (L.keep * _10620);\n    float3 _10633 = normalize(l + v);\n    int param = li;\n    float3 _10644 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10653 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10633), 0.0f);\n        float param_3 = _10653;\n        float param_4 = ndv;\n        result += ((L.sheen * _10644) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _10653)) * _10653) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _10633;\n        float param_8 = max(dot(v, _10633), 0.0f);\n        result += (_10644 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _8115 = tdh / at;\n    float _8119 = bdh / ab;\n    float _8131 = ((_8115 * _8115) + (_8119 * _8119)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _8131) * _8131);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _8315 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _8319 = max(_8315 * 0.25f, 1.0f);\n    float _8341 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _8345 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _8341) * pow(sqrt(max(1.0f - (_8341 * _8341), 0.0f)), _8315)) * (_8315 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _8345) * pow(sqrt(max(1.0f - (_8345 * _8345), 0.0f)), _8319)) * (_8319 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _8392 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _8405 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8471 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _8471) * _8471);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_8405 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _8392);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _8405;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_8405 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _8392, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _8392));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(int2 p, int2 size, float d)\n{\n    int2 _5771 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5778 = fa_screen_tex.Load(int3(_5771, 0));\n    float _5784 = abs(d - _5778.x);\n    if ((_5778.w > 0.5f) && (_5784 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5784;\n        fa_rt_many_px = _5771;\n    }\n}\n\nfloat3 fa_rt_many(float3 world, float3 diffuse_color, float3 spec_color)\n{\n    float4 _5801 = float4(world, 1.0f);\n    float2 _5820 = float2(dot(_1283_fa_ct_vpx, _5801), dot(_1283_fa_ct_vpy, _5801)) / max(dot(_1283_fa_ct_vpw, _5801), 9.9999997473787516355514526367188e-05f).xx;\n    float _5829;\n    if (_1283_fa_ct_a.y > 0.5f)\n    {\n        _5829 = (_5820.y * 0.5f) + 0.5f;\n    }\n    else\n    {\n        _5829 = 0.5f - (_5820.y * 0.5f);\n    }\n    int2 _5847 = int2(_1283_fa_ct_a.zw);\n    int2 _5858 = clamp(int2(float2((_5820.x * 0.5f) + 0.5f, _5829) * _1283_fa_ct_a.zw), int2(0, 0), _5847 - int2(1, 1));\n    float _5867 = dot(_1283_fa_ct_fwd.xyz, world) + _1283_fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    int2 param = _5858;\n    int2 param_1 = _5847;\n    float param_2 = _5867;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625f + (0.0040000001899898052215576171875f * _5867)))\n    {\n        int2 param_3 = _5858 + int2(-1, 0);\n        int2 param_4 = _5847;\n        float param_5 = _5867;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        int2 param_6 = _5858 + int2(1, 0);\n        int2 param_7 = _5847;\n        float param_8 = _5867;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        int2 param_9 = _5858 + int2(0, -1);\n        int2 param_10 = _5847;\n        float param_11 = _5867;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        int2 param_12 = _5858 + int2(0, 1);\n        int2 param_13 = _5847;\n        float param_14 = _5867;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        int2 param_15 = _5858 + int2(-1, -1);\n        int2 param_16 = _5847;\n        float param_17 = _5867;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        int2 param_18 = _5858 + int2(1, -1);\n        int2 param_19 = _5847;\n        float param_20 = _5867;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        int2 param_21 = _5858 + int2(-1, 1);\n        int2 param_22 = _5847;\n        float param_23 = _5867;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        int2 param_24 = _5858 + int2(1, 1);\n        int2 param_25 = _5847;\n        float param_26 = _5867;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _5858 + int2(-2, 0);\n        int2 param_28 = _5847;\n        float param_29 = _5867;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        int2 param_30 = _5858 + int2(2, 0);\n        int2 param_31 = _5847;\n        float param_32 = _5867;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        int2 param_33 = _5858 + int2(0, -2);\n        int2 param_34 = _5847;\n        float param_35 = _5867;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        int2 param_36 = _5858 + int2(0, 2);\n        int2 param_37 = _5847;\n        float param_38 = _5867;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        int2 param_39 = _5858 + int2(-2, -2);\n        int2 param_40 = _5847;\n        float param_41 = _5867;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        int2 param_42 = _5858 + int2(2, -2);\n        int2 param_43 = _5847;\n        float param_44 = _5867;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        int2 param_45 = _5858 + int2(-2, 2);\n        int2 param_46 = _5847;\n        float param_47 = _5867;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        int2 param_48 = _5858 + int2(2, 2);\n        int2 param_49 = _5847;\n        float param_50 = _5867;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        int2 param_51 = _5858 + int2(-3, 0);\n        int2 param_52 = _5847;\n        float param_53 = _5867;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        int2 param_54 = _5858 + int2(3, 0);\n        int2 param_55 = _5847;\n        float param_56 = _5867;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        int2 param_57 = _5858 + int2(0, -3);\n        int2 param_58 = _5847;\n        float param_59 = _5867;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        int2 param_60 = _5858 + int2(0, 3);\n        int2 param_61 = _5847;\n        float param_62 = _5867;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int _6081 = _5847.x;\n    return (diffuse_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(2 * _6081, 0), 0)).xyz) + (spec_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(_6081, 0), 0)).yzw);\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _7380 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _7383 = _7380.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_7383 * _7383, exp2((-9.27999973297119140625f) * ndv)) * _7383) + _7380.y)) + _7380.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _6815 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6822 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6829 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6835 = dot(bx.xyz, d);\n    float _6839 = dot(by.xyz, d);\n    float _6843 = dot(bz.xyz, d);\n    float _6849;\n    if (_6835 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6849 = (1.0f - _6815) / _6835;\n    }\n    else\n    {\n        float _6863;\n        if (_6835 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6863 = ((-1.0f) - _6815) / _6835;\n        }\n        else\n        {\n            _6863 = 1000000015047466219876688855040.0f;\n        }\n        _6849 = _6863;\n    }\n    float tx = _6849;\n    float _6880;\n    if (_6839 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6880 = (1.0f - _6822) / _6839;\n    }\n    else\n    {\n        float _6893;\n        if (_6839 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6893 = ((-1.0f) - _6822) / _6839;\n        }\n        else\n        {\n            _6893 = 1000000015047466219876688855040.0f;\n        }\n        _6880 = _6893;\n    }\n    float ty = _6880;\n    float _6909;\n    if (_6843 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6909 = (1.0f - _6829) / _6843;\n    }\n    else\n    {\n        float _6922;\n        if (_6843 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6922 = ((-1.0f) - _6829) / _6843;\n        }\n        else\n        {\n            _6922 = 1000000015047466219876688855040.0f;\n        }\n        _6909 = _6922;\n    }\n    float _6934 = tx;\n    float _6937 = (_6934 > 0.0f) ? _6934 : 1000000015047466219876688855040.0f;\n    tx = _6937;\n    float _6938 = ty;\n    float _6941 = (_6938 > 0.0f) ? _6938 : 1000000015047466219876688855040.0f;\n    ty = _6941;\n    float _6951 = min(_6937, min(_6941, (_6909 > 0.0f) ? _6909 : 1000000015047466219876688855040.0f));\n    if (_6951 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6967 = (fa_world_pos + (d * _6951)) - posw.xyz;\n    float3 _6972;\n    if (dot(_6967, _6967) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6972 = normalize(_6967);\n    }\n    else\n    {\n        _6972 = d;\n    }\n    return _6972;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _6648;\n    if (lv == 0)\n    {\n        _6648 = 0.0f;\n    }\n    else\n    {\n        _6648 = res + 2.0f;\n    }\n    float _6658;\n    if (lv == 0)\n    {\n        _6658 = 0.0f;\n    }\n    else\n    {\n        _6658 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_6648, _6658)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _6704;\n    if (res > 64.5f)\n    {\n        _6704 = 5.0f;\n    }\n    else\n    {\n        _6704 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _6719 = clamp(rough, 0.0f, 1.0f) * (_6704 - 1.0f);\n    int _6726 = int(min(floor(_6719), _6704 - 2.0f));\n    float _6731 = _6719 - float(_6726);\n    float3 param = d;\n    float2 _6735 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6726;\n    float2 param_4 = _6735;\n    float3 _6745 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6731 < 0.00200000009499490261077880859375f)\n    {\n        return _6745;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6726 + 1;\n    float2 param_8 = _6735;\n    return lerp(_6745, fa_probe_level(param_5, param_6, param_7, param_8), _6731.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6998 = (1.0f - _1283_fa_rpa_tile.w) - _1283_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _7002 = _6998 > 0.0005000000237487256526947021484375f;\n    bool _7008;\n    if (_7002)\n    {\n        _7008 = _1283_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _7008 = _7002;\n    }\n    if (_7008)\n    {\n        float _7014 = rough * rough;\n        float _7043 = 0.60000002384185791015625f * _7014;\n        outc = lerp(lerp(_1283_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_1283_fa_env_horizon.xyz, _1283_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _7014)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _7043, 0.0500000007450580596923828125f + _7043, d.y).xxx), ((_1283_fa_env_sky.xyz + _1283_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_7014 * 0.60000002384185791015625f).xxx) * _6998;\n    }\n    float4 _7107;\n    float4 _7128;\n    float4 _7142;\n    float4 _7156;\n    float4 _7170;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _1283_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6998;\n        bool _7097;\n        if (_7002)\n        {\n            _7097 = _1283_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _7097 = _7002;\n        }\n        bool run = _7097;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _7107 = _1283_fa_rpa_tile;\n            }\n            else\n            {\n                _7107 = _1283_fa_rpb_tile;\n            }\n            origin = _7107.xy;\n            res = _7107.z;\n            wgt = _7107.w;\n            run = _7107.w > 0.0f;\n            if (t == 1)\n            {\n                _7128 = _1283_fa_rpa_pos;\n            }\n            else\n            {\n                _7128 = _1283_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _7142 = _1283_fa_rpa_bx;\n            }\n            else\n            {\n                _7142 = _1283_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _7156 = _1283_fa_rpa_by;\n            }\n            else\n            {\n                _7156 = _1283_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _7170 = _1283_fa_rpa_bz;\n            }\n            else\n            {\n                _7170 = _1283_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _7128;\n                float4 param_2 = _7142;\n                float4 param_3 = _7156;\n                float4 param_4 = _7170;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _7935 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7935, _7935) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_7935), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _7963;\n            if (L.aniso >= 0.0f)\n            {\n                _7963 = L.b;\n            }\n            else\n            {\n                _7963 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_7963, v), _7963), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7994 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7994.x) + (L.f90.xxx * _7994.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _8064 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _8064.x) + _8064.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(float3 n, float roughness)\n{\n    float _14597 = fa_pv_cover * smoothstep(0.20000000298023223876953125f, 0.699999988079071044921875f, roughness);\n    if (!(_14597 > 0.0f))\n    {\n        return 1.0f;\n    }\n    float3 param = n;\n    return lerp(1.0f, clamp((dot(fa_pv_light, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) / fa_pv_cover) / max(dot(fa_ambient_light(param), float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f), _14597);\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_1283_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_1283_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _8931 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _8935 = fa_xm_origin(param_1);\n    float2 _8941 = (uv * _8931) - 0.5f.xx;\n    float2 _8944 = frac(_8941);\n    float2 _8947 = floor(_8941);\n    float2 param_2 = _8931;\n    float2 param_3 = _8935;\n    float2 param_4 = _8947;\n    float2 param_5 = _8931;\n    float2 param_6 = _8935;\n    float2 param_7 = _8947 + float2(1.0f, 0.0f);\n    float2 param_8 = _8931;\n    float2 param_9 = _8935;\n    float2 param_10 = _8947 + float2(0.0f, 1.0f);\n    float2 param_11 = _8931;\n    float2 param_12 = _8935;\n    float2 param_13 = _8947 + 1.0f.xx;\n    float3 _8989 = _8944.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8989), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8989), _8944.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _9008 = max(_1283_fa_tr_b.w - 1.0f, 0.0f);\n    float _9012 = clamp(lod, 0.0f, _9008);\n    int _9016 = int(floor(_9012));\n    int param = _9016;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _9026 = float(_9016);\n    float _9027 = _9012 - _9026;\n    bool _9029 = _9027 > 0.001000000047497451305389404296875f;\n    bool _9036;\n    if (_9029)\n    {\n        _9036 = _9026 < _9008;\n    }\n    else\n    {\n        _9036 = _9029;\n    }\n    if (_9036)\n    {\n        int param_2 = _9016 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _9027.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _9062 = fa_env_brdf(param, param_1);\n    float3 _9086 = ((1.0f.xxx - clamp((f0 * _9062.x) + (f90.xxx * _9062.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _9086;\n    float _9092 = max(s.thickness, 0.0f);\n    bool _9097 = _9092 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _9097)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _9092);\n    }\n    bool _9122 = _1283_fa_tr_a.w > 1.5f;\n    bool _9128;\n    if (_9122)\n    {\n        _9128 = _1283_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _9128 = _9122;\n    }\n    bool _9135;\n    if (!_9128)\n    {\n        _9135 = _1283_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _9135 = _9128;\n    }\n    if (_9135)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _9150 = float4(fa_world_pos, 1.0f);\n    float _9155 = dot(_1283_fa_ct_vpw, _9150);\n    float2 uv0 = 0.5f.xx;\n    if (_9155 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _9173 = float2(dot(_1283_fa_ct_vpx, _9150), dot(_1283_fa_ct_vpy, _9150)) / _9155.xx;\n        float _9181;\n        if (_1283_fa_ct_a.y > 0.5f)\n        {\n            _9181 = (_9173.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _9181 = 0.5f - (_9173.y * 0.5f);\n        }\n        uv0 = float2((_9173.x * 0.5f) + 0.5f, _9181);\n    }\n    if (_1283_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _9202 = fa_xm_size(param_2);\n        float2 _9210 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _9202);\n        if (fa_screen_tex.Load(int3(int2(_9210), 0)).w > 0.5f)\n        {\n            int _9230 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _9252 = abs(dx) > _9230;\n                    bool _9260;\n                    if (!_9252)\n                    {\n                        _9260 = abs(dy) > _9230;\n                    }\n                    else\n                    {\n                        _9260 = _9252;\n                    }\n                    if (_9260)\n                    {\n                        continue;\n                    }\n                    float4 _9281 = fa_screen_tex.Load(int3(int2(clamp(_9210 + float2(float(dx), float(dy)), 0.0f.xx, _9202 - 1.0f.xx)), 0));\n                    if (_9281.w > 0.5f)\n                    {\n                        acc += _9281.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _9086 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_9097)\n    {\n        float4 _9329 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _9092), 1.0f);\n        float _9334 = dot(_1283_fa_ct_vpw, _9329);\n        uv = 0.5f.xx;\n        if (_9334 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _9351 = float2(dot(_1283_fa_ct_vpx, _9329), dot(_1283_fa_ct_vpy, _9329)) / _9334.xx;\n            float _9359;\n            if (_1283_fa_ct_a.y > 0.5f)\n            {\n                _9359 = (_9351.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _9359 = 0.5f - (_9351.y * 0.5f);\n            }\n            uv = float2((_9351.x * 0.5f) + 0.5f, _9359);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_1283_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_3094_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_3094_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _5376 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _5379;\n            if (_5376 == 0)\n            {\n                _5379 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _5387;\n                if (_5376 == 1)\n                {\n                    _5387 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _5395;\n                    if (_5376 == 2)\n                    {\n                        _5395 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _5403;\n                        if (_5376 == 3)\n                        {\n                            _5403 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _5413 = (_5376 == 4).xxx;\n                            _5403 = float3(_5413.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _5413.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _5413.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _5395 = _5403;\n                    }\n                    _5387 = _5395;\n                }\n                _5379 = _5387;\n            }\n            paint = lerp(_5379, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _5435 = int(_3094_fa_shadow_cfg.x + 0.5f);\n    float _5445 = dot(world - _3094_fa_shadow_eye.xyz, _3094_fa_shadow_fwd.xyz);\n    float3 tint_1 = 0.3499999940395355224609375f.xxx;\n    bool _5448 = _5435 > 0;\n    bool _5457;\n    if (_5448)\n    {\n        int param = _5435 - 1;\n        _5457 = _5445 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5457 = _5448;\n    }\n    if (_5457)\n    {\n        tint_1 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _5461 = _5435 > 1;\n        bool _5468;\n        if (_5461)\n        {\n            _5468 = _5445 > _3094_fa_shadow_split.x;\n        }\n        else\n        {\n            _5468 = _5461;\n        }\n        if (_5468)\n        {\n            tint_1 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _5472 = _5435 > 2;\n        bool _5479;\n        if (_5472)\n        {\n            _5479 = _5445 > _3094_fa_shadow_split.y;\n        }\n        else\n        {\n            _5479 = _5472;\n        }\n        if (_5479)\n        {\n            tint_1 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _5483 = _5435 > 3;\n        bool _5490;\n        if (_5483)\n        {\n            _5490 = _5445 > _3094_fa_shadow_split.z;\n        }\n        else\n        {\n            _5490 = _5483;\n        }\n        if (_5490)\n        {\n            tint_1 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint_1, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_1283_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _14649 = int(fa_pv_info.x + 0.5f);\n    float3 _14653;\n    if (_14649 == 0)\n    {\n        _14653 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _14660;\n        if (_14649 == 1)\n        {\n            _14660 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _14670 = (_14649 == 2).xxx;\n            _14660 = float3(_14670.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _14670.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _14670.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _14653 = _14660;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _14653 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat4 fa_fog_slice(float4 g0, float4 g1, int k, float2 s)\n{\n    int _806 = int(g0.w);\n    float2 _820 = clamp((s * g0.xy) - 0.5f.xx, 0.0f.xx, g0.xy - 1.0f.xx);\n    int2 _823 = int2(_820);\n    int2 _834 = min((_823 + int2(1, 1)), (int2(g0.xy) - int2(1, 1)));\n    float2 _839 = _820 - float2(_823);\n    int2 _865 = int2((k - ((k / _806) * _806)) * int(g0.x), ((k / _806) * int(g0.y)) + int(g1.w));\n    float4 _896 = _839.x.xxxx;\n    return lerp(lerp(fa_screen_tex.Load(int3(_865 + _823, 0)), fa_screen_tex.Load(int3(_865 + int2(_834.x, _823.y), 0)), _896), lerp(fa_screen_tex.Load(int3(_865 + int2(_823.x, _834.y), 0)), fa_screen_tex.Load(int3(_865 + _834, 0)), _896), _839.y.xxxx);\n}\n\nfloat4 fa_fog_read(float4 g0, float4 g1, float2 s, float r)\n{\n    float _942 = clamp(r, 0.0f, g1.y);\n    float _947;\n    if (_942 < g1.x)\n    {\n        _947 = _942 / g1.x;\n    }\n    else\n    {\n        _947 = 1.0f + (((g0.z - 1.0f) * log(_942 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05f));\n    }\n    float _972 = g0.z - 1.0f;\n    int _974 = int(clamp(floor(_947), 0.0f, _972));\n    float _978;\n    if (_974 == 0)\n    {\n        _978 = 0.0f;\n    }\n    else\n    {\n        _978 = g1.x * exp((g1.z * float(_974 - 1)) / _972);\n    }\n    float _1016 = clamp((_942 - _978) / max((g1.x * exp((g1.z * float(_974)) / _972)) - _978, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n    float4 lo = 0.0f.xxxx;\n    if (_974 > 0)\n    {\n        float4 param = g0;\n        float4 param_1 = g1;\n        int param_2 = _974 - 1;\n        float2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    float4 param_4 = g0;\n    float4 param_5 = g1;\n    int param_6 = _974;\n    float2 param_7 = s;\n    float4 _1042 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _1045 = _1042.w;\n    float _1049 = max(_1045 - lo.w, 0.0f);\n    float _1053;\n    if (_1049 > 9.9999997473787516355514526367188e-05f)\n    {\n        float _1057 = -_1049;\n        _1053 = (1.0f - exp(_1057 * _1016)) / (1.0f - exp(_1057));\n    }\n    else\n    {\n        _1053 = _1016;\n    }\n    return float4(lerp(lo.xyz, _1042.xyz, _1053.xxx), exp(-lerp(lo.w, _1045, _1016)));\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _11190 = int2(frag) & int2(3, 3);\n    int _11193 = _11190.x;\n    int _11196 = _11190.y;\n    int _11197 = _11196 & 1;\n    int _11210 = _11196 >> 1;\n    return (float((4 * ((2 * ((_11193 & 1) ^ _11197)) + _11197)) + ((2 * ((_11193 >> 1) ^ _11210)) + _11210)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _11233 = _1283_fa_retro.z > 0.5f;\n    if (_11233)\n    {\n        float3 param = c;\n        float3 _11238 = fa_linear_to_srgb(param);\n        c = _11238;\n    }\n    float _11243 = exp2(_1283_fa_retro.x) - 1.0f;\n    float _11248;\n    if (_1283_fa_retro.y > 0.5f)\n    {\n        float _11258;\n        if (gl_FragCoord.x >= _1283_fa_stereo_px.x)\n        {\n            _11258 = _1283_fa_stereo_px.x;\n        }\n        else\n        {\n            _11258 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_11258, 0.0f);\n        _11248 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _11248 = 0.5f;\n    }\n    c = floor((c * _11243) + _11248.xxx) / _11243.xxx;\n    if (_11233)\n    {\n        float3 param_2 = c;\n        float3 _11288 = fa_srgb_to_linear(param_2);\n        c = _11288;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_fog_behind = 0.0f.xxx;\n    fa_fog_behind_k = 0.0f;\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _16606 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _16606 = -_16606;\n    }\n    float2 param = fa_uv;\n    float2 _15556 = fa_retro_uv(param);\n    bool _15563 = _1283_fa_stereo_px.x > 0.0f;\n    bool _15571;\n    if (_15563)\n    {\n        _15571 = gl_FragCoord.x >= _1283_fa_stereo_px.x;\n    }\n    else\n    {\n        _15571 = _15563;\n    }\n    float4 _15572;\n    if (_15571)\n    {\n        _15572 = _1283_fa_camera_pos_r;\n    }\n    else\n    {\n        _15572 = _1283_fa_camera_pos;\n    }\n    float3 _15584 = normalize(_15572.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _16619 = { fa_world_pos, _16606, fa_world_tangent, _15556, fa_vertex_color, _15584, gl_FrontFacing };\n    SurfaceInput param_2 = _16619;\n    Surface _15592 = fa_standard_surface(param_2);\n    float3 _16637 = _15592.albedo;\n    float _16638 = _15592.alpha;\n    float3 _16639 = _15592.normal;\n    float _16640 = _15592.metallic;\n    float _16641 = _15592.roughness;\n    float _16642 = _15592.occlusion;\n    float3 _16643 = _15592.emission;\n    float _16644 = _15592.clearcoat;\n    float _16645 = _15592.clearcoat_roughness;\n    float3 _16646 = _15592.sheen_color;\n    float _16647 = _15592.sheen_roughness;\n    float _16648 = _15592.anisotropy;\n    float _16649 = _15592.anisotropy_rotation;\n    float _16650 = _15592.specular;\n    float _16651 = _15592.ior;\n    float3 _16652 = _15592.specular_color;\n    float _16653 = _15592.transmission;\n    float _16654 = _15592.thickness;\n    float3 _16655 = _15592.attenuation_color;\n    float _16656 = _15592.attenuation_distance;\n    float _16657 = _15592.hair;\n    float _16658 = _15592.hair_shift;\n    float _16659 = _15592.hair_secondary_shift;\n    float3 _16660 = _15592.hair_secondary_color;\n    float _16661 = _15592.hair_wrap;\n    float2 _16662 = _15592.hair_flow;\n    SurfaceInput _16627 = { fa_world_pos, _16606, fa_world_tangent, _15556, fa_vertex_color, _15584, gl_FrontFacing };\n    SurfaceInput param_3 = _16627;\n    Surface param_4 = _15592;\n    surface(param_3, param_4);\n    _16637 = param_4.albedo;\n    _16638 = param_4.alpha;\n    _16639 = param_4.normal;\n    _16640 = param_4.metallic;\n    _16641 = param_4.roughness;\n    _16642 = param_4.occlusion;\n    _16643 = param_4.emission;\n    _16644 = param_4.clearcoat;\n    _16645 = param_4.clearcoat_roughness;\n    _16646 = param_4.sheen_color;\n    _16647 = param_4.sheen_roughness;\n    _16648 = param_4.anisotropy;\n    _16649 = param_4.anisotropy_rotation;\n    _16650 = param_4.specular;\n    _16651 = param_4.ior;\n    _16652 = param_4.specular_color;\n    _16653 = param_4.transmission;\n    _16654 = param_4.thickness;\n    _16655 = param_4.attenuation_color;\n    _16656 = param_4.attenuation_distance;\n    _16657 = param_4.hair;\n    _16658 = param_4.hair_shift;\n    _16659 = param_4.hair_secondary_shift;\n    _16660 = param_4.hair_secondary_color;\n    _16661 = param_4.hair_wrap;\n    _16662 = param_4.hair_flow;\n    if (_1283_fa_retro_b.w > 0.0f)\n    {\n        float3 param_5 = fa_world_pos;\n        Surface _16768 = { _16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644, _16645, _16646, _16647, _16648, _16649, _16650, _16651, _16652, _16653, _16654, _16655, _16656, _16657, _16658, _16659, _16660, _16661, _16662 };\n        Surface param_6 = _16768;\n        fa_ground_blend(param_5, param_6);\n        _16637 = param_6.albedo;\n        _16638 = param_6.alpha;\n        _16639 = param_6.normal;\n        _16640 = param_6.metallic;\n        _16641 = param_6.roughness;\n        _16642 = param_6.occlusion;\n        _16643 = param_6.emission;\n        _16644 = param_6.clearcoat;\n        _16645 = param_6.clearcoat_roughness;\n        _16646 = param_6.sheen_color;\n        _16647 = param_6.sheen_roughness;\n        _16648 = param_6.anisotropy;\n        _16649 = param_6.anisotropy_rotation;\n        _16650 = param_6.specular;\n        _16651 = param_6.ior;\n        _16652 = param_6.specular_color;\n        _16653 = param_6.transmission;\n        _16654 = param_6.thickness;\n        _16655 = param_6.attenuation_color;\n        _16656 = param_6.attenuation_distance;\n        _16657 = param_6.hair;\n        _16658 = param_6.hair_shift;\n        _16659 = param_6.hair_secondary_shift;\n        _16660 = param_6.hair_secondary_color;\n        _16661 = param_6.hair_wrap;\n        _16662 = param_6.hair_flow;\n    }\n    float3 param_7 = fa_world_pos;\n    float3 param_8 = _16606;\n    float3 param_9 = _16637;\n    float3 param_10 = _16639;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _16637 = param_9;\n    _16639 = param_10;\n    if (_1283_fa_emissive.w < 0.5f)\n    {\n        Surface _16821 = { _16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644, _16645, _16646, _16647, _16648, _16649, _16650, _16651, _16652, _16653, _16654, _16655, _16656, _16657, _16658, _16659, _16660, _16661, _16662 };\n        Surface param_11 = _16821;\n        float3 param_12 = _16606;\n        fa_apply_weather(param_11, param_12);\n        _16637 = param_11.albedo;\n        _16638 = param_11.alpha;\n        _16639 = param_11.normal;\n        _16640 = param_11.metallic;\n        _16641 = param_11.roughness;\n        _16642 = param_11.occlusion;\n        _16643 = param_11.emission;\n        _16644 = param_11.clearcoat;\n        _16645 = param_11.clearcoat_roughness;\n        _16646 = param_11.sheen_color;\n        _16647 = param_11.sheen_roughness;\n        _16648 = param_11.anisotropy;\n        _16649 = param_11.anisotropy_rotation;\n        _16650 = param_11.specular;\n        _16651 = param_11.ior;\n        _16652 = param_11.specular_color;\n        _16653 = param_11.transmission;\n        _16654 = param_11.thickness;\n        _16655 = param_11.attenuation_color;\n        _16656 = param_11.attenuation_distance;\n        _16657 = param_11.hair;\n        _16658 = param_11.hair_shift;\n        _16659 = param_11.hair_secondary_shift;\n        _16660 = param_11.hair_secondary_color;\n        _16661 = param_11.hair_wrap;\n        _16662 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_1283_fa_emissive.w > 0.5f)\n    {\n        result = _16637;\n    }\n    else\n    {\n        float3 _15656 = normalize(_16639);\n        bool _15662 = _1283_fa_pv.y > 0.5f;\n        bool _15668;\n        if (_15662)\n        {\n            _15668 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _15668 = _15662;\n        }\n        if (_15668)\n        {\n            float3 param_13 = _15656;\n            float3 param_14 = _15584;\n            fa_pv_apply(param_13, param_14);\n        }\n        float _15679 = clamp(_16640, 0.0f, 1.0f);\n        float _15683 = clamp(_16641, 0.0500000007450580596923828125f, 1.0f);\n        float _15687 = _15683 * _15683;\n        float _15691 = _15687 * _15687;\n        float _15696 = max(dot(_15656, _15584), 9.9999997473787516355514526367188e-05f);\n        float _15702 = 1.0f - _15679;\n        float _15703 = clamp(_16653, 0.0f, 1.0f) * _15702;\n        float3 _15712 = (_16637 * _15702) * (1.0f - _15703);\n        float3 _15719 = lerp(0.039999999105930328369140625f.xxx, _16637, _15679.xxx);\n        float3 f0 = _15719;\n        SurfaceInput _16635 = { fa_world_pos, _16606, fa_world_tangent, _15556, fa_vertex_color, _15584, gl_FrontFacing };\n        SurfaceInput param_15 = _16635;\n        Surface _16874 = { _16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644, _16645, _16646, _16647, _16648, _16649, _16650, _16651, _16652, _16653, _16654, _16655, _16656, _16657, _16658, _16659, _16660, _16661, _16662 };\n        Surface param_16 = _16874;\n        float3 param_17 = _15656;\n        float3 param_18 = _15584;\n        float param_19 = _15679;\n        float param_20 = _15683;\n        float3 param_21 = _15719;\n        FaLayers _15735 = fa_layers_setup(param_15, param_16, param_17, param_18, param_19, param_20, param_21);\n        f0 = param_21;\n        float3 param_22 = _15656;\n        float3 lit = (fa_indirect_diffuse(param_22) * _15712) * _16642;\n        if (_15735.on)\n        {\n            lit *= _15735.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_1283_fa_gi_px.z > 1.5f)\n        {\n            count = fa_cl_ndir;\n        }\n        float3 _15833;\n        float _15904;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_23 = ln;\n            int _15776 = fa_cl_light(param_23);\n            int param_24 = _15776;\n            if (fa_baked_keep(param_24) <= 0.0f)\n            {\n                continue;\n            }\n            bool _15790 = (_1283_fa_gi_px.z > 0.5f) && (ln >= fa_cl_ndir);\n            bool _15797;\n            if (_15790)\n            {\n                int param_25 = _15776;\n                _15797 = !fa_light_looped(param_25);\n            }\n            else\n            {\n                _15797 = _15790;\n            }\n            if (_15797)\n            {\n                continue;\n            }\n            float3 sgn = _16606;\n            bool _15806 = _1283_fa_leaf_a.x > 0.0f;\n            bool _15813;\n            if (_15806)\n            {\n                int param_26 = _15776;\n                _15813 = fa_light_type(param_26) < 2.5f;\n            }\n            else\n            {\n                _15813 = _15806;\n            }\n            if (_15813)\n            {\n                int param_27 = _15776;\n                float3 param_28 = fa_world_pos;\n                float3 param_29 = _16606;\n                sgn = fa_leaf_shadow_normal(param_27, param_28, param_29);\n            }\n            bool _15832;\n            if (_15735.on)\n            {\n                _15832 = _15735.coat > 0.0f;\n            }\n            else\n            {\n                _15832 = _15735.on;\n            }\n            if (_15832)\n            {\n                _15833 = _15735.nc;\n            }\n            else\n            {\n                _15833 = _15656;\n            }\n            bool _15853;\n            if (!_15806)\n            {\n                _15853 = _15735.on && _15735.hair_on;\n            }\n            else\n            {\n                _15853 = _15806;\n            }\n            int param_30 = _15776;\n            float3 param_31 = fa_world_pos;\n            float3 param_32 = sgn;\n            float3 param_33 = _15656;\n            float3 param_34 = _15833;\n            bool param_35 = _15853;\n            LightSample _15868 = fa_light_shadowed(param_30, param_31, param_32, param_33, param_34, param_35);\n            float _15875 = dot(_15656, _15868.direction);\n            float _15876 = max(_15875, 0.0f);\n            float _15882 = _15868.attenuation * _15868.shadow;\n            float3 _15887 = normalize(_15868.direction + _15584);\n            float _15892 = max(dot(_15656, _15887), 0.0f);\n            float _15897 = max(dot(_15584, _15887), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_15735.on)\n                {\n                    _15904 = _15735.f90;\n                }\n                else\n                {\n                    _15904 = 1.0f;\n                }\n                int param_36 = _15776;\n                float3 param_37 = fa_world_pos;\n                float3 param_38 = _15656;\n                float3 param_39 = _15584;\n                float3 param_40 = _15712;\n                float3 param_41 = f0;\n                float param_42 = _15904;\n                float param_43 = _15683;\n                float param_44 = _15696;\n                float param_45 = _15882;\n                float3 area = fa_area_shade(param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                if (_15735.on)\n                {\n                    FaLayers param_46 = _15735;\n                    float3 param_47 = area;\n                    int param_48 = _15776;\n                    float3 param_49 = _15656;\n                    float3 param_50 = _15584;\n                    float3 param_51 = _15868.direction;\n                    float param_52 = _15696;\n                    float param_53 = _15882;\n                    area = fa_area_layers(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_15735.on)\n                {\n                    FaLayers param_54 = _15735;\n                    float3 param_55 = _15712;\n                    float3 param_56 = f0;\n                    float3 param_57 = _15656;\n                    float3 param_58 = _15584;\n                    float3 param_59 = _15868.direction;\n                    float3 param_60 = _15887;\n                    float param_61 = _15876;\n                    float param_62 = _15696;\n                    float param_63 = _15892;\n                    float param_64 = _15897;\n                    float param_65 = _15687;\n                    float param_66 = _15691;\n                    int param_67 = _15776;\n                    lit += (fa_layers_light(param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64, param_65, param_66) * ((fa_light_rgb(param_67) * fa_light_tint) * _15882));\n                }\n                else\n                {\n                    float _16008 = ((_15892 * _15892) * (_15691 - 1.0f)) + 1.0f;\n                    int param_68 = _15776;\n                    lit += (((_15712 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _15897, 5.0f))) * (((_15691 / ((3.1415927410125732421875f * _16008) * _16008)) * (0.5f / max(lerp((2.0f * _15876) * _15696, _15876 + _15696, _15687), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _15876))) * (fa_light_rgb(param_68) * fa_light_tint)) * (_15876 * _15882));\n                }\n            }\n            if (_15806 && (!fa_light_is_area))\n            {\n                float _16076 = clamp(-_15875, 0.0f, 1.0f);\n                if (_16076 > 0.0f)\n                {\n                    int param_69 = _15776;\n                    lit += (((_15712 * _1283_fa_leaf_b.xyz) * (fa_light_rgb(param_69) * fa_light_tint)) * (((_15882 * _16076) * pow(clamp(dot(_15584, -_15868.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _1283_fa_leaf_a.y)) * _1283_fa_leaf_a.x));\n                }\n            }\n        }\n        if (_1283_fa_gi_px.z > 0.5f)\n        {\n            float3 param_70 = fa_world_pos;\n            float3 param_71 = _15712;\n            float3 param_72 = max(f0, 0.039999999105930328369140625f.xxx);\n            float3 _16127 = fa_rt_many(param_70, param_71, param_72);\n            lit += _16127;\n        }\n        FaLayers param_73 = _15735;\n        float3 param_74 = _15656;\n        float3 param_75 = _15584;\n        float3 param_76 = f0;\n        float param_77 = _15683;\n        float param_78 = _16642;\n        float3 param_79 = _15656;\n        float param_80 = _15683;\n        lit += (fa_layers_ibl(param_73, param_74, param_75, param_76, param_77, param_78) * fa_pv_reflect(param_79, param_80));\n        if (_15703 > 0.0f)\n        {\n            float _16159;\n            if (_15735.on)\n            {\n                _16159 = _15735.f90;\n            }\n            else\n            {\n                _16159 = 1.0f;\n            }\n            float _16167;\n            if (_15735.on)\n            {\n                _16167 = _15735.base_scale;\n            }\n            else\n            {\n                _16167 = 1.0f;\n            }\n            Surface _16901 = { _16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644, _16645, _16646, _16647, _16648, _16649, _16650, _16651, _16652, _16653, _16654, _16655, _16656, _16657, _16658, _16659, _16660, _16661, _16662 };\n            Surface param_81 = _16901;\n            float3 param_82 = _15656;\n            float3 param_83 = _15584;\n            float param_84 = _15683;\n            float3 param_85 = f0;\n            float param_86 = _16159;\n            float param_87 = _16167;\n            float param_88 = _15703;\n            float param_89 = fa_tr_blend;\n            float3 _16191 = fa_transmitted(param_81, param_82, param_83, param_84, param_85, param_86, param_87, param_88, param_89);\n            fa_tr_blend = param_89;\n            lit += _16191;\n            fa_fog_behind += _16191;\n            fa_fog_behind_k = _15703 * dot(clamp(_16637, 0.0f.xxx, 1.0f.xxx), 0.3333333432674407958984375f.xxx);\n        }\n        result = lit;\n    }\n    float3 _16208 = result;\n    float3 _16209 = _16208 + _16643;\n    result = _16209;\n    float3 param_90 = _16209;\n    float3 param_91 = fa_world_pos;\n    float3 _16215 = fa_shadow_debug(param_90, param_91);\n    result = _16215;\n    float3 param_92 = _16215;\n    result = fa_pv_debug(param_92);\n    bool _16221 = _1283_fa_fog.w > 0.0f;\n    bool _16228;\n    if (!_16221)\n    {\n        _16228 = _1283_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _16228 = _16221;\n    }\n    if (_16228)\n    {\n        bool _16244;\n        if (_15563)\n        {\n            _16244 = gl_FragCoord.x >= _1283_fa_stereo_px.x;\n        }\n        else\n        {\n            _16244 = _15563;\n        }\n        float4 _16245;\n        if (_16244)\n        {\n            _16245 = _1283_fa_camera_pos_r;\n        }\n        else\n        {\n            _16245 = _1283_fa_camera_pos;\n        }\n        float3 _16255 = fa_world_pos - _16245.xyz;\n        float _16261 = dot(_16255, _1283_fa_fog_c.xyz);\n        bool _16265 = _1283_fa_fog_c.w > 0.5f;\n        float _16266;\n        if (_16265)\n        {\n            _16266 = _16261;\n        }\n        else\n        {\n            _16266 = length(_16255);\n        }\n        float _16278 = _16266 - _1283_fa_fog_b.x;\n        if (_16278 > 0.0f)\n        {\n            float _16287 = _1283_fa_fog.w * _16278;\n            float tau = _16287 * _16287;\n            if (_1283_fa_fog_b.y > 0.0f)\n            {\n                float _16303;\n                if (_16265)\n                {\n                    _16303 = fa_world_pos.y - (_1283_fa_fog_c.y * _16261);\n                }\n                else\n                {\n                    bool _16323;\n                    if (_15563)\n                    {\n                        _16323 = gl_FragCoord.x >= _1283_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _16323 = _15563;\n                    }\n                    float4 _16324;\n                    if (_16323)\n                    {\n                        _16324 = _1283_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _16324 = _1283_fa_camera_pos;\n                    }\n                    _16303 = _16324.y;\n                }\n                float _16343 = lerp(_16303, fa_world_pos.y, clamp(_1283_fa_fog_b.x / _16266, 0.0f, 1.0f));\n                float _16347 = fa_world_pos.y - _16343;\n                float _16352 = _16343 - _1283_fa_fog_b.z;\n                float _16357 = fa_world_pos.y - _1283_fa_fog_b.z;\n                bool _16360 = _16352 <= 0.0f;\n                bool _16361 = !_16360;\n                bool _16367;\n                if (_16361)\n                {\n                    _16367 = _1283_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _16367 = _16360;\n                }\n                float _16368;\n                if (_16367)\n                {\n                    _16368 = _1283_fa_fog_b.y;\n                }\n                else\n                {\n                    _16368 = _1283_fa_fog_b.y * exp(-min(_1283_fa_fog_b.w * _16352, 80.0f));\n                }\n                bool _16395;\n                if (_16361)\n                {\n                    _16395 = _1283_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _16395 = _16360;\n                }\n                float _16396;\n                if (_16395)\n                {\n                    _16396 = _1283_fa_fog_b.y * _16352;\n                }\n                else\n                {\n                    _16396 = (_1283_fa_fog_b.y * (1.0f - exp(-min(_1283_fa_fog_b.w * _16352, 80.0f)))) / _1283_fa_fog_b.w;\n                }\n                bool _16421 = _16357 <= 0.0f;\n                bool _16428;\n                if (!_16421)\n                {\n                    _16428 = _1283_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _16428 = _16421;\n                }\n                float _16429;\n                if (_16428)\n                {\n                    _16429 = _1283_fa_fog_b.y * _16357;\n                }\n                else\n                {\n                    _16429 = (_1283_fa_fog_b.y * (1.0f - exp(-min(_1283_fa_fog_b.w * _16357, 80.0f)))) / _1283_fa_fog_b.w;\n                }\n                float _16456;\n                if (abs(_16347) < 0.001000000047497451305389404296875f)\n                {\n                    _16456 = _16368;\n                }\n                else\n                {\n                    _16456 = (_16429 - _16396) / _16347;\n                }\n                tau += (_16278 * max(_16456, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_1283_fa_retro.w > 0.5f)\n            {\n                f = clamp((_16266 - _1283_fa_retro_b.x) / max(_1283_fa_retro_b.y - _1283_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _1283_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _16509 = 1.0f - fa_tr_blend;\n        result /= _16509.xxx;\n        _16638 *= _16509;\n    }\n    if (_1283_fa_fg0.x > 0.0f)\n    {\n        bool _16550;\n        if (_15563)\n        {\n            _16550 = gl_FragCoord.x >= _1283_fa_stereo_px.x;\n        }\n        else\n        {\n            _16550 = _15563;\n        }\n        float4 _16551;\n        if (_16550)\n        {\n            _16551 = _1283_fa_camera_pos_r;\n        }\n        else\n        {\n            _16551 = _1283_fa_camera_pos;\n        }\n        float4 param_93 = _1283_fa_fg0;\n        float4 param_94 = _1283_fa_fg1;\n        float2 param_95 = (gl_FragCoord.xy - _1283_fa_fg_rect.xy) * _1283_fa_fg_rect.zw;\n        float param_96 = length(fa_world_pos - _16551.xyz);\n        float4 _16571 = fa_fog_read(param_93, param_94, param_95, param_96);\n        result = (((result - fa_fog_behind) * _16571.w) + (_16571.xyz * clamp(1.0f - fa_fog_behind_k, 0.0f, 1.0f))) + fa_fog_behind;\n    }\n    if (_1283_fa_retro.x > 0.0f)\n    {\n        float3 param_97 = result;\n        float3 _16594 = fa_retro_depth(param_97);\n        result = _16594;\n    }\n    fa_frag_color = float4(result, _16638);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1283",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_3094",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10721",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _108_fa_view_proj : packoffset(c0);\n    row_major float4x4 _108_fa_light_vp : packoffset(c4);\n    float4 _108_fa_uv_scale : packoffset(c8);\n    float4 _108_fa_time : packoffset(c9);\n    float4 _108_fa_lm_so : packoffset(c10);\n    float4 _108_fa_retro : packoffset(c11);\n    float4 _108_fa_weather : packoffset(c12);\n    float4 _108_fa_weather2 : packoffset(c13);\n    float4 _108_fa_wind_a : packoffset(c14);\n    float4 _108_fa_wind_b : packoffset(c15);\n    row_major float4x4 _108_fa_view_proj_r : packoffset(c16);\n    float4 _108_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _411_fa_skin_info : packoffset(c0);\n    float4 _411_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_inst_d0 : TEXCOORD9;\n    float4 fa_inst_d1 : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float3 fa_lm : TEXCOORD7;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\nstatic float raise;\nstatic float4 tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _215 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_215 >> 16) & 255), float((_215 >> 8) & 255), float(_215 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _397;\n    if (h <= (-3))\n    {\n        _397 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _397 = h;\n    }\n    return _397;\n}\n\nint fa_morph_header()\n{\n    int param = int(_411_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _420 = fa_morph_header();\n    if (_420 < 0)\n    {\n        return;\n    }\n    int param = _420;\n    float4 _429 = fa_pal_texel(param);\n    int _435 = min(int(_429.x), 64);\n    int _439 = int(_429.y);\n    int _444 = max(int(_429.z), 1);\n    int _448 = int(_429.w);\n    int _451 = _448 & 1;\n    int _452 = 1 + _451;\n    int _456 = _452 + ((_448 >> 1) & 1);\n    if (gl_VertexIndex >= _439)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _495;\n    for (int i = 0; i < _435; i++)\n    {\n        int param_1 = (_420 + 1) + (i >> 1);\n        float4 _490 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _495 = _490.xy;\n        }\n        else\n        {\n            _495 = _490.zw;\n        }\n        int _513 = ((int(_495.x) * _439) + gl_VertexIndex) * _456;\n        int param_2 = _513;\n        int param_3 = _444;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _495.y);\n        if (shading)\n        {\n            if (_451 != 0)\n            {\n                int param_4 = _513 + 1;\n                int param_5 = _444;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _495.y);\n            }\n            if ((_448 & 2) != 0)\n            {\n                int param_6 = _513 + _452;\n                int param_7 = _444;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _495.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _572 = tangent;\n    float3 _574 = _572.xyz + dt;\n    tangent.x = _574.x;\n    tangent.y = _574.y;\n    tangent.z = _574.z;\n    bool _588;\n    if (shading)\n    {\n        _588 = int(_411_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _588 = shading;\n    }\n    if (_588)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_448 & 2) != 0)\n        {\n            float4 _604 = tangent;\n            float4 _606 = tangent;\n            float4 _611 = tangent;\n            float3 _613 = _611.xyz * rsqrt(max(dot(_604.xyz, _606.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _613.x;\n            tangent.y = _613.y;\n            tangent.z = _613.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _275 = cross(model[1].xyz, model[2].xyz);\n    float _279 = (dot(model[0].xyz, _275) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _846 = { mul(float4(position, 1.0f), model).xyz, (((_275 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _279, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _279), texcoord0 * _108_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _846;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _116 = _108_fa_stereo.x > 0.5f;\n    bool _126;\n    if (_116)\n    {\n        _126 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _126 = _116;\n    }\n    float4x4 _128;\n    if (_126)\n    {\n        _128 = _108_fa_view_proj_r;\n    }\n    else\n    {\n        _128 = _108_fa_view_proj;\n    }\n    return _128;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _145 = _108_fa_retro.x > 0.0f;\n    bool _152;\n    if (_145)\n    {\n        _152 = p.w > 0.0f;\n    }\n    else\n    {\n        _152 = _145;\n    }\n    if (_152)\n    {\n        float2 _165 = float2(_108_fa_retro.x * _108_fa_retro.y, _108_fa_retro.x) * 0.5f;\n        float4 _166 = p;\n        float _169 = p.w;\n        float _180 = p.w;\n        float2 _181 = (floor(((_166.xy / _169.xx) * _165) + 0.5f.xx) / _165) * _180;\n        p.x = _181.x;\n        p.y = _181.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _193;\n    if (_108_fa_retro.z > 0.5f)\n    {\n        _193 = uv * p.w;\n    }\n    else\n    {\n        _193 = uv;\n    }\n    return _193;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _645 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _850 = _645.uv;\n    VertexData param_6 = _645;\n    vertex(param_6);\n    _850 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _674 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _674;\n    float4 param_7 = _674;\n    float4 _677 = fa_retro_snap(param_7);\n    clip = _677;\n    float2 param_8 = _850;\n    float4 param_9 = _677;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_108_fa_stereo.x > 0.5f)\n    {\n        float _696 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _880 = clip;\n        inside = _880.w + (_696 * _880.x);\n        _880.x = (0.5f * _880.x) + ((0.5f * _696) * _880.w);\n        clip = _880;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_inst_v0 = fa_inst_v0;\n    stage_output.fa_inst_v1 = fa_inst_v1;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_104",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1283",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_3094",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10721",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1283",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_3094",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10721",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _124_fa_view_proj : packoffset(c0);\n    row_major float4x4 _124_fa_light_vp : packoffset(c4);\n    float4 _124_fa_uv_scale : packoffset(c8);\n    float4 _124_fa_time : packoffset(c9);\n    float4 _124_fa_lm_so : packoffset(c10);\n    float4 _124_fa_retro : packoffset(c11);\n    float4 _124_fa_weather : packoffset(c12);\n    float4 _124_fa_weather2 : packoffset(c13);\n    float4 _124_fa_wind_a : packoffset(c14);\n    float4 _124_fa_wind_b : packoffset(c15);\n    row_major float4x4 _124_fa_view_proj_r : packoffset(c16);\n    float4 _124_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _427_fa_skin_info : packoffset(c0);\n    float4 _427_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_inst_d0 : TEXCOORD11;\n    float4 fa_inst_d1 : TEXCOORD12;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float3 fa_lm : TEXCOORD7;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\nstatic float raise;\nstatic float4 tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _230 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_230 >> 16) & 255), float((_230 >> 8) & 255), float(_230 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _659;\n    if (h <= (-3))\n    {\n        _659 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _659 = h;\n    }\n    return _659;\n}\n\nint fa_morph_header()\n{\n    int param = int(_427_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _679 = fa_morph_header();\n    if (_679 < 0)\n    {\n        return;\n    }\n    int param = _679;\n    float4 _688 = fa_pal_texel(param);\n    int _694 = min(int(_688.x), 64);\n    int _698 = int(_688.y);\n    int _703 = max(int(_688.z), 1);\n    int _707 = int(_688.w);\n    int _710 = _707 & 1;\n    int _711 = 1 + _710;\n    int _715 = _711 + ((_707 >> 1) & 1);\n    if (gl_VertexIndex >= _698)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _754;\n    for (int i = 0; i < _694; i++)\n    {\n        int param_1 = (_679 + 1) + (i >> 1);\n        float4 _749 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _754 = _749.xy;\n        }\n        else\n        {\n            _754 = _749.zw;\n        }\n        int _772 = ((int(_754.x) * _698) + gl_VertexIndex) * _715;\n        int param_2 = _772;\n        int param_3 = _703;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _754.y);\n        if (shading)\n        {\n            if (_710 != 0)\n            {\n                int param_4 = _772 + 1;\n                int param_5 = _703;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _754.y);\n            }\n            if ((_707 & 2) != 0)\n            {\n                int param_6 = _772 + _711;\n                int param_7 = _703;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _754.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _831 = tangent;\n    float3 _833 = _831.xyz + dt;\n    tangent.x = _833.x;\n    tangent.y = _833.y;\n    tangent.z = _833.z;\n    bool _847;\n    if (shading)\n    {\n        _847 = int(_427_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _847 = shading;\n    }\n    if (_847)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_707 & 2) != 0)\n        {\n            float4 _863 = tangent;\n            float4 _865 = tangent;\n            float4 _870 = tangent;\n            float3 _872 = _870.xyz * rsqrt(max(dot(_863.xyz, _865.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _872.x;\n            tangent.y = _872.y;\n            tangent.z = _872.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _393 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _393) & 65535u);\n    return float((weights[i >> 1] >> _393) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_427_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _440 = int(_427_fa_skin_layout.x);\n    if (_440 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _457 = asfloat(weights[i]);\n            int _470 = base + ((int(joints[i]) + ((_457 < 0.0f) ? 256 : 0)) * 3);\n            float _473 = abs(_457);\n            int param = _470;\n            r0 += (fa_pal_texel(param) * _473);\n            int param_1 = _470 + 1;\n            r1 += (fa_pal_texel(param_1) * _473);\n            int param_2 = _470 + 2;\n            r2 += (fa_pal_texel(param_2) * _473);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _440)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _524 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_524 == 0.0f)\n            {\n                break;\n            }\n            int _535 = base + (param_6 * 3);\n            total += _524;\n            int param_7 = _535;\n            r0 += (fa_pal_texel(param_7) * _524);\n            int param_8 = _535 + 1;\n            r1 += (fa_pal_texel(param_8) * _524);\n            int param_9 = _535 + 2;\n            r2 += (fa_pal_texel(param_9) * _524);\n        }\n        if ((_440 < 8) && (total > 0.0f))\n        {\n            float4 _573 = total.xxxx;\n            r0 /= _573;\n            r1 /= _573;\n            r2 /= _573;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _290 = cross(model[1].xyz, model[2].xyz);\n    float _294 = (dot(model[0].xyz, _290) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1117 = { mul(float4(position, 1.0f), model).xyz, (((_290 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _294, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _294), texcoord0 * _124_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1117;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _131 = _124_fa_stereo.x > 0.5f;\n    bool _141;\n    if (_131)\n    {\n        _141 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _141 = _131;\n    }\n    float4x4 _143;\n    if (_141)\n    {\n        _143 = _124_fa_view_proj_r;\n    }\n    else\n    {\n        _143 = _124_fa_view_proj;\n    }\n    return _143;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _160 = _124_fa_retro.x > 0.0f;\n    bool _167;\n    if (_160)\n    {\n        _167 = p.w > 0.0f;\n    }\n    else\n    {\n        _167 = _160;\n    }\n    if (_167)\n    {\n        float2 _180 = float2(_124_fa_retro.x * _124_fa_retro.y, _124_fa_retro.x) * 0.5f;\n        float4 _181 = p;\n        float _184 = p.w;\n        float _195 = p.w;\n        float2 _196 = (floor(((_181.xy / _184.xx) * _180) + 0.5f.xx) / _180) * _195;\n        p.x = _196.x;\n        p.y = _196.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _208;\n    if (_124_fa_retro.z > 0.5f)\n    {\n        _208 = uv * p.w;\n    }\n    else\n    {\n        _208 = uv;\n    }\n    return _208;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _904 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _1121 = _904.uv;\n    VertexData param_6 = _904;\n    vertex(param_6);\n    _1121 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _933 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _933;\n    float4 param_7 = _933;\n    float4 _936 = fa_retro_snap(param_7);\n    clip = _936;\n    float2 param_8 = _1121;\n    float4 param_9 = _936;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_124_fa_stereo.x > 0.5f)\n    {\n        float _955 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _1163 = clip;\n        inside = _1163.w + (_955 * _1163.x);\n        _1163.x = (0.5f * _1163.x) + ((0.5f * _955) * _1163.w);\n        clip = _1163;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _1004 = int(fa_inst_m0.w);\n    fa_anim_header = _1004;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = _1004;\n    float4x4 _1084 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1084, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_inst_v0 = fa_inst_v0;\n    stage_output.fa_inst_v1 = fa_inst_v1;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_120",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_398",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1283",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_3094",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10721",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _194_boost : packoffset(c0);\n    float _194_fa_pad0 : packoffset(c0.y);\n    float _194_fa_pad1 : packoffset(c0.z);\n    float _194_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _693_fa_camera_pos : packoffset(c0);\n    float4 _693_fa_ambient : packoffset(c1);\n    float4 _693_fa_base_color : packoffset(c2);\n    float4 _693_fa_emissive : packoffset(c3);\n    float4 _693_fa_model_emissive : packoffset(c4);\n    float4 _693_fa_pbr : packoffset(c5);\n    float4 _693_fa_maps : packoffset(c6);\n    float4 _693_fa_fog : packoffset(c7);\n    float4 _693_fa_fog_b : packoffset(c8);\n    float4 _693_fa_fog_c : packoffset(c9);\n    float4 _693_fa_counts : packoffset(c10);\n    float4 _693_fa_env_sky : packoffset(c11);\n    float4 _693_fa_env_horizon : packoffset(c12);\n    float4 _693_fa_time : packoffset(c13);\n    float4 _693_fa_cl_vpx : packoffset(c14);\n    float4 _693_fa_cl_vpy : packoffset(c15);\n    float4 _693_fa_cl_vpw : packoffset(c16);\n    float4 _693_fa_cl_fwd : packoffset(c17);\n    float4 _693_fa_cl_grid : packoffset(c18);\n    float4 _693_fa_cl_info : packoffset(c19);\n    float4 _693_fa_layers_a : packoffset(c20);\n    float4 _693_fa_layers_b : packoffset(c21);\n    float4 _693_fa_layers_c : packoffset(c22);\n    float4 _693_fa_layers_d : packoffset(c23);\n    float4 _693_fa_ct_a : packoffset(c24);\n    float4 _693_fa_ct_b : packoffset(c25);\n    float4 _693_fa_ct_vpx : packoffset(c26);\n    float4 _693_fa_ct_vpy : packoffset(c27);\n    float4 _693_fa_ct_vpw : packoffset(c28);\n    float4 _693_fa_ct_fwd : packoffset(c29);\n    float4 _693_fa_tr_a : packoffset(c30);\n    float4 _693_fa_tr_b : packoffset(c31);\n    float4 _693_fa_probe_sh[9] : packoffset(c32);\n    float4 _693_fa_atlas : packoffset(c41);\n    float4 _693_fa_rpa_tile : packoffset(c42);\n    float4 _693_fa_rpa_pos : packoffset(c43);\n    float4 _693_fa_rpa_bx : packoffset(c44);\n    float4 _693_fa_rpa_by : packoffset(c45);\n    float4 _693_fa_rpa_bz : packoffset(c46);\n    float4 _693_fa_rpb_tile : packoffset(c47);\n    float4 _693_fa_rpb_pos : packoffset(c48);\n    float4 _693_fa_rpb_bx : packoffset(c49);\n    float4 _693_fa_rpb_by : packoffset(c50);\n    float4 _693_fa_rpb_bz : packoffset(c51);\n    float4 _693_fa_gi : packoffset(c52);\n    float4 _693_fa_gi_px : packoffset(c53);\n    float4 _693_fa_pv : packoffset(c54);\n    float4 _693_fa_retro : packoffset(c55);\n    float4 _693_fa_retro_b : packoffset(c56);\n    float4 _693_fa_layers_e : packoffset(c57);\n    float4 _693_fa_layers_f : packoffset(c58);\n    float4 _693_fa_leaf_a : packoffset(c59);\n    float4 _693_fa_leaf_b : packoffset(c60);\n    float4 _693_fa_weather : packoffset(c61);\n    float4 _693_fa_weather2 : packoffset(c62);\n    float4 _693_fa_vt[5] : packoffset(c63);\n    float4 _693_fa_weather3 : packoffset(c68);\n    float4 _693_fa_weather4 : packoffset(c69);\n    float4 _693_fa_camera_pos_r : packoffset(c70);\n    float4 _693_fa_stereo_px : packoffset(c71);\n    float4 _693_fa_fg0 : packoffset(c72);\n    float4 _693_fa_fg1 : packoffset(c73);\n    float4 _693_fa_fg_rect : packoffset(c74);\n};\n\nTexture2D<float4> fa_light_tex : register(t5);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float fa_pre_depth : TEXCOORD7;\n    float3 fa_pre_r0 : TEXCOORD8;\n    float3 fa_pre_r1 : TEXCOORD9;\n    float3 fa_pre_r2 : TEXCOORD10;\n    float3 fa_vel_cur : TEXCOORD11;\n    float3 fa_vel_prev : TEXCOORD12;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_fog_behind;\nstatic float fa_fog_behind_k;\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\nstatic float raise;\nstatic float4 tint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _698;\n    if (_693_fa_retro_b.z > 0.5f)\n    {\n        _698 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _698 = uv;\n    }\n    return _698;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _230;\n    if (info.x < 0.0f)\n    {\n        _230 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _230 = info.x;\n    }\n    int _242 = int(_230);\n    int param = _242 + (level >> 1);\n    float4 _249 = fa_vt_texel(param);\n    float2 _254;\n    if ((level & 1) == 0)\n    {\n        _254 = _249.xy;\n    }\n    else\n    {\n        _254 = _249.zw;\n    }\n    float2 _273 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _276 = frac(uv);\n    float2 _291 = min(floor((_276 * _273) * 0.0078125f.xx), ceil(_273 * 0.0078125f.xx) - 1.0f.xx);\n    int _307 = (int(_254.x) + (int(_291.y) * int(_254.y))) + int(_291.x);\n    int param_1 = (_242 + 8) + (_307 >> 2);\n    float4 _316 = fa_vt_texel(param_1);\n    int _320 = _307 & 3;\n    float _324;\n    if (_320 == 0)\n    {\n        _324 = _316.x;\n    }\n    else\n    {\n        float _332;\n        if (_320 == 1)\n        {\n            _332 = _316.y;\n        }\n        else\n        {\n            float _340;\n            if (_320 == 2)\n            {\n                _340 = _316.z;\n            }\n            else\n            {\n                _340 = _316.w;\n            }\n            _332 = _340;\n        }\n        _324 = _332;\n    }\n    float _354 = max(_324 - 1.0f, 0.0f);\n    float _359 = floor(_354 * 0.000244140625f);\n    float _364 = _354 - (_359 * 4096.0f);\n    float _369 = floor(_364 * 0.015625f);\n    float2 _385 = max(floor(info.yz * exp2(-_359)), 1.0f.xx);\n    return float4((((float2(_364 - (_369 * 64.0f), _369) * 136.0f) + 4.0f.xx) + clamp((_276 * _385) - (min(floor(_291 * exp2(float(level) - _359)), ceil(_385 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _385 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _442 = dx * info.yz;\n    float2 _447 = dy * info.yz;\n    float _451 = dot(_442, _442);\n    float _455 = dot(_447, _447);\n    float _477 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _488 = clamp((0.5f * log2(max(max(min(_451, _455), max(_451, _455) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _477);\n    float _491 = floor(_488);\n    weight = _488 - _491;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_491);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_491 + 1.0f, _477));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _518 = dx * tap.zw;\n    float2 _523 = dy * tap.zw;\n    float _531 = max(length(_518), length(_523)) * side;\n    float _535;\n    if (_531 > 4.0f)\n    {\n        _535 = 4.0f / _531;\n    }\n    else\n    {\n        _535 = 1.0f;\n    }\n    return float4(_518 * _535, _523 * _535);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _577 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _583 = min(_577, 128.0f.xx - _577);\n    float3 _598 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _608 = (min(_583.x, _583.y) < 2.0f).xxx;\n    return float4(float3(_608.x ? 0.0f.xxx.x : _598.x, _608.y ? 0.0f.xxx.y : _598.y, _608.z ? 0.0f.xxx.z : _598.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _675 = fa_linear_to_srgb(param);\n        c = _675;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _683 = fa_srgb_to_linear(param_1);\n            c = _683;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _116;\n    if (i.front_facing)\n    {\n        _116 = i.world_normal;\n    }\n    else\n    {\n        _116 = -i.world_normal;\n    }\n    float3 _140 = normalize(i.world_tangent.xyz - (_116 * dot(_116, i.world_tangent.xyz)));\n    float3 _168 = normalize(((_140 * m.x) + ((cross(_116, _140) * i.world_tangent.w) * m.y)) + (_116 * m.z));\n    float3 _171;\n    if (i.front_facing)\n    {\n        _171 = _168;\n    }\n    else\n    {\n        _171 = -_168;\n    }\n    return _171;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _724 = ddx(i.uv);\n    float2 _728 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_693_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _693_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _724;\n        float2 param_3 = _728;\n        float param_4 = _693_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _724;\n        float2 param_9 = _728;\n        float4 param_10 = param_5;\n        float param_11 = _693_fa_vt[0].w;\n        float4 _770 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _724;\n        float2 param_13 = _728;\n        float4 param_14 = param_6;\n        float param_15 = _693_fa_vt[0].w;\n        float4 _781 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _770.xy, _770.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _781.xy, _781.zw), param_7.xxxx);\n        if (_693_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _693_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _693_fa_env_horizon.w);\n    }\n    float param_19 = _693_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _840 = fa_tex_fix(param_21, param_22);\n    float4 _1948 = base_t;\n    _1948.x = _840.x;\n    _1948.y = _840.y;\n    _1948.z = _840.z;\n    base_t = _1948;\n    float4 _855 = (_1948 * _693_fa_base_color) * i.vertex_color;\n    float3 _1880 = i.world_normal;\n    float2 _1903 = 0.0f.xx;\n    if (_693_fa_maps.z > 0.5f)\n    {\n        float2 _877 = ddx(i.uv);\n        float2 _881 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_693_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _693_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _877;\n            float2 param_26 = _881;\n            float param_27 = _693_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _877;\n            float2 param_32 = _881;\n            float4 param_33 = param_28;\n            float param_34 = _693_fa_vt[1].w;\n            float4 _920 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _877;\n            float2 param_36 = _881;\n            float4 param_37 = param_29;\n            float param_38 = _693_fa_vt[1].w;\n            float4 _931 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _920.xy, _920.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _931.xy, _931.zw), param_30.xxxx);\n            if (_693_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _693_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _693_fa_env_horizon.w);\n        }\n        float param_42 = _693_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _990 = fa_tex_fix(param_44, param_45);\n        float3 m = (_990 * 2.0f) - 1.0f.xxx;\n        bool _997 = _693_fa_layers_f.w > 0.5f;\n        bool _1004;\n        if (_997)\n        {\n            _1004 = _693_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _1004 = _997;\n        }\n        if (_1004)\n        {\n            _1903 = m.xy;\n        }\n        else\n        {\n            float3 _1013 = m;\n            float2 _1015 = _1013.xy * _693_fa_maps.x;\n            float3 _1957 = _1013;\n            _1957.x = _1015.x;\n            _1957.y = _1015.y;\n            m = _1957;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1957;\n            _1880 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1029 = ddx(i.uv);\n    float2 _1033 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_693_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _693_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1029;\n        float2 param_51 = _1033;\n        float param_52 = _693_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _1029;\n        float2 param_57 = _1033;\n        float4 param_58 = param_53;\n        float param_59 = _693_fa_vt[2].w;\n        float4 _1072 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1029;\n        float2 param_61 = _1033;\n        float4 param_62 = param_54;\n        float param_63 = _693_fa_vt[2].w;\n        float4 _1083 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1072.xy, _1072.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1083.xy, _1083.zw), param_55.xxxx);\n        if (_693_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _693_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _693_fa_env_horizon.w);\n    }\n    float param_67 = _693_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1141 = fa_tex_fix(param_69, param_70);\n    float4 _1961 = mrt;\n    _1961.x = _1141.x;\n    _1961.y = _1141.y;\n    _1961.z = _1141.z;\n    mrt = _1961;\n    float2 _1167 = ddx(i.uv);\n    float2 _1171 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_693_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _693_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1167;\n        float2 param_74 = _1171;\n        float param_75 = _693_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1167;\n        float2 param_80 = _1171;\n        float4 param_81 = param_76;\n        float param_82 = _693_fa_vt[3].w;\n        float4 _1210 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1167;\n        float2 param_84 = _1171;\n        float4 param_85 = param_77;\n        float param_86 = _693_fa_vt[3].w;\n        float4 _1221 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1210.xy, _1210.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1221.xy, _1221.zw), param_78.xxxx);\n        if (_693_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _693_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _693_fa_env_horizon.w);\n    }\n    float param_90 = _693_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1281 = fa_tex_fix(param_92, param_93);\n    float2 _1293 = ddx(i.uv);\n    float2 _1297 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_693_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _693_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1293;\n        float2 param_97 = _1297;\n        float param_98 = _693_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1293;\n        float2 param_103 = _1297;\n        float4 param_104 = param_99;\n        float param_105 = _693_fa_vt[4].w;\n        float4 _1336 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1293;\n        float2 param_107 = _1297;\n        float4 param_108 = param_100;\n        float param_109 = _693_fa_vt[4].w;\n        float4 _1347 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1336.xy, _1336.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1347.xy, _1347.zw), param_101.xxxx);\n        if (_693_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _693_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _693_fa_env_horizon.w);\n    }\n    if (_693_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _693_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1417 = fa_tex_fix(param_115, param_116);\n    float _1885 = _693_fa_layers_a.x;\n    float _1886 = _693_fa_layers_a.y;\n    float _1889 = _693_fa_layers_a.z;\n    float _1888 = _693_fa_layers_b.w;\n    float _1891 = _693_fa_layers_c.x;\n    if (_693_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_693_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1885 *= _1281.y;\n            _1886 *= _1281.z;\n            _1888 *= occ_t.w;\n        }\n        if (_693_fa_layers_c.z > 1.5f)\n        {\n            _1889 *= mrt.x;\n            _1891 *= mrt.w;\n        }\n    }\n    Surface _1930 = { _855.xyz, _855.w, _1880, clamp(_693_fa_pbr.x * _1141.z, 0.0f, 1.0f), clamp(_693_fa_pbr.y * _1141.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_693_fa_maps.y * (_1281.x - 1.0f)), _693_fa_emissive.xyz + (_693_fa_model_emissive.xyz * _1417), _1885, _1886, _693_fa_layers_b.xyz, _1888, _1889, _693_fa_layers_a.w, _1891, _693_fa_layers_c.y, _693_fa_layers_d.xyz, _693_fa_tr_a.x, _693_fa_tr_a.y, _693_fa_tr_b.xyz, _693_fa_tr_a.z, _693_fa_layers_e.x, _693_fa_layers_e.y, _693_fa_layers_e.z, _693_fa_layers_f.xyz, _693_fa_layers_e.w, _1903 };\n    return _1930;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * _194_boost);\n}\n\nvoid frag_main()\n{\n    fa_fog_behind = 0.0f.xxx;\n    fa_fog_behind_k = 0.0f;\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _1751 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1751 = -_1751;\n    }\n    float2 param = fa_uv;\n    float2 _1585 = fa_retro_uv(param);\n    bool _1593 = _693_fa_stereo_px.x > 0.0f;\n    bool _1601;\n    if (_1593)\n    {\n        _1601 = gl_FragCoord.x >= _693_fa_stereo_px.x;\n    }\n    else\n    {\n        _1601 = _1593;\n    }\n    float4 _1602;\n    if (_1601)\n    {\n        _1602 = _693_fa_camera_pos_r;\n    }\n    else\n    {\n        _1602 = _693_fa_camera_pos;\n    }\n    float3 _1615 = normalize(_1602.xyz - fa_world_pos);\n    SurfaceInput _1764 = { fa_world_pos, _1751, fa_world_tangent, _1585, fa_vertex_color, _1615, gl_FrontFacing };\n    SurfaceInput param_1 = _1764;\n    SurfaceInput _1772 = { fa_world_pos, _1751, fa_world_tangent, _1585, fa_vertex_color, _1615, gl_FrontFacing };\n    SurfaceInput param_2 = _1772;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _1630 = normalize(param_3.normal);\n    float3 _1645 = normalize(float3(dot(fa_pre_r0, _1630), dot(fa_pre_r1, _1630), dot(fa_pre_r2, _1630)));\n    float _1657 = _1645.z;\n    float2 e = _1645.xy / ((abs(_1645.x) + abs(_1645.y)) + abs(_1657)).xx;\n    if (_1657 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _1700 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _1707;\n    if (_1700)\n    {\n        _1707 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _1707 = _1700;\n    }\n    if (_1707)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_194",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_693",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _130_fa_view_proj : packoffset(c0);\n    row_major float4x4 _130_fa_light_vp : packoffset(c4);\n    float4 _130_fa_uv_scale : packoffset(c8);\n    float4 _130_fa_time : packoffset(c9);\n    float4 _130_fa_lm_so : packoffset(c10);\n    float4 _130_fa_retro : packoffset(c11);\n    float4 _130_fa_weather : packoffset(c12);\n    float4 _130_fa_weather2 : packoffset(c13);\n    float4 _130_fa_wind_a : packoffset(c14);\n    float4 _130_fa_wind_b : packoffset(c15);\n    row_major float4x4 _130_fa_view_proj_r : packoffset(c16);\n    float4 _130_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _435_fa_skin_info : packoffset(c0);\n    float4 _435_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _872_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _872_fa_vel_prev_vp : packoffset(c4);\n    float4 _872_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_inst_d0 : TEXCOORD9;\n    float4 fa_inst_d1 : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float fa_pre_depth : TEXCOORD7;\n    float3 fa_pre_r0 : TEXCOORD8;\n    float3 fa_pre_r1 : TEXCOORD9;\n    float3 fa_pre_r2 : TEXCOORD10;\n    float3 fa_vel_cur : TEXCOORD11;\n    float3 fa_vel_prev : TEXCOORD12;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\nstatic float raise;\nstatic float4 tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _236 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_236 >> 16) & 255), float((_236 >> 8) & 255), float(_236 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _421;\n    if (h <= (-3))\n    {\n        _421 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _421 = h;\n    }\n    return _421;\n}\n\nint fa_morph_header()\n{\n    int param = int(_435_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _444 = fa_morph_header();\n    if (_444 < 0)\n    {\n        return;\n    }\n    int param = _444;\n    float4 _453 = fa_pal_texel(param);\n    int _459 = min(int(_453.x), 64);\n    int _463 = int(_453.y);\n    int _468 = max(int(_453.z), 1);\n    int _472 = int(_453.w);\n    int _475 = _472 & 1;\n    int _476 = 1 + _475;\n    int _480 = _476 + ((_472 >> 1) & 1);\n    if (gl_VertexIndex >= _463)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _519;\n    for (int i = 0; i < _459; i++)\n    {\n        int param_1 = (_444 + 1) + (i >> 1);\n        float4 _514 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _519 = _514.xy;\n        }\n        else\n        {\n            _519 = _514.zw;\n        }\n        int _537 = ((int(_519.x) * _463) + gl_VertexIndex) * _480;\n        int param_2 = _537;\n        int param_3 = _468;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _519.y);\n        if (shading)\n        {\n            if (_475 != 0)\n            {\n                int param_4 = _537 + 1;\n                int param_5 = _468;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _519.y);\n            }\n            if ((_472 & 2) != 0)\n            {\n                int param_6 = _537 + _476;\n                int param_7 = _468;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _519.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _596 = tangent;\n    float3 _598 = _596.xyz + dt;\n    tangent.x = _598.x;\n    tangent.y = _598.y;\n    tangent.z = _598.z;\n    bool _612;\n    if (shading)\n    {\n        _612 = int(_435_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _612 = shading;\n    }\n    if (_612)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_472 & 2) != 0)\n        {\n            float4 _628 = tangent;\n            float4 _630 = tangent;\n            float4 _635 = tangent;\n            float3 _637 = _635.xyz * rsqrt(max(dot(_628.xyz, _630.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _637.x;\n            tangent.y = _637.y;\n            tangent.z = _637.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _130_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _301 = cross(model[1].xyz, model[2].xyz);\n    float _305 = (dot(model[0].xyz, _301) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1178 = { mul(float4(position, 1.0f), model).xyz, (((_301 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _305, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _305), texcoord0 * _130_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1178;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _138 = _130_fa_stereo.x > 0.5f;\n    bool _148;\n    if (_138)\n    {\n        _148 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _148 = _138;\n    }\n    float4x4 _150;\n    if (_148)\n    {\n        _150 = _130_fa_view_proj_r;\n    }\n    else\n    {\n        _150 = _130_fa_view_proj;\n    }\n    return _150;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _166 = _130_fa_retro.x > 0.0f;\n    bool _173;\n    if (_166)\n    {\n        _173 = p.w > 0.0f;\n    }\n    else\n    {\n        _173 = _166;\n    }\n    if (_173)\n    {\n        float2 _186 = float2(_130_fa_retro.x * _130_fa_retro.y, _130_fa_retro.x) * 0.5f;\n        float4 _187 = p;\n        float _190 = p.w;\n        float _201 = p.w;\n        float2 _202 = (floor(((_187.xy / _190.xx) * _186) + 0.5f.xx) / _186) * _201;\n        p.x = _202.x;\n        p.y = _202.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _214;\n    if (_130_fa_retro.z > 0.5f)\n    {\n        _214 = uv * p.w;\n    }\n    else\n    {\n        _214 = uv;\n    }\n    return _214;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _664 = fa_pal_texel(param);\n    int _669 = min(int(_664.x), 64);\n    int _673 = int(_664.y);\n    int _678 = max(int(_664.z), 1);\n    int _682 = int(_664.w);\n    int _690 = (1 + (_682 & 1)) + ((_682 >> 1) & 1);\n    if (gl_VertexIndex >= _673)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _721;\n    for (int i = 0; i < _669; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _716 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _721 = _716.xy;\n        }\n        else\n        {\n            _721 = _716.zw;\n        }\n        int param_2 = ((int(_721.x) * _673) + gl_VertexIndex) * _690;\n        int param_3 = _678;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _721.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _757 = int(_435_fa_skin_info.z);\n    int hp = _757;\n    int _760;\n    if (_757 == (-2))\n    {\n        _760 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _760 = fa_morph_at(param);\n    }\n    hp = _760;\n    if (_760 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _876;\n    if (has_prev)\n    {\n        _876 = _872_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _876 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _891 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1179 = _891.world_pos;\n    float2 _1182 = _891.uv;\n    VertexData param_6 = _891;\n    vertex(param_6);\n    _1179 = param_6.world_pos;\n    _1182 = param_6.uv;\n    float4 _905 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _923 = mul(_905, fa_view_proj_eye());\n    float4 clip = _923;\n    float4 param_7 = _923;\n    float4 _929 = fa_retro_snap(param_7);\n    clip = _929;\n    float2 param_8 = _1182;\n    float4 param_9 = _929;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_1179, 1.0f), _130_fa_light_vp).z;\n    fa_pre_r0 = float3(_130_fa_light_vp[0].x, _130_fa_light_vp[1].x, _130_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_130_fa_light_vp[0].y, _130_fa_light_vp[1].y, _130_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_130_fa_light_vp[0].z, _130_fa_light_vp[1].z, _130_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_876)\n    {\n        fa_vtime.x = _872_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_905, _872_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _872_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    stage_output.fa_inst_v0 = fa_inst_v0;\n    stage_output.fa_inst_v1 = fa_inst_v1;\n    return stage_output;\n}\n",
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
            "inst_name": "_127",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_407",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_845",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_194",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_693",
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
            "inst_name": "_194",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_693",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _154_fa_view_proj : packoffset(c0);\n    row_major float4x4 _154_fa_light_vp : packoffset(c4);\n    float4 _154_fa_uv_scale : packoffset(c8);\n    float4 _154_fa_time : packoffset(c9);\n    float4 _154_fa_lm_so : packoffset(c10);\n    float4 _154_fa_retro : packoffset(c11);\n    float4 _154_fa_weather : packoffset(c12);\n    float4 _154_fa_weather2 : packoffset(c13);\n    float4 _154_fa_wind_a : packoffset(c14);\n    float4 _154_fa_wind_b : packoffset(c15);\n    row_major float4x4 _154_fa_view_proj_r : packoffset(c16);\n    float4 _154_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _459_fa_skin_info : packoffset(c0);\n    float4 _459_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1350_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1350_fa_vel_prev_vp : packoffset(c4);\n    float4 _1350_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_inst_d0 : TEXCOORD11;\n    float4 fa_inst_d1 : TEXCOORD12;\n    float4 fa_prev_r0 : TEXCOORD13;\n    float4 fa_prev_r1 : TEXCOORD14;\n    float4 fa_prev_r2 : TEXCOORD15;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float fa_pre_depth : TEXCOORD7;\n    float3 fa_pre_r0 : TEXCOORD8;\n    float3 fa_pre_r1 : TEXCOORD9;\n    float3 fa_pre_r2 : TEXCOORD10;\n    float3 fa_vel_cur : TEXCOORD11;\n    float3 fa_vel_prev : TEXCOORD12;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\nstatic float raise;\nstatic float4 tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _259 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_259 >> 16) & 255), float((_259 >> 8) & 255), float(_259 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _907;\n    if (h <= (-3))\n    {\n        _907 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _907 = h;\n    }\n    return _907;\n}\n\nint fa_morph_header()\n{\n    int param = int(_459_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _927 = fa_morph_header();\n    if (_927 < 0)\n    {\n        return;\n    }\n    int param = _927;\n    float4 _936 = fa_pal_texel(param);\n    int _942 = min(int(_936.x), 64);\n    int _946 = int(_936.y);\n    int _951 = max(int(_936.z), 1);\n    int _955 = int(_936.w);\n    int _958 = _955 & 1;\n    int _959 = 1 + _958;\n    int _963 = _959 + ((_955 >> 1) & 1);\n    if (gl_VertexIndex >= _946)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _1002;\n    for (int i = 0; i < _942; i++)\n    {\n        int param_1 = (_927 + 1) + (i >> 1);\n        float4 _997 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1002 = _997.xy;\n        }\n        else\n        {\n            _1002 = _997.zw;\n        }\n        int _1020 = ((int(_1002.x) * _946) + gl_VertexIndex) * _963;\n        int param_2 = _1020;\n        int param_3 = _951;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1002.y);\n        if (shading)\n        {\n            if (_958 != 0)\n            {\n                int param_4 = _1020 + 1;\n                int param_5 = _951;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _1002.y);\n            }\n            if ((_955 & 2) != 0)\n            {\n                int param_6 = _1020 + _959;\n                int param_7 = _951;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _1002.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1079 = tangent;\n    float3 _1081 = _1079.xyz + dt;\n    tangent.x = _1081.x;\n    tangent.y = _1081.y;\n    tangent.z = _1081.z;\n    bool _1095;\n    if (shading)\n    {\n        _1095 = int(_459_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1095 = shading;\n    }\n    if (_1095)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_955 & 2) != 0)\n        {\n            float4 _1111 = tangent;\n            float4 _1113 = tangent;\n            float4 _1118 = tangent;\n            float3 _1120 = _1118.xyz * rsqrt(max(dot(_1111.xyz, _1113.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _1120.x;\n            tangent.y = _1120.y;\n            tangent.z = _1120.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _425 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _425) & 65535u);\n    return float((weights[i >> 1] >> _425) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_459_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _471 = int(_459_fa_skin_layout.x);\n    if (_471 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _488 = asfloat(weights[i]);\n            int _501 = base + ((int(joints[i]) + ((_488 < 0.0f) ? 256 : 0)) * 3);\n            float _504 = abs(_488);\n            int param = _501;\n            r0 += (fa_pal_texel(param) * _504);\n            int param_1 = _501 + 1;\n            r1 += (fa_pal_texel(param_1) * _504);\n            int param_2 = _501 + 2;\n            r2 += (fa_pal_texel(param_2) * _504);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _471)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _555 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_555 == 0.0f)\n            {\n                break;\n            }\n            int _566 = base + (param_6 * 3);\n            total += _555;\n            int param_7 = _566;\n            r0 += (fa_pal_texel(param_7) * _555);\n            int param_8 = _566 + 1;\n            r1 += (fa_pal_texel(param_8) * _555);\n            int param_9 = _566 + 2;\n            r2 += (fa_pal_texel(param_9) * _555);\n        }\n        if ((_471 < 8) && (total > 0.0f))\n        {\n            float4 _604 = total.xxxx;\n            r0 /= _604;\n            r1 /= _604;\n            r2 /= _604;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _154_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _324 = cross(model[1].xyz, model[2].xyz);\n    float _328 = (dot(model[0].xyz, _324) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1680 = { mul(float4(position, 1.0f), model).xyz, (((_324 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _328, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _328), texcoord0 * _154_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1680;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _161 = _154_fa_stereo.x > 0.5f;\n    bool _171;\n    if (_161)\n    {\n        _171 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _171 = _161;\n    }\n    float4x4 _173;\n    if (_171)\n    {\n        _173 = _154_fa_view_proj_r;\n    }\n    else\n    {\n        _173 = _154_fa_view_proj;\n    }\n    return _173;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _189 = _154_fa_retro.x > 0.0f;\n    bool _196;\n    if (_189)\n    {\n        _196 = p.w > 0.0f;\n    }\n    else\n    {\n        _196 = _189;\n    }\n    if (_196)\n    {\n        float2 _209 = float2(_154_fa_retro.x * _154_fa_retro.y, _154_fa_retro.x) * 0.5f;\n        float4 _210 = p;\n        float _213 = p.w;\n        float _224 = p.w;\n        float2 _225 = (floor(((_210.xy / _213.xx) * _209) + 0.5f.xx) / _209) * _224;\n        p.x = _225.x;\n        p.y = _225.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _237;\n    if (_154_fa_retro.z > 0.5f)\n    {\n        _237 = uv * p.w;\n    }\n    else\n    {\n        _237 = uv;\n    }\n    return _237;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_459_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _689 = int(_459_fa_skin_layout.x);\n    if (_689 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _706 = asfloat(weights[i]);\n            int _718 = base + ((int(joints[i]) + ((_706 < 0.0f) ? 256 : 0)) * 3);\n            float _721 = abs(_706);\n            int param = _718;\n            r0 += (fa_prev_pal_texel(param) * _721);\n            int param_1 = _718 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _721);\n            int param_2 = _718 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _721);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _689)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _772 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_772 == 0.0f)\n            {\n                break;\n            }\n            int _783 = base + (param_6 * 3);\n            total += _772;\n            int param_7 = _783;\n            r0 += (fa_prev_pal_texel(param_7) * _772);\n            int param_8 = _783 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _772);\n            int param_9 = _783 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _772);\n        }\n        if ((_689 < 8) && (total > 0.0f))\n        {\n            float4 _821 = total.xxxx;\n            r0 /= _821;\n            r1 /= _821;\n            r2 /= _821;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _1147 = fa_pal_texel(param);\n    int _1152 = min(int(_1147.x), 64);\n    int _1156 = int(_1147.y);\n    int _1161 = max(int(_1147.z), 1);\n    int _1165 = int(_1147.w);\n    int _1173 = (1 + (_1165 & 1)) + ((_1165 >> 1) & 1);\n    if (gl_VertexIndex >= _1156)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _1204;\n    for (int i = 0; i < _1152; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1199 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1204 = _1199.xy;\n        }\n        else\n        {\n            _1204 = _1199.zw;\n        }\n        int param_2 = ((int(_1204.x) * _1156) + gl_VertexIndex) * _1173;\n        int param_3 = _1161;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1204.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _1240 = int(_459_fa_skin_info.z);\n    int hp = _1240;\n    int _1243;\n    if (_1240 == (-2))\n    {\n        _1243 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _1243 = fa_morph_at(param);\n    }\n    hp = _1243;\n    if (_1243 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1558 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1558, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1354;\n    if (has_prev)\n    {\n        _1354 = _1350_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1354 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1369 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1681 = _1369.world_pos;\n    float2 _1684 = _1369.uv;\n    VertexData param_6 = _1369;\n    vertex(param_6);\n    _1681 = param_6.world_pos;\n    _1684 = param_6.uv;\n    float4 _1383 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _1401 = mul(_1383, fa_view_proj_eye());\n    float4 clip = _1401;\n    float4 param_7 = _1401;\n    float4 _1407 = fa_retro_snap(param_7);\n    clip = _1407;\n    float2 param_8 = _1684;\n    float4 param_9 = _1407;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_1681, 1.0f), _154_fa_light_vp).z;\n    fa_pre_r0 = float3(_154_fa_light_vp[0].x, _154_fa_light_vp[1].x, _154_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_154_fa_light_vp[0].y, _154_fa_light_vp[1].y, _154_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_154_fa_light_vp[0].z, _154_fa_light_vp[1].z, _154_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1354)\n    {\n        fa_vtime.x = _1350_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_1383, _1350_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _1350_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _1567 = int(fa_inst_m0.w);\n    fa_anim_header = _1567;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = _1567;\n    float4x4 _1643 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1643, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    stage_output.fa_inst_v0 = fa_inst_v0;\n    stage_output.fa_inst_v1 = fa_inst_v1;\n    return stage_output;\n}\n",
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
            "inst_name": "_151",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_431",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1323",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_194",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_693",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _218_fa_view_proj : packoffset(c0);\n    row_major float4x4 _218_fa_light_vp : packoffset(c4);\n    float4 _218_fa_uv_scale : packoffset(c8);\n    float4 _218_fa_time : packoffset(c9);\n    float4 _218_fa_lm_so : packoffset(c10);\n    float4 _218_fa_retro : packoffset(c11);\n    float4 _218_fa_weather : packoffset(c12);\n    float4 _218_fa_weather2 : packoffset(c13);\n    float4 _218_fa_wind_a : packoffset(c14);\n    float4 _218_fa_wind_b : packoffset(c15);\n    row_major float4x4 _218_fa_view_proj_r : packoffset(c16);\n    float4 _218_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _304_fa_skin_info : packoffset(c0);\n    float4 _304_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    float4 fa_inst_d0 : TEXCOORD9;\n    float4 fa_inst_d1 : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\nstatic float raise;\nstatic float4 tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _96 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_96 >> 16) & 255), float((_96 >> 8) & 255), float(_96 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _290;\n    if (h <= (-3))\n    {\n        _290 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _290 = h;\n    }\n    return _290;\n}\n\nint fa_morph_header()\n{\n    int param = int(_304_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _314 = fa_morph_header();\n    if (_314 < 0)\n    {\n        return;\n    }\n    int param = _314;\n    float4 _323 = fa_pal_texel(param);\n    int _329 = min(int(_323.x), 64);\n    int _333 = int(_323.y);\n    int _338 = max(int(_323.z), 1);\n    int _342 = int(_323.w);\n    int _345 = _342 & 1;\n    int _346 = 1 + _345;\n    int _350 = _346 + ((_342 >> 1) & 1);\n    if (gl_VertexIndex >= _333)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _390;\n    for (int i = 0; i < _329; i++)\n    {\n        int param_1 = (_314 + 1) + (i >> 1);\n        float4 _385 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _390 = _385.xy;\n        }\n        else\n        {\n            _390 = _385.zw;\n        }\n        int _408 = ((int(_390.x) * _333) + gl_VertexIndex) * _350;\n        int param_2 = _408;\n        int param_3 = _338;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _390.y);\n        if (shading)\n        {\n            if (_345 != 0)\n            {\n                int param_4 = _408 + 1;\n                int param_5 = _338;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _390.y);\n            }\n            if ((_342 & 2) != 0)\n            {\n                int param_6 = _408 + _346;\n                int param_7 = _338;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _390.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _467 = tangent;\n    float3 _469 = _467.xyz + dt;\n    tangent.x = _469.x;\n    tangent.y = _469.y;\n    tangent.z = _469.z;\n    bool _483;\n    if (shading)\n    {\n        _483 = int(_304_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _483 = shading;\n    }\n    if (_483)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_342 & 2) != 0)\n        {\n            float4 _499 = tangent;\n            float4 _501 = tangent;\n            float4 _506 = tangent;\n            float3 _508 = _506.xyz * rsqrt(max(dot(_499.xyz, _501.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _508.x;\n            tangent.y = _508.y;\n            tangent.z = _508.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _160 = cross(model[1].xyz, model[2].xyz);\n    float _165 = (dot(model[0].xyz, _160) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _693 = { mul(float4(position, 1.0f), model).xyz, (((_160 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _165, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _165), texcoord0 * _218_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _693;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param = p;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _218_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "inst_name": "_218",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_304",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _233_fa_view_proj : packoffset(c0);\n    row_major float4x4 _233_fa_light_vp : packoffset(c4);\n    float4 _233_fa_uv_scale : packoffset(c8);\n    float4 _233_fa_time : packoffset(c9);\n    float4 _233_fa_lm_so : packoffset(c10);\n    float4 _233_fa_retro : packoffset(c11);\n    float4 _233_fa_weather : packoffset(c12);\n    float4 _233_fa_weather2 : packoffset(c13);\n    float4 _233_fa_wind_a : packoffset(c14);\n    float4 _233_fa_wind_b : packoffset(c15);\n    row_major float4x4 _233_fa_view_proj_r : packoffset(c16);\n    float4 _233_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _320_fa_skin_info : packoffset(c0);\n    float4 _320_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    float4 fa_inst_d0 : TEXCOORD11;\n    float4 fa_inst_d1 : TEXCOORD12;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\nstatic float raise;\nstatic float4 tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _286 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _286) & 65535u);\n    return float((weights[i >> 1] >> _286) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_320_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _334 = int(_320_fa_skin_layout.x);\n    if (_334 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _351 = asfloat(weights[i]);\n            int _364 = base + ((int(joints[i]) + ((_351 < 0.0f) ? 256 : 0)) * 3);\n            float _367 = abs(_351);\n            int param = _364;\n            r0 += (fa_pal_texel(param) * _367);\n            int param_1 = _364 + 1;\n            r1 += (fa_pal_texel(param_1) * _367);\n            int param_2 = _364 + 2;\n            r2 += (fa_pal_texel(param_2) * _367);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _334)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _418 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_418 == 0.0f)\n            {\n                break;\n            }\n            int _429 = base + (param_6 * 3);\n            total += _418;\n            int param_7 = _429;\n            r0 += (fa_pal_texel(param_7) * _418);\n            int param_8 = _429 + 1;\n            r1 += (fa_pal_texel(param_8) * _418);\n            int param_9 = _429 + 2;\n            r2 += (fa_pal_texel(param_9) * _418);\n        }\n        if ((_334 < 8) && (total > 0.0f))\n        {\n            float4 _467 = total.xxxx;\n            r0 /= _467;\n            r1 /= _467;\n            r2 /= _467;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _112 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_112 >> 16) & 255), float((_112 >> 8) & 255), float(_112 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _553;\n    if (h <= (-3))\n    {\n        _553 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _553 = h;\n    }\n    return _553;\n}\n\nint fa_morph_header()\n{\n    int param = int(_320_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _573 = fa_morph_header();\n    if (_573 < 0)\n    {\n        return;\n    }\n    int param = _573;\n    float4 _582 = fa_pal_texel(param);\n    int _588 = min(int(_582.x), 64);\n    int _592 = int(_582.y);\n    int _597 = max(int(_582.z), 1);\n    int _601 = int(_582.w);\n    int _604 = _601 & 1;\n    int _605 = 1 + _604;\n    int _609 = _605 + ((_601 >> 1) & 1);\n    if (gl_VertexIndex >= _592)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _649;\n    for (int i = 0; i < _588; i++)\n    {\n        int param_1 = (_573 + 1) + (i >> 1);\n        float4 _644 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _649 = _644.xy;\n        }\n        else\n        {\n            _649 = _644.zw;\n        }\n        int _667 = ((int(_649.x) * _592) + gl_VertexIndex) * _609;\n        int param_2 = _667;\n        int param_3 = _597;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _649.y);\n        if (shading)\n        {\n            if (_604 != 0)\n            {\n                int param_4 = _667 + 1;\n                int param_5 = _597;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _649.y);\n            }\n            if ((_601 & 2) != 0)\n            {\n                int param_6 = _667 + _605;\n                int param_7 = _597;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _649.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _726 = tangent;\n    float3 _728 = _726.xyz + dt;\n    tangent.x = _728.x;\n    tangent.y = _728.y;\n    tangent.z = _728.z;\n    bool _742;\n    if (shading)\n    {\n        _742 = int(_320_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _742 = shading;\n    }\n    if (_742)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_601 & 2) != 0)\n        {\n            float4 _758 = tangent;\n            float4 _760 = tangent;\n            float4 _765 = tangent;\n            float3 _767 = _765.xyz * rsqrt(max(dot(_758.xyz, _760.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _767.x;\n            tangent.y = _767.y;\n            tangent.z = _767.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _175 = cross(model[1].xyz, model[2].xyz);\n    float _180 = (dot(model[0].xyz, _175) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _964 = { mul(float4(position, 1.0f), model).xyz, (((_175 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _180, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _180), texcoord0 * _233_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _964;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _804 = int(fa_inst_m0.w);\n    fa_anim_header = _804;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = _804;\n    float4x4 _864 = fa_skin_matrix(param, param_1, param_2);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param_3 = p;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    float4x4 param_6 = mul(_864, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mul(float4(param_12.world_pos, 1.0f), _233_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "inst_name": "_233",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_320",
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
