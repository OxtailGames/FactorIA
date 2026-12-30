{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "74b704ddbeb63853ac3224e75c0ab9a9389d4f8bed5f45ef2fbf21789120c303",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _7070[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _976_fa_camera_pos : packoffset(c0);\n    float4 _976_fa_ambient : packoffset(c1);\n    float4 _976_fa_base_color : packoffset(c2);\n    float4 _976_fa_emissive : packoffset(c3);\n    float4 _976_fa_model_emissive : packoffset(c4);\n    float4 _976_fa_pbr : packoffset(c5);\n    float4 _976_fa_maps : packoffset(c6);\n    float4 _976_fa_fog : packoffset(c7);\n    float4 _976_fa_fog_b : packoffset(c8);\n    float4 _976_fa_fog_c : packoffset(c9);\n    float4 _976_fa_counts : packoffset(c10);\n    float4 _976_fa_env_sky : packoffset(c11);\n    float4 _976_fa_env_horizon : packoffset(c12);\n    float4 _976_fa_time : packoffset(c13);\n    float4 _976_fa_cl_vpx : packoffset(c14);\n    float4 _976_fa_cl_vpy : packoffset(c15);\n    float4 _976_fa_cl_vpw : packoffset(c16);\n    float4 _976_fa_cl_fwd : packoffset(c17);\n    float4 _976_fa_cl_grid : packoffset(c18);\n    float4 _976_fa_cl_info : packoffset(c19);\n    float4 _976_fa_layers_a : packoffset(c20);\n    float4 _976_fa_layers_b : packoffset(c21);\n    float4 _976_fa_layers_c : packoffset(c22);\n    float4 _976_fa_layers_d : packoffset(c23);\n    float4 _976_fa_ct_a : packoffset(c24);\n    float4 _976_fa_ct_b : packoffset(c25);\n    float4 _976_fa_ct_vpx : packoffset(c26);\n    float4 _976_fa_ct_vpy : packoffset(c27);\n    float4 _976_fa_ct_vpw : packoffset(c28);\n    float4 _976_fa_ct_fwd : packoffset(c29);\n    float4 _976_fa_tr_a : packoffset(c30);\n    float4 _976_fa_tr_b : packoffset(c31);\n    float4 _976_fa_probe_sh[9] : packoffset(c32);\n    float4 _976_fa_atlas : packoffset(c41);\n    float4 _976_fa_rpa_tile : packoffset(c42);\n    float4 _976_fa_rpa_pos : packoffset(c43);\n    float4 _976_fa_rpa_bx : packoffset(c44);\n    float4 _976_fa_rpa_by : packoffset(c45);\n    float4 _976_fa_rpa_bz : packoffset(c46);\n    float4 _976_fa_rpb_tile : packoffset(c47);\n    float4 _976_fa_rpb_pos : packoffset(c48);\n    float4 _976_fa_rpb_bx : packoffset(c49);\n    float4 _976_fa_rpb_by : packoffset(c50);\n    float4 _976_fa_rpb_bz : packoffset(c51);\n    float4 _976_fa_gi : packoffset(c52);\n    float4 _976_fa_gi_px : packoffset(c53);\n    float4 _976_fa_pv : packoffset(c54);\n    float4 _976_fa_retro : packoffset(c55);\n    float4 _976_fa_retro_b : packoffset(c56);\n    float4 _976_fa_layers_e : packoffset(c57);\n    float4 _976_fa_layers_f : packoffset(c58);\n    float4 _976_fa_leaf_a : packoffset(c59);\n    float4 _976_fa_leaf_b : packoffset(c60);\n    float4 _976_fa_weather : packoffset(c61);\n    float4 _976_fa_weather2 : packoffset(c62);\n    float4 _976_fa_vt[5] : packoffset(c63);\n    float4 _976_fa_weather3 : packoffset(c68);\n    float4 _976_fa_weather4 : packoffset(c69);\n    float4 _976_fa_camera_pos_r : packoffset(c70);\n    float4 _976_fa_stereo_px : packoffset(c71);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2672_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2672_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2672_fa_shadow_info[4] : packoffset(c20);\n    float4 _2672_fa_shadow_split : packoffset(c24);\n    float4 _2672_fa_shadow_cfg : packoffset(c25);\n    float4 _2672_fa_shadow_bias : packoffset(c26);\n    float4 _2672_fa_shadow_eye : packoffset(c27);\n    float4 _2672_fa_shadow_fwd : packoffset(c28);\n    float4 _2672_fa_shadow_lcfg : packoffset(c29);\n    float4 _2672_fa_vsm_win[12] : packoffset(c30);\n    float4 _2672_fa_vsm_ax : packoffset(c42);\n    float4 _2672_fa_vsm_ay : packoffset(c43);\n    float4 _2672_fa_vsm_az : packoffset(c44);\n    float4 _2672_fa_vsm_sel : packoffset(c45);\n    float4 _2672_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _10301_boost : packoffset(c0);\n    float _10301_fa_pad0 : packoffset(c0.y);\n    float _10301_fa_pad1 : packoffset(c0.z);\n    float _10301_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float3 fa_lm : TEXCOORD7;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\nstatic float raise;\nstatic float4 tint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _10755;\n    if (_976_fa_retro_b.z > 0.5f)\n    {\n        _10755 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10755 = uv;\n    }\n    return _10755;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1934 = _976_fa_cl_info.x < 0.0f;\n    bool _1941;\n    if (!_1934)\n    {\n        _1941 = _976_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1941 = _1934;\n    }\n    bool _1949;\n    if (!_1941)\n    {\n        _1949 = _976_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1949 = _1941;\n    }\n    bool _1956;\n    if (!_1949)\n    {\n        _1956 = _976_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1956 = _1949;\n    }\n    bool _1963;\n    if (!_1956)\n    {\n        _1963 = _976_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1963 = _1956;\n    }\n    if (_1963)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1973 = float4(world_pos, 1.0f);\n    float _1979 = dot(_976_fa_cl_vpw, _1973);\n    if (!(_1979 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _2001 = float2(dot(_976_fa_cl_vpx, _1973), dot(_976_fa_cl_vpy, _1973)) / _1979.xx;\n    int _2005 = int(_976_fa_cl_grid.x);\n    int _2009 = int(_976_fa_cl_grid.y);\n    int param = (int(_976_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_976_fa_cl_fwd.xyz, world_pos) + _976_fa_cl_fwd.w, _976_fa_cl_grid.w) / _976_fa_cl_grid.w) * _976_fa_cl_grid.z)), 0, int(_976_fa_cl_info.y) - 1) * _2009) + clamp(int(floor(((_2001.y * 0.5f) + 0.5f) * _976_fa_cl_grid.y)), 0, _2009 - 1)) * _2005)) + clamp(int(floor(((_2001.x * 0.5f) + 0.5f) * _976_fa_cl_grid.x)), 0, _2005 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _2085 = fa_cluster_texel(param);\n    return int2(int(_2085.x), int(_2085.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _9052 = dot(_976_fa_ct_fwd.xyz, world_pos) + _976_fa_ct_fwd.w;\n    float _9055 = fwidth(_9052);\n    bool _9058 = _976_fa_ct_b.y > 0.5f;\n    bool _9065;\n    if (!_9058)\n    {\n        _9065 = _976_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _9065 = _9058;\n    }\n    if (_9065)\n    {\n        fa_rt_slope = min(1.5f * _9055, 0.100000001490116119384765625f * _9052);\n    }\n    fa_cl_ndir = int(_976_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _9080 = fa_cluster_lookup(param);\n    fa_cl_slot = _9080.x;\n    fa_cl_local = _9080.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _10325;\n    if (info.x < 0.0f)\n    {\n        _10325 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _10325 = info.x;\n    }\n    int _10336 = int(_10325);\n    int param = _10336 + (level >> 1);\n    float4 _10343 = fa_vt_texel(param);\n    float2 _10348;\n    if ((level & 1) == 0)\n    {\n        _10348 = _10343.xy;\n    }\n    else\n    {\n        _10348 = _10343.zw;\n    }\n    float2 _10366 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _10369 = frac(uv);\n    float2 _10383 = min(floor((_10369 * _10366) * 0.0078125f.xx), ceil(_10366 * 0.0078125f.xx) - 1.0f.xx);\n    int _10399 = (int(_10348.x) + (int(_10383.y) * int(_10348.y))) + int(_10383.x);\n    int param_1 = (_10336 + 8) + (_10399 >> 2);\n    float4 _10407 = fa_vt_texel(param_1);\n    int _10410 = _10399 & 3;\n    float _10414;\n    if (_10410 == 0)\n    {\n        _10414 = _10407.x;\n    }\n    else\n    {\n        float _10422;\n        if (_10410 == 1)\n        {\n            _10422 = _10407.y;\n        }\n        else\n        {\n            float _10430;\n            if (_10410 == 2)\n            {\n                _10430 = _10407.z;\n            }\n            else\n            {\n                _10430 = _10407.w;\n            }\n            _10422 = _10430;\n        }\n        _10414 = _10422;\n    }\n    float _10444 = max(_10414 - 1.0f, 0.0f);\n    float _10449 = floor(_10444 * 0.000244140625f);\n    float _10454 = _10444 - (_10449 * 4096.0f);\n    float _10458 = floor(_10454 * 0.015625f);\n    float2 _10474 = max(floor(info.yz * exp2(-_10449)), 1.0f.xx);\n    return float4((((float2(_10454 - (_10458 * 64.0f), _10458) * 136.0f) + 4.0f.xx) + clamp((_10369 * _10474) - (min(floor(_10383 * exp2(float(level) - _10449)), ceil(_10474 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _10474 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _10527 = dx * info.yz;\n    float2 _10532 = dy * info.yz;\n    float _10536 = dot(_10527, _10527);\n    float _10540 = dot(_10532, _10532);\n    float _10561 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _10570 = clamp((0.5f * log2(max(max(min(_10536, _10540), max(_10536, _10540) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _10561);\n    float _10573 = floor(_10570);\n    weight = _10570 - _10573;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_10573);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_10573 + 1.0f, _10561));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _10600 = dx * tap.zw;\n    float2 _10605 = dy * tap.zw;\n    float _10613 = max(length(_10600), length(_10605)) * side;\n    float _10617;\n    if (_10613 > 4.0f)\n    {\n        _10617 = 4.0f / _10613;\n    }\n    else\n    {\n        _10617 = 1.0f;\n    }\n    return float4(_10600 * _10617, _10605 * _10617);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _10659 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _10665 = min(_10659, 128.0f.xx - _10659);\n    float3 _10678 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _10686 = (min(_10665.x, _10665.y) < 2.0f).xxx;\n    return float4(float3(_10686.x ? 0.0f.xxx.x : _10678.x, _10686.y ? 0.0f.xxx.y : _10678.y, _10686.z ? 0.0f.xxx.z : _10678.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _10739 = fa_linear_to_srgb(param);\n        c = _10739;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _10747 = fa_srgb_to_linear(param_1);\n            c = _10747;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _783;\n    if (i.front_facing)\n    {\n        _783 = i.world_normal;\n    }\n    else\n    {\n        _783 = -i.world_normal;\n    }\n    float3 _807 = normalize(i.world_tangent.xyz - (_783 * dot(_783, i.world_tangent.xyz)));\n    float3 _834 = normalize(((_807 * m.x) + ((cross(_783, _807) * i.world_tangent.w) * m.y)) + (_783 * m.z));\n    float3 _837;\n    if (i.front_facing)\n    {\n        _837 = _834;\n    }\n    else\n    {\n        _837 = -_834;\n    }\n    return _837;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _10884 = ddx(i.uv);\n    float2 _10888 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_976_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _976_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _10884;\n        float2 param_3 = _10888;\n        float param_4 = _976_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _10884;\n        float2 param_9 = _10888;\n        float4 param_10 = param_5;\n        float param_11 = _976_fa_vt[0].w;\n        float4 _10928 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _10884;\n        float2 param_13 = _10888;\n        float4 param_14 = param_6;\n        float param_15 = _976_fa_vt[0].w;\n        float4 _10939 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _10928.xy, _10928.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _10939.xy, _10939.zw), param_7.xxxx);\n        if (_976_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _976_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _976_fa_env_horizon.w);\n    }\n    float param_19 = _976_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _10998 = fa_tex_fix(param_21, param_22);\n    float4 _17012 = base_t;\n    _17012.x = _10998.x;\n    _17012.y = _10998.y;\n    _17012.z = _10998.z;\n    base_t = _17012;\n    float4 _11012 = (_17012 * _976_fa_base_color) * i.vertex_color;\n    float3 _16661 = i.world_normal;\n    float2 _16684 = 0.0f.xx;\n    if (_976_fa_maps.z > 0.5f)\n    {\n        float2 _11032 = ddx(i.uv);\n        float2 _11036 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_976_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _976_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _11032;\n            float2 param_26 = _11036;\n            float param_27 = _976_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _11032;\n            float2 param_32 = _11036;\n            float4 param_33 = param_28;\n            float param_34 = _976_fa_vt[1].w;\n            float4 _11075 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _11032;\n            float2 param_36 = _11036;\n            float4 param_37 = param_29;\n            float param_38 = _976_fa_vt[1].w;\n            float4 _11086 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _11075.xy, _11075.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _11086.xy, _11086.zw), param_30.xxxx);\n            if (_976_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _976_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _976_fa_env_horizon.w);\n        }\n        float param_42 = _976_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _11145 = fa_tex_fix(param_44, param_45);\n        float3 m = (_11145 * 2.0f) - 1.0f.xxx;\n        bool _11152 = _976_fa_layers_f.w > 0.5f;\n        bool _11159;\n        if (_11152)\n        {\n            _11159 = _976_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _11159 = _11152;\n        }\n        if (_11159)\n        {\n            _16684 = m.xy;\n        }\n        else\n        {\n            float3 _11168 = m;\n            float2 _11170 = _11168.xy * _976_fa_maps.x;\n            float3 _17021 = _11168;\n            _17021.x = _11170.x;\n            _17021.y = _11170.y;\n            m = _17021;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _17021;\n            _16661 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _11184 = ddx(i.uv);\n    float2 _11188 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_976_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _976_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _11184;\n        float2 param_51 = _11188;\n        float param_52 = _976_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _11184;\n        float2 param_57 = _11188;\n        float4 param_58 = param_53;\n        float param_59 = _976_fa_vt[2].w;\n        float4 _11227 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _11184;\n        float2 param_61 = _11188;\n        float4 param_62 = param_54;\n        float param_63 = _976_fa_vt[2].w;\n        float4 _11238 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _11227.xy, _11227.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _11238.xy, _11238.zw), param_55.xxxx);\n        if (_976_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _976_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _976_fa_env_horizon.w);\n    }\n    float param_67 = _976_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _11296 = fa_tex_fix(param_69, param_70);\n    float4 _17025 = mrt;\n    _17025.x = _11296.x;\n    _17025.y = _11296.y;\n    _17025.z = _11296.z;\n    mrt = _17025;\n    float2 _11320 = ddx(i.uv);\n    float2 _11324 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_976_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _976_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _11320;\n        float2 param_74 = _11324;\n        float param_75 = _976_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _11320;\n        float2 param_80 = _11324;\n        float4 param_81 = param_76;\n        float param_82 = _976_fa_vt[3].w;\n        float4 _11363 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _11320;\n        float2 param_84 = _11324;\n        float4 param_85 = param_77;\n        float param_86 = _976_fa_vt[3].w;\n        float4 _11374 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _11363.xy, _11363.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _11374.xy, _11374.zw), param_78.xxxx);\n        if (_976_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _976_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _976_fa_env_horizon.w);\n    }\n    float param_90 = _976_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _11433 = fa_tex_fix(param_92, param_93);\n    float2 _11445 = ddx(i.uv);\n    float2 _11449 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_976_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _976_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _11445;\n        float2 param_97 = _11449;\n        float param_98 = _976_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _11445;\n        float2 param_103 = _11449;\n        float4 param_104 = param_99;\n        float param_105 = _976_fa_vt[4].w;\n        float4 _11488 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _11445;\n        float2 param_107 = _11449;\n        float4 param_108 = param_100;\n        float param_109 = _976_fa_vt[4].w;\n        float4 _11499 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _11488.xy, _11488.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _11499.xy, _11499.zw), param_101.xxxx);\n        if (_976_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _976_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _976_fa_env_horizon.w);\n    }\n    if (_976_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _976_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _11569 = fa_tex_fix(param_115, param_116);\n    float _16666 = _976_fa_layers_a.x;\n    float _16667 = _976_fa_layers_a.y;\n    float _16670 = _976_fa_layers_a.z;\n    float _16669 = _976_fa_layers_b.w;\n    float _16672 = _976_fa_layers_c.x;\n    if (_976_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_976_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _16666 *= _11433.y;\n            _16667 *= _11433.z;\n            _16669 *= occ_t.w;\n        }\n        if (_976_fa_layers_c.z > 1.5f)\n        {\n            _16670 *= mrt.x;\n            _16672 *= mrt.w;\n        }\n    }\n    Surface _16711 = { _11012.xyz, _11012.w, _16661, clamp(_976_fa_pbr.x * _11296.z, 0.0f, 1.0f), clamp(_976_fa_pbr.y * _11296.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_976_fa_maps.y * (_11433.x - 1.0f)), _976_fa_emissive.xyz + (_976_fa_model_emissive.xyz * _11569), _16666, _16667, _976_fa_layers_b.xyz, _16669, _16670, _976_fa_layers_a.w, _16672, _976_fa_layers_c.y, _976_fa_layers_d.xyz, _976_fa_tr_a.x, _976_fa_tr_a.y, _976_fa_tr_b.xyz, _976_fa_tr_a.z, _976_fa_layers_e.x, _976_fa_layers_e.y, _976_fa_layers_e.z, _976_fa_layers_f.xyz, _976_fa_layers_e.w, _16684 };\n    return _16711;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * _10301_boost);\n}\n\nfloat4 fa_ground_page(float4 g0, int base_levels, float2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    float4 _14463 = fa_light_texel(param);\n    float2 _14468;\n    if ((level & 1) == 0)\n    {\n        _14468 = _14463.xy;\n    }\n    else\n    {\n        _14468 = _14463.zw;\n    }\n    float2 _14486 = max(floor(g0.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _14500 = min(floor((uv * _14486) * 0.0078125f.xx), ceil(_14486 * 0.0078125f.xx) - 1.0f.xx);\n    int _14516 = (int(_14468.x) + (int(_14500.y) * int(_14468.y))) + int(_14500.x);\n    int param_1 = (base_levels + 8) + (_14516 >> 2);\n    float4 _14524 = fa_light_texel(param_1);\n    int _14527 = _14516 & 3;\n    float _14531;\n    if (_14527 == 0)\n    {\n        _14531 = _14524.x;\n    }\n    else\n    {\n        float _14539;\n        if (_14527 == 1)\n        {\n            _14539 = _14524.y;\n        }\n        else\n        {\n            float _14547;\n            if (_14527 == 2)\n            {\n                _14547 = _14524.z;\n            }\n            else\n            {\n                _14547 = _14524.w;\n            }\n            _14539 = _14547;\n        }\n        _14531 = _14539;\n    }\n    float _14561 = max(_14531 - 1.0f, 0.0f);\n    float _14565 = floor(_14561 * 0.000244140625f);\n    float _14570 = _14561 - (_14565 * 4096.0f);\n    float _14574 = floor(_14570 * 0.015625f);\n    float2 _14590 = max(floor(g0.yz * exp2(-_14565)), 1.0f.xx);\n    return float4(((float2(_14570 - (_14574 * 64.0f), _14574) * 136.0f) + 4.0f.xx) + clamp((uv * _14590) - (min(floor(_14500 * exp2(float(level) - _14565)), ceil(_14590 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.0f).xx, 131.0f.xx), _14590);\n}\n\nvoid fa_ground_blend(float3 world, inout Surface s)\n{\n    int _14637 = int(_976_fa_retro_b.w + 0.5f);\n    int param = _14637 - 1;\n    float4 _14642 = fa_light_texel(param);\n    int param_1 = _14637;\n    float4 _14647 = fa_light_texel(param_1);\n    int param_2 = _14637 + 1;\n    float4 _14652 = fa_light_texel(param_2);\n    int param_3 = _14637 + 2;\n    float4 _14657 = fa_light_texel(param_3);\n    int param_4 = _14637 + 3;\n    float4 _14662 = fa_light_texel(param_4);\n    int param_5 = _14637 + 4;\n    float4 _14667 = fa_light_texel(param_5);\n    float4 _14673 = float4(world, 1.0f);\n    float _14680 = dot(_14647, _14673);\n    float3 _14687 = ddx(world);\n    float3 _14690 = ddy(world);\n    float2 _14695 = _14662.xy;\n    float2 _14698 = (float3(dot(_14642, _14673), _14680, dot(_14652, _14673)).xz * _14695) + 0.5f.xx;\n    bool _14702 = any(bool2(_14698.x < 0.0f.xx.x, _14698.y < 0.0f.xx.y));\n    bool _14709;\n    if (!_14702)\n    {\n        _14709 = any(bool2(_14698.x > 1.0f.xx.x, _14698.y > 1.0f.xx.y));\n    }\n    else\n    {\n        _14709 = _14702;\n    }\n    if (_14709)\n    {\n        return;\n    }\n    float3 _14715 = _14642.xyz;\n    float3 _14719 = _14652.xyz;\n    float2 _14727 = _14657.yz;\n    float2 _14728 = (float2(dot(_14715, _14687), dot(_14719, _14687)) * _14695) * _14727;\n    float2 _14744 = (float2(dot(_14715, _14690), dot(_14719, _14690)) * _14695) * _14727;\n    float _14748 = dot(_14728, _14728);\n    float _14752 = dot(_14744, _14744);\n    float4 param_6 = _14657;\n    int param_7 = int(_14657.x + 0.5f);\n    float2 param_8 = _14698;\n    int param_9 = int(clamp((0.5f * log2(max(max(min(_14748, _14752), max(_14748, _14752) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + 0.5f, 0.0f, _14662.z - 1.0f));\n    float4 _14785 = fa_ground_page(param_6, param_7, param_8, param_9);\n    float2 _14790 = _14785.xy - 0.5f.xx;\n    float2 _14793 = floor(_14790);\n    int2 _14794 = int2(_14793);\n    float2 _14805 = _14790 - _14793;\n    float4 _14812 = fa_emissive_tex.Load(int3(_14794, 0));\n    float4 _14820 = fa_emissive_tex.Load(int3(_14794 + int2(1, 0), 0));\n    float4 _14828 = fa_emissive_tex.Load(int3(_14794 + int2(0, 1), 0));\n    float4 _14836 = fa_emissive_tex.Load(int3(_14794 + int2(1, 1), 0));\n    int2 _14843 = _14794 + int2(int(_14657.w + 0.5f), 0);\n    float4 _14845 = fa_emissive_tex.Load(int3(_14843, 0));\n    float4 _14855 = fa_emissive_tex.Load(int3(_14843 + int2(1, 0), 0));\n    float4 _14865 = fa_emissive_tex.Load(int3(_14843 + int2(0, 1), 0));\n    float4 _14875 = fa_emissive_tex.Load(int3(_14843 + int2(1, 1), 0));\n    float _14886 = ((_14812.w * 65280.0f) + (_14845.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _14895 = ((_14820.w * 65280.0f) + (_14855.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _14904 = ((_14828.w * 65280.0f) + (_14865.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _14913 = ((_14836.w * 65280.0f) + (_14875.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _14920 = _14805.x;\n    float _14928 = _14805.y;\n    float _14931 = _14667.y;\n    float _14946 = 1.0f - smoothstep(0.0f, _976_fa_leaf_b.w, (_14680 - (_14667.x + (lerp(lerp(_14886, _14895, _14920), lerp(_14904, _14913, _14920), _14928) * _14931))) * _14667.z);\n    if (_14946 <= 0.0f)\n    {\n        return;\n    }\n    float4 _14957 = _14920.xxxx;\n    float4 _14967 = _14928.xxxx;\n    float4 _14968 = lerp(lerp(_14812, _14820, _14957), lerp(_14828, _14836, _14957), _14967);\n    float4 _14985 = lerp(lerp(_14845, _14855, _14957), lerp(_14865, _14875, _14957), _14967);\n    float2 _14995 = 1.0f.xx / max(_14695 * _14785.zw, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _15033 = (_14985.xy * 2.0f) - 1.0f.xx;\n    float3 _15053 = (normalize(float3(-((lerp(_14895 - _14886, _14913 - _14904, _14928) * _14931) / _14995.x), 1.0f, -((lerp(_14904 - _14886, _14913 - _14895, _14920) * _14931) / _14995.y))) * sqrt(max(1.0f - dot(_15033, _15033), 0.0f))) + float3(_15033.x, 0.0f, _15033.y);\n    float3 _15078;\n    if (_14662.w > 0.5f)\n    {\n        float3 param_10 = _14968.xyz;\n        float param_11 = 1.0f;\n        float3 _15085 = fa_tex_fix(param_10, param_11);\n        _15078 = _15085;\n    }\n    else\n    {\n        _15078 = _14968.xyz;\n    }\n    float3 _15091 = _14946.xxx;\n    s.albedo = lerp(s.albedo, _15078, _15091);\n    s.normal = normalize(lerp(s.normal, normalize(((_14715 * _15053.x) + (_14647.xyz * _15053.y)) + (_14719 * _15053.z)), _15091));\n    s.roughness = lerp(s.roughness, _14985.z, _14946);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2165 = rect.zw - rect.xy;\n    float2 _2169 = _2165 * atlas;\n    float2 _2173 = ddx * _2169;\n    float2 _2177 = ddy * _2169;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2165), clamp(0.5f * log2(max(max(dot(_2173, _2173), dot(_2177, _2177)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2210 = _976_fa_counts.y < 0.5f;\n    bool _2217;\n    if (!_2210)\n    {\n        _2217 = _976_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2217 = _2210;\n    }\n    if (_2217)\n    {\n        return;\n    }\n    float3 _2223 = ddx(world_pos);\n    float3 _2226 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2230 = fa_cluster_texel(param);\n    int _2234 = int(_2230.w);\n    if (_2234 < 1)\n    {\n        return;\n    }\n    int _2244 = int(_976_fa_counts.y + 0.5f);\n    int param_1 = _2244;\n    float4 _2248 = fa_light_texel(param_1);\n    float2 _2251 = _2248.yz;\n    int _2255 = int(_2248.w);\n    int param_2 = _2244 + 1;\n    float4 _2260 = fa_light_texel(param_2);\n    float _2261 = _2260.x;\n    int _2267 = int(_976_fa_counts.w + 0.5f) - 1;\n    int _2271 = int(_2230.z);\n    float3 _2536;\n    for (int k = 0; k < _2234; k++)\n    {\n        int _2284 = _2271 + k;\n        int param_3 = _2255 + (_2284 >> 2);\n        int _2301 = (_2244 + 2) + (int(fa_light_texel(param_3)[_2284 & 3]) * 7);\n        int param_4 = _2301 + 6;\n        float4 _2306 = fa_light_texel(param_4);\n        if (((int(_2306.w + 0.5f) >> _2267) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2301;\n        float4 _2321 = fa_light_texel(param_5);\n        int param_6 = _2301 + 1;\n        float4 _2326 = fa_light_texel(param_6);\n        int param_7 = _2301 + 2;\n        float4 _2331 = fa_light_texel(param_7);\n        float3 _2334 = _2321.xyz;\n        float _2339 = dot(_2334, world_pos) + _2321.w;\n        float3 _2341 = _2326.xyz;\n        float _2346 = dot(_2341, world_pos) + _2326.w;\n        float3 _2348 = _2331.xyz;\n        float _2353 = dot(_2348, world_pos) + _2331.w;\n        bool _2358 = abs(_2339) > 0.5f;\n        bool _2366;\n        if (!_2358)\n        {\n            _2366 = abs(_2346) > 0.5f;\n        }\n        else\n        {\n            _2366 = _2358;\n        }\n        bool _2374;\n        if (!_2366)\n        {\n            _2374 = abs(_2353) > 0.5f;\n        }\n        else\n        {\n            _2374 = _2366;\n        }\n        if (_2374)\n        {\n            continue;\n        }\n        float _2389 = clamp(dot(geo_normal, normalize(_2348)) * _2306.z, 0.0f, 1.0f);\n        if (_2389 <= 0.0f)\n        {\n            continue;\n        }\n        float _2409 = (clamp((0.5f - abs(_2353)) * 10.0f, 0.0f, 1.0f) * _2389) * _2306.x;\n        float2 _2417 = float2(_2339 + 0.5f, 0.5f - _2346);\n        float2 _2427 = float2(dot(_2334, _2223), dot(_2341, _2223));\n        float2 _2437 = float2(dot(_2334, _2226), dot(_2341, _2226));\n        int param_8 = _2301 + 5;\n        float4 _2442 = fa_light_texel(param_8);\n        int param_9 = _2301 + 3;\n        float4 _2447 = fa_light_texel(param_9);\n        int param_10 = _2301 + 4;\n        float4 _2452 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2442.xyz;\n        bool _2462 = _2447.z > _2447.x;\n        if (_2462)\n        {\n            float4 param_11 = _2447;\n            float2 param_12 = _2417;\n            float2 param_13 = _2251;\n            float2 param_14 = _2427;\n            float2 param_15 = _2437;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2261 > 0.5f) && (_2261 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2488 = fa_dc_to_linear(param_16);\n                float4 _16762 = tx;\n                _16762.x = _2488.x;\n                _16762.y = _2488.y;\n                _16762.z = _2488.z;\n                tx = _16762;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2409 * tex_a) * _2442.w, 0.0f, 1.0f).xxx);\n        if (_2452.z > _2452.x)\n        {\n            float4 param_17 = _2452;\n            float2 param_18 = _2417;\n            float2 param_19 = _2251;\n            float2 param_20 = _2427;\n            float2 param_21 = _2437;\n            float4 _2532 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2261 > 1.5f)\n            {\n                float3 param_22 = _2532.xyz;\n                float3 _2542 = fa_dc_to_srgb(param_22);\n                _2536 = _2542;\n            }\n            else\n            {\n                _2536 = _2532.xyz;\n            }\n            float3 _2551 = (_2536 * 2.0f) - 1.0f.xxx;\n            float2 _2556 = _2551.xy * _2306.y;\n            float3 _2578 = (normalize(_2334) * _2556.x) + (normalize(_2341) * _2556.y);\n            float3 _2581 = normalize(normal);\n            normal = normalize(lerp(_2581, normalize((_2581 * max(_2551.z, 0.0500000007450580596923828125f)) + (_2578 - (_2581 * dot(_2581, _2578)))), clamp(_2409 * (_2462 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _11898 = ix < org.x;\n    bool _11907;\n    if (!_11898)\n    {\n        _11907 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _11907 = _11898;\n    }\n    bool _11915;\n    if (!_11907)\n    {\n        _11915 = iz < org.y;\n    }\n    else\n    {\n        _11915 = _11907;\n    }\n    bool _11924;\n    if (!_11915)\n    {\n        _11924 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11924 = _11915;\n    }\n    if (_11924)\n    {\n        return 0.0f;\n    }\n    int _11934 = ((ix & 31) * 32) + (iz & 31);\n    int _11939 = base + (_11934 >> 2);\n    float4 _11950 = fa_light_tex.Load(int3(int2(_11939 & 1023, _11939 >> 10), 0));\n    int _11953 = _11934 & 3;\n    float _11957;\n    if (_11953 == 0)\n    {\n        _11957 = _11950.x;\n    }\n    else\n    {\n        float _11965;\n        if (_11953 == 1)\n        {\n            _11965 = _11950.y;\n        }\n        else\n        {\n            float _11973;\n            if (_11953 == 2)\n            {\n                _11973 = _11950.z;\n            }\n            else\n            {\n                _11973 = _11950.w;\n            }\n            _11965 = _11973;\n        }\n        _11957 = _11965;\n    }\n    return float(y < (_11957 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_976_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _12003 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _12008 = _12003.xz - 0.5f.xx;\n    float2 _12011 = floor(_12008);\n    float2 _12015 = _12008 - _12011;\n    int _12019 = int(_12011.x);\n    int _12023 = int(_12011.y);\n    int _12027 = int(_976_fa_weather3.x);\n    int2 _12035 = int2(int(_976_fa_weather3.y), int(_976_fa_weather3.z));\n    int param = _12019;\n    int param_1 = _12023;\n    float _12043 = _12003.y;\n    float param_2 = _12043;\n    int param_3 = _12027;\n    int2 param_4 = _12035;\n    int _12051 = _12019 + 1;\n    int param_5 = _12051;\n    int param_6 = _12023;\n    float param_7 = _12043;\n    int param_8 = _12027;\n    int2 param_9 = _12035;\n    int _12065 = _12023 + 1;\n    int param_10 = _12019;\n    int param_11 = _12065;\n    float param_12 = _12043;\n    int param_13 = _12027;\n    int2 param_14 = _12035;\n    int param_15 = _12051;\n    int param_16 = _12065;\n    float param_17 = _12043;\n    int param_18 = _12027;\n    int2 param_19 = _12035;\n    float _12095 = _12015.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _12095), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _12095), _12015.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _976_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _11685 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _11695 = _11685 + dot(_11685, _11685.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_11695.x + _11695.y) * _11695.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _11709 = floor(p);\n    float2 _11712 = frac(p);\n    float2 _11720 = (_11712 * _11712) * (3.0f.xx - (_11712 * 2.0f));\n    float2 _11725 = mod(_11709, period.xx);\n    float2 _11732 = mod(_11709 + 1.0f.xx, period.xx);\n    float2 param = _11725;\n    float2 param_1 = float2(_11732.x, _11725.y);\n    float _11744 = _11720.x;\n    float2 param_2 = float2(_11725.x, _11732.y);\n    float2 param_3 = _11732;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _11744), lerp(fa_hash21(param_2), fa_hash21(param_3), _11744), _11720.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _11787 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_11787 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _11795 = xz * 3.0f;\n    float2 _11801 = mod(floor(_11795), 3840.0f.xx);\n    float2 param = _11801 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _11819 = frac(_11795) - 0.5f.xx;\n    float2 param_1 = _11801 + 3.0f.xx;\n    float2 param_2 = _11801 + 29.0f.xx;\n    float2 _11837 = _11819 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _11801 + 17.0f.xx;\n    float _11849 = frac((_976_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _11852 = length(_11837);\n    float _11857 = _11852 - (_11849 * 0.3499999940395355224609375f);\n    return (_11837 / max(_11852, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_11857 * 70.0f) * (((1.0f - _11849) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_11857)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_11819.x), abs(_11819.y))))) * _11787);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _12111 = clamp(_976_fa_weather.x, 0.0f, 1.0f);\n    float wet = _12111;\n    float _12115 = clamp(_976_fa_weather.y, 0.0f, 1.0f);\n    float snow = _12115;\n    float _12119 = clamp(_976_fa_weather.w, 0.0f, 1.0f);\n    float pud = _12119;\n    if (((_12111 <= 0.0f) && (_12115 <= 0.0f)) && (_12119 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _12137 = 1.0f - fa_shelter(param);\n    float _12139 = wet;\n    float _12140 = _12139 * _12137;\n    wet = _12140;\n    float _12142 = snow;\n    float _12143 = _12142 * _12137;\n    snow = _12143;\n    float _12145 = pud;\n    float _12146 = _12145 * _12137;\n    pud = _12146;\n    if (((_12140 <= 0.0f) && (_12143 <= 0.0f)) && (_12146 <= 0.0f))\n    {\n        return;\n    }\n    float3 _12161 = s.normal;\n    float _12165 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_12161).y);\n    float _12168 = s.metallic;\n    float _12170 = 1.0f - clamp(_12168, 0.0f, 1.0f);\n    float _12174 = 1.0f - _12165;\n    float _12175 = wet * _12174;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _12175) * _12170));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _12175);\n    float _12198 = (0.300000011920928955078125f * _12175) * _12170;\n    if (_12198 > s.clearcoat)\n    {\n        s.clearcoat = _12198;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _12211;\n    if (pud > 0.0f)\n    {\n        _12211 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _12211 = 0.0f;\n    }\n    if (_12211 > 0.0f)\n    {\n        float2 _12229 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _12229 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_12229 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _12262 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _12211) * _12174;\n        if (_12262 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _12262.xxx);\n            float _12277 = clamp(_976_fa_weather2.x, 0.0f, 1.0f);\n            if (_12277 > 0.0f)\n            {\n                float2 param_5 = _12229;\n                float param_6 = _12277;\n                float param_7 = fa_footprint;\n                float2 _12289 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_12289.x, 0.0f, _12289.y) * _12262);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _12262));\n            s.metallic *= (1.0f - _12262);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _12262);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _12262);\n            s.clearcoat = max(s.clearcoat, _12262);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_976_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_12165 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _12174;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _12165);\n    s.clearcoat *= _12174;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _12991 = float(3 << rootLevel);\n    float span = _12991;\n    float3 _12997 = floor(rel / _12991.xxx);\n    bool _13000 = any(bool3(_12997.x < 0.0f.xxx.x, _12997.y < 0.0f.xxx.y, _12997.z < 0.0f.xxx.z));\n    bool _13008;\n    if (!_13000)\n    {\n        _13008 = any(bool3(_12997.x >= dims.x, _12997.y >= dims.y, _12997.z >= dims.z));\n    }\n    else\n    {\n        _13008 = _13000;\n    }\n    if (_13008)\n    {\n        return 0;\n    }\n    int _13028 = int((_12997.x + (dims.x * (_12997.y + (dims.y * _12997.z)))) + 0.5f);\n    int param = base + (_13028 / 4);\n    int code = int(fa_light_texel(param)[_13028 & 3]);\n    float3 org = _12997 * span;\n    int _13046 = rootLevel + 2;\n    for (int k = 0; (k < _13046) && (code > 0); k++)\n    {\n        float _13059 = span;\n        float _13060 = _13059 * 0.5f;\n        span = _13060;\n        float3 _13062 = org;\n        float3 _13067 = step(_13062 + _13060.xxx, rel);\n        org = _13062 + (_13067 * _13060);\n        int _13085 = int(((_13067.x + (2.0f * _13067.y)) + (4.0f * _13067.z)) + 0.5f);\n        int param_1 = (base + code) + (_13085 / 4);\n        code = int(fa_light_texel(param_1)[_13085 & 3]);\n    }\n    int _13102;\n    if (code < 0)\n    {\n        _13102 = -code;\n    }\n    else\n    {\n        _13102 = 0;\n    }\n    return _13102;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _6215_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _6215_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _6176 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _6179 = _6176.x;\n    float _6181 = _6176.z;\n    float2 e = float2(_6179, _6181);\n    if (_6176.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_6181)) * ((_6179 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_6179)) * ((_6181 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _13117 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _13125 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _13133 = fa_light_texel(param_2);\n    float _13137 = max(_13117.w, 9.9999997473787516355514526367188e-05f);\n    float3 _13145 = (fa_world_pos - _13117.xyz) / _13137.xxx;\n    int _13152 = region + int(_13133.x + 0.5f);\n    int param_3 = _13152;\n    float3 param_4 = _13145;\n    float3 param_5 = _13125.xyz;\n    int param_6 = int(_13125.w + 0.5f);\n    int _13166 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_13166 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _13180 = _13145 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _13184 = _13152 + _13166;\n    int param_7 = _13184;\n    float4 _13186 = fa_light_texel(param_7);\n    bool _13190 = _13186.x < 0.0f;\n    int _13193;\n    if (_13190)\n    {\n        _13193 = min(int(_13186.y + 0.5f), 8);\n    }\n    else\n    {\n        _13193 = 1;\n    }\n    float _13207 = 0.3257350027561187744140625f * n.y;\n    float _13211 = 0.3257350027561187744140625f * n.z;\n    float _13215 = 0.3257350027561187744140625f * n.x;\n    float _13222 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _13229 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _13238 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _13245 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _13258 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _13268 = 8 + int(_13133.w);\n    int _13280;\n    float _13436;\n    float _13449;\n    float _13463;\n    for (int i = 0; i < _13193; i++)\n    {\n        if (_13190)\n        {\n            int param_8 = (_13184 + 1) + (i / 4);\n            _13280 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _13280 = _13166;\n        }\n        float4 brick = _13186;\n        if (_13190)\n        {\n            int param_9 = _13152 + _13280;\n            brick = fa_light_texel(param_9);\n        }\n        int _13313 = int(brick.x + 0.5f);\n        int _13316 = _13313 & 15;\n        float _13320 = float(1 << _13316);\n        bool _13323 = !_13190;\n        bool _13329;\n        if (_13323)\n        {\n            _13329 = (_13313 & 16) != 0;\n        }\n        else\n        {\n            _13329 = _13323;\n        }\n        bool _13333 = (_13313 & 32) != 0;\n        float3 spot = _13145;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_13190)\n        {\n            float3 _13342 = spot;\n            float3 _13351 = clamp(_13342, brick.yzw, brick.yzw + (3.0f * _13320).xxx);\n            float _13358 = 1.0f - (length(_13342 - _13351) / _13320);\n            within = _13358;\n            spot = _13351;\n            if (!(_13358 > 0.0f))\n            {\n                continue;\n            }\n            float _13368 = 1.0f - within;\n            pull = within / max(_13368 * _13368, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _13137 * _13320;\n            info.x = float(_13316);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _13395 = (spot - brick.yzw) / _13320.xxx;\n        float3 _13398 = floor(_13395);\n        float3 _13399 = clamp(_13398, 0.0f.xxx, 2.0f.xxx);\n        float3 _13404 = clamp(_13395 - _13399, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _13268; k++)\n        {\n            float _13422 = float(k & 1);\n            float _13426 = float((k >> 1) & 1);\n            float _13430 = float((k >> 2) & 1);\n            if (_13422 > 0.5f)\n            {\n                _13436 = _13404.x;\n            }\n            else\n            {\n                _13436 = 1.0f - _13404.x;\n            }\n            if (_13426 > 0.5f)\n            {\n                _13449 = _13404.y;\n            }\n            else\n            {\n                _13449 = 1.0f - _13404.y;\n            }\n            if (_13430 > 0.5f)\n            {\n                _13463 = _13404.z;\n            }\n            else\n            {\n                _13463 = 1.0f - _13404.z;\n            }\n            float w = (_13436 * _13449) * _13463;\n            float3 _13477 = _13399 + float3(_13422, _13426, _13430);\n            int _13490 = int(((_13477.x + (4.0f * _13477.y)) + (16.0f * _13477.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13152 + _13280) + 1) + (_13490 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _13510 = int(blocks[_13490 & 3]);\n            if (_13510 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_13510 < 0))\n            {\n                continue;\n            }\n            float2 _13537 = float2(float(_13510 % 102) * 10.0f, 1024.0f + (float(_13510 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_13333)\n            {\n                float2 param_11 = _13537 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _13560 = ((_13180 - (brick.yzw + (_13477 * _13320))) * _13137) - moved;\n            float _13563 = length(_13560);\n            if (_13563 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _13572 = _13560 / _13563.xxx;\n                float _13579 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_13572, n)) * 0.5f);\n                w *= (_13579 * _13579);\n                if (!_13329)\n                {\n                    float3 param_12 = _13572;\n                    float2 param_13 = (_13537 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _13600 = fa_gi_fetch(param_13);\n                    float _13607 = min(_13563 / _13133.y, 1.0f);\n                    float _13610 = _13600.x;\n                    if (_13607 > _13610)\n                    {\n                        float _13623 = max(_13600.y - (_13610 * _13610), 0.0f);\n                        float _13628 = _13607 - _13610;\n                        float _13637 = _13623 / max(_13623 + (_13628 * _13628), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_13637 * _13637) * _13637);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _13537 + float2(0.5f, 10.5f);\n            float4 _13657 = fa_gi_fetch(param_14);\n            float2 param_15 = _13537 + float2(1.5f, 10.5f);\n            float4 _13662 = fa_gi_fetch(param_15);\n            float2 param_16 = _13537 + float2(2.5f, 10.5f);\n            float4 _13667 = fa_gi_fetch(param_16);\n            float2 param_17 = _13537 + float2(3.5f, 10.5f);\n            float4 _13672 = fa_gi_fetch(param_17);\n            float2 param_18 = _13537 + float2(4.5f, 10.5f);\n            float4 _13677 = fa_gi_fetch(param_18);\n            float2 param_19 = _13537 + float2(5.5f, 10.5f);\n            float4 _13682 = fa_gi_fetch(param_19);\n            float2 param_20 = _13537 + float2(6.5f, 10.5f);\n            here += ((((((((((_13657.xyz * 0.2820948064327239990234375f) + (float3(_13657.w, _13662.xy) * _13207)) + (float3(_13662.zw, _13667.x) * _13211)) + (_13667.yzw * _13215)) + (_13672.xyz * _13222)) + (float3(_13672.w, _13677.xy) * _13229)) + (float3(_13677.zw, _13682.x) * _13238)) + (_13682.yzw * _13245)) + (fa_gi_fetch(param_20).xyz * _13258)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _13773 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_13773 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_13773 / total));\n        weights += _13773;\n        if (_13323 || (_13773 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13398, 1.0f.xxx), 2.0f);\n        }\n        if (_13190 && (_13773 > strongest))\n        {\n            strongest = _13773;\n            spacing = _13137 * _13320;\n            info.x = float(_13316);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _13133.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _13847 = !moving;\n    bool _13854;\n    if (_13847)\n    {\n        _13854 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _13854 = _13847;\n    }\n    if (_13854)\n    {\n        return;\n    }\n    float4 _13859 = slot;\n    float _13861 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _13859;\n    spacing = _13861;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _13870 = left * layer.w;\n    bool _13873 = !(left > 0.001000000047497451305389404296875f);\n    bool _13880;\n    if (!_13873)\n    {\n        _13880 = !(_13870 > 0.0f);\n    }\n    else\n    {\n        _13880 = _13873;\n    }\n    if (_13880)\n    {\n        return;\n    }\n    acc += (layer.xyz * _13870);\n    left -= _13870;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _13898 = int(_976_fa_pv.x + 0.5f);\n    int _13903 = int(_976_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _13903) && (i < 8); i++)\n    {\n        int param = _13898;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _13945 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _13945;\n        if (!(_13945.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_13903 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6996 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _7004 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _7007 = int(_6996);\n    int _7010 = int(_7004);\n    float _7020 = _7004 - float(_7010);\n    int _7074 = (_7007 * 9) + _7010;\n    int _7094 = ((_7007 + 1) * 9) + _7010;\n    return lerp(lerp(_7070[_7074], _7070[_7074 + 1], _7020), lerp(_7070[_7094], _7070[_7094 + 1], _7020), _6996 - float(_7007));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _16570 = false;\n    float _16571 = 1.0f;\n    float _16572 = 1.0f;\n    float _16573 = 1.0f;\n    float _16574 = 0.0f;\n    float _16575 = 0.0f;\n    float _16576 = 0.0f;\n    float _16577 = 0.0f;\n    float _16579 = 1.0f;\n    bool _16580 = false;\n    float3 _16581 = 0.0f.xxx;\n    float _16582 = 1.0f;\n    float _16583 = 1.0f;\n    float _16584 = 1.0f;\n    float _16585 = 0.0f;\n    float _16586 = 0.0f;\n    float3 _16587 = float3(1.0f, 0.0f, 0.0f);\n    float3 _16588 = float3(0.0f, 0.0f, 1.0f);\n    float _16589 = 1.0f;\n    float _16590 = 1.0f;\n    bool _16591 = false;\n    float _16592 = 0.0f;\n    float3 _16593 = float3(1.0f, 0.0f, 0.0f);\n    float _16594 = 0.0f;\n    float _16595 = 0.0f;\n    float3 _16596 = 1.0f.xxx;\n    float _16597 = 0.0f;\n    float _7153 = clamp(s.specular, 0.0f, 1.0f);\n    float _7157 = clamp(s.ior, 1.0f, 3.0f);\n    bool _7162 = (_7153 != 1.0f) || (_7157 != 1.5f);\n    bool _7170;\n    if (!_7162)\n    {\n        _7170 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _7170 = _7162;\n    }\n    if (_7170)\n    {\n        float _7178 = (_7157 - 1.0f) / (_7157 + 1.0f);\n        f0 = lerp(min((_7178 * _7178).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _7153, s.albedo, metallic.xxx);\n        _16571 = lerp(_7153, 1.0f, metallic);\n        _16570 = true;\n    }\n    float _7205 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_7205 > 0.0f)\n    {\n        float _7213 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _16574 = _7205;\n        _16575 = _7213;\n        float _7220 = _7213 * _7213;\n        _16576 = _7220;\n        _16577 = _7220 * _7220;\n        float _7232 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _16579 = _7232;\n        _16572 = 1.0f - (_7205 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _7232, 0.0f, 1.0f), 5.0f))));\n        _16570 = true;\n    }\n    float3 _7251 = max(s.sheen_color, 0.0f.xxx);\n    float _7260 = max(_7251.x, max(_7251.y, _7251.z));\n    if (_7260 > 0.0f)\n    {\n        float _7268 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _16580 = true;\n        _16581 = _7251;\n        _16582 = _7268;\n        _16583 = _7268 * _7268;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _7268;\n        float _7285 = fa_sheen_albedo(param, param_1);\n        _16585 = _7285;\n        _16584 = 1.0f - min(_7260 * _7285, 1.0f);\n        _16570 = true;\n    }\n    _16573 = _16572 * _16584;\n    float _7304 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_7304 != 0.0f)\n    {\n        float3 _7319 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7319;\n        if (dot(_7319, _7319) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7331 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_7331.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7331.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7331.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7335 = t;\n        float3 _7336 = normalize(_7335);\n        t = _7336;\n        float3 _7361 = normalize((_7336 * cos(s.anisotropy_rotation)) + ((cross(n, _7336) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _16587 = _7361;\n        _16588 = cross(n, _7361);\n        float _7371 = roughness * roughness;\n        float _7377 = lerp(_7371, 1.0f, _7304 * _7304);\n        bool _7379 = _7304 > 0.0f;\n        _16589 = _7379 ? _7377 : _7371;\n        _16590 = _7379 ? _7371 : _7377;\n        _16586 = _7304;\n        _16570 = true;\n    }\n    float _7396 = clamp(s.hair, 0.0f, 1.0f);\n    if (_7396 > 0.0f)\n    {\n        float3 _7411 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7411;\n        if (dot(_7411, _7411) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7422 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_7422.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7422.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7422.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7426 = t_1;\n        float3 _7427 = normalize(_7426);\n        t_1 = _7427;\n        float3 _7436 = cross(n, _7427) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _16593 = normalize((t_1 * s.hair_flow.x) + (_7436 * s.hair_flow.y));\n        }\n        else\n        {\n            _16593 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7436 * sin(s.anisotropy_rotation)));\n        }\n        _16591 = true;\n        _16592 = _7396;\n        _16594 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _16595 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _16596 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _16597 = clamp(s.hair_wrap, 0.0f, 1.0f) * _7396;\n        _16570 = true;\n    }\n    FaLayers _16626 = { _16570, _16571, _16572, _16573, _16574, _16575, _16576, _16577, i.world_normal, _16579, _16580, _16581, _16582, _16583, _16584, _16585, _16586, _16587, _16588, _16589, _16590, _16591, _16592, _16593, _16594, _16595, _16596, _16597 };\n    return _16626;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_976_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _6156 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _6156;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_976_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6808 = (1.0f - _976_fa_rpa_tile.w) - _976_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6813 = _976_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6808 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6813)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _976_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6808;\n            }\n        }\n        else\n        {\n            amb = _976_fa_ambient.xyz * _6808;\n        }\n    }\n    bool _6863 = _976_fa_rpa_tile.w > 0.0f;\n    if (_6863)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _976_fa_rpa_tile.xy;\n            float param_4 = _976_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _976_fa_rpa_tile.w);\n        }\n    }\n    bool _6894 = _976_fa_rpb_tile.w > 0.0f;\n    if (_6894)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _976_fa_rpb_tile.xy;\n            float param_7 = _976_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _976_fa_rpb_tile.w);\n        }\n    }\n    if ((_6813 || _6863) || _6894)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _12377 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _12382 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _12387 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _12392 = fa_light_texel(param_3);\n    bool _12395 = _12392.z < 0.5f;\n    bool _12403;\n    if (!_12395)\n    {\n        _12403 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _12403 = _12395;\n    }\n    if (_12403)\n    {\n        return 0.0f.xxx;\n    }\n    float _12410 = max(_12377.w, 9.9999997473787516355514526367188e-05f);\n    float3 _12413 = _12382.xyz;\n    float3 _12417 = _12377.xyz;\n    float3 _12421 = (fa_world_pos - _12417) / _12410.xxx;\n    float3 _12430 = min(_12421 + 0.5f.xxx, (_12413 - 0.5f.xxx) - _12421);\n    float _12439 = min(_12430.x, min(_12430.y, _12430.z));\n    if (!(_12439 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _12454 = _12413 - 1.0f.xxx;\n    float3 _12455 = clamp(_12421, 0.0f.xxx, _12454);\n    float3 _12463 = min(floor(_12455), max(_12413 - 2.0f.xxx, 0.0f.xxx));\n    float3 _12467 = _12455 - _12463;\n    float3 _12478 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _12410));\n    int _12483 = int(_12387.y + 0.5f);\n    float _12488 = 0.3257350027561187744140625f * n.y;\n    float _12492 = 0.3257350027561187744140625f * n.z;\n    float _12496 = 0.3257350027561187744140625f * n.x;\n    float _12503 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _12510 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _12519 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _12526 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _12539 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _12546 = 8 + int(_12392.w);\n    float _12573;\n    float _12586;\n    float _12600;\n    for (int k = 0; k < _12546; k++)\n    {\n        float _12559 = float(k & 1);\n        float _12563 = float((k >> 1) & 1);\n        float _12567 = float((k >> 2) & 1);\n        if (_12559 > 0.5f)\n        {\n            _12573 = _12467.x;\n        }\n        else\n        {\n            _12573 = 1.0f - _12467.x;\n        }\n        if (_12563 > 0.5f)\n        {\n            _12586 = _12467.y;\n        }\n        else\n        {\n            _12586 = 1.0f - _12467.y;\n        }\n        if (_12567 > 0.5f)\n        {\n            _12600 = _12467.z;\n        }\n        else\n        {\n            _12600 = 1.0f - _12467.z;\n        }\n        float _12610 = (_12573 * _12586) * _12600;\n        if (!(_12610 > 0.0f))\n        {\n            continue;\n        }\n        float3 _12623 = min(_12463 + float3(_12559, _12563, _12567), _12454);\n        int _12643 = int(((_12387.x + _12623.x) + (_12382.x * (_12623.y + (_12382.y * _12623.z)))) + 0.5f);\n        float2 _12657 = float2(float(_12643 % _12483) * 10.0f, 1024.0f + (float(_12643 / _12483) * 11.0f));\n        float2 param_4 = _12657 + float2(9.5f, 10.5f);\n        float4 _12665 = fa_gi_fetch(param_4);\n        bool _12668 = _12665.y < 0.5f;\n        bool _12677;\n        if (!_12668)\n        {\n            _12677 = _12665.x > _12392.y;\n        }\n        else\n        {\n            _12677 = _12668;\n        }\n        if (_12677)\n        {\n            continue;\n        }\n        float3 _12689 = _12478 - (_12417 + (_12623 * _12410));\n        float _12692 = length(_12689);\n        float3 _12698 = _12689 / max(_12692, 9.9999997473787516355514526367188e-05f).xxx;\n        float _12708 = max(9.9999997473787516355514526367188e-05f, (dot(-_12698, n) + 1.0f) * 0.5f);\n        float w = _12610 * (_12708 * _12708);\n        float3 param_5 = _12698;\n        float2 param_6 = (_12657 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _12727 = fa_gi_fetch(param_6);\n        float _12734 = _12692 / max(_12387.z, 9.9999997473787516355514526367188e-05f);\n        float _12737 = _12727.x;\n        if (_12734 > _12737)\n        {\n            float _12750 = max(_12727.y - (_12737 * _12737), 0.0f);\n            float _12755 = _12734 - _12737;\n            float _12764 = _12750 / max(_12750 + (_12755 * _12755), 9.9999999600419720025001879548654e-13f);\n            w *= ((_12764 * _12764) * _12764);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _12657 + float2(0.5f, 10.5f);\n        float2 param_8 = _12657 + float2(1.5f, 10.5f);\n        float2 param_9 = _12657 + float2(2.5f, 10.5f);\n        float2 param_10 = _12657 + float2(3.5f, 10.5f);\n        float2 param_11 = _12657 + float2(4.5f, 10.5f);\n        float2 param_12 = _12657 + float2(5.5f, 10.5f);\n        float2 param_13 = _12657 + float2(6.5f, 10.5f);\n        float2 param_14 = _12657 + float2(7.5f, 10.5f);\n        float2 param_15 = _12657 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _12488)) + (fa_gi_fetch(param_9).xyz * _12492)) + (fa_gi_fetch(param_10).xyz * _12496)) + (fa_gi_fetch(param_11).xyz * _12503)) + (fa_gi_fetch(param_12).xyz * _12510)) + (fa_gi_fetch(param_13).xyz * _12519)) + (fa_gi_fetch(param_14).xyz * _12526)) + (fa_gi_fetch(param_15).xyz * _12539)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_12439 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _12888;\n    if (_976_fa_gi.z > 0.5f)\n    {\n        _12888 = _12392.x;\n    }\n    else\n    {\n        _12888 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_12387.w * _12888);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _12908 = _976_fa_stereo_px.x > 0.0f;\n    bool _12916;\n    if (_12908)\n    {\n        _12916 = gl_FragCoord.x >= _976_fa_stereo_px.x;\n    }\n    else\n    {\n        _12916 = _12908;\n    }\n    float4 _12917;\n    if (_12916)\n    {\n        _12917 = _976_fa_camera_pos_r;\n    }\n    else\n    {\n        _12917 = _976_fa_camera_pos;\n    }\n    float3 _12929 = normalize(_12917.xyz - fa_world_pos);\n    int _12934 = int(_976_fa_gi.x + 0.5f);\n    int _12939 = int(_976_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _12939) && (k < 8); k++)\n    {\n        int param = _12934 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _12929;\n        float3 _12964 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _12969 = param_3 * left;\n        acc += (_12964 * _12969);\n        left -= _12969;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _14282 = 1.0f - fa_pv_cover;\n    float left = _14282;\n    if ((_976_fa_gi.y > 0.5f) && (_14282 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _14297 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _14297;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_976_fa_gi_px.x > 0.5f)\n    {\n        float4 _14338 = float4(fa_world_pos, 1.0f);\n        float2 _14357 = float2(dot(_976_fa_ct_vpx, _14338), dot(_976_fa_ct_vpy, _14338)) / max(dot(_976_fa_ct_vpw, _14338), 9.9999997473787516355514526367188e-05f).xx;\n        float _14366;\n        if (_976_fa_ct_a.y > 0.5f)\n        {\n            _14366 = (_14357.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _14366 = 0.5f - (_14357.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_14357.x * 0.5f) + 0.5f, _14366) * _976_fa_ct_a.zw), int2(0, 0), int2(_976_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_976_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _976_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_976_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_976_fa_cl_info.x) + int(_976_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_976_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8982;\n    if (fa_lm.z > 0.5f)\n    {\n        _8982 = 0.0f;\n    }\n    else\n    {\n        _8982 = (1.0f - clamp(_976_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _8998 = _976_fa_gi_px.y > 0.5f;\n    if ((_8982 >= 1.0f) && (!_8998))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _9013 = fa_light_texel(param_1);\n    bool _9028;\n    if (_8998)\n    {\n        _9028 = (int(_9013.y + 0.5f) & (int(_976_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _9028 = _8998;\n    }\n    if (_9028)\n    {\n        return 0.0f;\n    }\n    bool _9033 = _8982 < 1.0f;\n    bool _9039;\n    if (_9033)\n    {\n        _9039 = _9013.w > 0.5f;\n    }\n    else\n    {\n        _9039 = _9033;\n    }\n    return _9039 ? _8982 : 1.0f;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _9301 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _9307;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _9307 = normalize(_9301);\n    }\n    else\n    {\n        _9307 = normalize(_9301 - world_pos);\n    }\n    float3 _9322;\n    if (dot(gn, _9307) < 0.0f)\n    {\n        _9322 = -gn;\n    }\n    else\n    {\n        _9322 = gn;\n    }\n    return _9322;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _1044_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _1044_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1163 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1176 = (c - (ru * hx)) - p;\n        float3 _1182 = ru * (2.0f * hx);\n        float _1188 = max(dot(_1182, _1182), 9.9999999392252902907785028219223e-09f);\n        float _1192 = dot(_1176, _1182);\n        float t = clamp((-_1192) / _1188, 0.0f, 1.0f);\n        if (_1163)\n        {\n            float _1207 = dot(r, _1182);\n            float _1213 = _1188 - (_1207 * _1207);\n            if (abs(_1213) > (9.9999997473787516355514526367188e-06f * _1188))\n            {\n                t = clamp(((dot(r, _1176) * _1207) - _1192) / _1213, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1176) + (_1182 * t);\n    }\n    float3 q = p;\n    float _1245 = dot(r, axis);\n    bool _1253;\n    if (_1163)\n    {\n        _1253 = abs(_1245) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1253 = _1163;\n    }\n    if (_1253)\n    {\n        float _1263 = dot(c - p, axis) / _1245;\n        if (_1263 > 0.0f)\n        {\n            q = p + (r * _1263);\n        }\n    }\n    float3 _1276 = q - c;\n    float2 xy = float2(dot(_1276, ru), dot(_1276, uu));\n    if (shape > 0.5f)\n    {\n        float _1291 = length(xy);\n        if (_1291 > hx)\n        {\n            xy *= (hx / _1291);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _849 = abs(d);\n    float _851 = _849.x;\n    float _853 = _849.y;\n    bool _854 = _851 >= _853;\n    bool _862;\n    if (_854)\n    {\n        _862 = _851 >= _849.z;\n    }\n    else\n    {\n        _862 = _854;\n    }\n    int _863;\n    if (_862)\n    {\n        _863 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _876;\n        if (_853 >= _849.z)\n        {\n            _876 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _876 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _863 = _876;\n    }\n    return _863;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _1082 = dot(d, right);\n    float _1086 = dot(d, up);\n    float _1097;\n    if (((_1082 * _1082) + (_1086 * _1086)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _1097 = atan2(_1086, _1082) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _1097 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_1097 - floor(_1097)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1329 = fa_light_base(param);\n    bool _1333 = _976_fa_ambient.w > 4.5f;\n    int param_1 = _1329;\n    float4 _1337 = fa_light_texel(param_1);\n    int param_2 = _1329 + 1;\n    float4 _1342 = fa_light_texel(param_2);\n    float _1345 = _1342.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1355 = _1333 && (_1345 > 2.5f);\n    fa_light_is_area = _1355;\n    bool _1357 = _1345 < 0.5f;\n    float3 l;\n    if (_1357)\n    {\n        l = normalize(_1337.xyz);\n        if (_1333)\n        {\n            int param_3 = _1329 + 6;\n            float4 _1371 = fa_light_texel(param_3);\n            if (_1371.z > 0.5f)\n            {\n                int param_4 = _1329 + 4;\n                float4 _1381 = fa_light_texel(param_4);\n                int param_5 = _1329 + 5;\n                float4 _1386 = fa_light_texel(param_5);\n                float2 param_6 = _1371.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1381.xyz) * _1381.w, (-dot(world_pos, _1386.xyz)) * _1386.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1416 = _1337.xyz;\n        float3 _1418 = _1416 - world_pos;\n        float3 to_light = _1418;\n        float _1421 = length(_1418);\n        float reach = _1421;\n        bool front = true;\n        if (_1355)\n        {\n            int param_8 = _1329 + 7;\n            reach = max(_1421 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1329 + 4;\n            float4 _1445 = fa_light_texel(param_9);\n            int param_10 = _1329 + 5;\n            float4 _1450 = fa_light_texel(param_10);\n            int param_11 = _1329 + 6;\n            float4 _1455 = fa_light_texel(param_11);\n            float _1456 = _1455.w;\n            int param_12 = _1329 + 2;\n            float3 _1463 = normalize(fa_light_texel(param_12).xyz);\n            bool _1465 = _1456 > 1.5f;\n            bool _1473;\n            if (!_1465)\n            {\n                _1473 = dot(_1463, to_light) < 0.0f;\n            }\n            else\n            {\n                _1473 = _1465;\n            }\n            front = _1473;\n            float3 r = 0.0f.xxx;\n            bool _1479 = _976_fa_stereo_px.x > 0.0f;\n            bool _1490;\n            if (_1479)\n            {\n                _1490 = gl_FragCoord.x >= _976_fa_stereo_px.x;\n            }\n            else\n            {\n                _1490 = _1479;\n            }\n            float4 _1491;\n            if (_1490)\n            {\n                _1491 = _976_fa_camera_pos_r;\n            }\n            else\n            {\n                _1491 = _976_fa_camera_pos;\n            }\n            float3 _1504 = _1491.xyz - world_pos;\n            bool _1508 = dot(n, n) > 0.5f;\n            bool _1516;\n            if (_1508)\n            {\n                _1516 = dot(_1504, _1504) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1516 = _1508;\n            }\n            if (_1516)\n            {\n                r = reflect(-normalize(_1504), normalize(n));\n            }\n            float3 param_13 = _1416;\n            float3 param_14 = _1463;\n            float3 param_15 = _1445.xyz;\n            float3 param_16 = _1450.xyz;\n            float param_17 = _1445.w;\n            float param_18 = _1450.w;\n            float param_19 = _1456;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1552 = length(to_light);\n        dist = _1552;\n        l = to_light / max(_1552, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1566 = reach / max(_1337.w, 0.001000000047497451305389404296875f);\n        float _1572 = clamp(1.0f - (_1566 * _1566), 0.0f, 1.0f);\n        float _1574;\n        if (front)\n        {\n            _1574 = _1572 * _1572;\n        }\n        else\n        {\n            _1574 = 0.0f;\n        }\n        atten = _1574;\n        bool _1585 = _1345 < 2.5f;\n        if ((_1345 > 1.5f) && _1585)\n        {\n            int param_22 = _1329 + 2;\n            float4 _1593 = fa_light_texel(param_22);\n            float _1603 = _1593.w;\n            int param_23 = _1329 + 3;\n            float4 _1608 = fa_light_texel(param_23);\n            float _1609 = _1608.x;\n            float cos_inner = _1609;\n            if (_1609 > 1.5f)\n            {\n                cos_inner = lerp(_1603, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1603, cos_inner, dot(-l, normalize(_1593.xyz)));\n        }\n        if (_1333 && (_1345 < 1.5f))\n        {\n            int param_24 = _1329 + 6;\n            float4 _1633 = fa_light_texel(param_24);\n            if (_1633.z > 0.5f)\n            {\n                float3 _1641 = -to_light;\n                int param_25 = _1329 + 4;\n                int param_26 = _1329 + 5;\n                float3 _1655 = fa_light_texel(param_25).xyz;\n                float3 _1659 = fa_light_texel(param_26).xyz;\n                float3 _1668 = float3(dot(_1641, _1655), dot(_1641, _1659), dot(_1641, cross(_1655, _1659)));\n                float3 param_27 = _1668;\n                int _1672 = fa_cube_face(param_27);\n                int param_28 = _1672;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1699 = float2(dot(_1668, cross(param_29, param_30)), dot(_1668, param_30)) / max(dot(_1668, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1703 = _1672 / 3;\n                float2 param_31 = _1633.xy + (float2(float(_1672 - (_1703 * 3)), float(_1703)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1699.x), 0.5f - (0.5f * _1699.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1329 + 7;\n            float4 _1733 = fa_light_texel(param_33);\n            if (_1733.z > 0.5f)\n            {\n                int param_34 = _1329 + 2;\n                int param_35 = _1329 + 4;\n                int param_36 = _1329 + 5;\n                float2 param_37 = _1733.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1333 && _1585)\n            {\n                int param_42 = _1329 + 6;\n                float4 _1780 = fa_light_texel(param_42);\n                int param_43 = _1329 + 7;\n                float4 _1785 = fa_light_texel(param_43);\n                bool _1788 = _1780.z > 0.5f;\n                bool _1795;\n                if (!_1788)\n                {\n                    _1795 = _1785.z > 0.5f;\n                }\n                else\n                {\n                    _1795 = _1788;\n                }\n                if (_1795)\n                {\n                    int param_44 = _1329 + 2;\n                    float4 _1802 = fa_light_texel(param_44);\n                    float3 _1806 = normalize(_1802.xyz);\n                    int param_45 = _1329 + 4;\n                    float4 _1811 = fa_light_texel(param_45);\n                    int param_46 = _1329 + 5;\n                    float4 _1816 = fa_light_texel(param_46);\n                    if (_1788)\n                    {\n                        float3 _1824 = -to_light;\n                        float _1831 = _1802.w;\n                        float _1847 = 0.5f / max(dot(_1824, _1806) * (sqrt(max(1.0f - (_1831 * _1831), 0.0f)) / max(_1831, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1780.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1824, _1811.xyz) * _1847), 0.5f - (dot(_1824, _1816.xyz) * _1847));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1785.z > 0.5f)\n                    {\n                        float2 param_49 = _1785.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1806;\n                        float3 param_52 = _1811.xyz;\n                        float3 param_53 = _1816.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _16558 = _1342.xyz * atten;\n    if (_1333)\n    {\n        _16558 *= fa_light_tint;\n    }\n    int _1916;\n    if (_1357)\n    {\n        _1916 = 0;\n    }\n    else\n    {\n        _1916 = ((_1345 > 1.5f) && (_1345 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _16569 = { l, _16558, atten, 1.0f, dist, _1916 };\n    return _16569;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2660;\n    if (i == 0)\n    {\n        _2660 = _2672_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2678;\n        if (i == 1)\n        {\n            _2678 = _2672_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2686;\n            if (i == 2)\n            {\n                _2686 = _2672_fa_shadow_split.z;\n            }\n            else\n            {\n                _2686 = _2672_fa_shadow_split.w;\n            }\n            _2678 = _2686;\n        }\n        _2660 = _2678;\n    }\n    return _2660;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2672_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3128 = fa_vsm_texel(param);\n    int _3131 = entry & 3;\n    float _3134;\n    if (_3131 == 0)\n    {\n        _3134 = _3128.x;\n    }\n    else\n    {\n        float _3142;\n        if (_3131 == 1)\n        {\n            _3142 = _3128.y;\n        }\n        else\n        {\n            float _3150;\n            if (_3131 == 2)\n            {\n                _3150 = _3128.z;\n            }\n            else\n            {\n                _3150 = _3128.w;\n            }\n            _3142 = _3150;\n        }\n        _3134 = _3142;\n    }\n    return _3134;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3177 = 0.125f * exp2(float(level));\n    float _3183 = exp2(float(got - level));\n    float _3206 = _3177 * _3183;\n    return float4(_2672_fa_vsm_win[got].xy + (floor((page + floor(((_2672_fa_vsm_win[level].xy - _2672_fa_vsm_win[got].xy) / _3177.xx) + 0.5f.xx)) / _3183.xx) * _3206), _3206, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3225 = 0.125f * exp2(float(level));\n    float2 _3234 = floor((at - _2672_fa_vsm_win[level].xy) / _3225.xx);\n    float _3236 = _3234.x;\n    bool _3237 = _3236 < 0.0f;\n    bool _3244;\n    if (!_3237)\n    {\n        _3244 = _3234.y < 0.0f;\n    }\n    else\n    {\n        _3244 = _3237;\n    }\n    bool _3251;\n    if (!_3244)\n    {\n        _3251 = _3236 >= 64.0f;\n    }\n    else\n    {\n        _3251 = _3244;\n    }\n    bool _3258;\n    if (!_3251)\n    {\n        _3258 = _3234.y >= 64.0f;\n    }\n    else\n    {\n        _3258 = _3251;\n    }\n    if (_3258)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3274 = (int2(_2672_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3234)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3274.y * 64) + _3274.x;\n    float _3286 = fa_vsm_entry(param, param_1);\n    if (_3286 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3298 = (int(_3286 + 0.5f) >> 14) & 15;\n    if (_3298 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3298;\n        float2 param_4 = _3234;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3286);\n    }\n    return float4(_2672_fa_vsm_win[level].xy + (_3234 * _3225), _3225, _3286);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3335 = int(found.w + 0.5f);\n    int _3343 = (_3335 & 16383) - 1;\n    int _3349 = int(_2672_fa_vsm_az.w + 0.5f);\n    float _3353 = found.z * 0.0078125f;\n    float _3358;\n    if (_2672_fa_shadow_bias.y > 0.0f)\n    {\n        _3358 = _2672_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3358 = found.z * 0.01171875f;\n    }\n    float _3371 = _3358 * b.z;\n    int _3397 = _3343 / _3349;\n    float2 _3408 = float2(float(_3343 - (_3397 * _3349)), float(_3397)) * 136.0f;\n    uv = ((_3408 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3371)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2672_fa_vsm_atlas.xy;\n    rect = float4((_3408 + 0.5f.xx) / _2672_fa_vsm_atlas.xy, (_3408 + 135.5f.xx) / _2672_fa_vsm_atlas.xy);\n    float _3442 = max(_2672_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3447;\n    if (_2672_fa_shadow_bias.x > 0.0f)\n    {\n        _3447 = _2672_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3447 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3371)) - _2672_fa_vsm_ax.w) * _2672_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3447 * (1.0f + (0.5f * b.w))) / _3442), _3353, _3442, ((_3353 * min(b.w, 3.0f)) * 0.5f) / _3442);\n    fa_vsm_fresh = float(_3335 >> 18);\n    return (_3335 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2975 = max(_2672_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2980 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2986 = sqrt(1.0f - (_2980 * _2980));\n    float _2994 = min(_2986 / max(_2980, 0.20000000298023223876953125f), 4.0f);\n    float _2999;\n    if (_2672_fa_shadow_bias.y > 0.0f)\n    {\n        _2999 = _2672_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2999 = 1.5f * _2672_fa_shadow_info[ci].x;\n    }\n    float4 _3024 = mul(float4(world + (n * (_2999 * _2986)), 1.0f), _2672_fa_shadow_mat[ci]);\n    rect = _2672_fa_shadow_rect[ci];\n    uv = _3024.xy;\n    z = 0.0f.xxxx;\n    float _3032 = _3024.x;\n    bool _3035 = _3032 < rect.x;\n    bool _3044;\n    if (!_3035)\n    {\n        _3044 = _3032 > rect.z;\n    }\n    else\n    {\n        _3044 = _3035;\n    }\n    bool _3053;\n    if (!_3044)\n    {\n        _3053 = _3024.y < rect.y;\n    }\n    else\n    {\n        _3053 = _3044;\n    }\n    bool _3062;\n    if (!_3053)\n    {\n        _3062 = _3024.y > rect.w;\n    }\n    else\n    {\n        _3062 = _3053;\n    }\n    bool _3069;\n    if (!_3062)\n    {\n        _3069 = _3024.z > 1.0f;\n    }\n    else\n    {\n        _3069 = _3062;\n    }\n    if (_3069)\n    {\n        return false;\n    }\n    float _3078;\n    if (_2672_fa_shadow_bias.x > 0.0f)\n    {\n        _3078 = _2672_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3078 = 1.5f * _2672_fa_shadow_info[ci].x;\n    }\n    z = float4(_3024.z - ((_3078 * (1.0f + (0.5f * _2994))) / _2975), _2672_fa_shadow_info[ci].x, _2975, ((_2672_fa_shadow_info[ci].x * min(_2994, 3.0f)) * 0.5f) / _2975);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2719 = fa_shadow_depth(param, param_1);\n    float _2723;\n    if (conv.x < 0.5f)\n    {\n        _2723 = _2719;\n    }\n    else\n    {\n        _2723 = (conv.y * conv.z) / (conv.z - (_2719 * (conv.z - conv.y)));\n    }\n    return _2723;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2621;\n    if (gl_FragCoord.x >= _976_fa_stereo_px.x)\n    {\n        _2621 = _976_fa_stereo_px.x;\n    }\n    else\n    {\n        _2621 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2621, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2769 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2775 = float2(cos(_2769), sin(_2769));\n    float2 dir = _2775;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2784;\n        if (k < 0.0f)\n        {\n            _2784 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2784 = k;\n        }\n        float _2806 = clamp((_2784 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2824 = sqrt((float(i) + 0.5f) * 0.0625f) * _2806;\n            float2 param_3 = uv + (dir * (_2672_fa_shadow_bias.zw * _2824));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2838 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2838 < (zr - (_2824 * plane)))\n            {\n                sum += _2838;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2866 = sum / cnt;\n        float _2876;\n        if (k < 0.0f)\n        {\n            _2876 = (-k) / max(_2866, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2876 = k;\n        }\n        fa_shadow_want = ((max(zr - _2866, 0.0f) * unit) * _2876) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2775;\n    }\n    float lit = 0.0f;\n    int _2910 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2910; i_1++)\n    {\n        float _2929 = sqrt((float(i_1) + 0.5f) / float(_2910)) * radius;\n        float2 param_7 = uv + (dir * (_2672_fa_shadow_bias.zw * _2929));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2929 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2910);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_976_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4431 = int(_2672_fa_shadow_cfg.x + 0.5f);\n    if (_4431 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4440 = _2672_fa_shadow_lcfg.y > 0.5f;\n    float _4450 = dot(world - _2672_fa_shadow_eye.xyz, _2672_fa_shadow_fwd.xyz);\n    float _4453;\n    if (_4440)\n    {\n        _4453 = _2672_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4431 - 1;\n        _4453 = fa_shadow_split_at(param);\n    }\n    if (_4450 > _4453)\n    {\n        return 1.0f;\n    }\n    int _4475 = int(_2672_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4440)\n    {\n        int _4492 = int(_2672_fa_vsm_sel.w + 0.5f);\n        float _4507 = log2(max(((_2672_fa_vsm_sel.x * _4450) + _2672_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2672_fa_vsm_sel.z;\n        int _4512 = clamp(int(floor(_4507)), 0, _4492);\n        own = _4512;\n        if (((_2672_fa_shadow_cfg.y > 0.0f) && (_4507 > 0.0f)) && (_4512 < _4492))\n        {\n            t = clamp((frac(_4507) - (1.0f - _2672_fa_shadow_cfg.y)) / _2672_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4537 = (_4475 == 2) && (own < _4492);\n        wide = _4537;\n        int _4539;\n        if (_4537)\n        {\n            _4539 = min((own + 2), _4492);\n        }\n        else\n        {\n            _4539 = own;\n        }\n        m = _4539;\n        end = _4492 + 1;\n        tries = _4492 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4555 = _4431 > 1;\n        bool _4562;\n        if (_4555)\n        {\n            _4562 = _4450 > _2672_fa_shadow_split.x;\n        }\n        else\n        {\n            _4562 = _4555;\n        }\n        if (_4562)\n        {\n            m = 1;\n        }\n        bool _4566 = _4431 > 2;\n        bool _4573;\n        if (_4566)\n        {\n            _4573 = _4450 > _2672_fa_shadow_split.y;\n        }\n        else\n        {\n            _4573 = _4566;\n        }\n        if (_4573)\n        {\n            m = 2;\n        }\n        bool _4577 = _4431 > 3;\n        bool _4584;\n        if (_4577)\n        {\n            _4584 = _4450 > _2672_fa_shadow_split.z;\n        }\n        else\n        {\n            _4584 = _4577;\n        }\n        if (_4584)\n        {\n            m = 3;\n        }\n        int _4588 = min(_4431, 4);\n        end = _4588;\n        tries = _4588;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4440)\n    {\n        pa = float4(dot(world, _2672_fa_vsm_ax.xyz), dot(world, _2672_fa_vsm_ay.xyz), dot(n, _2672_fa_vsm_ax.xyz), dot(n, _2672_fa_vsm_ay.xyz));\n        float _4624 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4630 = sqrt(1.0f - (_4624 * _4624));\n        pb = float4(dot(world, _2672_fa_vsm_az.xyz), dot(n, _2672_fa_vsm_az.xyz), _4630, min(_4630 / max(_4624, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4723;\n    int _4794;\n    float _4822;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4440)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4677 = fa_vsm_page_at(param_1, param_2);\n            float _4679 = _4677.w;\n            bool _4680 = _4679 >= 0.0f;\n            has = _4680;\n            none = (_4679 > (-1.5f)) && (!_4680);\n            if (_4680)\n            {\n                float4 param_3 = _4677;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4700 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4700;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4716 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4716;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4723 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4723 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4475;\n            float param_25 = _2672_fa_shadow_cfg.w;\n            float param_26 = _4723;\n            float _4765 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4765;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4794 = end;\n            }\n            else\n            {\n                _4794 = m + 1;\n            }\n            m = _4794;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4440)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2672_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4822 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4822 = _2672_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4841 = _2672_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4822, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4450 - (fa_shadow_split_at(param_29) - _4841)) / _4841, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4440)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4440)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4890 = max(_2672_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2672_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4450 - (_2672_fa_shadow_split.x - _4890)) / _4890, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4911;\n        if ((found + 1) < _4431)\n        {\n            _4911 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4911 = 1.0f;\n        }\n        s = lerp(s, _4911, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5101 = _976_fa_ct_b.y > 0.5f;\n    bool _5107;\n    if (_5101)\n    {\n        _5107 = _976_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5107 = _5101;\n    }\n    if (_5107)\n    {\n        float _5121 = dot(_976_fa_ct_fwd.xyz, fa_world_pos) + _976_fa_ct_fwd.w;\n        float4 _5129 = float4(fa_world_pos, 1.0f);\n        float _5135 = dot(_976_fa_ct_vpw, _5129);\n        if (_5135 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5154 = float2(dot(_976_fa_ct_vpx, _5129), dot(_976_fa_ct_vpy, _5129)) / _5135.xx;\n            float _5159 = (_5154.x * 0.5f) + 0.5f;\n            float _5163;\n            if (_976_fa_ct_a.y > 0.5f)\n            {\n                _5163 = (_5154.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5163 = 0.5f - (_5154.y * 0.5f);\n            }\n            bool _5179 = _5159 >= 0.0f;\n            bool _5185;\n            if (_5179)\n            {\n                _5185 = _5159 < 1.0f;\n            }\n            else\n            {\n                _5185 = _5179;\n            }\n            bool _5191;\n            if (_5185)\n            {\n                _5191 = _5163 >= 0.0f;\n            }\n            else\n            {\n                _5191 = _5185;\n            }\n            bool _5197;\n            if (_5191)\n            {\n                _5197 = _5163 < 1.0f;\n            }\n            else\n            {\n                _5197 = _5191;\n            }\n            if (_5197)\n            {\n                int2 _5213 = clamp(int2(float2(_5159, _5163) * _976_fa_ct_a.zw), int2(0, 0), int2(_976_fa_ct_a.zw) - int2(1, 1));\n                float4 _5221 = fa_screen_tex.Load(int3(_5213, 0));\n                bool _5224 = _5221.w > 0.5f;\n                bool _5240;\n                if (_5224)\n                {\n                    _5240 = abs(_5121 - _5221.x) <= (((0.00200000009499490261077880859375f * _5121) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5240 = _5224;\n                }\n                if (_5240)\n                {\n                    rt_hit = true;\n                    rt_vis = _5221.y;\n                    if (_976_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _5260 = fa_screen_tex.Load(int3(_5213 + int2(int(_976_fa_ct_a.z), 0), 0));\n                        float _5261 = _5260.x;\n                        if (_5261 < 16777214.0f)\n                        {\n                            float param = _5261;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5274 = _976_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _5274)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5287 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5287;\n    }\n    if (rt_hit)\n    {\n        float _5292;\n        if (_5274)\n        {\n            _5292 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5292 = rt_vis;\n        }\n        return _5292;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5310 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5317 = fa_screen_tex.Load(int3(_5310, 0));\n    bool _5320 = _5317.w > 0.5f;\n    bool _5330;\n    if (_5320)\n    {\n        _5330 = abs(d - _5317.x) <= tol;\n    }\n    else\n    {\n        _5330 = _5320;\n    }\n    if (_5330)\n    {\n        best = min(best, mod(floor(_5317.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5310;\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3506 = int(face.y + 0.5f);\n    int _3517 = 32 >> _3506;\n    int _3520 = 32 >> ((want < _3506) ? _3506 : want);\n    int n = _3520;\n    float2 _3532 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3544 = int2(clamp(floor(_3532 * float(_3520)), 0.0f.xx, float(_3520 - 1).xx));\n    int2 page = _3544;\n    int _3562 = (((((_3517 * _3517) - (_3520 * _3520)) * 4) / 3) + (_3544.y * _3520)) + _3544.x;\n    int param = int(face.x + 0.5f) + (_3562 >> 2);\n    float4 _3572 = fa_light_texel(param);\n    int _3575 = _3562 & 3;\n    float _3579;\n    if (_3575 == 0)\n    {\n        _3579 = _3572.x;\n    }\n    else\n    {\n        float _3587;\n        if (_3575 == 1)\n        {\n            _3587 = _3572.y;\n        }\n        else\n        {\n            float _3595;\n            if (_3575 == 2)\n            {\n                _3595 = _3572.z;\n            }\n            else\n            {\n                _3595 = _3572.w;\n            }\n            _3587 = _3595;\n        }\n        _3579 = _3587;\n    }\n    if (_3579 < 0.5f)\n    {\n        return -1;\n    }\n    int _3614 = int(_3579 + 0.5f);\n    int _3618 = (_3614 >> 14) & 15;\n    int _3620 = 32 >> _3618;\n    n = _3620;\n    float _3623 = float(_3620);\n    page = int2(clamp(floor(_3532 * _3623), 0.0f.xx, float(_3620 - 1).xx));\n    int _3635 = (_3614 & 16383) - 1;\n    int _3640 = int(_2672_fa_vsm_az.w + 0.5f);\n    float _3651 = ((2.0f * face.z) * q.z) / (_3623 * 128.0f);\n    float _3656;\n    if (biases.y > 0.0f)\n    {\n        _3656 = biases.y;\n    }\n    else\n    {\n        _3656 = 1.5f * _3651;\n    }\n    float3 _3670 = q + (dq * _3656);\n    float _3678 = _3670.z;\n    int _3698 = _3635 / _3640;\n    float2 _3708 = float2(float(_3635 - (_3698 * _3640)), float(_3698)) * 136.0f;\n    uv = ((_3708 + 4.0f.xx) + clamp(((((_3670.xy / ((2.0f * face.z) * max(_3678, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2672_fa_vsm_atlas.xy;\n    rect = float4((_3708 + 0.5f.xx) / _2672_fa_vsm_atlas.xy, (_3708 + 135.5f.xx) / _2672_fa_vsm_atlas.xy);\n    float _3738;\n    if (biases.x > 0.0f)\n    {\n        _3738 = biases.x;\n    }\n    else\n    {\n        _3738 = 1.5f * _3651;\n    }\n    z = float4(_3678 - (_3738 * (1.0f + (0.5f * biases.z))), _3651, (_3651 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3614 >> 18);\n    return _3618;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3772 = _976_fa_pbr.z < 0.5f;\n    bool _3779;\n    if (!_3772)\n    {\n        _3779 = _2672_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3779 = _3772;\n    }\n    if (_3779)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2672_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3792 = fa_light_texel(param);\n    float _3793 = _3792.x;\n    if (_3793 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3802 = int(_3793 + 0.5f);\n    int param_1 = _3802;\n    float4 _3806 = fa_light_texel(param_1);\n    int param_2 = _3802 + 1;\n    float4 _3811 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3814 = _3806.y;\n    if (_3814 > 0.0f)\n    {\n        float _3831 = 1.0f - smoothstep(0.75f * _3814, _3814, length(world - _2672_fa_shadow_eye.xyz));\n        fade = _3831;\n        if (_3831 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3839 = _3806.x;\n    bool _3840 = _3839 > 2.5f;\n    int face = 0;\n    bool _3844 = _3839 > 3.5f;\n    bool _3856;\n    if (!_3844)\n    {\n        bool _3849 = !_3840;\n        bool _3855;\n        if (_3849)\n        {\n            _3855 = _3839 > 1.5f;\n        }\n        else\n        {\n            _3855 = _3849;\n        }\n        _3856 = _3855;\n    }\n    else\n    {\n        _3856 = _3844;\n    }\n    if (_3856)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3870 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3876 = sqrt(1.0f - (_3870 * _3870));\n    int _3881 = int(_3806.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3840)\n    {\n        int param_4 = _3802 + 2;\n        float4 _3900 = fa_light_texel(param_4);\n        int param_5 = (_3802 + 3) + face;\n        float4 _3907 = fa_light_texel(param_5);\n        if (_3907.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3918 = world - lpos;\n        float3 axis;\n        if (_3844)\n        {\n            int param_6 = face;\n            float3 param_7 = _3918;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3876;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3802 + 4;\n            float3 _3948 = fa_light_texel(param_12).xyz;\n            int param_13 = _3802 + 5;\n            float3 _3954 = fa_light_texel(param_13).xyz;\n            int param_14 = _3802 + 6;\n            float3 _3960 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3918, _3948), dot(_3918, _3954), dot(_3918, _3960));\n            float3 _3980 = float3(dot(n, _3948), dot(n, _3954), dot(n, _3960));\n            axis = _3980;\n            dq = _3980 * _3876;\n        }\n        planes = _3900.xy;\n        bool _3990 = q.z < _3900.x;\n        bool _3999;\n        if (!_3990)\n        {\n            _3999 = q.z > planes.y;\n        }\n        else\n        {\n            _3999 = _3990;\n        }\n        bool _4012;\n        if (!_3999)\n        {\n            _4012 = abs(q.x) > (_3900.w * q.z);\n        }\n        else\n        {\n            _4012 = _3999;\n        }\n        bool _4025;\n        if (!_4012)\n        {\n            _4025 = abs(q.y) > (_3900.w * q.z);\n        }\n        else\n        {\n            _4025 = _4012;\n        }\n        if (_4025)\n        {\n            return 1.0f;\n        }\n        float _4032 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3811.xy, min(sqrt(1.0f - (_4032 * _4032)) / max(abs(dot(n, _3918)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3907.xy, _3900.w, 0.0f);\n        int _4105 = clamp(int(floor(log2(max(max((_2672_fa_vsm_sel.x * dot(world - _2672_fa_shadow_eye.xyz, _2672_fa_shadow_fwd.xyz)) + _2672_fa_vsm_sel.y, 0.0f) / max(_3900.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3811.z)), int(_3907.z + 0.5f), 5);\n        own = _4105;\n        bool _4110 = (_3881 == 2) && (_4105 < 5);\n        wide = _4110;\n        tries = _4110 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4119 = (_3802 + 2) + (face * 6);\n        int param_15 = _4119;\n        int param_16 = _4119 + 1;\n        int param_17 = _4119 + 3;\n        float4 _4133 = fa_light_texel(param_17);\n        int param_18 = _4119 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4119 + 5;\n        float4 _4142 = fa_light_texel(param_19);\n        float _4154 = _4142.x * max(dot(_4133, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4171 = clamp(dot(n, _4133.xyz), -1.0f, 1.0f);\n        float _4190 = min(sqrt(1.0f - (_4171 * _4171)) / max(abs(dot(n, world - lpos)) / max(dot(_4133, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4193 = _3811.y;\n        float _4195;\n        if (_4193 > 0.0f)\n        {\n            _4195 = _4193;\n        }\n        else\n        {\n            _4195 = 1.5f * _4154;\n        }\n        float4 _4215 = float4(world + (n * (_4195 * _3876)), 1.0f);\n        float _4219 = dot(_4133, _4215);\n        if (_4219 < _4142.y)\n        {\n            return 1.0f;\n        }\n        float2 _4236 = float2(dot(fa_light_texel(param_15), _4215), dot(fa_light_texel(param_16), _4215)) / _4219.xx;\n        uv = _4236;\n        bool _4241 = _4236.x < rect.x;\n        bool _4250;\n        if (!_4241)\n        {\n            _4250 = uv.x > rect.z;\n        }\n        else\n        {\n            _4250 = _4241;\n        }\n        bool _4259;\n        if (!_4250)\n        {\n            _4259 = uv.y < rect.y;\n        }\n        else\n        {\n            _4259 = _4250;\n        }\n        bool _4268;\n        if (!_4259)\n        {\n            _4268 = uv.y > rect.w;\n        }\n        else\n        {\n            _4268 = _4259;\n        }\n        if (_4268)\n        {\n            return 1.0f;\n        }\n        float _4274 = _3811.x;\n        float _4276;\n        if (_4274 > 0.0f)\n        {\n            _4276 = _4274;\n        }\n        else\n        {\n            _4276 = 1.5f * _4154;\n        }\n        z = float4(_4219 - (_4276 * (1.0f + (0.5f * _4190))), _4154, (_4154 * min(_4190, 3.0f)) * 0.5f, 0.0f);\n        planes = _4142.yz;\n    }\n    float s = -1.0f;\n    int _4316;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4348;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3840)\n        {\n            if (wide)\n            {\n                _4316 = min((own + 2), 5);\n            }\n            else\n            {\n                _4316 = own;\n            }\n            int param_20 = _4316;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4337 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4337;\n            if (_4337 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4348 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4348 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3881;\n        float param_37 = _3806.w;\n        float param_38 = _4348;\n        float _4391 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4391 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4391;\n        if (_3840)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4411;\n    if (s < 0.0f)\n    {\n        _4411 = 1.0f;\n    }\n    else\n    {\n        _4411 = lerp(1.0f, s, fade);\n    }\n    return _4411;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5693 = _976_fa_ct_b.w > 0.5f;\n    bool _5699;\n    if (_5693)\n    {\n        _5699 = _976_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5699 = _5693;\n    }\n    bool _5705;\n    if (_5699)\n    {\n        _5705 = _2672_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5705 = _5699;\n    }\n    if (_5705)\n    {\n        int param = (int(_2672_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5717 = fa_light_texel(param);\n        float _5718 = _5717.z;\n        if (_5718 > 0.5f)\n        {\n            traced = true;\n            float _5731 = dot(_976_fa_ct_fwd.xyz, world) + _976_fa_ct_fwd.w;\n            float _5736 = fa_rt_slope;\n            float _5737 = ((0.00200000009499490261077880859375f * _5731) + 0.00999999977648258209228515625f) + _5736;\n            float4 _5743 = float4(world, 1.0f);\n            float _5748 = dot(_976_fa_ct_vpw, _5743);\n            if (_5748 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5765 = float2(dot(_976_fa_ct_vpx, _5743), dot(_976_fa_ct_vpy, _5743)) / _5748.xx;\n                float _5770 = (_5765.x * 0.5f) + 0.5f;\n                float _5774;\n                if (_976_fa_ct_a.y > 0.5f)\n                {\n                    _5774 = (_5765.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5774 = 0.5f - (_5765.y * 0.5f);\n                }\n                bool _5790 = _5770 >= 0.0f;\n                bool _5796;\n                if (_5790)\n                {\n                    _5796 = _5770 < 1.0f;\n                }\n                else\n                {\n                    _5796 = _5790;\n                }\n                bool _5802;\n                if (_5796)\n                {\n                    _5802 = _5774 >= 0.0f;\n                }\n                else\n                {\n                    _5802 = _5796;\n                }\n                bool _5808;\n                if (_5802)\n                {\n                    _5808 = _5774 < 1.0f;\n                }\n                else\n                {\n                    _5808 = _5802;\n                }\n                if (_5808)\n                {\n                    int2 _5815 = int2(_976_fa_ct_a.zw);\n                    int2 _5826 = clamp(int2(float2(_5770, _5774) * _976_fa_ct_a.zw), int2(0, 0), _5815 - int2(1, 1));\n                    bool _5829 = _5718 < 1.5f;\n                    float _5830;\n                    if (_5829)\n                    {\n                        _5830 = 1.0f;\n                    }\n                    else\n                    {\n                        _5830 = (_5718 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5844 = fa_screen_tex.Load(int3(_5826, 0));\n                    bool _5847 = _5844.w > 0.5f;\n                    bool _5857;\n                    if (_5847)\n                    {\n                        _5857 = abs(_5731 - _5844.x) <= _5737;\n                    }\n                    else\n                    {\n                        _5857 = _5847;\n                    }\n                    if (_5857)\n                    {\n                        best = mod(floor(_5844.z / _5830), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5826;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5826 + int2(-1, -1);\n                        int2 param_2 = _5815;\n                        float param_3 = _5731;\n                        float param_4 = _5737;\n                        float param_5 = _5830;\n                        float param_6 = best;\n                        float _5882 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5882;\n                        int2 param_7 = _5826 + int2(0, -1);\n                        int2 param_8 = _5815;\n                        float param_9 = _5731;\n                        float param_10 = _5737;\n                        float param_11 = _5830;\n                        float param_12 = _5882;\n                        float _5896 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5896;\n                        int2 param_13 = _5826 + int2(1, -1);\n                        int2 param_14 = _5815;\n                        float param_15 = _5731;\n                        float param_16 = _5737;\n                        float param_17 = _5830;\n                        float param_18 = _5896;\n                        float _5910 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5910;\n                        int2 param_19 = _5826 + int2(-1, 0);\n                        int2 param_20 = _5815;\n                        float param_21 = _5731;\n                        float param_22 = _5737;\n                        float param_23 = _5830;\n                        float param_24 = _5910;\n                        float _5924 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5924;\n                        int2 param_25 = _5826 + int2(1, 0);\n                        int2 param_26 = _5815;\n                        float param_27 = _5731;\n                        float param_28 = _5737;\n                        float param_29 = _5830;\n                        float param_30 = _5924;\n                        float _5938 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5938;\n                        int2 param_31 = _5826 + int2(-1, 1);\n                        int2 param_32 = _5815;\n                        float param_33 = _5731;\n                        float param_34 = _5737;\n                        float param_35 = _5830;\n                        float param_36 = _5938;\n                        float _5952 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5952;\n                        int2 param_37 = _5826 + int2(0, 1);\n                        int2 param_38 = _5815;\n                        float param_39 = _5731;\n                        float param_40 = _5737;\n                        float param_41 = _5830;\n                        float param_42 = _5952;\n                        float _5966 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5966;\n                        int2 param_43 = _5826 + int2(1, 1);\n                        int2 param_44 = _5815;\n                        float param_45 = _5731;\n                        float param_46 = _5737;\n                        float param_47 = _5830;\n                        float param_48 = _5966;\n                        float _5980 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5980;\n                    }\n                    if ((_976_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _5999 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_5815.x, 0), 0));\n                        float _6003;\n                        if (_5829)\n                        {\n                            _6003 = _5999.y;\n                        }\n                        else\n                        {\n                            float _6011;\n                            if (_5718 < 2.5f)\n                            {\n                                _6011 = _5999.z;\n                            }\n                            else\n                            {\n                                _6011 = _5999.w;\n                            }\n                            _6003 = _6011;\n                        }\n                        if (_6003 < 16777214.0f)\n                        {\n                            float param_49 = _6003;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _6030 = !traced;\n    bool _6037;\n    if (!_6030)\n    {\n        _6037 = _976_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _6037 = _6030;\n    }\n    if (_6037)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _6050 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _6050;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _8181 = _976_fa_ct_a.x < 0.5f;\n    bool _8188;\n    if (!_8181)\n    {\n        _8188 = _2672_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _8188 = _8181;\n    }\n    if (_8188)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2672_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _8201 = fa_light_texel(param);\n    float _8202 = _8201.y;\n    float len = _8202;\n    if (_8202 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _8212 = _976_fa_stereo_px.x > 0.0f;\n    bool _8220;\n    if (_8212)\n    {\n        _8220 = gl_FragCoord.x >= _976_fa_stereo_px.x;\n    }\n    else\n    {\n        _8220 = _8212;\n    }\n    float4 _8221;\n    if (_8220)\n    {\n        _8221 = _976_fa_camera_pos_r;\n    }\n    else\n    {\n        _8221 = _976_fa_camera_pos;\n    }\n    float _8232 = length(world - _8221.xyz);\n    float _8241 = 1.0f - smoothstep(0.5f * _976_fa_ct_b.x, _976_fa_ct_b.x, _8232);\n    if (_8241 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _8247 = len;\n    float _8250 = min(_8247, 0.89999997615814208984375f * dist);\n    len = _8250;\n    float _8255 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _8232);\n    float _8260 = _8255 + (0.5f * _8250);\n    float3 _8266 = world + (gn * _8255);\n    float _8268 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _8329;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8283 = (float(k) + _8268) * 0.083333335816860198974609375f;\n        float3 _8291 = _8266 + (l * (_8283 * len));\n        float4 _8297 = float4(_8291, 1.0f);\n        float _8302 = dot(_976_fa_ct_vpw, _8297);\n        if (_8302 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _8320 = float2(dot(_976_fa_ct_vpx, _8297), dot(_976_fa_ct_vpy, _8297)) / _8302.xx;\n        float _8324 = _8320.x * 0.5f;\n        float _8325 = _8324 + 0.5f;\n        if (_976_fa_ct_a.y > 0.5f)\n        {\n            _8329 = (_8320.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8329 = 0.5f - (_8320.y * 0.5f);\n        }\n        bool _8345 = _8325 < 0.0f;\n        bool _8352;\n        if (!_8345)\n        {\n            _8352 = _8325 >= 1.0f;\n        }\n        else\n        {\n            _8352 = _8345;\n        }\n        bool _8359;\n        if (!_8352)\n        {\n            _8359 = _8329 < 0.0f;\n        }\n        else\n        {\n            _8359 = _8352;\n        }\n        bool _8366;\n        if (!_8359)\n        {\n            _8366 = _8329 >= 1.0f;\n        }\n        else\n        {\n            _8366 = _8359;\n        }\n        if (_8366)\n        {\n            break;\n        }\n        float4 _8390 = fa_screen_tex.Load(int3(clamp(int2(float2(_8325, _8329) * _976_fa_ct_a.zw), int2(0, 0), int2(_976_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_8390.w < 0.5f)\n        {\n            continue;\n        }\n        float _8408 = (dot(_976_fa_ct_fwd.xyz, _8291) + _976_fa_ct_fwd.w) - _8390.x;\n        if ((_8408 > _8255) && (_8408 < _8260))\n        {\n            occ = max(occ, (1.0f - (_8283 * _8283)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_8325, 0.5f - _8324), min(_8329, 1.0f - _8329))));\n        }\n    }\n    return 1.0f - (occ * _8241);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _9106 = fa_baked_keep(param);\n    if (_9106 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _16639 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _16639;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _9132 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _16641 = _9132.color;\n    float _16642 = _9132.attenuation;\n    float _16643 = _9132.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _9136 = shadow_always || fa_light_is_area;\n    bool _9143;\n    if (!_9136)\n    {\n        _9143 = _2672_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _9143 = _9136;\n    }\n    bool _9152;\n    if (!_9143)\n    {\n        _9152 = dot(seen, _9132.direction) > 0.0f;\n    }\n    else\n    {\n        _9152 = _9143;\n    }\n    bool _9161;\n    if (!_9152)\n    {\n        _9161 = dot(coat, _9132.direction) > 0.0f;\n    }\n    else\n    {\n        _9161 = _9152;\n    }\n    bool _9168;\n    if (_9161)\n    {\n        _9168 = _9132.type == 0;\n    }\n    else\n    {\n        _9168 = _9161;\n    }\n    if (_9168 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _9132.direction;\n        float _9179 = fa_shadow_factor(param_5, param_6);\n        _16643 = _9179;\n        _16641 = (_16641 * _9179) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9196;\n        if (_9161)\n        {\n            _9196 = _9132.type != 0;\n        }\n        else\n        {\n            _9196 = _9161;\n        }\n        bool _9202;\n        if (_9196)\n        {\n            _9202 = _16642 > 0.0f;\n        }\n        else\n        {\n            _9202 = _9196;\n        }\n        if (_9202)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _9132.direction;\n            float _9221 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _16643 = _9221;\n            _16641 = (_16641 * _9221) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9240;\n    if (_9161)\n    {\n        _9240 = _976_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _9240 = _9161;\n    }\n    bool _9246;\n    if (_9240)\n    {\n        _9246 = _16642 > 0.0f;\n    }\n    else\n    {\n        _9246 = _9240;\n    }\n    if (_9246)\n    {\n        float _9253;\n        if (_9132.type == 0)\n        {\n            _9253 = 1000000000.0f;\n        }\n        else\n        {\n            _9253 = _9132._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _9132.direction;\n        float param_18 = _9253;\n        float _9271 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _16643 *= _9271;\n        _16641 *= _9271;\n    }\n    float _9284 = _16642;\n    float _9285 = _9284 * _9106;\n    _16642 = _9285;\n    float3 _9289 = _16641;\n    float3 _9290 = _9289 * _9106;\n    _16641 = _9290;\n    LightSample _16658 = { _9132.direction, _9290, _9285, _16643, _9132._distance, _9132.type };\n    return _16658;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _9361 = v - (n * dot(v, n));\n    float3 t = _9361;\n    float _9365 = dot(_9361, _9361);\n    float l2 = _9365;\n    if (_9365 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _9375;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _9375 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _9375 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _9375;\n        l2 = dot(_9375, _9375);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _9762;\n    if ((j == 0) || (j == 7))\n    {\n        _9762 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9772;\n        if ((j == 3) || (j == 4))\n        {\n            _9772 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9772 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9762 = _9772;\n    }\n    float _9793;\n    if ((j == 1) || (j == 2))\n    {\n        _9793 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9802;\n        if ((j == 5) || (j == 6))\n        {\n            _9802 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9802 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9793 = _9802;\n    }\n    return (pc + (ex * _9762)) + (ey * _9793);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _9410 = dot(a, a);\n    float _9414 = dot(b, b);\n    if ((_9410 < 1.0000000195414813782625560981111e-24f) || (_9414 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9428 = a * rsqrt(_9410);\n    float3 _9433 = b * rsqrt(_9414);\n    float _9437 = dot(_9428, _9433);\n    float _9440 = abs(_9437);\n    float g = (((((((((((0.0416471660137176513671875f * _9440) - 0.1924748718738555908203125f) * _9440) + 0.4179156124591827392578125f) * _9440) - 0.616057217121124267578125f) * _9440) + 0.777722418308258056640625f) * _9440) - 0.999542415142059326171875f) * _9440) + 1.570791721343994140625f;\n    if (_9437 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_9437 * _9437), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_9428, _9433) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _9497 = a.z > 0.0f;\n    bool _9501 = b.z > 0.0f;\n    if (_9497 && _9501)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9497 != _9501)\n        {\n            float3 _9536 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9536.z = 0.0f;\n            if (_9497)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9536;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9536;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _9536;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9536;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _9585 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9611 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9637 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9663 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _9585;\n    float3 param_1 = _9611;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9611;\n    float3 param_7 = _9637;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9637;\n    float3 param_13 = _9663;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9663;\n    float3 param_19 = _9585;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _9831 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _9849;\n    for (int k = 0; k < (2 * _9831); k++)\n    {\n        bool _9846 = k >= _9831;\n        if (_9846)\n        {\n            _9849 = k - _9831;\n        }\n        else\n        {\n            _9849 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9831 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9895 = 2 * _9849;\n            int param_4 = _9895 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9895 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9895 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _9932 = _9846.xxxx;\n        float4 param_16 = float4(_9932.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _9932.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _9932.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _9932.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9943 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9846)\n        {\n            float2 _16978 = sum;\n            _16978.y = _16978.y + _9943;\n            sum = _16978;\n        }\n        else\n        {\n            float2 _16981 = sum;\n            _16981.x = _16981.x + _9943;\n            sum = _16981;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9967 = fa_light_base(param);\n    int param_1 = _9967;\n    int param_2 = _9967 + 1;\n    int param_3 = _9967 + 2;\n    int param_4 = _9967 + 4;\n    float4 _9989 = fa_light_texel(param_4);\n    int param_5 = _9967 + 5;\n    float4 _9994 = fa_light_texel(param_5);\n    int param_6 = _9967 + 6;\n    float4 _9999 = fa_light_texel(param_6);\n    float _10000 = _9999.w;\n    float3 _10005 = fa_light_texel(param_1).xyz - world_pos;\n    bool _10007 = _10000 < 1.5f;\n    bool _10014;\n    if (_10007)\n    {\n        _10014 = dot(normalize(fa_light_texel(param_3).xyz), _10005) >= 0.0f;\n    }\n    else\n    {\n        _10014 = _10007;\n    }\n    if (_10014)\n    {\n        return 0.0f.xxx;\n    }\n    bool _10023 = (_10000 > 0.5f) && _10007;\n    float _10027 = _10023 ? 1.0539000034332275390625f : 1.0f;\n    float3 _10030 = _9989.xyz;\n    float _10032 = _9989.w;\n    float3 _10038 = _9994.xyz;\n    float _10040 = _9994.w;\n    float3 up = _10038 * (_10040 * _10027);\n    float _10046;\n    if (_10023)\n    {\n        _10046 = (3.1415927410125732421875f * _10032) * _10032;\n    }\n    else\n    {\n        _10046 = (4.0f * _10032) * _10040;\n    }\n    if (_10000 > 1.5f)\n    {\n        float3 _10072 = cross(_10030, -_10005);\n        float3 perp = _10072;\n        float _10076 = dot(_10072, _10072);\n        float3 _10079;\n        if (_10076 > 1.0000000133514319600180897396058e-10f)\n        {\n            _10079 = perp * rsqrt(_10076);\n        }\n        else\n        {\n            _10079 = _10038;\n        }\n        perp = _10079;\n        up = _10079 * _10040;\n    }\n    float _10100 = max(_10046, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _10110 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _10110;\n    float3 param_10 = n;\n    float3 param_11 = _10005;\n    float3 param_12 = _10110;\n    float3 param_13 = n;\n    float3 param_14 = _10030 * (_10032 * _10027);\n    float3 param_15 = _10110;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _10141 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _10141;\n    float2 param_21 = _10141 + float2(64.0f, 0.0f);\n    float4 _10151 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _10000;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _10163 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10163.x) + (((f0 * _10151.x) + ((f90.xxx - f0) * _10151.y)) * _10163.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_10005, _10005)) + _10100) / _10100) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7792 = 1.0f / alpha;\n    return ((2.0f + _7792) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _7792)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _7827 = max(dot(L.nc, l), 0.0f);\n    float _7833 = max(dot(L.nc, h), 0.0f);\n    float _7842 = ((_7833 * _7833) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _7842) * _7842)) * (0.5f / max(lerp((2.0f * _7827) * L.coat_ndv, _7827 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _7827)) * _7827;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _10200;\n    if (L.sheen_on)\n    {\n        _10200 = L.sheen_scale;\n    }\n    else\n    {\n        _10200 = 1.0f;\n    }\n    float3 result = base * (L.keep * _10200);\n    float3 _10213 = normalize(l + v);\n    int param = li;\n    float3 _10224 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10233 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10213), 0.0f);\n        float param_3 = _10233;\n        float param_4 = ndv;\n        result += ((L.sheen * _10224) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _10233)) * _10233) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _10213;\n        float param_8 = max(dot(v, _10213), 0.0f);\n        result += (_10224 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7695 = tdh / at;\n    float _7699 = bdh / ab;\n    float _7711 = ((_7695 * _7695) + (_7699 * _7699)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _7711) * _7711);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _7895 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _7899 = max(_7895 * 0.25f, 1.0f);\n    float _7921 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7925 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _7921) * pow(sqrt(max(1.0f - (_7921 * _7921), 0.0f)), _7895)) * (_7895 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _7925) * pow(sqrt(max(1.0f - (_7925 * _7925), 0.0f)), _7899)) * (_7899 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7972 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _7985 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8051 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _8051) * _8051);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_7985 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7972);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7985;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_7985 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7972, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _7972));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(int2 p, int2 size, float d)\n{\n    int2 _5351 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5358 = fa_screen_tex.Load(int3(_5351, 0));\n    float _5364 = abs(d - _5358.x);\n    if ((_5358.w > 0.5f) && (_5364 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5364;\n        fa_rt_many_px = _5351;\n    }\n}\n\nfloat3 fa_rt_many(float3 world, float3 diffuse_color, float3 spec_color)\n{\n    float4 _5381 = float4(world, 1.0f);\n    float2 _5400 = float2(dot(_976_fa_ct_vpx, _5381), dot(_976_fa_ct_vpy, _5381)) / max(dot(_976_fa_ct_vpw, _5381), 9.9999997473787516355514526367188e-05f).xx;\n    float _5409;\n    if (_976_fa_ct_a.y > 0.5f)\n    {\n        _5409 = (_5400.y * 0.5f) + 0.5f;\n    }\n    else\n    {\n        _5409 = 0.5f - (_5400.y * 0.5f);\n    }\n    int2 _5427 = int2(_976_fa_ct_a.zw);\n    int2 _5438 = clamp(int2(float2((_5400.x * 0.5f) + 0.5f, _5409) * _976_fa_ct_a.zw), int2(0, 0), _5427 - int2(1, 1));\n    float _5447 = dot(_976_fa_ct_fwd.xyz, world) + _976_fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    int2 param = _5438;\n    int2 param_1 = _5427;\n    float param_2 = _5447;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625f + (0.0040000001899898052215576171875f * _5447)))\n    {\n        int2 param_3 = _5438 + int2(-1, 0);\n        int2 param_4 = _5427;\n        float param_5 = _5447;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        int2 param_6 = _5438 + int2(1, 0);\n        int2 param_7 = _5427;\n        float param_8 = _5447;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        int2 param_9 = _5438 + int2(0, -1);\n        int2 param_10 = _5427;\n        float param_11 = _5447;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        int2 param_12 = _5438 + int2(0, 1);\n        int2 param_13 = _5427;\n        float param_14 = _5447;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        int2 param_15 = _5438 + int2(-1, -1);\n        int2 param_16 = _5427;\n        float param_17 = _5447;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        int2 param_18 = _5438 + int2(1, -1);\n        int2 param_19 = _5427;\n        float param_20 = _5447;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        int2 param_21 = _5438 + int2(-1, 1);\n        int2 param_22 = _5427;\n        float param_23 = _5447;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        int2 param_24 = _5438 + int2(1, 1);\n        int2 param_25 = _5427;\n        float param_26 = _5447;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _5438 + int2(-2, 0);\n        int2 param_28 = _5427;\n        float param_29 = _5447;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        int2 param_30 = _5438 + int2(2, 0);\n        int2 param_31 = _5427;\n        float param_32 = _5447;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        int2 param_33 = _5438 + int2(0, -2);\n        int2 param_34 = _5427;\n        float param_35 = _5447;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        int2 param_36 = _5438 + int2(0, 2);\n        int2 param_37 = _5427;\n        float param_38 = _5447;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        int2 param_39 = _5438 + int2(-2, -2);\n        int2 param_40 = _5427;\n        float param_41 = _5447;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        int2 param_42 = _5438 + int2(2, -2);\n        int2 param_43 = _5427;\n        float param_44 = _5447;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        int2 param_45 = _5438 + int2(-2, 2);\n        int2 param_46 = _5427;\n        float param_47 = _5447;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        int2 param_48 = _5438 + int2(2, 2);\n        int2 param_49 = _5427;\n        float param_50 = _5447;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        int2 param_51 = _5438 + int2(-3, 0);\n        int2 param_52 = _5427;\n        float param_53 = _5447;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        int2 param_54 = _5438 + int2(3, 0);\n        int2 param_55 = _5427;\n        float param_56 = _5447;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        int2 param_57 = _5438 + int2(0, -3);\n        int2 param_58 = _5427;\n        float param_59 = _5447;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        int2 param_60 = _5438 + int2(0, 3);\n        int2 param_61 = _5427;\n        float param_62 = _5447;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int _5661 = _5427.x;\n    return (diffuse_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(2 * _5661, 0), 0)).xyz) + (spec_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(_5661, 0), 0)).yzw);\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6960 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6963 = _6960.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6963 * _6963, exp2((-9.27999973297119140625f) * ndv)) * _6963) + _6960.y)) + _6960.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _6395 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6402 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6409 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6415 = dot(bx.xyz, d);\n    float _6419 = dot(by.xyz, d);\n    float _6423 = dot(bz.xyz, d);\n    float _6429;\n    if (_6415 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6429 = (1.0f - _6395) / _6415;\n    }\n    else\n    {\n        float _6443;\n        if (_6415 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6443 = ((-1.0f) - _6395) / _6415;\n        }\n        else\n        {\n            _6443 = 1000000015047466219876688855040.0f;\n        }\n        _6429 = _6443;\n    }\n    float tx = _6429;\n    float _6460;\n    if (_6419 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6460 = (1.0f - _6402) / _6419;\n    }\n    else\n    {\n        float _6473;\n        if (_6419 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6473 = ((-1.0f) - _6402) / _6419;\n        }\n        else\n        {\n            _6473 = 1000000015047466219876688855040.0f;\n        }\n        _6460 = _6473;\n    }\n    float ty = _6460;\n    float _6489;\n    if (_6423 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6489 = (1.0f - _6409) / _6423;\n    }\n    else\n    {\n        float _6502;\n        if (_6423 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6502 = ((-1.0f) - _6409) / _6423;\n        }\n        else\n        {\n            _6502 = 1000000015047466219876688855040.0f;\n        }\n        _6489 = _6502;\n    }\n    float _6514 = tx;\n    float _6517 = (_6514 > 0.0f) ? _6514 : 1000000015047466219876688855040.0f;\n    tx = _6517;\n    float _6518 = ty;\n    float _6521 = (_6518 > 0.0f) ? _6518 : 1000000015047466219876688855040.0f;\n    ty = _6521;\n    float _6531 = min(_6517, min(_6521, (_6489 > 0.0f) ? _6489 : 1000000015047466219876688855040.0f));\n    if (_6531 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6547 = (fa_world_pos + (d * _6531)) - posw.xyz;\n    float3 _6552;\n    if (dot(_6547, _6547) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6552 = normalize(_6547);\n    }\n    else\n    {\n        _6552 = d;\n    }\n    return _6552;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _6228;\n    if (lv == 0)\n    {\n        _6228 = 0.0f;\n    }\n    else\n    {\n        _6228 = res + 2.0f;\n    }\n    float _6238;\n    if (lv == 0)\n    {\n        _6238 = 0.0f;\n    }\n    else\n    {\n        _6238 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_6228, _6238)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _6284;\n    if (res > 64.5f)\n    {\n        _6284 = 5.0f;\n    }\n    else\n    {\n        _6284 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _6299 = clamp(rough, 0.0f, 1.0f) * (_6284 - 1.0f);\n    int _6306 = int(min(floor(_6299), _6284 - 2.0f));\n    float _6311 = _6299 - float(_6306);\n    float3 param = d;\n    float2 _6315 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6306;\n    float2 param_4 = _6315;\n    float3 _6325 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6311 < 0.00200000009499490261077880859375f)\n    {\n        return _6325;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6306 + 1;\n    float2 param_8 = _6315;\n    return lerp(_6325, fa_probe_level(param_5, param_6, param_7, param_8), _6311.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6578 = (1.0f - _976_fa_rpa_tile.w) - _976_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6582 = _6578 > 0.0005000000237487256526947021484375f;\n    bool _6588;\n    if (_6582)\n    {\n        _6588 = _976_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6588 = _6582;\n    }\n    if (_6588)\n    {\n        float _6594 = rough * rough;\n        float _6623 = 0.60000002384185791015625f * _6594;\n        outc = lerp(lerp(_976_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_976_fa_env_horizon.xyz, _976_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6594)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6623, 0.0500000007450580596923828125f + _6623, d.y).xxx), ((_976_fa_env_sky.xyz + _976_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6594 * 0.60000002384185791015625f).xxx) * _6578;\n    }\n    float4 _6687;\n    float4 _6708;\n    float4 _6722;\n    float4 _6736;\n    float4 _6750;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _976_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6578;\n        bool _6677;\n        if (_6582)\n        {\n            _6677 = _976_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6677 = _6582;\n        }\n        bool run = _6677;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6687 = _976_fa_rpa_tile;\n            }\n            else\n            {\n                _6687 = _976_fa_rpb_tile;\n            }\n            origin = _6687.xy;\n            res = _6687.z;\n            wgt = _6687.w;\n            run = _6687.w > 0.0f;\n            if (t == 1)\n            {\n                _6708 = _976_fa_rpa_pos;\n            }\n            else\n            {\n                _6708 = _976_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6722 = _976_fa_rpa_bx;\n            }\n            else\n            {\n                _6722 = _976_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6736 = _976_fa_rpa_by;\n            }\n            else\n            {\n                _6736 = _976_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6750 = _976_fa_rpa_bz;\n            }\n            else\n            {\n                _6750 = _976_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6708;\n                float4 param_2 = _6722;\n                float4 param_3 = _6736;\n                float4 param_4 = _6750;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _7515 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7515, _7515) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_7515), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _7543;\n            if (L.aniso >= 0.0f)\n            {\n                _7543 = L.b;\n            }\n            else\n            {\n                _7543 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_7543, v), _7543), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7574 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7574.x) + (L.f90.xxx * _7574.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7644 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7644.x) + _7644.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(float3 n, float roughness)\n{\n    float _14179 = fa_pv_cover * smoothstep(0.20000000298023223876953125f, 0.699999988079071044921875f, roughness);\n    if (!(_14179 > 0.0f))\n    {\n        return 1.0f;\n    }\n    float3 param = n;\n    return lerp(1.0f, clamp((dot(fa_pv_light, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) / fa_pv_cover) / max(dot(fa_ambient_light(param), float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f), _14179);\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_976_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_976_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _8511 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _8515 = fa_xm_origin(param_1);\n    float2 _8521 = (uv * _8511) - 0.5f.xx;\n    float2 _8524 = frac(_8521);\n    float2 _8527 = floor(_8521);\n    float2 param_2 = _8511;\n    float2 param_3 = _8515;\n    float2 param_4 = _8527;\n    float2 param_5 = _8511;\n    float2 param_6 = _8515;\n    float2 param_7 = _8527 + float2(1.0f, 0.0f);\n    float2 param_8 = _8511;\n    float2 param_9 = _8515;\n    float2 param_10 = _8527 + float2(0.0f, 1.0f);\n    float2 param_11 = _8511;\n    float2 param_12 = _8515;\n    float2 param_13 = _8527 + 1.0f.xx;\n    float3 _8569 = _8524.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8569), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8569), _8524.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _8588 = max(_976_fa_tr_b.w - 1.0f, 0.0f);\n    float _8592 = clamp(lod, 0.0f, _8588);\n    int _8596 = int(floor(_8592));\n    int param = _8596;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _8606 = float(_8596);\n    float _8607 = _8592 - _8606;\n    bool _8609 = _8607 > 0.001000000047497451305389404296875f;\n    bool _8616;\n    if (_8609)\n    {\n        _8616 = _8606 < _8588;\n    }\n    else\n    {\n        _8616 = _8609;\n    }\n    if (_8616)\n    {\n        int param_2 = _8596 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _8607.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _8642 = fa_env_brdf(param, param_1);\n    float3 _8666 = ((1.0f.xxx - clamp((f0 * _8642.x) + (f90.xxx * _8642.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _8666;\n    float _8672 = max(s.thickness, 0.0f);\n    bool _8677 = _8672 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _8677)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _8672);\n    }\n    bool _8702 = _976_fa_tr_a.w > 1.5f;\n    bool _8708;\n    if (_8702)\n    {\n        _8708 = _976_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _8708 = _8702;\n    }\n    bool _8715;\n    if (!_8708)\n    {\n        _8715 = _976_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _8715 = _8708;\n    }\n    if (_8715)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _8730 = float4(fa_world_pos, 1.0f);\n    float _8735 = dot(_976_fa_ct_vpw, _8730);\n    float2 uv0 = 0.5f.xx;\n    if (_8735 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _8753 = float2(dot(_976_fa_ct_vpx, _8730), dot(_976_fa_ct_vpy, _8730)) / _8735.xx;\n        float _8761;\n        if (_976_fa_ct_a.y > 0.5f)\n        {\n            _8761 = (_8753.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8761 = 0.5f - (_8753.y * 0.5f);\n        }\n        uv0 = float2((_8753.x * 0.5f) + 0.5f, _8761);\n    }\n    if (_976_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _8782 = fa_xm_size(param_2);\n        float2 _8790 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _8782);\n        if (fa_screen_tex.Load(int3(int2(_8790), 0)).w > 0.5f)\n        {\n            int _8810 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8832 = abs(dx) > _8810;\n                    bool _8840;\n                    if (!_8832)\n                    {\n                        _8840 = abs(dy) > _8810;\n                    }\n                    else\n                    {\n                        _8840 = _8832;\n                    }\n                    if (_8840)\n                    {\n                        continue;\n                    }\n                    float4 _8861 = fa_screen_tex.Load(int3(int2(clamp(_8790 + float2(float(dx), float(dy)), 0.0f.xx, _8782 - 1.0f.xx)), 0));\n                    if (_8861.w > 0.5f)\n                    {\n                        acc += _8861.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _8666 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_8677)\n    {\n        float4 _8909 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _8672), 1.0f);\n        float _8914 = dot(_976_fa_ct_vpw, _8909);\n        uv = 0.5f.xx;\n        if (_8914 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _8931 = float2(dot(_976_fa_ct_vpx, _8909), dot(_976_fa_ct_vpy, _8909)) / _8914.xx;\n            float _8939;\n            if (_976_fa_ct_a.y > 0.5f)\n            {\n                _8939 = (_8931.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _8939 = 0.5f - (_8931.y * 0.5f);\n            }\n            uv = float2((_8931.x * 0.5f) + 0.5f, _8939);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_976_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2672_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2672_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4955 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4958;\n            if (_4955 == 0)\n            {\n                _4958 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4966;\n                if (_4955 == 1)\n                {\n                    _4966 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4974;\n                    if (_4955 == 2)\n                    {\n                        _4974 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4982;\n                        if (_4955 == 3)\n                        {\n                            _4982 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4992 = (_4955 == 4).xxx;\n                            _4982 = float3(_4992.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4992.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4992.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4974 = _4982;\n                    }\n                    _4966 = _4974;\n                }\n                _4958 = _4966;\n            }\n            paint = lerp(_4958, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _5014 = int(_2672_fa_shadow_cfg.x + 0.5f);\n    float _5024 = dot(world - _2672_fa_shadow_eye.xyz, _2672_fa_shadow_fwd.xyz);\n    float3 tint_1 = 0.3499999940395355224609375f.xxx;\n    bool _5027 = _5014 > 0;\n    bool _5036;\n    if (_5027)\n    {\n        int param = _5014 - 1;\n        _5036 = _5024 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5036 = _5027;\n    }\n    if (_5036)\n    {\n        tint_1 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _5040 = _5014 > 1;\n        bool _5047;\n        if (_5040)\n        {\n            _5047 = _5024 > _2672_fa_shadow_split.x;\n        }\n        else\n        {\n            _5047 = _5040;\n        }\n        if (_5047)\n        {\n            tint_1 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _5051 = _5014 > 2;\n        bool _5058;\n        if (_5051)\n        {\n            _5058 = _5024 > _2672_fa_shadow_split.y;\n        }\n        else\n        {\n            _5058 = _5051;\n        }\n        if (_5058)\n        {\n            tint_1 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _5062 = _5014 > 3;\n        bool _5069;\n        if (_5062)\n        {\n            _5069 = _5024 > _2672_fa_shadow_split.z;\n        }\n        else\n        {\n            _5069 = _5062;\n        }\n        if (_5069)\n        {\n            tint_1 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint_1, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_976_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _14231 = int(fa_pv_info.x + 0.5f);\n    float3 _14235;\n    if (_14231 == 0)\n    {\n        _14235 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _14242;\n        if (_14231 == 1)\n        {\n            _14242 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _14252 = (_14231 == 2).xxx;\n            _14242 = float3(_14252.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _14252.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _14252.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _14235 = _14242;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _14235 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _10771 = int2(frag) & int2(3, 3);\n    int _10774 = _10771.x;\n    int _10777 = _10771.y;\n    int _10778 = _10777 & 1;\n    int _10791 = _10777 >> 1;\n    return (float((4 * ((2 * ((_10774 & 1) ^ _10778)) + _10778)) + ((2 * ((_10774 >> 1) ^ _10791)) + _10791)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _10814 = _976_fa_retro.z > 0.5f;\n    if (_10814)\n    {\n        float3 param = c;\n        float3 _10819 = fa_linear_to_srgb(param);\n        c = _10819;\n    }\n    float _10824 = exp2(_976_fa_retro.x) - 1.0f;\n    float _10829;\n    if (_976_fa_retro.y > 0.5f)\n    {\n        float _10839;\n        if (gl_FragCoord.x >= _976_fa_stereo_px.x)\n        {\n            _10839 = _976_fa_stereo_px.x;\n        }\n        else\n        {\n            _10839 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_10839, 0.0f);\n        _10829 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10829 = 0.5f;\n    }\n    c = floor((c * _10824) + _10829.xxx) / _10824.xxx;\n    if (_10814)\n    {\n        float3 param_2 = c;\n        float3 _10869 = fa_srgb_to_linear(param_2);\n        c = _10869;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _16109 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _16109 = -_16109;\n    }\n    float2 param = fa_uv;\n    float2 _15138 = fa_retro_uv(param);\n    bool _15145 = _976_fa_stereo_px.x > 0.0f;\n    bool _15153;\n    if (_15145)\n    {\n        _15153 = gl_FragCoord.x >= _976_fa_stereo_px.x;\n    }\n    else\n    {\n        _15153 = _15145;\n    }\n    float4 _15154;\n    if (_15153)\n    {\n        _15154 = _976_fa_camera_pos_r;\n    }\n    else\n    {\n        _15154 = _976_fa_camera_pos;\n    }\n    float3 _15166 = normalize(_15154.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _16122 = { fa_world_pos, _16109, fa_world_tangent, _15138, fa_vertex_color, _15166, gl_FrontFacing };\n    SurfaceInput param_2 = _16122;\n    Surface _15174 = fa_standard_surface(param_2);\n    float3 _16140 = _15174.albedo;\n    float _16141 = _15174.alpha;\n    float3 _16142 = _15174.normal;\n    float _16143 = _15174.metallic;\n    float _16144 = _15174.roughness;\n    float _16145 = _15174.occlusion;\n    float3 _16146 = _15174.emission;\n    float _16147 = _15174.clearcoat;\n    float _16148 = _15174.clearcoat_roughness;\n    float3 _16149 = _15174.sheen_color;\n    float _16150 = _15174.sheen_roughness;\n    float _16151 = _15174.anisotropy;\n    float _16152 = _15174.anisotropy_rotation;\n    float _16153 = _15174.specular;\n    float _16154 = _15174.ior;\n    float3 _16155 = _15174.specular_color;\n    float _16156 = _15174.transmission;\n    float _16157 = _15174.thickness;\n    float3 _16158 = _15174.attenuation_color;\n    float _16159 = _15174.attenuation_distance;\n    float _16160 = _15174.hair;\n    float _16161 = _15174.hair_shift;\n    float _16162 = _15174.hair_secondary_shift;\n    float3 _16163 = _15174.hair_secondary_color;\n    float _16164 = _15174.hair_wrap;\n    float2 _16165 = _15174.hair_flow;\n    SurfaceInput _16130 = { fa_world_pos, _16109, fa_world_tangent, _15138, fa_vertex_color, _15166, gl_FrontFacing };\n    SurfaceInput param_3 = _16130;\n    Surface param_4 = _15174;\n    surface(param_3, param_4);\n    _16140 = param_4.albedo;\n    _16141 = param_4.alpha;\n    _16142 = param_4.normal;\n    _16143 = param_4.metallic;\n    _16144 = param_4.roughness;\n    _16145 = param_4.occlusion;\n    _16146 = param_4.emission;\n    _16147 = param_4.clearcoat;\n    _16148 = param_4.clearcoat_roughness;\n    _16149 = param_4.sheen_color;\n    _16150 = param_4.sheen_roughness;\n    _16151 = param_4.anisotropy;\n    _16152 = param_4.anisotropy_rotation;\n    _16153 = param_4.specular;\n    _16154 = param_4.ior;\n    _16155 = param_4.specular_color;\n    _16156 = param_4.transmission;\n    _16157 = param_4.thickness;\n    _16158 = param_4.attenuation_color;\n    _16159 = param_4.attenuation_distance;\n    _16160 = param_4.hair;\n    _16161 = param_4.hair_shift;\n    _16162 = param_4.hair_secondary_shift;\n    _16163 = param_4.hair_secondary_color;\n    _16164 = param_4.hair_wrap;\n    _16165 = param_4.hair_flow;\n    if (_976_fa_retro_b.w > 0.0f)\n    {\n        float3 param_5 = fa_world_pos;\n        Surface _16271 = { _16140, _16141, _16142, _16143, _16144, _16145, _16146, _16147, _16148, _16149, _16150, _16151, _16152, _16153, _16154, _16155, _16156, _16157, _16158, _16159, _16160, _16161, _16162, _16163, _16164, _16165 };\n        Surface param_6 = _16271;\n        fa_ground_blend(param_5, param_6);\n        _16140 = param_6.albedo;\n        _16141 = param_6.alpha;\n        _16142 = param_6.normal;\n        _16143 = param_6.metallic;\n        _16144 = param_6.roughness;\n        _16145 = param_6.occlusion;\n        _16146 = param_6.emission;\n        _16147 = param_6.clearcoat;\n        _16148 = param_6.clearcoat_roughness;\n        _16149 = param_6.sheen_color;\n        _16150 = param_6.sheen_roughness;\n        _16151 = param_6.anisotropy;\n        _16152 = param_6.anisotropy_rotation;\n        _16153 = param_6.specular;\n        _16154 = param_6.ior;\n        _16155 = param_6.specular_color;\n        _16156 = param_6.transmission;\n        _16157 = param_6.thickness;\n        _16158 = param_6.attenuation_color;\n        _16159 = param_6.attenuation_distance;\n        _16160 = param_6.hair;\n        _16161 = param_6.hair_shift;\n        _16162 = param_6.hair_secondary_shift;\n        _16163 = param_6.hair_secondary_color;\n        _16164 = param_6.hair_wrap;\n        _16165 = param_6.hair_flow;\n    }\n    float3 param_7 = fa_world_pos;\n    float3 param_8 = _16109;\n    float3 param_9 = _16140;\n    float3 param_10 = _16142;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _16140 = param_9;\n    _16142 = param_10;\n    if (_976_fa_emissive.w < 0.5f)\n    {\n        Surface _16324 = { _16140, _16141, _16142, _16143, _16144, _16145, _16146, _16147, _16148, _16149, _16150, _16151, _16152, _16153, _16154, _16155, _16156, _16157, _16158, _16159, _16160, _16161, _16162, _16163, _16164, _16165 };\n        Surface param_11 = _16324;\n        float3 param_12 = _16109;\n        fa_apply_weather(param_11, param_12);\n        _16140 = param_11.albedo;\n        _16141 = param_11.alpha;\n        _16142 = param_11.normal;\n        _16143 = param_11.metallic;\n        _16144 = param_11.roughness;\n        _16145 = param_11.occlusion;\n        _16146 = param_11.emission;\n        _16147 = param_11.clearcoat;\n        _16148 = param_11.clearcoat_roughness;\n        _16149 = param_11.sheen_color;\n        _16150 = param_11.sheen_roughness;\n        _16151 = param_11.anisotropy;\n        _16152 = param_11.anisotropy_rotation;\n        _16153 = param_11.specular;\n        _16154 = param_11.ior;\n        _16155 = param_11.specular_color;\n        _16156 = param_11.transmission;\n        _16157 = param_11.thickness;\n        _16158 = param_11.attenuation_color;\n        _16159 = param_11.attenuation_distance;\n        _16160 = param_11.hair;\n        _16161 = param_11.hair_shift;\n        _16162 = param_11.hair_secondary_shift;\n        _16163 = param_11.hair_secondary_color;\n        _16164 = param_11.hair_wrap;\n        _16165 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_976_fa_emissive.w > 0.5f)\n    {\n        result = _16140;\n    }\n    else\n    {\n        float3 _15238 = normalize(_16142);\n        bool _15244 = _976_fa_pv.y > 0.5f;\n        bool _15250;\n        if (_15244)\n        {\n            _15250 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _15250 = _15244;\n        }\n        if (_15250)\n        {\n            float3 param_13 = _15238;\n            float3 param_14 = _15166;\n            fa_pv_apply(param_13, param_14);\n        }\n        float _15261 = clamp(_16143, 0.0f, 1.0f);\n        float _15265 = clamp(_16144, 0.0500000007450580596923828125f, 1.0f);\n        float _15269 = _15265 * _15265;\n        float _15273 = _15269 * _15269;\n        float _15278 = max(dot(_15238, _15166), 9.9999997473787516355514526367188e-05f);\n        float _15284 = 1.0f - _15261;\n        float _15285 = clamp(_16156, 0.0f, 1.0f) * _15284;\n        float3 _15294 = (_16140 * _15284) * (1.0f - _15285);\n        float3 _15301 = lerp(0.039999999105930328369140625f.xxx, _16140, _15261.xxx);\n        float3 f0 = _15301;\n        SurfaceInput _16138 = { fa_world_pos, _16109, fa_world_tangent, _15138, fa_vertex_color, _15166, gl_FrontFacing };\n        SurfaceInput param_15 = _16138;\n        Surface _16377 = { _16140, _16141, _16142, _16143, _16144, _16145, _16146, _16147, _16148, _16149, _16150, _16151, _16152, _16153, _16154, _16155, _16156, _16157, _16158, _16159, _16160, _16161, _16162, _16163, _16164, _16165 };\n        Surface param_16 = _16377;\n        float3 param_17 = _15238;\n        float3 param_18 = _15166;\n        float param_19 = _15261;\n        float param_20 = _15265;\n        float3 param_21 = _15301;\n        FaLayers _15317 = fa_layers_setup(param_15, param_16, param_17, param_18, param_19, param_20, param_21);\n        f0 = param_21;\n        float3 param_22 = _15238;\n        float3 lit = (fa_indirect_diffuse(param_22) * _15294) * _16145;\n        if (_15317.on)\n        {\n            lit *= _15317.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_976_fa_gi_px.z > 1.5f)\n        {\n            count = fa_cl_ndir;\n        }\n        float3 _15415;\n        float _15486;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_23 = ln;\n            int _15358 = fa_cl_light(param_23);\n            int param_24 = _15358;\n            if (fa_baked_keep(param_24) <= 0.0f)\n            {\n                continue;\n            }\n            bool _15372 = (_976_fa_gi_px.z > 0.5f) && (ln >= fa_cl_ndir);\n            bool _15379;\n            if (_15372)\n            {\n                int param_25 = _15358;\n                _15379 = !fa_light_looped(param_25);\n            }\n            else\n            {\n                _15379 = _15372;\n            }\n            if (_15379)\n            {\n                continue;\n            }\n            float3 sgn = _16109;\n            bool _15388 = _976_fa_leaf_a.x > 0.0f;\n            bool _15395;\n            if (_15388)\n            {\n                int param_26 = _15358;\n                _15395 = fa_light_type(param_26) < 2.5f;\n            }\n            else\n            {\n                _15395 = _15388;\n            }\n            if (_15395)\n            {\n                int param_27 = _15358;\n                float3 param_28 = fa_world_pos;\n                float3 param_29 = _16109;\n                sgn = fa_leaf_shadow_normal(param_27, param_28, param_29);\n            }\n            bool _15414;\n            if (_15317.on)\n            {\n                _15414 = _15317.coat > 0.0f;\n            }\n            else\n            {\n                _15414 = _15317.on;\n            }\n            if (_15414)\n            {\n                _15415 = _15317.nc;\n            }\n            else\n            {\n                _15415 = _15238;\n            }\n            bool _15435;\n            if (!_15388)\n            {\n                _15435 = _15317.on && _15317.hair_on;\n            }\n            else\n            {\n                _15435 = _15388;\n            }\n            int param_30 = _15358;\n            float3 param_31 = fa_world_pos;\n            float3 param_32 = sgn;\n            float3 param_33 = _15238;\n            float3 param_34 = _15415;\n            bool param_35 = _15435;\n            LightSample _15450 = fa_light_shadowed(param_30, param_31, param_32, param_33, param_34, param_35);\n            float _15457 = dot(_15238, _15450.direction);\n            float _15458 = max(_15457, 0.0f);\n            float _15464 = _15450.attenuation * _15450.shadow;\n            float3 _15469 = normalize(_15450.direction + _15166);\n            float _15474 = max(dot(_15238, _15469), 0.0f);\n            float _15479 = max(dot(_15166, _15469), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_15317.on)\n                {\n                    _15486 = _15317.f90;\n                }\n                else\n                {\n                    _15486 = 1.0f;\n                }\n                int param_36 = _15358;\n                float3 param_37 = fa_world_pos;\n                float3 param_38 = _15238;\n                float3 param_39 = _15166;\n                float3 param_40 = _15294;\n                float3 param_41 = f0;\n                float param_42 = _15486;\n                float param_43 = _15265;\n                float param_44 = _15278;\n                float param_45 = _15464;\n                float3 area = fa_area_shade(param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                if (_15317.on)\n                {\n                    FaLayers param_46 = _15317;\n                    float3 param_47 = area;\n                    int param_48 = _15358;\n                    float3 param_49 = _15238;\n                    float3 param_50 = _15166;\n                    float3 param_51 = _15450.direction;\n                    float param_52 = _15278;\n                    float param_53 = _15464;\n                    area = fa_area_layers(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_15317.on)\n                {\n                    FaLayers param_54 = _15317;\n                    float3 param_55 = _15294;\n                    float3 param_56 = f0;\n                    float3 param_57 = _15238;\n                    float3 param_58 = _15166;\n                    float3 param_59 = _15450.direction;\n                    float3 param_60 = _15469;\n                    float param_61 = _15458;\n                    float param_62 = _15278;\n                    float param_63 = _15474;\n                    float param_64 = _15479;\n                    float param_65 = _15269;\n                    float param_66 = _15273;\n                    int param_67 = _15358;\n                    lit += (fa_layers_light(param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64, param_65, param_66) * ((fa_light_rgb(param_67) * fa_light_tint) * _15464));\n                }\n                else\n                {\n                    float _15590 = ((_15474 * _15474) * (_15273 - 1.0f)) + 1.0f;\n                    int param_68 = _15358;\n                    lit += (((_15294 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _15479, 5.0f))) * (((_15273 / ((3.1415927410125732421875f * _15590) * _15590)) * (0.5f / max(lerp((2.0f * _15458) * _15278, _15458 + _15278, _15269), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _15458))) * (fa_light_rgb(param_68) * fa_light_tint)) * (_15458 * _15464));\n                }\n            }\n            if (_15388 && (!fa_light_is_area))\n            {\n                float _15658 = clamp(-_15457, 0.0f, 1.0f);\n                if (_15658 > 0.0f)\n                {\n                    int param_69 = _15358;\n                    lit += (((_15294 * _976_fa_leaf_b.xyz) * (fa_light_rgb(param_69) * fa_light_tint)) * (((_15464 * _15658) * pow(clamp(dot(_15166, -_15450.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _976_fa_leaf_a.y)) * _976_fa_leaf_a.x));\n                }\n            }\n        }\n        if (_976_fa_gi_px.z > 0.5f)\n        {\n            float3 param_70 = fa_world_pos;\n            float3 param_71 = _15294;\n            float3 param_72 = max(f0, 0.039999999105930328369140625f.xxx);\n            float3 _15709 = fa_rt_many(param_70, param_71, param_72);\n            lit += _15709;\n        }\n        FaLayers param_73 = _15317;\n        float3 param_74 = _15238;\n        float3 param_75 = _15166;\n        float3 param_76 = f0;\n        float param_77 = _15265;\n        float param_78 = _16145;\n        float3 param_79 = _15238;\n        float param_80 = _15265;\n        lit += (fa_layers_ibl(param_73, param_74, param_75, param_76, param_77, param_78) * fa_pv_reflect(param_79, param_80));\n        if (_15285 > 0.0f)\n        {\n            float _15740;\n            if (_15317.on)\n            {\n                _15740 = _15317.f90;\n            }\n            else\n            {\n                _15740 = 1.0f;\n            }\n            float _15748;\n            if (_15317.on)\n            {\n                _15748 = _15317.base_scale;\n            }\n            else\n            {\n                _15748 = 1.0f;\n            }\n            Surface _16404 = { _16140, _16141, _16142, _16143, _16144, _16145, _16146, _16147, _16148, _16149, _16150, _16151, _16152, _16153, _16154, _16155, _16156, _16157, _16158, _16159, _16160, _16161, _16162, _16163, _16164, _16165 };\n            Surface param_81 = _16404;\n            float3 param_82 = _15238;\n            float3 param_83 = _15166;\n            float param_84 = _15265;\n            float3 param_85 = f0;\n            float param_86 = _15740;\n            float param_87 = _15748;\n            float param_88 = _15285;\n            float param_89 = fa_tr_blend;\n            float3 _15772 = fa_transmitted(param_81, param_82, param_83, param_84, param_85, param_86, param_87, param_88, param_89);\n            fa_tr_blend = param_89;\n            lit += _15772;\n        }\n        result = lit;\n    }\n    float3 _15779 = result;\n    float3 _15780 = _15779 + _16146;\n    result = _15780;\n    float3 param_90 = _15780;\n    float3 param_91 = fa_world_pos;\n    float3 _15786 = fa_shadow_debug(param_90, param_91);\n    result = _15786;\n    float3 param_92 = _15786;\n    result = fa_pv_debug(param_92);\n    bool _15792 = _976_fa_fog.w > 0.0f;\n    bool _15799;\n    if (!_15792)\n    {\n        _15799 = _976_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _15799 = _15792;\n    }\n    if (_15799)\n    {\n        bool _15815;\n        if (_15145)\n        {\n            _15815 = gl_FragCoord.x >= _976_fa_stereo_px.x;\n        }\n        else\n        {\n            _15815 = _15145;\n        }\n        float4 _15816;\n        if (_15815)\n        {\n            _15816 = _976_fa_camera_pos_r;\n        }\n        else\n        {\n            _15816 = _976_fa_camera_pos;\n        }\n        float3 _15826 = fa_world_pos - _15816.xyz;\n        float _15832 = dot(_15826, _976_fa_fog_c.xyz);\n        bool _15836 = _976_fa_fog_c.w > 0.5f;\n        float _15837;\n        if (_15836)\n        {\n            _15837 = _15832;\n        }\n        else\n        {\n            _15837 = length(_15826);\n        }\n        float _15849 = _15837 - _976_fa_fog_b.x;\n        if (_15849 > 0.0f)\n        {\n            float _15858 = _976_fa_fog.w * _15849;\n            float tau = _15858 * _15858;\n            if (_976_fa_fog_b.y > 0.0f)\n            {\n                float _15874;\n                if (_15836)\n                {\n                    _15874 = fa_world_pos.y - (_976_fa_fog_c.y * _15832);\n                }\n                else\n                {\n                    bool _15894;\n                    if (_15145)\n                    {\n                        _15894 = gl_FragCoord.x >= _976_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _15894 = _15145;\n                    }\n                    float4 _15895;\n                    if (_15894)\n                    {\n                        _15895 = _976_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _15895 = _976_fa_camera_pos;\n                    }\n                    _15874 = _15895.y;\n                }\n                float _15914 = lerp(_15874, fa_world_pos.y, clamp(_976_fa_fog_b.x / _15837, 0.0f, 1.0f));\n                float _15918 = fa_world_pos.y - _15914;\n                float _15923 = _15914 - _976_fa_fog_b.z;\n                float _15928 = fa_world_pos.y - _976_fa_fog_b.z;\n                bool _15931 = _15923 <= 0.0f;\n                bool _15932 = !_15931;\n                bool _15938;\n                if (_15932)\n                {\n                    _15938 = _976_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _15938 = _15931;\n                }\n                float _15939;\n                if (_15938)\n                {\n                    _15939 = _976_fa_fog_b.y;\n                }\n                else\n                {\n                    _15939 = _976_fa_fog_b.y * exp(-min(_976_fa_fog_b.w * _15923, 80.0f));\n                }\n                bool _15966;\n                if (_15932)\n                {\n                    _15966 = _976_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _15966 = _15931;\n                }\n                float _15967;\n                if (_15966)\n                {\n                    _15967 = _976_fa_fog_b.y * _15923;\n                }\n                else\n                {\n                    _15967 = (_976_fa_fog_b.y * (1.0f - exp(-min(_976_fa_fog_b.w * _15923, 80.0f)))) / _976_fa_fog_b.w;\n                }\n                bool _15992 = _15928 <= 0.0f;\n                bool _15999;\n                if (!_15992)\n                {\n                    _15999 = _976_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _15999 = _15992;\n                }\n                float _16000;\n                if (_15999)\n                {\n                    _16000 = _976_fa_fog_b.y * _15928;\n                }\n                else\n                {\n                    _16000 = (_976_fa_fog_b.y * (1.0f - exp(-min(_976_fa_fog_b.w * _15928, 80.0f)))) / _976_fa_fog_b.w;\n                }\n                float _16027;\n                if (abs(_15918) < 0.001000000047497451305389404296875f)\n                {\n                    _16027 = _15939;\n                }\n                else\n                {\n                    _16027 = (_16000 - _15967) / _15918;\n                }\n                tau += (_15849 * max(_16027, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_976_fa_retro.w > 0.5f)\n            {\n                f = clamp((_15837 - _976_fa_retro_b.x) / max(_976_fa_retro_b.y - _976_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _976_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _16080 = 1.0f - fa_tr_blend;\n        result /= _16080.xxx;\n        _16141 *= _16080;\n    }\n    if (_976_fa_retro.x > 0.0f)\n    {\n        float3 param_93 = result;\n        float3 _16097 = fa_retro_depth(param_93);\n        result = _16097;\n    }\n    fa_frag_color = float4(result, _16141);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_976",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2672",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10301",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_976",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2672",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10301",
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
            "inst_name": "_976",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2672",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10301",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_976",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2672",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10301",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _192_boost : packoffset(c0);\n    float _192_fa_pad0 : packoffset(c0.y);\n    float _192_fa_pad1 : packoffset(c0.z);\n    float _192_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _691_fa_camera_pos : packoffset(c0);\n    float4 _691_fa_ambient : packoffset(c1);\n    float4 _691_fa_base_color : packoffset(c2);\n    float4 _691_fa_emissive : packoffset(c3);\n    float4 _691_fa_model_emissive : packoffset(c4);\n    float4 _691_fa_pbr : packoffset(c5);\n    float4 _691_fa_maps : packoffset(c6);\n    float4 _691_fa_fog : packoffset(c7);\n    float4 _691_fa_fog_b : packoffset(c8);\n    float4 _691_fa_fog_c : packoffset(c9);\n    float4 _691_fa_counts : packoffset(c10);\n    float4 _691_fa_env_sky : packoffset(c11);\n    float4 _691_fa_env_horizon : packoffset(c12);\n    float4 _691_fa_time : packoffset(c13);\n    float4 _691_fa_cl_vpx : packoffset(c14);\n    float4 _691_fa_cl_vpy : packoffset(c15);\n    float4 _691_fa_cl_vpw : packoffset(c16);\n    float4 _691_fa_cl_fwd : packoffset(c17);\n    float4 _691_fa_cl_grid : packoffset(c18);\n    float4 _691_fa_cl_info : packoffset(c19);\n    float4 _691_fa_layers_a : packoffset(c20);\n    float4 _691_fa_layers_b : packoffset(c21);\n    float4 _691_fa_layers_c : packoffset(c22);\n    float4 _691_fa_layers_d : packoffset(c23);\n    float4 _691_fa_ct_a : packoffset(c24);\n    float4 _691_fa_ct_b : packoffset(c25);\n    float4 _691_fa_ct_vpx : packoffset(c26);\n    float4 _691_fa_ct_vpy : packoffset(c27);\n    float4 _691_fa_ct_vpw : packoffset(c28);\n    float4 _691_fa_ct_fwd : packoffset(c29);\n    float4 _691_fa_tr_a : packoffset(c30);\n    float4 _691_fa_tr_b : packoffset(c31);\n    float4 _691_fa_probe_sh[9] : packoffset(c32);\n    float4 _691_fa_atlas : packoffset(c41);\n    float4 _691_fa_rpa_tile : packoffset(c42);\n    float4 _691_fa_rpa_pos : packoffset(c43);\n    float4 _691_fa_rpa_bx : packoffset(c44);\n    float4 _691_fa_rpa_by : packoffset(c45);\n    float4 _691_fa_rpa_bz : packoffset(c46);\n    float4 _691_fa_rpb_tile : packoffset(c47);\n    float4 _691_fa_rpb_pos : packoffset(c48);\n    float4 _691_fa_rpb_bx : packoffset(c49);\n    float4 _691_fa_rpb_by : packoffset(c50);\n    float4 _691_fa_rpb_bz : packoffset(c51);\n    float4 _691_fa_gi : packoffset(c52);\n    float4 _691_fa_gi_px : packoffset(c53);\n    float4 _691_fa_pv : packoffset(c54);\n    float4 _691_fa_retro : packoffset(c55);\n    float4 _691_fa_retro_b : packoffset(c56);\n    float4 _691_fa_layers_e : packoffset(c57);\n    float4 _691_fa_layers_f : packoffset(c58);\n    float4 _691_fa_leaf_a : packoffset(c59);\n    float4 _691_fa_leaf_b : packoffset(c60);\n    float4 _691_fa_weather : packoffset(c61);\n    float4 _691_fa_weather2 : packoffset(c62);\n    float4 _691_fa_vt[5] : packoffset(c63);\n    float4 _691_fa_weather3 : packoffset(c68);\n    float4 _691_fa_weather4 : packoffset(c69);\n    float4 _691_fa_camera_pos_r : packoffset(c70);\n    float4 _691_fa_stereo_px : packoffset(c71);\n};\n\nTexture2D<float4> fa_light_tex : register(t5);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float fa_pre_depth : TEXCOORD7;\n    float3 fa_pre_r0 : TEXCOORD8;\n    float3 fa_pre_r1 : TEXCOORD9;\n    float3 fa_pre_r2 : TEXCOORD10;\n    float3 fa_vel_cur : TEXCOORD11;\n    float3 fa_vel_prev : TEXCOORD12;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\nstatic float raise;\nstatic float4 tint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _696;\n    if (_691_fa_retro_b.z > 0.5f)\n    {\n        _696 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _696 = uv;\n    }\n    return _696;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _228;\n    if (info.x < 0.0f)\n    {\n        _228 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _228 = info.x;\n    }\n    int _240 = int(_228);\n    int param = _240 + (level >> 1);\n    float4 _247 = fa_vt_texel(param);\n    float2 _252;\n    if ((level & 1) == 0)\n    {\n        _252 = _247.xy;\n    }\n    else\n    {\n        _252 = _247.zw;\n    }\n    float2 _271 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _274 = frac(uv);\n    float2 _289 = min(floor((_274 * _271) * 0.0078125f.xx), ceil(_271 * 0.0078125f.xx) - 1.0f.xx);\n    int _305 = (int(_252.x) + (int(_289.y) * int(_252.y))) + int(_289.x);\n    int param_1 = (_240 + 8) + (_305 >> 2);\n    float4 _314 = fa_vt_texel(param_1);\n    int _318 = _305 & 3;\n    float _322;\n    if (_318 == 0)\n    {\n        _322 = _314.x;\n    }\n    else\n    {\n        float _330;\n        if (_318 == 1)\n        {\n            _330 = _314.y;\n        }\n        else\n        {\n            float _338;\n            if (_318 == 2)\n            {\n                _338 = _314.z;\n            }\n            else\n            {\n                _338 = _314.w;\n            }\n            _330 = _338;\n        }\n        _322 = _330;\n    }\n    float _352 = max(_322 - 1.0f, 0.0f);\n    float _357 = floor(_352 * 0.000244140625f);\n    float _362 = _352 - (_357 * 4096.0f);\n    float _367 = floor(_362 * 0.015625f);\n    float2 _383 = max(floor(info.yz * exp2(-_357)), 1.0f.xx);\n    return float4((((float2(_362 - (_367 * 64.0f), _367) * 136.0f) + 4.0f.xx) + clamp((_274 * _383) - (min(floor(_289 * exp2(float(level) - _357)), ceil(_383 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _383 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _440 = dx * info.yz;\n    float2 _445 = dy * info.yz;\n    float _449 = dot(_440, _440);\n    float _453 = dot(_445, _445);\n    float _475 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _486 = clamp((0.5f * log2(max(max(min(_449, _453), max(_449, _453) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _475);\n    float _489 = floor(_486);\n    weight = _486 - _489;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_489);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_489 + 1.0f, _475));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _516 = dx * tap.zw;\n    float2 _521 = dy * tap.zw;\n    float _529 = max(length(_516), length(_521)) * side;\n    float _533;\n    if (_529 > 4.0f)\n    {\n        _533 = 4.0f / _529;\n    }\n    else\n    {\n        _533 = 1.0f;\n    }\n    return float4(_516 * _533, _521 * _533);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _575 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _581 = min(_575, 128.0f.xx - _575);\n    float3 _596 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _606 = (min(_581.x, _581.y) < 2.0f).xxx;\n    return float4(float3(_606.x ? 0.0f.xxx.x : _596.x, _606.y ? 0.0f.xxx.y : _596.y, _606.z ? 0.0f.xxx.z : _596.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _673 = fa_linear_to_srgb(param);\n        c = _673;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _681 = fa_srgb_to_linear(param_1);\n            c = _681;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _114;\n    if (i.front_facing)\n    {\n        _114 = i.world_normal;\n    }\n    else\n    {\n        _114 = -i.world_normal;\n    }\n    float3 _138 = normalize(i.world_tangent.xyz - (_114 * dot(_114, i.world_tangent.xyz)));\n    float3 _166 = normalize(((_138 * m.x) + ((cross(_114, _138) * i.world_tangent.w) * m.y)) + (_114 * m.z));\n    float3 _169;\n    if (i.front_facing)\n    {\n        _169 = _166;\n    }\n    else\n    {\n        _169 = -_166;\n    }\n    return _169;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _722 = ddx(i.uv);\n    float2 _726 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_691_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _691_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _722;\n        float2 param_3 = _726;\n        float param_4 = _691_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _722;\n        float2 param_9 = _726;\n        float4 param_10 = param_5;\n        float param_11 = _691_fa_vt[0].w;\n        float4 _768 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _722;\n        float2 param_13 = _726;\n        float4 param_14 = param_6;\n        float param_15 = _691_fa_vt[0].w;\n        float4 _779 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _768.xy, _768.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _779.xy, _779.zw), param_7.xxxx);\n        if (_691_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _691_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _691_fa_env_horizon.w);\n    }\n    float param_19 = _691_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _838 = fa_tex_fix(param_21, param_22);\n    float4 _1946 = base_t;\n    _1946.x = _838.x;\n    _1946.y = _838.y;\n    _1946.z = _838.z;\n    base_t = _1946;\n    float4 _853 = (_1946 * _691_fa_base_color) * i.vertex_color;\n    float3 _1878 = i.world_normal;\n    float2 _1901 = 0.0f.xx;\n    if (_691_fa_maps.z > 0.5f)\n    {\n        float2 _875 = ddx(i.uv);\n        float2 _879 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_691_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _691_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _875;\n            float2 param_26 = _879;\n            float param_27 = _691_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _875;\n            float2 param_32 = _879;\n            float4 param_33 = param_28;\n            float param_34 = _691_fa_vt[1].w;\n            float4 _918 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _875;\n            float2 param_36 = _879;\n            float4 param_37 = param_29;\n            float param_38 = _691_fa_vt[1].w;\n            float4 _929 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _918.xy, _918.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _929.xy, _929.zw), param_30.xxxx);\n            if (_691_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _691_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _691_fa_env_horizon.w);\n        }\n        float param_42 = _691_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _988 = fa_tex_fix(param_44, param_45);\n        float3 m = (_988 * 2.0f) - 1.0f.xxx;\n        bool _995 = _691_fa_layers_f.w > 0.5f;\n        bool _1002;\n        if (_995)\n        {\n            _1002 = _691_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _1002 = _995;\n        }\n        if (_1002)\n        {\n            _1901 = m.xy;\n        }\n        else\n        {\n            float3 _1011 = m;\n            float2 _1013 = _1011.xy * _691_fa_maps.x;\n            float3 _1955 = _1011;\n            _1955.x = _1013.x;\n            _1955.y = _1013.y;\n            m = _1955;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1955;\n            _1878 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1027 = ddx(i.uv);\n    float2 _1031 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_691_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _691_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1027;\n        float2 param_51 = _1031;\n        float param_52 = _691_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _1027;\n        float2 param_57 = _1031;\n        float4 param_58 = param_53;\n        float param_59 = _691_fa_vt[2].w;\n        float4 _1070 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1027;\n        float2 param_61 = _1031;\n        float4 param_62 = param_54;\n        float param_63 = _691_fa_vt[2].w;\n        float4 _1081 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1070.xy, _1070.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1081.xy, _1081.zw), param_55.xxxx);\n        if (_691_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _691_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _691_fa_env_horizon.w);\n    }\n    float param_67 = _691_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1139 = fa_tex_fix(param_69, param_70);\n    float4 _1959 = mrt;\n    _1959.x = _1139.x;\n    _1959.y = _1139.y;\n    _1959.z = _1139.z;\n    mrt = _1959;\n    float2 _1165 = ddx(i.uv);\n    float2 _1169 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_691_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _691_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1165;\n        float2 param_74 = _1169;\n        float param_75 = _691_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1165;\n        float2 param_80 = _1169;\n        float4 param_81 = param_76;\n        float param_82 = _691_fa_vt[3].w;\n        float4 _1208 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1165;\n        float2 param_84 = _1169;\n        float4 param_85 = param_77;\n        float param_86 = _691_fa_vt[3].w;\n        float4 _1219 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1208.xy, _1208.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1219.xy, _1219.zw), param_78.xxxx);\n        if (_691_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _691_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _691_fa_env_horizon.w);\n    }\n    float param_90 = _691_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1279 = fa_tex_fix(param_92, param_93);\n    float2 _1291 = ddx(i.uv);\n    float2 _1295 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_691_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _691_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1291;\n        float2 param_97 = _1295;\n        float param_98 = _691_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1291;\n        float2 param_103 = _1295;\n        float4 param_104 = param_99;\n        float param_105 = _691_fa_vt[4].w;\n        float4 _1334 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1291;\n        float2 param_107 = _1295;\n        float4 param_108 = param_100;\n        float param_109 = _691_fa_vt[4].w;\n        float4 _1345 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1334.xy, _1334.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1345.xy, _1345.zw), param_101.xxxx);\n        if (_691_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _691_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _691_fa_env_horizon.w);\n    }\n    if (_691_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _691_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1415 = fa_tex_fix(param_115, param_116);\n    float _1883 = _691_fa_layers_a.x;\n    float _1884 = _691_fa_layers_a.y;\n    float _1887 = _691_fa_layers_a.z;\n    float _1886 = _691_fa_layers_b.w;\n    float _1889 = _691_fa_layers_c.x;\n    if (_691_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_691_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1883 *= _1279.y;\n            _1884 *= _1279.z;\n            _1886 *= occ_t.w;\n        }\n        if (_691_fa_layers_c.z > 1.5f)\n        {\n            _1887 *= mrt.x;\n            _1889 *= mrt.w;\n        }\n    }\n    Surface _1928 = { _853.xyz, _853.w, _1878, clamp(_691_fa_pbr.x * _1139.z, 0.0f, 1.0f), clamp(_691_fa_pbr.y * _1139.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_691_fa_maps.y * (_1279.x - 1.0f)), _691_fa_emissive.xyz + (_691_fa_model_emissive.xyz * _1415), _1883, _1884, _691_fa_layers_b.xyz, _1886, _1887, _691_fa_layers_a.w, _1889, _691_fa_layers_c.y, _691_fa_layers_d.xyz, _691_fa_tr_a.x, _691_fa_tr_a.y, _691_fa_tr_b.xyz, _691_fa_tr_a.z, _691_fa_layers_e.x, _691_fa_layers_e.y, _691_fa_layers_e.z, _691_fa_layers_f.xyz, _691_fa_layers_e.w, _1901 };\n    return _1928;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * _192_boost);\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _1749 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1749 = -_1749;\n    }\n    float2 param = fa_uv;\n    float2 _1583 = fa_retro_uv(param);\n    bool _1591 = _691_fa_stereo_px.x > 0.0f;\n    bool _1599;\n    if (_1591)\n    {\n        _1599 = gl_FragCoord.x >= _691_fa_stereo_px.x;\n    }\n    else\n    {\n        _1599 = _1591;\n    }\n    float4 _1600;\n    if (_1599)\n    {\n        _1600 = _691_fa_camera_pos_r;\n    }\n    else\n    {\n        _1600 = _691_fa_camera_pos;\n    }\n    float3 _1613 = normalize(_1600.xyz - fa_world_pos);\n    SurfaceInput _1762 = { fa_world_pos, _1749, fa_world_tangent, _1583, fa_vertex_color, _1613, gl_FrontFacing };\n    SurfaceInput param_1 = _1762;\n    SurfaceInput _1770 = { fa_world_pos, _1749, fa_world_tangent, _1583, fa_vertex_color, _1613, gl_FrontFacing };\n    SurfaceInput param_2 = _1770;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _1628 = normalize(param_3.normal);\n    float3 _1643 = normalize(float3(dot(fa_pre_r0, _1628), dot(fa_pre_r1, _1628), dot(fa_pre_r2, _1628)));\n    float _1655 = _1643.z;\n    float2 e = _1643.xy / ((abs(_1643.x) + abs(_1643.y)) + abs(_1655)).xx;\n    if (_1655 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _1698 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _1705;\n    if (_1698)\n    {\n        _1705 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _1705 = _1698;\n    }\n    if (_1705)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
