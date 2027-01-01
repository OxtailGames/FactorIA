{
  "format": "factoria.shader/1",
  "engine": "0.85.0",
  "template": "e7ab4f46ee1961c80b76735e18c54c746e01f917723be2f71980bbecd0f6cfa0",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _5474[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _748_fa_camera_pos : packoffset(c0);\n    float4 _748_fa_ambient : packoffset(c1);\n    float4 _748_fa_base_color : packoffset(c2);\n    float4 _748_fa_emissive : packoffset(c3);\n    float4 _748_fa_model_emissive : packoffset(c4);\n    float4 _748_fa_pbr : packoffset(c5);\n    float4 _748_fa_maps : packoffset(c6);\n    float4 _748_fa_fog : packoffset(c7);\n    float4 _748_fa_fog_b : packoffset(c8);\n    float4 _748_fa_fog_c : packoffset(c9);\n    float4 _748_fa_counts : packoffset(c10);\n    float4 _748_fa_env_sky : packoffset(c11);\n    float4 _748_fa_env_horizon : packoffset(c12);\n    float4 _748_fa_time : packoffset(c13);\n    float4 _748_fa_cl_vpx : packoffset(c14);\n    float4 _748_fa_cl_vpy : packoffset(c15);\n    float4 _748_fa_cl_vpw : packoffset(c16);\n    float4 _748_fa_cl_fwd : packoffset(c17);\n    float4 _748_fa_cl_grid : packoffset(c18);\n    float4 _748_fa_cl_info : packoffset(c19);\n    float4 _748_fa_layers_a : packoffset(c20);\n    float4 _748_fa_layers_b : packoffset(c21);\n    float4 _748_fa_layers_c : packoffset(c22);\n    float4 _748_fa_layers_d : packoffset(c23);\n    float4 _748_fa_ct_a : packoffset(c24);\n    float4 _748_fa_ct_b : packoffset(c25);\n    float4 _748_fa_ct_vpx : packoffset(c26);\n    float4 _748_fa_ct_vpy : packoffset(c27);\n    float4 _748_fa_ct_vpw : packoffset(c28);\n    float4 _748_fa_ct_fwd : packoffset(c29);\n    float4 _748_fa_tr_a : packoffset(c30);\n    float4 _748_fa_tr_b : packoffset(c31);\n    float4 _748_fa_probe_sh[9] : packoffset(c32);\n    float4 _748_fa_atlas : packoffset(c41);\n    float4 _748_fa_rpa_tile : packoffset(c42);\n    float4 _748_fa_rpa_pos : packoffset(c43);\n    float4 _748_fa_rpa_bx : packoffset(c44);\n    float4 _748_fa_rpa_by : packoffset(c45);\n    float4 _748_fa_rpa_bz : packoffset(c46);\n    float4 _748_fa_rpb_tile : packoffset(c47);\n    float4 _748_fa_rpb_pos : packoffset(c48);\n    float4 _748_fa_rpb_bx : packoffset(c49);\n    float4 _748_fa_rpb_by : packoffset(c50);\n    float4 _748_fa_rpb_bz : packoffset(c51);\n    float4 _748_fa_gi : packoffset(c52);\n    float4 _748_fa_gi_px : packoffset(c53);\n    float4 _748_fa_retro : packoffset(c54);\n    float4 _748_fa_retro_b : packoffset(c55);\n    float4 _748_fa_layers_e : packoffset(c56);\n    float4 _748_fa_layers_f : packoffset(c57);\n    float4 _748_fa_leaf_a : packoffset(c58);\n    float4 _748_fa_leaf_b : packoffset(c59);\n    float4 _748_fa_weather : packoffset(c60);\n    float4 _748_fa_weather2 : packoffset(c61);\n    float4 _748_fa_weather3 : packoffset(c62);\n    float4 _748_fa_weather4 : packoffset(c63);\n    float4 _748_fa_camera_pos_r : packoffset(c64);\n    float4 _748_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2442_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2442_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2442_fa_shadow_info[4] : packoffset(c20);\n    float4 _2442_fa_shadow_split : packoffset(c24);\n    float4 _2442_fa_shadow_cfg : packoffset(c25);\n    float4 _2442_fa_shadow_bias : packoffset(c26);\n    float4 _2442_fa_shadow_eye : packoffset(c27);\n    float4 _2442_fa_shadow_fwd : packoffset(c28);\n    float4 _2442_fa_shadow_lcfg : packoffset(c29);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _8649_boost : packoffset(c0);\n    float _8649_fa_pad0 : packoffset(c0.y);\n    float _8649_fa_pad1 : packoffset(c0.z);\n    float _8649_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float3 fa_lm : TEXCOORD7;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_water_see;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\nstatic float raise;\nstatic float4 tint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8717;\n    if (_748_fa_retro_b.z > 0.5f)\n    {\n        _8717 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8717 = uv;\n    }\n    return _8717;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1706 = _748_fa_cl_info.x < 0.0f;\n    bool _1713;\n    if (!_1706)\n    {\n        _1713 = _748_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1713 = _1706;\n    }\n    bool _1721;\n    if (!_1713)\n    {\n        _1721 = _748_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1721 = _1713;\n    }\n    bool _1728;\n    if (!_1721)\n    {\n        _1728 = _748_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1728 = _1721;\n    }\n    bool _1735;\n    if (!_1728)\n    {\n        _1735 = _748_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1735 = _1728;\n    }\n    if (_1735)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1745 = float4(world_pos, 1.0f);\n    float _1751 = dot(_748_fa_cl_vpw, _1745);\n    if (!(_1751 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1773 = float2(dot(_748_fa_cl_vpx, _1745), dot(_748_fa_cl_vpy, _1745)) / _1751.xx;\n    int _1777 = int(_748_fa_cl_grid.x);\n    int _1781 = int(_748_fa_cl_grid.y);\n    int param = (int(_748_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_748_fa_cl_fwd.xyz, world_pos) + _748_fa_cl_fwd.w, _748_fa_cl_grid.w) / _748_fa_cl_grid.w) * _748_fa_cl_grid.z)), 0, int(_748_fa_cl_info.y) - 1) * _1781) + clamp(int(floor(((_1773.y * 0.5f) + 0.5f) * _748_fa_cl_grid.y)), 0, _1781 - 1)) * _1777)) + clamp(int(floor(((_1773.x * 0.5f) + 0.5f) * _748_fa_cl_grid.x)), 0, _1777 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1857 = fa_cluster_texel(param);\n    return int2(int(_1857.x), int(_1857.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _7441 = dot(_748_fa_ct_fwd.xyz, world_pos) + _748_fa_ct_fwd.w;\n    float _7444 = fwidth(_7441);\n    bool _7447 = _748_fa_ct_b.y > 0.5f;\n    bool _7454;\n    if (!_7447)\n    {\n        _7454 = _748_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7454 = _7447;\n    }\n    if (_7454)\n    {\n        fa_rt_slope = min(1.5f * _7444, 0.100000001490116119384765625f * _7441);\n    }\n    fa_cl_ndir = int(_748_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7469 = fa_cluster_lookup(param);\n    fa_cl_slot = _7469.x;\n    fa_cl_local = _7469.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8701 = fa_linear_to_srgb(param);\n        c = _8701;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8709 = fa_srgb_to_linear(param_1);\n            c = _8709;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _632;\n    if (i.front_facing)\n    {\n        _632 = i.world_normal;\n    }\n    else\n    {\n        _632 = -i.world_normal;\n    }\n    float3 _656 = normalize(i.world_tangent.xyz - (_632 * dot(_632, i.world_tangent.xyz)));\n    float3 _683 = normalize(((_656 * m.x) + ((cross(_632, _656) * i.world_tangent.w) * m.y)) + (_632 * m.z));\n    float3 _686;\n    if (i.front_facing)\n    {\n        _686 = _683;\n    }\n    else\n    {\n        _686 = -_683;\n    }\n    return _686;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _748_fa_env_horizon.w);\n    float param = _748_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8863 = fa_tex_fix(param_2, param_3);\n    float4 _12336 = base_t;\n    _12336.x = _8863.x;\n    _12336.y = _8863.y;\n    _12336.z = _8863.z;\n    base_t = _12336;\n    float4 _8877 = (_12336 * _748_fa_base_color) * i.vertex_color;\n    float3 _12050 = i.world_normal;\n    float2 _12073 = 0.0f.xx;\n    if (_748_fa_maps.z > 0.5f)\n    {\n        float param_4 = _748_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _748_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8912 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8912 * 2.0f) - 1.0f.xxx;\n        bool _8919 = _748_fa_layers_f.w > 0.5f;\n        bool _8926;\n        if (_8919)\n        {\n            _8926 = _748_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8926 = _8919;\n        }\n        if (_8926)\n        {\n            _12073 = m.xy;\n        }\n        else\n        {\n            float3 _8935 = m;\n            float2 _8937 = _8935.xy * _748_fa_maps.x;\n            float3 _12344 = _8935;\n            _12344.x = _8937.x;\n            _12344.y = _8937.y;\n            m = _12344;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _12344;\n            _12050 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _748_fa_env_horizon.w);\n    float param_10 = _748_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8967 = fa_tex_fix(param_12, param_13);\n    float4 _12347 = mrt;\n    _12347.x = _8967.x;\n    _12347.y = _8967.y;\n    _12347.z = _8967.z;\n    mrt = _12347;\n    float4 _8997 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _748_fa_env_horizon.w);\n    float param_14 = _748_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _8997.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _9008 = fa_tex_fix(param_16, param_17);\n    float param_18 = _748_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _748_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _9040 = fa_tex_fix(param_20, param_21);\n    float _12055 = _748_fa_layers_a.x;\n    float _12056 = _748_fa_layers_a.y;\n    float _12059 = _748_fa_layers_a.z;\n    float _12058 = _748_fa_layers_b.w;\n    float _12061 = _748_fa_layers_c.x;\n    if (_748_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_748_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _12055 *= _9008.y;\n            _12056 *= _9008.z;\n            _12058 *= _8997.w;\n        }\n        if (_748_fa_layers_c.z > 1.5f)\n        {\n            _12059 *= mrt.x;\n            _12061 *= mrt.w;\n        }\n    }\n    Surface _12100 = { _8877.xyz, _8877.w, _12050, clamp(_748_fa_pbr.x * _8967.z, 0.0f, 1.0f), clamp(_748_fa_pbr.y * _8967.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_748_fa_maps.y * (_9008.x - 1.0f)), _748_fa_emissive.xyz + (_748_fa_model_emissive.xyz * _9040), _12055, _12056, _748_fa_layers_b.xyz, _12058, _12059, _748_fa_layers_a.w, _12061, _748_fa_layers_c.y, _748_fa_layers_d.xyz, _748_fa_tr_a.x, _748_fa_tr_a.y, _748_fa_tr_b.xyz, _748_fa_tr_a.z, _748_fa_layers_e.x, _748_fa_layers_e.y, _748_fa_layers_e.z, _748_fa_layers_f.xyz, _748_fa_layers_e.w, _12073 };\n    return _12100;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * _8649_boost);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1937 = rect.zw - rect.xy;\n    float2 _1941 = _1937 * atlas;\n    float2 _1945 = ddx * _1941;\n    float2 _1949 = ddy * _1941;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1937), clamp(0.5f * log2(max(max(dot(_1945, _1945), dot(_1949, _1949)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1982 = _748_fa_counts.y < 0.5f;\n    bool _1989;\n    if (!_1982)\n    {\n        _1989 = _748_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1989 = _1982;\n    }\n    if (_1989)\n    {\n        return;\n    }\n    float3 _1995 = ddx(world_pos);\n    float3 _1998 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2002 = fa_cluster_texel(param);\n    int _2006 = int(_2002.w);\n    if (_2006 < 1)\n    {\n        return;\n    }\n    int _2016 = int(_748_fa_counts.y + 0.5f);\n    int param_1 = _2016;\n    float4 _2020 = fa_light_texel(param_1);\n    float2 _2023 = _2020.yz;\n    int _2027 = int(_2020.w);\n    int param_2 = _2016 + 1;\n    float4 _2032 = fa_light_texel(param_2);\n    float _2033 = _2032.x;\n    int _2039 = int(_748_fa_counts.w + 0.5f) - 1;\n    int _2043 = int(_2002.z);\n    float3 _2308;\n    for (int k = 0; k < _2006; k++)\n    {\n        int _2056 = _2043 + k;\n        int param_3 = _2027 + (_2056 >> 2);\n        int _2073 = (_2016 + 2) + (int(fa_light_texel(param_3)[_2056 & 3]) * 7);\n        int param_4 = _2073 + 6;\n        float4 _2078 = fa_light_texel(param_4);\n        if (((int(_2078.w + 0.5f) >> _2039) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2073;\n        float4 _2093 = fa_light_texel(param_5);\n        int param_6 = _2073 + 1;\n        float4 _2098 = fa_light_texel(param_6);\n        int param_7 = _2073 + 2;\n        float4 _2103 = fa_light_texel(param_7);\n        float3 _2106 = _2093.xyz;\n        float _2111 = dot(_2106, world_pos) + _2093.w;\n        float3 _2113 = _2098.xyz;\n        float _2118 = dot(_2113, world_pos) + _2098.w;\n        float3 _2120 = _2103.xyz;\n        float _2125 = dot(_2120, world_pos) + _2103.w;\n        bool _2130 = abs(_2111) > 0.5f;\n        bool _2138;\n        if (!_2130)\n        {\n            _2138 = abs(_2118) > 0.5f;\n        }\n        else\n        {\n            _2138 = _2130;\n        }\n        bool _2146;\n        if (!_2138)\n        {\n            _2146 = abs(_2125) > 0.5f;\n        }\n        else\n        {\n            _2146 = _2138;\n        }\n        if (_2146)\n        {\n            continue;\n        }\n        float _2161 = clamp(dot(geo_normal, normalize(_2120)) * _2078.z, 0.0f, 1.0f);\n        if (_2161 <= 0.0f)\n        {\n            continue;\n        }\n        float _2181 = (clamp((0.5f - abs(_2125)) * 10.0f, 0.0f, 1.0f) * _2161) * _2078.x;\n        float2 _2189 = float2(_2111 + 0.5f, 0.5f - _2118);\n        float2 _2199 = float2(dot(_2106, _1995), dot(_2113, _1995));\n        float2 _2209 = float2(dot(_2106, _1998), dot(_2113, _1998));\n        int param_8 = _2073 + 5;\n        float4 _2214 = fa_light_texel(param_8);\n        int param_9 = _2073 + 3;\n        float4 _2219 = fa_light_texel(param_9);\n        int param_10 = _2073 + 4;\n        float4 _2224 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2214.xyz;\n        bool _2234 = _2219.z > _2219.x;\n        if (_2234)\n        {\n            float4 param_11 = _2219;\n            float2 param_12 = _2189;\n            float2 param_13 = _2023;\n            float2 param_14 = _2199;\n            float2 param_15 = _2209;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2033 > 0.5f) && (_2033 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2260 = fa_dc_to_linear(param_16);\n                float4 _12151 = tx;\n                _12151.x = _2260.x;\n                _12151.y = _2260.y;\n                _12151.z = _2260.z;\n                tx = _12151;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2181 * tex_a) * _2214.w, 0.0f, 1.0f).xxx);\n        if (_2224.z > _2224.x)\n        {\n            float4 param_17 = _2224;\n            float2 param_18 = _2189;\n            float2 param_19 = _2023;\n            float2 param_20 = _2199;\n            float2 param_21 = _2209;\n            float4 _2304 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2033 > 1.5f)\n            {\n                float3 param_22 = _2304.xyz;\n                float3 _2314 = fa_dc_to_srgb(param_22);\n                _2308 = _2314;\n            }\n            else\n            {\n                _2308 = _2304.xyz;\n            }\n            float3 _2323 = (_2308 * 2.0f) - 1.0f.xxx;\n            float2 _2328 = _2323.xy * _2078.y;\n            float3 _2350 = (normalize(_2106) * _2328.x) + (normalize(_2113) * _2328.y);\n            float3 _2353 = normalize(normal);\n            normal = normalize(lerp(_2353, normalize((_2353 * max(_2323.z, 0.0500000007450580596923828125f)) + (_2350 - (_2353 * dot(_2353, _2350)))), clamp(_2181 * (_2234 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _9369 = ix < org.x;\n    bool _9378;\n    if (!_9369)\n    {\n        _9378 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9378 = _9369;\n    }\n    bool _9386;\n    if (!_9378)\n    {\n        _9386 = iz < org.y;\n    }\n    else\n    {\n        _9386 = _9378;\n    }\n    bool _9395;\n    if (!_9386)\n    {\n        _9395 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9395 = _9386;\n    }\n    if (_9395)\n    {\n        return 0.0f;\n    }\n    int _9405 = ((ix & 31) * 32) + (iz & 31);\n    int _9410 = base + (_9405 >> 2);\n    float4 _9421 = fa_light_tex.Load(int3(int2(_9410 & 1023, _9410 >> 10), 0));\n    int _9424 = _9405 & 3;\n    float _9428;\n    if (_9424 == 0)\n    {\n        _9428 = _9421.x;\n    }\n    else\n    {\n        float _9436;\n        if (_9424 == 1)\n        {\n            _9436 = _9421.y;\n        }\n        else\n        {\n            float _9444;\n            if (_9424 == 2)\n            {\n                _9444 = _9421.z;\n            }\n            else\n            {\n                _9444 = _9421.w;\n            }\n            _9436 = _9444;\n        }\n        _9428 = _9436;\n    }\n    return float(y < (_9428 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_748_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _9474 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _9479 = _9474.xz - 0.5f.xx;\n    float2 _9482 = floor(_9479);\n    float2 _9486 = _9479 - _9482;\n    int _9490 = int(_9482.x);\n    int _9494 = int(_9482.y);\n    int _9498 = int(_748_fa_weather3.x);\n    int2 _9506 = int2(int(_748_fa_weather3.y), int(_748_fa_weather3.z));\n    int param = _9490;\n    int param_1 = _9494;\n    float _9514 = _9474.y;\n    float param_2 = _9514;\n    int param_3 = _9498;\n    int2 param_4 = _9506;\n    int _9522 = _9490 + 1;\n    int param_5 = _9522;\n    int param_6 = _9494;\n    float param_7 = _9514;\n    int param_8 = _9498;\n    int2 param_9 = _9506;\n    int _9536 = _9494 + 1;\n    int param_10 = _9490;\n    int param_11 = _9536;\n    float param_12 = _9514;\n    int param_13 = _9498;\n    int2 param_14 = _9506;\n    int param_15 = _9522;\n    int param_16 = _9536;\n    float param_17 = _9514;\n    int param_18 = _9498;\n    int2 param_19 = _9506;\n    float _9566 = _9486.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9566), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9566), _9486.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _748_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _9156 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _9166 = _9156 + dot(_9156, _9156.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_9166.x + _9166.y) * _9166.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _9180 = floor(p);\n    float2 _9183 = frac(p);\n    float2 _9191 = (_9183 * _9183) * (3.0f.xx - (_9183 * 2.0f));\n    float2 _9196 = mod(_9180, period.xx);\n    float2 _9203 = mod(_9180 + 1.0f.xx, period.xx);\n    float2 param = _9196;\n    float2 param_1 = float2(_9203.x, _9196.y);\n    float _9215 = _9191.x;\n    float2 param_2 = float2(_9196.x, _9203.y);\n    float2 param_3 = _9203;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _9215), lerp(fa_hash21(param_2), fa_hash21(param_3), _9215), _9191.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _9258 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_9258 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _9266 = xz * 3.0f;\n    float2 _9272 = mod(floor(_9266), 3840.0f.xx);\n    float2 param = _9272 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _9290 = frac(_9266) - 0.5f.xx;\n    float2 param_1 = _9272 + 3.0f.xx;\n    float2 param_2 = _9272 + 29.0f.xx;\n    float2 _9308 = _9290 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _9272 + 17.0f.xx;\n    float _9320 = frac((_748_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _9323 = length(_9308);\n    float _9328 = _9323 - (_9320 * 0.3499999940395355224609375f);\n    return (_9308 / max(_9323, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_9328 * 70.0f) * (((1.0f - _9320) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_9328)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_9290.x), abs(_9290.y))))) * _9258);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _9582 = clamp(_748_fa_weather.x, 0.0f, 1.0f);\n    float wet = _9582;\n    float _9586 = clamp(_748_fa_weather.y, 0.0f, 1.0f);\n    float snow = _9586;\n    float _9590 = clamp(_748_fa_weather.w, 0.0f, 1.0f);\n    float pud = _9590;\n    if (((_9582 <= 0.0f) && (_9586 <= 0.0f)) && (_9590 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9608 = 1.0f - fa_shelter(param);\n    float _9610 = wet;\n    float _9611 = _9610 * _9608;\n    wet = _9611;\n    float _9613 = snow;\n    float _9614 = _9613 * _9608;\n    snow = _9614;\n    float _9616 = pud;\n    float _9617 = _9616 * _9608;\n    pud = _9617;\n    if (((_9611 <= 0.0f) && (_9614 <= 0.0f)) && (_9617 <= 0.0f))\n    {\n        return;\n    }\n    float3 _9632 = s.normal;\n    float _9636 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_9632).y);\n    float _9639 = s.metallic;\n    float _9641 = 1.0f - clamp(_9639, 0.0f, 1.0f);\n    float _9645 = 1.0f - _9636;\n    float _9646 = wet * _9645;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9646) * _9641));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9646);\n    float _9669 = (0.300000011920928955078125f * _9646) * _9641;\n    if (_9669 > s.clearcoat)\n    {\n        s.clearcoat = _9669;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9682;\n    if (pud > 0.0f)\n    {\n        _9682 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9682 = 0.0f;\n    }\n    if (_9682 > 0.0f)\n    {\n        float2 _9700 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _9700 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_9700 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _9733 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _9682) * _9645;\n        if (_9733 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _9733.xxx);\n            float _9748 = clamp(_748_fa_weather2.x, 0.0f, 1.0f);\n            if (_9748 > 0.0f)\n            {\n                float2 param_5 = _9700;\n                float param_6 = _9748;\n                float param_7 = fa_footprint;\n                float2 _9760 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_9760.x, 0.0f, _9760.y) * _9733);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _9733));\n            s.metallic *= (1.0f - _9733);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _9733);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _9733);\n            s.clearcoat = max(s.clearcoat, _9733);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_748_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_9636 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9645;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _9636);\n    s.clearcoat *= _9645;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5400 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _5408 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _5411 = int(_5400);\n    int _5414 = int(_5408);\n    float _5424 = _5408 - float(_5414);\n    int _5478 = (_5411 * 9) + _5414;\n    int _5498 = ((_5411 + 1) * 9) + _5414;\n    return lerp(lerp(_5474[_5478], _5474[_5478 + 1], _5424), lerp(_5474[_5498], _5474[_5498 + 1], _5424), _5400 - float(_5411));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _11959 = false;\n    float _11960 = 1.0f;\n    float _11961 = 1.0f;\n    float _11962 = 1.0f;\n    float _11963 = 0.0f;\n    float _11964 = 0.0f;\n    float _11965 = 0.0f;\n    float _11966 = 0.0f;\n    float _11968 = 1.0f;\n    bool _11969 = false;\n    float3 _11970 = 0.0f.xxx;\n    float _11971 = 1.0f;\n    float _11972 = 1.0f;\n    float _11973 = 1.0f;\n    float _11974 = 0.0f;\n    float _11975 = 0.0f;\n    float3 _11976 = float3(1.0f, 0.0f, 0.0f);\n    float3 _11977 = float3(0.0f, 0.0f, 1.0f);\n    float _11978 = 1.0f;\n    float _11979 = 1.0f;\n    bool _11980 = false;\n    float _11981 = 0.0f;\n    float3 _11982 = float3(1.0f, 0.0f, 0.0f);\n    float _11983 = 0.0f;\n    float _11984 = 0.0f;\n    float3 _11985 = 1.0f.xxx;\n    float _11986 = 0.0f;\n    float _5558 = clamp(s.specular, 0.0f, 1.0f);\n    float _5562 = clamp(s.ior, 1.0f, 3.0f);\n    bool _5567 = (_5558 != 1.0f) || (_5562 != 1.5f);\n    bool _5576;\n    if (!_5567)\n    {\n        _5576 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _5576 = _5567;\n    }\n    if (_5576)\n    {\n        float _5584 = (_5562 - 1.0f) / (_5562 + 1.0f);\n        f0 = lerp(min((_5584 * _5584).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _5558, s.albedo, metallic.xxx);\n        _11960 = lerp(_5558, 1.0f, metallic);\n        _11959 = true;\n    }\n    float _5611 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_5611 > 0.0f)\n    {\n        float _5619 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _11963 = _5611;\n        _11964 = _5619;\n        float _5626 = _5619 * _5619;\n        _11965 = _5626;\n        _11966 = _5626 * _5626;\n        float _5638 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _11968 = _5638;\n        _11961 = 1.0f - (_5611 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5638, 0.0f, 1.0f), 5.0f))));\n        _11959 = true;\n    }\n    float3 _5657 = max(s.sheen_color, 0.0f.xxx);\n    float _5666 = max(_5657.x, max(_5657.y, _5657.z));\n    if (_5666 > 0.0f)\n    {\n        float _5674 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _11969 = true;\n        _11970 = _5657;\n        _11971 = _5674;\n        _11972 = _5674 * _5674;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _5674;\n        float _5691 = fa_sheen_albedo(param, param_1);\n        _11974 = _5691;\n        _11973 = 1.0f - min(_5666 * _5691, 1.0f);\n        _11959 = true;\n    }\n    _11962 = _11961 * _11973;\n    float _5710 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5710 != 0.0f)\n    {\n        float3 _5725 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5725;\n        if (dot(_5725, _5725) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5737 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5737.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5737.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5737.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5741 = t;\n        float3 _5742 = normalize(_5741);\n        t = _5742;\n        float3 _5767 = normalize((_5742 * cos(s.anisotropy_rotation)) + ((cross(n, _5742) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _11976 = _5767;\n        _11977 = cross(n, _5767);\n        float _5777 = roughness * roughness;\n        float _5783 = lerp(_5777, 1.0f, _5710 * _5710);\n        bool _5785 = _5710 > 0.0f;\n        _11978 = _5785 ? _5783 : _5777;\n        _11979 = _5785 ? _5777 : _5783;\n        _11975 = _5710;\n        _11959 = true;\n    }\n    float _5802 = clamp(s.hair, 0.0f, 1.0f);\n    if (_5802 > 0.0f)\n    {\n        float3 _5817 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5817;\n        if (dot(_5817, _5817) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5828 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_5828.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5828.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5828.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5832 = t_1;\n        float3 _5833 = normalize(_5832);\n        t_1 = _5833;\n        float3 _5842 = cross(n, _5833) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _11982 = normalize((t_1 * s.hair_flow.x) + (_5842 * s.hair_flow.y));\n        }\n        else\n        {\n            _11982 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5842 * sin(s.anisotropy_rotation)));\n        }\n        _11980 = true;\n        _11981 = _5802;\n        _11983 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _11984 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _11985 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _11986 = clamp(s.hair_wrap, 0.0f, 1.0f) * _5802;\n        _11959 = true;\n    }\n    FaLayers _12015 = { _11959, _11960, _11961, _11962, _11963, _11964, _11965, _11966, i.world_normal, _11968, _11969, _11970, _11971, _11972, _11973, _11974, _11975, _11976, _11977, _11978, _11979, _11980, _11981, _11982, _11983, _11984, _11985, _11986 };\n    return _12015;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4614_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4614_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_748_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4555 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4555;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_748_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _5211 = (1.0f - _748_fa_rpa_tile.w) - _748_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _5216 = _748_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_5211 > 0.0005000000237487256526947021484375f)\n    {\n        if (_5216)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _748_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5211;\n            }\n        }\n        else\n        {\n            amb = _748_fa_ambient.xyz * _5211;\n        }\n    }\n    bool _5267 = _748_fa_rpa_tile.w > 0.0f;\n    if (_5267)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _748_fa_rpa_tile.xy;\n            float param_4 = _748_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _748_fa_rpa_tile.w);\n        }\n    }\n    bool _5298 = _748_fa_rpb_tile.w > 0.0f;\n    if (_5298)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _748_fa_rpb_tile.xy;\n            float param_7 = _748_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _748_fa_rpb_tile.w);\n        }\n    }\n    if ((_5216 || _5267) || _5298)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _4575 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _4578 = _4575.x;\n    float _4580 = _4575.z;\n    float2 e = float2(_4578, _4580);\n    if (_4575.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_4580)) * ((_4578 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_4578)) * ((_4580 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _9849 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _9854 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _9859 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _9864 = fa_light_texel(param_3);\n    bool _9867 = _9864.z < 0.5f;\n    bool _9875;\n    if (!_9867)\n    {\n        _9875 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _9875 = _9867;\n    }\n    if (_9875)\n    {\n        return 0.0f.xxx;\n    }\n    float _9882 = max(_9849.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9885 = _9854.xyz;\n    float3 _9889 = _9849.xyz;\n    float3 _9893 = (fa_world_pos - _9889) / _9882.xxx;\n    float3 _9902 = min(_9893 + 0.5f.xxx, (_9885 - 0.5f.xxx) - _9893);\n    float _9911 = min(_9902.x, min(_9902.y, _9902.z));\n    if (!(_9911 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9926 = _9885 - 1.0f.xxx;\n    float3 _9927 = clamp(_9893, 0.0f.xxx, _9926);\n    float3 _9935 = min(floor(_9927), max(_9885 - 2.0f.xxx, 0.0f.xxx));\n    float3 _9939 = _9927 - _9935;\n    float3 _9950 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _9882));\n    int _9955 = int(_9859.y + 0.5f);\n    float _9960 = 0.3257350027561187744140625f * n.y;\n    float _9964 = 0.3257350027561187744140625f * n.z;\n    float _9968 = 0.3257350027561187744140625f * n.x;\n    float _9975 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9982 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9991 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9998 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _10011 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _10018 = 8 + int(_9864.w);\n    float _10045;\n    float _10058;\n    float _10072;\n    for (int k = 0; k < _10018; k++)\n    {\n        float _10031 = float(k & 1);\n        float _10035 = float((k >> 1) & 1);\n        float _10039 = float((k >> 2) & 1);\n        if (_10031 > 0.5f)\n        {\n            _10045 = _9939.x;\n        }\n        else\n        {\n            _10045 = 1.0f - _9939.x;\n        }\n        if (_10035 > 0.5f)\n        {\n            _10058 = _9939.y;\n        }\n        else\n        {\n            _10058 = 1.0f - _9939.y;\n        }\n        if (_10039 > 0.5f)\n        {\n            _10072 = _9939.z;\n        }\n        else\n        {\n            _10072 = 1.0f - _9939.z;\n        }\n        float _10082 = (_10045 * _10058) * _10072;\n        if (!(_10082 > 0.0f))\n        {\n            continue;\n        }\n        float3 _10095 = min(_9935 + float3(_10031, _10035, _10039), _9926);\n        int _10115 = int(((_9859.x + _10095.x) + (_9854.x * (_10095.y + (_9854.y * _10095.z)))) + 0.5f);\n        float2 _10130 = float2(float(_10115 % _9955) * 10.0f, 1024.0f + (float(_10115 / _9955) * 11.0f));\n        float2 param_4 = _10130 + float2(9.5f, 10.5f);\n        float4 _10138 = fa_gi_fetch(param_4);\n        bool _10141 = _10138.y < 0.5f;\n        bool _10150;\n        if (!_10141)\n        {\n            _10150 = _10138.x > _9864.y;\n        }\n        else\n        {\n            _10150 = _10141;\n        }\n        if (_10150)\n        {\n            continue;\n        }\n        float3 _10162 = _9950 - (_9889 + (_10095 * _9882));\n        float _10165 = length(_10162);\n        float3 _10171 = _10162 / max(_10165, 9.9999997473787516355514526367188e-05f).xxx;\n        float _10181 = max(9.9999997473787516355514526367188e-05f, (dot(-_10171, n) + 1.0f) * 0.5f);\n        float w = _10082 * (_10181 * _10181);\n        float3 param_5 = _10171;\n        float2 param_6 = (_10130 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _10200 = fa_gi_fetch(param_6);\n        float _10207 = _10165 / max(_9859.z, 9.9999997473787516355514526367188e-05f);\n        float _10210 = _10200.x;\n        if (_10207 > _10210)\n        {\n            float _10223 = max(_10200.y - (_10210 * _10210), 0.0f);\n            float _10228 = _10207 - _10210;\n            float _10237 = _10223 / max(_10223 + (_10228 * _10228), 9.9999999600419720025001879548654e-13f);\n            w *= ((_10237 * _10237) * _10237);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _10130 + float2(0.5f, 10.5f);\n        float2 param_8 = _10130 + float2(1.5f, 10.5f);\n        float2 param_9 = _10130 + float2(2.5f, 10.5f);\n        float2 param_10 = _10130 + float2(3.5f, 10.5f);\n        float2 param_11 = _10130 + float2(4.5f, 10.5f);\n        float2 param_12 = _10130 + float2(5.5f, 10.5f);\n        float2 param_13 = _10130 + float2(6.5f, 10.5f);\n        float2 param_14 = _10130 + float2(7.5f, 10.5f);\n        float2 param_15 = _10130 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _9960)) + (fa_gi_fetch(param_9).xyz * _9964)) + (fa_gi_fetch(param_10).xyz * _9968)) + (fa_gi_fetch(param_11).xyz * _9975)) + (fa_gi_fetch(param_12).xyz * _9982)) + (fa_gi_fetch(param_13).xyz * _9991)) + (fa_gi_fetch(param_14).xyz * _9998)) + (fa_gi_fetch(param_15).xyz * _10011)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_9911 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _10361;\n    if (_748_fa_gi.z > 0.5f)\n    {\n        _10361 = _9864.x;\n    }\n    else\n    {\n        _10361 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_9859.w * _10361);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _10382 = _748_fa_stereo_px.x > 0.0f;\n    bool _10390;\n    if (_10382)\n    {\n        _10390 = gl_FragCoord.x >= _748_fa_stereo_px.x;\n    }\n    else\n    {\n        _10390 = _10382;\n    }\n    float4 _10391;\n    if (_10390)\n    {\n        _10391 = _748_fa_camera_pos_r;\n    }\n    else\n    {\n        _10391 = _748_fa_camera_pos;\n    }\n    float3 _10403 = normalize(_10391.xyz - fa_world_pos);\n    int _10408 = int(_748_fa_gi.x + 0.5f);\n    int _10413 = int(_748_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _10413) && (k < 8); k++)\n    {\n        int param = _10408 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _10403;\n        float3 _10438 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10443 = param_3 * left;\n        acc += (_10438 * _10443);\n        left -= _10443;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_748_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _10472 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _10472;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_748_fa_gi_px.x > 0.5f)\n    {\n        float4 _10514 = float4(fa_world_pos, 1.0f);\n        float2 _10533 = float2(dot(_748_fa_ct_vpx, _10514), dot(_748_fa_ct_vpy, _10514)) / max(dot(_748_fa_ct_vpw, _10514), 9.9999997473787516355514526367188e-05f).xx;\n        float _10542;\n        if (_748_fa_ct_a.y > 0.5f)\n        {\n            _10542 = (_10533.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _10542 = 0.5f - (_10533.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_10533.x * 0.5f) + 0.5f, _10542) * _748_fa_ct_a.zw), int2(0, 0), int2(_748_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_748_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _748_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_748_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_748_fa_cl_info.x) + int(_748_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_748_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7411;\n    if (fa_lm.z > 0.5f)\n    {\n        _7411 = 0.0f;\n    }\n    else\n    {\n        _7411 = 1.0f - clamp(_748_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _7422 = _7411 < 1.0f;\n    bool _7428;\n    if (_7422)\n    {\n        int param = li;\n        _7428 = fa_light_baked(param);\n    }\n    else\n    {\n        _7428 = _7422;\n    }\n    return _7428 ? _7411 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _7649 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _7655;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _7655 = normalize(_7649);\n    }\n    else\n    {\n        _7655 = normalize(_7649 - world_pos);\n    }\n    float3 _7670;\n    if (dot(gn, _7655) < 0.0f)\n    {\n        _7670 = -gn;\n    }\n    else\n    {\n        _7670 = gn;\n    }\n    return _7670;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _816_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _816_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _934 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _947 = (c - (ru * hx)) - p;\n        float3 _953 = ru * (2.0f * hx);\n        float _959 = max(dot(_953, _953), 9.9999999392252902907785028219223e-09f);\n        float _963 = dot(_947, _953);\n        float t = clamp((-_963) / _959, 0.0f, 1.0f);\n        if (_934)\n        {\n            float _978 = dot(r, _953);\n            float _984 = _959 - (_978 * _978);\n            if (abs(_984) > (9.9999997473787516355514526367188e-06f * _959))\n            {\n                t = clamp(((dot(r, _947) * _978) - _963) / _984, 0.0f, 1.0f);\n            }\n        }\n        return (p + _947) + (_953 * t);\n    }\n    float3 q = p;\n    float _1016 = dot(r, axis);\n    bool _1024;\n    if (_934)\n    {\n        _1024 = abs(_1016) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1024 = _934;\n    }\n    if (_1024)\n    {\n        float _1034 = dot(c - p, axis) / _1016;\n        if (_1034 > 0.0f)\n        {\n            q = p + (r * _1034);\n        }\n    }\n    float3 _1047 = q - c;\n    float2 xy = float2(dot(_1047, ru), dot(_1047, uu));\n    if (shape > 0.5f)\n    {\n        float _1062 = length(xy);\n        if (_1062 > hx)\n        {\n            xy *= (hx / _1062);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _698 = abs(d);\n    float _700 = _698.x;\n    float _702 = _698.y;\n    bool _703 = _700 >= _702;\n    bool _711;\n    if (_703)\n    {\n        _711 = _700 >= _698.z;\n    }\n    else\n    {\n        _711 = _703;\n    }\n    int _712;\n    if (_711)\n    {\n        _712 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _725;\n        if (_702 >= _698.z)\n        {\n            _725 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _725 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _712 = _725;\n    }\n    return _712;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _854 = dot(d, right);\n    float _858 = dot(d, up);\n    float _869;\n    if (((_854 * _854) + (_858 * _858)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _869 = atan2(_858, _854) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _869 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_869 - floor(_869)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1100 = fa_light_base(param);\n    bool _1104 = _748_fa_ambient.w > 4.5f;\n    int param_1 = _1100;\n    float4 _1108 = fa_light_texel(param_1);\n    int param_2 = _1100 + 1;\n    float4 _1113 = fa_light_texel(param_2);\n    float _1116 = _1113.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1126 = _1104 && (_1116 > 2.5f);\n    fa_light_is_area = _1126;\n    bool _1128 = _1116 < 0.5f;\n    float3 l;\n    if (_1128)\n    {\n        l = normalize(_1108.xyz);\n        if (_1104)\n        {\n            int param_3 = _1100 + 6;\n            float4 _1142 = fa_light_texel(param_3);\n            if (_1142.z > 0.5f)\n            {\n                int param_4 = _1100 + 4;\n                float4 _1152 = fa_light_texel(param_4);\n                int param_5 = _1100 + 5;\n                float4 _1157 = fa_light_texel(param_5);\n                float2 param_6 = _1142.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1152.xyz) * _1152.w, (-dot(world_pos, _1157.xyz)) * _1157.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1187 = _1108.xyz;\n        float3 _1189 = _1187 - world_pos;\n        float3 to_light = _1189;\n        float _1192 = length(_1189);\n        float reach = _1192;\n        bool front = true;\n        if (_1126)\n        {\n            int param_8 = _1100 + 7;\n            reach = max(_1192 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1100 + 4;\n            float4 _1216 = fa_light_texel(param_9);\n            int param_10 = _1100 + 5;\n            float4 _1221 = fa_light_texel(param_10);\n            int param_11 = _1100 + 6;\n            float4 _1226 = fa_light_texel(param_11);\n            float _1227 = _1226.w;\n            int param_12 = _1100 + 2;\n            float3 _1234 = normalize(fa_light_texel(param_12).xyz);\n            bool _1236 = _1227 > 1.5f;\n            bool _1244;\n            if (!_1236)\n            {\n                _1244 = dot(_1234, to_light) < 0.0f;\n            }\n            else\n            {\n                _1244 = _1236;\n            }\n            front = _1244;\n            float3 r = 0.0f.xxx;\n            bool _1251 = _748_fa_stereo_px.x > 0.0f;\n            bool _1262;\n            if (_1251)\n            {\n                _1262 = gl_FragCoord.x >= _748_fa_stereo_px.x;\n            }\n            else\n            {\n                _1262 = _1251;\n            }\n            float4 _1263;\n            if (_1262)\n            {\n                _1263 = _748_fa_camera_pos_r;\n            }\n            else\n            {\n                _1263 = _748_fa_camera_pos;\n            }\n            float3 _1276 = _1263.xyz - world_pos;\n            bool _1280 = dot(n, n) > 0.5f;\n            bool _1288;\n            if (_1280)\n            {\n                _1288 = dot(_1276, _1276) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1288 = _1280;\n            }\n            if (_1288)\n            {\n                r = reflect(-normalize(_1276), normalize(n));\n            }\n            float3 param_13 = _1187;\n            float3 param_14 = _1234;\n            float3 param_15 = _1216.xyz;\n            float3 param_16 = _1221.xyz;\n            float param_17 = _1216.w;\n            float param_18 = _1221.w;\n            float param_19 = _1227;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1324 = length(to_light);\n        dist = _1324;\n        l = to_light / max(_1324, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1338 = reach / max(_1108.w, 0.001000000047497451305389404296875f);\n        float _1344 = clamp(1.0f - (_1338 * _1338), 0.0f, 1.0f);\n        float _1346;\n        if (front)\n        {\n            _1346 = _1344 * _1344;\n        }\n        else\n        {\n            _1346 = 0.0f;\n        }\n        atten = _1346;\n        bool _1357 = _1116 < 2.5f;\n        if ((_1116 > 1.5f) && _1357)\n        {\n            int param_22 = _1100 + 2;\n            float4 _1365 = fa_light_texel(param_22);\n            float _1375 = _1365.w;\n            int param_23 = _1100 + 3;\n            float4 _1380 = fa_light_texel(param_23);\n            float _1381 = _1380.x;\n            float cos_inner = _1381;\n            if (_1381 > 1.5f)\n            {\n                cos_inner = lerp(_1375, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1375, cos_inner, dot(-l, normalize(_1365.xyz)));\n        }\n        if (_1104 && (_1116 < 1.5f))\n        {\n            int param_24 = _1100 + 6;\n            float4 _1405 = fa_light_texel(param_24);\n            if (_1405.z > 0.5f)\n            {\n                float3 _1413 = -to_light;\n                int param_25 = _1100 + 4;\n                int param_26 = _1100 + 5;\n                float3 _1427 = fa_light_texel(param_25).xyz;\n                float3 _1431 = fa_light_texel(param_26).xyz;\n                float3 _1440 = float3(dot(_1413, _1427), dot(_1413, _1431), dot(_1413, cross(_1427, _1431)));\n                float3 param_27 = _1440;\n                int _1444 = fa_cube_face(param_27);\n                int param_28 = _1444;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1471 = float2(dot(_1440, cross(param_29, param_30)), dot(_1440, param_30)) / max(dot(_1440, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1475 = _1444 / 3;\n                float2 param_31 = _1405.xy + (float2(float(_1444 - (_1475 * 3)), float(_1475)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1471.x), 0.5f - (0.5f * _1471.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1100 + 7;\n            float4 _1505 = fa_light_texel(param_33);\n            if (_1505.z > 0.5f)\n            {\n                int param_34 = _1100 + 2;\n                int param_35 = _1100 + 4;\n                int param_36 = _1100 + 5;\n                float2 param_37 = _1505.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1104 && _1357)\n            {\n                int param_42 = _1100 + 6;\n                float4 _1552 = fa_light_texel(param_42);\n                int param_43 = _1100 + 7;\n                float4 _1557 = fa_light_texel(param_43);\n                bool _1560 = _1552.z > 0.5f;\n                bool _1567;\n                if (!_1560)\n                {\n                    _1567 = _1557.z > 0.5f;\n                }\n                else\n                {\n                    _1567 = _1560;\n                }\n                if (_1567)\n                {\n                    int param_44 = _1100 + 2;\n                    float4 _1574 = fa_light_texel(param_44);\n                    float3 _1578 = normalize(_1574.xyz);\n                    int param_45 = _1100 + 4;\n                    float4 _1583 = fa_light_texel(param_45);\n                    int param_46 = _1100 + 5;\n                    float4 _1588 = fa_light_texel(param_46);\n                    if (_1560)\n                    {\n                        float3 _1596 = -to_light;\n                        float _1603 = _1574.w;\n                        float _1619 = 0.5f / max(dot(_1596, _1578) * (sqrt(max(1.0f - (_1603 * _1603), 0.0f)) / max(_1603, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1552.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1596, _1583.xyz) * _1619), 0.5f - (dot(_1596, _1588.xyz) * _1619));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1557.z > 0.5f)\n                    {\n                        float2 param_49 = _1557.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1578;\n                        float3 param_52 = _1583.xyz;\n                        float3 param_53 = _1588.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11947 = _1113.xyz * atten;\n    if (_1104)\n    {\n        _11947 *= fa_light_tint;\n    }\n    int _1688;\n    if (_1128)\n    {\n        _1688 = 0;\n    }\n    else\n    {\n        _1688 = ((_1116 > 1.5f) && (_1116 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _11958 = { l, _11947, atten, 1.0f, dist, _1688 };\n    return _11958;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2432;\n    if (i == 0)\n    {\n        _2432 = _2442_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2448;\n        if (i == 1)\n        {\n            _2448 = _2442_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2456;\n            if (i == 2)\n            {\n                _2456 = _2442_fa_shadow_split.z;\n            }\n            else\n            {\n                _2456 = _2442_fa_shadow_split.w;\n            }\n            _2448 = _2456;\n        }\n        _2432 = _2448;\n    }\n    return _2432;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2489 = fa_shadow_depth(param, param_1);\n    float _2493;\n    if (conv.x < 0.5f)\n    {\n        _2493 = _2489;\n    }\n    else\n    {\n        _2493 = (conv.y * conv.z) / (conv.z - (_2489 * (conv.z - conv.y)));\n    }\n    return _2493;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2393;\n    if (gl_FragCoord.x >= _748_fa_stereo_px.x)\n    {\n        _2393 = _748_fa_stereo_px.x;\n    }\n    else\n    {\n        _2393 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2393, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2539 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2545 = float2(cos(_2539), sin(_2539));\n    float2 dir = _2545;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2554;\n        if (k < 0.0f)\n        {\n            _2554 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2554 = k;\n        }\n        float _2573 = clamp((_2554 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2592 = sqrt((float(i) + 0.5f) * 0.0625f) * _2573;\n            float2 param_3 = uv + (dir * (_2442_fa_shadow_bias.zw * _2592));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2606 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2606 < (zr - (_2592 * plane)))\n            {\n                sum += _2606;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2634 = sum / cnt;\n        float _2644;\n        if (k < 0.0f)\n        {\n            _2644 = (-k) / max(_2634, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2644 = k;\n        }\n        radius = clamp(((max(zr - _2634, 0.0f) * unit) * _2644) / texel_m, 1.5f, 16.0f);\n        dir = _2545;\n    }\n    float lit = 0.0f;\n    int _2670 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2670; i_1++)\n    {\n        float _2689 = sqrt((float(i_1) + 0.5f) / float(_2670)) * radius;\n        float2 param_7 = uv + (dir * (_2442_fa_shadow_bias.zw * _2689));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2689 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2670);\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2735 = max(_2442_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2740 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2746 = sqrt(1.0f - (_2740 * _2740));\n    float _2754 = min(_2746 / max(_2740, 0.20000000298023223876953125f), 4.0f);\n    float _2759;\n    if (_2442_fa_shadow_bias.y > 0.0f)\n    {\n        _2759 = _2442_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2759 = 1.5f * _2442_fa_shadow_info[ci].x;\n    }\n    float4 _2784 = mul(float4(world + (n * (_2759 * _2746)), 1.0f), _2442_fa_shadow_mat[ci]);\n    float _2791 = _2784.x;\n    bool _2794 = _2791 < _2442_fa_shadow_rect[ci].x;\n    bool _2803;\n    if (!_2794)\n    {\n        _2803 = _2791 > _2442_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2803 = _2794;\n    }\n    bool _2812;\n    if (!_2803)\n    {\n        _2812 = _2784.y < _2442_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2812 = _2803;\n    }\n    bool _2821;\n    if (!_2812)\n    {\n        _2821 = _2784.y > _2442_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2821 = _2812;\n    }\n    bool _2828;\n    if (!_2821)\n    {\n        _2828 = _2784.z > 1.0f;\n    }\n    else\n    {\n        _2828 = _2821;\n    }\n    if (_2828)\n    {\n        return -1.0f;\n    }\n    float _2836;\n    if (_2442_fa_shadow_bias.x > 0.0f)\n    {\n        _2836 = _2442_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2836 = 1.5f * _2442_fa_shadow_info[ci].x;\n    }\n    float2 param = _2784.xy;\n    float4 param_1 = _2442_fa_shadow_rect[ci];\n    float param_2 = _2784.z - ((_2836 * (1.0f + (0.5f * _2754))) / _2735);\n    float param_3 = _2442_fa_shadow_info[ci].x;\n    float param_4 = _2735;\n    float param_5 = _2735 * 0.25f;\n    float param_6 = ((_2442_fa_shadow_info[ci].x * min(_2754, 3.0f)) * 0.5f) / _2735;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2442_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2442_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_748_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3214 = int(_2442_fa_shadow_cfg.x + 0.5f);\n    if (_3214 < 1)\n    {\n        return 1.0f;\n    }\n    float _3229 = dot(world - _2442_fa_shadow_eye.xyz, _2442_fa_shadow_fwd.xyz);\n    int param = _3214 - 1;\n    if (_3229 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _3241 = _3214 > 1;\n    bool _3248;\n    if (_3241)\n    {\n        _3248 = _3229 > _2442_fa_shadow_split.x;\n    }\n    else\n    {\n        _3248 = _3241;\n    }\n    if (_3248)\n    {\n        ci = 1;\n    }\n    bool _3252 = _3214 > 2;\n    bool _3259;\n    if (_3252)\n    {\n        _3259 = _3229 > _2442_fa_shadow_split.y;\n    }\n    else\n    {\n        _3259 = _3252;\n    }\n    if (_3259)\n    {\n        ci = 2;\n    }\n    bool _3263 = _3214 > 3;\n    bool _3270;\n    if (_3263)\n    {\n        _3270 = _3229 > _2442_fa_shadow_split.z;\n    }\n    else\n    {\n        _3270 = _3263;\n    }\n    if (_3270)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3281 = min(_3214, 4);\n    float _3322;\n    for (int c = ci; c < _3281; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3301 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3301;\n            break;\n        }\n        if (_3301 < 0.0f)\n        {\n            continue;\n        }\n        s = _3301;\n        ci = c;\n        if (_2442_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3322 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3322 = _2442_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3341 = _2442_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3322, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_3229 - (fa_shadow_split_at(param_7) - _3341)) / _3341, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3373;\n        if ((ci + 1) < _3214)\n        {\n            _3373 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3373 = 1.0f;\n        }\n        s = lerp(s, _3373, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _3499 = _748_fa_ct_b.y > 0.5f;\n    bool _3505;\n    if (_3499)\n    {\n        _3505 = _748_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3505 = _3499;\n    }\n    if (_3505)\n    {\n        float _3519 = dot(_748_fa_ct_fwd.xyz, fa_world_pos) + _748_fa_ct_fwd.w;\n        float4 _3527 = float4(fa_world_pos, 1.0f);\n        float _3533 = dot(_748_fa_ct_vpw, _3527);\n        if (_3533 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3552 = float2(dot(_748_fa_ct_vpx, _3527), dot(_748_fa_ct_vpy, _3527)) / _3533.xx;\n            float _3557 = (_3552.x * 0.5f) + 0.5f;\n            float _3561;\n            if (_748_fa_ct_a.y > 0.5f)\n            {\n                _3561 = (_3552.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3561 = 0.5f - (_3552.y * 0.5f);\n            }\n            bool _3577 = _3557 >= 0.0f;\n            bool _3583;\n            if (_3577)\n            {\n                _3583 = _3557 < 1.0f;\n            }\n            else\n            {\n                _3583 = _3577;\n            }\n            bool _3589;\n            if (_3583)\n            {\n                _3589 = _3561 >= 0.0f;\n            }\n            else\n            {\n                _3589 = _3583;\n            }\n            bool _3595;\n            if (_3589)\n            {\n                _3595 = _3561 < 1.0f;\n            }\n            else\n            {\n                _3595 = _3589;\n            }\n            if (_3595)\n            {\n                int2 _3611 = clamp(int2(float2(_3557, _3561) * _748_fa_ct_a.zw), int2(0, 0), int2(_748_fa_ct_a.zw) - int2(1, 1));\n                float4 _3619 = fa_screen_tex.Load(int3(_3611, 0));\n                bool _3622 = _3619.w > 0.5f;\n                bool _3638;\n                if (_3622)\n                {\n                    _3638 = abs(_3519 - _3619.x) <= (((0.00200000009499490261077880859375f * _3519) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3638 = _3622;\n                }\n                if (_3638)\n                {\n                    rt_hit = true;\n                    rt_vis = _3619.y;\n                    if (_748_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _3658 = fa_screen_tex.Load(int3(_3611 + int2(int(_748_fa_ct_a.z), 0), 0));\n                        float _3659 = _3658.x;\n                        if (_3659 < 16777214.0f)\n                        {\n                            float param = _3659;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3672 = _748_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _3672)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        sun = fa_shadow_sun(param_1, param_2, param_3);\n    }\n    if (rt_hit)\n    {\n        float _3690;\n        if (_3672)\n        {\n            _3690 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3690 = rt_vis;\n        }\n        return _3690;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _3708 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _3715 = fa_screen_tex.Load(int3(_3708, 0));\n    bool _3718 = _3715.w > 0.5f;\n    bool _3728;\n    if (_3718)\n    {\n        _3728 = abs(d - _3715.x) <= tol;\n    }\n    else\n    {\n        _3728 = _3718;\n    }\n    if (_3728)\n    {\n        best = min(best, mod(floor(_3715.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _3708;\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2894 = _748_fa_pbr.z < 0.5f;\n    bool _2901;\n    if (!_2894)\n    {\n        _2901 = _2442_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2901 = _2894;\n    }\n    if (_2901)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2442_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2914 = fa_light_texel(param);\n    float _2915 = _2914.x;\n    if (_2915 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2924 = int(_2915 + 0.5f);\n    int param_1 = _2924;\n    float4 _2928 = fa_light_texel(param_1);\n    int param_2 = _2924 + 1;\n    float4 _2933 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2936 = _2928.y;\n    if (_2936 > 0.0f)\n    {\n        float _2953 = 1.0f - smoothstep(0.75f * _2936, _2936, length(world - _2442_fa_shadow_eye.xyz));\n        fade = _2953;\n        if (_2953 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2928.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2977 = (_2924 + 2) + (face * 6);\n    int param_4 = _2977;\n    int param_5 = _2977 + 1;\n    int param_6 = _2977 + 3;\n    float4 _2991 = fa_light_texel(param_6);\n    int param_7 = _2977 + 4;\n    float4 _2996 = fa_light_texel(param_7);\n    int param_8 = _2977 + 5;\n    float4 _3001 = fa_light_texel(param_8);\n    float _3013 = _3001.x * max(dot(_2991, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _3018 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3041 = clamp(dot(n, _2991.xyz), -1.0f, 1.0f);\n    float _3060 = min(sqrt(1.0f - (_3041 * _3041)) / max(abs(dot(n, world - lpos)) / max(dot(_2991, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _3063 = _2933.y;\n    float _3065;\n    if (_3063 > 0.0f)\n    {\n        _3065 = _3063;\n    }\n    else\n    {\n        _3065 = 1.5f * _3013;\n    }\n    float4 _3085 = float4(world + (n * (_3065 * sqrt(1.0f - (_3018 * _3018)))), 1.0f);\n    float _3089 = dot(_2991, _3085);\n    float _3092 = _3001.y;\n    if (_3089 < _3092)\n    {\n        return 1.0f;\n    }\n    float2 _3107 = float2(dot(fa_light_texel(param_4), _3085), dot(fa_light_texel(param_5), _3085)) / _3089.xx;\n    float _3109 = _3107.x;\n    bool _3112 = _3109 < _2996.x;\n    bool _3121;\n    if (!_3112)\n    {\n        _3121 = _3109 > _2996.z;\n    }\n    else\n    {\n        _3121 = _3112;\n    }\n    bool _3130;\n    if (!_3121)\n    {\n        _3130 = _3107.y < _2996.y;\n    }\n    else\n    {\n        _3130 = _3121;\n    }\n    bool _3139;\n    if (!_3130)\n    {\n        _3139 = _3107.y > _2996.w;\n    }\n    else\n    {\n        _3139 = _3130;\n    }\n    if (_3139)\n    {\n        return 1.0f;\n    }\n    float _3145 = _2933.x;\n    float _3147;\n    if (_3145 > 0.0f)\n    {\n        _3147 = _3145;\n    }\n    else\n    {\n        _3147 = 1.5f * _3013;\n    }\n    float2 param_9 = _3107;\n    float4 param_10 = _2996;\n    float param_11 = _3089 - (_3147 * (1.0f + (0.5f * _3060)));\n    float param_12 = _3013;\n    float param_13 = 1.0f;\n    float param_14 = _3001.z * 0.25f;\n    float param_15 = (_3013 * min(_3060, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _3092, _3001.z);\n    int param_17 = int(_2928.z + 0.5f);\n    float param_18 = _2928.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _4092 = _748_fa_ct_b.w > 0.5f;\n    bool _4098;\n    if (_4092)\n    {\n        _4098 = _748_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4098 = _4092;\n    }\n    bool _4104;\n    if (_4098)\n    {\n        _4104 = _2442_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _4104 = _4098;\n    }\n    if (_4104)\n    {\n        int param = (int(_2442_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _4116 = fa_light_texel(param);\n        float _4117 = _4116.z;\n        if (_4117 > 0.5f)\n        {\n            traced = true;\n            float _4130 = dot(_748_fa_ct_fwd.xyz, world) + _748_fa_ct_fwd.w;\n            float _4135 = fa_rt_slope;\n            float _4136 = ((0.00200000009499490261077880859375f * _4130) + 0.00999999977648258209228515625f) + _4135;\n            float4 _4142 = float4(world, 1.0f);\n            float _4147 = dot(_748_fa_ct_vpw, _4142);\n            if (_4147 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _4164 = float2(dot(_748_fa_ct_vpx, _4142), dot(_748_fa_ct_vpy, _4142)) / _4147.xx;\n                float _4169 = (_4164.x * 0.5f) + 0.5f;\n                float _4173;\n                if (_748_fa_ct_a.y > 0.5f)\n                {\n                    _4173 = (_4164.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _4173 = 0.5f - (_4164.y * 0.5f);\n                }\n                bool _4189 = _4169 >= 0.0f;\n                bool _4195;\n                if (_4189)\n                {\n                    _4195 = _4169 < 1.0f;\n                }\n                else\n                {\n                    _4195 = _4189;\n                }\n                bool _4201;\n                if (_4195)\n                {\n                    _4201 = _4173 >= 0.0f;\n                }\n                else\n                {\n                    _4201 = _4195;\n                }\n                bool _4207;\n                if (_4201)\n                {\n                    _4207 = _4173 < 1.0f;\n                }\n                else\n                {\n                    _4207 = _4201;\n                }\n                if (_4207)\n                {\n                    int2 _4214 = int2(_748_fa_ct_a.zw);\n                    int2 _4225 = clamp(int2(float2(_4169, _4173) * _748_fa_ct_a.zw), int2(0, 0), _4214 - int2(1, 1));\n                    bool _4228 = _4117 < 1.5f;\n                    float _4229;\n                    if (_4228)\n                    {\n                        _4229 = 1.0f;\n                    }\n                    else\n                    {\n                        _4229 = (_4117 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _4243 = fa_screen_tex.Load(int3(_4225, 0));\n                    bool _4246 = _4243.w > 0.5f;\n                    bool _4256;\n                    if (_4246)\n                    {\n                        _4256 = abs(_4130 - _4243.x) <= _4136;\n                    }\n                    else\n                    {\n                        _4256 = _4246;\n                    }\n                    if (_4256)\n                    {\n                        best = mod(floor(_4243.z / _4229), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _4225;\n                    }\n                    else\n                    {\n                        int2 param_1 = _4225 + int2(-1, -1);\n                        int2 param_2 = _4214;\n                        float param_3 = _4130;\n                        float param_4 = _4136;\n                        float param_5 = _4229;\n                        float param_6 = best;\n                        float _4281 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _4281;\n                        int2 param_7 = _4225 + int2(0, -1);\n                        int2 param_8 = _4214;\n                        float param_9 = _4130;\n                        float param_10 = _4136;\n                        float param_11 = _4229;\n                        float param_12 = _4281;\n                        float _4295 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _4295;\n                        int2 param_13 = _4225 + int2(1, -1);\n                        int2 param_14 = _4214;\n                        float param_15 = _4130;\n                        float param_16 = _4136;\n                        float param_17 = _4229;\n                        float param_18 = _4295;\n                        float _4309 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _4309;\n                        int2 param_19 = _4225 + int2(-1, 0);\n                        int2 param_20 = _4214;\n                        float param_21 = _4130;\n                        float param_22 = _4136;\n                        float param_23 = _4229;\n                        float param_24 = _4309;\n                        float _4323 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _4323;\n                        int2 param_25 = _4225 + int2(1, 0);\n                        int2 param_26 = _4214;\n                        float param_27 = _4130;\n                        float param_28 = _4136;\n                        float param_29 = _4229;\n                        float param_30 = _4323;\n                        float _4337 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _4337;\n                        int2 param_31 = _4225 + int2(-1, 1);\n                        int2 param_32 = _4214;\n                        float param_33 = _4130;\n                        float param_34 = _4136;\n                        float param_35 = _4229;\n                        float param_36 = _4337;\n                        float _4351 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _4351;\n                        int2 param_37 = _4225 + int2(0, 1);\n                        int2 param_38 = _4214;\n                        float param_39 = _4130;\n                        float param_40 = _4136;\n                        float param_41 = _4229;\n                        float param_42 = _4351;\n                        float _4365 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _4365;\n                        int2 param_43 = _4225 + int2(1, 1);\n                        int2 param_44 = _4214;\n                        float param_45 = _4130;\n                        float param_46 = _4136;\n                        float param_47 = _4229;\n                        float param_48 = _4365;\n                        float _4379 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _4379;\n                    }\n                    if ((_748_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _4398 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_4214.x, 0), 0));\n                        float _4402;\n                        if (_4228)\n                        {\n                            _4402 = _4398.y;\n                        }\n                        else\n                        {\n                            float _4410;\n                            if (_4117 < 2.5f)\n                            {\n                                _4410 = _4398.z;\n                            }\n                            else\n                            {\n                                _4410 = _4398.w;\n                            }\n                            _4402 = _4410;\n                        }\n                        if (_4402 < 16777214.0f)\n                        {\n                            float param_49 = _4402;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _4429 = !traced;\n    bool _4436;\n    if (!_4429)\n    {\n        _4436 = _748_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4436 = _4429;\n    }\n    if (_4436)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        m = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6587 = _748_fa_ct_a.x < 0.5f;\n    bool _6594;\n    if (!_6587)\n    {\n        _6594 = _2442_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6594 = _6587;\n    }\n    if (_6594)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2442_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6607 = fa_light_texel(param);\n    float _6608 = _6607.y;\n    float len = _6608;\n    if (_6608 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _6618 = _748_fa_stereo_px.x > 0.0f;\n    bool _6626;\n    if (_6618)\n    {\n        _6626 = gl_FragCoord.x >= _748_fa_stereo_px.x;\n    }\n    else\n    {\n        _6626 = _6618;\n    }\n    float4 _6627;\n    if (_6626)\n    {\n        _6627 = _748_fa_camera_pos_r;\n    }\n    else\n    {\n        _6627 = _748_fa_camera_pos;\n    }\n    float _6638 = length(world - _6627.xyz);\n    float _6647 = 1.0f - smoothstep(0.5f * _748_fa_ct_b.x, _748_fa_ct_b.x, _6638);\n    if (_6647 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6653 = len;\n    float _6656 = min(_6653, 0.89999997615814208984375f * dist);\n    len = _6656;\n    float _6661 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6638);\n    float _6666 = _6661 + (0.5f * _6656);\n    float3 _6672 = world + (gn * _6661);\n    float _6674 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6735;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6689 = (float(k) + _6674) * 0.083333335816860198974609375f;\n        float3 _6697 = _6672 + (l * (_6689 * len));\n        float4 _6703 = float4(_6697, 1.0f);\n        float _6708 = dot(_748_fa_ct_vpw, _6703);\n        if (_6708 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6726 = float2(dot(_748_fa_ct_vpx, _6703), dot(_748_fa_ct_vpy, _6703)) / _6708.xx;\n        float _6730 = _6726.x * 0.5f;\n        float _6731 = _6730 + 0.5f;\n        if (_748_fa_ct_a.y > 0.5f)\n        {\n            _6735 = (_6726.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6735 = 0.5f - (_6726.y * 0.5f);\n        }\n        bool _6751 = _6731 < 0.0f;\n        bool _6758;\n        if (!_6751)\n        {\n            _6758 = _6731 >= 1.0f;\n        }\n        else\n        {\n            _6758 = _6751;\n        }\n        bool _6765;\n        if (!_6758)\n        {\n            _6765 = _6735 < 0.0f;\n        }\n        else\n        {\n            _6765 = _6758;\n        }\n        bool _6772;\n        if (!_6765)\n        {\n            _6772 = _6735 >= 1.0f;\n        }\n        else\n        {\n            _6772 = _6765;\n        }\n        if (_6772)\n        {\n            break;\n        }\n        float4 _6796 = fa_screen_tex.Load(int3(clamp(int2(float2(_6731, _6735) * _748_fa_ct_a.zw), int2(0, 0), int2(_748_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6796.w < 0.5f)\n        {\n            continue;\n        }\n        float _6814 = (dot(_748_fa_ct_fwd.xyz, _6697) + _748_fa_ct_fwd.w) - _6796.x;\n        if ((_6814 > _6661) && (_6814 < _6666))\n        {\n            occ = max(occ, (1.0f - (_6689 * _6689)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6731, 0.5f - _6730), min(_6735, 1.0f - _6735))));\n        }\n    }\n    return 1.0f - (occ * _6647);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _7495 = fa_baked_keep(param);\n    if (_7495 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _12028 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _12028;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7521 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _12030 = _7521.color;\n    float _12031 = _7521.attenuation;\n    float _12032 = _7521.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _7524 = _7521.type == 0;\n    if (_7524 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7521.direction;\n        float _7535 = fa_shadow_factor(param_5, param_6);\n        _12032 = _7535;\n        _12030 = (_12030 * _7535) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7548 = _7521.type != 0;\n        bool _7554;\n        if (_7548)\n        {\n            _7554 = _12031 > 0.0f;\n        }\n        else\n        {\n            _7554 = _7548;\n        }\n        if (_7554)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7521.direction;\n            float _7573 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12032 = _7573;\n            _12030 = (_12030 * _7573) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7588 = _748_fa_ct_a.x > 0.5f;\n    bool _7594;\n    if (_7588)\n    {\n        _7594 = _12031 > 0.0f;\n    }\n    else\n    {\n        _7594 = _7588;\n    }\n    if (_7594)\n    {\n        float _7601;\n        if (_7524)\n        {\n            _7601 = 1000000000.0f;\n        }\n        else\n        {\n            _7601 = _7521._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7521.direction;\n        float param_18 = _7601;\n        float _7619 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12032 *= _7619;\n        _12030 *= _7619;\n    }\n    float _7632 = _12031;\n    float _7633 = _7632 * _7495;\n    _12031 = _7633;\n    float3 _7637 = _12030;\n    float3 _7638 = _7637 * _7495;\n    _12030 = _7638;\n    LightSample _12047 = { _7521.direction, _7638, _7633, _12032, _7521._distance, _7521.type };\n    return _12047;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _7709 = v - (n * dot(v, n));\n    float3 t = _7709;\n    float _7713 = dot(_7709, _7709);\n    float l2 = _7713;\n    if (_7713 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _7723;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _7723 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _7723 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _7723;\n        l2 = dot(_7723, _7723);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _8110;\n    if ((j == 0) || (j == 7))\n    {\n        _8110 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _8120;\n        if ((j == 3) || (j == 4))\n        {\n            _8120 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _8120 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _8110 = _8120;\n    }\n    float _8141;\n    if ((j == 1) || (j == 2))\n    {\n        _8141 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _8150;\n        if ((j == 5) || (j == 6))\n        {\n            _8150 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _8150 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _8141 = _8150;\n    }\n    return (pc + (ex * _8110)) + (ey * _8141);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _7758 = dot(a, a);\n    float _7762 = dot(b, b);\n    if ((_7758 < 1.0000000195414813782625560981111e-24f) || (_7762 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7776 = a * rsqrt(_7758);\n    float3 _7781 = b * rsqrt(_7762);\n    float _7785 = dot(_7776, _7781);\n    float _7788 = abs(_7785);\n    float g = (((((((((((0.0416471660137176513671875f * _7788) - 0.1924748718738555908203125f) * _7788) + 0.4179156124591827392578125f) * _7788) - 0.616057217121124267578125f) * _7788) + 0.777722418308258056640625f) * _7788) - 0.999542415142059326171875f) * _7788) + 1.570791721343994140625f;\n    if (_7785 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_7785 * _7785), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_7776, _7781) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _7845 = a.z > 0.0f;\n    bool _7849 = b.z > 0.0f;\n    if (_7845 && _7849)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7845 != _7849)\n        {\n            float3 _7884 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7884.z = 0.0f;\n            if (_7845)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7884;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7884;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _7884;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7884;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _7933 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7959 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7985 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _8011 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _7933;\n    float3 param_1 = _7959;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7959;\n    float3 param_7 = _7985;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7985;\n    float3 param_13 = _8011;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _8011;\n    float3 param_19 = _7933;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _8179 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _8197;\n    for (int k = 0; k < (2 * _8179); k++)\n    {\n        bool _8194 = k >= _8179;\n        if (_8194)\n        {\n            _8197 = k - _8179;\n        }\n        else\n        {\n            _8197 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_8179 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _8243 = 2 * _8197;\n            int param_4 = _8243 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _8243 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _8243 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _8280 = _8194.xxxx;\n        float4 param_16 = float4(_8280.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _8280.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _8280.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _8280.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _8291 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_8194)\n        {\n            float2 _12313 = sum;\n            _12313.y = _12313.y + _8291;\n            sum = _12313;\n        }\n        else\n        {\n            float2 _12316 = sum;\n            _12316.x = _12316.x + _8291;\n            sum = _12316;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _8315 = fa_light_base(param);\n    int param_1 = _8315;\n    int param_2 = _8315 + 1;\n    int param_3 = _8315 + 2;\n    int param_4 = _8315 + 4;\n    float4 _8337 = fa_light_texel(param_4);\n    int param_5 = _8315 + 5;\n    float4 _8342 = fa_light_texel(param_5);\n    int param_6 = _8315 + 6;\n    float4 _8347 = fa_light_texel(param_6);\n    float _8348 = _8347.w;\n    float3 _8353 = fa_light_texel(param_1).xyz - world_pos;\n    bool _8355 = _8348 < 1.5f;\n    bool _8362;\n    if (_8355)\n    {\n        _8362 = dot(normalize(fa_light_texel(param_3).xyz), _8353) >= 0.0f;\n    }\n    else\n    {\n        _8362 = _8355;\n    }\n    if (_8362)\n    {\n        return 0.0f.xxx;\n    }\n    bool _8371 = (_8348 > 0.5f) && _8355;\n    float _8375 = _8371 ? 1.0539000034332275390625f : 1.0f;\n    float3 _8378 = _8337.xyz;\n    float _8380 = _8337.w;\n    float3 _8386 = _8342.xyz;\n    float _8388 = _8342.w;\n    float3 up = _8386 * (_8388 * _8375);\n    float _8394;\n    if (_8371)\n    {\n        _8394 = (3.1415927410125732421875f * _8380) * _8380;\n    }\n    else\n    {\n        _8394 = (4.0f * _8380) * _8388;\n    }\n    if (_8348 > 1.5f)\n    {\n        float3 _8420 = cross(_8378, -_8353);\n        float3 perp = _8420;\n        float _8424 = dot(_8420, _8420);\n        float3 _8427;\n        if (_8424 > 1.0000000133514319600180897396058e-10f)\n        {\n            _8427 = perp * rsqrt(_8424);\n        }\n        else\n        {\n            _8427 = _8386;\n        }\n        perp = _8427;\n        up = _8427 * _8388;\n    }\n    float _8448 = max(_8394, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _8458 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _8458;\n    float3 param_10 = n;\n    float3 param_11 = _8353;\n    float3 param_12 = _8458;\n    float3 param_13 = n;\n    float3 param_14 = _8378 * (_8380 * _8375);\n    float3 param_15 = _8458;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _8489 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _8489;\n    float2 param_21 = _8489 + float2(64.0f, 0.0f);\n    float4 _8499 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _8348;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _8511 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8511.x) + (((f0 * _8499.x) + ((f90.xxx - f0) * _8499.y)) * _8511.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_8353, _8353)) + _8448) / _8448) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _6198 = 1.0f / alpha;\n    return ((2.0f + _6198) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _6198)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _6233 = max(dot(L.nc, l), 0.0f);\n    float _6239 = max(dot(L.nc, h), 0.0f);\n    float _6248 = ((_6239 * _6239) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _6248) * _6248)) * (0.5f / max(lerp((2.0f * _6233) * L.coat_ndv, _6233 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _6233)) * _6233;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _8548;\n    if (L.sheen_on)\n    {\n        _8548 = L.sheen_scale;\n    }\n    else\n    {\n        _8548 = 1.0f;\n    }\n    float3 result = base * (L.keep * _8548);\n    float3 _8561 = normalize(l + v);\n    int param = li;\n    float3 _8572 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8581 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8561), 0.0f);\n        float param_3 = _8581;\n        float param_4 = ndv;\n        result += ((L.sheen * _8572) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _8581)) * _8581) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _8561;\n        float param_8 = max(dot(v, _8561), 0.0f);\n        result += (_8572 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _6101 = tdh / at;\n    float _6105 = bdh / ab;\n    float _6117 = ((_6101 * _6101) + (_6105 * _6105)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _6117) * _6117);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _6301 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _6305 = max(_6301 * 0.25f, 1.0f);\n    float _6327 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _6331 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _6327) * pow(sqrt(max(1.0f - (_6327 * _6327), 0.0f)), _6301)) * (_6301 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _6331) * pow(sqrt(max(1.0f - (_6331 * _6331), 0.0f)), _6305)) * (_6305 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _6378 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _6391 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6457 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _6457) * _6457);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_6391 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _6378);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _6391;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_6391 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _6378, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _6378));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(int2 p, int2 size, float d)\n{\n    int2 _3749 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _3756 = fa_screen_tex.Load(int3(_3749, 0));\n    float _3762 = abs(d - _3756.x);\n    if ((_3756.w > 0.5f) && (_3762 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _3762;\n        fa_rt_many_px = _3749;\n    }\n}\n\nfloat3 fa_rt_many(float3 world, float3 diffuse_color, float3 spec_color)\n{\n    float4 _3779 = float4(world, 1.0f);\n    float2 _3798 = float2(dot(_748_fa_ct_vpx, _3779), dot(_748_fa_ct_vpy, _3779)) / max(dot(_748_fa_ct_vpw, _3779), 9.9999997473787516355514526367188e-05f).xx;\n    float _3807;\n    if (_748_fa_ct_a.y > 0.5f)\n    {\n        _3807 = (_3798.y * 0.5f) + 0.5f;\n    }\n    else\n    {\n        _3807 = 0.5f - (_3798.y * 0.5f);\n    }\n    int2 _3825 = int2(_748_fa_ct_a.zw);\n    int2 _3836 = clamp(int2(float2((_3798.x * 0.5f) + 0.5f, _3807) * _748_fa_ct_a.zw), int2(0, 0), _3825 - int2(1, 1));\n    float _3845 = dot(_748_fa_ct_fwd.xyz, world) + _748_fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    int2 param = _3836;\n    int2 param_1 = _3825;\n    float param_2 = _3845;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625f + (0.0040000001899898052215576171875f * _3845)))\n    {\n        int2 param_3 = _3836 + int2(-1, 0);\n        int2 param_4 = _3825;\n        float param_5 = _3845;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        int2 param_6 = _3836 + int2(1, 0);\n        int2 param_7 = _3825;\n        float param_8 = _3845;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        int2 param_9 = _3836 + int2(0, -1);\n        int2 param_10 = _3825;\n        float param_11 = _3845;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        int2 param_12 = _3836 + int2(0, 1);\n        int2 param_13 = _3825;\n        float param_14 = _3845;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        int2 param_15 = _3836 + int2(-1, -1);\n        int2 param_16 = _3825;\n        float param_17 = _3845;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        int2 param_18 = _3836 + int2(1, -1);\n        int2 param_19 = _3825;\n        float param_20 = _3845;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        int2 param_21 = _3836 + int2(-1, 1);\n        int2 param_22 = _3825;\n        float param_23 = _3845;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        int2 param_24 = _3836 + int2(1, 1);\n        int2 param_25 = _3825;\n        float param_26 = _3845;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _3836 + int2(-2, 0);\n        int2 param_28 = _3825;\n        float param_29 = _3845;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        int2 param_30 = _3836 + int2(2, 0);\n        int2 param_31 = _3825;\n        float param_32 = _3845;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        int2 param_33 = _3836 + int2(0, -2);\n        int2 param_34 = _3825;\n        float param_35 = _3845;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        int2 param_36 = _3836 + int2(0, 2);\n        int2 param_37 = _3825;\n        float param_38 = _3845;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        int2 param_39 = _3836 + int2(-2, -2);\n        int2 param_40 = _3825;\n        float param_41 = _3845;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        int2 param_42 = _3836 + int2(2, -2);\n        int2 param_43 = _3825;\n        float param_44 = _3845;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        int2 param_45 = _3836 + int2(-2, 2);\n        int2 param_46 = _3825;\n        float param_47 = _3845;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        int2 param_48 = _3836 + int2(2, 2);\n        int2 param_49 = _3825;\n        float param_50 = _3845;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        int2 param_51 = _3836 + int2(-3, 0);\n        int2 param_52 = _3825;\n        float param_53 = _3845;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        int2 param_54 = _3836 + int2(3, 0);\n        int2 param_55 = _3825;\n        float param_56 = _3845;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        int2 param_57 = _3836 + int2(0, -3);\n        int2 param_58 = _3825;\n        float param_59 = _3845;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        int2 param_60 = _3836 + int2(0, 3);\n        int2 param_61 = _3825;\n        float param_62 = _3845;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int _4060 = _3825.x;\n    return (diffuse_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(2 * _4060, 0), 0)).xyz) + (spec_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(_4060, 0), 0)).yzw);\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _5364 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _5367 = _5364.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_5367 * _5367, exp2((-9.27999973297119140625f) * ndv)) * _5367) + _5364.y)) + _5364.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _4795 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4802 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4809 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4815 = dot(bx.xyz, d);\n    float _4819 = dot(by.xyz, d);\n    float _4823 = dot(bz.xyz, d);\n    float _4829;\n    if (_4815 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4829 = (1.0f - _4795) / _4815;\n    }\n    else\n    {\n        float _4843;\n        if (_4815 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4843 = ((-1.0f) - _4795) / _4815;\n        }\n        else\n        {\n            _4843 = 1000000015047466219876688855040.0f;\n        }\n        _4829 = _4843;\n    }\n    float tx = _4829;\n    float _4860;\n    if (_4819 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4860 = (1.0f - _4802) / _4819;\n    }\n    else\n    {\n        float _4873;\n        if (_4819 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4873 = ((-1.0f) - _4802) / _4819;\n        }\n        else\n        {\n            _4873 = 1000000015047466219876688855040.0f;\n        }\n        _4860 = _4873;\n    }\n    float ty = _4860;\n    float _4889;\n    if (_4823 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4889 = (1.0f - _4809) / _4823;\n    }\n    else\n    {\n        float _4902;\n        if (_4823 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4902 = ((-1.0f) - _4809) / _4823;\n        }\n        else\n        {\n            _4902 = 1000000015047466219876688855040.0f;\n        }\n        _4889 = _4902;\n    }\n    float _4914 = tx;\n    float _4917 = (_4914 > 0.0f) ? _4914 : 1000000015047466219876688855040.0f;\n    tx = _4917;\n    float _4918 = ty;\n    float _4921 = (_4918 > 0.0f) ? _4918 : 1000000015047466219876688855040.0f;\n    ty = _4921;\n    float _4931 = min(_4917, min(_4921, (_4889 > 0.0f) ? _4889 : 1000000015047466219876688855040.0f));\n    if (_4931 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _4947 = (fa_world_pos + (d * _4931)) - posw.xyz;\n    float3 _4952;\n    if (dot(_4947, _4947) > 1.0000000133514319600180897396058e-10f)\n    {\n        _4952 = normalize(_4947);\n    }\n    else\n    {\n        _4952 = d;\n    }\n    return _4952;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _4627;\n    if (lv == 0)\n    {\n        _4627 = 0.0f;\n    }\n    else\n    {\n        _4627 = res + 2.0f;\n    }\n    float _4637;\n    if (lv == 0)\n    {\n        _4637 = 0.0f;\n    }\n    else\n    {\n        _4637 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_4627, _4637)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _4683;\n    if (res > 64.5f)\n    {\n        _4683 = 5.0f;\n    }\n    else\n    {\n        _4683 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4698 = clamp(rough, 0.0f, 1.0f) * (_4683 - 1.0f);\n    int _4705 = int(min(floor(_4698), _4683 - 2.0f));\n    float _4710 = _4698 - float(_4705);\n    float3 param = d;\n    float2 _4714 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4705;\n    float2 param_4 = _4714;\n    float3 _4724 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4710 < 0.00200000009499490261077880859375f)\n    {\n        return _4724;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4705 + 1;\n    float2 param_8 = _4714;\n    return lerp(_4724, fa_probe_level(param_5, param_6, param_7, param_8), _4710.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _4978 = (1.0f - _748_fa_rpa_tile.w) - _748_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _4982 = _4978 > 0.0005000000237487256526947021484375f;\n    bool _4989;\n    if (_4982)\n    {\n        _4989 = _748_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _4989 = _4982;\n    }\n    if (_4989)\n    {\n        float _4995 = rough * rough;\n        float _5026 = 0.60000002384185791015625f * _4995;\n        outc = lerp(lerp(_748_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_748_fa_env_horizon.xyz, _748_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _4995)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _5026, 0.0500000007450580596923828125f + _5026, d.y).xxx), ((_748_fa_env_sky.xyz + _748_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_4995 * 0.60000002384185791015625f).xxx) * _4978;\n    }\n    float4 _5090;\n    float4 _5111;\n    float4 _5125;\n    float4 _5139;\n    float4 _5153;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _748_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _4978;\n        bool _5080;\n        if (_4982)\n        {\n            _5080 = _748_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _5080 = _4982;\n        }\n        bool run = _5080;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5090 = _748_fa_rpa_tile;\n            }\n            else\n            {\n                _5090 = _748_fa_rpb_tile;\n            }\n            origin = _5090.xy;\n            res = _5090.z;\n            wgt = _5090.w;\n            run = _5090.w > 0.0f;\n            if (t == 1)\n            {\n                _5111 = _748_fa_rpa_pos;\n            }\n            else\n            {\n                _5111 = _748_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _5125 = _748_fa_rpa_bx;\n            }\n            else\n            {\n                _5125 = _748_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _5139 = _748_fa_rpa_by;\n            }\n            else\n            {\n                _5139 = _748_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _5153 = _748_fa_rpa_bz;\n            }\n            else\n            {\n                _5153 = _748_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _5111;\n                float4 param_2 = _5125;\n                float4 param_3 = _5139;\n                float4 param_4 = _5153;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _5921 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5921, _5921) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_5921), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _5949;\n            if (L.aniso >= 0.0f)\n            {\n                _5949 = L.b;\n            }\n            else\n            {\n                _5949 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_5949, v), _5949), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _5980 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5980.x) + (L.f90.xxx * _5980.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _6050 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _6050.x) + _6050.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_748_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_748_fa_ct_a.z, y);\n}\n\nfloat4 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0));\n}\n\nfloat4 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _6917 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _6921 = fa_xm_origin(param_1);\n    float2 _6927 = (uv * _6917) - 0.5f.xx;\n    float2 _6930 = frac(_6927);\n    float2 _6933 = floor(_6927);\n    float2 param_2 = _6917;\n    float2 param_3 = _6921;\n    float2 param_4 = _6933;\n    float2 param_5 = _6917;\n    float2 param_6 = _6921;\n    float2 param_7 = _6933 + float2(1.0f, 0.0f);\n    float2 param_8 = _6917;\n    float2 param_9 = _6921;\n    float2 param_10 = _6933 + float2(0.0f, 1.0f);\n    float2 param_11 = _6917;\n    float2 param_12 = _6921;\n    float2 param_13 = _6933 + 1.0f.xx;\n    float4 _6975 = _6930.x.xxxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6975), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6975), _6930.y.xxxx);\n}\n\nfloat4 fa_xm_sample(float2 uv, float lod)\n{\n    float _6994 = max(_748_fa_tr_b.w - 1.0f, 0.0f);\n    float _6998 = clamp(lod, 0.0f, _6994);\n    int _7002 = int(floor(_6998));\n    int param = _7002;\n    float2 param_1 = uv;\n    float4 c = fa_xm_level(param, param_1);\n    float _7012 = float(_7002);\n    float _7013 = _6998 - _7012;\n    bool _7015 = _7013 > 0.001000000047497451305389404296875f;\n    bool _7022;\n    if (_7015)\n    {\n        _7022 = _7012 < _6994;\n    }\n    else\n    {\n        _7022 = _7015;\n    }\n    if (_7022)\n    {\n        int param_2 = _7002 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _7013.xxxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7048 = fa_env_brdf(param, param_1);\n    float3 _7072 = ((1.0f.xxx - clamp((f0 * _7048.x) + (f90.xxx * _7048.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _7072;\n    float _7078 = max(s.thickness, 0.0f);\n    bool _7083 = _7078 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _7083)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _7078);\n    }\n    bool _7108 = _748_fa_tr_a.w > 1.5f;\n    bool _7114;\n    if (_7108)\n    {\n        _7114 = _748_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _7114 = _7108;\n    }\n    bool _7121;\n    if (!_7114)\n    {\n        _7121 = _748_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _7121 = _7114;\n    }\n    if (_7121)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _7136 = float4(fa_world_pos, 1.0f);\n    float _7141 = dot(_748_fa_ct_vpw, _7136);\n    float2 uv0 = 0.5f.xx;\n    if (_7141 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _7159 = float2(dot(_748_fa_ct_vpx, _7136), dot(_748_fa_ct_vpy, _7136)) / _7141.xx;\n        float _7167;\n        if (_748_fa_ct_a.y > 0.5f)\n        {\n            _7167 = (_7159.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7167 = 0.5f - (_7159.y * 0.5f);\n        }\n        uv0 = float2((_7159.x * 0.5f) + 0.5f, _7167);\n    }\n    if (_748_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _7188 = fa_xm_size(param_2);\n        float2 _7196 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _7188);\n        if (fa_screen_tex.Load(int3(int2(_7196), 0)).w > 0.5f)\n        {\n            int _7216 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _7238 = abs(dx) > _7216;\n                    bool _7246;\n                    if (!_7238)\n                    {\n                        _7246 = abs(dy) > _7216;\n                    }\n                    else\n                    {\n                        _7246 = _7238;\n                    }\n                    if (_7246)\n                    {\n                        continue;\n                    }\n                    float4 _7267 = fa_screen_tex.Load(int3(int2(clamp(_7196 + float2(float(dx), float(dy)), 0.0f.xx, _7188 - 1.0f.xx)), 0));\n                    if (_7267.w > 0.5f)\n                    {\n                        acc += _7267.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _7072 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_7083)\n    {\n        float4 _7315 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _7078), 1.0f);\n        float _7320 = dot(_748_fa_ct_vpw, _7315);\n        uv = 0.5f.xx;\n        if (_7320 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _7337 = float2(dot(_748_fa_ct_vpx, _7315), dot(_748_fa_ct_vpy, _7315)) / _7320.xx;\n            float _7345;\n            if (_748_fa_ct_a.y > 0.5f)\n            {\n                _7345 = (_7337.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _7345 = 0.5f - (_7337.y * 0.5f);\n            }\n            uv = float2((_7337.x * 0.5f) + 0.5f, _7345);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_748_fa_tr_b.w - 1.0f, 0.0f);\n    float4 _7379 = fa_xm_sample(param_3, param_4);\n    bool _7383 = _748_fa_tr_a.w > 1.10000002384185791015625f;\n    bool _7389;\n    if (_7383)\n    {\n        _7389 = _748_fa_tr_a.w < 1.5f;\n    }\n    else\n    {\n        _7389 = _7383;\n    }\n    if (_7389)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx) * (1.0f - clamp(_7379.w, 0.0f, 1.0f)), 0.0f, 0.980000019073486328125f);\n    }\n    return through * _7379.xyz;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2442_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3401 = int(_2442_fa_shadow_cfg.x + 0.5f);\n    float _3411 = dot(world - _2442_fa_shadow_eye.xyz, _2442_fa_shadow_fwd.xyz);\n    float3 tint_1 = 0.3499999940395355224609375f.xxx;\n    bool _3416 = _3401 > 0;\n    bool _3425;\n    if (_3416)\n    {\n        int param = _3401 - 1;\n        _3425 = _3411 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3425 = _3416;\n    }\n    if (_3425)\n    {\n        tint_1 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3431 = _3401 > 1;\n        bool _3438;\n        if (_3431)\n        {\n            _3438 = _3411 > _2442_fa_shadow_split.x;\n        }\n        else\n        {\n            _3438 = _3431;\n        }\n        if (_3438)\n        {\n            tint_1 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3444 = _3401 > 2;\n        bool _3451;\n        if (_3444)\n        {\n            _3451 = _3411 > _2442_fa_shadow_split.y;\n        }\n        else\n        {\n            _3451 = _3444;\n        }\n        if (_3451)\n        {\n            tint_1 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3457 = _3401 > 3;\n        bool _3464;\n        if (_3457)\n        {\n            _3464 = _3411 > _2442_fa_shadow_split.z;\n        }\n        else\n        {\n            _3464 = _3457;\n        }\n        if (_3464)\n        {\n            tint_1 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint_1, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8733 = int2(frag) & int2(3, 3);\n    int _8736 = _8733.x;\n    int _8739 = _8733.y;\n    int _8740 = _8739 & 1;\n    int _8753 = _8739 >> 1;\n    return (float((4 * ((2 * ((_8736 & 1) ^ _8740)) + _8740)) + ((2 * ((_8736 >> 1) ^ _8753)) + _8753)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8776 = _748_fa_retro.z > 0.5f;\n    if (_8776)\n    {\n        float3 param = c;\n        float3 _8781 = fa_linear_to_srgb(param);\n        c = _8781;\n    }\n    float _8786 = exp2(_748_fa_retro.x) - 1.0f;\n    float _8791;\n    if (_748_fa_retro.y > 0.5f)\n    {\n        float _8801;\n        if (gl_FragCoord.x >= _748_fa_stereo_px.x)\n        {\n            _8801 = _748_fa_stereo_px.x;\n        }\n        else\n        {\n            _8801 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8801, 0.0f);\n        _8791 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8791 = 0.5f;\n    }\n    c = floor((c * _8786) + _8791.xxx) / _8786.xxx;\n    if (_8776)\n    {\n        float3 param_2 = c;\n        float3 _8831 = fa_srgb_to_linear(param_2);\n        c = _8831;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _11551 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11551 = -_11551;\n    }\n    float2 param = fa_uv;\n    float2 _10648 = fa_retro_uv(param);\n    bool _10655 = _748_fa_stereo_px.x > 0.0f;\n    bool _10663;\n    if (_10655)\n    {\n        _10663 = gl_FragCoord.x >= _748_fa_stereo_px.x;\n    }\n    else\n    {\n        _10663 = _10655;\n    }\n    float4 _10664;\n    if (_10663)\n    {\n        _10664 = _748_fa_camera_pos_r;\n    }\n    else\n    {\n        _10664 = _748_fa_camera_pos;\n    }\n    float3 _10676 = normalize(_10664.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _11564 = { fa_world_pos, _11551, fa_world_tangent, _10648, fa_vertex_color, _10676, gl_FrontFacing };\n    SurfaceInput param_2 = _11564;\n    Surface _10684 = fa_standard_surface(param_2);\n    float3 _11582 = _10684.albedo;\n    float _11583 = _10684.alpha;\n    float3 _11584 = _10684.normal;\n    float _11585 = _10684.metallic;\n    float _11586 = _10684.roughness;\n    float _11587 = _10684.occlusion;\n    float3 _11588 = _10684.emission;\n    float _11589 = _10684.clearcoat;\n    float _11590 = _10684.clearcoat_roughness;\n    float3 _11591 = _10684.sheen_color;\n    float _11592 = _10684.sheen_roughness;\n    float _11593 = _10684.anisotropy;\n    float _11594 = _10684.anisotropy_rotation;\n    float _11595 = _10684.specular;\n    float _11596 = _10684.ior;\n    float3 _11597 = _10684.specular_color;\n    float _11598 = _10684.transmission;\n    float _11599 = _10684.thickness;\n    float3 _11600 = _10684.attenuation_color;\n    float _11601 = _10684.attenuation_distance;\n    float _11602 = _10684.hair;\n    float _11603 = _10684.hair_shift;\n    float _11604 = _10684.hair_secondary_shift;\n    float3 _11605 = _10684.hair_secondary_color;\n    float _11606 = _10684.hair_wrap;\n    float2 _11607 = _10684.hair_flow;\n    SurfaceInput _11572 = { fa_world_pos, _11551, fa_world_tangent, _10648, fa_vertex_color, _10676, gl_FrontFacing };\n    SurfaceInput param_3 = _11572;\n    Surface param_4 = _10684;\n    surface(param_3, param_4);\n    _11582 = param_4.albedo;\n    _11583 = param_4.alpha;\n    _11584 = param_4.normal;\n    _11585 = param_4.metallic;\n    _11586 = param_4.roughness;\n    _11587 = param_4.occlusion;\n    _11588 = param_4.emission;\n    _11589 = param_4.clearcoat;\n    _11590 = param_4.clearcoat_roughness;\n    _11591 = param_4.sheen_color;\n    _11592 = param_4.sheen_roughness;\n    _11593 = param_4.anisotropy;\n    _11594 = param_4.anisotropy_rotation;\n    _11595 = param_4.specular;\n    _11596 = param_4.ior;\n    _11597 = param_4.specular_color;\n    _11598 = param_4.transmission;\n    _11599 = param_4.thickness;\n    _11600 = param_4.attenuation_color;\n    _11601 = param_4.attenuation_distance;\n    _11602 = param_4.hair;\n    _11603 = param_4.hair_shift;\n    _11604 = param_4.hair_secondary_shift;\n    _11605 = param_4.hair_secondary_color;\n    _11606 = param_4.hair_wrap;\n    _11607 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _11551;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11582 = param_7;\n    _11584 = param_8;\n    if (_748_fa_emissive.w < 0.5f)\n    {\n        Surface _11713 = { _11582, _11583, _11584, _11585, _11586, _11587, _11588, _11589, _11590, _11591, _11592, _11593, _11594, _11595, _11596, _11597, _11598, _11599, _11600, _11601, _11602, _11603, _11604, _11605, _11606, _11607 };\n        Surface param_9 = _11713;\n        float3 param_10 = _11551;\n        fa_apply_weather(param_9, param_10);\n        _11582 = param_9.albedo;\n        _11583 = param_9.alpha;\n        _11584 = param_9.normal;\n        _11585 = param_9.metallic;\n        _11586 = param_9.roughness;\n        _11587 = param_9.occlusion;\n        _11588 = param_9.emission;\n        _11589 = param_9.clearcoat;\n        _11590 = param_9.clearcoat_roughness;\n        _11591 = param_9.sheen_color;\n        _11592 = param_9.sheen_roughness;\n        _11593 = param_9.anisotropy;\n        _11594 = param_9.anisotropy_rotation;\n        _11595 = param_9.specular;\n        _11596 = param_9.ior;\n        _11597 = param_9.specular_color;\n        _11598 = param_9.transmission;\n        _11599 = param_9.thickness;\n        _11600 = param_9.attenuation_color;\n        _11601 = param_9.attenuation_distance;\n        _11602 = param_9.hair;\n        _11603 = param_9.hair_shift;\n        _11604 = param_9.hair_secondary_shift;\n        _11605 = param_9.hair_secondary_color;\n        _11606 = param_9.hair_wrap;\n        _11607 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_748_fa_emissive.w > 0.5f)\n    {\n        result = _11582;\n    }\n    else\n    {\n        float3 _10736 = normalize(_11584);\n        float _10743 = clamp(_11585, 0.0f, 1.0f);\n        float _10747 = clamp(_11586, 0.0500000007450580596923828125f, 1.0f);\n        float _10751 = _10747 * _10747;\n        float _10755 = _10751 * _10751;\n        float _10760 = max(dot(_10736, _10676), 9.9999997473787516355514526367188e-05f);\n        float _10766 = 1.0f - _10743;\n        float _10767 = clamp(_11598, 0.0f, 1.0f) * _10766;\n        float3 _10776 = (_11582 * _10766) * (1.0f - _10767);\n        float3 _10783 = lerp(0.039999999105930328369140625f.xxx, _11582, _10743.xxx);\n        float3 f0 = _10783;\n        SurfaceInput _11580 = { fa_world_pos, _11551, fa_world_tangent, _10648, fa_vertex_color, _10676, gl_FrontFacing };\n        SurfaceInput param_11 = _11580;\n        Surface _11766 = { _11582, _11583, _11584, _11585, _11586, _11587, _11588, _11589, _11590, _11591, _11592, _11593, _11594, _11595, _11596, _11597, _11598, _11599, _11600, _11601, _11602, _11603, _11604, _11605, _11606, _11607 };\n        Surface param_12 = _11766;\n        float3 param_13 = _10736;\n        float3 param_14 = _10676;\n        float param_15 = _10743;\n        float param_16 = _10747;\n        float3 param_17 = _10783;\n        FaLayers _10799 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _10736;\n        float3 lit = (fa_indirect_diffuse(param_18) * _10776) * _11587;\n        if (_10799.on)\n        {\n            lit *= _10799.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_748_fa_gi_px.y > 1.5f)\n        {\n            count = fa_cl_ndir;\n        }\n        float _10932;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_19 = ln;\n            int _10840 = fa_cl_light(param_19);\n            int param_20 = _10840;\n            if (fa_baked_keep(param_20) <= 0.0f)\n            {\n                continue;\n            }\n            bool _10854 = (_748_fa_gi_px.y > 0.5f) && (ln >= fa_cl_ndir);\n            bool _10861;\n            if (_10854)\n            {\n                int param_21 = _10840;\n                _10861 = !fa_light_baked(param_21);\n            }\n            else\n            {\n                _10861 = _10854;\n            }\n            if (_10861)\n            {\n                continue;\n            }\n            float3 sgn = _11551;\n            bool _10870 = _748_fa_leaf_a.x > 0.0f;\n            bool _10877;\n            if (_10870)\n            {\n                int param_22 = _10840;\n                _10877 = fa_light_type(param_22) < 2.5f;\n            }\n            else\n            {\n                _10877 = _10870;\n            }\n            if (_10877)\n            {\n                int param_23 = _10840;\n                float3 param_24 = fa_world_pos;\n                float3 param_25 = _11551;\n                sgn = fa_leaf_shadow_normal(param_23, param_24, param_25);\n            }\n            int param_26 = _10840;\n            float3 param_27 = fa_world_pos;\n            float3 param_28 = sgn;\n            LightSample _10896 = fa_light_shadowed(param_26, param_27, param_28);\n            float _10903 = dot(_10736, _10896.direction);\n            float _10904 = max(_10903, 0.0f);\n            float _10910 = _10896.attenuation * _10896.shadow;\n            float3 _10915 = normalize(_10896.direction + _10676);\n            float _10920 = max(dot(_10736, _10915), 0.0f);\n            float _10925 = max(dot(_10676, _10915), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_10799.on)\n                {\n                    _10932 = _10799.f90;\n                }\n                else\n                {\n                    _10932 = 1.0f;\n                }\n                int param_29 = _10840;\n                float3 param_30 = fa_world_pos;\n                float3 param_31 = _10736;\n                float3 param_32 = _10676;\n                float3 param_33 = _10776;\n                float3 param_34 = f0;\n                float param_35 = _10932;\n                float param_36 = _10747;\n                float param_37 = _10760;\n                float param_38 = _10910;\n                float3 area = fa_area_shade(param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n                if (_10799.on)\n                {\n                    FaLayers param_39 = _10799;\n                    float3 param_40 = area;\n                    int param_41 = _10840;\n                    float3 param_42 = _10736;\n                    float3 param_43 = _10676;\n                    float3 param_44 = _10896.direction;\n                    float param_45 = _10760;\n                    float param_46 = _10910;\n                    area = fa_area_layers(param_39, param_40, param_41, param_42, param_43, param_44, param_45, param_46);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_10799.on)\n                {\n                    FaLayers param_47 = _10799;\n                    float3 param_48 = _10776;\n                    float3 param_49 = f0;\n                    float3 param_50 = _10736;\n                    float3 param_51 = _10676;\n                    float3 param_52 = _10896.direction;\n                    float3 param_53 = _10915;\n                    float param_54 = _10904;\n                    float param_55 = _10760;\n                    float param_56 = _10920;\n                    float param_57 = _10925;\n                    float param_58 = _10751;\n                    float param_59 = _10755;\n                    int param_60 = _10840;\n                    lit += (fa_layers_light(param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59) * ((fa_light_rgb(param_60) * fa_light_tint) * _10910));\n                }\n                else\n                {\n                    float _11036 = ((_10920 * _10920) * (_10755 - 1.0f)) + 1.0f;\n                    int param_61 = _10840;\n                    lit += (((_10776 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _10925, 5.0f))) * (((_10755 / ((3.1415927410125732421875f * _11036) * _11036)) * (0.5f / max(lerp((2.0f * _10904) * _10760, _10904 + _10760, _10751), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _10904))) * (fa_light_rgb(param_61) * fa_light_tint)) * (_10904 * _10910));\n                }\n            }\n            if (_10870 && (!fa_light_is_area))\n            {\n                float _11104 = clamp(-_10903, 0.0f, 1.0f);\n                if (_11104 > 0.0f)\n                {\n                    int param_62 = _10840;\n                    lit += (((_10776 * _748_fa_leaf_b.xyz) * (fa_light_rgb(param_62) * fa_light_tint)) * (((_10910 * _11104) * pow(clamp(dot(_10676, -_10896.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _748_fa_leaf_a.y)) * _748_fa_leaf_a.x));\n                }\n            }\n        }\n        if (_748_fa_gi_px.y > 0.5f)\n        {\n            float3 param_63 = fa_world_pos;\n            float3 param_64 = _10776;\n            float3 param_65 = max(f0, 0.039999999105930328369140625f.xxx);\n            float3 _11156 = fa_rt_many(param_63, param_64, param_65);\n            lit += _11156;\n        }\n        FaLayers param_66 = _10799;\n        float3 param_67 = _10736;\n        float3 param_68 = _10676;\n        float3 param_69 = f0;\n        float param_70 = _10747;\n        float param_71 = _11587;\n        lit += fa_layers_ibl(param_66, param_67, param_68, param_69, param_70, param_71);\n        if (_10767 > 0.0f)\n        {\n            float _11181;\n            if (_10799.on)\n            {\n                _11181 = _10799.f90;\n            }\n            else\n            {\n                _11181 = 1.0f;\n            }\n            float _11189;\n            if (_10799.on)\n            {\n                _11189 = _10799.base_scale;\n            }\n            else\n            {\n                _11189 = 1.0f;\n            }\n            Surface _11793 = { _11582, _11583, _11584, _11585, _11586, _11587, _11588, _11589, _11590, _11591, _11592, _11593, _11594, _11595, _11596, _11597, _11598, _11599, _11600, _11601, _11602, _11603, _11604, _11605, _11606, _11607 };\n            Surface param_72 = _11793;\n            float3 param_73 = _10736;\n            float3 param_74 = _10676;\n            float param_75 = _10747;\n            float3 param_76 = f0;\n            float param_77 = _11181;\n            float param_78 = _11189;\n            float param_79 = _10767;\n            float param_80 = fa_tr_blend;\n            float3 _11213 = fa_transmitted(param_72, param_73, param_74, param_75, param_76, param_77, param_78, param_79, param_80);\n            fa_tr_blend = param_80;\n            lit += _11213;\n        }\n        result = lit;\n    }\n    float3 _11220 = result;\n    float3 _11221 = _11220 + _11588;\n    result = _11221;\n    float3 param_81 = _11221;\n    float3 param_82 = fa_world_pos;\n    result = fa_shadow_debug(param_81, param_82);\n    bool _11230 = _748_fa_fog.w > 0.0f;\n    bool _11237;\n    if (!_11230)\n    {\n        _11237 = _748_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _11237 = _11230;\n    }\n    if (_11237)\n    {\n        bool _11253;\n        if (_10655)\n        {\n            _11253 = gl_FragCoord.x >= _748_fa_stereo_px.x;\n        }\n        else\n        {\n            _11253 = _10655;\n        }\n        float4 _11254;\n        if (_11253)\n        {\n            _11254 = _748_fa_camera_pos_r;\n        }\n        else\n        {\n            _11254 = _748_fa_camera_pos;\n        }\n        float3 _11264 = fa_world_pos - _11254.xyz;\n        float _11270 = dot(_11264, _748_fa_fog_c.xyz);\n        bool _11274 = _748_fa_fog_c.w > 0.5f;\n        float _11275;\n        if (_11274)\n        {\n            _11275 = _11270;\n        }\n        else\n        {\n            _11275 = length(_11264);\n        }\n        float _11287 = _11275 - _748_fa_fog_b.x;\n        if (_11287 > 0.0f)\n        {\n            float _11296 = _748_fa_fog.w * _11287;\n            float tau = _11296 * _11296;\n            if (_748_fa_fog_b.y > 0.0f)\n            {\n                float _11312;\n                if (_11274)\n                {\n                    _11312 = fa_world_pos.y - (_748_fa_fog_c.y * _11270);\n                }\n                else\n                {\n                    bool _11332;\n                    if (_10655)\n                    {\n                        _11332 = gl_FragCoord.x >= _748_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _11332 = _10655;\n                    }\n                    float4 _11333;\n                    if (_11332)\n                    {\n                        _11333 = _748_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _11333 = _748_fa_camera_pos;\n                    }\n                    _11312 = _11333.y;\n                }\n                float _11352 = lerp(_11312, fa_world_pos.y, clamp(_748_fa_fog_b.x / _11275, 0.0f, 1.0f));\n                float _11356 = fa_world_pos.y - _11352;\n                float _11361 = _11352 - _748_fa_fog_b.z;\n                float _11366 = fa_world_pos.y - _748_fa_fog_b.z;\n                bool _11369 = _11361 <= 0.0f;\n                bool _11370 = !_11369;\n                bool _11376;\n                if (_11370)\n                {\n                    _11376 = _748_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11376 = _11369;\n                }\n                float _11377;\n                if (_11376)\n                {\n                    _11377 = _748_fa_fog_b.y;\n                }\n                else\n                {\n                    _11377 = _748_fa_fog_b.y * exp(-min(_748_fa_fog_b.w * _11361, 80.0f));\n                }\n                bool _11404;\n                if (_11370)\n                {\n                    _11404 = _748_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11404 = _11369;\n                }\n                float _11405;\n                if (_11404)\n                {\n                    _11405 = _748_fa_fog_b.y * _11361;\n                }\n                else\n                {\n                    _11405 = (_748_fa_fog_b.y * (1.0f - exp(-min(_748_fa_fog_b.w * _11361, 80.0f)))) / _748_fa_fog_b.w;\n                }\n                bool _11430 = _11366 <= 0.0f;\n                bool _11437;\n                if (!_11430)\n                {\n                    _11437 = _748_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11437 = _11430;\n                }\n                float _11438;\n                if (_11437)\n                {\n                    _11438 = _748_fa_fog_b.y * _11366;\n                }\n                else\n                {\n                    _11438 = (_748_fa_fog_b.y * (1.0f - exp(-min(_748_fa_fog_b.w * _11366, 80.0f)))) / _748_fa_fog_b.w;\n                }\n                float _11465;\n                if (abs(_11356) < 0.001000000047497451305389404296875f)\n                {\n                    _11465 = _11377;\n                }\n                else\n                {\n                    _11465 = (_11438 - _11405) / _11356;\n                }\n                tau += (_11287 * max(_11465, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_748_fa_retro.w > 0.5f)\n            {\n                f = clamp((_11275 - _748_fa_retro_b.x) / max(_748_fa_retro_b.y - _748_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _748_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    float _11513 = fa_tr_blend;\n    float _11516 = max(_11513, min(fa_water_see, 0.980000019073486328125f));\n    fa_tr_blend = _11516;\n    if (_11516 > 0.0f)\n    {\n        float _11522 = 1.0f - fa_tr_blend;\n        result /= _11522.xxx;\n        _11583 *= _11522;\n    }\n    if (_748_fa_retro.x > 0.0f)\n    {\n        float3 param_83 = result;\n        float3 _11539 = fa_retro_depth(param_83);\n        result = _11539;\n    }\n    fa_frag_color = float4(result, _11583);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_748",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2442",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8649",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_748",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2442",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8649",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_748",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2442",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8649",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_748",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2442",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8649",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _153_boost : packoffset(c0);\n    float _153_fa_pad0 : packoffset(c0.y);\n    float _153_fa_pad1 : packoffset(c0.z);\n    float _153_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _239_fa_camera_pos : packoffset(c0);\n    float4 _239_fa_ambient : packoffset(c1);\n    float4 _239_fa_base_color : packoffset(c2);\n    float4 _239_fa_emissive : packoffset(c3);\n    float4 _239_fa_model_emissive : packoffset(c4);\n    float4 _239_fa_pbr : packoffset(c5);\n    float4 _239_fa_maps : packoffset(c6);\n    float4 _239_fa_fog : packoffset(c7);\n    float4 _239_fa_fog_b : packoffset(c8);\n    float4 _239_fa_fog_c : packoffset(c9);\n    float4 _239_fa_counts : packoffset(c10);\n    float4 _239_fa_env_sky : packoffset(c11);\n    float4 _239_fa_env_horizon : packoffset(c12);\n    float4 _239_fa_time : packoffset(c13);\n    float4 _239_fa_cl_vpx : packoffset(c14);\n    float4 _239_fa_cl_vpy : packoffset(c15);\n    float4 _239_fa_cl_vpw : packoffset(c16);\n    float4 _239_fa_cl_fwd : packoffset(c17);\n    float4 _239_fa_cl_grid : packoffset(c18);\n    float4 _239_fa_cl_info : packoffset(c19);\n    float4 _239_fa_layers_a : packoffset(c20);\n    float4 _239_fa_layers_b : packoffset(c21);\n    float4 _239_fa_layers_c : packoffset(c22);\n    float4 _239_fa_layers_d : packoffset(c23);\n    float4 _239_fa_ct_a : packoffset(c24);\n    float4 _239_fa_ct_b : packoffset(c25);\n    float4 _239_fa_ct_vpx : packoffset(c26);\n    float4 _239_fa_ct_vpy : packoffset(c27);\n    float4 _239_fa_ct_vpw : packoffset(c28);\n    float4 _239_fa_ct_fwd : packoffset(c29);\n    float4 _239_fa_tr_a : packoffset(c30);\n    float4 _239_fa_tr_b : packoffset(c31);\n    float4 _239_fa_probe_sh[9] : packoffset(c32);\n    float4 _239_fa_atlas : packoffset(c41);\n    float4 _239_fa_rpa_tile : packoffset(c42);\n    float4 _239_fa_rpa_pos : packoffset(c43);\n    float4 _239_fa_rpa_bx : packoffset(c44);\n    float4 _239_fa_rpa_by : packoffset(c45);\n    float4 _239_fa_rpa_bz : packoffset(c46);\n    float4 _239_fa_rpb_tile : packoffset(c47);\n    float4 _239_fa_rpb_pos : packoffset(c48);\n    float4 _239_fa_rpb_bx : packoffset(c49);\n    float4 _239_fa_rpb_by : packoffset(c50);\n    float4 _239_fa_rpb_bz : packoffset(c51);\n    float4 _239_fa_gi : packoffset(c52);\n    float4 _239_fa_gi_px : packoffset(c53);\n    float4 _239_fa_retro : packoffset(c54);\n    float4 _239_fa_retro_b : packoffset(c55);\n    float4 _239_fa_layers_e : packoffset(c56);\n    float4 _239_fa_layers_f : packoffset(c57);\n    float4 _239_fa_leaf_a : packoffset(c58);\n    float4 _239_fa_leaf_b : packoffset(c59);\n    float4 _239_fa_weather : packoffset(c60);\n    float4 _239_fa_weather2 : packoffset(c61);\n    float4 _239_fa_weather3 : packoffset(c62);\n    float4 _239_fa_weather4 : packoffset(c63);\n    float4 _239_fa_camera_pos_r : packoffset(c64);\n    float4 _239_fa_stereo_px : packoffset(c65);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float fa_pre_depth : TEXCOORD7;\n    float3 fa_pre_r0 : TEXCOORD8;\n    float3 fa_pre_r1 : TEXCOORD9;\n    float3 fa_pre_r2 : TEXCOORD10;\n    float3 fa_vel_cur : TEXCOORD11;\n    float3 fa_vel_prev : TEXCOORD12;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_water_see;\nstatic float fa_footprint;\nstatic float raise;\nstatic float4 tint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _244;\n    if (_239_fa_retro_b.z > 0.5f)\n    {\n        _244 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _244 = uv;\n    }\n    return _244;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _222 = fa_linear_to_srgb(param);\n        c = _222;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _231 = fa_srgb_to_linear(param_1);\n            c = _231;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _75;\n    if (i.front_facing)\n    {\n        _75 = i.world_normal;\n    }\n    else\n    {\n        _75 = -i.world_normal;\n    }\n    float3 _99 = normalize(i.world_tangent.xyz - (_75 * dot(_75, i.world_tangent.xyz)));\n    float3 _127 = normalize(((_99 * m.x) + ((cross(_75, _99) * i.world_tangent.w) * m.y)) + (_75 * m.z));\n    float3 _130;\n    if (i.front_facing)\n    {\n        _130 = _127;\n    }\n    else\n    {\n        _130 = -_127;\n    }\n    return _130;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _239_fa_env_horizon.w);\n    float param = _239_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _296 = fa_tex_fix(param_2, param_3);\n    float4 _1007 = base_t;\n    _1007.x = _296.x;\n    _1007.y = _296.y;\n    _1007.z = _296.z;\n    base_t = _1007;\n    float4 _312 = (_1007 * _239_fa_base_color) * i.vertex_color;\n    float3 _950 = i.world_normal;\n    float2 _973 = 0.0f.xx;\n    if (_239_fa_maps.z > 0.5f)\n    {\n        float param_4 = _239_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _239_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _350 = fa_tex_fix(param_6, param_7);\n        float3 m = (_350 * 2.0f) - 1.0f.xxx;\n        bool _358 = _239_fa_layers_f.w > 0.5f;\n        bool _365;\n        if (_358)\n        {\n            _365 = _239_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _365 = _358;\n        }\n        if (_365)\n        {\n            _973 = m.xy;\n        }\n        else\n        {\n            float3 _374 = m;\n            float2 _376 = _374.xy * _239_fa_maps.x;\n            float3 _1015 = _374;\n            _1015.x = _376.x;\n            _1015.y = _376.y;\n            m = _1015;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1015;\n            _950 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _239_fa_env_horizon.w);\n    float param_10 = _239_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _407 = fa_tex_fix(param_12, param_13);\n    float4 _1018 = mrt;\n    _1018.x = _407.x;\n    _1018.y = _407.y;\n    _1018.z = _407.z;\n    mrt = _1018;\n    float4 _439 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _239_fa_env_horizon.w);\n    float param_14 = _239_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _439.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _451 = fa_tex_fix(param_16, param_17);\n    float param_18 = _239_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _239_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _483 = fa_tex_fix(param_20, param_21);\n    float _955 = _239_fa_layers_a.x;\n    float _956 = _239_fa_layers_a.y;\n    float _959 = _239_fa_layers_a.z;\n    float _958 = _239_fa_layers_b.w;\n    float _961 = _239_fa_layers_c.x;\n    if (_239_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_239_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _955 *= _451.y;\n            _956 *= _451.z;\n            _958 *= _439.w;\n        }\n        if (_239_fa_layers_c.z > 1.5f)\n        {\n            _959 *= mrt.x;\n            _961 *= mrt.w;\n        }\n    }\n    Surface _1000 = { _312.xyz, _312.w, _950, clamp(_239_fa_pbr.x * _407.z, 0.0f, 1.0f), clamp(_239_fa_pbr.y * _407.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_239_fa_maps.y * (_451.x - 1.0f)), _239_fa_emissive.xyz + (_239_fa_model_emissive.xyz * _483), _955, _956, _239_fa_layers_b.xyz, _958, _959, _239_fa_layers_a.w, _961, _239_fa_layers_c.y, _239_fa_layers_d.xyz, _239_fa_tr_a.x, _239_fa_tr_a.y, _239_fa_tr_b.xyz, _239_fa_tr_a.z, _239_fa_layers_e.x, _239_fa_layers_e.y, _239_fa_layers_e.z, _239_fa_layers_f.xyz, _239_fa_layers_e.w, _973 };\n    return _1000;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * _153_boost);\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _821 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _821 = -_821;\n    }\n    float2 param = fa_uv;\n    float2 _653 = fa_retro_uv(param);\n    bool _661 = _239_fa_stereo_px.x > 0.0f;\n    bool _669;\n    if (_661)\n    {\n        _669 = gl_FragCoord.x >= _239_fa_stereo_px.x;\n    }\n    else\n    {\n        _669 = _661;\n    }\n    float4 _670;\n    if (_669)\n    {\n        _670 = _239_fa_camera_pos_r;\n    }\n    else\n    {\n        _670 = _239_fa_camera_pos;\n    }\n    float3 _683 = normalize(_670.xyz - fa_world_pos);\n    SurfaceInput _834 = { fa_world_pos, _821, fa_world_tangent, _653, fa_vertex_color, _683, gl_FrontFacing };\n    SurfaceInput param_1 = _834;\n    SurfaceInput _842 = { fa_world_pos, _821, fa_world_tangent, _653, fa_vertex_color, _683, gl_FrontFacing };\n    SurfaceInput param_2 = _842;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _698 = normalize(param_3.normal);\n    float3 _713 = normalize(float3(dot(fa_pre_r0, _698), dot(fa_pre_r1, _698), dot(fa_pre_r2, _698)));\n    float _725 = _713.z;\n    float2 e = _713.xy / ((abs(_713.x) + abs(_713.y)) + abs(_725)).xx;\n    if (_725 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _768 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _775;\n    if (_768)\n    {\n        _775 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _775 = _768;\n    }\n    if (_775)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_153",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_239",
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
            "inst_name": "_153",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_239",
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
            "inst_name": "_153",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_239",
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
            "inst_name": "_153",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_239",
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
