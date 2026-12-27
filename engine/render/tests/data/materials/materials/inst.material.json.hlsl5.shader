{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "deeac43456ac9813a25e83bad4156030f2536224c398b61dff35f80c798ddae5",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6551[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _885_fa_camera_pos : packoffset(c0);\n    float4 _885_fa_ambient : packoffset(c1);\n    float4 _885_fa_base_color : packoffset(c2);\n    float4 _885_fa_emissive : packoffset(c3);\n    float4 _885_fa_model_emissive : packoffset(c4);\n    float4 _885_fa_pbr : packoffset(c5);\n    float4 _885_fa_maps : packoffset(c6);\n    float4 _885_fa_fog : packoffset(c7);\n    float4 _885_fa_fog_b : packoffset(c8);\n    float4 _885_fa_fog_c : packoffset(c9);\n    float4 _885_fa_counts : packoffset(c10);\n    float4 _885_fa_env_sky : packoffset(c11);\n    float4 _885_fa_env_horizon : packoffset(c12);\n    float4 _885_fa_time : packoffset(c13);\n    float4 _885_fa_cl_vpx : packoffset(c14);\n    float4 _885_fa_cl_vpy : packoffset(c15);\n    float4 _885_fa_cl_vpw : packoffset(c16);\n    float4 _885_fa_cl_fwd : packoffset(c17);\n    float4 _885_fa_cl_grid : packoffset(c18);\n    float4 _885_fa_cl_info : packoffset(c19);\n    float4 _885_fa_layers_a : packoffset(c20);\n    float4 _885_fa_layers_b : packoffset(c21);\n    float4 _885_fa_layers_c : packoffset(c22);\n    float4 _885_fa_layers_d : packoffset(c23);\n    float4 _885_fa_ct_a : packoffset(c24);\n    float4 _885_fa_ct_b : packoffset(c25);\n    float4 _885_fa_ct_vpx : packoffset(c26);\n    float4 _885_fa_ct_vpy : packoffset(c27);\n    float4 _885_fa_ct_vpw : packoffset(c28);\n    float4 _885_fa_ct_fwd : packoffset(c29);\n    float4 _885_fa_tr_a : packoffset(c30);\n    float4 _885_fa_tr_b : packoffset(c31);\n    float4 _885_fa_probe_sh[9] : packoffset(c32);\n    float4 _885_fa_atlas : packoffset(c41);\n    float4 _885_fa_rpa_tile : packoffset(c42);\n    float4 _885_fa_rpa_pos : packoffset(c43);\n    float4 _885_fa_rpa_bx : packoffset(c44);\n    float4 _885_fa_rpa_by : packoffset(c45);\n    float4 _885_fa_rpa_bz : packoffset(c46);\n    float4 _885_fa_rpb_tile : packoffset(c47);\n    float4 _885_fa_rpb_pos : packoffset(c48);\n    float4 _885_fa_rpb_bx : packoffset(c49);\n    float4 _885_fa_rpb_by : packoffset(c50);\n    float4 _885_fa_rpb_bz : packoffset(c51);\n    float4 _885_fa_gi : packoffset(c52);\n    float4 _885_fa_gi_px : packoffset(c53);\n    float4 _885_fa_retro : packoffset(c54);\n    float4 _885_fa_retro_b : packoffset(c55);\n    float4 _885_fa_layers_e : packoffset(c56);\n    float4 _885_fa_layers_f : packoffset(c57);\n    float4 _885_fa_leaf_a : packoffset(c58);\n    float4 _885_fa_leaf_b : packoffset(c59);\n    float4 _885_fa_weather : packoffset(c60);\n    float4 _885_fa_weather2 : packoffset(c61);\n    float4 _885_fa_vt[5] : packoffset(c62);\n    float4 _885_fa_weather3 : packoffset(c67);\n    float4 _885_fa_weather4 : packoffset(c68);\n    float4 _885_fa_camera_pos_r : packoffset(c69);\n    float4 _885_fa_stereo_px : packoffset(c70);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2574_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2574_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2574_fa_shadow_info[4] : packoffset(c20);\n    float4 _2574_fa_shadow_split : packoffset(c24);\n    float4 _2574_fa_shadow_cfg : packoffset(c25);\n    float4 _2574_fa_shadow_bias : packoffset(c26);\n    float4 _2574_fa_shadow_eye : packoffset(c27);\n    float4 _2574_fa_shadow_fwd : packoffset(c28);\n    float4 _2574_fa_shadow_lcfg : packoffset(c29);\n    float4 _2574_fa_vsm_win[12] : packoffset(c30);\n    float4 _2574_fa_vsm_ax : packoffset(c42);\n    float4 _2574_fa_vsm_ay : packoffset(c43);\n    float4 _2574_fa_vsm_az : packoffset(c44);\n    float4 _2574_fa_vsm_sel : packoffset(c45);\n    float4 _2574_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _9773_boost : packoffset(c0);\n    float _9773_fa_pad0 : packoffset(c0.y);\n    float _9773_fa_pad1 : packoffset(c0.z);\n    float _9773_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float3 fa_lm : TEXCOORD7;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\nstatic float raise;\nstatic float4 tint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _10227;\n    if (_885_fa_retro_b.z > 0.5f)\n    {\n        _10227 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10227 = uv;\n    }\n    return _10227;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1836 = _885_fa_cl_info.x < 0.0f;\n    bool _1843;\n    if (!_1836)\n    {\n        _1843 = _885_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1843 = _1836;\n    }\n    bool _1851;\n    if (!_1843)\n    {\n        _1851 = _885_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1851 = _1843;\n    }\n    bool _1858;\n    if (!_1851)\n    {\n        _1858 = _885_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1858 = _1851;\n    }\n    bool _1865;\n    if (!_1858)\n    {\n        _1865 = _885_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1865 = _1858;\n    }\n    if (_1865)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1875 = float4(world_pos, 1.0f);\n    float _1881 = dot(_885_fa_cl_vpw, _1875);\n    if (!(_1881 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1903 = float2(dot(_885_fa_cl_vpx, _1875), dot(_885_fa_cl_vpy, _1875)) / _1881.xx;\n    int _1907 = int(_885_fa_cl_grid.x);\n    int _1911 = int(_885_fa_cl_grid.y);\n    int param = (int(_885_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_885_fa_cl_fwd.xyz, world_pos) + _885_fa_cl_fwd.w, _885_fa_cl_grid.w) / _885_fa_cl_grid.w) * _885_fa_cl_grid.z)), 0, int(_885_fa_cl_info.y) - 1) * _1911) + clamp(int(floor(((_1903.y * 0.5f) + 0.5f) * _885_fa_cl_grid.y)), 0, _1911 - 1)) * _1907)) + clamp(int(floor(((_1903.x * 0.5f) + 0.5f) * _885_fa_cl_grid.x)), 0, _1907 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1987 = fa_cluster_texel(param);\n    return int2(int(_1987.x), int(_1987.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _8531 = dot(_885_fa_ct_fwd.xyz, world_pos) + _885_fa_ct_fwd.w;\n    float _8534 = fwidth(_8531);\n    bool _8537 = _885_fa_ct_b.y > 0.5f;\n    bool _8544;\n    if (!_8537)\n    {\n        _8544 = _885_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _8544 = _8537;\n    }\n    if (_8544)\n    {\n        fa_rt_slope = min(1.5f * _8534, 0.100000001490116119384765625f * _8531);\n    }\n    fa_cl_ndir = int(_885_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8559 = fa_cluster_lookup(param);\n    fa_cl_slot = _8559.x;\n    fa_cl_local = _8559.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _9797;\n    if (info.x < 0.0f)\n    {\n        _9797 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _9797 = info.x;\n    }\n    int _9808 = int(_9797);\n    int param = _9808 + (level >> 1);\n    float4 _9815 = fa_vt_texel(param);\n    float2 _9820;\n    if ((level & 1) == 0)\n    {\n        _9820 = _9815.xy;\n    }\n    else\n    {\n        _9820 = _9815.zw;\n    }\n    float2 _9838 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _9841 = frac(uv);\n    float2 _9855 = min(floor((_9841 * _9838) * 0.0078125f.xx), ceil(_9838 * 0.0078125f.xx) - 1.0f.xx);\n    int _9871 = (int(_9820.x) + (int(_9855.y) * int(_9820.y))) + int(_9855.x);\n    int param_1 = (_9808 + 8) + (_9871 >> 2);\n    float4 _9879 = fa_vt_texel(param_1);\n    int _9882 = _9871 & 3;\n    float _9886;\n    if (_9882 == 0)\n    {\n        _9886 = _9879.x;\n    }\n    else\n    {\n        float _9894;\n        if (_9882 == 1)\n        {\n            _9894 = _9879.y;\n        }\n        else\n        {\n            float _9902;\n            if (_9882 == 2)\n            {\n                _9902 = _9879.z;\n            }\n            else\n            {\n                _9902 = _9879.w;\n            }\n            _9894 = _9902;\n        }\n        _9886 = _9894;\n    }\n    float _9916 = max(_9886 - 1.0f, 0.0f);\n    float _9921 = floor(_9916 * 0.000244140625f);\n    float _9926 = _9916 - (_9921 * 4096.0f);\n    float _9930 = floor(_9926 * 0.015625f);\n    float2 _9946 = max(floor(info.yz * exp2(-_9921)), 1.0f.xx);\n    return float4((((float2(_9926 - (_9930 * 64.0f), _9930) * 136.0f) + 4.0f.xx) + clamp((_9841 * _9946) - (min(floor(_9855 * exp2(float(level) - _9921)), ceil(_9946 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _9946 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _9999 = dx * info.yz;\n    float2 _10004 = dy * info.yz;\n    float _10008 = dot(_9999, _9999);\n    float _10012 = dot(_10004, _10004);\n    float _10033 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _10042 = clamp((0.5f * log2(max(max(min(_10008, _10012), max(_10008, _10012) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _10033);\n    float _10045 = floor(_10042);\n    weight = _10042 - _10045;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_10045);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_10045 + 1.0f, _10033));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _10072 = dx * tap.zw;\n    float2 _10077 = dy * tap.zw;\n    float _10085 = max(length(_10072), length(_10077)) * side;\n    float _10089;\n    if (_10085 > 4.0f)\n    {\n        _10089 = 4.0f / _10085;\n    }\n    else\n    {\n        _10089 = 1.0f;\n    }\n    return float4(_10072 * _10089, _10077 * _10089);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _10131 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _10137 = min(_10131, 128.0f.xx - _10131);\n    float3 _10150 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _10158 = (min(_10137.x, _10137.y) < 2.0f).xxx;\n    return float4(float3(_10158.x ? 0.0f.xxx.x : _10150.x, _10158.y ? 0.0f.xxx.y : _10150.y, _10158.z ? 0.0f.xxx.z : _10150.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _10211 = fa_linear_to_srgb(param);\n        c = _10211;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _10219 = fa_srgb_to_linear(param_1);\n            c = _10219;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _691;\n    if (i.front_facing)\n    {\n        _691 = i.world_normal;\n    }\n    else\n    {\n        _691 = -i.world_normal;\n    }\n    float3 _715 = normalize(i.world_tangent.xyz - (_691 * dot(_691, i.world_tangent.xyz)));\n    float3 _742 = normalize(((_715 * m.x) + ((cross(_691, _715) * i.world_tangent.w) * m.y)) + (_691 * m.z));\n    float3 _745;\n    if (i.front_facing)\n    {\n        _745 = _742;\n    }\n    else\n    {\n        _745 = -_742;\n    }\n    return _745;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _10356 = ddx(i.uv);\n    float2 _10360 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_885_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _885_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _10356;\n        float2 param_3 = _10360;\n        float param_4 = _885_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _10356;\n        float2 param_9 = _10360;\n        float4 param_10 = param_5;\n        float param_11 = _885_fa_vt[0].w;\n        float4 _10400 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _10356;\n        float2 param_13 = _10360;\n        float4 param_14 = param_6;\n        float param_15 = _885_fa_vt[0].w;\n        float4 _10411 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _10400.xy, _10400.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _10411.xy, _10411.zw), param_7.xxxx);\n        if (_885_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _885_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _885_fa_env_horizon.w);\n    }\n    float param_19 = _885_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _10470 = fa_tex_fix(param_21, param_22);\n    float4 _14373 = base_t;\n    _14373.x = _10470.x;\n    _14373.y = _10470.y;\n    _14373.z = _10470.z;\n    base_t = _14373;\n    float4 _10484 = (_14373 * _885_fa_base_color) * i.vertex_color;\n    float3 _14033 = i.world_normal;\n    float2 _14056 = 0.0f.xx;\n    if (_885_fa_maps.z > 0.5f)\n    {\n        float2 _10504 = ddx(i.uv);\n        float2 _10508 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_885_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _885_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _10504;\n            float2 param_26 = _10508;\n            float param_27 = _885_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _10504;\n            float2 param_32 = _10508;\n            float4 param_33 = param_28;\n            float param_34 = _885_fa_vt[1].w;\n            float4 _10547 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _10504;\n            float2 param_36 = _10508;\n            float4 param_37 = param_29;\n            float param_38 = _885_fa_vt[1].w;\n            float4 _10558 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _10547.xy, _10547.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _10558.xy, _10558.zw), param_30.xxxx);\n            if (_885_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _885_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _885_fa_env_horizon.w);\n        }\n        float param_42 = _885_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _10617 = fa_tex_fix(param_44, param_45);\n        float3 m = (_10617 * 2.0f) - 1.0f.xxx;\n        bool _10624 = _885_fa_layers_f.w > 0.5f;\n        bool _10631;\n        if (_10624)\n        {\n            _10631 = _885_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _10631 = _10624;\n        }\n        if (_10631)\n        {\n            _14056 = m.xy;\n        }\n        else\n        {\n            float3 _10640 = m;\n            float2 _10642 = _10640.xy * _885_fa_maps.x;\n            float3 _14382 = _10640;\n            _14382.x = _10642.x;\n            _14382.y = _10642.y;\n            m = _14382;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _14382;\n            _14033 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _10656 = ddx(i.uv);\n    float2 _10660 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_885_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _885_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _10656;\n        float2 param_51 = _10660;\n        float param_52 = _885_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _10656;\n        float2 param_57 = _10660;\n        float4 param_58 = param_53;\n        float param_59 = _885_fa_vt[2].w;\n        float4 _10699 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _10656;\n        float2 param_61 = _10660;\n        float4 param_62 = param_54;\n        float param_63 = _885_fa_vt[2].w;\n        float4 _10710 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _10699.xy, _10699.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _10710.xy, _10710.zw), param_55.xxxx);\n        if (_885_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _885_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _885_fa_env_horizon.w);\n    }\n    float param_67 = _885_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _10768 = fa_tex_fix(param_69, param_70);\n    float4 _14386 = mrt;\n    _14386.x = _10768.x;\n    _14386.y = _10768.y;\n    _14386.z = _10768.z;\n    mrt = _14386;\n    float2 _10792 = ddx(i.uv);\n    float2 _10796 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_885_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _885_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _10792;\n        float2 param_74 = _10796;\n        float param_75 = _885_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _10792;\n        float2 param_80 = _10796;\n        float4 param_81 = param_76;\n        float param_82 = _885_fa_vt[3].w;\n        float4 _10835 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _10792;\n        float2 param_84 = _10796;\n        float4 param_85 = param_77;\n        float param_86 = _885_fa_vt[3].w;\n        float4 _10846 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _10835.xy, _10835.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _10846.xy, _10846.zw), param_78.xxxx);\n        if (_885_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _885_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _885_fa_env_horizon.w);\n    }\n    float param_90 = _885_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _10905 = fa_tex_fix(param_92, param_93);\n    float2 _10917 = ddx(i.uv);\n    float2 _10921 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_885_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _885_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _10917;\n        float2 param_97 = _10921;\n        float param_98 = _885_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _10917;\n        float2 param_103 = _10921;\n        float4 param_104 = param_99;\n        float param_105 = _885_fa_vt[4].w;\n        float4 _10960 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _10917;\n        float2 param_107 = _10921;\n        float4 param_108 = param_100;\n        float param_109 = _885_fa_vt[4].w;\n        float4 _10971 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _10960.xy, _10960.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _10971.xy, _10971.zw), param_101.xxxx);\n        if (_885_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _885_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _885_fa_env_horizon.w);\n    }\n    float param_113 = _885_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _11035 = fa_tex_fix(param_115, param_116);\n    float _14038 = _885_fa_layers_a.x;\n    float _14039 = _885_fa_layers_a.y;\n    float _14042 = _885_fa_layers_a.z;\n    float _14041 = _885_fa_layers_b.w;\n    float _14044 = _885_fa_layers_c.x;\n    if (_885_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_885_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _14038 *= _10905.y;\n            _14039 *= _10905.z;\n            _14041 *= occ_t.w;\n        }\n        if (_885_fa_layers_c.z > 1.5f)\n        {\n            _14042 *= mrt.x;\n            _14044 *= mrt.w;\n        }\n    }\n    Surface _14083 = { _10484.xyz, _10484.w, _14033, clamp(_885_fa_pbr.x * _10768.z, 0.0f, 1.0f), clamp(_885_fa_pbr.y * _10768.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_885_fa_maps.y * (_10905.x - 1.0f)), _885_fa_emissive.xyz + (_885_fa_model_emissive.xyz * _11035), _14038, _14039, _885_fa_layers_b.xyz, _14041, _14042, _885_fa_layers_a.w, _14044, _885_fa_layers_c.y, _885_fa_layers_d.xyz, _885_fa_tr_a.x, _885_fa_tr_a.y, _885_fa_tr_b.xyz, _885_fa_tr_a.z, _885_fa_layers_e.x, _885_fa_layers_e.y, _885_fa_layers_e.z, _885_fa_layers_f.xyz, _885_fa_layers_e.w, _14056 };\n    return _14083;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * _9773_boost);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2067 = rect.zw - rect.xy;\n    float2 _2071 = _2067 * atlas;\n    float2 _2075 = ddx * _2071;\n    float2 _2079 = ddy * _2071;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2067), clamp(0.5f * log2(max(max(dot(_2075, _2075), dot(_2079, _2079)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2112 = _885_fa_counts.y < 0.5f;\n    bool _2119;\n    if (!_2112)\n    {\n        _2119 = _885_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2119 = _2112;\n    }\n    if (_2119)\n    {\n        return;\n    }\n    float3 _2125 = ddx(world_pos);\n    float3 _2128 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2132 = fa_cluster_texel(param);\n    int _2136 = int(_2132.w);\n    if (_2136 < 1)\n    {\n        return;\n    }\n    int _2146 = int(_885_fa_counts.y + 0.5f);\n    int param_1 = _2146;\n    float4 _2150 = fa_light_texel(param_1);\n    float2 _2153 = _2150.yz;\n    int _2157 = int(_2150.w);\n    int param_2 = _2146 + 1;\n    float4 _2162 = fa_light_texel(param_2);\n    float _2163 = _2162.x;\n    int _2169 = int(_885_fa_counts.w + 0.5f) - 1;\n    int _2173 = int(_2132.z);\n    float3 _2438;\n    for (int k = 0; k < _2136; k++)\n    {\n        int _2186 = _2173 + k;\n        int param_3 = _2157 + (_2186 >> 2);\n        int _2203 = (_2146 + 2) + (int(fa_light_texel(param_3)[_2186 & 3]) * 7);\n        int param_4 = _2203 + 6;\n        float4 _2208 = fa_light_texel(param_4);\n        if (((int(_2208.w + 0.5f) >> _2169) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2203;\n        float4 _2223 = fa_light_texel(param_5);\n        int param_6 = _2203 + 1;\n        float4 _2228 = fa_light_texel(param_6);\n        int param_7 = _2203 + 2;\n        float4 _2233 = fa_light_texel(param_7);\n        float3 _2236 = _2223.xyz;\n        float _2241 = dot(_2236, world_pos) + _2223.w;\n        float3 _2243 = _2228.xyz;\n        float _2248 = dot(_2243, world_pos) + _2228.w;\n        float3 _2250 = _2233.xyz;\n        float _2255 = dot(_2250, world_pos) + _2233.w;\n        bool _2260 = abs(_2241) > 0.5f;\n        bool _2268;\n        if (!_2260)\n        {\n            _2268 = abs(_2248) > 0.5f;\n        }\n        else\n        {\n            _2268 = _2260;\n        }\n        bool _2276;\n        if (!_2268)\n        {\n            _2276 = abs(_2255) > 0.5f;\n        }\n        else\n        {\n            _2276 = _2268;\n        }\n        if (_2276)\n        {\n            continue;\n        }\n        float _2291 = clamp(dot(geo_normal, normalize(_2250)) * _2208.z, 0.0f, 1.0f);\n        if (_2291 <= 0.0f)\n        {\n            continue;\n        }\n        float _2311 = (clamp((0.5f - abs(_2255)) * 10.0f, 0.0f, 1.0f) * _2291) * _2208.x;\n        float2 _2319 = float2(_2241 + 0.5f, 0.5f - _2248);\n        float2 _2329 = float2(dot(_2236, _2125), dot(_2243, _2125));\n        float2 _2339 = float2(dot(_2236, _2128), dot(_2243, _2128));\n        int param_8 = _2203 + 5;\n        float4 _2344 = fa_light_texel(param_8);\n        int param_9 = _2203 + 3;\n        float4 _2349 = fa_light_texel(param_9);\n        int param_10 = _2203 + 4;\n        float4 _2354 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2344.xyz;\n        bool _2364 = _2349.z > _2349.x;\n        if (_2364)\n        {\n            float4 param_11 = _2349;\n            float2 param_12 = _2319;\n            float2 param_13 = _2153;\n            float2 param_14 = _2329;\n            float2 param_15 = _2339;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2163 > 0.5f) && (_2163 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2390 = fa_dc_to_linear(param_16);\n                float4 _14134 = tx;\n                _14134.x = _2390.x;\n                _14134.y = _2390.y;\n                _14134.z = _2390.z;\n                tx = _14134;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2311 * tex_a) * _2344.w, 0.0f, 1.0f).xxx);\n        if (_2354.z > _2354.x)\n        {\n            float4 param_17 = _2354;\n            float2 param_18 = _2319;\n            float2 param_19 = _2153;\n            float2 param_20 = _2329;\n            float2 param_21 = _2339;\n            float4 _2434 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2163 > 1.5f)\n            {\n                float3 param_22 = _2434.xyz;\n                float3 _2444 = fa_dc_to_srgb(param_22);\n                _2438 = _2444;\n            }\n            else\n            {\n                _2438 = _2434.xyz;\n            }\n            float3 _2453 = (_2438 * 2.0f) - 1.0f.xxx;\n            float2 _2458 = _2453.xy * _2208.y;\n            float3 _2480 = (normalize(_2236) * _2458.x) + (normalize(_2243) * _2458.y);\n            float3 _2483 = normalize(normal);\n            normal = normalize(lerp(_2483, normalize((_2483 * max(_2453.z, 0.0500000007450580596923828125f)) + (_2480 - (_2483 * dot(_2483, _2480)))), clamp(_2311 * (_2364 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _11364 = ix < org.x;\n    bool _11373;\n    if (!_11364)\n    {\n        _11373 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _11373 = _11364;\n    }\n    bool _11381;\n    if (!_11373)\n    {\n        _11381 = iz < org.y;\n    }\n    else\n    {\n        _11381 = _11373;\n    }\n    bool _11390;\n    if (!_11381)\n    {\n        _11390 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11390 = _11381;\n    }\n    if (_11390)\n    {\n        return 0.0f;\n    }\n    int _11400 = ((ix & 31) * 32) + (iz & 31);\n    int _11405 = base + (_11400 >> 2);\n    float4 _11416 = fa_light_tex.Load(int3(int2(_11405 & 1023, _11405 >> 10), 0));\n    int _11419 = _11400 & 3;\n    float _11423;\n    if (_11419 == 0)\n    {\n        _11423 = _11416.x;\n    }\n    else\n    {\n        float _11431;\n        if (_11419 == 1)\n        {\n            _11431 = _11416.y;\n        }\n        else\n        {\n            float _11439;\n            if (_11419 == 2)\n            {\n                _11439 = _11416.z;\n            }\n            else\n            {\n                _11439 = _11416.w;\n            }\n            _11431 = _11439;\n        }\n        _11423 = _11431;\n    }\n    return float(y < (_11423 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_885_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _11469 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _11474 = _11469.xz - 0.5f.xx;\n    float2 _11477 = floor(_11474);\n    float2 _11481 = _11474 - _11477;\n    int _11485 = int(_11477.x);\n    int _11489 = int(_11477.y);\n    int _11493 = int(_885_fa_weather3.x);\n    int2 _11501 = int2(int(_885_fa_weather3.y), int(_885_fa_weather3.z));\n    int param = _11485;\n    int param_1 = _11489;\n    float _11509 = _11469.y;\n    float param_2 = _11509;\n    int param_3 = _11493;\n    int2 param_4 = _11501;\n    int _11517 = _11485 + 1;\n    int param_5 = _11517;\n    int param_6 = _11489;\n    float param_7 = _11509;\n    int param_8 = _11493;\n    int2 param_9 = _11501;\n    int _11531 = _11489 + 1;\n    int param_10 = _11485;\n    int param_11 = _11531;\n    float param_12 = _11509;\n    int param_13 = _11493;\n    int2 param_14 = _11501;\n    int param_15 = _11517;\n    int param_16 = _11531;\n    float param_17 = _11509;\n    int param_18 = _11493;\n    int2 param_19 = _11501;\n    float _11561 = _11481.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _11561), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _11561), _11481.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _885_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _11151 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _11161 = _11151 + dot(_11151, _11151.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_11161.x + _11161.y) * _11161.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _11175 = floor(p);\n    float2 _11178 = frac(p);\n    float2 _11186 = (_11178 * _11178) * (3.0f.xx - (_11178 * 2.0f));\n    float2 _11191 = mod(_11175, period.xx);\n    float2 _11198 = mod(_11175 + 1.0f.xx, period.xx);\n    float2 param = _11191;\n    float2 param_1 = float2(_11198.x, _11191.y);\n    float _11210 = _11186.x;\n    float2 param_2 = float2(_11191.x, _11198.y);\n    float2 param_3 = _11198;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _11210), lerp(fa_hash21(param_2), fa_hash21(param_3), _11210), _11186.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _11253 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_11253 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _11261 = xz * 3.0f;\n    float2 _11267 = mod(floor(_11261), 3840.0f.xx);\n    float2 param = _11267 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _11285 = frac(_11261) - 0.5f.xx;\n    float2 param_1 = _11267 + 3.0f.xx;\n    float2 param_2 = _11267 + 29.0f.xx;\n    float2 _11303 = _11285 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _11267 + 17.0f.xx;\n    float _11315 = frac((_885_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _11318 = length(_11303);\n    float _11323 = _11318 - (_11315 * 0.3499999940395355224609375f);\n    return (_11303 / max(_11318, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_11323 * 70.0f) * (((1.0f - _11315) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_11323)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_11285.x), abs(_11285.y))))) * _11253);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _11577 = clamp(_885_fa_weather.x, 0.0f, 1.0f);\n    float wet = _11577;\n    float _11581 = clamp(_885_fa_weather.y, 0.0f, 1.0f);\n    float snow = _11581;\n    float _11585 = clamp(_885_fa_weather.w, 0.0f, 1.0f);\n    float pud = _11585;\n    if (((_11577 <= 0.0f) && (_11581 <= 0.0f)) && (_11585 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _11603 = 1.0f - fa_shelter(param);\n    float _11605 = wet;\n    float _11606 = _11605 * _11603;\n    wet = _11606;\n    float _11608 = snow;\n    float _11609 = _11608 * _11603;\n    snow = _11609;\n    float _11611 = pud;\n    float _11612 = _11611 * _11603;\n    pud = _11612;\n    if (((_11606 <= 0.0f) && (_11609 <= 0.0f)) && (_11612 <= 0.0f))\n    {\n        return;\n    }\n    float3 _11627 = s.normal;\n    float _11631 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_11627).y);\n    float _11634 = s.metallic;\n    float _11636 = 1.0f - clamp(_11634, 0.0f, 1.0f);\n    float _11640 = 1.0f - _11631;\n    float _11641 = wet * _11640;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _11641) * _11636));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _11641);\n    float _11664 = (0.300000011920928955078125f * _11641) * _11636;\n    if (_11664 > s.clearcoat)\n    {\n        s.clearcoat = _11664;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _11677;\n    if (pud > 0.0f)\n    {\n        _11677 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _11677 = 0.0f;\n    }\n    if (_11677 > 0.0f)\n    {\n        float2 _11695 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _11695 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_11695 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _11728 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _11677) * _11640;\n        if (_11728 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _11728.xxx);\n            float _11743 = clamp(_885_fa_weather2.x, 0.0f, 1.0f);\n            if (_11743 > 0.0f)\n            {\n                float2 param_5 = _11695;\n                float param_6 = _11743;\n                float param_7 = fa_footprint;\n                float2 _11755 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_11755.x, 0.0f, _11755.y) * _11728);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _11728));\n            s.metallic *= (1.0f - _11728);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _11728);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _11728);\n            s.clearcoat = max(s.clearcoat, _11728);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_885_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_11631 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _11640;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _11631);\n    s.clearcoat *= _11640;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6476 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6484 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6487 = int(_6476);\n    int _6490 = int(_6484);\n    float _6500 = _6484 - float(_6490);\n    int _6555 = (_6487 * 9) + _6490;\n    int _6575 = ((_6487 + 1) * 9) + _6490;\n    return lerp(lerp(_6551[_6555], _6551[_6555 + 1], _6500), lerp(_6551[_6575], _6551[_6575 + 1], _6500), _6476 - float(_6487));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _13942 = false;\n    float _13943 = 1.0f;\n    float _13944 = 1.0f;\n    float _13945 = 1.0f;\n    float _13946 = 0.0f;\n    float _13947 = 0.0f;\n    float _13948 = 0.0f;\n    float _13949 = 0.0f;\n    float _13951 = 1.0f;\n    bool _13952 = false;\n    float3 _13953 = 0.0f.xxx;\n    float _13954 = 1.0f;\n    float _13955 = 1.0f;\n    float _13956 = 1.0f;\n    float _13957 = 0.0f;\n    float _13958 = 0.0f;\n    float3 _13959 = float3(1.0f, 0.0f, 0.0f);\n    float3 _13960 = float3(0.0f, 0.0f, 1.0f);\n    float _13961 = 1.0f;\n    float _13962 = 1.0f;\n    bool _13963 = false;\n    float _13964 = 0.0f;\n    float3 _13965 = float3(1.0f, 0.0f, 0.0f);\n    float _13966 = 0.0f;\n    float _13967 = 0.0f;\n    float3 _13968 = 1.0f.xxx;\n    float _13969 = 0.0f;\n    float _6634 = clamp(s.specular, 0.0f, 1.0f);\n    float _6638 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6643 = (_6634 != 1.0f) || (_6638 != 1.5f);\n    bool _6651;\n    if (!_6643)\n    {\n        _6651 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6651 = _6643;\n    }\n    if (_6651)\n    {\n        float _6659 = (_6638 - 1.0f) / (_6638 + 1.0f);\n        f0 = lerp(min((_6659 * _6659).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6634, s.albedo, metallic.xxx);\n        _13943 = lerp(_6634, 1.0f, metallic);\n        _13942 = true;\n    }\n    float _6686 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6686 > 0.0f)\n    {\n        float _6694 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _13946 = _6686;\n        _13947 = _6694;\n        float _6701 = _6694 * _6694;\n        _13948 = _6701;\n        _13949 = _6701 * _6701;\n        float _6713 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _13951 = _6713;\n        _13944 = 1.0f - (_6686 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6713, 0.0f, 1.0f), 5.0f))));\n        _13942 = true;\n    }\n    float3 _6732 = max(s.sheen_color, 0.0f.xxx);\n    float _6741 = max(_6732.x, max(_6732.y, _6732.z));\n    if (_6741 > 0.0f)\n    {\n        float _6749 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _13952 = true;\n        _13953 = _6732;\n        _13954 = _6749;\n        _13955 = _6749 * _6749;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6749;\n        float _6766 = fa_sheen_albedo(param, param_1);\n        _13957 = _6766;\n        _13956 = 1.0f - min(_6741 * _6766, 1.0f);\n        _13942 = true;\n    }\n    _13945 = _13944 * _13956;\n    float _6785 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6785 != 0.0f)\n    {\n        float3 _6800 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6800;\n        if (dot(_6800, _6800) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6812 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6812.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6812.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6812.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6816 = t;\n        float3 _6817 = normalize(_6816);\n        t = _6817;\n        float3 _6842 = normalize((_6817 * cos(s.anisotropy_rotation)) + ((cross(n, _6817) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _13959 = _6842;\n        _13960 = cross(n, _6842);\n        float _6852 = roughness * roughness;\n        float _6858 = lerp(_6852, 1.0f, _6785 * _6785);\n        bool _6860 = _6785 > 0.0f;\n        _13961 = _6860 ? _6858 : _6852;\n        _13962 = _6860 ? _6852 : _6858;\n        _13958 = _6785;\n        _13942 = true;\n    }\n    float _6877 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6877 > 0.0f)\n    {\n        float3 _6892 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6892;\n        if (dot(_6892, _6892) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6903 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6903.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6903.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6903.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6907 = t_1;\n        float3 _6908 = normalize(_6907);\n        t_1 = _6908;\n        float3 _6917 = cross(n, _6908) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _13965 = normalize((t_1 * s.hair_flow.x) + (_6917 * s.hair_flow.y));\n        }\n        else\n        {\n            _13965 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6917 * sin(s.anisotropy_rotation)));\n        }\n        _13963 = true;\n        _13964 = _6877;\n        _13966 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _13967 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _13968 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _13969 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6877;\n        _13942 = true;\n    }\n    FaLayers _13998 = { _13942, _13943, _13944, _13945, _13946, _13947, _13948, _13949, i.world_normal, _13951, _13952, _13953, _13954, _13955, _13956, _13957, _13958, _13959, _13960, _13961, _13962, _13963, _13964, _13965, _13966, _13967, _13968, _13969 };\n    return _13998;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5695_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5695_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_885_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5636 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5636;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_885_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6288 = (1.0f - _885_fa_rpa_tile.w) - _885_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6293 = _885_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6288 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6293)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _885_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6288;\n            }\n        }\n        else\n        {\n            amb = _885_fa_ambient.xyz * _6288;\n        }\n    }\n    bool _6343 = _885_fa_rpa_tile.w > 0.0f;\n    if (_6343)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _885_fa_rpa_tile.xy;\n            float param_4 = _885_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _885_fa_rpa_tile.w);\n        }\n    }\n    bool _6374 = _885_fa_rpb_tile.w > 0.0f;\n    if (_6374)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _885_fa_rpb_tile.xy;\n            float param_7 = _885_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _885_fa_rpb_tile.w);\n        }\n    }\n    if ((_6293 || _6343) || _6374)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5656 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5659 = _5656.x;\n    float _5661 = _5656.z;\n    float2 e = float2(_5659, _5661);\n    if (_5656.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5661)) * ((_5659 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5659)) * ((_5661 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _11843 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _11848 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _11853 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _11858 = fa_light_texel(param_3);\n    bool _11861 = _11858.z < 0.5f;\n    bool _11869;\n    if (!_11861)\n    {\n        _11869 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _11869 = _11861;\n    }\n    if (_11869)\n    {\n        return 0.0f.xxx;\n    }\n    float _11876 = max(_11843.w, 9.9999997473787516355514526367188e-05f);\n    float3 _11879 = _11848.xyz;\n    float3 _11883 = _11843.xyz;\n    float3 _11887 = (fa_world_pos - _11883) / _11876.xxx;\n    float3 _11896 = min(_11887 + 0.5f.xxx, (_11879 - 0.5f.xxx) - _11887);\n    float _11905 = min(_11896.x, min(_11896.y, _11896.z));\n    if (!(_11905 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _11920 = _11879 - 1.0f.xxx;\n    float3 _11921 = clamp(_11887, 0.0f.xxx, _11920);\n    float3 _11929 = min(floor(_11921), max(_11879 - 2.0f.xxx, 0.0f.xxx));\n    float3 _11933 = _11921 - _11929;\n    float3 _11944 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _11876));\n    int _11949 = int(_11853.y + 0.5f);\n    float _11954 = 0.3257350027561187744140625f * n.y;\n    float _11958 = 0.3257350027561187744140625f * n.z;\n    float _11962 = 0.3257350027561187744140625f * n.x;\n    float _11969 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _11976 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _11985 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _11992 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _12005 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _12012 = 8 + int(_11858.w);\n    float _12039;\n    float _12052;\n    float _12066;\n    for (int k = 0; k < _12012; k++)\n    {\n        float _12025 = float(k & 1);\n        float _12029 = float((k >> 1) & 1);\n        float _12033 = float((k >> 2) & 1);\n        if (_12025 > 0.5f)\n        {\n            _12039 = _11933.x;\n        }\n        else\n        {\n            _12039 = 1.0f - _11933.x;\n        }\n        if (_12029 > 0.5f)\n        {\n            _12052 = _11933.y;\n        }\n        else\n        {\n            _12052 = 1.0f - _11933.y;\n        }\n        if (_12033 > 0.5f)\n        {\n            _12066 = _11933.z;\n        }\n        else\n        {\n            _12066 = 1.0f - _11933.z;\n        }\n        float _12076 = (_12039 * _12052) * _12066;\n        if (!(_12076 > 0.0f))\n        {\n            continue;\n        }\n        float3 _12089 = min(_11929 + float3(_12025, _12029, _12033), _11920);\n        int _12109 = int(((_11853.x + _12089.x) + (_11848.x * (_12089.y + (_11848.y * _12089.z)))) + 0.5f);\n        float2 _12123 = float2(float(_12109 % _11949) * 10.0f, 1024.0f + (float(_12109 / _11949) * 11.0f));\n        float2 param_4 = _12123 + float2(9.5f, 10.5f);\n        float4 _12131 = fa_gi_fetch(param_4);\n        bool _12134 = _12131.y < 0.5f;\n        bool _12143;\n        if (!_12134)\n        {\n            _12143 = _12131.x > _11858.y;\n        }\n        else\n        {\n            _12143 = _12134;\n        }\n        if (_12143)\n        {\n            continue;\n        }\n        float3 _12155 = _11944 - (_11883 + (_12089 * _11876));\n        float _12158 = length(_12155);\n        float3 _12164 = _12155 / max(_12158, 9.9999997473787516355514526367188e-05f).xxx;\n        float _12174 = max(9.9999997473787516355514526367188e-05f, (dot(-_12164, n) + 1.0f) * 0.5f);\n        float w = _12076 * (_12174 * _12174);\n        float3 param_5 = _12164;\n        float2 param_6 = (_12123 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _12193 = fa_gi_fetch(param_6);\n        float _12200 = _12158 / max(_11853.z, 9.9999997473787516355514526367188e-05f);\n        float _12203 = _12193.x;\n        if (_12200 > _12203)\n        {\n            float _12216 = max(_12193.y - (_12203 * _12203), 0.0f);\n            float _12221 = _12200 - _12203;\n            float _12230 = _12216 / max(_12216 + (_12221 * _12221), 9.9999999600419720025001879548654e-13f);\n            w *= ((_12230 * _12230) * _12230);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _12123 + float2(0.5f, 10.5f);\n        float2 param_8 = _12123 + float2(1.5f, 10.5f);\n        float2 param_9 = _12123 + float2(2.5f, 10.5f);\n        float2 param_10 = _12123 + float2(3.5f, 10.5f);\n        float2 param_11 = _12123 + float2(4.5f, 10.5f);\n        float2 param_12 = _12123 + float2(5.5f, 10.5f);\n        float2 param_13 = _12123 + float2(6.5f, 10.5f);\n        float2 param_14 = _12123 + float2(7.5f, 10.5f);\n        float2 param_15 = _12123 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _11954)) + (fa_gi_fetch(param_9).xyz * _11958)) + (fa_gi_fetch(param_10).xyz * _11962)) + (fa_gi_fetch(param_11).xyz * _11969)) + (fa_gi_fetch(param_12).xyz * _11976)) + (fa_gi_fetch(param_13).xyz * _11985)) + (fa_gi_fetch(param_14).xyz * _11992)) + (fa_gi_fetch(param_15).xyz * _12005)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_11905 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _12354;\n    if (_885_fa_gi.z > 0.5f)\n    {\n        _12354 = _11858.x;\n    }\n    else\n    {\n        _12354 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_11853.w * _12354);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _12375 = _885_fa_stereo_px.x > 0.0f;\n    bool _12383;\n    if (_12375)\n    {\n        _12383 = gl_FragCoord.x >= _885_fa_stereo_px.x;\n    }\n    else\n    {\n        _12383 = _12375;\n    }\n    float4 _12384;\n    if (_12383)\n    {\n        _12384 = _885_fa_camera_pos_r;\n    }\n    else\n    {\n        _12384 = _885_fa_camera_pos;\n    }\n    float3 _12396 = normalize(_12384.xyz - fa_world_pos);\n    int _12401 = int(_885_fa_gi.x + 0.5f);\n    int _12406 = int(_885_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _12406) && (k < 8); k++)\n    {\n        int param = _12401 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _12396;\n        float3 _12431 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _12436 = param_3 * left;\n        acc += (_12431 * _12436);\n        left -= _12436;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_885_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _12465 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _12465;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_885_fa_gi_px.x > 0.5f)\n    {\n        float4 _12506 = float4(fa_world_pos, 1.0f);\n        float2 _12525 = float2(dot(_885_fa_ct_vpx, _12506), dot(_885_fa_ct_vpy, _12506)) / max(dot(_885_fa_ct_vpw, _12506), 9.9999997473787516355514526367188e-05f).xx;\n        float _12534;\n        if (_885_fa_ct_a.y > 0.5f)\n        {\n            _12534 = (_12525.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _12534 = 0.5f - (_12525.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_12525.x * 0.5f) + 0.5f, _12534) * _885_fa_ct_a.zw), int2(0, 0), int2(_885_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_885_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _885_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_885_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_885_fa_cl_info.x) + int(_885_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_885_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8464;\n    if (fa_lm.z > 0.5f)\n    {\n        _8464 = 0.0f;\n    }\n    else\n    {\n        _8464 = 1.0f - clamp(_885_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _8477 = _885_fa_gi_px.y > 0.5f;\n    if ((_8464 >= 1.0f) && (!_8477))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _8492 = fa_light_texel(param_1);\n    bool _8507;\n    if (_8477)\n    {\n        _8507 = (int(_8492.y + 0.5f) & (int(_885_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _8507 = _8477;\n    }\n    if (_8507)\n    {\n        return 0.0f;\n    }\n    bool _8512 = _8464 < 1.0f;\n    bool _8518;\n    if (_8512)\n    {\n        _8518 = _8492.w > 0.5f;\n    }\n    else\n    {\n        _8518 = _8512;\n    }\n    return _8518 ? _8464 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _8773 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _8779;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _8779 = normalize(_8773);\n    }\n    else\n    {\n        _8779 = normalize(_8773 - world_pos);\n    }\n    float3 _8794;\n    if (dot(gn, _8779) < 0.0f)\n    {\n        _8794 = -gn;\n    }\n    else\n    {\n        _8794 = gn;\n    }\n    return _8794;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _942_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _942_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1062 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1075 = (c - (ru * hx)) - p;\n        float3 _1081 = ru * (2.0f * hx);\n        float _1087 = max(dot(_1081, _1081), 9.9999999392252902907785028219223e-09f);\n        float _1091 = dot(_1075, _1081);\n        float t = clamp((-_1091) / _1087, 0.0f, 1.0f);\n        if (_1062)\n        {\n            float _1106 = dot(r, _1081);\n            float _1112 = _1087 - (_1106 * _1106);\n            if (abs(_1112) > (9.9999997473787516355514526367188e-06f * _1087))\n            {\n                t = clamp(((dot(r, _1075) * _1106) - _1091) / _1112, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1075) + (_1081 * t);\n    }\n    float3 q = p;\n    float _1144 = dot(r, axis);\n    bool _1152;\n    if (_1062)\n    {\n        _1152 = abs(_1144) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1152 = _1062;\n    }\n    if (_1152)\n    {\n        float _1162 = dot(c - p, axis) / _1144;\n        if (_1162 > 0.0f)\n        {\n            q = p + (r * _1162);\n        }\n    }\n    float3 _1175 = q - c;\n    float2 xy = float2(dot(_1175, ru), dot(_1175, uu));\n    if (shape > 0.5f)\n    {\n        float _1190 = length(xy);\n        if (_1190 > hx)\n        {\n            xy *= (hx / _1190);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _757 = abs(d);\n    float _759 = _757.x;\n    float _761 = _757.y;\n    bool _762 = _759 >= _761;\n    bool _770;\n    if (_762)\n    {\n        _770 = _759 >= _757.z;\n    }\n    else\n    {\n        _770 = _762;\n    }\n    int _771;\n    if (_770)\n    {\n        _771 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _785;\n        if (_761 >= _757.z)\n        {\n            _785 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _785 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _771 = _785;\n    }\n    return _771;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _981 = dot(d, right);\n    float _985 = dot(d, up);\n    float _996;\n    if (((_981 * _981) + (_985 * _985)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _996 = atan2(_985, _981) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _996 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_996 - floor(_996)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1228 = fa_light_base(param);\n    bool _1232 = _885_fa_ambient.w > 4.5f;\n    int param_1 = _1228;\n    float4 _1236 = fa_light_texel(param_1);\n    int param_2 = _1228 + 1;\n    float4 _1241 = fa_light_texel(param_2);\n    float _1244 = _1241.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1256 = _1232 && (_1244 > 2.5f);\n    fa_light_is_area = _1256;\n    bool _1258 = _1244 < 0.5f;\n    float3 l;\n    if (_1258)\n    {\n        l = normalize(_1236.xyz);\n        if (_1232)\n        {\n            int param_3 = _1228 + 6;\n            float4 _1272 = fa_light_texel(param_3);\n            if (_1272.z > 0.5f)\n            {\n                int param_4 = _1228 + 4;\n                float4 _1282 = fa_light_texel(param_4);\n                int param_5 = _1228 + 5;\n                float4 _1287 = fa_light_texel(param_5);\n                float2 param_6 = _1272.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1282.xyz) * _1282.w, (-dot(world_pos, _1287.xyz)) * _1287.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1317 = _1236.xyz;\n        float3 _1319 = _1317 - world_pos;\n        float3 to_light = _1319;\n        float _1322 = length(_1319);\n        float reach = _1322;\n        bool front = true;\n        if (_1256)\n        {\n            int param_8 = _1228 + 7;\n            reach = max(_1322 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1228 + 4;\n            float4 _1346 = fa_light_texel(param_9);\n            int param_10 = _1228 + 5;\n            float4 _1351 = fa_light_texel(param_10);\n            int param_11 = _1228 + 6;\n            float4 _1356 = fa_light_texel(param_11);\n            float _1357 = _1356.w;\n            int param_12 = _1228 + 2;\n            float3 _1364 = normalize(fa_light_texel(param_12).xyz);\n            bool _1366 = _1357 > 1.5f;\n            bool _1374;\n            if (!_1366)\n            {\n                _1374 = dot(_1364, to_light) < 0.0f;\n            }\n            else\n            {\n                _1374 = _1366;\n            }\n            front = _1374;\n            float3 r = 0.0f.xxx;\n            bool _1381 = _885_fa_stereo_px.x > 0.0f;\n            bool _1392;\n            if (_1381)\n            {\n                _1392 = gl_FragCoord.x >= _885_fa_stereo_px.x;\n            }\n            else\n            {\n                _1392 = _1381;\n            }\n            float4 _1393;\n            if (_1392)\n            {\n                _1393 = _885_fa_camera_pos_r;\n            }\n            else\n            {\n                _1393 = _885_fa_camera_pos;\n            }\n            float3 _1406 = _1393.xyz - world_pos;\n            bool _1410 = dot(n, n) > 0.5f;\n            bool _1418;\n            if (_1410)\n            {\n                _1418 = dot(_1406, _1406) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1418 = _1410;\n            }\n            if (_1418)\n            {\n                r = reflect(-normalize(_1406), normalize(n));\n            }\n            float3 param_13 = _1317;\n            float3 param_14 = _1364;\n            float3 param_15 = _1346.xyz;\n            float3 param_16 = _1351.xyz;\n            float param_17 = _1346.w;\n            float param_18 = _1351.w;\n            float param_19 = _1357;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1454 = length(to_light);\n        dist = _1454;\n        l = to_light / max(_1454, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1468 = reach / max(_1236.w, 0.001000000047497451305389404296875f);\n        float _1474 = clamp(1.0f - (_1468 * _1468), 0.0f, 1.0f);\n        float _1476;\n        if (front)\n        {\n            _1476 = _1474 * _1474;\n        }\n        else\n        {\n            _1476 = 0.0f;\n        }\n        atten = _1476;\n        bool _1487 = _1244 < 2.5f;\n        if ((_1244 > 1.5f) && _1487)\n        {\n            int param_22 = _1228 + 2;\n            float4 _1495 = fa_light_texel(param_22);\n            float _1505 = _1495.w;\n            int param_23 = _1228 + 3;\n            float4 _1510 = fa_light_texel(param_23);\n            float _1511 = _1510.x;\n            float cos_inner = _1511;\n            if (_1511 > 1.5f)\n            {\n                cos_inner = lerp(_1505, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1505, cos_inner, dot(-l, normalize(_1495.xyz)));\n        }\n        if (_1232 && (_1244 < 1.5f))\n        {\n            int param_24 = _1228 + 6;\n            float4 _1535 = fa_light_texel(param_24);\n            if (_1535.z > 0.5f)\n            {\n                float3 _1543 = -to_light;\n                int param_25 = _1228 + 4;\n                int param_26 = _1228 + 5;\n                float3 _1557 = fa_light_texel(param_25).xyz;\n                float3 _1561 = fa_light_texel(param_26).xyz;\n                float3 _1570 = float3(dot(_1543, _1557), dot(_1543, _1561), dot(_1543, cross(_1557, _1561)));\n                float3 param_27 = _1570;\n                int _1574 = fa_cube_face(param_27);\n                int param_28 = _1574;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1601 = float2(dot(_1570, cross(param_29, param_30)), dot(_1570, param_30)) / max(dot(_1570, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1605 = _1574 / 3;\n                float2 param_31 = _1535.xy + (float2(float(_1574 - (_1605 * 3)), float(_1605)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1601.x), 0.5f - (0.5f * _1601.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1228 + 7;\n            float4 _1635 = fa_light_texel(param_33);\n            if (_1635.z > 0.5f)\n            {\n                int param_34 = _1228 + 2;\n                int param_35 = _1228 + 4;\n                int param_36 = _1228 + 5;\n                float2 param_37 = _1635.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1232 && _1487)\n            {\n                int param_42 = _1228 + 6;\n                float4 _1682 = fa_light_texel(param_42);\n                int param_43 = _1228 + 7;\n                float4 _1687 = fa_light_texel(param_43);\n                bool _1690 = _1682.z > 0.5f;\n                bool _1697;\n                if (!_1690)\n                {\n                    _1697 = _1687.z > 0.5f;\n                }\n                else\n                {\n                    _1697 = _1690;\n                }\n                if (_1697)\n                {\n                    int param_44 = _1228 + 2;\n                    float4 _1704 = fa_light_texel(param_44);\n                    float3 _1708 = normalize(_1704.xyz);\n                    int param_45 = _1228 + 4;\n                    float4 _1713 = fa_light_texel(param_45);\n                    int param_46 = _1228 + 5;\n                    float4 _1718 = fa_light_texel(param_46);\n                    if (_1690)\n                    {\n                        float3 _1726 = -to_light;\n                        float _1733 = _1704.w;\n                        float _1749 = 0.5f / max(dot(_1726, _1708) * (sqrt(max(1.0f - (_1733 * _1733), 0.0f)) / max(_1733, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1682.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1726, _1713.xyz) * _1749), 0.5f - (dot(_1726, _1718.xyz) * _1749));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1687.z > 0.5f)\n                    {\n                        float2 param_49 = _1687.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1708;\n                        float3 param_52 = _1713.xyz;\n                        float3 param_53 = _1718.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _13930 = _1241.xyz * atten;\n    if (_1232)\n    {\n        _13930 *= fa_light_tint;\n    }\n    int _1818;\n    if (_1258)\n    {\n        _1818 = 0;\n    }\n    else\n    {\n        _1818 = ((_1244 > 1.5f) && (_1244 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _13941 = { l, _13930, atten, 1.0f, dist, _1818 };\n    return _13941;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2562;\n    if (i == 0)\n    {\n        _2562 = _2574_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2580;\n        if (i == 1)\n        {\n            _2580 = _2574_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2588;\n            if (i == 2)\n            {\n                _2588 = _2574_fa_shadow_split.z;\n            }\n            else\n            {\n                _2588 = _2574_fa_shadow_split.w;\n            }\n            _2580 = _2588;\n        }\n        _2562 = _2580;\n    }\n    return _2562;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2574_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3031 = fa_vsm_texel(param);\n    int _3034 = entry & 3;\n    float _3037;\n    if (_3034 == 0)\n    {\n        _3037 = _3031.x;\n    }\n    else\n    {\n        float _3045;\n        if (_3034 == 1)\n        {\n            _3045 = _3031.y;\n        }\n        else\n        {\n            float _3053;\n            if (_3034 == 2)\n            {\n                _3053 = _3031.z;\n            }\n            else\n            {\n                _3053 = _3031.w;\n            }\n            _3045 = _3053;\n        }\n        _3037 = _3045;\n    }\n    return _3037;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3080 = 0.125f * exp2(float(level));\n    float _3086 = exp2(float(got - level));\n    float _3109 = _3080 * _3086;\n    return float4(_2574_fa_vsm_win[got].xy + (floor((page + floor(((_2574_fa_vsm_win[level].xy - _2574_fa_vsm_win[got].xy) / _3080.xx) + 0.5f.xx)) / _3086.xx) * _3109), _3109, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3128 = 0.125f * exp2(float(level));\n    float2 _3137 = floor((at - _2574_fa_vsm_win[level].xy) / _3128.xx);\n    float _3139 = _3137.x;\n    bool _3140 = _3139 < 0.0f;\n    bool _3147;\n    if (!_3140)\n    {\n        _3147 = _3137.y < 0.0f;\n    }\n    else\n    {\n        _3147 = _3140;\n    }\n    bool _3154;\n    if (!_3147)\n    {\n        _3154 = _3139 >= 64.0f;\n    }\n    else\n    {\n        _3154 = _3147;\n    }\n    bool _3161;\n    if (!_3154)\n    {\n        _3161 = _3137.y >= 64.0f;\n    }\n    else\n    {\n        _3161 = _3154;\n    }\n    if (_3161)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3177 = (int2(_2574_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3137)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3177.y * 64) + _3177.x;\n    float _3189 = fa_vsm_entry(param, param_1);\n    if (_3189 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3201 = (int(_3189 + 0.5f) >> 14) & 15;\n    if (_3201 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3201;\n        float2 param_4 = _3137;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3189);\n    }\n    return float4(_2574_fa_vsm_win[level].xy + (_3137 * _3128), _3128, _3189);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3238 = int(found.w + 0.5f);\n    int _3246 = (_3238 & 16383) - 1;\n    int _3252 = int(_2574_fa_vsm_az.w + 0.5f);\n    float _3256 = found.z * 0.0078125f;\n    float _3261;\n    if (_2574_fa_shadow_bias.y > 0.0f)\n    {\n        _3261 = _2574_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3261 = found.z * 0.01171875f;\n    }\n    float _3274 = _3261 * b.z;\n    int _3300 = _3246 / _3252;\n    float2 _3311 = float2(float(_3246 - (_3300 * _3252)), float(_3300)) * 136.0f;\n    uv = ((_3311 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3274)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2574_fa_vsm_atlas.xy;\n    rect = float4((_3311 + 0.5f.xx) / _2574_fa_vsm_atlas.xy, (_3311 + 135.5f.xx) / _2574_fa_vsm_atlas.xy);\n    float _3345 = max(_2574_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3350;\n    if (_2574_fa_shadow_bias.x > 0.0f)\n    {\n        _3350 = _2574_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3350 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3274)) - _2574_fa_vsm_ax.w) * _2574_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3350 * (1.0f + (0.5f * b.w))) / _3345), _3256, _3345, ((_3256 * min(b.w, 3.0f)) * 0.5f) / _3345);\n    fa_vsm_fresh = float(_3238 >> 18);\n    return (_3238 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2878 = max(_2574_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2883 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2889 = sqrt(1.0f - (_2883 * _2883));\n    float _2897 = min(_2889 / max(_2883, 0.20000000298023223876953125f), 4.0f);\n    float _2902;\n    if (_2574_fa_shadow_bias.y > 0.0f)\n    {\n        _2902 = _2574_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2902 = 1.5f * _2574_fa_shadow_info[ci].x;\n    }\n    float4 _2927 = mul(float4(world + (n * (_2902 * _2889)), 1.0f), _2574_fa_shadow_mat[ci]);\n    rect = _2574_fa_shadow_rect[ci];\n    uv = _2927.xy;\n    z = 0.0f.xxxx;\n    float _2935 = _2927.x;\n    bool _2938 = _2935 < rect.x;\n    bool _2947;\n    if (!_2938)\n    {\n        _2947 = _2935 > rect.z;\n    }\n    else\n    {\n        _2947 = _2938;\n    }\n    bool _2956;\n    if (!_2947)\n    {\n        _2956 = _2927.y < rect.y;\n    }\n    else\n    {\n        _2956 = _2947;\n    }\n    bool _2965;\n    if (!_2956)\n    {\n        _2965 = _2927.y > rect.w;\n    }\n    else\n    {\n        _2965 = _2956;\n    }\n    bool _2972;\n    if (!_2965)\n    {\n        _2972 = _2927.z > 1.0f;\n    }\n    else\n    {\n        _2972 = _2965;\n    }\n    if (_2972)\n    {\n        return false;\n    }\n    float _2981;\n    if (_2574_fa_shadow_bias.x > 0.0f)\n    {\n        _2981 = _2574_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2981 = 1.5f * _2574_fa_shadow_info[ci].x;\n    }\n    z = float4(_2927.z - ((_2981 * (1.0f + (0.5f * _2897))) / _2878), _2574_fa_shadow_info[ci].x, _2878, ((_2574_fa_shadow_info[ci].x * min(_2897, 3.0f)) * 0.5f) / _2878);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2621 = fa_shadow_depth(param, param_1);\n    float _2625;\n    if (conv.x < 0.5f)\n    {\n        _2625 = _2621;\n    }\n    else\n    {\n        _2625 = (conv.y * conv.z) / (conv.z - (_2621 * (conv.z - conv.y)));\n    }\n    return _2625;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2523;\n    if (gl_FragCoord.x >= _885_fa_stereo_px.x)\n    {\n        _2523 = _885_fa_stereo_px.x;\n    }\n    else\n    {\n        _2523 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2523, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2671 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2677 = float2(cos(_2671), sin(_2671));\n    float2 dir = _2677;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2686;\n        if (k < 0.0f)\n        {\n            _2686 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2686 = k;\n        }\n        float _2709 = clamp((_2686 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2727 = sqrt((float(i) + 0.5f) * 0.0625f) * _2709;\n            float2 param_3 = uv + (dir * (_2574_fa_shadow_bias.zw * _2727));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2741 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2741 < (zr - (_2727 * plane)))\n            {\n                sum += _2741;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2769 = sum / cnt;\n        float _2779;\n        if (k < 0.0f)\n        {\n            _2779 = (-k) / max(_2769, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2779 = k;\n        }\n        fa_shadow_want = ((max(zr - _2769, 0.0f) * unit) * _2779) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2677;\n    }\n    float lit = 0.0f;\n    int _2813 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2813; i_1++)\n    {\n        float _2832 = sqrt((float(i_1) + 0.5f) / float(_2813)) * radius;\n        float2 param_7 = uv + (dir * (_2574_fa_shadow_bias.zw * _2832));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2832 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2813);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_885_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4334 = int(_2574_fa_shadow_cfg.x + 0.5f);\n    if (_4334 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4343 = _2574_fa_shadow_lcfg.y > 0.5f;\n    float _4353 = dot(world - _2574_fa_shadow_eye.xyz, _2574_fa_shadow_fwd.xyz);\n    float _4356;\n    if (_4343)\n    {\n        _4356 = _2574_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4334 - 1;\n        _4356 = fa_shadow_split_at(param);\n    }\n    if (_4353 > _4356)\n    {\n        return 1.0f;\n    }\n    int _4378 = int(_2574_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4343)\n    {\n        int _4395 = int(_2574_fa_vsm_sel.w + 0.5f);\n        float _4410 = log2(max(((_2574_fa_vsm_sel.x * _4353) + _2574_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2574_fa_vsm_sel.z;\n        int _4415 = clamp(int(floor(_4410)), 0, _4395);\n        own = _4415;\n        if (((_2574_fa_shadow_cfg.y > 0.0f) && (_4410 > 0.0f)) && (_4415 < _4395))\n        {\n            t = clamp((frac(_4410) - (1.0f - _2574_fa_shadow_cfg.y)) / _2574_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4440 = (_4378 == 2) && (own < _4395);\n        wide = _4440;\n        int _4442;\n        if (_4440)\n        {\n            _4442 = min((own + 2), _4395);\n        }\n        else\n        {\n            _4442 = own;\n        }\n        m = _4442;\n        end = _4395 + 1;\n        tries = _4395 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4458 = _4334 > 1;\n        bool _4465;\n        if (_4458)\n        {\n            _4465 = _4353 > _2574_fa_shadow_split.x;\n        }\n        else\n        {\n            _4465 = _4458;\n        }\n        if (_4465)\n        {\n            m = 1;\n        }\n        bool _4469 = _4334 > 2;\n        bool _4476;\n        if (_4469)\n        {\n            _4476 = _4353 > _2574_fa_shadow_split.y;\n        }\n        else\n        {\n            _4476 = _4469;\n        }\n        if (_4476)\n        {\n            m = 2;\n        }\n        bool _4480 = _4334 > 3;\n        bool _4487;\n        if (_4480)\n        {\n            _4487 = _4353 > _2574_fa_shadow_split.z;\n        }\n        else\n        {\n            _4487 = _4480;\n        }\n        if (_4487)\n        {\n            m = 3;\n        }\n        int _4491 = min(_4334, 4);\n        end = _4491;\n        tries = _4491;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4343)\n    {\n        pa = float4(dot(world, _2574_fa_vsm_ax.xyz), dot(world, _2574_fa_vsm_ay.xyz), dot(n, _2574_fa_vsm_ax.xyz), dot(n, _2574_fa_vsm_ay.xyz));\n        float _4527 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4533 = sqrt(1.0f - (_4527 * _4527));\n        pb = float4(dot(world, _2574_fa_vsm_az.xyz), dot(n, _2574_fa_vsm_az.xyz), _4533, min(_4533 / max(_4527, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4626;\n    int _4697;\n    float _4725;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4343)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4580 = fa_vsm_page_at(param_1, param_2);\n            float _4582 = _4580.w;\n            bool _4583 = _4582 >= 0.0f;\n            has = _4583;\n            none = (_4582 > (-1.5f)) && (!_4583);\n            if (_4583)\n            {\n                float4 param_3 = _4580;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4603 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4603;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4619 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4619;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4626 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4626 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4378;\n            float param_25 = _2574_fa_shadow_cfg.w;\n            float param_26 = _4626;\n            float _4668 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4668;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4697 = end;\n            }\n            else\n            {\n                _4697 = m + 1;\n            }\n            m = _4697;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4343)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2574_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4725 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4725 = _2574_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4744 = _2574_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4725, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4353 - (fa_shadow_split_at(param_29) - _4744)) / _4744, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4343)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4343)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4793 = max(_2574_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2574_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4353 - (_2574_fa_shadow_split.x - _4793)) / _4793, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4814;\n        if ((found + 1) < _4334)\n        {\n            _4814 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4814 = 1.0f;\n        }\n        s = lerp(s, _4814, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4986 = _885_fa_ct_b.y > 0.5f;\n    bool _4992;\n    if (_4986)\n    {\n        _4992 = _885_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4992 = _4986;\n    }\n    if (_4992)\n    {\n        float _5006 = dot(_885_fa_ct_fwd.xyz, fa_world_pos) + _885_fa_ct_fwd.w;\n        float4 _5014 = float4(fa_world_pos, 1.0f);\n        float _5020 = dot(_885_fa_ct_vpw, _5014);\n        if (_5020 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5039 = float2(dot(_885_fa_ct_vpx, _5014), dot(_885_fa_ct_vpy, _5014)) / _5020.xx;\n            float _5044 = (_5039.x * 0.5f) + 0.5f;\n            float _5048;\n            if (_885_fa_ct_a.y > 0.5f)\n            {\n                _5048 = (_5039.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5048 = 0.5f - (_5039.y * 0.5f);\n            }\n            bool _5064 = _5044 >= 0.0f;\n            bool _5070;\n            if (_5064)\n            {\n                _5070 = _5044 < 1.0f;\n            }\n            else\n            {\n                _5070 = _5064;\n            }\n            bool _5076;\n            if (_5070)\n            {\n                _5076 = _5048 >= 0.0f;\n            }\n            else\n            {\n                _5076 = _5070;\n            }\n            bool _5082;\n            if (_5076)\n            {\n                _5082 = _5048 < 1.0f;\n            }\n            else\n            {\n                _5082 = _5076;\n            }\n            if (_5082)\n            {\n                float4 _5107 = fa_screen_tex.Load(int3(clamp(int2(float2(_5044, _5048) * _885_fa_ct_a.zw), int2(0, 0), int2(_885_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _5110 = _5107.w > 0.5f;\n                bool _5126;\n                if (_5110)\n                {\n                    _5126 = abs(_5006 - _5107.x) <= (((0.00200000009499490261077880859375f * _5006) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5126 = _5110;\n                }\n                if (_5126)\n                {\n                    rt_hit = true;\n                    rt_vis = _5107.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5133 = !rt_hit;\n    bool _5140;\n    if (!_5133)\n    {\n        _5140 = _885_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5140 = _5133;\n    }\n    if (_5140)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5149 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5149;\n    }\n    if (rt_hit)\n    {\n        float _5156;\n        if (_885_fa_ct_b.z > 0.5f)\n        {\n            _5156 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5156 = rt_vis;\n        }\n        return _5156;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _5179 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _5182 = _5179.w > 0.5f;\n    bool _5192;\n    if (_5182)\n    {\n        _5192 = abs(d - _5179.x) <= tol;\n    }\n    else\n    {\n        _5192 = _5182;\n    }\n    if (_5192)\n    {\n        best = min(best, mod(floor(_5179.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3409 = int(face.y + 0.5f);\n    int _3420 = 32 >> _3409;\n    int _3423 = 32 >> ((want < _3409) ? _3409 : want);\n    int n = _3423;\n    float2 _3435 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3447 = int2(clamp(floor(_3435 * float(_3423)), 0.0f.xx, float(_3423 - 1).xx));\n    int2 page = _3447;\n    int _3465 = (((((_3420 * _3420) - (_3423 * _3423)) * 4) / 3) + (_3447.y * _3423)) + _3447.x;\n    int param = int(face.x + 0.5f) + (_3465 >> 2);\n    float4 _3475 = fa_light_texel(param);\n    int _3478 = _3465 & 3;\n    float _3482;\n    if (_3478 == 0)\n    {\n        _3482 = _3475.x;\n    }\n    else\n    {\n        float _3490;\n        if (_3478 == 1)\n        {\n            _3490 = _3475.y;\n        }\n        else\n        {\n            float _3498;\n            if (_3478 == 2)\n            {\n                _3498 = _3475.z;\n            }\n            else\n            {\n                _3498 = _3475.w;\n            }\n            _3490 = _3498;\n        }\n        _3482 = _3490;\n    }\n    if (_3482 < 0.5f)\n    {\n        return -1;\n    }\n    int _3517 = int(_3482 + 0.5f);\n    int _3521 = (_3517 >> 14) & 15;\n    int _3523 = 32 >> _3521;\n    n = _3523;\n    float _3526 = float(_3523);\n    page = int2(clamp(floor(_3435 * _3526), 0.0f.xx, float(_3523 - 1).xx));\n    int _3538 = (_3517 & 16383) - 1;\n    int _3543 = int(_2574_fa_vsm_az.w + 0.5f);\n    float _3554 = ((2.0f * face.z) * q.z) / (_3526 * 128.0f);\n    float _3559;\n    if (biases.y > 0.0f)\n    {\n        _3559 = biases.y;\n    }\n    else\n    {\n        _3559 = 1.5f * _3554;\n    }\n    float3 _3573 = q + (dq * _3559);\n    float _3581 = _3573.z;\n    int _3601 = _3538 / _3543;\n    float2 _3611 = float2(float(_3538 - (_3601 * _3543)), float(_3601)) * 136.0f;\n    uv = ((_3611 + 4.0f.xx) + clamp(((((_3573.xy / ((2.0f * face.z) * max(_3581, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2574_fa_vsm_atlas.xy;\n    rect = float4((_3611 + 0.5f.xx) / _2574_fa_vsm_atlas.xy, (_3611 + 135.5f.xx) / _2574_fa_vsm_atlas.xy);\n    float _3641;\n    if (biases.x > 0.0f)\n    {\n        _3641 = biases.x;\n    }\n    else\n    {\n        _3641 = 1.5f * _3554;\n    }\n    z = float4(_3581 - (_3641 * (1.0f + (0.5f * biases.z))), _3554, (_3554 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3517 >> 18);\n    return _3521;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3675 = _885_fa_pbr.z < 0.5f;\n    bool _3682;\n    if (!_3675)\n    {\n        _3682 = _2574_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3682 = _3675;\n    }\n    if (_3682)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2574_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3695 = fa_light_texel(param);\n    float _3696 = _3695.x;\n    if (_3696 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3705 = int(_3696 + 0.5f);\n    int param_1 = _3705;\n    float4 _3709 = fa_light_texel(param_1);\n    int param_2 = _3705 + 1;\n    float4 _3714 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3717 = _3709.y;\n    if (_3717 > 0.0f)\n    {\n        float _3734 = 1.0f - smoothstep(0.75f * _3717, _3717, length(world - _2574_fa_shadow_eye.xyz));\n        fade = _3734;\n        if (_3734 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3742 = _3709.x;\n    bool _3743 = _3742 > 2.5f;\n    int face = 0;\n    bool _3747 = _3742 > 3.5f;\n    bool _3759;\n    if (!_3747)\n    {\n        bool _3752 = !_3743;\n        bool _3758;\n        if (_3752)\n        {\n            _3758 = _3742 > 1.5f;\n        }\n        else\n        {\n            _3758 = _3752;\n        }\n        _3759 = _3758;\n    }\n    else\n    {\n        _3759 = _3747;\n    }\n    if (_3759)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3773 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3779 = sqrt(1.0f - (_3773 * _3773));\n    int _3784 = int(_3709.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3743)\n    {\n        int param_4 = _3705 + 2;\n        float4 _3803 = fa_light_texel(param_4);\n        int param_5 = (_3705 + 3) + face;\n        float4 _3810 = fa_light_texel(param_5);\n        if (_3810.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3821 = world - lpos;\n        float3 axis;\n        if (_3747)\n        {\n            int param_6 = face;\n            float3 param_7 = _3821;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3779;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3705 + 4;\n            float3 _3851 = fa_light_texel(param_12).xyz;\n            int param_13 = _3705 + 5;\n            float3 _3857 = fa_light_texel(param_13).xyz;\n            int param_14 = _3705 + 6;\n            float3 _3863 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3821, _3851), dot(_3821, _3857), dot(_3821, _3863));\n            float3 _3883 = float3(dot(n, _3851), dot(n, _3857), dot(n, _3863));\n            axis = _3883;\n            dq = _3883 * _3779;\n        }\n        planes = _3803.xy;\n        bool _3893 = q.z < _3803.x;\n        bool _3902;\n        if (!_3893)\n        {\n            _3902 = q.z > planes.y;\n        }\n        else\n        {\n            _3902 = _3893;\n        }\n        bool _3915;\n        if (!_3902)\n        {\n            _3915 = abs(q.x) > (_3803.w * q.z);\n        }\n        else\n        {\n            _3915 = _3902;\n        }\n        bool _3928;\n        if (!_3915)\n        {\n            _3928 = abs(q.y) > (_3803.w * q.z);\n        }\n        else\n        {\n            _3928 = _3915;\n        }\n        if (_3928)\n        {\n            return 1.0f;\n        }\n        float _3935 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3714.xy, min(sqrt(1.0f - (_3935 * _3935)) / max(abs(dot(n, _3821)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3810.xy, _3803.w, 0.0f);\n        int _4008 = clamp(int(floor(log2(max(max((_2574_fa_vsm_sel.x * dot(world - _2574_fa_shadow_eye.xyz, _2574_fa_shadow_fwd.xyz)) + _2574_fa_vsm_sel.y, 0.0f) / max(_3803.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3714.z)), int(_3810.z + 0.5f), 5);\n        own = _4008;\n        bool _4013 = (_3784 == 2) && (_4008 < 5);\n        wide = _4013;\n        tries = _4013 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4022 = (_3705 + 2) + (face * 6);\n        int param_15 = _4022;\n        int param_16 = _4022 + 1;\n        int param_17 = _4022 + 3;\n        float4 _4036 = fa_light_texel(param_17);\n        int param_18 = _4022 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4022 + 5;\n        float4 _4045 = fa_light_texel(param_19);\n        float _4057 = _4045.x * max(dot(_4036, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4074 = clamp(dot(n, _4036.xyz), -1.0f, 1.0f);\n        float _4093 = min(sqrt(1.0f - (_4074 * _4074)) / max(abs(dot(n, world - lpos)) / max(dot(_4036, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4096 = _3714.y;\n        float _4098;\n        if (_4096 > 0.0f)\n        {\n            _4098 = _4096;\n        }\n        else\n        {\n            _4098 = 1.5f * _4057;\n        }\n        float4 _4118 = float4(world + (n * (_4098 * _3779)), 1.0f);\n        float _4122 = dot(_4036, _4118);\n        if (_4122 < _4045.y)\n        {\n            return 1.0f;\n        }\n        float2 _4139 = float2(dot(fa_light_texel(param_15), _4118), dot(fa_light_texel(param_16), _4118)) / _4122.xx;\n        uv = _4139;\n        bool _4144 = _4139.x < rect.x;\n        bool _4153;\n        if (!_4144)\n        {\n            _4153 = uv.x > rect.z;\n        }\n        else\n        {\n            _4153 = _4144;\n        }\n        bool _4162;\n        if (!_4153)\n        {\n            _4162 = uv.y < rect.y;\n        }\n        else\n        {\n            _4162 = _4153;\n        }\n        bool _4171;\n        if (!_4162)\n        {\n            _4171 = uv.y > rect.w;\n        }\n        else\n        {\n            _4171 = _4162;\n        }\n        if (_4171)\n        {\n            return 1.0f;\n        }\n        float _4177 = _3714.x;\n        float _4179;\n        if (_4177 > 0.0f)\n        {\n            _4179 = _4177;\n        }\n        else\n        {\n            _4179 = 1.5f * _4057;\n        }\n        z = float4(_4122 - (_4179 * (1.0f + (0.5f * _4093))), _4057, (_4057 * min(_4093, 3.0f)) * 0.5f, 0.0f);\n        planes = _4045.yz;\n    }\n    float s = -1.0f;\n    int _4219;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4251;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3743)\n        {\n            if (wide)\n            {\n                _4219 = min((own + 2), 5);\n            }\n            else\n            {\n                _4219 = own;\n            }\n            int param_20 = _4219;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4240 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4240;\n            if (_4240 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4251 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4251 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3784;\n        float param_37 = _3709.w;\n        float param_38 = _4251;\n        float _4294 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4294 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4294;\n        if (_3743)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4314;\n    if (s < 0.0f)\n    {\n        _4314 = 1.0f;\n    }\n    else\n    {\n        _4314 = lerp(1.0f, s, fade);\n    }\n    return _4314;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _5212 = _885_fa_ct_b.w > 0.5f;\n    bool _5218;\n    if (_5212)\n    {\n        _5218 = _885_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5218 = _5212;\n    }\n    bool _5224;\n    if (_5218)\n    {\n        _5224 = _2574_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5224 = _5218;\n    }\n    if (_5224)\n    {\n        int param = (int(_2574_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5236 = fa_light_texel(param);\n        float _5237 = _5236.z;\n        if (_5237 > 0.5f)\n        {\n            traced = true;\n            float _5250 = dot(_885_fa_ct_fwd.xyz, world) + _885_fa_ct_fwd.w;\n            float _5256 = ((0.00200000009499490261077880859375f * _5250) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _5262 = float4(world, 1.0f);\n            float _5267 = dot(_885_fa_ct_vpw, _5262);\n            if (_5267 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5284 = float2(dot(_885_fa_ct_vpx, _5262), dot(_885_fa_ct_vpy, _5262)) / _5267.xx;\n                float _5289 = (_5284.x * 0.5f) + 0.5f;\n                float _5293;\n                if (_885_fa_ct_a.y > 0.5f)\n                {\n                    _5293 = (_5284.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5293 = 0.5f - (_5284.y * 0.5f);\n                }\n                bool _5309 = _5289 >= 0.0f;\n                bool _5315;\n                if (_5309)\n                {\n                    _5315 = _5289 < 1.0f;\n                }\n                else\n                {\n                    _5315 = _5309;\n                }\n                bool _5321;\n                if (_5315)\n                {\n                    _5321 = _5293 >= 0.0f;\n                }\n                else\n                {\n                    _5321 = _5315;\n                }\n                bool _5327;\n                if (_5321)\n                {\n                    _5327 = _5293 < 1.0f;\n                }\n                else\n                {\n                    _5327 = _5321;\n                }\n                if (_5327)\n                {\n                    int2 _5334 = int2(_885_fa_ct_a.zw);\n                    int2 _5345 = clamp(int2(float2(_5289, _5293) * _885_fa_ct_a.zw), int2(0, 0), _5334 - int2(1, 1));\n                    float _5349;\n                    if (_5237 < 1.5f)\n                    {\n                        _5349 = 1.0f;\n                    }\n                    else\n                    {\n                        _5349 = (_5237 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5364 = fa_screen_tex.Load(int3(_5345, 0));\n                    bool _5367 = _5364.w > 0.5f;\n                    bool _5377;\n                    if (_5367)\n                    {\n                        _5377 = abs(_5250 - _5364.x) <= _5256;\n                    }\n                    else\n                    {\n                        _5377 = _5367;\n                    }\n                    if (_5377)\n                    {\n                        best = mod(floor(_5364.z / _5349), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5345 + int2(-1, -1);\n                        int2 param_2 = _5334;\n                        float param_3 = _5250;\n                        float param_4 = _5256;\n                        float param_5 = _5349;\n                        float param_6 = best;\n                        float _5402 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5402;\n                        int2 param_7 = _5345 + int2(0, -1);\n                        int2 param_8 = _5334;\n                        float param_9 = _5250;\n                        float param_10 = _5256;\n                        float param_11 = _5349;\n                        float param_12 = _5402;\n                        float _5417 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5417;\n                        int2 param_13 = _5345 + int2(1, -1);\n                        int2 param_14 = _5334;\n                        float param_15 = _5250;\n                        float param_16 = _5256;\n                        float param_17 = _5349;\n                        float param_18 = _5417;\n                        float _5432 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5432;\n                        int2 param_19 = _5345 + int2(-1, 0);\n                        int2 param_20 = _5334;\n                        float param_21 = _5250;\n                        float param_22 = _5256;\n                        float param_23 = _5349;\n                        float param_24 = _5432;\n                        float _5447 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5447;\n                        int2 param_25 = _5345 + int2(1, 0);\n                        int2 param_26 = _5334;\n                        float param_27 = _5250;\n                        float param_28 = _5256;\n                        float param_29 = _5349;\n                        float param_30 = _5447;\n                        float _5462 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5462;\n                        int2 param_31 = _5345 + int2(-1, 1);\n                        int2 param_32 = _5334;\n                        float param_33 = _5250;\n                        float param_34 = _5256;\n                        float param_35 = _5349;\n                        float param_36 = _5462;\n                        float _5477 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5477;\n                        int2 param_37 = _5345 + int2(0, 1);\n                        int2 param_38 = _5334;\n                        float param_39 = _5250;\n                        float param_40 = _5256;\n                        float param_41 = _5349;\n                        float param_42 = _5477;\n                        float _5492 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5492;\n                        int2 param_43 = _5345 + int2(1, 1);\n                        int2 param_44 = _5334;\n                        float param_45 = _5250;\n                        float param_46 = _5256;\n                        float param_47 = _5349;\n                        float param_48 = _5492;\n                        float _5507 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5507;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5510 = !traced;\n    bool _5517;\n    if (!_5510)\n    {\n        _5517 = _885_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5517 = _5510;\n    }\n    if (_5517)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5530 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5530;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _7662 = _885_fa_ct_a.x < 0.5f;\n    bool _7669;\n    if (!_7662)\n    {\n        _7669 = _2574_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _7669 = _7662;\n    }\n    if (_7669)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2574_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _7682 = fa_light_texel(param);\n    float _7683 = _7682.y;\n    float len = _7683;\n    if (_7683 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _7693 = _885_fa_stereo_px.x > 0.0f;\n    bool _7701;\n    if (_7693)\n    {\n        _7701 = gl_FragCoord.x >= _885_fa_stereo_px.x;\n    }\n    else\n    {\n        _7701 = _7693;\n    }\n    float4 _7702;\n    if (_7701)\n    {\n        _7702 = _885_fa_camera_pos_r;\n    }\n    else\n    {\n        _7702 = _885_fa_camera_pos;\n    }\n    float _7713 = length(world - _7702.xyz);\n    float _7722 = 1.0f - smoothstep(0.5f * _885_fa_ct_b.x, _885_fa_ct_b.x, _7713);\n    if (_7722 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _7728 = len;\n    float _7731 = min(_7728, 0.89999997615814208984375f * dist);\n    len = _7731;\n    float _7736 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _7713);\n    float _7741 = _7736 + (0.5f * _7731);\n    float3 _7747 = world + (gn * _7736);\n    float _7749 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _7810;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7764 = (float(k) + _7749) * 0.083333335816860198974609375f;\n        float3 _7772 = _7747 + (l * (_7764 * len));\n        float4 _7778 = float4(_7772, 1.0f);\n        float _7783 = dot(_885_fa_ct_vpw, _7778);\n        if (_7783 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _7801 = float2(dot(_885_fa_ct_vpx, _7778), dot(_885_fa_ct_vpy, _7778)) / _7783.xx;\n        float _7805 = _7801.x * 0.5f;\n        float _7806 = _7805 + 0.5f;\n        if (_885_fa_ct_a.y > 0.5f)\n        {\n            _7810 = (_7801.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7810 = 0.5f - (_7801.y * 0.5f);\n        }\n        bool _7826 = _7806 < 0.0f;\n        bool _7833;\n        if (!_7826)\n        {\n            _7833 = _7806 >= 1.0f;\n        }\n        else\n        {\n            _7833 = _7826;\n        }\n        bool _7840;\n        if (!_7833)\n        {\n            _7840 = _7810 < 0.0f;\n        }\n        else\n        {\n            _7840 = _7833;\n        }\n        bool _7847;\n        if (!_7840)\n        {\n            _7847 = _7810 >= 1.0f;\n        }\n        else\n        {\n            _7847 = _7840;\n        }\n        if (_7847)\n        {\n            break;\n        }\n        float4 _7871 = fa_screen_tex.Load(int3(clamp(int2(float2(_7806, _7810) * _885_fa_ct_a.zw), int2(0, 0), int2(_885_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_7871.w < 0.5f)\n        {\n            continue;\n        }\n        float _7889 = (dot(_885_fa_ct_fwd.xyz, _7772) + _885_fa_ct_fwd.w) - _7871.x;\n        if ((_7889 > _7736) && (_7889 < _7741))\n        {\n            occ = max(occ, (1.0f - (_7764 * _7764)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_7806, 0.5f - _7805), min(_7810, 1.0f - _7810))));\n        }\n    }\n    return 1.0f - (occ * _7722);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _8585 = fa_baked_keep(param);\n    if (_8585 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _14011 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _14011;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8611 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _14013 = _8611.color;\n    float _14014 = _8611.attenuation;\n    float _14015 = _8611.shadow;\n    bool _8615 = shadow_always || fa_light_is_area;\n    bool _8622;\n    if (!_8615)\n    {\n        _8622 = _2574_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _8622 = _8615;\n    }\n    bool _8631;\n    if (!_8622)\n    {\n        _8631 = dot(seen, _8611.direction) > 0.0f;\n    }\n    else\n    {\n        _8631 = _8622;\n    }\n    bool _8640;\n    if (!_8631)\n    {\n        _8640 = dot(coat, _8611.direction) > 0.0f;\n    }\n    else\n    {\n        _8640 = _8631;\n    }\n    bool _8647;\n    if (_8640)\n    {\n        _8647 = _8611.type == 0;\n    }\n    else\n    {\n        _8647 = _8640;\n    }\n    if (_8647 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8611.direction;\n        float _8658 = fa_shadow_factor(param_5, param_6);\n        _14015 = _8658;\n        _14013 *= _8658;\n    }\n    else\n    {\n        bool _8673;\n        if (_8640)\n        {\n            _8673 = _8611.type != 0;\n        }\n        else\n        {\n            _8673 = _8640;\n        }\n        bool _8679;\n        if (_8673)\n        {\n            _8679 = _14014 > 0.0f;\n        }\n        else\n        {\n            _8679 = _8673;\n        }\n        if (_8679)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8611.direction;\n            float _8698 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _14015 = _8698;\n            _14013 *= _8698;\n        }\n    }\n    bool _8712;\n    if (_8640)\n    {\n        _8712 = _885_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _8712 = _8640;\n    }\n    bool _8718;\n    if (_8712)\n    {\n        _8718 = _14014 > 0.0f;\n    }\n    else\n    {\n        _8718 = _8712;\n    }\n    if (_8718)\n    {\n        float _8725;\n        if (_8611.type == 0)\n        {\n            _8725 = 1000000000.0f;\n        }\n        else\n        {\n            _8725 = _8611._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8611.direction;\n        float param_18 = _8725;\n        float _8743 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _14015 *= _8743;\n        _14013 *= _8743;\n    }\n    float _8756 = _14014;\n    float _8757 = _8756 * _8585;\n    _14014 = _8757;\n    float3 _8761 = _14013;\n    float3 _8762 = _8761 * _8585;\n    _14013 = _8762;\n    LightSample _14030 = { _8611.direction, _8762, _8757, _14015, _8611._distance, _8611.type };\n    return _14030;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _8833 = v - (n * dot(v, n));\n    float3 t = _8833;\n    float _8837 = dot(_8833, _8833);\n    float l2 = _8837;\n    if (_8837 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _8847;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _8847 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _8847 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _8847;\n        l2 = dot(_8847, _8847);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _9234;\n    if ((j == 0) || (j == 7))\n    {\n        _9234 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9244;\n        if ((j == 3) || (j == 4))\n        {\n            _9244 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9244 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9234 = _9244;\n    }\n    float _9265;\n    if ((j == 1) || (j == 2))\n    {\n        _9265 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9274;\n        if ((j == 5) || (j == 6))\n        {\n            _9274 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9274 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9265 = _9274;\n    }\n    return (pc + (ex * _9234)) + (ey * _9265);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _8882 = dot(a, a);\n    float _8886 = dot(b, b);\n    if ((_8882 < 1.0000000195414813782625560981111e-24f) || (_8886 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8900 = a * rsqrt(_8882);\n    float3 _8905 = b * rsqrt(_8886);\n    float _8909 = dot(_8900, _8905);\n    float _8912 = abs(_8909);\n    float g = (((((((((((0.0416471660137176513671875f * _8912) - 0.1924748718738555908203125f) * _8912) + 0.4179156124591827392578125f) * _8912) - 0.616057217121124267578125f) * _8912) + 0.777722418308258056640625f) * _8912) - 0.999542415142059326171875f) * _8912) + 1.570791721343994140625f;\n    if (_8909 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_8909 * _8909), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_8900, _8905) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _8969 = a.z > 0.0f;\n    bool _8973 = b.z > 0.0f;\n    if (_8969 && _8973)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8969 != _8973)\n        {\n            float3 _9008 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9008.z = 0.0f;\n            if (_8969)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9008;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9008;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _9008;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9008;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _9057 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9083 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9109 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9135 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _9057;\n    float3 param_1 = _9083;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9083;\n    float3 param_7 = _9109;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9109;\n    float3 param_13 = _9135;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9135;\n    float3 param_19 = _9057;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _9303 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _9321;\n    for (int k = 0; k < (2 * _9303); k++)\n    {\n        bool _9318 = k >= _9303;\n        if (_9318)\n        {\n            _9321 = k - _9303;\n        }\n        else\n        {\n            _9321 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9303 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9367 = 2 * _9321;\n            int param_4 = _9367 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9367 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9367 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _9404 = _9318.xxxx;\n        float4 param_16 = float4(_9404.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _9404.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _9404.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _9404.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9415 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9318)\n        {\n            float2 _14339 = sum;\n            _14339.y = _14339.y + _9415;\n            sum = _14339;\n        }\n        else\n        {\n            float2 _14342 = sum;\n            _14342.x = _14342.x + _9415;\n            sum = _14342;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9439 = fa_light_base(param);\n    int param_1 = _9439;\n    int param_2 = _9439 + 1;\n    int param_3 = _9439 + 2;\n    int param_4 = _9439 + 4;\n    float4 _9461 = fa_light_texel(param_4);\n    int param_5 = _9439 + 5;\n    float4 _9466 = fa_light_texel(param_5);\n    int param_6 = _9439 + 6;\n    float4 _9471 = fa_light_texel(param_6);\n    float _9472 = _9471.w;\n    float3 _9477 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9479 = _9472 < 1.5f;\n    bool _9486;\n    if (_9479)\n    {\n        _9486 = dot(normalize(fa_light_texel(param_3).xyz), _9477) >= 0.0f;\n    }\n    else\n    {\n        _9486 = _9479;\n    }\n    if (_9486)\n    {\n        return 0.0f.xxx;\n    }\n    bool _9495 = (_9472 > 0.5f) && _9479;\n    float _9499 = _9495 ? 1.0539000034332275390625f : 1.0f;\n    float3 _9502 = _9461.xyz;\n    float _9504 = _9461.w;\n    float3 _9510 = _9466.xyz;\n    float _9512 = _9466.w;\n    float3 up = _9510 * (_9512 * _9499);\n    float _9518;\n    if (_9495)\n    {\n        _9518 = (3.1415927410125732421875f * _9504) * _9504;\n    }\n    else\n    {\n        _9518 = (4.0f * _9504) * _9512;\n    }\n    if (_9472 > 1.5f)\n    {\n        float3 _9544 = cross(_9502, -_9477);\n        float3 perp = _9544;\n        float _9548 = dot(_9544, _9544);\n        float3 _9551;\n        if (_9548 > 1.0000000133514319600180897396058e-10f)\n        {\n            _9551 = perp * rsqrt(_9548);\n        }\n        else\n        {\n            _9551 = _9510;\n        }\n        perp = _9551;\n        up = _9551 * _9512;\n    }\n    float _9572 = max(_9518, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _9582 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _9582;\n    float3 param_10 = n;\n    float3 param_11 = _9477;\n    float3 param_12 = _9582;\n    float3 param_13 = n;\n    float3 param_14 = _9502 * (_9504 * _9499);\n    float3 param_15 = _9582;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _9613 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _9613;\n    float2 param_21 = _9613 + float2(64.0f, 0.0f);\n    float4 _9623 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9472;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _9635 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9635.x) + (((f0 * _9623.x) + ((f90.xxx - f0) * _9623.y)) * _9635.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_9477, _9477)) + _9572) / _9572) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7273 = 1.0f / alpha;\n    return ((2.0f + _7273) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _7273)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _7308 = max(dot(L.nc, l), 0.0f);\n    float _7314 = max(dot(L.nc, h), 0.0f);\n    float _7323 = ((_7314 * _7314) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _7323) * _7323)) * (0.5f / max(lerp((2.0f * _7308) * L.coat_ndv, _7308 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _7308)) * _7308;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _9672;\n    if (L.sheen_on)\n    {\n        _9672 = L.sheen_scale;\n    }\n    else\n    {\n        _9672 = 1.0f;\n    }\n    float3 result = base * (L.keep * _9672);\n    float3 _9685 = normalize(l + v);\n    int param = li;\n    float3 _9696 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _9705 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _9685), 0.0f);\n        float param_3 = _9705;\n        float param_4 = ndv;\n        result += ((L.sheen * _9696) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _9705)) * _9705) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _9685;\n        float param_8 = max(dot(v, _9685), 0.0f);\n        result += (_9696 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7176 = tdh / at;\n    float _7180 = bdh / ab;\n    float _7192 = ((_7176 * _7176) + (_7180 * _7180)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _7192) * _7192);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _7376 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _7380 = max(_7376 * 0.25f, 1.0f);\n    float _7402 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7406 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _7402) * pow(sqrt(max(1.0f - (_7402 * _7402), 0.0f)), _7376)) * (_7376 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _7406) * pow(sqrt(max(1.0f - (_7406 * _7406), 0.0f)), _7380)) * (_7380 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7453 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _7466 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7532 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _7532) * _7532);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_7466 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7453);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7466;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_7466 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7453, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _7453));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6440 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6443 = _6440.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6443 * _6443, exp2((-9.27999973297119140625f) * ndv)) * _6443) + _6440.y)) + _6440.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5875 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5882 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5889 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5895 = dot(bx.xyz, d);\n    float _5899 = dot(by.xyz, d);\n    float _5903 = dot(bz.xyz, d);\n    float _5909;\n    if (_5895 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5909 = (1.0f - _5875) / _5895;\n    }\n    else\n    {\n        float _5923;\n        if (_5895 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5923 = ((-1.0f) - _5875) / _5895;\n        }\n        else\n        {\n            _5923 = 1000000015047466219876688855040.0f;\n        }\n        _5909 = _5923;\n    }\n    float tx = _5909;\n    float _5940;\n    if (_5899 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5940 = (1.0f - _5882) / _5899;\n    }\n    else\n    {\n        float _5953;\n        if (_5899 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5953 = ((-1.0f) - _5882) / _5899;\n        }\n        else\n        {\n            _5953 = 1000000015047466219876688855040.0f;\n        }\n        _5940 = _5953;\n    }\n    float ty = _5940;\n    float _5969;\n    if (_5903 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5969 = (1.0f - _5889) / _5903;\n    }\n    else\n    {\n        float _5982;\n        if (_5903 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5982 = ((-1.0f) - _5889) / _5903;\n        }\n        else\n        {\n            _5982 = 1000000015047466219876688855040.0f;\n        }\n        _5969 = _5982;\n    }\n    float _5994 = tx;\n    float _5997 = (_5994 > 0.0f) ? _5994 : 1000000015047466219876688855040.0f;\n    tx = _5997;\n    float _5998 = ty;\n    float _6001 = (_5998 > 0.0f) ? _5998 : 1000000015047466219876688855040.0f;\n    ty = _6001;\n    float _6011 = min(_5997, min(_6001, (_5969 > 0.0f) ? _5969 : 1000000015047466219876688855040.0f));\n    if (_6011 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6027 = (fa_world_pos + (d * _6011)) - posw.xyz;\n    float3 _6032;\n    if (dot(_6027, _6027) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6032 = normalize(_6027);\n    }\n    else\n    {\n        _6032 = d;\n    }\n    return _6032;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5708;\n    if (lv == 0)\n    {\n        _5708 = 0.0f;\n    }\n    else\n    {\n        _5708 = res + 2.0f;\n    }\n    float _5718;\n    if (lv == 0)\n    {\n        _5718 = 0.0f;\n    }\n    else\n    {\n        _5718 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5708, _5718)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5764;\n    if (res > 64.5f)\n    {\n        _5764 = 5.0f;\n    }\n    else\n    {\n        _5764 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5779 = clamp(rough, 0.0f, 1.0f) * (_5764 - 1.0f);\n    int _5786 = int(min(floor(_5779), _5764 - 2.0f));\n    float _5791 = _5779 - float(_5786);\n    float3 param = d;\n    float2 _5795 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5786;\n    float2 param_4 = _5795;\n    float3 _5805 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5791 < 0.00200000009499490261077880859375f)\n    {\n        return _5805;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5786 + 1;\n    float2 param_8 = _5795;\n    return lerp(_5805, fa_probe_level(param_5, param_6, param_7, param_8), _5791.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6058 = (1.0f - _885_fa_rpa_tile.w) - _885_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6062 = _6058 > 0.0005000000237487256526947021484375f;\n    bool _6068;\n    if (_6062)\n    {\n        _6068 = _885_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6068 = _6062;\n    }\n    if (_6068)\n    {\n        float _6074 = rough * rough;\n        float _6103 = 0.60000002384185791015625f * _6074;\n        outc = lerp(lerp(_885_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_885_fa_env_horizon.xyz, _885_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6074)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6103, 0.0500000007450580596923828125f + _6103, d.y).xxx), ((_885_fa_env_sky.xyz + _885_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6074 * 0.60000002384185791015625f).xxx) * _6058;\n    }\n    float4 _6167;\n    float4 _6188;\n    float4 _6202;\n    float4 _6216;\n    float4 _6230;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _885_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6058;\n        bool _6157;\n        if (_6062)\n        {\n            _6157 = _885_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6157 = _6062;\n        }\n        bool run = _6157;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6167 = _885_fa_rpa_tile;\n            }\n            else\n            {\n                _6167 = _885_fa_rpb_tile;\n            }\n            origin = _6167.xy;\n            res = _6167.z;\n            wgt = _6167.w;\n            run = _6167.w > 0.0f;\n            if (t == 1)\n            {\n                _6188 = _885_fa_rpa_pos;\n            }\n            else\n            {\n                _6188 = _885_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6202 = _885_fa_rpa_bx;\n            }\n            else\n            {\n                _6202 = _885_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6216 = _885_fa_rpa_by;\n            }\n            else\n            {\n                _6216 = _885_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6230 = _885_fa_rpa_bz;\n            }\n            else\n            {\n                _6230 = _885_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6188;\n                float4 param_2 = _6202;\n                float4 param_3 = _6216;\n                float4 param_4 = _6230;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _6996 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6996, _6996) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_6996), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _7024;\n            if (L.aniso >= 0.0f)\n            {\n                _7024 = L.b;\n            }\n            else\n            {\n                _7024 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_7024, v), _7024), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7055 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7055.x) + (L.f90.xxx * _7055.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7125 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7125.x) + _7125.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_885_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_885_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _7992 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _7996 = fa_xm_origin(param_1);\n    float2 _8002 = (uv * _7992) - 0.5f.xx;\n    float2 _8005 = frac(_8002);\n    float2 _8008 = floor(_8002);\n    float2 param_2 = _7992;\n    float2 param_3 = _7996;\n    float2 param_4 = _8008;\n    float2 param_5 = _7992;\n    float2 param_6 = _7996;\n    float2 param_7 = _8008 + float2(1.0f, 0.0f);\n    float2 param_8 = _7992;\n    float2 param_9 = _7996;\n    float2 param_10 = _8008 + float2(0.0f, 1.0f);\n    float2 param_11 = _7992;\n    float2 param_12 = _7996;\n    float2 param_13 = _8008 + 1.0f.xx;\n    float3 _8050 = _8005.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8050), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8050), _8005.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _8069 = max(_885_fa_tr_b.w - 1.0f, 0.0f);\n    float _8073 = clamp(lod, 0.0f, _8069);\n    int _8077 = int(floor(_8073));\n    int param = _8077;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _8087 = float(_8077);\n    float _8088 = _8073 - _8087;\n    bool _8090 = _8088 > 0.001000000047497451305389404296875f;\n    bool _8097;\n    if (_8090)\n    {\n        _8097 = _8087 < _8069;\n    }\n    else\n    {\n        _8097 = _8090;\n    }\n    if (_8097)\n    {\n        int param_2 = _8077 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _8088.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _8123 = fa_env_brdf(param, param_1);\n    float3 _8147 = ((1.0f.xxx - clamp((f0 * _8123.x) + (f90.xxx * _8123.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _8147;\n    float _8153 = max(s.thickness, 0.0f);\n    bool _8158 = _8153 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _8158)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _8153);\n    }\n    bool _8183 = _885_fa_tr_a.w > 1.5f;\n    bool _8189;\n    if (_8183)\n    {\n        _8189 = _885_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _8189 = _8183;\n    }\n    bool _8196;\n    if (!_8189)\n    {\n        _8196 = _885_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _8196 = _8189;\n    }\n    if (_8196)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _8211 = float4(fa_world_pos, 1.0f);\n    float _8216 = dot(_885_fa_ct_vpw, _8211);\n    float2 uv0 = 0.5f.xx;\n    if (_8216 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _8234 = float2(dot(_885_fa_ct_vpx, _8211), dot(_885_fa_ct_vpy, _8211)) / _8216.xx;\n        float _8242;\n        if (_885_fa_ct_a.y > 0.5f)\n        {\n            _8242 = (_8234.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8242 = 0.5f - (_8234.y * 0.5f);\n        }\n        uv0 = float2((_8234.x * 0.5f) + 0.5f, _8242);\n    }\n    if (_885_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _8263 = fa_xm_size(param_2);\n        float2 _8271 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _8263);\n        if (fa_screen_tex.Load(int3(int2(_8271), 0)).w > 0.5f)\n        {\n            int _8291 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8314 = abs(dx) > _8291;\n                    bool _8322;\n                    if (!_8314)\n                    {\n                        _8322 = abs(dy) > _8291;\n                    }\n                    else\n                    {\n                        _8322 = _8314;\n                    }\n                    if (_8322)\n                    {\n                        continue;\n                    }\n                    float4 _8343 = fa_screen_tex.Load(int3(int2(clamp(_8271 + float2(float(dx), float(dy)), 0.0f.xx, _8263 - 1.0f.xx)), 0));\n                    if (_8343.w > 0.5f)\n                    {\n                        acc += _8343.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _8147 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_8158)\n    {\n        float4 _8391 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _8153), 1.0f);\n        float _8396 = dot(_885_fa_ct_vpw, _8391);\n        uv = 0.5f.xx;\n        if (_8396 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _8413 = float2(dot(_885_fa_ct_vpx, _8391), dot(_885_fa_ct_vpy, _8391)) / _8396.xx;\n            float _8421;\n            if (_885_fa_ct_a.y > 0.5f)\n            {\n                _8421 = (_8413.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _8421 = 0.5f - (_8413.y * 0.5f);\n            }\n            uv = float2((_8413.x * 0.5f) + 0.5f, _8421);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_885_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2574_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2574_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4858 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4861;\n            if (_4858 == 0)\n            {\n                _4861 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4869;\n                if (_4858 == 1)\n                {\n                    _4869 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4877;\n                    if (_4858 == 2)\n                    {\n                        _4877 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4885;\n                        if (_4858 == 3)\n                        {\n                            _4885 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4895 = (_4858 == 4).xxx;\n                            _4885 = float3(_4895.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4895.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4895.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4877 = _4885;\n                    }\n                    _4869 = _4877;\n                }\n                _4861 = _4869;\n            }\n            paint = lerp(_4861, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4917 = int(_2574_fa_shadow_cfg.x + 0.5f);\n    float _4927 = dot(world - _2574_fa_shadow_eye.xyz, _2574_fa_shadow_fwd.xyz);\n    float3 tint_1 = 0.3499999940395355224609375f.xxx;\n    bool _4930 = _4917 > 0;\n    bool _4939;\n    if (_4930)\n    {\n        int param = _4917 - 1;\n        _4939 = _4927 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4939 = _4930;\n    }\n    if (_4939)\n    {\n        tint_1 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4943 = _4917 > 1;\n        bool _4950;\n        if (_4943)\n        {\n            _4950 = _4927 > _2574_fa_shadow_split.x;\n        }\n        else\n        {\n            _4950 = _4943;\n        }\n        if (_4950)\n        {\n            tint_1 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4954 = _4917 > 2;\n        bool _4961;\n        if (_4954)\n        {\n            _4961 = _4927 > _2574_fa_shadow_split.y;\n        }\n        else\n        {\n            _4961 = _4954;\n        }\n        if (_4961)\n        {\n            tint_1 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4965 = _4917 > 3;\n        bool _4972;\n        if (_4965)\n        {\n            _4972 = _4927 > _2574_fa_shadow_split.z;\n        }\n        else\n        {\n            _4972 = _4965;\n        }\n        if (_4972)\n        {\n            tint_1 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint_1, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _10243 = int2(frag) & int2(3, 3);\n    int _10246 = _10243.x;\n    int _10249 = _10243.y;\n    int _10250 = _10249 & 1;\n    int _10263 = _10249 >> 1;\n    return (float((4 * ((2 * ((_10246 & 1) ^ _10250)) + _10250)) + ((2 * ((_10246 >> 1) ^ _10263)) + _10263)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _10286 = _885_fa_retro.z > 0.5f;\n    if (_10286)\n    {\n        float3 param = c;\n        float3 _10291 = fa_linear_to_srgb(param);\n        c = _10291;\n    }\n    float _10296 = exp2(_885_fa_retro.x) - 1.0f;\n    float _10301;\n    if (_885_fa_retro.y > 0.5f)\n    {\n        float _10311;\n        if (gl_FragCoord.x >= _885_fa_stereo_px.x)\n        {\n            _10311 = _885_fa_stereo_px.x;\n        }\n        else\n        {\n            _10311 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_10311, 0.0f);\n        _10301 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10301 = 0.5f;\n    }\n    c = floor((c * _10296) + _10301.xxx) / _10296.xxx;\n    if (_10286)\n    {\n        float3 param_2 = c;\n        float3 _10341 = fa_srgb_to_linear(param_2);\n        c = _10341;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _13534 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _13534 = -_13534;\n    }\n    float2 param = fa_uv;\n    float2 _12640 = fa_retro_uv(param);\n    bool _12647 = _885_fa_stereo_px.x > 0.0f;\n    bool _12655;\n    if (_12647)\n    {\n        _12655 = gl_FragCoord.x >= _885_fa_stereo_px.x;\n    }\n    else\n    {\n        _12655 = _12647;\n    }\n    float4 _12656;\n    if (_12655)\n    {\n        _12656 = _885_fa_camera_pos_r;\n    }\n    else\n    {\n        _12656 = _885_fa_camera_pos;\n    }\n    float3 _12668 = normalize(_12656.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _13547 = { fa_world_pos, _13534, fa_world_tangent, _12640, fa_vertex_color, _12668, gl_FrontFacing };\n    SurfaceInput param_2 = _13547;\n    Surface _12676 = fa_standard_surface(param_2);\n    float3 _13565 = _12676.albedo;\n    float _13566 = _12676.alpha;\n    float3 _13567 = _12676.normal;\n    float _13568 = _12676.metallic;\n    float _13569 = _12676.roughness;\n    float _13570 = _12676.occlusion;\n    float3 _13571 = _12676.emission;\n    float _13572 = _12676.clearcoat;\n    float _13573 = _12676.clearcoat_roughness;\n    float3 _13574 = _12676.sheen_color;\n    float _13575 = _12676.sheen_roughness;\n    float _13576 = _12676.anisotropy;\n    float _13577 = _12676.anisotropy_rotation;\n    float _13578 = _12676.specular;\n    float _13579 = _12676.ior;\n    float3 _13580 = _12676.specular_color;\n    float _13581 = _12676.transmission;\n    float _13582 = _12676.thickness;\n    float3 _13583 = _12676.attenuation_color;\n    float _13584 = _12676.attenuation_distance;\n    float _13585 = _12676.hair;\n    float _13586 = _12676.hair_shift;\n    float _13587 = _12676.hair_secondary_shift;\n    float3 _13588 = _12676.hair_secondary_color;\n    float _13589 = _12676.hair_wrap;\n    float2 _13590 = _12676.hair_flow;\n    SurfaceInput _13555 = { fa_world_pos, _13534, fa_world_tangent, _12640, fa_vertex_color, _12668, gl_FrontFacing };\n    SurfaceInput param_3 = _13555;\n    Surface param_4 = _12676;\n    surface(param_3, param_4);\n    _13565 = param_4.albedo;\n    _13566 = param_4.alpha;\n    _13567 = param_4.normal;\n    _13568 = param_4.metallic;\n    _13569 = param_4.roughness;\n    _13570 = param_4.occlusion;\n    _13571 = param_4.emission;\n    _13572 = param_4.clearcoat;\n    _13573 = param_4.clearcoat_roughness;\n    _13574 = param_4.sheen_color;\n    _13575 = param_4.sheen_roughness;\n    _13576 = param_4.anisotropy;\n    _13577 = param_4.anisotropy_rotation;\n    _13578 = param_4.specular;\n    _13579 = param_4.ior;\n    _13580 = param_4.specular_color;\n    _13581 = param_4.transmission;\n    _13582 = param_4.thickness;\n    _13583 = param_4.attenuation_color;\n    _13584 = param_4.attenuation_distance;\n    _13585 = param_4.hair;\n    _13586 = param_4.hair_shift;\n    _13587 = param_4.hair_secondary_shift;\n    _13588 = param_4.hair_secondary_color;\n    _13589 = param_4.hair_wrap;\n    _13590 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _13534;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _13565 = param_7;\n    _13567 = param_8;\n    if (_885_fa_emissive.w < 0.5f)\n    {\n        Surface _13696 = { _13565, _13566, _13567, _13568, _13569, _13570, _13571, _13572, _13573, _13574, _13575, _13576, _13577, _13578, _13579, _13580, _13581, _13582, _13583, _13584, _13585, _13586, _13587, _13588, _13589, _13590 };\n        Surface param_9 = _13696;\n        float3 param_10 = _13534;\n        fa_apply_weather(param_9, param_10);\n        _13565 = param_9.albedo;\n        _13566 = param_9.alpha;\n        _13567 = param_9.normal;\n        _13568 = param_9.metallic;\n        _13569 = param_9.roughness;\n        _13570 = param_9.occlusion;\n        _13571 = param_9.emission;\n        _13572 = param_9.clearcoat;\n        _13573 = param_9.clearcoat_roughness;\n        _13574 = param_9.sheen_color;\n        _13575 = param_9.sheen_roughness;\n        _13576 = param_9.anisotropy;\n        _13577 = param_9.anisotropy_rotation;\n        _13578 = param_9.specular;\n        _13579 = param_9.ior;\n        _13580 = param_9.specular_color;\n        _13581 = param_9.transmission;\n        _13582 = param_9.thickness;\n        _13583 = param_9.attenuation_color;\n        _13584 = param_9.attenuation_distance;\n        _13585 = param_9.hair;\n        _13586 = param_9.hair_shift;\n        _13587 = param_9.hair_secondary_shift;\n        _13588 = param_9.hair_secondary_color;\n        _13589 = param_9.hair_wrap;\n        _13590 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_885_fa_emissive.w > 0.5f)\n    {\n        result = _13565;\n    }\n    else\n    {\n        float3 _12728 = normalize(_13567);\n        float _12735 = clamp(_13568, 0.0f, 1.0f);\n        float _12739 = clamp(_13569, 0.0500000007450580596923828125f, 1.0f);\n        float _12743 = _12739 * _12739;\n        float _12747 = _12743 * _12743;\n        float _12752 = max(dot(_12728, _12668), 9.9999997473787516355514526367188e-05f);\n        float _12758 = 1.0f - _12735;\n        float _12759 = clamp(_13581, 0.0f, 1.0f) * _12758;\n        float3 _12768 = (_13565 * _12758) * (1.0f - _12759);\n        float3 _12775 = lerp(0.039999999105930328369140625f.xxx, _13565, _12735.xxx);\n        float3 f0 = _12775;\n        SurfaceInput _13563 = { fa_world_pos, _13534, fa_world_tangent, _12640, fa_vertex_color, _12668, gl_FrontFacing };\n        SurfaceInput param_11 = _13563;\n        Surface _13749 = { _13565, _13566, _13567, _13568, _13569, _13570, _13571, _13572, _13573, _13574, _13575, _13576, _13577, _13578, _13579, _13580, _13581, _13582, _13583, _13584, _13585, _13586, _13587, _13588, _13589, _13590 };\n        Surface param_12 = _13749;\n        float3 param_13 = _12728;\n        float3 param_14 = _12668;\n        float param_15 = _12735;\n        float param_16 = _12739;\n        float3 param_17 = _12775;\n        FaLayers _12791 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _12728;\n        float3 lit = (fa_indirect_diffuse(param_18) * _12768) * _13570;\n        if (_12791.on)\n        {\n            lit *= _12791.base_scale;\n        }\n        int _12813 = fa_cl_ndir + fa_cl_local;\n        float3 _12866;\n        float _12937;\n        for (int ln = 0; ln < _12813; ln++)\n        {\n            int param_19 = ln;\n            int _12826 = fa_cl_light(param_19);\n            int param_20 = _12826;\n            if (fa_baked_keep(param_20) <= 0.0f)\n            {\n                continue;\n            }\n            float3 sgn = _13534;\n            bool _12839 = _885_fa_leaf_a.x > 0.0f;\n            bool _12846;\n            if (_12839)\n            {\n                int param_21 = _12826;\n                _12846 = fa_light_type(param_21) < 2.5f;\n            }\n            else\n            {\n                _12846 = _12839;\n            }\n            if (_12846)\n            {\n                int param_22 = _12826;\n                float3 param_23 = fa_world_pos;\n                float3 param_24 = _13534;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24);\n            }\n            bool _12865;\n            if (_12791.on)\n            {\n                _12865 = _12791.coat > 0.0f;\n            }\n            else\n            {\n                _12865 = _12791.on;\n            }\n            if (_12865)\n            {\n                _12866 = _12791.nc;\n            }\n            else\n            {\n                _12866 = _12728;\n            }\n            bool _12886;\n            if (!_12839)\n            {\n                _12886 = _12791.on && _12791.hair_on;\n            }\n            else\n            {\n                _12886 = _12839;\n            }\n            int param_25 = _12826;\n            float3 param_26 = fa_world_pos;\n            float3 param_27 = sgn;\n            float3 param_28 = _12728;\n            float3 param_29 = _12866;\n            bool param_30 = _12886;\n            LightSample _12901 = fa_light_shadowed(param_25, param_26, param_27, param_28, param_29, param_30);\n            float _12908 = dot(_12728, _12901.direction);\n            float _12909 = max(_12908, 0.0f);\n            float _12915 = _12901.attenuation * _12901.shadow;\n            float3 _12920 = normalize(_12901.direction + _12668);\n            float _12925 = max(dot(_12728, _12920), 0.0f);\n            float _12930 = max(dot(_12668, _12920), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_12791.on)\n                {\n                    _12937 = _12791.f90;\n                }\n                else\n                {\n                    _12937 = 1.0f;\n                }\n                int param_31 = _12826;\n                float3 param_32 = fa_world_pos;\n                float3 param_33 = _12728;\n                float3 param_34 = _12668;\n                float3 param_35 = _12768;\n                float3 param_36 = f0;\n                float param_37 = _12937;\n                float param_38 = _12739;\n                float param_39 = _12752;\n                float param_40 = _12915;\n                float3 area = fa_area_shade(param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40);\n                if (_12791.on)\n                {\n                    FaLayers param_41 = _12791;\n                    float3 param_42 = area;\n                    int param_43 = _12826;\n                    float3 param_44 = _12728;\n                    float3 param_45 = _12668;\n                    float3 param_46 = _12901.direction;\n                    float param_47 = _12752;\n                    float param_48 = _12915;\n                    area = fa_area_layers(param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_12791.on)\n                {\n                    FaLayers param_49 = _12791;\n                    float3 param_50 = _12768;\n                    float3 param_51 = f0;\n                    float3 param_52 = _12728;\n                    float3 param_53 = _12668;\n                    float3 param_54 = _12901.direction;\n                    float3 param_55 = _12920;\n                    float param_56 = _12909;\n                    float param_57 = _12752;\n                    float param_58 = _12925;\n                    float param_59 = _12930;\n                    float param_60 = _12743;\n                    float param_61 = _12747;\n                    int param_62 = _12826;\n                    lit += (fa_layers_light(param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61) * ((fa_light_rgb(param_62) * fa_light_tint) * _12915));\n                }\n                else\n                {\n                    float _13039 = ((_12925 * _12925) * (_12747 - 1.0f)) + 1.0f;\n                    int param_63 = _12826;\n                    lit += (((_12768 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _12930, 5.0f))) * (((_12747 / ((3.1415927410125732421875f * _13039) * _13039)) * (0.5f / max(lerp((2.0f * _12909) * _12752, _12909 + _12752, _12743), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _12909))) * (fa_light_rgb(param_63) * fa_light_tint)) * (_12909 * _12915));\n                }\n            }\n            if (_12839 && (!fa_light_is_area))\n            {\n                float _13107 = clamp(-_12908, 0.0f, 1.0f);\n                if (_13107 > 0.0f)\n                {\n                    int param_64 = _12826;\n                    lit += (((_12768 * _885_fa_leaf_b.xyz) * (fa_light_rgb(param_64) * fa_light_tint)) * (((_12915 * _13107) * pow(clamp(dot(_12668, -_12901.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _885_fa_leaf_a.y)) * _885_fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_65 = _12791;\n        float3 param_66 = _12728;\n        float3 param_67 = _12668;\n        float3 param_68 = f0;\n        float param_69 = _12739;\n        float param_70 = _13570;\n        lit += fa_layers_ibl(param_65, param_66, param_67, param_68, param_69, param_70);\n        if (_12759 > 0.0f)\n        {\n            float _13168;\n            if (_12791.on)\n            {\n                _13168 = _12791.f90;\n            }\n            else\n            {\n                _13168 = 1.0f;\n            }\n            float _13176;\n            if (_12791.on)\n            {\n                _13176 = _12791.base_scale;\n            }\n            else\n            {\n                _13176 = 1.0f;\n            }\n            Surface _13776 = { _13565, _13566, _13567, _13568, _13569, _13570, _13571, _13572, _13573, _13574, _13575, _13576, _13577, _13578, _13579, _13580, _13581, _13582, _13583, _13584, _13585, _13586, _13587, _13588, _13589, _13590 };\n            Surface param_71 = _13776;\n            float3 param_72 = _12728;\n            float3 param_73 = _12668;\n            float param_74 = _12739;\n            float3 param_75 = f0;\n            float param_76 = _13168;\n            float param_77 = _13176;\n            float param_78 = _12759;\n            float param_79 = fa_tr_blend;\n            float3 _13200 = fa_transmitted(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, param_79);\n            fa_tr_blend = param_79;\n            lit += _13200;\n        }\n        result = lit;\n    }\n    float3 _13207 = result;\n    float3 _13208 = _13207 + _13571;\n    result = _13208;\n    float3 param_80 = _13208;\n    float3 param_81 = fa_world_pos;\n    result = fa_shadow_debug(param_80, param_81);\n    bool _13217 = _885_fa_fog.w > 0.0f;\n    bool _13224;\n    if (!_13217)\n    {\n        _13224 = _885_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _13224 = _13217;\n    }\n    if (_13224)\n    {\n        bool _13240;\n        if (_12647)\n        {\n            _13240 = gl_FragCoord.x >= _885_fa_stereo_px.x;\n        }\n        else\n        {\n            _13240 = _12647;\n        }\n        float4 _13241;\n        if (_13240)\n        {\n            _13241 = _885_fa_camera_pos_r;\n        }\n        else\n        {\n            _13241 = _885_fa_camera_pos;\n        }\n        float3 _13251 = fa_world_pos - _13241.xyz;\n        float _13257 = dot(_13251, _885_fa_fog_c.xyz);\n        bool _13261 = _885_fa_fog_c.w > 0.5f;\n        float _13262;\n        if (_13261)\n        {\n            _13262 = _13257;\n        }\n        else\n        {\n            _13262 = length(_13251);\n        }\n        float _13274 = _13262 - _885_fa_fog_b.x;\n        if (_13274 > 0.0f)\n        {\n            float _13283 = _885_fa_fog.w * _13274;\n            float tau = _13283 * _13283;\n            if (_885_fa_fog_b.y > 0.0f)\n            {\n                float _13299;\n                if (_13261)\n                {\n                    _13299 = fa_world_pos.y - (_885_fa_fog_c.y * _13257);\n                }\n                else\n                {\n                    bool _13319;\n                    if (_12647)\n                    {\n                        _13319 = gl_FragCoord.x >= _885_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _13319 = _12647;\n                    }\n                    float4 _13320;\n                    if (_13319)\n                    {\n                        _13320 = _885_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _13320 = _885_fa_camera_pos;\n                    }\n                    _13299 = _13320.y;\n                }\n                float _13339 = lerp(_13299, fa_world_pos.y, clamp(_885_fa_fog_b.x / _13262, 0.0f, 1.0f));\n                float _13343 = fa_world_pos.y - _13339;\n                float _13348 = _13339 - _885_fa_fog_b.z;\n                float _13353 = fa_world_pos.y - _885_fa_fog_b.z;\n                bool _13356 = _13348 <= 0.0f;\n                bool _13357 = !_13356;\n                bool _13363;\n                if (_13357)\n                {\n                    _13363 = _885_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13363 = _13356;\n                }\n                float _13364;\n                if (_13363)\n                {\n                    _13364 = _885_fa_fog_b.y;\n                }\n                else\n                {\n                    _13364 = _885_fa_fog_b.y * exp(-min(_885_fa_fog_b.w * _13348, 80.0f));\n                }\n                bool _13391;\n                if (_13357)\n                {\n                    _13391 = _885_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13391 = _13356;\n                }\n                float _13392;\n                if (_13391)\n                {\n                    _13392 = _885_fa_fog_b.y * _13348;\n                }\n                else\n                {\n                    _13392 = (_885_fa_fog_b.y * (1.0f - exp(-min(_885_fa_fog_b.w * _13348, 80.0f)))) / _885_fa_fog_b.w;\n                }\n                bool _13417 = _13353 <= 0.0f;\n                bool _13424;\n                if (!_13417)\n                {\n                    _13424 = _885_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13424 = _13417;\n                }\n                float _13425;\n                if (_13424)\n                {\n                    _13425 = _885_fa_fog_b.y * _13353;\n                }\n                else\n                {\n                    _13425 = (_885_fa_fog_b.y * (1.0f - exp(-min(_885_fa_fog_b.w * _13353, 80.0f)))) / _885_fa_fog_b.w;\n                }\n                float _13452;\n                if (abs(_13343) < 0.001000000047497451305389404296875f)\n                {\n                    _13452 = _13364;\n                }\n                else\n                {\n                    _13452 = (_13425 - _13392) / _13343;\n                }\n                tau += (_13274 * max(_13452, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_885_fa_retro.w > 0.5f)\n            {\n                f = clamp((_13262 - _885_fa_retro_b.x) / max(_885_fa_retro_b.y - _885_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _885_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _13505 = 1.0f - fa_tr_blend;\n        result /= _13505.xxx;\n        _13566 *= _13505;\n    }\n    if (_885_fa_retro.x > 0.0f)\n    {\n        float3 param_82 = result;\n        float3 _13522 = fa_retro_depth(param_82);\n        result = _13522;\n    }\n    fa_frag_color = float4(result, _13566);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_885",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2574",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9773",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_885",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2574",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9773",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_885",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2574",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9773",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_885",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2574",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9773",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _89_fa_view_proj : packoffset(c0);\n    row_major float4x4 _89_fa_light_vp : packoffset(c4);\n    float4 _89_fa_uv_scale : packoffset(c8);\n    float4 _89_fa_time : packoffset(c9);\n    float4 _89_fa_lm_so : packoffset(c10);\n    float4 _89_fa_retro : packoffset(c11);\n    float4 _89_fa_weather : packoffset(c12);\n    float4 _89_fa_weather2 : packoffset(c13);\n    float4 _89_fa_wind_a : packoffset(c14);\n    float4 _89_fa_wind_b : packoffset(c15);\n    row_major float4x4 _89_fa_view_proj_r : packoffset(c16);\n    float4 _89_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _393_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _393_fa_vel_prev_vp : packoffset(c4);\n    float4 _393_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_inst_d0 : TEXCOORD9;\n    float4 fa_inst_d1 : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float fa_pre_depth : TEXCOORD7;\n    float3 fa_pre_r0 : TEXCOORD8;\n    float3 fa_pre_r1 : TEXCOORD9;\n    float3 fa_pre_r2 : TEXCOORD10;\n    float3 fa_vel_cur : TEXCOORD11;\n    float3 fa_vel_prev : TEXCOORD12;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic float raise;\nstatic float4 tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _197 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_197 >> 16) & 255), float((_197 >> 8) & 255), float(_197 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nfloat4 fa_time_now()\n{\n    return _89_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _262 = cross(model[1].xyz, model[2].xyz);\n    float _266 = (dot(model[0].xyz, _262) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _677 = { mul(float4(position, 1.0f), model).xyz, (((_262 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _266, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _266), texcoord0 * _89_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _677;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _98 = _89_fa_stereo.x > 0.5f;\n    bool _108;\n    if (_98)\n    {\n        _108 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _108 = _98;\n    }\n    float4x4 _110;\n    if (_108)\n    {\n        _110 = _89_fa_view_proj_r;\n    }\n    else\n    {\n        _110 = _89_fa_view_proj;\n    }\n    return _110;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _126 = _89_fa_retro.x > 0.0f;\n    bool _133;\n    if (_126)\n    {\n        _133 = p.w > 0.0f;\n    }\n    else\n    {\n        _133 = _126;\n    }\n    if (_133)\n    {\n        float2 _146 = float2(_89_fa_retro.x * _89_fa_retro.y, _89_fa_retro.x) * 0.5f;\n        float4 _147 = p;\n        float _150 = p.w;\n        float _161 = p.w;\n        float2 _162 = (floor(((_147.xy / _150.xx) * _146) + 0.5f.xx) / _146) * _161;\n        p.x = _162.x;\n        p.y = _162.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _174;\n    if (_89_fa_retro.z > 0.5f)\n    {\n        _174 = uv * p.w;\n    }\n    else\n    {\n        _174 = uv;\n    }\n    return _174;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _397;\n    if (has_prev)\n    {\n        _397 = _393_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _397 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _412 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _678 = _412.world_pos;\n    float2 _681 = _412.uv;\n    VertexData param_6 = _412;\n    vertex(param_6);\n    _678 = param_6.world_pos;\n    _681 = param_6.uv;\n    float4 _426 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _444 = mul(_426, fa_view_proj_eye());\n    float4 clip = _444;\n    float4 param_7 = _444;\n    float4 _450 = fa_retro_snap(param_7);\n    clip = _450;\n    float2 param_8 = _681;\n    float4 param_9 = _450;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_678, 1.0f), _89_fa_light_vp).z;\n    fa_pre_r0 = float3(_89_fa_light_vp[0].x, _89_fa_light_vp[1].x, _89_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_89_fa_light_vp[0].y, _89_fa_light_vp[1].y, _89_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_89_fa_light_vp[0].z, _89_fa_light_vp[1].z, _89_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_397)\n    {\n        fa_vtime.x = _393_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_426, _393_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _393_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    stage_output.fa_inst_v0 = fa_inst_v0;\n    stage_output.fa_inst_v1 = fa_inst_v1;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _187_boost : packoffset(c0);\n    float _187_fa_pad0 : packoffset(c0.y);\n    float _187_fa_pad1 : packoffset(c0.z);\n    float _187_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _687_fa_camera_pos : packoffset(c0);\n    float4 _687_fa_ambient : packoffset(c1);\n    float4 _687_fa_base_color : packoffset(c2);\n    float4 _687_fa_emissive : packoffset(c3);\n    float4 _687_fa_model_emissive : packoffset(c4);\n    float4 _687_fa_pbr : packoffset(c5);\n    float4 _687_fa_maps : packoffset(c6);\n    float4 _687_fa_fog : packoffset(c7);\n    float4 _687_fa_fog_b : packoffset(c8);\n    float4 _687_fa_fog_c : packoffset(c9);\n    float4 _687_fa_counts : packoffset(c10);\n    float4 _687_fa_env_sky : packoffset(c11);\n    float4 _687_fa_env_horizon : packoffset(c12);\n    float4 _687_fa_time : packoffset(c13);\n    float4 _687_fa_cl_vpx : packoffset(c14);\n    float4 _687_fa_cl_vpy : packoffset(c15);\n    float4 _687_fa_cl_vpw : packoffset(c16);\n    float4 _687_fa_cl_fwd : packoffset(c17);\n    float4 _687_fa_cl_grid : packoffset(c18);\n    float4 _687_fa_cl_info : packoffset(c19);\n    float4 _687_fa_layers_a : packoffset(c20);\n    float4 _687_fa_layers_b : packoffset(c21);\n    float4 _687_fa_layers_c : packoffset(c22);\n    float4 _687_fa_layers_d : packoffset(c23);\n    float4 _687_fa_ct_a : packoffset(c24);\n    float4 _687_fa_ct_b : packoffset(c25);\n    float4 _687_fa_ct_vpx : packoffset(c26);\n    float4 _687_fa_ct_vpy : packoffset(c27);\n    float4 _687_fa_ct_vpw : packoffset(c28);\n    float4 _687_fa_ct_fwd : packoffset(c29);\n    float4 _687_fa_tr_a : packoffset(c30);\n    float4 _687_fa_tr_b : packoffset(c31);\n    float4 _687_fa_probe_sh[9] : packoffset(c32);\n    float4 _687_fa_atlas : packoffset(c41);\n    float4 _687_fa_rpa_tile : packoffset(c42);\n    float4 _687_fa_rpa_pos : packoffset(c43);\n    float4 _687_fa_rpa_bx : packoffset(c44);\n    float4 _687_fa_rpa_by : packoffset(c45);\n    float4 _687_fa_rpa_bz : packoffset(c46);\n    float4 _687_fa_rpb_tile : packoffset(c47);\n    float4 _687_fa_rpb_pos : packoffset(c48);\n    float4 _687_fa_rpb_bx : packoffset(c49);\n    float4 _687_fa_rpb_by : packoffset(c50);\n    float4 _687_fa_rpb_bz : packoffset(c51);\n    float4 _687_fa_gi : packoffset(c52);\n    float4 _687_fa_gi_px : packoffset(c53);\n    float4 _687_fa_retro : packoffset(c54);\n    float4 _687_fa_retro_b : packoffset(c55);\n    float4 _687_fa_layers_e : packoffset(c56);\n    float4 _687_fa_layers_f : packoffset(c57);\n    float4 _687_fa_leaf_a : packoffset(c58);\n    float4 _687_fa_leaf_b : packoffset(c59);\n    float4 _687_fa_weather : packoffset(c60);\n    float4 _687_fa_weather2 : packoffset(c61);\n    float4 _687_fa_vt[5] : packoffset(c62);\n    float4 _687_fa_weather3 : packoffset(c67);\n    float4 _687_fa_weather4 : packoffset(c68);\n    float4 _687_fa_camera_pos_r : packoffset(c69);\n    float4 _687_fa_stereo_px : packoffset(c70);\n};\n\nTexture2D<float4> fa_light_tex : register(t5);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float fa_pre_depth : TEXCOORD7;\n    float3 fa_pre_r0 : TEXCOORD8;\n    float3 fa_pre_r1 : TEXCOORD9;\n    float3 fa_pre_r2 : TEXCOORD10;\n    float3 fa_vel_cur : TEXCOORD11;\n    float3 fa_vel_prev : TEXCOORD12;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_footprint;\nstatic float raise;\nstatic float4 tint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _692;\n    if (_687_fa_retro_b.z > 0.5f)\n    {\n        _692 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _692 = uv;\n    }\n    return _692;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _223;\n    if (info.x < 0.0f)\n    {\n        _223 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _223 = info.x;\n    }\n    int _235 = int(_223);\n    int param = _235 + (level >> 1);\n    float4 _242 = fa_vt_texel(param);\n    float2 _247;\n    if ((level & 1) == 0)\n    {\n        _247 = _242.xy;\n    }\n    else\n    {\n        _247 = _242.zw;\n    }\n    float2 _266 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _269 = frac(uv);\n    float2 _284 = min(floor((_269 * _266) * 0.0078125f.xx), ceil(_266 * 0.0078125f.xx) - 1.0f.xx);\n    int _300 = (int(_247.x) + (int(_284.y) * int(_247.y))) + int(_284.x);\n    int param_1 = (_235 + 8) + (_300 >> 2);\n    float4 _309 = fa_vt_texel(param_1);\n    int _313 = _300 & 3;\n    float _317;\n    if (_313 == 0)\n    {\n        _317 = _309.x;\n    }\n    else\n    {\n        float _325;\n        if (_313 == 1)\n        {\n            _325 = _309.y;\n        }\n        else\n        {\n            float _333;\n            if (_313 == 2)\n            {\n                _333 = _309.z;\n            }\n            else\n            {\n                _333 = _309.w;\n            }\n            _325 = _333;\n        }\n        _317 = _325;\n    }\n    float _347 = max(_317 - 1.0f, 0.0f);\n    float _352 = floor(_347 * 0.000244140625f);\n    float _357 = _347 - (_352 * 4096.0f);\n    float _362 = floor(_357 * 0.015625f);\n    float2 _378 = max(floor(info.yz * exp2(-_352)), 1.0f.xx);\n    return float4((((float2(_357 - (_362 * 64.0f), _362) * 136.0f) + 4.0f.xx) + clamp((_269 * _378) - (min(floor(_284 * exp2(float(level) - _352)), ceil(_378 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _378 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _435 = dx * info.yz;\n    float2 _440 = dy * info.yz;\n    float _444 = dot(_435, _435);\n    float _448 = dot(_440, _440);\n    float _470 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _481 = clamp((0.5f * log2(max(max(min(_444, _448), max(_444, _448) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _470);\n    float _484 = floor(_481);\n    weight = _481 - _484;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_484);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_484 + 1.0f, _470));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _511 = dx * tap.zw;\n    float2 _516 = dy * tap.zw;\n    float _524 = max(length(_511), length(_516)) * side;\n    float _528;\n    if (_524 > 4.0f)\n    {\n        _528 = 4.0f / _524;\n    }\n    else\n    {\n        _528 = 1.0f;\n    }\n    return float4(_511 * _528, _516 * _528);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _570 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _576 = min(_570, 128.0f.xx - _570);\n    float3 _591 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _602 = (min(_576.x, _576.y) < 2.0f).xxx;\n    return float4(float3(_602.x ? 0.0f.xxx.x : _591.x, _602.y ? 0.0f.xxx.y : _591.y, _602.z ? 0.0f.xxx.z : _591.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _669 = fa_linear_to_srgb(param);\n        c = _669;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _677 = fa_srgb_to_linear(param_1);\n            c = _677;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _109;\n    if (i.front_facing)\n    {\n        _109 = i.world_normal;\n    }\n    else\n    {\n        _109 = -i.world_normal;\n    }\n    float3 _133 = normalize(i.world_tangent.xyz - (_109 * dot(_109, i.world_tangent.xyz)));\n    float3 _161 = normalize(((_133 * m.x) + ((cross(_109, _133) * i.world_tangent.w) * m.y)) + (_109 * m.z));\n    float3 _164;\n    if (i.front_facing)\n    {\n        _164 = _161;\n    }\n    else\n    {\n        _164 = -_161;\n    }\n    return _164;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _718 = ddx(i.uv);\n    float2 _722 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_687_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _687_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _718;\n        float2 param_3 = _722;\n        float param_4 = _687_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _718;\n        float2 param_9 = _722;\n        float4 param_10 = param_5;\n        float param_11 = _687_fa_vt[0].w;\n        float4 _764 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _718;\n        float2 param_13 = _722;\n        float4 param_14 = param_6;\n        float param_15 = _687_fa_vt[0].w;\n        float4 _775 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _764.xy, _764.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _775.xy, _775.zw), param_7.xxxx);\n        if (_687_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _687_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _687_fa_env_horizon.w);\n    }\n    float param_19 = _687_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _834 = fa_tex_fix(param_21, param_22);\n    float4 _1936 = base_t;\n    _1936.x = _834.x;\n    _1936.y = _834.y;\n    _1936.z = _834.z;\n    base_t = _1936;\n    float4 _849 = (_1936 * _687_fa_base_color) * i.vertex_color;\n    float3 _1868 = i.world_normal;\n    float2 _1891 = 0.0f.xx;\n    if (_687_fa_maps.z > 0.5f)\n    {\n        float2 _871 = ddx(i.uv);\n        float2 _875 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_687_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _687_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _871;\n            float2 param_26 = _875;\n            float param_27 = _687_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _871;\n            float2 param_32 = _875;\n            float4 param_33 = param_28;\n            float param_34 = _687_fa_vt[1].w;\n            float4 _914 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _871;\n            float2 param_36 = _875;\n            float4 param_37 = param_29;\n            float param_38 = _687_fa_vt[1].w;\n            float4 _925 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _914.xy, _914.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _925.xy, _925.zw), param_30.xxxx);\n            if (_687_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _687_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _687_fa_env_horizon.w);\n        }\n        float param_42 = _687_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _984 = fa_tex_fix(param_44, param_45);\n        float3 m = (_984 * 2.0f) - 1.0f.xxx;\n        bool _991 = _687_fa_layers_f.w > 0.5f;\n        bool _998;\n        if (_991)\n        {\n            _998 = _687_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _998 = _991;\n        }\n        if (_998)\n        {\n            _1891 = m.xy;\n        }\n        else\n        {\n            float3 _1007 = m;\n            float2 _1009 = _1007.xy * _687_fa_maps.x;\n            float3 _1945 = _1007;\n            _1945.x = _1009.x;\n            _1945.y = _1009.y;\n            m = _1945;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1945;\n            _1868 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1023 = ddx(i.uv);\n    float2 _1027 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_687_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _687_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1023;\n        float2 param_51 = _1027;\n        float param_52 = _687_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _1023;\n        float2 param_57 = _1027;\n        float4 param_58 = param_53;\n        float param_59 = _687_fa_vt[2].w;\n        float4 _1066 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1023;\n        float2 param_61 = _1027;\n        float4 param_62 = param_54;\n        float param_63 = _687_fa_vt[2].w;\n        float4 _1077 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1066.xy, _1066.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1077.xy, _1077.zw), param_55.xxxx);\n        if (_687_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _687_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _687_fa_env_horizon.w);\n    }\n    float param_67 = _687_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1135 = fa_tex_fix(param_69, param_70);\n    float4 _1949 = mrt;\n    _1949.x = _1135.x;\n    _1949.y = _1135.y;\n    _1949.z = _1135.z;\n    mrt = _1949;\n    float2 _1161 = ddx(i.uv);\n    float2 _1165 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_687_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _687_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1161;\n        float2 param_74 = _1165;\n        float param_75 = _687_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1161;\n        float2 param_80 = _1165;\n        float4 param_81 = param_76;\n        float param_82 = _687_fa_vt[3].w;\n        float4 _1204 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1161;\n        float2 param_84 = _1165;\n        float4 param_85 = param_77;\n        float param_86 = _687_fa_vt[3].w;\n        float4 _1215 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1204.xy, _1204.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1215.xy, _1215.zw), param_78.xxxx);\n        if (_687_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _687_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _687_fa_env_horizon.w);\n    }\n    float param_90 = _687_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1275 = fa_tex_fix(param_92, param_93);\n    float2 _1287 = ddx(i.uv);\n    float2 _1291 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_687_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _687_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1287;\n        float2 param_97 = _1291;\n        float param_98 = _687_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1287;\n        float2 param_103 = _1291;\n        float4 param_104 = param_99;\n        float param_105 = _687_fa_vt[4].w;\n        float4 _1330 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1287;\n        float2 param_107 = _1291;\n        float4 param_108 = param_100;\n        float param_109 = _687_fa_vt[4].w;\n        float4 _1341 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1330.xy, _1330.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1341.xy, _1341.zw), param_101.xxxx);\n        if (_687_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _687_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _687_fa_env_horizon.w);\n    }\n    float param_113 = _687_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1405 = fa_tex_fix(param_115, param_116);\n    float _1873 = _687_fa_layers_a.x;\n    float _1874 = _687_fa_layers_a.y;\n    float _1877 = _687_fa_layers_a.z;\n    float _1876 = _687_fa_layers_b.w;\n    float _1879 = _687_fa_layers_c.x;\n    if (_687_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_687_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1873 *= _1275.y;\n            _1874 *= _1275.z;\n            _1876 *= occ_t.w;\n        }\n        if (_687_fa_layers_c.z > 1.5f)\n        {\n            _1877 *= mrt.x;\n            _1879 *= mrt.w;\n        }\n    }\n    Surface _1918 = { _849.xyz, _849.w, _1868, clamp(_687_fa_pbr.x * _1135.z, 0.0f, 1.0f), clamp(_687_fa_pbr.y * _1135.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_687_fa_maps.y * (_1275.x - 1.0f)), _687_fa_emissive.xyz + (_687_fa_model_emissive.xyz * _1405), _1873, _1874, _687_fa_layers_b.xyz, _1876, _1877, _687_fa_layers_a.w, _1879, _687_fa_layers_c.y, _687_fa_layers_d.xyz, _687_fa_tr_a.x, _687_fa_tr_a.y, _687_fa_tr_b.xyz, _687_fa_tr_a.z, _687_fa_layers_e.x, _687_fa_layers_e.y, _687_fa_layers_e.z, _687_fa_layers_f.xyz, _687_fa_layers_e.w, _1891 };\n    return _1918;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * _187_boost);\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _1739 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1739 = -_1739;\n    }\n    float2 param = fa_uv;\n    float2 _1573 = fa_retro_uv(param);\n    bool _1581 = _687_fa_stereo_px.x > 0.0f;\n    bool _1589;\n    if (_1581)\n    {\n        _1589 = gl_FragCoord.x >= _687_fa_stereo_px.x;\n    }\n    else\n    {\n        _1589 = _1581;\n    }\n    float4 _1590;\n    if (_1589)\n    {\n        _1590 = _687_fa_camera_pos_r;\n    }\n    else\n    {\n        _1590 = _687_fa_camera_pos;\n    }\n    float3 _1603 = normalize(_1590.xyz - fa_world_pos);\n    SurfaceInput _1752 = { fa_world_pos, _1739, fa_world_tangent, _1573, fa_vertex_color, _1603, gl_FrontFacing };\n    SurfaceInput param_1 = _1752;\n    SurfaceInput _1760 = { fa_world_pos, _1739, fa_world_tangent, _1573, fa_vertex_color, _1603, gl_FrontFacing };\n    SurfaceInput param_2 = _1760;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _1618 = normalize(param_3.normal);\n    float3 _1633 = normalize(float3(dot(fa_pre_r0, _1618), dot(fa_pre_r1, _1618), dot(fa_pre_r2, _1618)));\n    float _1645 = _1633.z;\n    float2 e = _1633.xy / ((abs(_1633.x) + abs(_1633.y)) + abs(_1645)).xx;\n    if (_1645 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _1688 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _1695;\n    if (_1688)\n    {\n        _1695 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _1695 = _1688;\n    }\n    if (_1695)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_187",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_687",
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
            "inst_name": "_187",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_687",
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
            "inst_name": "_187",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_687",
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
            "inst_name": "_187",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_687",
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
