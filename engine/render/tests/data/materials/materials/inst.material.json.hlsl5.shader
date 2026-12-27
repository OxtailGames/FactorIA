{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "1c73ed6f6adb19679bdf3914e9ccddce43b4517c51932d1154c754f8b234ef93",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6530[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _854_fa_camera_pos : packoffset(c0);\n    float4 _854_fa_ambient : packoffset(c1);\n    float4 _854_fa_base_color : packoffset(c2);\n    float4 _854_fa_emissive : packoffset(c3);\n    float4 _854_fa_model_emissive : packoffset(c4);\n    float4 _854_fa_pbr : packoffset(c5);\n    float4 _854_fa_maps : packoffset(c6);\n    float4 _854_fa_fog : packoffset(c7);\n    float4 _854_fa_fog_b : packoffset(c8);\n    float4 _854_fa_fog_c : packoffset(c9);\n    float4 _854_fa_counts : packoffset(c10);\n    float4 _854_fa_env_sky : packoffset(c11);\n    float4 _854_fa_env_horizon : packoffset(c12);\n    float4 _854_fa_time : packoffset(c13);\n    float4 _854_fa_cl_vpx : packoffset(c14);\n    float4 _854_fa_cl_vpy : packoffset(c15);\n    float4 _854_fa_cl_vpw : packoffset(c16);\n    float4 _854_fa_cl_fwd : packoffset(c17);\n    float4 _854_fa_cl_grid : packoffset(c18);\n    float4 _854_fa_cl_info : packoffset(c19);\n    float4 _854_fa_layers_a : packoffset(c20);\n    float4 _854_fa_layers_b : packoffset(c21);\n    float4 _854_fa_layers_c : packoffset(c22);\n    float4 _854_fa_layers_d : packoffset(c23);\n    float4 _854_fa_ct_a : packoffset(c24);\n    float4 _854_fa_ct_b : packoffset(c25);\n    float4 _854_fa_ct_vpx : packoffset(c26);\n    float4 _854_fa_ct_vpy : packoffset(c27);\n    float4 _854_fa_ct_vpw : packoffset(c28);\n    float4 _854_fa_ct_fwd : packoffset(c29);\n    float4 _854_fa_tr_a : packoffset(c30);\n    float4 _854_fa_tr_b : packoffset(c31);\n    float4 _854_fa_probe_sh[9] : packoffset(c32);\n    float4 _854_fa_atlas : packoffset(c41);\n    float4 _854_fa_rpa_tile : packoffset(c42);\n    float4 _854_fa_rpa_pos : packoffset(c43);\n    float4 _854_fa_rpa_bx : packoffset(c44);\n    float4 _854_fa_rpa_by : packoffset(c45);\n    float4 _854_fa_rpa_bz : packoffset(c46);\n    float4 _854_fa_rpb_tile : packoffset(c47);\n    float4 _854_fa_rpb_pos : packoffset(c48);\n    float4 _854_fa_rpb_bx : packoffset(c49);\n    float4 _854_fa_rpb_by : packoffset(c50);\n    float4 _854_fa_rpb_bz : packoffset(c51);\n    float4 _854_fa_gi : packoffset(c52);\n    float4 _854_fa_gi_px : packoffset(c53);\n    float4 _854_fa_retro : packoffset(c54);\n    float4 _854_fa_retro_b : packoffset(c55);\n    float4 _854_fa_layers_e : packoffset(c56);\n    float4 _854_fa_layers_f : packoffset(c57);\n    float4 _854_fa_leaf_a : packoffset(c58);\n    float4 _854_fa_leaf_b : packoffset(c59);\n    float4 _854_fa_weather : packoffset(c60);\n    float4 _854_fa_weather2 : packoffset(c61);\n    float4 _854_fa_weather3 : packoffset(c62);\n    float4 _854_fa_weather4 : packoffset(c63);\n    float4 _854_fa_camera_pos_r : packoffset(c64);\n    float4 _854_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2553_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2553_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2553_fa_shadow_info[4] : packoffset(c20);\n    float4 _2553_fa_shadow_split : packoffset(c24);\n    float4 _2553_fa_shadow_cfg : packoffset(c25);\n    float4 _2553_fa_shadow_bias : packoffset(c26);\n    float4 _2553_fa_shadow_eye : packoffset(c27);\n    float4 _2553_fa_shadow_fwd : packoffset(c28);\n    float4 _2553_fa_shadow_lcfg : packoffset(c29);\n    float4 _2553_fa_vsm_win[12] : packoffset(c30);\n    float4 _2553_fa_vsm_ax : packoffset(c42);\n    float4 _2553_fa_vsm_ay : packoffset(c43);\n    float4 _2553_fa_vsm_az : packoffset(c44);\n    float4 _2553_fa_vsm_sel : packoffset(c45);\n    float4 _2553_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _9714_boost : packoffset(c0);\n    float _9714_fa_pad0 : packoffset(c0.y);\n    float _9714_fa_pad1 : packoffset(c0.z);\n    float _9714_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float3 fa_lm : TEXCOORD7;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\nstatic float raise;\nstatic float4 tint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _9782;\n    if (_854_fa_retro_b.z > 0.5f)\n    {\n        _9782 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9782 = uv;\n    }\n    return _9782;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1815 = _854_fa_cl_info.x < 0.0f;\n    bool _1822;\n    if (!_1815)\n    {\n        _1822 = _854_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1822 = _1815;\n    }\n    bool _1830;\n    if (!_1822)\n    {\n        _1830 = _854_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1830 = _1822;\n    }\n    bool _1837;\n    if (!_1830)\n    {\n        _1837 = _854_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1837 = _1830;\n    }\n    bool _1844;\n    if (!_1837)\n    {\n        _1844 = _854_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1844 = _1837;\n    }\n    if (_1844)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1854 = float4(world_pos, 1.0f);\n    float _1860 = dot(_854_fa_cl_vpw, _1854);\n    if (!(_1860 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1882 = float2(dot(_854_fa_cl_vpx, _1854), dot(_854_fa_cl_vpy, _1854)) / _1860.xx;\n    int _1886 = int(_854_fa_cl_grid.x);\n    int _1890 = int(_854_fa_cl_grid.y);\n    int param = (int(_854_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_854_fa_cl_fwd.xyz, world_pos) + _854_fa_cl_fwd.w, _854_fa_cl_grid.w) / _854_fa_cl_grid.w) * _854_fa_cl_grid.z)), 0, int(_854_fa_cl_info.y) - 1) * _1890) + clamp(int(floor(((_1882.y * 0.5f) + 0.5f) * _854_fa_cl_grid.y)), 0, _1890 - 1)) * _1886)) + clamp(int(floor(((_1882.x * 0.5f) + 0.5f) * _854_fa_cl_grid.x)), 0, _1886 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1966 = fa_cluster_texel(param);\n    return int2(int(_1966.x), int(_1966.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _8472 = dot(_854_fa_ct_fwd.xyz, world_pos) + _854_fa_ct_fwd.w;\n    float _8475 = fwidth(_8472);\n    bool _8478 = _854_fa_ct_b.y > 0.5f;\n    bool _8485;\n    if (!_8478)\n    {\n        _8485 = _854_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _8485 = _8478;\n    }\n    if (_8485)\n    {\n        fa_rt_slope = min(1.5f * _8475, 0.100000001490116119384765625f * _8472);\n    }\n    fa_cl_ndir = int(_854_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8500 = fa_cluster_lookup(param);\n    fa_cl_slot = _8500.x;\n    fa_cl_local = _8500.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _9766 = fa_linear_to_srgb(param);\n        c = _9766;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _9774 = fa_srgb_to_linear(param_1);\n            c = _9774;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _662;\n    if (i.front_facing)\n    {\n        _662 = i.world_normal;\n    }\n    else\n    {\n        _662 = -i.world_normal;\n    }\n    float3 _686 = normalize(i.world_tangent.xyz - (_662 * dot(_662, i.world_tangent.xyz)));\n    float3 _713 = normalize(((_686 * m.x) + ((cross(_662, _686) * i.world_tangent.w) * m.y)) + (_662 * m.z));\n    float3 _716;\n    if (i.front_facing)\n    {\n        _716 = _713;\n    }\n    else\n    {\n        _716 = -_713;\n    }\n    return _716;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _854_fa_env_horizon.w);\n    float param = _854_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _9928 = fa_tex_fix(param_2, param_3);\n    float4 _13431 = base_t;\n    _13431.x = _9928.x;\n    _13431.y = _9928.y;\n    _13431.z = _9928.z;\n    base_t = _13431;\n    float4 _9942 = (_13431 * _854_fa_base_color) * i.vertex_color;\n    float3 _13104 = i.world_normal;\n    float2 _13127 = 0.0f.xx;\n    if (_854_fa_maps.z > 0.5f)\n    {\n        float param_4 = _854_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _854_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _9977 = fa_tex_fix(param_6, param_7);\n        float3 m = (_9977 * 2.0f) - 1.0f.xxx;\n        bool _9984 = _854_fa_layers_f.w > 0.5f;\n        bool _9991;\n        if (_9984)\n        {\n            _9991 = _854_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _9991 = _9984;\n        }\n        if (_9991)\n        {\n            _13127 = m.xy;\n        }\n        else\n        {\n            float3 _10000 = m;\n            float2 _10002 = _10000.xy * _854_fa_maps.x;\n            float3 _13439 = _10000;\n            _13439.x = _10002.x;\n            _13439.y = _10002.y;\n            m = _13439;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _13439;\n            _13104 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _854_fa_env_horizon.w);\n    float param_10 = _854_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _10032 = fa_tex_fix(param_12, param_13);\n    float4 _13442 = mrt;\n    _13442.x = _10032.x;\n    _13442.y = _10032.y;\n    _13442.z = _10032.z;\n    mrt = _13442;\n    float4 _10062 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _854_fa_env_horizon.w);\n    float param_14 = _854_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _10062.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _10073 = fa_tex_fix(param_16, param_17);\n    float param_18 = _854_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _854_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _10105 = fa_tex_fix(param_20, param_21);\n    float _13109 = _854_fa_layers_a.x;\n    float _13110 = _854_fa_layers_a.y;\n    float _13113 = _854_fa_layers_a.z;\n    float _13112 = _854_fa_layers_b.w;\n    float _13115 = _854_fa_layers_c.x;\n    if (_854_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_854_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _13109 *= _10073.y;\n            _13110 *= _10073.z;\n            _13112 *= _10062.w;\n        }\n        if (_854_fa_layers_c.z > 1.5f)\n        {\n            _13113 *= mrt.x;\n            _13115 *= mrt.w;\n        }\n    }\n    Surface _13154 = { _9942.xyz, _9942.w, _13104, clamp(_854_fa_pbr.x * _10032.z, 0.0f, 1.0f), clamp(_854_fa_pbr.y * _10032.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_854_fa_maps.y * (_10073.x - 1.0f)), _854_fa_emissive.xyz + (_854_fa_model_emissive.xyz * _10105), _13109, _13110, _854_fa_layers_b.xyz, _13112, _13113, _854_fa_layers_a.w, _13115, _854_fa_layers_c.y, _854_fa_layers_d.xyz, _854_fa_tr_a.x, _854_fa_tr_a.y, _854_fa_tr_b.xyz, _854_fa_tr_a.z, _854_fa_layers_e.x, _854_fa_layers_e.y, _854_fa_layers_e.z, _854_fa_layers_f.xyz, _854_fa_layers_e.w, _13127 };\n    return _13154;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * _9714_boost);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2046 = rect.zw - rect.xy;\n    float2 _2050 = _2046 * atlas;\n    float2 _2054 = ddx * _2050;\n    float2 _2058 = ddy * _2050;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2046), clamp(0.5f * log2(max(max(dot(_2054, _2054), dot(_2058, _2058)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2091 = _854_fa_counts.y < 0.5f;\n    bool _2098;\n    if (!_2091)\n    {\n        _2098 = _854_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2098 = _2091;\n    }\n    if (_2098)\n    {\n        return;\n    }\n    float3 _2104 = ddx(world_pos);\n    float3 _2107 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2111 = fa_cluster_texel(param);\n    int _2115 = int(_2111.w);\n    if (_2115 < 1)\n    {\n        return;\n    }\n    int _2125 = int(_854_fa_counts.y + 0.5f);\n    int param_1 = _2125;\n    float4 _2129 = fa_light_texel(param_1);\n    float2 _2132 = _2129.yz;\n    int _2136 = int(_2129.w);\n    int param_2 = _2125 + 1;\n    float4 _2141 = fa_light_texel(param_2);\n    float _2142 = _2141.x;\n    int _2148 = int(_854_fa_counts.w + 0.5f) - 1;\n    int _2152 = int(_2111.z);\n    float3 _2417;\n    for (int k = 0; k < _2115; k++)\n    {\n        int _2165 = _2152 + k;\n        int param_3 = _2136 + (_2165 >> 2);\n        int _2182 = (_2125 + 2) + (int(fa_light_texel(param_3)[_2165 & 3]) * 7);\n        int param_4 = _2182 + 6;\n        float4 _2187 = fa_light_texel(param_4);\n        if (((int(_2187.w + 0.5f) >> _2148) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2182;\n        float4 _2202 = fa_light_texel(param_5);\n        int param_6 = _2182 + 1;\n        float4 _2207 = fa_light_texel(param_6);\n        int param_7 = _2182 + 2;\n        float4 _2212 = fa_light_texel(param_7);\n        float3 _2215 = _2202.xyz;\n        float _2220 = dot(_2215, world_pos) + _2202.w;\n        float3 _2222 = _2207.xyz;\n        float _2227 = dot(_2222, world_pos) + _2207.w;\n        float3 _2229 = _2212.xyz;\n        float _2234 = dot(_2229, world_pos) + _2212.w;\n        bool _2239 = abs(_2220) > 0.5f;\n        bool _2247;\n        if (!_2239)\n        {\n            _2247 = abs(_2227) > 0.5f;\n        }\n        else\n        {\n            _2247 = _2239;\n        }\n        bool _2255;\n        if (!_2247)\n        {\n            _2255 = abs(_2234) > 0.5f;\n        }\n        else\n        {\n            _2255 = _2247;\n        }\n        if (_2255)\n        {\n            continue;\n        }\n        float _2270 = clamp(dot(geo_normal, normalize(_2229)) * _2187.z, 0.0f, 1.0f);\n        if (_2270 <= 0.0f)\n        {\n            continue;\n        }\n        float _2290 = (clamp((0.5f - abs(_2234)) * 10.0f, 0.0f, 1.0f) * _2270) * _2187.x;\n        float2 _2298 = float2(_2220 + 0.5f, 0.5f - _2227);\n        float2 _2308 = float2(dot(_2215, _2104), dot(_2222, _2104));\n        float2 _2318 = float2(dot(_2215, _2107), dot(_2222, _2107));\n        int param_8 = _2182 + 5;\n        float4 _2323 = fa_light_texel(param_8);\n        int param_9 = _2182 + 3;\n        float4 _2328 = fa_light_texel(param_9);\n        int param_10 = _2182 + 4;\n        float4 _2333 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2323.xyz;\n        bool _2343 = _2328.z > _2328.x;\n        if (_2343)\n        {\n            float4 param_11 = _2328;\n            float2 param_12 = _2298;\n            float2 param_13 = _2132;\n            float2 param_14 = _2308;\n            float2 param_15 = _2318;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2142 > 0.5f) && (_2142 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2369 = fa_dc_to_linear(param_16);\n                float4 _13205 = tx;\n                _13205.x = _2369.x;\n                _13205.y = _2369.y;\n                _13205.z = _2369.z;\n                tx = _13205;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2290 * tex_a) * _2323.w, 0.0f, 1.0f).xxx);\n        if (_2333.z > _2333.x)\n        {\n            float4 param_17 = _2333;\n            float2 param_18 = _2298;\n            float2 param_19 = _2132;\n            float2 param_20 = _2308;\n            float2 param_21 = _2318;\n            float4 _2413 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2142 > 1.5f)\n            {\n                float3 param_22 = _2413.xyz;\n                float3 _2423 = fa_dc_to_srgb(param_22);\n                _2417 = _2423;\n            }\n            else\n            {\n                _2417 = _2413.xyz;\n            }\n            float3 _2432 = (_2417 * 2.0f) - 1.0f.xxx;\n            float2 _2437 = _2432.xy * _2187.y;\n            float3 _2459 = (normalize(_2215) * _2437.x) + (normalize(_2222) * _2437.y);\n            float3 _2462 = normalize(normal);\n            normal = normalize(lerp(_2462, normalize((_2462 * max(_2432.z, 0.0500000007450580596923828125f)) + (_2459 - (_2462 * dot(_2462, _2459)))), clamp(_2290 * (_2343 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _10434 = ix < org.x;\n    bool _10443;\n    if (!_10434)\n    {\n        _10443 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10443 = _10434;\n    }\n    bool _10451;\n    if (!_10443)\n    {\n        _10451 = iz < org.y;\n    }\n    else\n    {\n        _10451 = _10443;\n    }\n    bool _10460;\n    if (!_10451)\n    {\n        _10460 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10460 = _10451;\n    }\n    if (_10460)\n    {\n        return 0.0f;\n    }\n    int _10470 = ((ix & 31) * 32) + (iz & 31);\n    int _10475 = base + (_10470 >> 2);\n    float4 _10486 = fa_light_tex.Load(int3(int2(_10475 & 1023, _10475 >> 10), 0));\n    int _10489 = _10470 & 3;\n    float _10493;\n    if (_10489 == 0)\n    {\n        _10493 = _10486.x;\n    }\n    else\n    {\n        float _10501;\n        if (_10489 == 1)\n        {\n            _10501 = _10486.y;\n        }\n        else\n        {\n            float _10509;\n            if (_10489 == 2)\n            {\n                _10509 = _10486.z;\n            }\n            else\n            {\n                _10509 = _10486.w;\n            }\n            _10501 = _10509;\n        }\n        _10493 = _10501;\n    }\n    return float(y < (_10493 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_854_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _10539 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _10544 = _10539.xz - 0.5f.xx;\n    float2 _10547 = floor(_10544);\n    float2 _10551 = _10544 - _10547;\n    int _10555 = int(_10547.x);\n    int _10559 = int(_10547.y);\n    int _10563 = int(_854_fa_weather3.x);\n    int2 _10571 = int2(int(_854_fa_weather3.y), int(_854_fa_weather3.z));\n    int param = _10555;\n    int param_1 = _10559;\n    float _10579 = _10539.y;\n    float param_2 = _10579;\n    int param_3 = _10563;\n    int2 param_4 = _10571;\n    int _10587 = _10555 + 1;\n    int param_5 = _10587;\n    int param_6 = _10559;\n    float param_7 = _10579;\n    int param_8 = _10563;\n    int2 param_9 = _10571;\n    int _10601 = _10559 + 1;\n    int param_10 = _10555;\n    int param_11 = _10601;\n    float param_12 = _10579;\n    int param_13 = _10563;\n    int2 param_14 = _10571;\n    int param_15 = _10587;\n    int param_16 = _10601;\n    float param_17 = _10579;\n    int param_18 = _10563;\n    int2 param_19 = _10571;\n    float _10631 = _10551.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _10631), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _10631), _10551.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _854_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _10221 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _10231 = _10221 + dot(_10221, _10221.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_10231.x + _10231.y) * _10231.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _10245 = floor(p);\n    float2 _10248 = frac(p);\n    float2 _10256 = (_10248 * _10248) * (3.0f.xx - (_10248 * 2.0f));\n    float2 _10261 = mod(_10245, period.xx);\n    float2 _10268 = mod(_10245 + 1.0f.xx, period.xx);\n    float2 param = _10261;\n    float2 param_1 = float2(_10268.x, _10261.y);\n    float _10280 = _10256.x;\n    float2 param_2 = float2(_10261.x, _10268.y);\n    float2 param_3 = _10268;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _10280), lerp(fa_hash21(param_2), fa_hash21(param_3), _10280), _10256.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _10323 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_10323 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _10331 = xz * 3.0f;\n    float2 _10337 = mod(floor(_10331), 3840.0f.xx);\n    float2 param = _10337 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _10355 = frac(_10331) - 0.5f.xx;\n    float2 param_1 = _10337 + 3.0f.xx;\n    float2 param_2 = _10337 + 29.0f.xx;\n    float2 _10373 = _10355 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _10337 + 17.0f.xx;\n    float _10385 = frac((_854_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _10388 = length(_10373);\n    float _10393 = _10388 - (_10385 * 0.3499999940395355224609375f);\n    return (_10373 / max(_10388, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_10393 * 70.0f) * (((1.0f - _10385) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_10393)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_10355.x), abs(_10355.y))))) * _10323);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _10647 = clamp(_854_fa_weather.x, 0.0f, 1.0f);\n    float wet = _10647;\n    float _10651 = clamp(_854_fa_weather.y, 0.0f, 1.0f);\n    float snow = _10651;\n    float _10655 = clamp(_854_fa_weather.w, 0.0f, 1.0f);\n    float pud = _10655;\n    if (((_10647 <= 0.0f) && (_10651 <= 0.0f)) && (_10655 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _10673 = 1.0f - fa_shelter(param);\n    float _10675 = wet;\n    float _10676 = _10675 * _10673;\n    wet = _10676;\n    float _10678 = snow;\n    float _10679 = _10678 * _10673;\n    snow = _10679;\n    float _10681 = pud;\n    float _10682 = _10681 * _10673;\n    pud = _10682;\n    if (((_10676 <= 0.0f) && (_10679 <= 0.0f)) && (_10682 <= 0.0f))\n    {\n        return;\n    }\n    float3 _10697 = s.normal;\n    float _10701 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_10697).y);\n    float _10704 = s.metallic;\n    float _10706 = 1.0f - clamp(_10704, 0.0f, 1.0f);\n    float _10710 = 1.0f - _10701;\n    float _10711 = wet * _10710;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _10711) * _10706));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _10711);\n    float _10734 = (0.300000011920928955078125f * _10711) * _10706;\n    if (_10734 > s.clearcoat)\n    {\n        s.clearcoat = _10734;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _10747;\n    if (pud > 0.0f)\n    {\n        _10747 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _10747 = 0.0f;\n    }\n    if (_10747 > 0.0f)\n    {\n        float2 _10765 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _10765 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_10765 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _10798 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _10747) * _10710;\n        if (_10798 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _10798.xxx);\n            float _10813 = clamp(_854_fa_weather2.x, 0.0f, 1.0f);\n            if (_10813 > 0.0f)\n            {\n                float2 param_5 = _10765;\n                float param_6 = _10813;\n                float param_7 = fa_footprint;\n                float2 _10825 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_10825.x, 0.0f, _10825.y) * _10798);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _10798));\n            s.metallic *= (1.0f - _10798);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _10798);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _10798);\n            s.clearcoat = max(s.clearcoat, _10798);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_854_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_10701 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _10710;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _10701);\n    s.clearcoat *= _10710;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6455 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6463 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6466 = int(_6455);\n    int _6469 = int(_6463);\n    float _6479 = _6463 - float(_6469);\n    int _6534 = (_6466 * 9) + _6469;\n    int _6554 = ((_6466 + 1) * 9) + _6469;\n    return lerp(lerp(_6530[_6534], _6530[_6534 + 1], _6479), lerp(_6530[_6554], _6530[_6554 + 1], _6479), _6455 - float(_6466));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _13013 = false;\n    float _13014 = 1.0f;\n    float _13015 = 1.0f;\n    float _13016 = 1.0f;\n    float _13017 = 0.0f;\n    float _13018 = 0.0f;\n    float _13019 = 0.0f;\n    float _13020 = 0.0f;\n    float _13022 = 1.0f;\n    bool _13023 = false;\n    float3 _13024 = 0.0f.xxx;\n    float _13025 = 1.0f;\n    float _13026 = 1.0f;\n    float _13027 = 1.0f;\n    float _13028 = 0.0f;\n    float _13029 = 0.0f;\n    float3 _13030 = float3(1.0f, 0.0f, 0.0f);\n    float3 _13031 = float3(0.0f, 0.0f, 1.0f);\n    float _13032 = 1.0f;\n    float _13033 = 1.0f;\n    bool _13034 = false;\n    float _13035 = 0.0f;\n    float3 _13036 = float3(1.0f, 0.0f, 0.0f);\n    float _13037 = 0.0f;\n    float _13038 = 0.0f;\n    float3 _13039 = 1.0f.xxx;\n    float _13040 = 0.0f;\n    float _6613 = clamp(s.specular, 0.0f, 1.0f);\n    float _6617 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6622 = (_6613 != 1.0f) || (_6617 != 1.5f);\n    bool _6630;\n    if (!_6622)\n    {\n        _6630 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6630 = _6622;\n    }\n    if (_6630)\n    {\n        float _6638 = (_6617 - 1.0f) / (_6617 + 1.0f);\n        f0 = lerp(min((_6638 * _6638).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6613, s.albedo, metallic.xxx);\n        _13014 = lerp(_6613, 1.0f, metallic);\n        _13013 = true;\n    }\n    float _6665 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6665 > 0.0f)\n    {\n        float _6673 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _13017 = _6665;\n        _13018 = _6673;\n        float _6680 = _6673 * _6673;\n        _13019 = _6680;\n        _13020 = _6680 * _6680;\n        float _6692 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _13022 = _6692;\n        _13015 = 1.0f - (_6665 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6692, 0.0f, 1.0f), 5.0f))));\n        _13013 = true;\n    }\n    float3 _6711 = max(s.sheen_color, 0.0f.xxx);\n    float _6720 = max(_6711.x, max(_6711.y, _6711.z));\n    if (_6720 > 0.0f)\n    {\n        float _6728 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _13023 = true;\n        _13024 = _6711;\n        _13025 = _6728;\n        _13026 = _6728 * _6728;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6728;\n        float _6745 = fa_sheen_albedo(param, param_1);\n        _13028 = _6745;\n        _13027 = 1.0f - min(_6720 * _6745, 1.0f);\n        _13013 = true;\n    }\n    _13016 = _13015 * _13027;\n    float _6764 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6764 != 0.0f)\n    {\n        float3 _6779 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6779;\n        if (dot(_6779, _6779) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6791 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6791.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6791.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6791.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6795 = t;\n        float3 _6796 = normalize(_6795);\n        t = _6796;\n        float3 _6821 = normalize((_6796 * cos(s.anisotropy_rotation)) + ((cross(n, _6796) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _13030 = _6821;\n        _13031 = cross(n, _6821);\n        float _6831 = roughness * roughness;\n        float _6837 = lerp(_6831, 1.0f, _6764 * _6764);\n        bool _6839 = _6764 > 0.0f;\n        _13032 = _6839 ? _6837 : _6831;\n        _13033 = _6839 ? _6831 : _6837;\n        _13029 = _6764;\n        _13013 = true;\n    }\n    float _6856 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6856 > 0.0f)\n    {\n        float3 _6871 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6871;\n        if (dot(_6871, _6871) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6882 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6882.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6882.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6882.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6886 = t_1;\n        float3 _6887 = normalize(_6886);\n        t_1 = _6887;\n        float3 _6896 = cross(n, _6887) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _13036 = normalize((t_1 * s.hair_flow.x) + (_6896 * s.hair_flow.y));\n        }\n        else\n        {\n            _13036 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6896 * sin(s.anisotropy_rotation)));\n        }\n        _13034 = true;\n        _13035 = _6856;\n        _13037 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _13038 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _13039 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _13040 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6856;\n        _13013 = true;\n    }\n    FaLayers _13069 = { _13013, _13014, _13015, _13016, _13017, _13018, _13019, _13020, i.world_normal, _13022, _13023, _13024, _13025, _13026, _13027, _13028, _13029, _13030, _13031, _13032, _13033, _13034, _13035, _13036, _13037, _13038, _13039, _13040 };\n    return _13069;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5674_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5674_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_854_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5615 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5615;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_854_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6267 = (1.0f - _854_fa_rpa_tile.w) - _854_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6272 = _854_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6267 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6272)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _854_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6267;\n            }\n        }\n        else\n        {\n            amb = _854_fa_ambient.xyz * _6267;\n        }\n    }\n    bool _6322 = _854_fa_rpa_tile.w > 0.0f;\n    if (_6322)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _854_fa_rpa_tile.xy;\n            float param_4 = _854_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _854_fa_rpa_tile.w);\n        }\n    }\n    bool _6353 = _854_fa_rpb_tile.w > 0.0f;\n    if (_6353)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _854_fa_rpb_tile.xy;\n            float param_7 = _854_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _854_fa_rpb_tile.w);\n        }\n    }\n    if ((_6272 || _6322) || _6353)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5635 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5638 = _5635.x;\n    float _5640 = _5635.z;\n    float2 e = float2(_5638, _5640);\n    if (_5635.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5640)) * ((_5638 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5638)) * ((_5640 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _10913 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _10918 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _10923 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _10928 = fa_light_texel(param_3);\n    bool _10931 = _10928.z < 0.5f;\n    bool _10939;\n    if (!_10931)\n    {\n        _10939 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _10939 = _10931;\n    }\n    if (_10939)\n    {\n        return 0.0f.xxx;\n    }\n    float _10946 = max(_10913.w, 9.9999997473787516355514526367188e-05f);\n    float3 _10949 = _10918.xyz;\n    float3 _10953 = _10913.xyz;\n    float3 _10957 = (fa_world_pos - _10953) / _10946.xxx;\n    float3 _10966 = min(_10957 + 0.5f.xxx, (_10949 - 0.5f.xxx) - _10957);\n    float _10975 = min(_10966.x, min(_10966.y, _10966.z));\n    if (!(_10975 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _10990 = _10949 - 1.0f.xxx;\n    float3 _10991 = clamp(_10957, 0.0f.xxx, _10990);\n    float3 _10999 = min(floor(_10991), max(_10949 - 2.0f.xxx, 0.0f.xxx));\n    float3 _11003 = _10991 - _10999;\n    float3 _11014 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _10946));\n    int _11019 = int(_10923.y + 0.5f);\n    float _11024 = 0.3257350027561187744140625f * n.y;\n    float _11028 = 0.3257350027561187744140625f * n.z;\n    float _11032 = 0.3257350027561187744140625f * n.x;\n    float _11039 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _11046 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _11055 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _11062 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _11075 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _11082 = 8 + int(_10928.w);\n    float _11109;\n    float _11122;\n    float _11136;\n    for (int k = 0; k < _11082; k++)\n    {\n        float _11095 = float(k & 1);\n        float _11099 = float((k >> 1) & 1);\n        float _11103 = float((k >> 2) & 1);\n        if (_11095 > 0.5f)\n        {\n            _11109 = _11003.x;\n        }\n        else\n        {\n            _11109 = 1.0f - _11003.x;\n        }\n        if (_11099 > 0.5f)\n        {\n            _11122 = _11003.y;\n        }\n        else\n        {\n            _11122 = 1.0f - _11003.y;\n        }\n        if (_11103 > 0.5f)\n        {\n            _11136 = _11003.z;\n        }\n        else\n        {\n            _11136 = 1.0f - _11003.z;\n        }\n        float _11146 = (_11109 * _11122) * _11136;\n        if (!(_11146 > 0.0f))\n        {\n            continue;\n        }\n        float3 _11159 = min(_10999 + float3(_11095, _11099, _11103), _10990);\n        int _11179 = int(((_10923.x + _11159.x) + (_10918.x * (_11159.y + (_10918.y * _11159.z)))) + 0.5f);\n        float2 _11193 = float2(float(_11179 % _11019) * 10.0f, 1024.0f + (float(_11179 / _11019) * 11.0f));\n        float2 param_4 = _11193 + float2(9.5f, 10.5f);\n        float4 _11201 = fa_gi_fetch(param_4);\n        bool _11204 = _11201.y < 0.5f;\n        bool _11213;\n        if (!_11204)\n        {\n            _11213 = _11201.x > _10928.y;\n        }\n        else\n        {\n            _11213 = _11204;\n        }\n        if (_11213)\n        {\n            continue;\n        }\n        float3 _11225 = _11014 - (_10953 + (_11159 * _10946));\n        float _11228 = length(_11225);\n        float3 _11234 = _11225 / max(_11228, 9.9999997473787516355514526367188e-05f).xxx;\n        float _11244 = max(9.9999997473787516355514526367188e-05f, (dot(-_11234, n) + 1.0f) * 0.5f);\n        float w = _11146 * (_11244 * _11244);\n        float3 param_5 = _11234;\n        float2 param_6 = (_11193 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _11263 = fa_gi_fetch(param_6);\n        float _11270 = _11228 / max(_10923.z, 9.9999997473787516355514526367188e-05f);\n        float _11273 = _11263.x;\n        if (_11270 > _11273)\n        {\n            float _11286 = max(_11263.y - (_11273 * _11273), 0.0f);\n            float _11291 = _11270 - _11273;\n            float _11300 = _11286 / max(_11286 + (_11291 * _11291), 9.9999999600419720025001879548654e-13f);\n            w *= ((_11300 * _11300) * _11300);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _11193 + float2(0.5f, 10.5f);\n        float2 param_8 = _11193 + float2(1.5f, 10.5f);\n        float2 param_9 = _11193 + float2(2.5f, 10.5f);\n        float2 param_10 = _11193 + float2(3.5f, 10.5f);\n        float2 param_11 = _11193 + float2(4.5f, 10.5f);\n        float2 param_12 = _11193 + float2(5.5f, 10.5f);\n        float2 param_13 = _11193 + float2(6.5f, 10.5f);\n        float2 param_14 = _11193 + float2(7.5f, 10.5f);\n        float2 param_15 = _11193 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _11024)) + (fa_gi_fetch(param_9).xyz * _11028)) + (fa_gi_fetch(param_10).xyz * _11032)) + (fa_gi_fetch(param_11).xyz * _11039)) + (fa_gi_fetch(param_12).xyz * _11046)) + (fa_gi_fetch(param_13).xyz * _11055)) + (fa_gi_fetch(param_14).xyz * _11062)) + (fa_gi_fetch(param_15).xyz * _11075)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_10975 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _11424;\n    if (_854_fa_gi.z > 0.5f)\n    {\n        _11424 = _10928.x;\n    }\n    else\n    {\n        _11424 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_10923.w * _11424);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _11445 = _854_fa_stereo_px.x > 0.0f;\n    bool _11453;\n    if (_11445)\n    {\n        _11453 = gl_FragCoord.x >= _854_fa_stereo_px.x;\n    }\n    else\n    {\n        _11453 = _11445;\n    }\n    float4 _11454;\n    if (_11453)\n    {\n        _11454 = _854_fa_camera_pos_r;\n    }\n    else\n    {\n        _11454 = _854_fa_camera_pos;\n    }\n    float3 _11466 = normalize(_11454.xyz - fa_world_pos);\n    int _11471 = int(_854_fa_gi.x + 0.5f);\n    int _11476 = int(_854_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _11476) && (k < 8); k++)\n    {\n        int param = _11471 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _11466;\n        float3 _11501 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _11506 = param_3 * left;\n        acc += (_11501 * _11506);\n        left -= _11506;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_854_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _11535 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _11535;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_854_fa_gi_px.x > 0.5f)\n    {\n        float4 _11577 = float4(fa_world_pos, 1.0f);\n        float2 _11596 = float2(dot(_854_fa_ct_vpx, _11577), dot(_854_fa_ct_vpy, _11577)) / max(dot(_854_fa_ct_vpw, _11577), 9.9999997473787516355514526367188e-05f).xx;\n        float _11605;\n        if (_854_fa_ct_a.y > 0.5f)\n        {\n            _11605 = (_11596.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _11605 = 0.5f - (_11596.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_11596.x * 0.5f) + 0.5f, _11605) * _854_fa_ct_a.zw), int2(0, 0), int2(_854_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_854_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _854_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_854_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_854_fa_cl_info.x) + int(_854_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_854_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8443;\n    if (fa_lm.z > 0.5f)\n    {\n        _8443 = 0.0f;\n    }\n    else\n    {\n        _8443 = 1.0f - clamp(_854_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _8453 = _8443 < 1.0f;\n    bool _8459;\n    if (_8453)\n    {\n        int param = li;\n        _8459 = fa_light_baked(param);\n    }\n    else\n    {\n        _8459 = _8453;\n    }\n    return _8459 ? _8443 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _8714 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _8720;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _8720 = normalize(_8714);\n    }\n    else\n    {\n        _8720 = normalize(_8714 - world_pos);\n    }\n    float3 _8735;\n    if (dot(gn, _8720) < 0.0f)\n    {\n        _8735 = -gn;\n    }\n    else\n    {\n        _8735 = gn;\n    }\n    return _8735;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _922_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _922_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1041 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1054 = (c - (ru * hx)) - p;\n        float3 _1060 = ru * (2.0f * hx);\n        float _1066 = max(dot(_1060, _1060), 9.9999999392252902907785028219223e-09f);\n        float _1070 = dot(_1054, _1060);\n        float t = clamp((-_1070) / _1066, 0.0f, 1.0f);\n        if (_1041)\n        {\n            float _1085 = dot(r, _1060);\n            float _1091 = _1066 - (_1085 * _1085);\n            if (abs(_1091) > (9.9999997473787516355514526367188e-06f * _1066))\n            {\n                t = clamp(((dot(r, _1054) * _1085) - _1070) / _1091, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1054) + (_1060 * t);\n    }\n    float3 q = p;\n    float _1123 = dot(r, axis);\n    bool _1131;\n    if (_1041)\n    {\n        _1131 = abs(_1123) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1131 = _1041;\n    }\n    if (_1131)\n    {\n        float _1141 = dot(c - p, axis) / _1123;\n        if (_1141 > 0.0f)\n        {\n            q = p + (r * _1141);\n        }\n    }\n    float3 _1154 = q - c;\n    float2 xy = float2(dot(_1154, ru), dot(_1154, uu));\n    if (shape > 0.5f)\n    {\n        float _1169 = length(xy);\n        if (_1169 > hx)\n        {\n            xy *= (hx / _1169);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _728 = abs(d);\n    float _730 = _728.x;\n    float _732 = _728.y;\n    bool _733 = _730 >= _732;\n    bool _741;\n    if (_733)\n    {\n        _741 = _730 >= _728.z;\n    }\n    else\n    {\n        _741 = _733;\n    }\n    int _742;\n    if (_741)\n    {\n        _742 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _756;\n        if (_732 >= _728.z)\n        {\n            _756 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _756 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _742 = _756;\n    }\n    return _742;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _961 = dot(d, right);\n    float _965 = dot(d, up);\n    float _976;\n    if (((_961 * _961) + (_965 * _965)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _976 = atan2(_965, _961) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _976 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_976 - floor(_976)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1207 = fa_light_base(param);\n    bool _1211 = _854_fa_ambient.w > 4.5f;\n    int param_1 = _1207;\n    float4 _1215 = fa_light_texel(param_1);\n    int param_2 = _1207 + 1;\n    float4 _1220 = fa_light_texel(param_2);\n    float _1223 = _1220.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1235 = _1211 && (_1223 > 2.5f);\n    fa_light_is_area = _1235;\n    bool _1237 = _1223 < 0.5f;\n    float3 l;\n    if (_1237)\n    {\n        l = normalize(_1215.xyz);\n        if (_1211)\n        {\n            int param_3 = _1207 + 6;\n            float4 _1251 = fa_light_texel(param_3);\n            if (_1251.z > 0.5f)\n            {\n                int param_4 = _1207 + 4;\n                float4 _1261 = fa_light_texel(param_4);\n                int param_5 = _1207 + 5;\n                float4 _1266 = fa_light_texel(param_5);\n                float2 param_6 = _1251.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1261.xyz) * _1261.w, (-dot(world_pos, _1266.xyz)) * _1266.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1296 = _1215.xyz;\n        float3 _1298 = _1296 - world_pos;\n        float3 to_light = _1298;\n        float _1301 = length(_1298);\n        float reach = _1301;\n        bool front = true;\n        if (_1235)\n        {\n            int param_8 = _1207 + 7;\n            reach = max(_1301 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1207 + 4;\n            float4 _1325 = fa_light_texel(param_9);\n            int param_10 = _1207 + 5;\n            float4 _1330 = fa_light_texel(param_10);\n            int param_11 = _1207 + 6;\n            float4 _1335 = fa_light_texel(param_11);\n            float _1336 = _1335.w;\n            int param_12 = _1207 + 2;\n            float3 _1343 = normalize(fa_light_texel(param_12).xyz);\n            bool _1345 = _1336 > 1.5f;\n            bool _1353;\n            if (!_1345)\n            {\n                _1353 = dot(_1343, to_light) < 0.0f;\n            }\n            else\n            {\n                _1353 = _1345;\n            }\n            front = _1353;\n            float3 r = 0.0f.xxx;\n            bool _1360 = _854_fa_stereo_px.x > 0.0f;\n            bool _1371;\n            if (_1360)\n            {\n                _1371 = gl_FragCoord.x >= _854_fa_stereo_px.x;\n            }\n            else\n            {\n                _1371 = _1360;\n            }\n            float4 _1372;\n            if (_1371)\n            {\n                _1372 = _854_fa_camera_pos_r;\n            }\n            else\n            {\n                _1372 = _854_fa_camera_pos;\n            }\n            float3 _1385 = _1372.xyz - world_pos;\n            bool _1389 = dot(n, n) > 0.5f;\n            bool _1397;\n            if (_1389)\n            {\n                _1397 = dot(_1385, _1385) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1397 = _1389;\n            }\n            if (_1397)\n            {\n                r = reflect(-normalize(_1385), normalize(n));\n            }\n            float3 param_13 = _1296;\n            float3 param_14 = _1343;\n            float3 param_15 = _1325.xyz;\n            float3 param_16 = _1330.xyz;\n            float param_17 = _1325.w;\n            float param_18 = _1330.w;\n            float param_19 = _1336;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1433 = length(to_light);\n        dist = _1433;\n        l = to_light / max(_1433, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1447 = reach / max(_1215.w, 0.001000000047497451305389404296875f);\n        float _1453 = clamp(1.0f - (_1447 * _1447), 0.0f, 1.0f);\n        float _1455;\n        if (front)\n        {\n            _1455 = _1453 * _1453;\n        }\n        else\n        {\n            _1455 = 0.0f;\n        }\n        atten = _1455;\n        bool _1466 = _1223 < 2.5f;\n        if ((_1223 > 1.5f) && _1466)\n        {\n            int param_22 = _1207 + 2;\n            float4 _1474 = fa_light_texel(param_22);\n            float _1484 = _1474.w;\n            int param_23 = _1207 + 3;\n            float4 _1489 = fa_light_texel(param_23);\n            float _1490 = _1489.x;\n            float cos_inner = _1490;\n            if (_1490 > 1.5f)\n            {\n                cos_inner = lerp(_1484, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1484, cos_inner, dot(-l, normalize(_1474.xyz)));\n        }\n        if (_1211 && (_1223 < 1.5f))\n        {\n            int param_24 = _1207 + 6;\n            float4 _1514 = fa_light_texel(param_24);\n            if (_1514.z > 0.5f)\n            {\n                float3 _1522 = -to_light;\n                int param_25 = _1207 + 4;\n                int param_26 = _1207 + 5;\n                float3 _1536 = fa_light_texel(param_25).xyz;\n                float3 _1540 = fa_light_texel(param_26).xyz;\n                float3 _1549 = float3(dot(_1522, _1536), dot(_1522, _1540), dot(_1522, cross(_1536, _1540)));\n                float3 param_27 = _1549;\n                int _1553 = fa_cube_face(param_27);\n                int param_28 = _1553;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1580 = float2(dot(_1549, cross(param_29, param_30)), dot(_1549, param_30)) / max(dot(_1549, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1584 = _1553 / 3;\n                float2 param_31 = _1514.xy + (float2(float(_1553 - (_1584 * 3)), float(_1584)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1580.x), 0.5f - (0.5f * _1580.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1207 + 7;\n            float4 _1614 = fa_light_texel(param_33);\n            if (_1614.z > 0.5f)\n            {\n                int param_34 = _1207 + 2;\n                int param_35 = _1207 + 4;\n                int param_36 = _1207 + 5;\n                float2 param_37 = _1614.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1211 && _1466)\n            {\n                int param_42 = _1207 + 6;\n                float4 _1661 = fa_light_texel(param_42);\n                int param_43 = _1207 + 7;\n                float4 _1666 = fa_light_texel(param_43);\n                bool _1669 = _1661.z > 0.5f;\n                bool _1676;\n                if (!_1669)\n                {\n                    _1676 = _1666.z > 0.5f;\n                }\n                else\n                {\n                    _1676 = _1669;\n                }\n                if (_1676)\n                {\n                    int param_44 = _1207 + 2;\n                    float4 _1683 = fa_light_texel(param_44);\n                    float3 _1687 = normalize(_1683.xyz);\n                    int param_45 = _1207 + 4;\n                    float4 _1692 = fa_light_texel(param_45);\n                    int param_46 = _1207 + 5;\n                    float4 _1697 = fa_light_texel(param_46);\n                    if (_1669)\n                    {\n                        float3 _1705 = -to_light;\n                        float _1712 = _1683.w;\n                        float _1728 = 0.5f / max(dot(_1705, _1687) * (sqrt(max(1.0f - (_1712 * _1712), 0.0f)) / max(_1712, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1661.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1705, _1692.xyz) * _1728), 0.5f - (dot(_1705, _1697.xyz) * _1728));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1666.z > 0.5f)\n                    {\n                        float2 param_49 = _1666.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1687;\n                        float3 param_52 = _1692.xyz;\n                        float3 param_53 = _1697.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _13001 = _1220.xyz * atten;\n    if (_1211)\n    {\n        _13001 *= fa_light_tint;\n    }\n    int _1797;\n    if (_1237)\n    {\n        _1797 = 0;\n    }\n    else\n    {\n        _1797 = ((_1223 > 1.5f) && (_1223 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _13012 = { l, _13001, atten, 1.0f, dist, _1797 };\n    return _13012;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2541;\n    if (i == 0)\n    {\n        _2541 = _2553_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2559;\n        if (i == 1)\n        {\n            _2559 = _2553_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2567;\n            if (i == 2)\n            {\n                _2567 = _2553_fa_shadow_split.z;\n            }\n            else\n            {\n                _2567 = _2553_fa_shadow_split.w;\n            }\n            _2559 = _2567;\n        }\n        _2541 = _2559;\n    }\n    return _2541;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2553_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3010 = fa_vsm_texel(param);\n    int _3013 = entry & 3;\n    float _3016;\n    if (_3013 == 0)\n    {\n        _3016 = _3010.x;\n    }\n    else\n    {\n        float _3024;\n        if (_3013 == 1)\n        {\n            _3024 = _3010.y;\n        }\n        else\n        {\n            float _3032;\n            if (_3013 == 2)\n            {\n                _3032 = _3010.z;\n            }\n            else\n            {\n                _3032 = _3010.w;\n            }\n            _3024 = _3032;\n        }\n        _3016 = _3024;\n    }\n    return _3016;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3059 = 0.125f * exp2(float(level));\n    float _3065 = exp2(float(got - level));\n    float _3088 = _3059 * _3065;\n    return float4(_2553_fa_vsm_win[got].xy + (floor((page + floor(((_2553_fa_vsm_win[level].xy - _2553_fa_vsm_win[got].xy) / _3059.xx) + 0.5f.xx)) / _3065.xx) * _3088), _3088, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3107 = 0.125f * exp2(float(level));\n    float2 _3116 = floor((at - _2553_fa_vsm_win[level].xy) / _3107.xx);\n    float _3118 = _3116.x;\n    bool _3119 = _3118 < 0.0f;\n    bool _3126;\n    if (!_3119)\n    {\n        _3126 = _3116.y < 0.0f;\n    }\n    else\n    {\n        _3126 = _3119;\n    }\n    bool _3133;\n    if (!_3126)\n    {\n        _3133 = _3118 >= 64.0f;\n    }\n    else\n    {\n        _3133 = _3126;\n    }\n    bool _3140;\n    if (!_3133)\n    {\n        _3140 = _3116.y >= 64.0f;\n    }\n    else\n    {\n        _3140 = _3133;\n    }\n    if (_3140)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3156 = (int2(_2553_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3116)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3156.y * 64) + _3156.x;\n    float _3168 = fa_vsm_entry(param, param_1);\n    if (_3168 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3180 = (int(_3168 + 0.5f) >> 14) & 15;\n    if (_3180 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3180;\n        float2 param_4 = _3116;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3168);\n    }\n    return float4(_2553_fa_vsm_win[level].xy + (_3116 * _3107), _3107, _3168);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3217 = int(found.w + 0.5f);\n    int _3225 = (_3217 & 16383) - 1;\n    int _3231 = int(_2553_fa_vsm_az.w + 0.5f);\n    float _3235 = found.z * 0.0078125f;\n    float _3240;\n    if (_2553_fa_shadow_bias.y > 0.0f)\n    {\n        _3240 = _2553_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3240 = found.z * 0.01171875f;\n    }\n    float _3253 = _3240 * b.z;\n    int _3279 = _3225 / _3231;\n    float2 _3290 = float2(float(_3225 - (_3279 * _3231)), float(_3279)) * 136.0f;\n    uv = ((_3290 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3253)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2553_fa_vsm_atlas.xy;\n    rect = float4((_3290 + 0.5f.xx) / _2553_fa_vsm_atlas.xy, (_3290 + 135.5f.xx) / _2553_fa_vsm_atlas.xy);\n    float _3324 = max(_2553_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3329;\n    if (_2553_fa_shadow_bias.x > 0.0f)\n    {\n        _3329 = _2553_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3329 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3253)) - _2553_fa_vsm_ax.w) * _2553_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3329 * (1.0f + (0.5f * b.w))) / _3324), _3235, _3324, ((_3235 * min(b.w, 3.0f)) * 0.5f) / _3324);\n    fa_vsm_fresh = float(_3217 >> 18);\n    return (_3217 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2857 = max(_2553_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2862 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2868 = sqrt(1.0f - (_2862 * _2862));\n    float _2876 = min(_2868 / max(_2862, 0.20000000298023223876953125f), 4.0f);\n    float _2881;\n    if (_2553_fa_shadow_bias.y > 0.0f)\n    {\n        _2881 = _2553_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2881 = 1.5f * _2553_fa_shadow_info[ci].x;\n    }\n    float4 _2906 = mul(float4(world + (n * (_2881 * _2868)), 1.0f), _2553_fa_shadow_mat[ci]);\n    rect = _2553_fa_shadow_rect[ci];\n    uv = _2906.xy;\n    z = 0.0f.xxxx;\n    float _2914 = _2906.x;\n    bool _2917 = _2914 < rect.x;\n    bool _2926;\n    if (!_2917)\n    {\n        _2926 = _2914 > rect.z;\n    }\n    else\n    {\n        _2926 = _2917;\n    }\n    bool _2935;\n    if (!_2926)\n    {\n        _2935 = _2906.y < rect.y;\n    }\n    else\n    {\n        _2935 = _2926;\n    }\n    bool _2944;\n    if (!_2935)\n    {\n        _2944 = _2906.y > rect.w;\n    }\n    else\n    {\n        _2944 = _2935;\n    }\n    bool _2951;\n    if (!_2944)\n    {\n        _2951 = _2906.z > 1.0f;\n    }\n    else\n    {\n        _2951 = _2944;\n    }\n    if (_2951)\n    {\n        return false;\n    }\n    float _2960;\n    if (_2553_fa_shadow_bias.x > 0.0f)\n    {\n        _2960 = _2553_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2960 = 1.5f * _2553_fa_shadow_info[ci].x;\n    }\n    z = float4(_2906.z - ((_2960 * (1.0f + (0.5f * _2876))) / _2857), _2553_fa_shadow_info[ci].x, _2857, ((_2553_fa_shadow_info[ci].x * min(_2876, 3.0f)) * 0.5f) / _2857);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2600 = fa_shadow_depth(param, param_1);\n    float _2604;\n    if (conv.x < 0.5f)\n    {\n        _2604 = _2600;\n    }\n    else\n    {\n        _2604 = (conv.y * conv.z) / (conv.z - (_2600 * (conv.z - conv.y)));\n    }\n    return _2604;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2502;\n    if (gl_FragCoord.x >= _854_fa_stereo_px.x)\n    {\n        _2502 = _854_fa_stereo_px.x;\n    }\n    else\n    {\n        _2502 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2502, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2650 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2656 = float2(cos(_2650), sin(_2650));\n    float2 dir = _2656;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2665;\n        if (k < 0.0f)\n        {\n            _2665 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2665 = k;\n        }\n        float _2688 = clamp((_2665 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2706 = sqrt((float(i) + 0.5f) * 0.0625f) * _2688;\n            float2 param_3 = uv + (dir * (_2553_fa_shadow_bias.zw * _2706));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2720 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2720 < (zr - (_2706 * plane)))\n            {\n                sum += _2720;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2748 = sum / cnt;\n        float _2758;\n        if (k < 0.0f)\n        {\n            _2758 = (-k) / max(_2748, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2758 = k;\n        }\n        fa_shadow_want = ((max(zr - _2748, 0.0f) * unit) * _2758) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2656;\n    }\n    float lit = 0.0f;\n    int _2792 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2792; i_1++)\n    {\n        float _2811 = sqrt((float(i_1) + 0.5f) / float(_2792)) * radius;\n        float2 param_7 = uv + (dir * (_2553_fa_shadow_bias.zw * _2811));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2811 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2792);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_854_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4313 = int(_2553_fa_shadow_cfg.x + 0.5f);\n    if (_4313 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4322 = _2553_fa_shadow_lcfg.y > 0.5f;\n    float _4332 = dot(world - _2553_fa_shadow_eye.xyz, _2553_fa_shadow_fwd.xyz);\n    float _4335;\n    if (_4322)\n    {\n        _4335 = _2553_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4313 - 1;\n        _4335 = fa_shadow_split_at(param);\n    }\n    if (_4332 > _4335)\n    {\n        return 1.0f;\n    }\n    int _4357 = int(_2553_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4322)\n    {\n        int _4374 = int(_2553_fa_vsm_sel.w + 0.5f);\n        float _4389 = log2(max(((_2553_fa_vsm_sel.x * _4332) + _2553_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2553_fa_vsm_sel.z;\n        int _4394 = clamp(int(floor(_4389)), 0, _4374);\n        own = _4394;\n        if (((_2553_fa_shadow_cfg.y > 0.0f) && (_4389 > 0.0f)) && (_4394 < _4374))\n        {\n            t = clamp((frac(_4389) - (1.0f - _2553_fa_shadow_cfg.y)) / _2553_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4419 = (_4357 == 2) && (own < _4374);\n        wide = _4419;\n        int _4421;\n        if (_4419)\n        {\n            _4421 = min((own + 2), _4374);\n        }\n        else\n        {\n            _4421 = own;\n        }\n        m = _4421;\n        end = _4374 + 1;\n        tries = _4374 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4437 = _4313 > 1;\n        bool _4444;\n        if (_4437)\n        {\n            _4444 = _4332 > _2553_fa_shadow_split.x;\n        }\n        else\n        {\n            _4444 = _4437;\n        }\n        if (_4444)\n        {\n            m = 1;\n        }\n        bool _4448 = _4313 > 2;\n        bool _4455;\n        if (_4448)\n        {\n            _4455 = _4332 > _2553_fa_shadow_split.y;\n        }\n        else\n        {\n            _4455 = _4448;\n        }\n        if (_4455)\n        {\n            m = 2;\n        }\n        bool _4459 = _4313 > 3;\n        bool _4466;\n        if (_4459)\n        {\n            _4466 = _4332 > _2553_fa_shadow_split.z;\n        }\n        else\n        {\n            _4466 = _4459;\n        }\n        if (_4466)\n        {\n            m = 3;\n        }\n        int _4470 = min(_4313, 4);\n        end = _4470;\n        tries = _4470;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4322)\n    {\n        pa = float4(dot(world, _2553_fa_vsm_ax.xyz), dot(world, _2553_fa_vsm_ay.xyz), dot(n, _2553_fa_vsm_ax.xyz), dot(n, _2553_fa_vsm_ay.xyz));\n        float _4506 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4512 = sqrt(1.0f - (_4506 * _4506));\n        pb = float4(dot(world, _2553_fa_vsm_az.xyz), dot(n, _2553_fa_vsm_az.xyz), _4512, min(_4512 / max(_4506, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4605;\n    int _4676;\n    float _4704;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4322)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4559 = fa_vsm_page_at(param_1, param_2);\n            float _4561 = _4559.w;\n            bool _4562 = _4561 >= 0.0f;\n            has = _4562;\n            none = (_4561 > (-1.5f)) && (!_4562);\n            if (_4562)\n            {\n                float4 param_3 = _4559;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4582 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4582;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4598 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4598;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4605 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4605 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4357;\n            float param_25 = _2553_fa_shadow_cfg.w;\n            float param_26 = _4605;\n            float _4647 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4647;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4676 = end;\n            }\n            else\n            {\n                _4676 = m + 1;\n            }\n            m = _4676;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4322)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2553_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4704 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4704 = _2553_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4723 = _2553_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4704, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4332 - (fa_shadow_split_at(param_29) - _4723)) / _4723, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4322)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4322)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4772 = max(_2553_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2553_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4332 - (_2553_fa_shadow_split.x - _4772)) / _4772, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4793;\n        if ((found + 1) < _4313)\n        {\n            _4793 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4793 = 1.0f;\n        }\n        s = lerp(s, _4793, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4965 = _854_fa_ct_b.y > 0.5f;\n    bool _4971;\n    if (_4965)\n    {\n        _4971 = _854_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4971 = _4965;\n    }\n    if (_4971)\n    {\n        float _4985 = dot(_854_fa_ct_fwd.xyz, fa_world_pos) + _854_fa_ct_fwd.w;\n        float4 _4993 = float4(fa_world_pos, 1.0f);\n        float _4999 = dot(_854_fa_ct_vpw, _4993);\n        if (_4999 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5018 = float2(dot(_854_fa_ct_vpx, _4993), dot(_854_fa_ct_vpy, _4993)) / _4999.xx;\n            float _5023 = (_5018.x * 0.5f) + 0.5f;\n            float _5027;\n            if (_854_fa_ct_a.y > 0.5f)\n            {\n                _5027 = (_5018.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5027 = 0.5f - (_5018.y * 0.5f);\n            }\n            bool _5043 = _5023 >= 0.0f;\n            bool _5049;\n            if (_5043)\n            {\n                _5049 = _5023 < 1.0f;\n            }\n            else\n            {\n                _5049 = _5043;\n            }\n            bool _5055;\n            if (_5049)\n            {\n                _5055 = _5027 >= 0.0f;\n            }\n            else\n            {\n                _5055 = _5049;\n            }\n            bool _5061;\n            if (_5055)\n            {\n                _5061 = _5027 < 1.0f;\n            }\n            else\n            {\n                _5061 = _5055;\n            }\n            if (_5061)\n            {\n                float4 _5086 = fa_screen_tex.Load(int3(clamp(int2(float2(_5023, _5027) * _854_fa_ct_a.zw), int2(0, 0), int2(_854_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _5089 = _5086.w > 0.5f;\n                bool _5105;\n                if (_5089)\n                {\n                    _5105 = abs(_4985 - _5086.x) <= (((0.00200000009499490261077880859375f * _4985) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5105 = _5089;\n                }\n                if (_5105)\n                {\n                    rt_hit = true;\n                    rt_vis = _5086.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5112 = !rt_hit;\n    bool _5119;\n    if (!_5112)\n    {\n        _5119 = _854_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5119 = _5112;\n    }\n    if (_5119)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5128 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5128;\n    }\n    if (rt_hit)\n    {\n        float _5135;\n        if (_854_fa_ct_b.z > 0.5f)\n        {\n            _5135 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5135 = rt_vis;\n        }\n        return _5135;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _5158 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _5161 = _5158.w > 0.5f;\n    bool _5171;\n    if (_5161)\n    {\n        _5171 = abs(d - _5158.x) <= tol;\n    }\n    else\n    {\n        _5171 = _5161;\n    }\n    if (_5171)\n    {\n        best = min(best, mod(floor(_5158.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3388 = int(face.y + 0.5f);\n    int _3399 = 32 >> _3388;\n    int _3402 = 32 >> ((want < _3388) ? _3388 : want);\n    int n = _3402;\n    float2 _3414 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3426 = int2(clamp(floor(_3414 * float(_3402)), 0.0f.xx, float(_3402 - 1).xx));\n    int2 page = _3426;\n    int _3444 = (((((_3399 * _3399) - (_3402 * _3402)) * 4) / 3) + (_3426.y * _3402)) + _3426.x;\n    int param = int(face.x + 0.5f) + (_3444 >> 2);\n    float4 _3454 = fa_light_texel(param);\n    int _3457 = _3444 & 3;\n    float _3461;\n    if (_3457 == 0)\n    {\n        _3461 = _3454.x;\n    }\n    else\n    {\n        float _3469;\n        if (_3457 == 1)\n        {\n            _3469 = _3454.y;\n        }\n        else\n        {\n            float _3477;\n            if (_3457 == 2)\n            {\n                _3477 = _3454.z;\n            }\n            else\n            {\n                _3477 = _3454.w;\n            }\n            _3469 = _3477;\n        }\n        _3461 = _3469;\n    }\n    if (_3461 < 0.5f)\n    {\n        return -1;\n    }\n    int _3496 = int(_3461 + 0.5f);\n    int _3500 = (_3496 >> 14) & 15;\n    int _3502 = 32 >> _3500;\n    n = _3502;\n    float _3505 = float(_3502);\n    page = int2(clamp(floor(_3414 * _3505), 0.0f.xx, float(_3502 - 1).xx));\n    int _3517 = (_3496 & 16383) - 1;\n    int _3522 = int(_2553_fa_vsm_az.w + 0.5f);\n    float _3533 = ((2.0f * face.z) * q.z) / (_3505 * 128.0f);\n    float _3538;\n    if (biases.y > 0.0f)\n    {\n        _3538 = biases.y;\n    }\n    else\n    {\n        _3538 = 1.5f * _3533;\n    }\n    float3 _3552 = q + (dq * _3538);\n    float _3560 = _3552.z;\n    int _3580 = _3517 / _3522;\n    float2 _3590 = float2(float(_3517 - (_3580 * _3522)), float(_3580)) * 136.0f;\n    uv = ((_3590 + 4.0f.xx) + clamp(((((_3552.xy / ((2.0f * face.z) * max(_3560, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2553_fa_vsm_atlas.xy;\n    rect = float4((_3590 + 0.5f.xx) / _2553_fa_vsm_atlas.xy, (_3590 + 135.5f.xx) / _2553_fa_vsm_atlas.xy);\n    float _3620;\n    if (biases.x > 0.0f)\n    {\n        _3620 = biases.x;\n    }\n    else\n    {\n        _3620 = 1.5f * _3533;\n    }\n    z = float4(_3560 - (_3620 * (1.0f + (0.5f * biases.z))), _3533, (_3533 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3496 >> 18);\n    return _3500;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3654 = _854_fa_pbr.z < 0.5f;\n    bool _3661;\n    if (!_3654)\n    {\n        _3661 = _2553_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3661 = _3654;\n    }\n    if (_3661)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2553_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3674 = fa_light_texel(param);\n    float _3675 = _3674.x;\n    if (_3675 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3684 = int(_3675 + 0.5f);\n    int param_1 = _3684;\n    float4 _3688 = fa_light_texel(param_1);\n    int param_2 = _3684 + 1;\n    float4 _3693 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3696 = _3688.y;\n    if (_3696 > 0.0f)\n    {\n        float _3713 = 1.0f - smoothstep(0.75f * _3696, _3696, length(world - _2553_fa_shadow_eye.xyz));\n        fade = _3713;\n        if (_3713 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3721 = _3688.x;\n    bool _3722 = _3721 > 2.5f;\n    int face = 0;\n    bool _3726 = _3721 > 3.5f;\n    bool _3738;\n    if (!_3726)\n    {\n        bool _3731 = !_3722;\n        bool _3737;\n        if (_3731)\n        {\n            _3737 = _3721 > 1.5f;\n        }\n        else\n        {\n            _3737 = _3731;\n        }\n        _3738 = _3737;\n    }\n    else\n    {\n        _3738 = _3726;\n    }\n    if (_3738)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3752 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3758 = sqrt(1.0f - (_3752 * _3752));\n    int _3763 = int(_3688.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3722)\n    {\n        int param_4 = _3684 + 2;\n        float4 _3782 = fa_light_texel(param_4);\n        int param_5 = (_3684 + 3) + face;\n        float4 _3789 = fa_light_texel(param_5);\n        if (_3789.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3800 = world - lpos;\n        float3 axis;\n        if (_3726)\n        {\n            int param_6 = face;\n            float3 param_7 = _3800;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3758;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3684 + 4;\n            float3 _3830 = fa_light_texel(param_12).xyz;\n            int param_13 = _3684 + 5;\n            float3 _3836 = fa_light_texel(param_13).xyz;\n            int param_14 = _3684 + 6;\n            float3 _3842 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3800, _3830), dot(_3800, _3836), dot(_3800, _3842));\n            float3 _3862 = float3(dot(n, _3830), dot(n, _3836), dot(n, _3842));\n            axis = _3862;\n            dq = _3862 * _3758;\n        }\n        planes = _3782.xy;\n        bool _3872 = q.z < _3782.x;\n        bool _3881;\n        if (!_3872)\n        {\n            _3881 = q.z > planes.y;\n        }\n        else\n        {\n            _3881 = _3872;\n        }\n        bool _3894;\n        if (!_3881)\n        {\n            _3894 = abs(q.x) > (_3782.w * q.z);\n        }\n        else\n        {\n            _3894 = _3881;\n        }\n        bool _3907;\n        if (!_3894)\n        {\n            _3907 = abs(q.y) > (_3782.w * q.z);\n        }\n        else\n        {\n            _3907 = _3894;\n        }\n        if (_3907)\n        {\n            return 1.0f;\n        }\n        float _3914 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3693.xy, min(sqrt(1.0f - (_3914 * _3914)) / max(abs(dot(n, _3800)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3789.xy, _3782.w, 0.0f);\n        int _3987 = clamp(int(floor(log2(max(max((_2553_fa_vsm_sel.x * dot(world - _2553_fa_shadow_eye.xyz, _2553_fa_shadow_fwd.xyz)) + _2553_fa_vsm_sel.y, 0.0f) / max(_3782.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3693.z)), int(_3789.z + 0.5f), 5);\n        own = _3987;\n        bool _3992 = (_3763 == 2) && (_3987 < 5);\n        wide = _3992;\n        tries = _3992 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4001 = (_3684 + 2) + (face * 6);\n        int param_15 = _4001;\n        int param_16 = _4001 + 1;\n        int param_17 = _4001 + 3;\n        float4 _4015 = fa_light_texel(param_17);\n        int param_18 = _4001 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4001 + 5;\n        float4 _4024 = fa_light_texel(param_19);\n        float _4036 = _4024.x * max(dot(_4015, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4053 = clamp(dot(n, _4015.xyz), -1.0f, 1.0f);\n        float _4072 = min(sqrt(1.0f - (_4053 * _4053)) / max(abs(dot(n, world - lpos)) / max(dot(_4015, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4075 = _3693.y;\n        float _4077;\n        if (_4075 > 0.0f)\n        {\n            _4077 = _4075;\n        }\n        else\n        {\n            _4077 = 1.5f * _4036;\n        }\n        float4 _4097 = float4(world + (n * (_4077 * _3758)), 1.0f);\n        float _4101 = dot(_4015, _4097);\n        if (_4101 < _4024.y)\n        {\n            return 1.0f;\n        }\n        float2 _4118 = float2(dot(fa_light_texel(param_15), _4097), dot(fa_light_texel(param_16), _4097)) / _4101.xx;\n        uv = _4118;\n        bool _4123 = _4118.x < rect.x;\n        bool _4132;\n        if (!_4123)\n        {\n            _4132 = uv.x > rect.z;\n        }\n        else\n        {\n            _4132 = _4123;\n        }\n        bool _4141;\n        if (!_4132)\n        {\n            _4141 = uv.y < rect.y;\n        }\n        else\n        {\n            _4141 = _4132;\n        }\n        bool _4150;\n        if (!_4141)\n        {\n            _4150 = uv.y > rect.w;\n        }\n        else\n        {\n            _4150 = _4141;\n        }\n        if (_4150)\n        {\n            return 1.0f;\n        }\n        float _4156 = _3693.x;\n        float _4158;\n        if (_4156 > 0.0f)\n        {\n            _4158 = _4156;\n        }\n        else\n        {\n            _4158 = 1.5f * _4036;\n        }\n        z = float4(_4101 - (_4158 * (1.0f + (0.5f * _4072))), _4036, (_4036 * min(_4072, 3.0f)) * 0.5f, 0.0f);\n        planes = _4024.yz;\n    }\n    float s = -1.0f;\n    int _4198;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4230;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3722)\n        {\n            if (wide)\n            {\n                _4198 = min((own + 2), 5);\n            }\n            else\n            {\n                _4198 = own;\n            }\n            int param_20 = _4198;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4219 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4219;\n            if (_4219 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4230 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4230 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3763;\n        float param_37 = _3688.w;\n        float param_38 = _4230;\n        float _4273 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4273 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4273;\n        if (_3722)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4293;\n    if (s < 0.0f)\n    {\n        _4293 = 1.0f;\n    }\n    else\n    {\n        _4293 = lerp(1.0f, s, fade);\n    }\n    return _4293;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _5191 = _854_fa_ct_b.w > 0.5f;\n    bool _5197;\n    if (_5191)\n    {\n        _5197 = _854_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5197 = _5191;\n    }\n    bool _5203;\n    if (_5197)\n    {\n        _5203 = _2553_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5203 = _5197;\n    }\n    if (_5203)\n    {\n        int param = (int(_2553_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5215 = fa_light_texel(param);\n        float _5216 = _5215.z;\n        if (_5216 > 0.5f)\n        {\n            traced = true;\n            float _5229 = dot(_854_fa_ct_fwd.xyz, world) + _854_fa_ct_fwd.w;\n            float _5235 = ((0.00200000009499490261077880859375f * _5229) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _5241 = float4(world, 1.0f);\n            float _5246 = dot(_854_fa_ct_vpw, _5241);\n            if (_5246 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5263 = float2(dot(_854_fa_ct_vpx, _5241), dot(_854_fa_ct_vpy, _5241)) / _5246.xx;\n                float _5268 = (_5263.x * 0.5f) + 0.5f;\n                float _5272;\n                if (_854_fa_ct_a.y > 0.5f)\n                {\n                    _5272 = (_5263.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5272 = 0.5f - (_5263.y * 0.5f);\n                }\n                bool _5288 = _5268 >= 0.0f;\n                bool _5294;\n                if (_5288)\n                {\n                    _5294 = _5268 < 1.0f;\n                }\n                else\n                {\n                    _5294 = _5288;\n                }\n                bool _5300;\n                if (_5294)\n                {\n                    _5300 = _5272 >= 0.0f;\n                }\n                else\n                {\n                    _5300 = _5294;\n                }\n                bool _5306;\n                if (_5300)\n                {\n                    _5306 = _5272 < 1.0f;\n                }\n                else\n                {\n                    _5306 = _5300;\n                }\n                if (_5306)\n                {\n                    int2 _5313 = int2(_854_fa_ct_a.zw);\n                    int2 _5324 = clamp(int2(float2(_5268, _5272) * _854_fa_ct_a.zw), int2(0, 0), _5313 - int2(1, 1));\n                    float _5328;\n                    if (_5216 < 1.5f)\n                    {\n                        _5328 = 1.0f;\n                    }\n                    else\n                    {\n                        _5328 = (_5216 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5343 = fa_screen_tex.Load(int3(_5324, 0));\n                    bool _5346 = _5343.w > 0.5f;\n                    bool _5356;\n                    if (_5346)\n                    {\n                        _5356 = abs(_5229 - _5343.x) <= _5235;\n                    }\n                    else\n                    {\n                        _5356 = _5346;\n                    }\n                    if (_5356)\n                    {\n                        best = mod(floor(_5343.z / _5328), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5324 + int2(-1, -1);\n                        int2 param_2 = _5313;\n                        float param_3 = _5229;\n                        float param_4 = _5235;\n                        float param_5 = _5328;\n                        float param_6 = best;\n                        float _5381 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5381;\n                        int2 param_7 = _5324 + int2(0, -1);\n                        int2 param_8 = _5313;\n                        float param_9 = _5229;\n                        float param_10 = _5235;\n                        float param_11 = _5328;\n                        float param_12 = _5381;\n                        float _5396 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5396;\n                        int2 param_13 = _5324 + int2(1, -1);\n                        int2 param_14 = _5313;\n                        float param_15 = _5229;\n                        float param_16 = _5235;\n                        float param_17 = _5328;\n                        float param_18 = _5396;\n                        float _5411 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5411;\n                        int2 param_19 = _5324 + int2(-1, 0);\n                        int2 param_20 = _5313;\n                        float param_21 = _5229;\n                        float param_22 = _5235;\n                        float param_23 = _5328;\n                        float param_24 = _5411;\n                        float _5426 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5426;\n                        int2 param_25 = _5324 + int2(1, 0);\n                        int2 param_26 = _5313;\n                        float param_27 = _5229;\n                        float param_28 = _5235;\n                        float param_29 = _5328;\n                        float param_30 = _5426;\n                        float _5441 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5441;\n                        int2 param_31 = _5324 + int2(-1, 1);\n                        int2 param_32 = _5313;\n                        float param_33 = _5229;\n                        float param_34 = _5235;\n                        float param_35 = _5328;\n                        float param_36 = _5441;\n                        float _5456 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5456;\n                        int2 param_37 = _5324 + int2(0, 1);\n                        int2 param_38 = _5313;\n                        float param_39 = _5229;\n                        float param_40 = _5235;\n                        float param_41 = _5328;\n                        float param_42 = _5456;\n                        float _5471 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5471;\n                        int2 param_43 = _5324 + int2(1, 1);\n                        int2 param_44 = _5313;\n                        float param_45 = _5229;\n                        float param_46 = _5235;\n                        float param_47 = _5328;\n                        float param_48 = _5471;\n                        float _5486 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5486;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5489 = !traced;\n    bool _5496;\n    if (!_5489)\n    {\n        _5496 = _854_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5496 = _5489;\n    }\n    if (_5496)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5509 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5509;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _7641 = _854_fa_ct_a.x < 0.5f;\n    bool _7648;\n    if (!_7641)\n    {\n        _7648 = _2553_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _7648 = _7641;\n    }\n    if (_7648)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2553_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _7661 = fa_light_texel(param);\n    float _7662 = _7661.y;\n    float len = _7662;\n    if (_7662 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _7672 = _854_fa_stereo_px.x > 0.0f;\n    bool _7680;\n    if (_7672)\n    {\n        _7680 = gl_FragCoord.x >= _854_fa_stereo_px.x;\n    }\n    else\n    {\n        _7680 = _7672;\n    }\n    float4 _7681;\n    if (_7680)\n    {\n        _7681 = _854_fa_camera_pos_r;\n    }\n    else\n    {\n        _7681 = _854_fa_camera_pos;\n    }\n    float _7692 = length(world - _7681.xyz);\n    float _7701 = 1.0f - smoothstep(0.5f * _854_fa_ct_b.x, _854_fa_ct_b.x, _7692);\n    if (_7701 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _7707 = len;\n    float _7710 = min(_7707, 0.89999997615814208984375f * dist);\n    len = _7710;\n    float _7715 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _7692);\n    float _7720 = _7715 + (0.5f * _7710);\n    float3 _7726 = world + (gn * _7715);\n    float _7728 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _7789;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7743 = (float(k) + _7728) * 0.083333335816860198974609375f;\n        float3 _7751 = _7726 + (l * (_7743 * len));\n        float4 _7757 = float4(_7751, 1.0f);\n        float _7762 = dot(_854_fa_ct_vpw, _7757);\n        if (_7762 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _7780 = float2(dot(_854_fa_ct_vpx, _7757), dot(_854_fa_ct_vpy, _7757)) / _7762.xx;\n        float _7784 = _7780.x * 0.5f;\n        float _7785 = _7784 + 0.5f;\n        if (_854_fa_ct_a.y > 0.5f)\n        {\n            _7789 = (_7780.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7789 = 0.5f - (_7780.y * 0.5f);\n        }\n        bool _7805 = _7785 < 0.0f;\n        bool _7812;\n        if (!_7805)\n        {\n            _7812 = _7785 >= 1.0f;\n        }\n        else\n        {\n            _7812 = _7805;\n        }\n        bool _7819;\n        if (!_7812)\n        {\n            _7819 = _7789 < 0.0f;\n        }\n        else\n        {\n            _7819 = _7812;\n        }\n        bool _7826;\n        if (!_7819)\n        {\n            _7826 = _7789 >= 1.0f;\n        }\n        else\n        {\n            _7826 = _7819;\n        }\n        if (_7826)\n        {\n            break;\n        }\n        float4 _7850 = fa_screen_tex.Load(int3(clamp(int2(float2(_7785, _7789) * _854_fa_ct_a.zw), int2(0, 0), int2(_854_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_7850.w < 0.5f)\n        {\n            continue;\n        }\n        float _7868 = (dot(_854_fa_ct_fwd.xyz, _7751) + _854_fa_ct_fwd.w) - _7850.x;\n        if ((_7868 > _7715) && (_7868 < _7720))\n        {\n            occ = max(occ, (1.0f - (_7743 * _7743)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_7785, 0.5f - _7784), min(_7789, 1.0f - _7789))));\n        }\n    }\n    return 1.0f - (occ * _7701);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _8526 = fa_baked_keep(param);\n    if (_8526 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _13082 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _13082;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8552 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _13084 = _8552.color;\n    float _13085 = _8552.attenuation;\n    float _13086 = _8552.shadow;\n    bool _8556 = shadow_always || fa_light_is_area;\n    bool _8563;\n    if (!_8556)\n    {\n        _8563 = _2553_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _8563 = _8556;\n    }\n    bool _8572;\n    if (!_8563)\n    {\n        _8572 = dot(seen, _8552.direction) > 0.0f;\n    }\n    else\n    {\n        _8572 = _8563;\n    }\n    bool _8581;\n    if (!_8572)\n    {\n        _8581 = dot(coat, _8552.direction) > 0.0f;\n    }\n    else\n    {\n        _8581 = _8572;\n    }\n    bool _8588;\n    if (_8581)\n    {\n        _8588 = _8552.type == 0;\n    }\n    else\n    {\n        _8588 = _8581;\n    }\n    if (_8588 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8552.direction;\n        float _8599 = fa_shadow_factor(param_5, param_6);\n        _13086 = _8599;\n        _13084 *= _8599;\n    }\n    else\n    {\n        bool _8614;\n        if (_8581)\n        {\n            _8614 = _8552.type != 0;\n        }\n        else\n        {\n            _8614 = _8581;\n        }\n        bool _8620;\n        if (_8614)\n        {\n            _8620 = _13085 > 0.0f;\n        }\n        else\n        {\n            _8620 = _8614;\n        }\n        if (_8620)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8552.direction;\n            float _8639 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _13086 = _8639;\n            _13084 *= _8639;\n        }\n    }\n    bool _8653;\n    if (_8581)\n    {\n        _8653 = _854_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _8653 = _8581;\n    }\n    bool _8659;\n    if (_8653)\n    {\n        _8659 = _13085 > 0.0f;\n    }\n    else\n    {\n        _8659 = _8653;\n    }\n    if (_8659)\n    {\n        float _8666;\n        if (_8552.type == 0)\n        {\n            _8666 = 1000000000.0f;\n        }\n        else\n        {\n            _8666 = _8552._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8552.direction;\n        float param_18 = _8666;\n        float _8684 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _13086 *= _8684;\n        _13084 *= _8684;\n    }\n    float _8697 = _13085;\n    float _8698 = _8697 * _8526;\n    _13085 = _8698;\n    float3 _8702 = _13084;\n    float3 _8703 = _8702 * _8526;\n    _13084 = _8703;\n    LightSample _13101 = { _8552.direction, _8703, _8698, _13086, _8552._distance, _8552.type };\n    return _13101;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _8774 = v - (n * dot(v, n));\n    float3 t = _8774;\n    float _8778 = dot(_8774, _8774);\n    float l2 = _8778;\n    if (_8778 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _8788;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _8788 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _8788 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _8788;\n        l2 = dot(_8788, _8788);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _9175;\n    if ((j == 0) || (j == 7))\n    {\n        _9175 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9185;\n        if ((j == 3) || (j == 4))\n        {\n            _9185 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9185 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9175 = _9185;\n    }\n    float _9206;\n    if ((j == 1) || (j == 2))\n    {\n        _9206 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9215;\n        if ((j == 5) || (j == 6))\n        {\n            _9215 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9215 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9206 = _9215;\n    }\n    return (pc + (ex * _9175)) + (ey * _9206);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _8823 = dot(a, a);\n    float _8827 = dot(b, b);\n    if ((_8823 < 1.0000000195414813782625560981111e-24f) || (_8827 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8841 = a * rsqrt(_8823);\n    float3 _8846 = b * rsqrt(_8827);\n    float _8850 = dot(_8841, _8846);\n    float _8853 = abs(_8850);\n    float g = (((((((((((0.0416471660137176513671875f * _8853) - 0.1924748718738555908203125f) * _8853) + 0.4179156124591827392578125f) * _8853) - 0.616057217121124267578125f) * _8853) + 0.777722418308258056640625f) * _8853) - 0.999542415142059326171875f) * _8853) + 1.570791721343994140625f;\n    if (_8850 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_8850 * _8850), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_8841, _8846) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _8910 = a.z > 0.0f;\n    bool _8914 = b.z > 0.0f;\n    if (_8910 && _8914)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8910 != _8914)\n        {\n            float3 _8949 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8949.z = 0.0f;\n            if (_8910)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _8949;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8949;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _8949;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8949;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _8998 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9024 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9050 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9076 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _8998;\n    float3 param_1 = _9024;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9024;\n    float3 param_7 = _9050;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9050;\n    float3 param_13 = _9076;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9076;\n    float3 param_19 = _8998;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _9244 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _9262;\n    for (int k = 0; k < (2 * _9244); k++)\n    {\n        bool _9259 = k >= _9244;\n        if (_9259)\n        {\n            _9262 = k - _9244;\n        }\n        else\n        {\n            _9262 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9244 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9308 = 2 * _9262;\n            int param_4 = _9308 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9308 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9308 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _9345 = _9259.xxxx;\n        float4 param_16 = float4(_9345.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _9345.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _9345.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _9345.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9356 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9259)\n        {\n            float2 _13408 = sum;\n            _13408.y = _13408.y + _9356;\n            sum = _13408;\n        }\n        else\n        {\n            float2 _13411 = sum;\n            _13411.x = _13411.x + _9356;\n            sum = _13411;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9380 = fa_light_base(param);\n    int param_1 = _9380;\n    int param_2 = _9380 + 1;\n    int param_3 = _9380 + 2;\n    int param_4 = _9380 + 4;\n    float4 _9402 = fa_light_texel(param_4);\n    int param_5 = _9380 + 5;\n    float4 _9407 = fa_light_texel(param_5);\n    int param_6 = _9380 + 6;\n    float4 _9412 = fa_light_texel(param_6);\n    float _9413 = _9412.w;\n    float3 _9418 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9420 = _9413 < 1.5f;\n    bool _9427;\n    if (_9420)\n    {\n        _9427 = dot(normalize(fa_light_texel(param_3).xyz), _9418) >= 0.0f;\n    }\n    else\n    {\n        _9427 = _9420;\n    }\n    if (_9427)\n    {\n        return 0.0f.xxx;\n    }\n    bool _9436 = (_9413 > 0.5f) && _9420;\n    float _9440 = _9436 ? 1.0539000034332275390625f : 1.0f;\n    float3 _9443 = _9402.xyz;\n    float _9445 = _9402.w;\n    float3 _9451 = _9407.xyz;\n    float _9453 = _9407.w;\n    float3 up = _9451 * (_9453 * _9440);\n    float _9459;\n    if (_9436)\n    {\n        _9459 = (3.1415927410125732421875f * _9445) * _9445;\n    }\n    else\n    {\n        _9459 = (4.0f * _9445) * _9453;\n    }\n    if (_9413 > 1.5f)\n    {\n        float3 _9485 = cross(_9443, -_9418);\n        float3 perp = _9485;\n        float _9489 = dot(_9485, _9485);\n        float3 _9492;\n        if (_9489 > 1.0000000133514319600180897396058e-10f)\n        {\n            _9492 = perp * rsqrt(_9489);\n        }\n        else\n        {\n            _9492 = _9451;\n        }\n        perp = _9492;\n        up = _9492 * _9453;\n    }\n    float _9513 = max(_9459, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _9523 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _9523;\n    float3 param_10 = n;\n    float3 param_11 = _9418;\n    float3 param_12 = _9523;\n    float3 param_13 = n;\n    float3 param_14 = _9443 * (_9445 * _9440);\n    float3 param_15 = _9523;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _9554 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _9554;\n    float2 param_21 = _9554 + float2(64.0f, 0.0f);\n    float4 _9564 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9413;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _9576 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9576.x) + (((f0 * _9564.x) + ((f90.xxx - f0) * _9564.y)) * _9576.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_9418, _9418)) + _9513) / _9513) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7252 = 1.0f / alpha;\n    return ((2.0f + _7252) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _7252)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _7287 = max(dot(L.nc, l), 0.0f);\n    float _7293 = max(dot(L.nc, h), 0.0f);\n    float _7302 = ((_7293 * _7293) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _7302) * _7302)) * (0.5f / max(lerp((2.0f * _7287) * L.coat_ndv, _7287 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _7287)) * _7287;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _9613;\n    if (L.sheen_on)\n    {\n        _9613 = L.sheen_scale;\n    }\n    else\n    {\n        _9613 = 1.0f;\n    }\n    float3 result = base * (L.keep * _9613);\n    float3 _9626 = normalize(l + v);\n    int param = li;\n    float3 _9637 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _9646 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _9626), 0.0f);\n        float param_3 = _9646;\n        float param_4 = ndv;\n        result += ((L.sheen * _9637) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _9646)) * _9646) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _9626;\n        float param_8 = max(dot(v, _9626), 0.0f);\n        result += (_9637 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7155 = tdh / at;\n    float _7159 = bdh / ab;\n    float _7171 = ((_7155 * _7155) + (_7159 * _7159)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _7171) * _7171);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _7355 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _7359 = max(_7355 * 0.25f, 1.0f);\n    float _7381 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7385 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _7381) * pow(sqrt(max(1.0f - (_7381 * _7381), 0.0f)), _7355)) * (_7355 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _7385) * pow(sqrt(max(1.0f - (_7385 * _7385), 0.0f)), _7359)) * (_7359 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7432 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _7445 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7511 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _7511) * _7511);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_7445 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7432);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7445;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_7445 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7432, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _7432));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6419 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6422 = _6419.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6422 * _6422, exp2((-9.27999973297119140625f) * ndv)) * _6422) + _6419.y)) + _6419.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5854 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5861 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5868 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5874 = dot(bx.xyz, d);\n    float _5878 = dot(by.xyz, d);\n    float _5882 = dot(bz.xyz, d);\n    float _5888;\n    if (_5874 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5888 = (1.0f - _5854) / _5874;\n    }\n    else\n    {\n        float _5902;\n        if (_5874 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5902 = ((-1.0f) - _5854) / _5874;\n        }\n        else\n        {\n            _5902 = 1000000015047466219876688855040.0f;\n        }\n        _5888 = _5902;\n    }\n    float tx = _5888;\n    float _5919;\n    if (_5878 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5919 = (1.0f - _5861) / _5878;\n    }\n    else\n    {\n        float _5932;\n        if (_5878 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5932 = ((-1.0f) - _5861) / _5878;\n        }\n        else\n        {\n            _5932 = 1000000015047466219876688855040.0f;\n        }\n        _5919 = _5932;\n    }\n    float ty = _5919;\n    float _5948;\n    if (_5882 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5948 = (1.0f - _5868) / _5882;\n    }\n    else\n    {\n        float _5961;\n        if (_5882 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5961 = ((-1.0f) - _5868) / _5882;\n        }\n        else\n        {\n            _5961 = 1000000015047466219876688855040.0f;\n        }\n        _5948 = _5961;\n    }\n    float _5973 = tx;\n    float _5976 = (_5973 > 0.0f) ? _5973 : 1000000015047466219876688855040.0f;\n    tx = _5976;\n    float _5977 = ty;\n    float _5980 = (_5977 > 0.0f) ? _5977 : 1000000015047466219876688855040.0f;\n    ty = _5980;\n    float _5990 = min(_5976, min(_5980, (_5948 > 0.0f) ? _5948 : 1000000015047466219876688855040.0f));\n    if (_5990 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6006 = (fa_world_pos + (d * _5990)) - posw.xyz;\n    float3 _6011;\n    if (dot(_6006, _6006) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6011 = normalize(_6006);\n    }\n    else\n    {\n        _6011 = d;\n    }\n    return _6011;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5687;\n    if (lv == 0)\n    {\n        _5687 = 0.0f;\n    }\n    else\n    {\n        _5687 = res + 2.0f;\n    }\n    float _5697;\n    if (lv == 0)\n    {\n        _5697 = 0.0f;\n    }\n    else\n    {\n        _5697 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5687, _5697)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5743;\n    if (res > 64.5f)\n    {\n        _5743 = 5.0f;\n    }\n    else\n    {\n        _5743 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5758 = clamp(rough, 0.0f, 1.0f) * (_5743 - 1.0f);\n    int _5765 = int(min(floor(_5758), _5743 - 2.0f));\n    float _5770 = _5758 - float(_5765);\n    float3 param = d;\n    float2 _5774 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5765;\n    float2 param_4 = _5774;\n    float3 _5784 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5770 < 0.00200000009499490261077880859375f)\n    {\n        return _5784;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5765 + 1;\n    float2 param_8 = _5774;\n    return lerp(_5784, fa_probe_level(param_5, param_6, param_7, param_8), _5770.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6037 = (1.0f - _854_fa_rpa_tile.w) - _854_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6041 = _6037 > 0.0005000000237487256526947021484375f;\n    bool _6047;\n    if (_6041)\n    {\n        _6047 = _854_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6047 = _6041;\n    }\n    if (_6047)\n    {\n        float _6053 = rough * rough;\n        float _6082 = 0.60000002384185791015625f * _6053;\n        outc = lerp(lerp(_854_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_854_fa_env_horizon.xyz, _854_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6053)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6082, 0.0500000007450580596923828125f + _6082, d.y).xxx), ((_854_fa_env_sky.xyz + _854_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6053 * 0.60000002384185791015625f).xxx) * _6037;\n    }\n    float4 _6146;\n    float4 _6167;\n    float4 _6181;\n    float4 _6195;\n    float4 _6209;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _854_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6037;\n        bool _6136;\n        if (_6041)\n        {\n            _6136 = _854_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6136 = _6041;\n        }\n        bool run = _6136;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6146 = _854_fa_rpa_tile;\n            }\n            else\n            {\n                _6146 = _854_fa_rpb_tile;\n            }\n            origin = _6146.xy;\n            res = _6146.z;\n            wgt = _6146.w;\n            run = _6146.w > 0.0f;\n            if (t == 1)\n            {\n                _6167 = _854_fa_rpa_pos;\n            }\n            else\n            {\n                _6167 = _854_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6181 = _854_fa_rpa_bx;\n            }\n            else\n            {\n                _6181 = _854_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6195 = _854_fa_rpa_by;\n            }\n            else\n            {\n                _6195 = _854_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6209 = _854_fa_rpa_bz;\n            }\n            else\n            {\n                _6209 = _854_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6167;\n                float4 param_2 = _6181;\n                float4 param_3 = _6195;\n                float4 param_4 = _6209;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _6975 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6975, _6975) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_6975), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _7003;\n            if (L.aniso >= 0.0f)\n            {\n                _7003 = L.b;\n            }\n            else\n            {\n                _7003 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_7003, v), _7003), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7034 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7034.x) + (L.f90.xxx * _7034.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7104 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7104.x) + _7104.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_854_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_854_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _7971 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _7975 = fa_xm_origin(param_1);\n    float2 _7981 = (uv * _7971) - 0.5f.xx;\n    float2 _7984 = frac(_7981);\n    float2 _7987 = floor(_7981);\n    float2 param_2 = _7971;\n    float2 param_3 = _7975;\n    float2 param_4 = _7987;\n    float2 param_5 = _7971;\n    float2 param_6 = _7975;\n    float2 param_7 = _7987 + float2(1.0f, 0.0f);\n    float2 param_8 = _7971;\n    float2 param_9 = _7975;\n    float2 param_10 = _7987 + float2(0.0f, 1.0f);\n    float2 param_11 = _7971;\n    float2 param_12 = _7975;\n    float2 param_13 = _7987 + 1.0f.xx;\n    float3 _8029 = _7984.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8029), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8029), _7984.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _8048 = max(_854_fa_tr_b.w - 1.0f, 0.0f);\n    float _8052 = clamp(lod, 0.0f, _8048);\n    int _8056 = int(floor(_8052));\n    int param = _8056;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _8066 = float(_8056);\n    float _8067 = _8052 - _8066;\n    bool _8069 = _8067 > 0.001000000047497451305389404296875f;\n    bool _8076;\n    if (_8069)\n    {\n        _8076 = _8066 < _8048;\n    }\n    else\n    {\n        _8076 = _8069;\n    }\n    if (_8076)\n    {\n        int param_2 = _8056 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _8067.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _8102 = fa_env_brdf(param, param_1);\n    float3 _8126 = ((1.0f.xxx - clamp((f0 * _8102.x) + (f90.xxx * _8102.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _8126;\n    float _8132 = max(s.thickness, 0.0f);\n    bool _8137 = _8132 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _8137)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _8132);\n    }\n    bool _8162 = _854_fa_tr_a.w > 1.5f;\n    bool _8168;\n    if (_8162)\n    {\n        _8168 = _854_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _8168 = _8162;\n    }\n    bool _8175;\n    if (!_8168)\n    {\n        _8175 = _854_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _8175 = _8168;\n    }\n    if (_8175)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _8190 = float4(fa_world_pos, 1.0f);\n    float _8195 = dot(_854_fa_ct_vpw, _8190);\n    float2 uv0 = 0.5f.xx;\n    if (_8195 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _8213 = float2(dot(_854_fa_ct_vpx, _8190), dot(_854_fa_ct_vpy, _8190)) / _8195.xx;\n        float _8221;\n        if (_854_fa_ct_a.y > 0.5f)\n        {\n            _8221 = (_8213.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8221 = 0.5f - (_8213.y * 0.5f);\n        }\n        uv0 = float2((_8213.x * 0.5f) + 0.5f, _8221);\n    }\n    if (_854_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _8242 = fa_xm_size(param_2);\n        float2 _8250 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _8242);\n        if (fa_screen_tex.Load(int3(int2(_8250), 0)).w > 0.5f)\n        {\n            int _8270 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8293 = abs(dx) > _8270;\n                    bool _8301;\n                    if (!_8293)\n                    {\n                        _8301 = abs(dy) > _8270;\n                    }\n                    else\n                    {\n                        _8301 = _8293;\n                    }\n                    if (_8301)\n                    {\n                        continue;\n                    }\n                    float4 _8322 = fa_screen_tex.Load(int3(int2(clamp(_8250 + float2(float(dx), float(dy)), 0.0f.xx, _8242 - 1.0f.xx)), 0));\n                    if (_8322.w > 0.5f)\n                    {\n                        acc += _8322.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _8126 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_8137)\n    {\n        float4 _8370 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _8132), 1.0f);\n        float _8375 = dot(_854_fa_ct_vpw, _8370);\n        uv = 0.5f.xx;\n        if (_8375 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _8392 = float2(dot(_854_fa_ct_vpx, _8370), dot(_854_fa_ct_vpy, _8370)) / _8375.xx;\n            float _8400;\n            if (_854_fa_ct_a.y > 0.5f)\n            {\n                _8400 = (_8392.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _8400 = 0.5f - (_8392.y * 0.5f);\n            }\n            uv = float2((_8392.x * 0.5f) + 0.5f, _8400);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_854_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2553_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2553_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4837 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4840;\n            if (_4837 == 0)\n            {\n                _4840 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4848;\n                if (_4837 == 1)\n                {\n                    _4848 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4856;\n                    if (_4837 == 2)\n                    {\n                        _4856 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4864;\n                        if (_4837 == 3)\n                        {\n                            _4864 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4874 = (_4837 == 4).xxx;\n                            _4864 = float3(_4874.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4874.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4874.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4856 = _4864;\n                    }\n                    _4848 = _4856;\n                }\n                _4840 = _4848;\n            }\n            paint = lerp(_4840, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4896 = int(_2553_fa_shadow_cfg.x + 0.5f);\n    float _4906 = dot(world - _2553_fa_shadow_eye.xyz, _2553_fa_shadow_fwd.xyz);\n    float3 tint_1 = 0.3499999940395355224609375f.xxx;\n    bool _4909 = _4896 > 0;\n    bool _4918;\n    if (_4909)\n    {\n        int param = _4896 - 1;\n        _4918 = _4906 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4918 = _4909;\n    }\n    if (_4918)\n    {\n        tint_1 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4922 = _4896 > 1;\n        bool _4929;\n        if (_4922)\n        {\n            _4929 = _4906 > _2553_fa_shadow_split.x;\n        }\n        else\n        {\n            _4929 = _4922;\n        }\n        if (_4929)\n        {\n            tint_1 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4933 = _4896 > 2;\n        bool _4940;\n        if (_4933)\n        {\n            _4940 = _4906 > _2553_fa_shadow_split.y;\n        }\n        else\n        {\n            _4940 = _4933;\n        }\n        if (_4940)\n        {\n            tint_1 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4944 = _4896 > 3;\n        bool _4951;\n        if (_4944)\n        {\n            _4951 = _4906 > _2553_fa_shadow_split.z;\n        }\n        else\n        {\n            _4951 = _4944;\n        }\n        if (_4951)\n        {\n            tint_1 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint_1, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _9798 = int2(frag) & int2(3, 3);\n    int _9801 = _9798.x;\n    int _9804 = _9798.y;\n    int _9805 = _9804 & 1;\n    int _9818 = _9804 >> 1;\n    return (float((4 * ((2 * ((_9801 & 1) ^ _9805)) + _9805)) + ((2 * ((_9801 >> 1) ^ _9818)) + _9818)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _9841 = _854_fa_retro.z > 0.5f;\n    if (_9841)\n    {\n        float3 param = c;\n        float3 _9846 = fa_linear_to_srgb(param);\n        c = _9846;\n    }\n    float _9851 = exp2(_854_fa_retro.x) - 1.0f;\n    float _9856;\n    if (_854_fa_retro.y > 0.5f)\n    {\n        float _9866;\n        if (gl_FragCoord.x >= _854_fa_stereo_px.x)\n        {\n            _9866 = _854_fa_stereo_px.x;\n        }\n        else\n        {\n            _9866 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_9866, 0.0f);\n        _9856 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9856 = 0.5f;\n    }\n    c = floor((c * _9851) + _9856.xxx) / _9851.xxx;\n    if (_9841)\n    {\n        float3 param_2 = c;\n        float3 _9896 = fa_srgb_to_linear(param_2);\n        c = _9896;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _12605 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _12605 = -_12605;\n    }\n    float2 param = fa_uv;\n    float2 _11711 = fa_retro_uv(param);\n    bool _11718 = _854_fa_stereo_px.x > 0.0f;\n    bool _11726;\n    if (_11718)\n    {\n        _11726 = gl_FragCoord.x >= _854_fa_stereo_px.x;\n    }\n    else\n    {\n        _11726 = _11718;\n    }\n    float4 _11727;\n    if (_11726)\n    {\n        _11727 = _854_fa_camera_pos_r;\n    }\n    else\n    {\n        _11727 = _854_fa_camera_pos;\n    }\n    float3 _11739 = normalize(_11727.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _12618 = { fa_world_pos, _12605, fa_world_tangent, _11711, fa_vertex_color, _11739, gl_FrontFacing };\n    SurfaceInput param_2 = _12618;\n    Surface _11747 = fa_standard_surface(param_2);\n    float3 _12636 = _11747.albedo;\n    float _12637 = _11747.alpha;\n    float3 _12638 = _11747.normal;\n    float _12639 = _11747.metallic;\n    float _12640 = _11747.roughness;\n    float _12641 = _11747.occlusion;\n    float3 _12642 = _11747.emission;\n    float _12643 = _11747.clearcoat;\n    float _12644 = _11747.clearcoat_roughness;\n    float3 _12645 = _11747.sheen_color;\n    float _12646 = _11747.sheen_roughness;\n    float _12647 = _11747.anisotropy;\n    float _12648 = _11747.anisotropy_rotation;\n    float _12649 = _11747.specular;\n    float _12650 = _11747.ior;\n    float3 _12651 = _11747.specular_color;\n    float _12652 = _11747.transmission;\n    float _12653 = _11747.thickness;\n    float3 _12654 = _11747.attenuation_color;\n    float _12655 = _11747.attenuation_distance;\n    float _12656 = _11747.hair;\n    float _12657 = _11747.hair_shift;\n    float _12658 = _11747.hair_secondary_shift;\n    float3 _12659 = _11747.hair_secondary_color;\n    float _12660 = _11747.hair_wrap;\n    float2 _12661 = _11747.hair_flow;\n    SurfaceInput _12626 = { fa_world_pos, _12605, fa_world_tangent, _11711, fa_vertex_color, _11739, gl_FrontFacing };\n    SurfaceInput param_3 = _12626;\n    Surface param_4 = _11747;\n    surface(param_3, param_4);\n    _12636 = param_4.albedo;\n    _12637 = param_4.alpha;\n    _12638 = param_4.normal;\n    _12639 = param_4.metallic;\n    _12640 = param_4.roughness;\n    _12641 = param_4.occlusion;\n    _12642 = param_4.emission;\n    _12643 = param_4.clearcoat;\n    _12644 = param_4.clearcoat_roughness;\n    _12645 = param_4.sheen_color;\n    _12646 = param_4.sheen_roughness;\n    _12647 = param_4.anisotropy;\n    _12648 = param_4.anisotropy_rotation;\n    _12649 = param_4.specular;\n    _12650 = param_4.ior;\n    _12651 = param_4.specular_color;\n    _12652 = param_4.transmission;\n    _12653 = param_4.thickness;\n    _12654 = param_4.attenuation_color;\n    _12655 = param_4.attenuation_distance;\n    _12656 = param_4.hair;\n    _12657 = param_4.hair_shift;\n    _12658 = param_4.hair_secondary_shift;\n    _12659 = param_4.hair_secondary_color;\n    _12660 = param_4.hair_wrap;\n    _12661 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _12605;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _12636 = param_7;\n    _12638 = param_8;\n    if (_854_fa_emissive.w < 0.5f)\n    {\n        Surface _12767 = { _12636, _12637, _12638, _12639, _12640, _12641, _12642, _12643, _12644, _12645, _12646, _12647, _12648, _12649, _12650, _12651, _12652, _12653, _12654, _12655, _12656, _12657, _12658, _12659, _12660, _12661 };\n        Surface param_9 = _12767;\n        float3 param_10 = _12605;\n        fa_apply_weather(param_9, param_10);\n        _12636 = param_9.albedo;\n        _12637 = param_9.alpha;\n        _12638 = param_9.normal;\n        _12639 = param_9.metallic;\n        _12640 = param_9.roughness;\n        _12641 = param_9.occlusion;\n        _12642 = param_9.emission;\n        _12643 = param_9.clearcoat;\n        _12644 = param_9.clearcoat_roughness;\n        _12645 = param_9.sheen_color;\n        _12646 = param_9.sheen_roughness;\n        _12647 = param_9.anisotropy;\n        _12648 = param_9.anisotropy_rotation;\n        _12649 = param_9.specular;\n        _12650 = param_9.ior;\n        _12651 = param_9.specular_color;\n        _12652 = param_9.transmission;\n        _12653 = param_9.thickness;\n        _12654 = param_9.attenuation_color;\n        _12655 = param_9.attenuation_distance;\n        _12656 = param_9.hair;\n        _12657 = param_9.hair_shift;\n        _12658 = param_9.hair_secondary_shift;\n        _12659 = param_9.hair_secondary_color;\n        _12660 = param_9.hair_wrap;\n        _12661 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_854_fa_emissive.w > 0.5f)\n    {\n        result = _12636;\n    }\n    else\n    {\n        float3 _11799 = normalize(_12638);\n        float _11806 = clamp(_12639, 0.0f, 1.0f);\n        float _11810 = clamp(_12640, 0.0500000007450580596923828125f, 1.0f);\n        float _11814 = _11810 * _11810;\n        float _11818 = _11814 * _11814;\n        float _11823 = max(dot(_11799, _11739), 9.9999997473787516355514526367188e-05f);\n        float _11829 = 1.0f - _11806;\n        float _11830 = clamp(_12652, 0.0f, 1.0f) * _11829;\n        float3 _11839 = (_12636 * _11829) * (1.0f - _11830);\n        float3 _11846 = lerp(0.039999999105930328369140625f.xxx, _12636, _11806.xxx);\n        float3 f0 = _11846;\n        SurfaceInput _12634 = { fa_world_pos, _12605, fa_world_tangent, _11711, fa_vertex_color, _11739, gl_FrontFacing };\n        SurfaceInput param_11 = _12634;\n        Surface _12820 = { _12636, _12637, _12638, _12639, _12640, _12641, _12642, _12643, _12644, _12645, _12646, _12647, _12648, _12649, _12650, _12651, _12652, _12653, _12654, _12655, _12656, _12657, _12658, _12659, _12660, _12661 };\n        Surface param_12 = _12820;\n        float3 param_13 = _11799;\n        float3 param_14 = _11739;\n        float param_15 = _11806;\n        float param_16 = _11810;\n        float3 param_17 = _11846;\n        FaLayers _11862 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _11799;\n        float3 lit = (fa_indirect_diffuse(param_18) * _11839) * _12641;\n        if (_11862.on)\n        {\n            lit *= _11862.base_scale;\n        }\n        int _11884 = fa_cl_ndir + fa_cl_local;\n        float3 _11937;\n        float _12008;\n        for (int ln = 0; ln < _11884; ln++)\n        {\n            int param_19 = ln;\n            int _11897 = fa_cl_light(param_19);\n            int param_20 = _11897;\n            if (fa_baked_keep(param_20) <= 0.0f)\n            {\n                continue;\n            }\n            float3 sgn = _12605;\n            bool _11910 = _854_fa_leaf_a.x > 0.0f;\n            bool _11917;\n            if (_11910)\n            {\n                int param_21 = _11897;\n                _11917 = fa_light_type(param_21) < 2.5f;\n            }\n            else\n            {\n                _11917 = _11910;\n            }\n            if (_11917)\n            {\n                int param_22 = _11897;\n                float3 param_23 = fa_world_pos;\n                float3 param_24 = _12605;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24);\n            }\n            bool _11936;\n            if (_11862.on)\n            {\n                _11936 = _11862.coat > 0.0f;\n            }\n            else\n            {\n                _11936 = _11862.on;\n            }\n            if (_11936)\n            {\n                _11937 = _11862.nc;\n            }\n            else\n            {\n                _11937 = _11799;\n            }\n            bool _11957;\n            if (!_11910)\n            {\n                _11957 = _11862.on && _11862.hair_on;\n            }\n            else\n            {\n                _11957 = _11910;\n            }\n            int param_25 = _11897;\n            float3 param_26 = fa_world_pos;\n            float3 param_27 = sgn;\n            float3 param_28 = _11799;\n            float3 param_29 = _11937;\n            bool param_30 = _11957;\n            LightSample _11972 = fa_light_shadowed(param_25, param_26, param_27, param_28, param_29, param_30);\n            float _11979 = dot(_11799, _11972.direction);\n            float _11980 = max(_11979, 0.0f);\n            float _11986 = _11972.attenuation * _11972.shadow;\n            float3 _11991 = normalize(_11972.direction + _11739);\n            float _11996 = max(dot(_11799, _11991), 0.0f);\n            float _12001 = max(dot(_11739, _11991), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_11862.on)\n                {\n                    _12008 = _11862.f90;\n                }\n                else\n                {\n                    _12008 = 1.0f;\n                }\n                int param_31 = _11897;\n                float3 param_32 = fa_world_pos;\n                float3 param_33 = _11799;\n                float3 param_34 = _11739;\n                float3 param_35 = _11839;\n                float3 param_36 = f0;\n                float param_37 = _12008;\n                float param_38 = _11810;\n                float param_39 = _11823;\n                float param_40 = _11986;\n                float3 area = fa_area_shade(param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40);\n                if (_11862.on)\n                {\n                    FaLayers param_41 = _11862;\n                    float3 param_42 = area;\n                    int param_43 = _11897;\n                    float3 param_44 = _11799;\n                    float3 param_45 = _11739;\n                    float3 param_46 = _11972.direction;\n                    float param_47 = _11823;\n                    float param_48 = _11986;\n                    area = fa_area_layers(param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_11862.on)\n                {\n                    FaLayers param_49 = _11862;\n                    float3 param_50 = _11839;\n                    float3 param_51 = f0;\n                    float3 param_52 = _11799;\n                    float3 param_53 = _11739;\n                    float3 param_54 = _11972.direction;\n                    float3 param_55 = _11991;\n                    float param_56 = _11980;\n                    float param_57 = _11823;\n                    float param_58 = _11996;\n                    float param_59 = _12001;\n                    float param_60 = _11814;\n                    float param_61 = _11818;\n                    int param_62 = _11897;\n                    lit += (fa_layers_light(param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61) * ((fa_light_rgb(param_62) * fa_light_tint) * _11986));\n                }\n                else\n                {\n                    float _12110 = ((_11996 * _11996) * (_11818 - 1.0f)) + 1.0f;\n                    int param_63 = _11897;\n                    lit += (((_11839 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _12001, 5.0f))) * (((_11818 / ((3.1415927410125732421875f * _12110) * _12110)) * (0.5f / max(lerp((2.0f * _11980) * _11823, _11980 + _11823, _11814), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _11980))) * (fa_light_rgb(param_63) * fa_light_tint)) * (_11980 * _11986));\n                }\n            }\n            if (_11910 && (!fa_light_is_area))\n            {\n                float _12178 = clamp(-_11979, 0.0f, 1.0f);\n                if (_12178 > 0.0f)\n                {\n                    int param_64 = _11897;\n                    lit += (((_11839 * _854_fa_leaf_b.xyz) * (fa_light_rgb(param_64) * fa_light_tint)) * (((_11986 * _12178) * pow(clamp(dot(_11739, -_11972.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _854_fa_leaf_a.y)) * _854_fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_65 = _11862;\n        float3 param_66 = _11799;\n        float3 param_67 = _11739;\n        float3 param_68 = f0;\n        float param_69 = _11810;\n        float param_70 = _12641;\n        lit += fa_layers_ibl(param_65, param_66, param_67, param_68, param_69, param_70);\n        if (_11830 > 0.0f)\n        {\n            float _12239;\n            if (_11862.on)\n            {\n                _12239 = _11862.f90;\n            }\n            else\n            {\n                _12239 = 1.0f;\n            }\n            float _12247;\n            if (_11862.on)\n            {\n                _12247 = _11862.base_scale;\n            }\n            else\n            {\n                _12247 = 1.0f;\n            }\n            Surface _12847 = { _12636, _12637, _12638, _12639, _12640, _12641, _12642, _12643, _12644, _12645, _12646, _12647, _12648, _12649, _12650, _12651, _12652, _12653, _12654, _12655, _12656, _12657, _12658, _12659, _12660, _12661 };\n            Surface param_71 = _12847;\n            float3 param_72 = _11799;\n            float3 param_73 = _11739;\n            float param_74 = _11810;\n            float3 param_75 = f0;\n            float param_76 = _12239;\n            float param_77 = _12247;\n            float param_78 = _11830;\n            float param_79 = fa_tr_blend;\n            float3 _12271 = fa_transmitted(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, param_79);\n            fa_tr_blend = param_79;\n            lit += _12271;\n        }\n        result = lit;\n    }\n    float3 _12278 = result;\n    float3 _12279 = _12278 + _12642;\n    result = _12279;\n    float3 param_80 = _12279;\n    float3 param_81 = fa_world_pos;\n    result = fa_shadow_debug(param_80, param_81);\n    bool _12288 = _854_fa_fog.w > 0.0f;\n    bool _12295;\n    if (!_12288)\n    {\n        _12295 = _854_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _12295 = _12288;\n    }\n    if (_12295)\n    {\n        bool _12311;\n        if (_11718)\n        {\n            _12311 = gl_FragCoord.x >= _854_fa_stereo_px.x;\n        }\n        else\n        {\n            _12311 = _11718;\n        }\n        float4 _12312;\n        if (_12311)\n        {\n            _12312 = _854_fa_camera_pos_r;\n        }\n        else\n        {\n            _12312 = _854_fa_camera_pos;\n        }\n        float3 _12322 = fa_world_pos - _12312.xyz;\n        float _12328 = dot(_12322, _854_fa_fog_c.xyz);\n        bool _12332 = _854_fa_fog_c.w > 0.5f;\n        float _12333;\n        if (_12332)\n        {\n            _12333 = _12328;\n        }\n        else\n        {\n            _12333 = length(_12322);\n        }\n        float _12345 = _12333 - _854_fa_fog_b.x;\n        if (_12345 > 0.0f)\n        {\n            float _12354 = _854_fa_fog.w * _12345;\n            float tau = _12354 * _12354;\n            if (_854_fa_fog_b.y > 0.0f)\n            {\n                float _12370;\n                if (_12332)\n                {\n                    _12370 = fa_world_pos.y - (_854_fa_fog_c.y * _12328);\n                }\n                else\n                {\n                    bool _12390;\n                    if (_11718)\n                    {\n                        _12390 = gl_FragCoord.x >= _854_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _12390 = _11718;\n                    }\n                    float4 _12391;\n                    if (_12390)\n                    {\n                        _12391 = _854_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _12391 = _854_fa_camera_pos;\n                    }\n                    _12370 = _12391.y;\n                }\n                float _12410 = lerp(_12370, fa_world_pos.y, clamp(_854_fa_fog_b.x / _12333, 0.0f, 1.0f));\n                float _12414 = fa_world_pos.y - _12410;\n                float _12419 = _12410 - _854_fa_fog_b.z;\n                float _12424 = fa_world_pos.y - _854_fa_fog_b.z;\n                bool _12427 = _12419 <= 0.0f;\n                bool _12428 = !_12427;\n                bool _12434;\n                if (_12428)\n                {\n                    _12434 = _854_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12434 = _12427;\n                }\n                float _12435;\n                if (_12434)\n                {\n                    _12435 = _854_fa_fog_b.y;\n                }\n                else\n                {\n                    _12435 = _854_fa_fog_b.y * exp(-min(_854_fa_fog_b.w * _12419, 80.0f));\n                }\n                bool _12462;\n                if (_12428)\n                {\n                    _12462 = _854_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12462 = _12427;\n                }\n                float _12463;\n                if (_12462)\n                {\n                    _12463 = _854_fa_fog_b.y * _12419;\n                }\n                else\n                {\n                    _12463 = (_854_fa_fog_b.y * (1.0f - exp(-min(_854_fa_fog_b.w * _12419, 80.0f)))) / _854_fa_fog_b.w;\n                }\n                bool _12488 = _12424 <= 0.0f;\n                bool _12495;\n                if (!_12488)\n                {\n                    _12495 = _854_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12495 = _12488;\n                }\n                float _12496;\n                if (_12495)\n                {\n                    _12496 = _854_fa_fog_b.y * _12424;\n                }\n                else\n                {\n                    _12496 = (_854_fa_fog_b.y * (1.0f - exp(-min(_854_fa_fog_b.w * _12424, 80.0f)))) / _854_fa_fog_b.w;\n                }\n                float _12523;\n                if (abs(_12414) < 0.001000000047497451305389404296875f)\n                {\n                    _12523 = _12435;\n                }\n                else\n                {\n                    _12523 = (_12496 - _12463) / _12414;\n                }\n                tau += (_12345 * max(_12523, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_854_fa_retro.w > 0.5f)\n            {\n                f = clamp((_12333 - _854_fa_retro_b.x) / max(_854_fa_retro_b.y - _854_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _854_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _12576 = 1.0f - fa_tr_blend;\n        result /= _12576.xxx;\n        _12637 *= _12576;\n    }\n    if (_854_fa_retro.x > 0.0f)\n    {\n        float3 param_82 = result;\n        float3 _12593 = fa_retro_depth(param_82);\n        result = _12593;\n    }\n    fa_frag_color = float4(result, _12637);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_854",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2553",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9714",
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
            "inst_name": "_854",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2553",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9714",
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
            "inst_name": "_854",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2553",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9714",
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
            "inst_name": "_854",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2553",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9714",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _152_boost : packoffset(c0);\n    float _152_fa_pad0 : packoffset(c0.y);\n    float _152_fa_pad1 : packoffset(c0.z);\n    float _152_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _238_fa_camera_pos : packoffset(c0);\n    float4 _238_fa_ambient : packoffset(c1);\n    float4 _238_fa_base_color : packoffset(c2);\n    float4 _238_fa_emissive : packoffset(c3);\n    float4 _238_fa_model_emissive : packoffset(c4);\n    float4 _238_fa_pbr : packoffset(c5);\n    float4 _238_fa_maps : packoffset(c6);\n    float4 _238_fa_fog : packoffset(c7);\n    float4 _238_fa_fog_b : packoffset(c8);\n    float4 _238_fa_fog_c : packoffset(c9);\n    float4 _238_fa_counts : packoffset(c10);\n    float4 _238_fa_env_sky : packoffset(c11);\n    float4 _238_fa_env_horizon : packoffset(c12);\n    float4 _238_fa_time : packoffset(c13);\n    float4 _238_fa_cl_vpx : packoffset(c14);\n    float4 _238_fa_cl_vpy : packoffset(c15);\n    float4 _238_fa_cl_vpw : packoffset(c16);\n    float4 _238_fa_cl_fwd : packoffset(c17);\n    float4 _238_fa_cl_grid : packoffset(c18);\n    float4 _238_fa_cl_info : packoffset(c19);\n    float4 _238_fa_layers_a : packoffset(c20);\n    float4 _238_fa_layers_b : packoffset(c21);\n    float4 _238_fa_layers_c : packoffset(c22);\n    float4 _238_fa_layers_d : packoffset(c23);\n    float4 _238_fa_ct_a : packoffset(c24);\n    float4 _238_fa_ct_b : packoffset(c25);\n    float4 _238_fa_ct_vpx : packoffset(c26);\n    float4 _238_fa_ct_vpy : packoffset(c27);\n    float4 _238_fa_ct_vpw : packoffset(c28);\n    float4 _238_fa_ct_fwd : packoffset(c29);\n    float4 _238_fa_tr_a : packoffset(c30);\n    float4 _238_fa_tr_b : packoffset(c31);\n    float4 _238_fa_probe_sh[9] : packoffset(c32);\n    float4 _238_fa_atlas : packoffset(c41);\n    float4 _238_fa_rpa_tile : packoffset(c42);\n    float4 _238_fa_rpa_pos : packoffset(c43);\n    float4 _238_fa_rpa_bx : packoffset(c44);\n    float4 _238_fa_rpa_by : packoffset(c45);\n    float4 _238_fa_rpa_bz : packoffset(c46);\n    float4 _238_fa_rpb_tile : packoffset(c47);\n    float4 _238_fa_rpb_pos : packoffset(c48);\n    float4 _238_fa_rpb_bx : packoffset(c49);\n    float4 _238_fa_rpb_by : packoffset(c50);\n    float4 _238_fa_rpb_bz : packoffset(c51);\n    float4 _238_fa_gi : packoffset(c52);\n    float4 _238_fa_gi_px : packoffset(c53);\n    float4 _238_fa_retro : packoffset(c54);\n    float4 _238_fa_retro_b : packoffset(c55);\n    float4 _238_fa_layers_e : packoffset(c56);\n    float4 _238_fa_layers_f : packoffset(c57);\n    float4 _238_fa_leaf_a : packoffset(c58);\n    float4 _238_fa_leaf_b : packoffset(c59);\n    float4 _238_fa_weather : packoffset(c60);\n    float4 _238_fa_weather2 : packoffset(c61);\n    float4 _238_fa_weather3 : packoffset(c62);\n    float4 _238_fa_weather4 : packoffset(c63);\n    float4 _238_fa_camera_pos_r : packoffset(c64);\n    float4 _238_fa_stereo_px : packoffset(c65);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float fa_pre_depth : TEXCOORD7;\n    float3 fa_pre_r0 : TEXCOORD8;\n    float3 fa_pre_r1 : TEXCOORD9;\n    float3 fa_pre_r2 : TEXCOORD10;\n    float3 fa_vel_cur : TEXCOORD11;\n    float3 fa_vel_prev : TEXCOORD12;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_footprint;\nstatic float raise;\nstatic float4 tint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _243;\n    if (_238_fa_retro_b.z > 0.5f)\n    {\n        _243 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _243 = uv;\n    }\n    return _243;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _221 = fa_linear_to_srgb(param);\n        c = _221;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _230 = fa_srgb_to_linear(param_1);\n            c = _230;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _74;\n    if (i.front_facing)\n    {\n        _74 = i.world_normal;\n    }\n    else\n    {\n        _74 = -i.world_normal;\n    }\n    float3 _98 = normalize(i.world_tangent.xyz - (_74 * dot(_74, i.world_tangent.xyz)));\n    float3 _126 = normalize(((_98 * m.x) + ((cross(_74, _98) * i.world_tangent.w) * m.y)) + (_74 * m.z));\n    float3 _129;\n    if (i.front_facing)\n    {\n        _129 = _126;\n    }\n    else\n    {\n        _129 = -_126;\n    }\n    return _129;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _238_fa_env_horizon.w);\n    float param = _238_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _295 = fa_tex_fix(param_2, param_3);\n    float4 _1006 = base_t;\n    _1006.x = _295.x;\n    _1006.y = _295.y;\n    _1006.z = _295.z;\n    base_t = _1006;\n    float4 _311 = (_1006 * _238_fa_base_color) * i.vertex_color;\n    float3 _949 = i.world_normal;\n    float2 _972 = 0.0f.xx;\n    if (_238_fa_maps.z > 0.5f)\n    {\n        float param_4 = _238_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _238_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _349 = fa_tex_fix(param_6, param_7);\n        float3 m = (_349 * 2.0f) - 1.0f.xxx;\n        bool _357 = _238_fa_layers_f.w > 0.5f;\n        bool _364;\n        if (_357)\n        {\n            _364 = _238_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _364 = _357;\n        }\n        if (_364)\n        {\n            _972 = m.xy;\n        }\n        else\n        {\n            float3 _373 = m;\n            float2 _375 = _373.xy * _238_fa_maps.x;\n            float3 _1014 = _373;\n            _1014.x = _375.x;\n            _1014.y = _375.y;\n            m = _1014;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1014;\n            _949 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _238_fa_env_horizon.w);\n    float param_10 = _238_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _406 = fa_tex_fix(param_12, param_13);\n    float4 _1017 = mrt;\n    _1017.x = _406.x;\n    _1017.y = _406.y;\n    _1017.z = _406.z;\n    mrt = _1017;\n    float4 _438 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _238_fa_env_horizon.w);\n    float param_14 = _238_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _438.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _450 = fa_tex_fix(param_16, param_17);\n    float param_18 = _238_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _238_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _482 = fa_tex_fix(param_20, param_21);\n    float _954 = _238_fa_layers_a.x;\n    float _955 = _238_fa_layers_a.y;\n    float _958 = _238_fa_layers_a.z;\n    float _957 = _238_fa_layers_b.w;\n    float _960 = _238_fa_layers_c.x;\n    if (_238_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_238_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _954 *= _450.y;\n            _955 *= _450.z;\n            _957 *= _438.w;\n        }\n        if (_238_fa_layers_c.z > 1.5f)\n        {\n            _958 *= mrt.x;\n            _960 *= mrt.w;\n        }\n    }\n    Surface _999 = { _311.xyz, _311.w, _949, clamp(_238_fa_pbr.x * _406.z, 0.0f, 1.0f), clamp(_238_fa_pbr.y * _406.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_238_fa_maps.y * (_450.x - 1.0f)), _238_fa_emissive.xyz + (_238_fa_model_emissive.xyz * _482), _954, _955, _238_fa_layers_b.xyz, _957, _958, _238_fa_layers_a.w, _960, _238_fa_layers_c.y, _238_fa_layers_d.xyz, _238_fa_tr_a.x, _238_fa_tr_a.y, _238_fa_tr_b.xyz, _238_fa_tr_a.z, _238_fa_layers_e.x, _238_fa_layers_e.y, _238_fa_layers_e.z, _238_fa_layers_f.xyz, _238_fa_layers_e.w, _972 };\n    return _999;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * _152_boost);\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _820 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _820 = -_820;\n    }\n    float2 param = fa_uv;\n    float2 _652 = fa_retro_uv(param);\n    bool _660 = _238_fa_stereo_px.x > 0.0f;\n    bool _668;\n    if (_660)\n    {\n        _668 = gl_FragCoord.x >= _238_fa_stereo_px.x;\n    }\n    else\n    {\n        _668 = _660;\n    }\n    float4 _669;\n    if (_668)\n    {\n        _669 = _238_fa_camera_pos_r;\n    }\n    else\n    {\n        _669 = _238_fa_camera_pos;\n    }\n    float3 _682 = normalize(_669.xyz - fa_world_pos);\n    SurfaceInput _833 = { fa_world_pos, _820, fa_world_tangent, _652, fa_vertex_color, _682, gl_FrontFacing };\n    SurfaceInput param_1 = _833;\n    SurfaceInput _841 = { fa_world_pos, _820, fa_world_tangent, _652, fa_vertex_color, _682, gl_FrontFacing };\n    SurfaceInput param_2 = _841;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _697 = normalize(param_3.normal);\n    float3 _712 = normalize(float3(dot(fa_pre_r0, _697), dot(fa_pre_r1, _697), dot(fa_pre_r2, _697)));\n    float _724 = _712.z;\n    float2 e = _712.xy / ((abs(_712.x) + abs(_712.y)) + abs(_724)).xx;\n    if (_724 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _767 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _774;\n    if (_767)\n    {\n        _774 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _774 = _767;\n    }\n    if (_774)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_152",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_238",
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
            "inst_name": "_152",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_238",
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
            "inst_name": "_152",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_238",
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
            "inst_name": "_152",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_238",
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
