{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "960053890b56f28079771aa7899e13dbaa378394e4a1287cc883eda2dca290db",
  "slang": "hlsl5",
  "params": [
    "outlineColor",
    "outlineWidth"
  ],
  "textures": [
    "outlineMask"
  ],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _69_fa_view_proj : packoffset(c0);\n    row_major float4x4 _69_fa_light_vp : packoffset(c4);\n    float4 _69_fa_uv_scale : packoffset(c8);\n    float4 _69_fa_time : packoffset(c9);\n    float4 _69_fa_lm_so : packoffset(c10);\n    float4 _69_fa_retro : packoffset(c11);\n    float4 _69_fa_weather : packoffset(c12);\n    float4 _69_fa_weather2 : packoffset(c13);\n    float4 _69_fa_wind_a : packoffset(c14);\n    float4 _69_fa_wind_b : packoffset(c15);\n    row_major float4x4 _69_fa_view_proj_r : packoffset(c16);\n    float4 _69_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float4 _305_outlineColor : packoffset(c0);\n    float _305_outlineWidth : packoffset(c1);\n    float _305_fa_pad0 : packoffset(c1.y);\n    float _305_fa_pad1 : packoffset(c1.z);\n    float _305_fa_pad2 : packoffset(c1.w);\n};\n\nTexture2D<float4> fa_vs_outlineMask : register(t0);\nSamplerState fa_vs_outlineMask_smp : register(s6);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _178 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_178 >> 16) & 255), float((_178 >> 8) & 255), float(_178 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _226 = cross(model[1].xyz, model[2].xyz);\n    float _230 = (dot(model[0].xyz, _226) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _611 = { mul(float4(position, 1.0f), model).xyz, (((_226 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _230, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _230), texcoord0 * _69_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _611;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _78 = _69_fa_stereo.x > 0.5f;\n    bool _88;\n    if (_78)\n    {\n        _88 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _88 = _78;\n    }\n    float4x4 _90;\n    if (_88)\n    {\n        _90 = _69_fa_view_proj_r;\n    }\n    else\n    {\n        _90 = _69_fa_view_proj;\n    }\n    return _90;\n}\n\nfloat4 fa_outline_hull(VertexData v, inout float4 clip, float3 world)\n{\n    float _324 = max(_305_outlineWidth, 0.0f) * fa_vs_outlineMask.SampleLevel(fa_vs_outlineMask_smp, v.uv, 0.0f).y;\n    float _328 = length(v.world_normal);\n    if ((_324 <= 0.0f) || (_328 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    float4 _352 = mul(float4(v.world_normal / _328.xxx, 0.0f), fa_view_proj_eye());\n    float2 _364 = (_352.xy * clip.w) - (clip.xy * _352.w);\n    float _369 = max(_69_fa_retro.y, 0.001000000047497451305389404296875f);\n    _364.x = _364.x * _369;\n    float _377 = length(_364);\n    if (_377 > 9.9999999392252902907785028219223e-09f)\n    {\n        float2 _391 = ((_364 / _377.xx) * _324) * 2.0f;\n        _391.x = _391.x / _369;\n        float _399 = clip.w;\n        float4 _401 = clip;\n        float2 _403 = _401.xy + (_391 * _399);\n        clip.x = _403.x;\n        clip.y = _403.y;\n    }\n    return clip;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _107 = _69_fa_retro.x > 0.0f;\n    bool _114;\n    if (_107)\n    {\n        _114 = p.w > 0.0f;\n    }\n    else\n    {\n        _114 = _107;\n    }\n    if (_114)\n    {\n        float2 _127 = float2(_69_fa_retro.x * _69_fa_retro.y, _69_fa_retro.x) * 0.5f;\n        float4 _128 = p;\n        float _131 = p.w;\n        float _142 = p.w;\n        float2 _143 = (floor(((_128.xy / _131.xx) * _127) + 0.5f.xx) / _127) * _142;\n        p.x = _143.x;\n        p.y = _143.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _155;\n    if (_69_fa_retro.z > 0.5f)\n    {\n        _155 = uv * p.w;\n    }\n    else\n    {\n        _155 = uv;\n    }\n    return _155;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _424 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _618 = _424.world_pos;\n    fa_world_pos = _618;\n    fa_world_normal = _424.world_normal;\n    fa_world_tangent = _424.world_tangent;\n    fa_vertex_color = _424.color;\n    float4 clip = mul(float4(_618, 1.0f), fa_view_proj_eye());\n    if (_69_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _424;\n        float4 param_7 = clip;\n        float3 param_8 = _618;\n        float4 _465 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _465;\n        fa_vertex_color = float4(_305_outlineColor.xyz, -1.0f);\n    }\n    float4 param_9 = clip;\n    float4 _476 = fa_retro_snap(param_9);\n    clip = _476;\n    float2 param_10 = _424.uv;\n    float4 param_11 = _476;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    float inside = 1.0f;\n    if (_69_fa_stereo.x > 0.5f)\n    {\n        float _495 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _638 = clip;\n        inside = _638.w + (_495 * _638.x);\n        _638.x = (0.5f * _638.x) + ((0.5f * _495) * _638.w);\n        clip = _638;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6507[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _843_fa_camera_pos : packoffset(c0);\n    float4 _843_fa_ambient : packoffset(c1);\n    float4 _843_fa_base_color : packoffset(c2);\n    float4 _843_fa_emissive : packoffset(c3);\n    float4 _843_fa_model_emissive : packoffset(c4);\n    float4 _843_fa_pbr : packoffset(c5);\n    float4 _843_fa_maps : packoffset(c6);\n    float4 _843_fa_fog : packoffset(c7);\n    float4 _843_fa_fog_b : packoffset(c8);\n    float4 _843_fa_fog_c : packoffset(c9);\n    float4 _843_fa_counts : packoffset(c10);\n    float4 _843_fa_env_sky : packoffset(c11);\n    float4 _843_fa_env_horizon : packoffset(c12);\n    float4 _843_fa_time : packoffset(c13);\n    float4 _843_fa_cl_vpx : packoffset(c14);\n    float4 _843_fa_cl_vpy : packoffset(c15);\n    float4 _843_fa_cl_vpw : packoffset(c16);\n    float4 _843_fa_cl_fwd : packoffset(c17);\n    float4 _843_fa_cl_grid : packoffset(c18);\n    float4 _843_fa_cl_info : packoffset(c19);\n    float4 _843_fa_layers_a : packoffset(c20);\n    float4 _843_fa_layers_b : packoffset(c21);\n    float4 _843_fa_layers_c : packoffset(c22);\n    float4 _843_fa_layers_d : packoffset(c23);\n    float4 _843_fa_ct_a : packoffset(c24);\n    float4 _843_fa_ct_b : packoffset(c25);\n    float4 _843_fa_ct_vpx : packoffset(c26);\n    float4 _843_fa_ct_vpy : packoffset(c27);\n    float4 _843_fa_ct_vpw : packoffset(c28);\n    float4 _843_fa_ct_fwd : packoffset(c29);\n    float4 _843_fa_tr_a : packoffset(c30);\n    float4 _843_fa_tr_b : packoffset(c31);\n    float4 _843_fa_probe_sh[9] : packoffset(c32);\n    float4 _843_fa_atlas : packoffset(c41);\n    float4 _843_fa_rpa_tile : packoffset(c42);\n    float4 _843_fa_rpa_pos : packoffset(c43);\n    float4 _843_fa_rpa_bx : packoffset(c44);\n    float4 _843_fa_rpa_by : packoffset(c45);\n    float4 _843_fa_rpa_bz : packoffset(c46);\n    float4 _843_fa_rpb_tile : packoffset(c47);\n    float4 _843_fa_rpb_pos : packoffset(c48);\n    float4 _843_fa_rpb_bx : packoffset(c49);\n    float4 _843_fa_rpb_by : packoffset(c50);\n    float4 _843_fa_rpb_bz : packoffset(c51);\n    float4 _843_fa_gi : packoffset(c52);\n    float4 _843_fa_gi_px : packoffset(c53);\n    float4 _843_fa_retro : packoffset(c54);\n    float4 _843_fa_retro_b : packoffset(c55);\n    float4 _843_fa_layers_e : packoffset(c56);\n    float4 _843_fa_layers_f : packoffset(c57);\n    float4 _843_fa_leaf_a : packoffset(c58);\n    float4 _843_fa_leaf_b : packoffset(c59);\n    float4 _843_fa_weather : packoffset(c60);\n    float4 _843_fa_weather2 : packoffset(c61);\n    float4 _843_fa_weather3 : packoffset(c62);\n    float4 _843_fa_weather4 : packoffset(c63);\n    float4 _843_fa_camera_pos_r : packoffset(c64);\n    float4 _843_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2542_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2542_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2542_fa_shadow_info[4] : packoffset(c20);\n    float4 _2542_fa_shadow_split : packoffset(c24);\n    float4 _2542_fa_shadow_cfg : packoffset(c25);\n    float4 _2542_fa_shadow_bias : packoffset(c26);\n    float4 _2542_fa_shadow_eye : packoffset(c27);\n    float4 _2542_fa_shadow_fwd : packoffset(c28);\n    float4 _2542_fa_shadow_lcfg : packoffset(c29);\n    float4 _2542_fa_vsm_win[12] : packoffset(c30);\n    float4 _2542_fa_vsm_ax : packoffset(c42);\n    float4 _2542_fa_vsm_ay : packoffset(c43);\n    float4 _2542_fa_vsm_az : packoffset(c44);\n    float4 _2542_fa_vsm_sel : packoffset(c45);\n    float4 _2542_fa_vsm_atlas : packoffset(c46);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _9689;\n    if (_843_fa_retro_b.z > 0.5f)\n    {\n        _9689 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9689 = uv;\n    }\n    return _9689;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1804 = _843_fa_cl_info.x < 0.0f;\n    bool _1811;\n    if (!_1804)\n    {\n        _1811 = _843_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1811 = _1804;\n    }\n    bool _1819;\n    if (!_1811)\n    {\n        _1819 = _843_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1819 = _1811;\n    }\n    bool _1826;\n    if (!_1819)\n    {\n        _1826 = _843_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1826 = _1819;\n    }\n    bool _1833;\n    if (!_1826)\n    {\n        _1833 = _843_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1833 = _1826;\n    }\n    if (_1833)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1843 = float4(world_pos, 1.0f);\n    float _1849 = dot(_843_fa_cl_vpw, _1843);\n    if (!(_1849 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1871 = float2(dot(_843_fa_cl_vpx, _1843), dot(_843_fa_cl_vpy, _1843)) / _1849.xx;\n    int _1875 = int(_843_fa_cl_grid.x);\n    int _1879 = int(_843_fa_cl_grid.y);\n    int param = (int(_843_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_843_fa_cl_fwd.xyz, world_pos) + _843_fa_cl_fwd.w, _843_fa_cl_grid.w) / _843_fa_cl_grid.w) * _843_fa_cl_grid.z)), 0, int(_843_fa_cl_info.y) - 1) * _1879) + clamp(int(floor(((_1871.y * 0.5f) + 0.5f) * _843_fa_cl_grid.y)), 0, _1879 - 1)) * _1875)) + clamp(int(floor(((_1871.x * 0.5f) + 0.5f) * _843_fa_cl_grid.x)), 0, _1875 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1955 = fa_cluster_texel(param);\n    return int2(int(_1955.x), int(_1955.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _8449 = dot(_843_fa_ct_fwd.xyz, world_pos) + _843_fa_ct_fwd.w;\n    float _8452 = fwidth(_8449);\n    bool _8455 = _843_fa_ct_b.y > 0.5f;\n    bool _8462;\n    if (!_8455)\n    {\n        _8462 = _843_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _8462 = _8455;\n    }\n    if (_8462)\n    {\n        fa_rt_slope = min(1.5f * _8452, 0.100000001490116119384765625f * _8449);\n    }\n    fa_cl_ndir = int(_843_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8477 = fa_cluster_lookup(param);\n    fa_cl_slot = _8477.x;\n    fa_cl_local = _8477.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _9673 = fa_linear_to_srgb(param);\n        c = _9673;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _9681 = fa_srgb_to_linear(param_1);\n            c = _9681;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _651;\n    if (i.front_facing)\n    {\n        _651 = i.world_normal;\n    }\n    else\n    {\n        _651 = -i.world_normal;\n    }\n    float3 _675 = normalize(i.world_tangent.xyz - (_651 * dot(_651, i.world_tangent.xyz)));\n    float3 _702 = normalize(((_675 * m.x) + ((cross(_651, _675) * i.world_tangent.w) * m.y)) + (_651 * m.z));\n    float3 _705;\n    if (i.front_facing)\n    {\n        _705 = _702;\n    }\n    else\n    {\n        _705 = -_702;\n    }\n    return _705;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _843_fa_env_horizon.w);\n    float param = _843_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _9835 = fa_tex_fix(param_2, param_3);\n    float4 _13338 = base_t;\n    _13338.x = _9835.x;\n    _13338.y = _9835.y;\n    _13338.z = _9835.z;\n    base_t = _13338;\n    float4 _9849 = (_13338 * _843_fa_base_color) * i.vertex_color;\n    float3 _13011 = i.world_normal;\n    float2 _13034 = 0.0f.xx;\n    if (_843_fa_maps.z > 0.5f)\n    {\n        float param_4 = _843_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _843_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _9884 = fa_tex_fix(param_6, param_7);\n        float3 m = (_9884 * 2.0f) - 1.0f.xxx;\n        bool _9891 = _843_fa_layers_f.w > 0.5f;\n        bool _9898;\n        if (_9891)\n        {\n            _9898 = _843_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _9898 = _9891;\n        }\n        if (_9898)\n        {\n            _13034 = m.xy;\n        }\n        else\n        {\n            float3 _9907 = m;\n            float2 _9909 = _9907.xy * _843_fa_maps.x;\n            float3 _13346 = _9907;\n            _13346.x = _9909.x;\n            _13346.y = _9909.y;\n            m = _13346;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _13346;\n            _13011 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _843_fa_env_horizon.w);\n    float param_10 = _843_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _9939 = fa_tex_fix(param_12, param_13);\n    float4 _13349 = mrt;\n    _13349.x = _9939.x;\n    _13349.y = _9939.y;\n    _13349.z = _9939.z;\n    mrt = _13349;\n    float4 _9969 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _843_fa_env_horizon.w);\n    float param_14 = _843_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _9969.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _9980 = fa_tex_fix(param_16, param_17);\n    float param_18 = _843_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _843_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _10012 = fa_tex_fix(param_20, param_21);\n    float _13016 = _843_fa_layers_a.x;\n    float _13017 = _843_fa_layers_a.y;\n    float _13020 = _843_fa_layers_a.z;\n    float _13019 = _843_fa_layers_b.w;\n    float _13022 = _843_fa_layers_c.x;\n    if (_843_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_843_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _13016 *= _9980.y;\n            _13017 *= _9980.z;\n            _13019 *= _9969.w;\n        }\n        if (_843_fa_layers_c.z > 1.5f)\n        {\n            _13020 *= mrt.x;\n            _13022 *= mrt.w;\n        }\n    }\n    Surface _13061 = { _9849.xyz, _9849.w, _13011, clamp(_843_fa_pbr.x * _9939.z, 0.0f, 1.0f), clamp(_843_fa_pbr.y * _9939.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_843_fa_maps.y * (_9980.x - 1.0f)), _843_fa_emissive.xyz + (_843_fa_model_emissive.xyz * _10012), _13016, _13017, _843_fa_layers_b.xyz, _13019, _13020, _843_fa_layers_a.w, _13022, _843_fa_layers_c.y, _843_fa_layers_d.xyz, _843_fa_tr_a.x, _843_fa_tr_a.y, _843_fa_tr_b.xyz, _843_fa_tr_a.z, _843_fa_layers_e.x, _843_fa_layers_e.y, _843_fa_layers_e.z, _843_fa_layers_f.xyz, _843_fa_layers_e.w, _13034 };\n    return _13061;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2035 = rect.zw - rect.xy;\n    float2 _2039 = _2035 * atlas;\n    float2 _2043 = ddx * _2039;\n    float2 _2047 = ddy * _2039;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2035), clamp(0.5f * log2(max(max(dot(_2043, _2043), dot(_2047, _2047)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2080 = _843_fa_counts.y < 0.5f;\n    bool _2087;\n    if (!_2080)\n    {\n        _2087 = _843_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2087 = _2080;\n    }\n    if (_2087)\n    {\n        return;\n    }\n    float3 _2093 = ddx(world_pos);\n    float3 _2096 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2100 = fa_cluster_texel(param);\n    int _2104 = int(_2100.w);\n    if (_2104 < 1)\n    {\n        return;\n    }\n    int _2114 = int(_843_fa_counts.y + 0.5f);\n    int param_1 = _2114;\n    float4 _2118 = fa_light_texel(param_1);\n    float2 _2121 = _2118.yz;\n    int _2125 = int(_2118.w);\n    int param_2 = _2114 + 1;\n    float4 _2130 = fa_light_texel(param_2);\n    float _2131 = _2130.x;\n    int _2137 = int(_843_fa_counts.w + 0.5f) - 1;\n    int _2141 = int(_2100.z);\n    float3 _2406;\n    for (int k = 0; k < _2104; k++)\n    {\n        int _2154 = _2141 + k;\n        int param_3 = _2125 + (_2154 >> 2);\n        int _2171 = (_2114 + 2) + (int(fa_light_texel(param_3)[_2154 & 3]) * 7);\n        int param_4 = _2171 + 6;\n        float4 _2176 = fa_light_texel(param_4);\n        if (((int(_2176.w + 0.5f) >> _2137) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2171;\n        float4 _2191 = fa_light_texel(param_5);\n        int param_6 = _2171 + 1;\n        float4 _2196 = fa_light_texel(param_6);\n        int param_7 = _2171 + 2;\n        float4 _2201 = fa_light_texel(param_7);\n        float3 _2204 = _2191.xyz;\n        float _2209 = dot(_2204, world_pos) + _2191.w;\n        float3 _2211 = _2196.xyz;\n        float _2216 = dot(_2211, world_pos) + _2196.w;\n        float3 _2218 = _2201.xyz;\n        float _2223 = dot(_2218, world_pos) + _2201.w;\n        bool _2228 = abs(_2209) > 0.5f;\n        bool _2236;\n        if (!_2228)\n        {\n            _2236 = abs(_2216) > 0.5f;\n        }\n        else\n        {\n            _2236 = _2228;\n        }\n        bool _2244;\n        if (!_2236)\n        {\n            _2244 = abs(_2223) > 0.5f;\n        }\n        else\n        {\n            _2244 = _2236;\n        }\n        if (_2244)\n        {\n            continue;\n        }\n        float _2259 = clamp(dot(geo_normal, normalize(_2218)) * _2176.z, 0.0f, 1.0f);\n        if (_2259 <= 0.0f)\n        {\n            continue;\n        }\n        float _2279 = (clamp((0.5f - abs(_2223)) * 10.0f, 0.0f, 1.0f) * _2259) * _2176.x;\n        float2 _2287 = float2(_2209 + 0.5f, 0.5f - _2216);\n        float2 _2297 = float2(dot(_2204, _2093), dot(_2211, _2093));\n        float2 _2307 = float2(dot(_2204, _2096), dot(_2211, _2096));\n        int param_8 = _2171 + 5;\n        float4 _2312 = fa_light_texel(param_8);\n        int param_9 = _2171 + 3;\n        float4 _2317 = fa_light_texel(param_9);\n        int param_10 = _2171 + 4;\n        float4 _2322 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2312.xyz;\n        bool _2332 = _2317.z > _2317.x;\n        if (_2332)\n        {\n            float4 param_11 = _2317;\n            float2 param_12 = _2287;\n            float2 param_13 = _2121;\n            float2 param_14 = _2297;\n            float2 param_15 = _2307;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2131 > 0.5f) && (_2131 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2358 = fa_dc_to_linear(param_16);\n                float4 _13112 = tx;\n                _13112.x = _2358.x;\n                _13112.y = _2358.y;\n                _13112.z = _2358.z;\n                tx = _13112;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2279 * tex_a) * _2312.w, 0.0f, 1.0f).xxx);\n        if (_2322.z > _2322.x)\n        {\n            float4 param_17 = _2322;\n            float2 param_18 = _2287;\n            float2 param_19 = _2121;\n            float2 param_20 = _2297;\n            float2 param_21 = _2307;\n            float4 _2402 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2131 > 1.5f)\n            {\n                float3 param_22 = _2402.xyz;\n                float3 _2412 = fa_dc_to_srgb(param_22);\n                _2406 = _2412;\n            }\n            else\n            {\n                _2406 = _2402.xyz;\n            }\n            float3 _2421 = (_2406 * 2.0f) - 1.0f.xxx;\n            float2 _2426 = _2421.xy * _2176.y;\n            float3 _2448 = (normalize(_2204) * _2426.x) + (normalize(_2211) * _2426.y);\n            float3 _2451 = normalize(normal);\n            normal = normalize(lerp(_2451, normalize((_2451 * max(_2421.z, 0.0500000007450580596923828125f)) + (_2448 - (_2451 * dot(_2451, _2448)))), clamp(_2279 * (_2332 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _10341 = ix < org.x;\n    bool _10350;\n    if (!_10341)\n    {\n        _10350 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10350 = _10341;\n    }\n    bool _10358;\n    if (!_10350)\n    {\n        _10358 = iz < org.y;\n    }\n    else\n    {\n        _10358 = _10350;\n    }\n    bool _10367;\n    if (!_10358)\n    {\n        _10367 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10367 = _10358;\n    }\n    if (_10367)\n    {\n        return 0.0f;\n    }\n    int _10377 = ((ix & 31) * 32) + (iz & 31);\n    int _10382 = base + (_10377 >> 2);\n    float4 _10393 = fa_light_tex.Load(int3(int2(_10382 & 1023, _10382 >> 10), 0));\n    int _10396 = _10377 & 3;\n    float _10400;\n    if (_10396 == 0)\n    {\n        _10400 = _10393.x;\n    }\n    else\n    {\n        float _10408;\n        if (_10396 == 1)\n        {\n            _10408 = _10393.y;\n        }\n        else\n        {\n            float _10416;\n            if (_10396 == 2)\n            {\n                _10416 = _10393.z;\n            }\n            else\n            {\n                _10416 = _10393.w;\n            }\n            _10408 = _10416;\n        }\n        _10400 = _10408;\n    }\n    return float(y < (_10400 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_843_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _10446 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _10451 = _10446.xz - 0.5f.xx;\n    float2 _10454 = floor(_10451);\n    float2 _10458 = _10451 - _10454;\n    int _10462 = int(_10454.x);\n    int _10466 = int(_10454.y);\n    int _10470 = int(_843_fa_weather3.x);\n    int2 _10478 = int2(int(_843_fa_weather3.y), int(_843_fa_weather3.z));\n    int param = _10462;\n    int param_1 = _10466;\n    float _10486 = _10446.y;\n    float param_2 = _10486;\n    int param_3 = _10470;\n    int2 param_4 = _10478;\n    int _10494 = _10462 + 1;\n    int param_5 = _10494;\n    int param_6 = _10466;\n    float param_7 = _10486;\n    int param_8 = _10470;\n    int2 param_9 = _10478;\n    int _10508 = _10466 + 1;\n    int param_10 = _10462;\n    int param_11 = _10508;\n    float param_12 = _10486;\n    int param_13 = _10470;\n    int2 param_14 = _10478;\n    int param_15 = _10494;\n    int param_16 = _10508;\n    float param_17 = _10486;\n    int param_18 = _10470;\n    int2 param_19 = _10478;\n    float _10538 = _10458.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _10538), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _10538), _10458.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _843_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _10128 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _10138 = _10128 + dot(_10128, _10128.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_10138.x + _10138.y) * _10138.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _10152 = floor(p);\n    float2 _10155 = frac(p);\n    float2 _10163 = (_10155 * _10155) * (3.0f.xx - (_10155 * 2.0f));\n    float2 _10168 = mod(_10152, period.xx);\n    float2 _10175 = mod(_10152 + 1.0f.xx, period.xx);\n    float2 param = _10168;\n    float2 param_1 = float2(_10175.x, _10168.y);\n    float _10187 = _10163.x;\n    float2 param_2 = float2(_10168.x, _10175.y);\n    float2 param_3 = _10175;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _10187), lerp(fa_hash21(param_2), fa_hash21(param_3), _10187), _10163.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _10230 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_10230 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _10238 = xz * 3.0f;\n    float2 _10244 = mod(floor(_10238), 3840.0f.xx);\n    float2 param = _10244 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _10262 = frac(_10238) - 0.5f.xx;\n    float2 param_1 = _10244 + 3.0f.xx;\n    float2 param_2 = _10244 + 29.0f.xx;\n    float2 _10280 = _10262 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _10244 + 17.0f.xx;\n    float _10292 = frac((_843_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _10295 = length(_10280);\n    float _10300 = _10295 - (_10292 * 0.3499999940395355224609375f);\n    return (_10280 / max(_10295, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_10300 * 70.0f) * (((1.0f - _10292) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_10300)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_10262.x), abs(_10262.y))))) * _10230);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _10554 = clamp(_843_fa_weather.x, 0.0f, 1.0f);\n    float wet = _10554;\n    float _10558 = clamp(_843_fa_weather.y, 0.0f, 1.0f);\n    float snow = _10558;\n    float _10562 = clamp(_843_fa_weather.w, 0.0f, 1.0f);\n    float pud = _10562;\n    if (((_10554 <= 0.0f) && (_10558 <= 0.0f)) && (_10562 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _10580 = 1.0f - fa_shelter(param);\n    float _10582 = wet;\n    float _10583 = _10582 * _10580;\n    wet = _10583;\n    float _10585 = snow;\n    float _10586 = _10585 * _10580;\n    snow = _10586;\n    float _10588 = pud;\n    float _10589 = _10588 * _10580;\n    pud = _10589;\n    if (((_10583 <= 0.0f) && (_10586 <= 0.0f)) && (_10589 <= 0.0f))\n    {\n        return;\n    }\n    float3 _10604 = s.normal;\n    float _10608 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_10604).y);\n    float _10611 = s.metallic;\n    float _10613 = 1.0f - clamp(_10611, 0.0f, 1.0f);\n    float _10617 = 1.0f - _10608;\n    float _10618 = wet * _10617;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _10618) * _10613));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _10618);\n    float _10641 = (0.300000011920928955078125f * _10618) * _10613;\n    if (_10641 > s.clearcoat)\n    {\n        s.clearcoat = _10641;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _10654;\n    if (pud > 0.0f)\n    {\n        _10654 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _10654 = 0.0f;\n    }\n    if (_10654 > 0.0f)\n    {\n        float2 _10672 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _10672 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_10672 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _10705 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _10654) * _10617;\n        if (_10705 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _10705.xxx);\n            float _10720 = clamp(_843_fa_weather2.x, 0.0f, 1.0f);\n            if (_10720 > 0.0f)\n            {\n                float2 param_5 = _10672;\n                float param_6 = _10720;\n                float param_7 = fa_footprint;\n                float2 _10732 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_10732.x, 0.0f, _10732.y) * _10705);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _10705));\n            s.metallic *= (1.0f - _10705);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _10705);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _10705);\n            s.clearcoat = max(s.clearcoat, _10705);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_843_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_10608 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _10617;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _10608);\n    s.clearcoat *= _10617;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6432 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6440 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6443 = int(_6432);\n    int _6446 = int(_6440);\n    float _6456 = _6440 - float(_6446);\n    int _6511 = (_6443 * 9) + _6446;\n    int _6531 = ((_6443 + 1) * 9) + _6446;\n    return lerp(lerp(_6507[_6511], _6507[_6511 + 1], _6456), lerp(_6507[_6531], _6507[_6531 + 1], _6456), _6432 - float(_6443));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _12920 = false;\n    float _12921 = 1.0f;\n    float _12922 = 1.0f;\n    float _12923 = 1.0f;\n    float _12924 = 0.0f;\n    float _12925 = 0.0f;\n    float _12926 = 0.0f;\n    float _12927 = 0.0f;\n    float _12929 = 1.0f;\n    bool _12930 = false;\n    float3 _12931 = 0.0f.xxx;\n    float _12932 = 1.0f;\n    float _12933 = 1.0f;\n    float _12934 = 1.0f;\n    float _12935 = 0.0f;\n    float _12936 = 0.0f;\n    float3 _12937 = float3(1.0f, 0.0f, 0.0f);\n    float3 _12938 = float3(0.0f, 0.0f, 1.0f);\n    float _12939 = 1.0f;\n    float _12940 = 1.0f;\n    bool _12941 = false;\n    float _12942 = 0.0f;\n    float3 _12943 = float3(1.0f, 0.0f, 0.0f);\n    float _12944 = 0.0f;\n    float _12945 = 0.0f;\n    float3 _12946 = 1.0f.xxx;\n    float _12947 = 0.0f;\n    float _6590 = clamp(s.specular, 0.0f, 1.0f);\n    float _6594 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6599 = (_6590 != 1.0f) || (_6594 != 1.5f);\n    bool _6607;\n    if (!_6599)\n    {\n        _6607 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6607 = _6599;\n    }\n    if (_6607)\n    {\n        float _6615 = (_6594 - 1.0f) / (_6594 + 1.0f);\n        f0 = lerp(min((_6615 * _6615).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6590, s.albedo, metallic.xxx);\n        _12921 = lerp(_6590, 1.0f, metallic);\n        _12920 = true;\n    }\n    float _6642 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6642 > 0.0f)\n    {\n        float _6650 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _12924 = _6642;\n        _12925 = _6650;\n        float _6657 = _6650 * _6650;\n        _12926 = _6657;\n        _12927 = _6657 * _6657;\n        float _6669 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _12929 = _6669;\n        _12922 = 1.0f - (_6642 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6669, 0.0f, 1.0f), 5.0f))));\n        _12920 = true;\n    }\n    float3 _6688 = max(s.sheen_color, 0.0f.xxx);\n    float _6697 = max(_6688.x, max(_6688.y, _6688.z));\n    if (_6697 > 0.0f)\n    {\n        float _6705 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _12930 = true;\n        _12931 = _6688;\n        _12932 = _6705;\n        _12933 = _6705 * _6705;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6705;\n        float _6722 = fa_sheen_albedo(param, param_1);\n        _12935 = _6722;\n        _12934 = 1.0f - min(_6697 * _6722, 1.0f);\n        _12920 = true;\n    }\n    _12923 = _12922 * _12934;\n    float _6741 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6741 != 0.0f)\n    {\n        float3 _6756 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6756;\n        if (dot(_6756, _6756) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6768 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6768.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6768.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6768.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6772 = t;\n        float3 _6773 = normalize(_6772);\n        t = _6773;\n        float3 _6798 = normalize((_6773 * cos(s.anisotropy_rotation)) + ((cross(n, _6773) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _12937 = _6798;\n        _12938 = cross(n, _6798);\n        float _6808 = roughness * roughness;\n        float _6814 = lerp(_6808, 1.0f, _6741 * _6741);\n        bool _6816 = _6741 > 0.0f;\n        _12939 = _6816 ? _6814 : _6808;\n        _12940 = _6816 ? _6808 : _6814;\n        _12936 = _6741;\n        _12920 = true;\n    }\n    float _6833 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6833 > 0.0f)\n    {\n        float3 _6848 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6848;\n        if (dot(_6848, _6848) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6859 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6859.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6859.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6859.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6863 = t_1;\n        float3 _6864 = normalize(_6863);\n        t_1 = _6864;\n        float3 _6873 = cross(n, _6864) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _12943 = normalize((t_1 * s.hair_flow.x) + (_6873 * s.hair_flow.y));\n        }\n        else\n        {\n            _12943 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6873 * sin(s.anisotropy_rotation)));\n        }\n        _12941 = true;\n        _12942 = _6833;\n        _12944 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _12945 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _12946 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _12947 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6833;\n        _12920 = true;\n    }\n    FaLayers _12976 = { _12920, _12921, _12922, _12923, _12924, _12925, _12926, _12927, i.world_normal, _12929, _12930, _12931, _12932, _12933, _12934, _12935, _12936, _12937, _12938, _12939, _12940, _12941, _12942, _12943, _12944, _12945, _12946, _12947 };\n    return _12976;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5651_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5651_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_843_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5592 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5592;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_843_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6244 = (1.0f - _843_fa_rpa_tile.w) - _843_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6249 = _843_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6244 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6249)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _843_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6244;\n            }\n        }\n        else\n        {\n            amb = _843_fa_ambient.xyz * _6244;\n        }\n    }\n    bool _6299 = _843_fa_rpa_tile.w > 0.0f;\n    if (_6299)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _843_fa_rpa_tile.xy;\n            float param_4 = _843_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _843_fa_rpa_tile.w);\n        }\n    }\n    bool _6330 = _843_fa_rpb_tile.w > 0.0f;\n    if (_6330)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _843_fa_rpb_tile.xy;\n            float param_7 = _843_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _843_fa_rpb_tile.w);\n        }\n    }\n    if ((_6249 || _6299) || _6330)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5612 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5615 = _5612.x;\n    float _5617 = _5612.z;\n    float2 e = float2(_5615, _5617);\n    if (_5612.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5617)) * ((_5615 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5615)) * ((_5617 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _10820 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _10825 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _10830 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _10835 = fa_light_texel(param_3);\n    bool _10838 = _10835.z < 0.5f;\n    bool _10846;\n    if (!_10838)\n    {\n        _10846 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _10846 = _10838;\n    }\n    if (_10846)\n    {\n        return 0.0f.xxx;\n    }\n    float _10853 = max(_10820.w, 9.9999997473787516355514526367188e-05f);\n    float3 _10856 = _10825.xyz;\n    float3 _10860 = _10820.xyz;\n    float3 _10864 = (fa_world_pos - _10860) / _10853.xxx;\n    float3 _10873 = min(_10864 + 0.5f.xxx, (_10856 - 0.5f.xxx) - _10864);\n    float _10882 = min(_10873.x, min(_10873.y, _10873.z));\n    if (!(_10882 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _10897 = _10856 - 1.0f.xxx;\n    float3 _10898 = clamp(_10864, 0.0f.xxx, _10897);\n    float3 _10906 = min(floor(_10898), max(_10856 - 2.0f.xxx, 0.0f.xxx));\n    float3 _10910 = _10898 - _10906;\n    float3 _10921 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _10853));\n    int _10926 = int(_10830.y + 0.5f);\n    float _10931 = 0.3257350027561187744140625f * n.y;\n    float _10935 = 0.3257350027561187744140625f * n.z;\n    float _10939 = 0.3257350027561187744140625f * n.x;\n    float _10946 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _10953 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _10962 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _10969 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _10982 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _10989 = 8 + int(_10835.w);\n    float _11016;\n    float _11029;\n    float _11043;\n    for (int k = 0; k < _10989; k++)\n    {\n        float _11002 = float(k & 1);\n        float _11006 = float((k >> 1) & 1);\n        float _11010 = float((k >> 2) & 1);\n        if (_11002 > 0.5f)\n        {\n            _11016 = _10910.x;\n        }\n        else\n        {\n            _11016 = 1.0f - _10910.x;\n        }\n        if (_11006 > 0.5f)\n        {\n            _11029 = _10910.y;\n        }\n        else\n        {\n            _11029 = 1.0f - _10910.y;\n        }\n        if (_11010 > 0.5f)\n        {\n            _11043 = _10910.z;\n        }\n        else\n        {\n            _11043 = 1.0f - _10910.z;\n        }\n        float _11053 = (_11016 * _11029) * _11043;\n        if (!(_11053 > 0.0f))\n        {\n            continue;\n        }\n        float3 _11066 = min(_10906 + float3(_11002, _11006, _11010), _10897);\n        int _11086 = int(((_10830.x + _11066.x) + (_10825.x * (_11066.y + (_10825.y * _11066.z)))) + 0.5f);\n        float2 _11100 = float2(float(_11086 % _10926) * 10.0f, 1024.0f + (float(_11086 / _10926) * 11.0f));\n        float2 param_4 = _11100 + float2(9.5f, 10.5f);\n        float4 _11108 = fa_gi_fetch(param_4);\n        bool _11111 = _11108.y < 0.5f;\n        bool _11120;\n        if (!_11111)\n        {\n            _11120 = _11108.x > _10835.y;\n        }\n        else\n        {\n            _11120 = _11111;\n        }\n        if (_11120)\n        {\n            continue;\n        }\n        float3 _11132 = _10921 - (_10860 + (_11066 * _10853));\n        float _11135 = length(_11132);\n        float3 _11141 = _11132 / max(_11135, 9.9999997473787516355514526367188e-05f).xxx;\n        float _11151 = max(9.9999997473787516355514526367188e-05f, (dot(-_11141, n) + 1.0f) * 0.5f);\n        float w = _11053 * (_11151 * _11151);\n        float3 param_5 = _11141;\n        float2 param_6 = (_11100 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _11170 = fa_gi_fetch(param_6);\n        float _11177 = _11135 / max(_10830.z, 9.9999997473787516355514526367188e-05f);\n        float _11180 = _11170.x;\n        if (_11177 > _11180)\n        {\n            float _11193 = max(_11170.y - (_11180 * _11180), 0.0f);\n            float _11198 = _11177 - _11180;\n            float _11207 = _11193 / max(_11193 + (_11198 * _11198), 9.9999999600419720025001879548654e-13f);\n            w *= ((_11207 * _11207) * _11207);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _11100 + float2(0.5f, 10.5f);\n        float2 param_8 = _11100 + float2(1.5f, 10.5f);\n        float2 param_9 = _11100 + float2(2.5f, 10.5f);\n        float2 param_10 = _11100 + float2(3.5f, 10.5f);\n        float2 param_11 = _11100 + float2(4.5f, 10.5f);\n        float2 param_12 = _11100 + float2(5.5f, 10.5f);\n        float2 param_13 = _11100 + float2(6.5f, 10.5f);\n        float2 param_14 = _11100 + float2(7.5f, 10.5f);\n        float2 param_15 = _11100 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _10931)) + (fa_gi_fetch(param_9).xyz * _10935)) + (fa_gi_fetch(param_10).xyz * _10939)) + (fa_gi_fetch(param_11).xyz * _10946)) + (fa_gi_fetch(param_12).xyz * _10953)) + (fa_gi_fetch(param_13).xyz * _10962)) + (fa_gi_fetch(param_14).xyz * _10969)) + (fa_gi_fetch(param_15).xyz * _10982)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_10882 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _11331;\n    if (_843_fa_gi.z > 0.5f)\n    {\n        _11331 = _10835.x;\n    }\n    else\n    {\n        _11331 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_10830.w * _11331);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _11352 = _843_fa_stereo_px.x > 0.0f;\n    bool _11360;\n    if (_11352)\n    {\n        _11360 = gl_FragCoord.x >= _843_fa_stereo_px.x;\n    }\n    else\n    {\n        _11360 = _11352;\n    }\n    float4 _11361;\n    if (_11360)\n    {\n        _11361 = _843_fa_camera_pos_r;\n    }\n    else\n    {\n        _11361 = _843_fa_camera_pos;\n    }\n    float3 _11373 = normalize(_11361.xyz - fa_world_pos);\n    int _11378 = int(_843_fa_gi.x + 0.5f);\n    int _11383 = int(_843_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _11383) && (k < 8); k++)\n    {\n        int param = _11378 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _11373;\n        float3 _11408 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _11413 = param_3 * left;\n        acc += (_11408 * _11413);\n        left -= _11413;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_843_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _11442 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _11442;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_843_fa_gi_px.x > 0.5f)\n    {\n        float4 _11484 = float4(fa_world_pos, 1.0f);\n        float2 _11503 = float2(dot(_843_fa_ct_vpx, _11484), dot(_843_fa_ct_vpy, _11484)) / max(dot(_843_fa_ct_vpw, _11484), 9.9999997473787516355514526367188e-05f).xx;\n        float _11512;\n        if (_843_fa_ct_a.y > 0.5f)\n        {\n            _11512 = (_11503.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _11512 = 0.5f - (_11503.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_11503.x * 0.5f) + 0.5f, _11512) * _843_fa_ct_a.zw), int2(0, 0), int2(_843_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_843_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _843_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_843_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_843_fa_cl_info.x) + int(_843_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_843_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8420;\n    if (fa_lm.z > 0.5f)\n    {\n        _8420 = 0.0f;\n    }\n    else\n    {\n        _8420 = 1.0f - clamp(_843_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _8430 = _8420 < 1.0f;\n    bool _8436;\n    if (_8430)\n    {\n        int param = li;\n        _8436 = fa_light_baked(param);\n    }\n    else\n    {\n        _8436 = _8430;\n    }\n    return _8436 ? _8420 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _8650 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _8656;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _8656 = normalize(_8650);\n    }\n    else\n    {\n        _8656 = normalize(_8650 - world_pos);\n    }\n    float3 _8671;\n    if (dot(gn, _8656) < 0.0f)\n    {\n        _8671 = -gn;\n    }\n    else\n    {\n        _8671 = gn;\n    }\n    return _8671;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _911_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _911_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1030 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1043 = (c - (ru * hx)) - p;\n        float3 _1049 = ru * (2.0f * hx);\n        float _1055 = max(dot(_1049, _1049), 9.9999999392252902907785028219223e-09f);\n        float _1059 = dot(_1043, _1049);\n        float t = clamp((-_1059) / _1055, 0.0f, 1.0f);\n        if (_1030)\n        {\n            float _1074 = dot(r, _1049);\n            float _1080 = _1055 - (_1074 * _1074);\n            if (abs(_1080) > (9.9999997473787516355514526367188e-06f * _1055))\n            {\n                t = clamp(((dot(r, _1043) * _1074) - _1059) / _1080, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1043) + (_1049 * t);\n    }\n    float3 q = p;\n    float _1112 = dot(r, axis);\n    bool _1120;\n    if (_1030)\n    {\n        _1120 = abs(_1112) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1120 = _1030;\n    }\n    if (_1120)\n    {\n        float _1130 = dot(c - p, axis) / _1112;\n        if (_1130 > 0.0f)\n        {\n            q = p + (r * _1130);\n        }\n    }\n    float3 _1143 = q - c;\n    float2 xy = float2(dot(_1143, ru), dot(_1143, uu));\n    if (shape > 0.5f)\n    {\n        float _1158 = length(xy);\n        if (_1158 > hx)\n        {\n            xy *= (hx / _1158);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _717 = abs(d);\n    float _719 = _717.x;\n    float _721 = _717.y;\n    bool _722 = _719 >= _721;\n    bool _730;\n    if (_722)\n    {\n        _730 = _719 >= _717.z;\n    }\n    else\n    {\n        _730 = _722;\n    }\n    int _731;\n    if (_730)\n    {\n        _731 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _745;\n        if (_721 >= _717.z)\n        {\n            _745 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _745 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _731 = _745;\n    }\n    return _731;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _950 = dot(d, right);\n    float _954 = dot(d, up);\n    float _965;\n    if (((_950 * _950) + (_954 * _954)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _965 = atan2(_954, _950) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _965 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_965 - floor(_965)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1196 = fa_light_base(param);\n    bool _1200 = _843_fa_ambient.w > 4.5f;\n    int param_1 = _1196;\n    float4 _1204 = fa_light_texel(param_1);\n    int param_2 = _1196 + 1;\n    float4 _1209 = fa_light_texel(param_2);\n    float _1212 = _1209.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1224 = _1200 && (_1212 > 2.5f);\n    fa_light_is_area = _1224;\n    bool _1226 = _1212 < 0.5f;\n    float3 l;\n    if (_1226)\n    {\n        l = normalize(_1204.xyz);\n        if (_1200)\n        {\n            int param_3 = _1196 + 6;\n            float4 _1240 = fa_light_texel(param_3);\n            if (_1240.z > 0.5f)\n            {\n                int param_4 = _1196 + 4;\n                float4 _1250 = fa_light_texel(param_4);\n                int param_5 = _1196 + 5;\n                float4 _1255 = fa_light_texel(param_5);\n                float2 param_6 = _1240.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1250.xyz) * _1250.w, (-dot(world_pos, _1255.xyz)) * _1255.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1285 = _1204.xyz;\n        float3 _1287 = _1285 - world_pos;\n        float3 to_light = _1287;\n        float _1290 = length(_1287);\n        float reach = _1290;\n        bool front = true;\n        if (_1224)\n        {\n            int param_8 = _1196 + 7;\n            reach = max(_1290 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1196 + 4;\n            float4 _1314 = fa_light_texel(param_9);\n            int param_10 = _1196 + 5;\n            float4 _1319 = fa_light_texel(param_10);\n            int param_11 = _1196 + 6;\n            float4 _1324 = fa_light_texel(param_11);\n            float _1325 = _1324.w;\n            int param_12 = _1196 + 2;\n            float3 _1332 = normalize(fa_light_texel(param_12).xyz);\n            bool _1334 = _1325 > 1.5f;\n            bool _1342;\n            if (!_1334)\n            {\n                _1342 = dot(_1332, to_light) < 0.0f;\n            }\n            else\n            {\n                _1342 = _1334;\n            }\n            front = _1342;\n            float3 r = 0.0f.xxx;\n            bool _1349 = _843_fa_stereo_px.x > 0.0f;\n            bool _1360;\n            if (_1349)\n            {\n                _1360 = gl_FragCoord.x >= _843_fa_stereo_px.x;\n            }\n            else\n            {\n                _1360 = _1349;\n            }\n            float4 _1361;\n            if (_1360)\n            {\n                _1361 = _843_fa_camera_pos_r;\n            }\n            else\n            {\n                _1361 = _843_fa_camera_pos;\n            }\n            float3 _1374 = _1361.xyz - world_pos;\n            bool _1378 = dot(n, n) > 0.5f;\n            bool _1386;\n            if (_1378)\n            {\n                _1386 = dot(_1374, _1374) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1386 = _1378;\n            }\n            if (_1386)\n            {\n                r = reflect(-normalize(_1374), normalize(n));\n            }\n            float3 param_13 = _1285;\n            float3 param_14 = _1332;\n            float3 param_15 = _1314.xyz;\n            float3 param_16 = _1319.xyz;\n            float param_17 = _1314.w;\n            float param_18 = _1319.w;\n            float param_19 = _1325;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1422 = length(to_light);\n        dist = _1422;\n        l = to_light / max(_1422, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1436 = reach / max(_1204.w, 0.001000000047497451305389404296875f);\n        float _1442 = clamp(1.0f - (_1436 * _1436), 0.0f, 1.0f);\n        float _1444;\n        if (front)\n        {\n            _1444 = _1442 * _1442;\n        }\n        else\n        {\n            _1444 = 0.0f;\n        }\n        atten = _1444;\n        bool _1455 = _1212 < 2.5f;\n        if ((_1212 > 1.5f) && _1455)\n        {\n            int param_22 = _1196 + 2;\n            float4 _1463 = fa_light_texel(param_22);\n            float _1473 = _1463.w;\n            int param_23 = _1196 + 3;\n            float4 _1478 = fa_light_texel(param_23);\n            float _1479 = _1478.x;\n            float cos_inner = _1479;\n            if (_1479 > 1.5f)\n            {\n                cos_inner = lerp(_1473, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1473, cos_inner, dot(-l, normalize(_1463.xyz)));\n        }\n        if (_1200 && (_1212 < 1.5f))\n        {\n            int param_24 = _1196 + 6;\n            float4 _1503 = fa_light_texel(param_24);\n            if (_1503.z > 0.5f)\n            {\n                float3 _1511 = -to_light;\n                int param_25 = _1196 + 4;\n                int param_26 = _1196 + 5;\n                float3 _1525 = fa_light_texel(param_25).xyz;\n                float3 _1529 = fa_light_texel(param_26).xyz;\n                float3 _1538 = float3(dot(_1511, _1525), dot(_1511, _1529), dot(_1511, cross(_1525, _1529)));\n                float3 param_27 = _1538;\n                int _1542 = fa_cube_face(param_27);\n                int param_28 = _1542;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1569 = float2(dot(_1538, cross(param_29, param_30)), dot(_1538, param_30)) / max(dot(_1538, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1573 = _1542 / 3;\n                float2 param_31 = _1503.xy + (float2(float(_1542 - (_1573 * 3)), float(_1573)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1569.x), 0.5f - (0.5f * _1569.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1196 + 7;\n            float4 _1603 = fa_light_texel(param_33);\n            if (_1603.z > 0.5f)\n            {\n                int param_34 = _1196 + 2;\n                int param_35 = _1196 + 4;\n                int param_36 = _1196 + 5;\n                float2 param_37 = _1603.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1200 && _1455)\n            {\n                int param_42 = _1196 + 6;\n                float4 _1650 = fa_light_texel(param_42);\n                int param_43 = _1196 + 7;\n                float4 _1655 = fa_light_texel(param_43);\n                bool _1658 = _1650.z > 0.5f;\n                bool _1665;\n                if (!_1658)\n                {\n                    _1665 = _1655.z > 0.5f;\n                }\n                else\n                {\n                    _1665 = _1658;\n                }\n                if (_1665)\n                {\n                    int param_44 = _1196 + 2;\n                    float4 _1672 = fa_light_texel(param_44);\n                    float3 _1676 = normalize(_1672.xyz);\n                    int param_45 = _1196 + 4;\n                    float4 _1681 = fa_light_texel(param_45);\n                    int param_46 = _1196 + 5;\n                    float4 _1686 = fa_light_texel(param_46);\n                    if (_1658)\n                    {\n                        float3 _1694 = -to_light;\n                        float _1701 = _1672.w;\n                        float _1717 = 0.5f / max(dot(_1694, _1676) * (sqrt(max(1.0f - (_1701 * _1701), 0.0f)) / max(_1701, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1650.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1694, _1681.xyz) * _1717), 0.5f - (dot(_1694, _1686.xyz) * _1717));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1655.z > 0.5f)\n                    {\n                        float2 param_49 = _1655.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1676;\n                        float3 param_52 = _1681.xyz;\n                        float3 param_53 = _1686.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _12908 = _1209.xyz * atten;\n    if (_1200)\n    {\n        _12908 *= fa_light_tint;\n    }\n    int _1786;\n    if (_1226)\n    {\n        _1786 = 0;\n    }\n    else\n    {\n        _1786 = ((_1212 > 1.5f) && (_1212 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _12919 = { l, _12908, atten, 1.0f, dist, _1786 };\n    return _12919;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2530;\n    if (i == 0)\n    {\n        _2530 = _2542_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2548;\n        if (i == 1)\n        {\n            _2548 = _2542_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2556;\n            if (i == 2)\n            {\n                _2556 = _2542_fa_shadow_split.z;\n            }\n            else\n            {\n                _2556 = _2542_fa_shadow_split.w;\n            }\n            _2548 = _2556;\n        }\n        _2530 = _2548;\n    }\n    return _2530;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2542_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2993 = fa_vsm_texel(param);\n    int _2996 = entry & 3;\n    float _2999;\n    if (_2996 == 0)\n    {\n        _2999 = _2993.x;\n    }\n    else\n    {\n        float _3007;\n        if (_2996 == 1)\n        {\n            _3007 = _2993.y;\n        }\n        else\n        {\n            float _3015;\n            if (_2996 == 2)\n            {\n                _3015 = _2993.z;\n            }\n            else\n            {\n                _3015 = _2993.w;\n            }\n            _3007 = _3015;\n        }\n        _2999 = _3007;\n    }\n    return _2999;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3042 = 0.125f * exp2(float(level));\n    float _3048 = exp2(float(got - level));\n    float _3071 = _3042 * _3048;\n    return float4(_2542_fa_vsm_win[got].xy + (floor((page + floor(((_2542_fa_vsm_win[level].xy - _2542_fa_vsm_win[got].xy) / _3042.xx) + 0.5f.xx)) / _3048.xx) * _3071), _3071, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3090 = 0.125f * exp2(float(level));\n    float2 _3099 = floor((at - _2542_fa_vsm_win[level].xy) / _3090.xx);\n    float _3101 = _3099.x;\n    bool _3102 = _3101 < 0.0f;\n    bool _3109;\n    if (!_3102)\n    {\n        _3109 = _3099.y < 0.0f;\n    }\n    else\n    {\n        _3109 = _3102;\n    }\n    bool _3116;\n    if (!_3109)\n    {\n        _3116 = _3101 >= 64.0f;\n    }\n    else\n    {\n        _3116 = _3109;\n    }\n    bool _3123;\n    if (!_3116)\n    {\n        _3123 = _3099.y >= 64.0f;\n    }\n    else\n    {\n        _3123 = _3116;\n    }\n    if (_3123)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3139 = (int2(_2542_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3099)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3139.y * 64) + _3139.x;\n    float _3151 = fa_vsm_entry(param, param_1);\n    if (_3151 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3163 = (int(_3151 + 0.5f) >> 14) & 15;\n    if (_3163 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3163;\n        float2 param_4 = _3099;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3151);\n    }\n    return float4(_2542_fa_vsm_win[level].xy + (_3099 * _3090), _3090, _3151);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3200 = int(found.w + 0.5f);\n    int _3208 = (_3200 & 16383) - 1;\n    int _3214 = int(_2542_fa_vsm_az.w + 0.5f);\n    float _3218 = found.z * 0.0078125f;\n    float _3223;\n    if (_2542_fa_shadow_bias.y > 0.0f)\n    {\n        _3223 = _2542_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3223 = found.z * 0.01171875f;\n    }\n    float _3236 = _3223 * b.z;\n    int _3262 = _3208 / _3214;\n    float2 _3273 = float2(float(_3208 - (_3262 * _3214)), float(_3262)) * 136.0f;\n    uv = ((_3273 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3236)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2542_fa_vsm_atlas.xy;\n    rect = float4((_3273 + 0.5f.xx) / _2542_fa_vsm_atlas.xy, (_3273 + 135.5f.xx) / _2542_fa_vsm_atlas.xy);\n    float _3307 = max(_2542_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3312;\n    if (_2542_fa_shadow_bias.x > 0.0f)\n    {\n        _3312 = _2542_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3312 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3236)) - _2542_fa_vsm_ax.w) * _2542_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3312 * (1.0f + (0.5f * b.w))) / _3307), _3218, _3307, ((_3218 * min(b.w, 3.0f)) * 0.5f) / _3307);\n    fa_vsm_fresh = float(_3200 >> 18);\n    return (_3200 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2840 = max(_2542_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2845 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2851 = sqrt(1.0f - (_2845 * _2845));\n    float _2859 = min(_2851 / max(_2845, 0.20000000298023223876953125f), 4.0f);\n    float _2864;\n    if (_2542_fa_shadow_bias.y > 0.0f)\n    {\n        _2864 = _2542_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2864 = 1.5f * _2542_fa_shadow_info[ci].x;\n    }\n    float4 _2889 = mul(float4(world + (n * (_2864 * _2851)), 1.0f), _2542_fa_shadow_mat[ci]);\n    rect = _2542_fa_shadow_rect[ci];\n    uv = _2889.xy;\n    z = 0.0f.xxxx;\n    float _2897 = _2889.x;\n    bool _2900 = _2897 < rect.x;\n    bool _2909;\n    if (!_2900)\n    {\n        _2909 = _2897 > rect.z;\n    }\n    else\n    {\n        _2909 = _2900;\n    }\n    bool _2918;\n    if (!_2909)\n    {\n        _2918 = _2889.y < rect.y;\n    }\n    else\n    {\n        _2918 = _2909;\n    }\n    bool _2927;\n    if (!_2918)\n    {\n        _2927 = _2889.y > rect.w;\n    }\n    else\n    {\n        _2927 = _2918;\n    }\n    bool _2934;\n    if (!_2927)\n    {\n        _2934 = _2889.z > 1.0f;\n    }\n    else\n    {\n        _2934 = _2927;\n    }\n    if (_2934)\n    {\n        return false;\n    }\n    float _2943;\n    if (_2542_fa_shadow_bias.x > 0.0f)\n    {\n        _2943 = _2542_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2943 = 1.5f * _2542_fa_shadow_info[ci].x;\n    }\n    z = float4(_2889.z - ((_2943 * (1.0f + (0.5f * _2859))) / _2840), _2542_fa_shadow_info[ci].x, _2840, ((_2542_fa_shadow_info[ci].x * min(_2859, 3.0f)) * 0.5f) / _2840);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2589 = fa_shadow_depth(param, param_1);\n    float _2593;\n    if (conv.x < 0.5f)\n    {\n        _2593 = _2589;\n    }\n    else\n    {\n        _2593 = (conv.y * conv.z) / (conv.z - (_2589 * (conv.z - conv.y)));\n    }\n    return _2593;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2491;\n    if (gl_FragCoord.x >= _843_fa_stereo_px.x)\n    {\n        _2491 = _843_fa_stereo_px.x;\n    }\n    else\n    {\n        _2491 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2491, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2639 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2645 = float2(cos(_2639), sin(_2639));\n    float2 dir = _2645;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2654;\n        if (k < 0.0f)\n        {\n            _2654 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2654 = k;\n        }\n        float _2677 = clamp((_2654 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2695 = sqrt((float(i) + 0.5f) * 0.0625f) * _2677;\n            float2 param_3 = uv + (dir * (_2542_fa_shadow_bias.zw * _2695));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2709 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2709 < (zr - (_2695 * plane)))\n            {\n                sum += _2709;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2737 = sum / cnt;\n        float _2747;\n        if (k < 0.0f)\n        {\n            _2747 = (-k) / max(_2737, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2747 = k;\n        }\n        fa_shadow_want = ((max(zr - _2737, 0.0f) * unit) * _2747) / texel_m;\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2645;\n    }\n    float lit = 0.0f;\n    int _2775 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2775; i_1++)\n    {\n        float _2794 = sqrt((float(i_1) + 0.5f) / float(_2775)) * radius;\n        float2 param_7 = uv + (dir * (_2542_fa_shadow_bias.zw * _2794));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2794 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2775);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_843_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4292 = int(_2542_fa_shadow_cfg.x + 0.5f);\n    if (_4292 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4301 = _2542_fa_shadow_lcfg.y > 0.5f;\n    float _4311 = dot(world - _2542_fa_shadow_eye.xyz, _2542_fa_shadow_fwd.xyz);\n    float _4314;\n    if (_4301)\n    {\n        _4314 = _2542_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4292 - 1;\n        _4314 = fa_shadow_split_at(param);\n    }\n    if (_4311 > _4314)\n    {\n        return 1.0f;\n    }\n    int _4336 = int(_2542_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4301)\n    {\n        int _4353 = int(_2542_fa_vsm_sel.w + 0.5f);\n        float _4368 = log2(max(((_2542_fa_vsm_sel.x * _4311) + _2542_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2542_fa_vsm_sel.z;\n        int _4373 = clamp(int(floor(_4368)), 0, _4353);\n        own = _4373;\n        if (((_2542_fa_shadow_cfg.y > 0.0f) && (_4368 > 0.0f)) && (_4373 < _4353))\n        {\n            t = clamp((frac(_4368) - (1.0f - _2542_fa_shadow_cfg.y)) / _2542_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4398 = (_4336 == 2) && (own < _4353);\n        wide = _4398;\n        int _4400;\n        if (_4398)\n        {\n            _4400 = min((own + 2), _4353);\n        }\n        else\n        {\n            _4400 = own;\n        }\n        m = _4400;\n        end = _4353 + 1;\n        tries = _4353 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4416 = _4292 > 1;\n        bool _4423;\n        if (_4416)\n        {\n            _4423 = _4311 > _2542_fa_shadow_split.x;\n        }\n        else\n        {\n            _4423 = _4416;\n        }\n        if (_4423)\n        {\n            m = 1;\n        }\n        bool _4427 = _4292 > 2;\n        bool _4434;\n        if (_4427)\n        {\n            _4434 = _4311 > _2542_fa_shadow_split.y;\n        }\n        else\n        {\n            _4434 = _4427;\n        }\n        if (_4434)\n        {\n            m = 2;\n        }\n        bool _4438 = _4292 > 3;\n        bool _4445;\n        if (_4438)\n        {\n            _4445 = _4311 > _2542_fa_shadow_split.z;\n        }\n        else\n        {\n            _4445 = _4438;\n        }\n        if (_4445)\n        {\n            m = 3;\n        }\n        int _4449 = min(_4292, 4);\n        end = _4449;\n        tries = _4449;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4301)\n    {\n        pa = float4(dot(world, _2542_fa_vsm_ax.xyz), dot(world, _2542_fa_vsm_ay.xyz), dot(n, _2542_fa_vsm_ax.xyz), dot(n, _2542_fa_vsm_ay.xyz));\n        float _4485 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4491 = sqrt(1.0f - (_4485 * _4485));\n        pb = float4(dot(world, _2542_fa_vsm_az.xyz), dot(n, _2542_fa_vsm_az.xyz), _4491, min(_4491 / max(_4485, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    int _4653;\n    float _4681;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4301)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4538 = fa_vsm_page_at(param_1, param_2);\n            float _4540 = _4538.w;\n            bool _4541 = _4540 >= 0.0f;\n            has = _4541;\n            none = (_4540 > (-1.5f)) && (!_4541);\n            if (_4541)\n            {\n                float4 param_3 = _4538;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4561 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4561;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4577 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4577;\n        }\n        float v = -1.0f;\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4336;\n            float param_25 = _2542_fa_shadow_cfg.w;\n            float _4611 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25);\n            v = _4611;\n        }\n        if (wide)\n        {\n            wide = false;\n            bool _4620 = (v >= 0.0f) && (v < 1.0f);\n            bool _4631;\n            if (_4620)\n            {\n                _4631 = (fa_shadow_want * exp2(float(m - own))) > 3.5f;\n            }\n            else\n            {\n                _4631 = _4620;\n            }\n            if (!_4631)\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4653 = end;\n            }\n            else\n            {\n                _4653 = m + 1;\n            }\n            m = _4653;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4301)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2542_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_26 = m - 1;\n                    _4681 = fa_shadow_split_at(param_26);\n                }\n                else\n                {\n                    _4681 = _2542_fa_shadow_fwd.w;\n                }\n                int param_27 = m;\n                float _4700 = _2542_fa_shadow_cfg.y * max(fa_shadow_split_at(param_27) - _4681, 9.9999997473787516355514526367188e-05f);\n                int param_28 = m;\n                t = clamp((_4311 - (fa_shadow_split_at(param_28) - _4700)) / _4700, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4301)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4301)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4749 = max(_2542_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2542_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4311 - (_2542_fa_shadow_split.x - _4749)) / _4749, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4770;\n        if ((found + 1) < _4292)\n        {\n            _4770 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4770 = 1.0f;\n        }\n        s = lerp(s, _4770, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4942 = _843_fa_ct_b.y > 0.5f;\n    bool _4948;\n    if (_4942)\n    {\n        _4948 = _843_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4948 = _4942;\n    }\n    if (_4948)\n    {\n        float _4962 = dot(_843_fa_ct_fwd.xyz, fa_world_pos) + _843_fa_ct_fwd.w;\n        float4 _4970 = float4(fa_world_pos, 1.0f);\n        float _4976 = dot(_843_fa_ct_vpw, _4970);\n        if (_4976 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4995 = float2(dot(_843_fa_ct_vpx, _4970), dot(_843_fa_ct_vpy, _4970)) / _4976.xx;\n            float _5000 = (_4995.x * 0.5f) + 0.5f;\n            float _5004;\n            if (_843_fa_ct_a.y > 0.5f)\n            {\n                _5004 = (_4995.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5004 = 0.5f - (_4995.y * 0.5f);\n            }\n            bool _5020 = _5000 >= 0.0f;\n            bool _5026;\n            if (_5020)\n            {\n                _5026 = _5000 < 1.0f;\n            }\n            else\n            {\n                _5026 = _5020;\n            }\n            bool _5032;\n            if (_5026)\n            {\n                _5032 = _5004 >= 0.0f;\n            }\n            else\n            {\n                _5032 = _5026;\n            }\n            bool _5038;\n            if (_5032)\n            {\n                _5038 = _5004 < 1.0f;\n            }\n            else\n            {\n                _5038 = _5032;\n            }\n            if (_5038)\n            {\n                float4 _5063 = fa_screen_tex.Load(int3(clamp(int2(float2(_5000, _5004) * _843_fa_ct_a.zw), int2(0, 0), int2(_843_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _5066 = _5063.w > 0.5f;\n                bool _5082;\n                if (_5066)\n                {\n                    _5082 = abs(_4962 - _5063.x) <= (((0.00200000009499490261077880859375f * _4962) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5082 = _5066;\n                }\n                if (_5082)\n                {\n                    rt_hit = true;\n                    rt_vis = _5063.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5089 = !rt_hit;\n    bool _5096;\n    if (!_5089)\n    {\n        _5096 = _843_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5096 = _5089;\n    }\n    if (_5096)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5105 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5105;\n    }\n    if (rt_hit)\n    {\n        float _5112;\n        if (_843_fa_ct_b.z > 0.5f)\n        {\n            _5112 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5112 = rt_vis;\n        }\n        return _5112;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _5135 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _5138 = _5135.w > 0.5f;\n    bool _5148;\n    if (_5138)\n    {\n        _5148 = abs(d - _5135.x) <= tol;\n    }\n    else\n    {\n        _5148 = _5138;\n    }\n    if (_5148)\n    {\n        best = min(best, mod(floor(_5135.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3371 = int(face.y + 0.5f);\n    int _3382 = 32 >> _3371;\n    int _3385 = 32 >> ((want < _3371) ? _3371 : want);\n    int n = _3385;\n    float2 _3397 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3409 = int2(clamp(floor(_3397 * float(_3385)), 0.0f.xx, float(_3385 - 1).xx));\n    int2 page = _3409;\n    int _3427 = (((((_3382 * _3382) - (_3385 * _3385)) * 4) / 3) + (_3409.y * _3385)) + _3409.x;\n    int param = int(face.x + 0.5f) + (_3427 >> 2);\n    float4 _3437 = fa_light_texel(param);\n    int _3440 = _3427 & 3;\n    float _3444;\n    if (_3440 == 0)\n    {\n        _3444 = _3437.x;\n    }\n    else\n    {\n        float _3452;\n        if (_3440 == 1)\n        {\n            _3452 = _3437.y;\n        }\n        else\n        {\n            float _3460;\n            if (_3440 == 2)\n            {\n                _3460 = _3437.z;\n            }\n            else\n            {\n                _3460 = _3437.w;\n            }\n            _3452 = _3460;\n        }\n        _3444 = _3452;\n    }\n    if (_3444 < 0.5f)\n    {\n        return -1;\n    }\n    int _3479 = int(_3444 + 0.5f);\n    int _3483 = (_3479 >> 14) & 15;\n    int _3485 = 32 >> _3483;\n    n = _3485;\n    float _3488 = float(_3485);\n    page = int2(clamp(floor(_3397 * _3488), 0.0f.xx, float(_3485 - 1).xx));\n    int _3500 = (_3479 & 16383) - 1;\n    int _3505 = int(_2542_fa_vsm_az.w + 0.5f);\n    float _3516 = ((2.0f * face.z) * q.z) / (_3488 * 128.0f);\n    float _3521;\n    if (biases.y > 0.0f)\n    {\n        _3521 = biases.y;\n    }\n    else\n    {\n        _3521 = 1.5f * _3516;\n    }\n    float3 _3535 = q + (dq * _3521);\n    float _3543 = _3535.z;\n    int _3563 = _3500 / _3505;\n    float2 _3573 = float2(float(_3500 - (_3563 * _3505)), float(_3563)) * 136.0f;\n    uv = ((_3573 + 4.0f.xx) + clamp(((((_3535.xy / ((2.0f * face.z) * max(_3543, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2542_fa_vsm_atlas.xy;\n    rect = float4((_3573 + 0.5f.xx) / _2542_fa_vsm_atlas.xy, (_3573 + 135.5f.xx) / _2542_fa_vsm_atlas.xy);\n    float _3603;\n    if (biases.x > 0.0f)\n    {\n        _3603 = biases.x;\n    }\n    else\n    {\n        _3603 = 1.5f * _3516;\n    }\n    z = float4(_3543 - (_3603 * (1.0f + (0.5f * biases.z))), _3516, (_3516 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3479 >> 18);\n    return _3483;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3637 = _843_fa_pbr.z < 0.5f;\n    bool _3644;\n    if (!_3637)\n    {\n        _3644 = _2542_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3644 = _3637;\n    }\n    if (_3644)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2542_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3657 = fa_light_texel(param);\n    float _3658 = _3657.x;\n    if (_3658 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3667 = int(_3658 + 0.5f);\n    int param_1 = _3667;\n    float4 _3671 = fa_light_texel(param_1);\n    int param_2 = _3667 + 1;\n    float4 _3676 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3679 = _3671.y;\n    if (_3679 > 0.0f)\n    {\n        float _3696 = 1.0f - smoothstep(0.75f * _3679, _3679, length(world - _2542_fa_shadow_eye.xyz));\n        fade = _3696;\n        if (_3696 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3704 = _3671.x;\n    bool _3705 = _3704 > 2.5f;\n    int face = 0;\n    bool _3709 = _3704 > 3.5f;\n    bool _3721;\n    if (!_3709)\n    {\n        bool _3714 = !_3705;\n        bool _3720;\n        if (_3714)\n        {\n            _3720 = _3704 > 1.5f;\n        }\n        else\n        {\n            _3720 = _3714;\n        }\n        _3721 = _3720;\n    }\n    else\n    {\n        _3721 = _3709;\n    }\n    if (_3721)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3735 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3741 = sqrt(1.0f - (_3735 * _3735));\n    int _3746 = int(_3671.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3705)\n    {\n        int param_4 = _3667 + 2;\n        float4 _3765 = fa_light_texel(param_4);\n        int param_5 = (_3667 + 3) + face;\n        float4 _3772 = fa_light_texel(param_5);\n        if (_3772.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3783 = world - lpos;\n        float3 axis;\n        if (_3709)\n        {\n            int param_6 = face;\n            float3 param_7 = _3783;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3741;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3667 + 4;\n            float3 _3813 = fa_light_texel(param_12).xyz;\n            int param_13 = _3667 + 5;\n            float3 _3819 = fa_light_texel(param_13).xyz;\n            int param_14 = _3667 + 6;\n            float3 _3825 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3783, _3813), dot(_3783, _3819), dot(_3783, _3825));\n            float3 _3845 = float3(dot(n, _3813), dot(n, _3819), dot(n, _3825));\n            axis = _3845;\n            dq = _3845 * _3741;\n        }\n        planes = _3765.xy;\n        bool _3855 = q.z < _3765.x;\n        bool _3864;\n        if (!_3855)\n        {\n            _3864 = q.z > planes.y;\n        }\n        else\n        {\n            _3864 = _3855;\n        }\n        bool _3877;\n        if (!_3864)\n        {\n            _3877 = abs(q.x) > (_3765.w * q.z);\n        }\n        else\n        {\n            _3877 = _3864;\n        }\n        bool _3890;\n        if (!_3877)\n        {\n            _3890 = abs(q.y) > (_3765.w * q.z);\n        }\n        else\n        {\n            _3890 = _3877;\n        }\n        if (_3890)\n        {\n            return 1.0f;\n        }\n        float _3897 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3676.xy, min(sqrt(1.0f - (_3897 * _3897)) / max(abs(dot(n, _3783)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3772.xy, _3765.w, 0.0f);\n        int _3970 = clamp(int(floor(log2(max(max((_2542_fa_vsm_sel.x * dot(world - _2542_fa_shadow_eye.xyz, _2542_fa_shadow_fwd.xyz)) + _2542_fa_vsm_sel.y, 0.0f) / max(_3765.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3676.z)), int(_3772.z + 0.5f), 5);\n        own = _3970;\n        bool _3975 = (_3746 == 2) && (_3970 < 5);\n        wide = _3975;\n        tries = _3975 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3984 = (_3667 + 2) + (face * 6);\n        int param_15 = _3984;\n        int param_16 = _3984 + 1;\n        int param_17 = _3984 + 3;\n        float4 _3998 = fa_light_texel(param_17);\n        int param_18 = _3984 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3984 + 5;\n        float4 _4007 = fa_light_texel(param_19);\n        float _4019 = _4007.x * max(dot(_3998, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4036 = clamp(dot(n, _3998.xyz), -1.0f, 1.0f);\n        float _4055 = min(sqrt(1.0f - (_4036 * _4036)) / max(abs(dot(n, world - lpos)) / max(dot(_3998, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4058 = _3676.y;\n        float _4060;\n        if (_4058 > 0.0f)\n        {\n            _4060 = _4058;\n        }\n        else\n        {\n            _4060 = 1.5f * _4019;\n        }\n        float4 _4080 = float4(world + (n * (_4060 * _3741)), 1.0f);\n        float _4084 = dot(_3998, _4080);\n        if (_4084 < _4007.y)\n        {\n            return 1.0f;\n        }\n        float2 _4101 = float2(dot(fa_light_texel(param_15), _4080), dot(fa_light_texel(param_16), _4080)) / _4084.xx;\n        uv = _4101;\n        bool _4106 = _4101.x < rect.x;\n        bool _4115;\n        if (!_4106)\n        {\n            _4115 = uv.x > rect.z;\n        }\n        else\n        {\n            _4115 = _4106;\n        }\n        bool _4124;\n        if (!_4115)\n        {\n            _4124 = uv.y < rect.y;\n        }\n        else\n        {\n            _4124 = _4115;\n        }\n        bool _4133;\n        if (!_4124)\n        {\n            _4133 = uv.y > rect.w;\n        }\n        else\n        {\n            _4133 = _4124;\n        }\n        if (_4133)\n        {\n            return 1.0f;\n        }\n        float _4139 = _3676.x;\n        float _4141;\n        if (_4139 > 0.0f)\n        {\n            _4141 = _4139;\n        }\n        else\n        {\n            _4141 = 1.5f * _4019;\n        }\n        z = float4(_4084 - (_4141 * (1.0f + (0.5f * _4055))), _4019, (_4019 * min(_4055, 3.0f)) * 0.5f, 0.0f);\n        planes = _4007.yz;\n    }\n    float s = -1.0f;\n    int _4181;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3705)\n        {\n            if (wide)\n            {\n                _4181 = min((own + 2), 5);\n            }\n            else\n            {\n                _4181 = own;\n            }\n            int param_20 = _4181;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4202 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4202;\n            if (_4202 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3746;\n        float param_37 = _3671.w;\n        float _4241 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37);\n        if (wide)\n        {\n            wide = false;\n            bool _4246 = _4241 < 1.0f;\n            bool _4257;\n            if (_4246)\n            {\n                _4257 = (fa_shadow_want * exp2(float(got - own))) > 3.5f;\n            }\n            else\n            {\n                _4257 = _4246;\n            }\n            if (!_4257)\n            {\n                continue;\n            }\n        }\n        s = _4241;\n        if (_3705)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4272;\n    if (s < 0.0f)\n    {\n        _4272 = 1.0f;\n    }\n    else\n    {\n        _4272 = lerp(1.0f, s, fade);\n    }\n    return _4272;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _5168 = _843_fa_ct_b.w > 0.5f;\n    bool _5174;\n    if (_5168)\n    {\n        _5174 = _843_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5174 = _5168;\n    }\n    bool _5180;\n    if (_5174)\n    {\n        _5180 = _2542_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5180 = _5174;\n    }\n    if (_5180)\n    {\n        int param = (int(_2542_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5192 = fa_light_texel(param);\n        float _5193 = _5192.z;\n        if (_5193 > 0.5f)\n        {\n            traced = true;\n            float _5206 = dot(_843_fa_ct_fwd.xyz, world) + _843_fa_ct_fwd.w;\n            float _5212 = ((0.00200000009499490261077880859375f * _5206) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _5218 = float4(world, 1.0f);\n            float _5223 = dot(_843_fa_ct_vpw, _5218);\n            if (_5223 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5240 = float2(dot(_843_fa_ct_vpx, _5218), dot(_843_fa_ct_vpy, _5218)) / _5223.xx;\n                float _5245 = (_5240.x * 0.5f) + 0.5f;\n                float _5249;\n                if (_843_fa_ct_a.y > 0.5f)\n                {\n                    _5249 = (_5240.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5249 = 0.5f - (_5240.y * 0.5f);\n                }\n                bool _5265 = _5245 >= 0.0f;\n                bool _5271;\n                if (_5265)\n                {\n                    _5271 = _5245 < 1.0f;\n                }\n                else\n                {\n                    _5271 = _5265;\n                }\n                bool _5277;\n                if (_5271)\n                {\n                    _5277 = _5249 >= 0.0f;\n                }\n                else\n                {\n                    _5277 = _5271;\n                }\n                bool _5283;\n                if (_5277)\n                {\n                    _5283 = _5249 < 1.0f;\n                }\n                else\n                {\n                    _5283 = _5277;\n                }\n                if (_5283)\n                {\n                    int2 _5290 = int2(_843_fa_ct_a.zw);\n                    int2 _5301 = clamp(int2(float2(_5245, _5249) * _843_fa_ct_a.zw), int2(0, 0), _5290 - int2(1, 1));\n                    float _5305;\n                    if (_5193 < 1.5f)\n                    {\n                        _5305 = 1.0f;\n                    }\n                    else\n                    {\n                        _5305 = (_5193 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5320 = fa_screen_tex.Load(int3(_5301, 0));\n                    bool _5323 = _5320.w > 0.5f;\n                    bool _5333;\n                    if (_5323)\n                    {\n                        _5333 = abs(_5206 - _5320.x) <= _5212;\n                    }\n                    else\n                    {\n                        _5333 = _5323;\n                    }\n                    if (_5333)\n                    {\n                        best = mod(floor(_5320.z / _5305), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5301 + int2(-1, -1);\n                        int2 param_2 = _5290;\n                        float param_3 = _5206;\n                        float param_4 = _5212;\n                        float param_5 = _5305;\n                        float param_6 = best;\n                        float _5358 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5358;\n                        int2 param_7 = _5301 + int2(0, -1);\n                        int2 param_8 = _5290;\n                        float param_9 = _5206;\n                        float param_10 = _5212;\n                        float param_11 = _5305;\n                        float param_12 = _5358;\n                        float _5373 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5373;\n                        int2 param_13 = _5301 + int2(1, -1);\n                        int2 param_14 = _5290;\n                        float param_15 = _5206;\n                        float param_16 = _5212;\n                        float param_17 = _5305;\n                        float param_18 = _5373;\n                        float _5388 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5388;\n                        int2 param_19 = _5301 + int2(-1, 0);\n                        int2 param_20 = _5290;\n                        float param_21 = _5206;\n                        float param_22 = _5212;\n                        float param_23 = _5305;\n                        float param_24 = _5388;\n                        float _5403 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5403;\n                        int2 param_25 = _5301 + int2(1, 0);\n                        int2 param_26 = _5290;\n                        float param_27 = _5206;\n                        float param_28 = _5212;\n                        float param_29 = _5305;\n                        float param_30 = _5403;\n                        float _5418 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5418;\n                        int2 param_31 = _5301 + int2(-1, 1);\n                        int2 param_32 = _5290;\n                        float param_33 = _5206;\n                        float param_34 = _5212;\n                        float param_35 = _5305;\n                        float param_36 = _5418;\n                        float _5433 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5433;\n                        int2 param_37 = _5301 + int2(0, 1);\n                        int2 param_38 = _5290;\n                        float param_39 = _5206;\n                        float param_40 = _5212;\n                        float param_41 = _5305;\n                        float param_42 = _5433;\n                        float _5448 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5448;\n                        int2 param_43 = _5301 + int2(1, 1);\n                        int2 param_44 = _5290;\n                        float param_45 = _5206;\n                        float param_46 = _5212;\n                        float param_47 = _5305;\n                        float param_48 = _5448;\n                        float _5463 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5463;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5466 = !traced;\n    bool _5473;\n    if (!_5466)\n    {\n        _5473 = _843_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5473 = _5466;\n    }\n    if (_5473)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5486 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5486;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _7618 = _843_fa_ct_a.x < 0.5f;\n    bool _7625;\n    if (!_7618)\n    {\n        _7625 = _2542_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _7625 = _7618;\n    }\n    if (_7625)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2542_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _7638 = fa_light_texel(param);\n    float _7639 = _7638.y;\n    float len = _7639;\n    if (_7639 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _7649 = _843_fa_stereo_px.x > 0.0f;\n    bool _7657;\n    if (_7649)\n    {\n        _7657 = gl_FragCoord.x >= _843_fa_stereo_px.x;\n    }\n    else\n    {\n        _7657 = _7649;\n    }\n    float4 _7658;\n    if (_7657)\n    {\n        _7658 = _843_fa_camera_pos_r;\n    }\n    else\n    {\n        _7658 = _843_fa_camera_pos;\n    }\n    float _7669 = length(world - _7658.xyz);\n    float _7678 = 1.0f - smoothstep(0.5f * _843_fa_ct_b.x, _843_fa_ct_b.x, _7669);\n    if (_7678 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _7684 = len;\n    float _7687 = min(_7684, 0.89999997615814208984375f * dist);\n    len = _7687;\n    float _7692 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _7669);\n    float _7697 = _7692 + (0.5f * _7687);\n    float3 _7703 = world + (gn * _7692);\n    float _7705 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _7766;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7720 = (float(k) + _7705) * 0.083333335816860198974609375f;\n        float3 _7728 = _7703 + (l * (_7720 * len));\n        float4 _7734 = float4(_7728, 1.0f);\n        float _7739 = dot(_843_fa_ct_vpw, _7734);\n        if (_7739 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _7757 = float2(dot(_843_fa_ct_vpx, _7734), dot(_843_fa_ct_vpy, _7734)) / _7739.xx;\n        float _7761 = _7757.x * 0.5f;\n        float _7762 = _7761 + 0.5f;\n        if (_843_fa_ct_a.y > 0.5f)\n        {\n            _7766 = (_7757.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7766 = 0.5f - (_7757.y * 0.5f);\n        }\n        bool _7782 = _7762 < 0.0f;\n        bool _7789;\n        if (!_7782)\n        {\n            _7789 = _7762 >= 1.0f;\n        }\n        else\n        {\n            _7789 = _7782;\n        }\n        bool _7796;\n        if (!_7789)\n        {\n            _7796 = _7766 < 0.0f;\n        }\n        else\n        {\n            _7796 = _7789;\n        }\n        bool _7803;\n        if (!_7796)\n        {\n            _7803 = _7766 >= 1.0f;\n        }\n        else\n        {\n            _7803 = _7796;\n        }\n        if (_7803)\n        {\n            break;\n        }\n        float4 _7827 = fa_screen_tex.Load(int3(clamp(int2(float2(_7762, _7766) * _843_fa_ct_a.zw), int2(0, 0), int2(_843_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_7827.w < 0.5f)\n        {\n            continue;\n        }\n        float _7845 = (dot(_843_fa_ct_fwd.xyz, _7728) + _843_fa_ct_fwd.w) - _7827.x;\n        if ((_7845 > _7692) && (_7845 < _7697))\n        {\n            occ = max(occ, (1.0f - (_7720 * _7720)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_7762, 0.5f - _7761), min(_7766, 1.0f - _7766))));\n        }\n    }\n    return 1.0f - (occ * _7678);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _8503 = fa_baked_keep(param);\n    if (_8503 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _12989 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _12989;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8529 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _12991 = _8529.color;\n    float _12992 = _8529.attenuation;\n    float _12993 = _8529.shadow;\n    bool _8532 = _8529.type == 0;\n    if (_8532 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8529.direction;\n        float _8543 = fa_shadow_factor(param_5, param_6);\n        _12993 = _8543;\n        _12991 *= _8543;\n    }\n    else\n    {\n        bool _8554 = _8529.type != 0;\n        bool _8560;\n        if (_8554)\n        {\n            _8560 = _12992 > 0.0f;\n        }\n        else\n        {\n            _8560 = _8554;\n        }\n        if (_8560)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8529.direction;\n            float _8579 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12993 = _8579;\n            _12991 *= _8579;\n        }\n    }\n    bool _8589 = _843_fa_ct_a.x > 0.5f;\n    bool _8595;\n    if (_8589)\n    {\n        _8595 = _12992 > 0.0f;\n    }\n    else\n    {\n        _8595 = _8589;\n    }\n    if (_8595)\n    {\n        float _8602;\n        if (_8532)\n        {\n            _8602 = 1000000000.0f;\n        }\n        else\n        {\n            _8602 = _8529._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8529.direction;\n        float param_18 = _8602;\n        float _8620 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12993 *= _8620;\n        _12991 *= _8620;\n    }\n    float _8633 = _12992;\n    float _8634 = _8633 * _8503;\n    _12992 = _8634;\n    float3 _8638 = _12991;\n    float3 _8639 = _8638 * _8503;\n    _12991 = _8639;\n    LightSample _13008 = { _8529.direction, _8639, _8634, _12993, _8529._distance, _8529.type };\n    return _13008;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _8710 = v - (n * dot(v, n));\n    float3 t = _8710;\n    float _8714 = dot(_8710, _8710);\n    float l2 = _8714;\n    if (_8714 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _8724;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _8724 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _8724 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _8724;\n        l2 = dot(_8724, _8724);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _9111;\n    if ((j == 0) || (j == 7))\n    {\n        _9111 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9121;\n        if ((j == 3) || (j == 4))\n        {\n            _9121 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9121 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9111 = _9121;\n    }\n    float _9142;\n    if ((j == 1) || (j == 2))\n    {\n        _9142 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9151;\n        if ((j == 5) || (j == 6))\n        {\n            _9151 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9151 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9142 = _9151;\n    }\n    return (pc + (ex * _9111)) + (ey * _9142);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _8759 = dot(a, a);\n    float _8763 = dot(b, b);\n    if ((_8759 < 1.0000000195414813782625560981111e-24f) || (_8763 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8777 = a * rsqrt(_8759);\n    float3 _8782 = b * rsqrt(_8763);\n    float _8786 = dot(_8777, _8782);\n    float _8789 = abs(_8786);\n    float g = (((((((((((0.0416471660137176513671875f * _8789) - 0.1924748718738555908203125f) * _8789) + 0.4179156124591827392578125f) * _8789) - 0.616057217121124267578125f) * _8789) + 0.777722418308258056640625f) * _8789) - 0.999542415142059326171875f) * _8789) + 1.570791721343994140625f;\n    if (_8786 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_8786 * _8786), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_8777, _8782) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _8846 = a.z > 0.0f;\n    bool _8850 = b.z > 0.0f;\n    if (_8846 && _8850)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8846 != _8850)\n        {\n            float3 _8885 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8885.z = 0.0f;\n            if (_8846)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _8885;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8885;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _8885;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8885;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _8934 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _8960 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _8986 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9012 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _8934;\n    float3 param_1 = _8960;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _8960;\n    float3 param_7 = _8986;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _8986;\n    float3 param_13 = _9012;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9012;\n    float3 param_19 = _8934;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _9180 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _9198;\n    for (int k = 0; k < (2 * _9180); k++)\n    {\n        bool _9195 = k >= _9180;\n        if (_9195)\n        {\n            _9198 = k - _9180;\n        }\n        else\n        {\n            _9198 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9180 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9244 = 2 * _9198;\n            int param_4 = _9244 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9244 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9244 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _9281 = _9195.xxxx;\n        float4 param_16 = float4(_9281.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _9281.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _9281.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _9281.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9292 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9195)\n        {\n            float2 _13315 = sum;\n            _13315.y = _13315.y + _9292;\n            sum = _13315;\n        }\n        else\n        {\n            float2 _13318 = sum;\n            _13318.x = _13318.x + _9292;\n            sum = _13318;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9316 = fa_light_base(param);\n    int param_1 = _9316;\n    int param_2 = _9316 + 1;\n    int param_3 = _9316 + 2;\n    int param_4 = _9316 + 4;\n    float4 _9338 = fa_light_texel(param_4);\n    int param_5 = _9316 + 5;\n    float4 _9343 = fa_light_texel(param_5);\n    int param_6 = _9316 + 6;\n    float4 _9348 = fa_light_texel(param_6);\n    float _9349 = _9348.w;\n    float3 _9354 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9356 = _9349 < 1.5f;\n    bool _9363;\n    if (_9356)\n    {\n        _9363 = dot(normalize(fa_light_texel(param_3).xyz), _9354) >= 0.0f;\n    }\n    else\n    {\n        _9363 = _9356;\n    }\n    if (_9363)\n    {\n        return 0.0f.xxx;\n    }\n    bool _9372 = (_9349 > 0.5f) && _9356;\n    float _9376 = _9372 ? 1.0539000034332275390625f : 1.0f;\n    float3 _9379 = _9338.xyz;\n    float _9381 = _9338.w;\n    float3 _9387 = _9343.xyz;\n    float _9389 = _9343.w;\n    float3 up = _9387 * (_9389 * _9376);\n    float _9395;\n    if (_9372)\n    {\n        _9395 = (3.1415927410125732421875f * _9381) * _9381;\n    }\n    else\n    {\n        _9395 = (4.0f * _9381) * _9389;\n    }\n    if (_9349 > 1.5f)\n    {\n        float3 _9421 = cross(_9379, -_9354);\n        float3 perp = _9421;\n        float _9425 = dot(_9421, _9421);\n        float3 _9428;\n        if (_9425 > 1.0000000133514319600180897396058e-10f)\n        {\n            _9428 = perp * rsqrt(_9425);\n        }\n        else\n        {\n            _9428 = _9387;\n        }\n        perp = _9428;\n        up = _9428 * _9389;\n    }\n    float _9449 = max(_9395, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _9459 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _9459;\n    float3 param_10 = n;\n    float3 param_11 = _9354;\n    float3 param_12 = _9459;\n    float3 param_13 = n;\n    float3 param_14 = _9379 * (_9381 * _9376);\n    float3 param_15 = _9459;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _9490 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _9490;\n    float2 param_21 = _9490 + float2(64.0f, 0.0f);\n    float4 _9500 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9349;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _9512 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9512.x) + (((f0 * _9500.x) + ((f90.xxx - f0) * _9500.y)) * _9512.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_9354, _9354)) + _9449) / _9449) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7229 = 1.0f / alpha;\n    return ((2.0f + _7229) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _7229)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _7264 = max(dot(L.nc, l), 0.0f);\n    float _7270 = max(dot(L.nc, h), 0.0f);\n    float _7279 = ((_7270 * _7270) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _7279) * _7279)) * (0.5f / max(lerp((2.0f * _7264) * L.coat_ndv, _7264 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _7264)) * _7264;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _9549;\n    if (L.sheen_on)\n    {\n        _9549 = L.sheen_scale;\n    }\n    else\n    {\n        _9549 = 1.0f;\n    }\n    float3 result = base * (L.keep * _9549);\n    float3 _9562 = normalize(l + v);\n    int param = li;\n    float3 _9573 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _9582 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _9562), 0.0f);\n        float param_3 = _9582;\n        float param_4 = ndv;\n        result += ((L.sheen * _9573) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _9582)) * _9582) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _9562;\n        float param_8 = max(dot(v, _9562), 0.0f);\n        result += (_9573 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7132 = tdh / at;\n    float _7136 = bdh / ab;\n    float _7148 = ((_7132 * _7132) + (_7136 * _7136)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _7148) * _7148);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _7332 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _7336 = max(_7332 * 0.25f, 1.0f);\n    float _7358 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7362 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _7358) * pow(sqrt(max(1.0f - (_7358 * _7358), 0.0f)), _7332)) * (_7332 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _7362) * pow(sqrt(max(1.0f - (_7362 * _7362), 0.0f)), _7336)) * (_7336 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7409 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _7422 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7488 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _7488) * _7488);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_7422 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7409);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7422;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_7422 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7409, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _7409));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6396 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6399 = _6396.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6399 * _6399, exp2((-9.27999973297119140625f) * ndv)) * _6399) + _6396.y)) + _6396.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5831 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5838 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5845 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5851 = dot(bx.xyz, d);\n    float _5855 = dot(by.xyz, d);\n    float _5859 = dot(bz.xyz, d);\n    float _5865;\n    if (_5851 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5865 = (1.0f - _5831) / _5851;\n    }\n    else\n    {\n        float _5879;\n        if (_5851 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5879 = ((-1.0f) - _5831) / _5851;\n        }\n        else\n        {\n            _5879 = 1000000015047466219876688855040.0f;\n        }\n        _5865 = _5879;\n    }\n    float tx = _5865;\n    float _5896;\n    if (_5855 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5896 = (1.0f - _5838) / _5855;\n    }\n    else\n    {\n        float _5909;\n        if (_5855 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5909 = ((-1.0f) - _5838) / _5855;\n        }\n        else\n        {\n            _5909 = 1000000015047466219876688855040.0f;\n        }\n        _5896 = _5909;\n    }\n    float ty = _5896;\n    float _5925;\n    if (_5859 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5925 = (1.0f - _5845) / _5859;\n    }\n    else\n    {\n        float _5938;\n        if (_5859 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5938 = ((-1.0f) - _5845) / _5859;\n        }\n        else\n        {\n            _5938 = 1000000015047466219876688855040.0f;\n        }\n        _5925 = _5938;\n    }\n    float _5950 = tx;\n    float _5953 = (_5950 > 0.0f) ? _5950 : 1000000015047466219876688855040.0f;\n    tx = _5953;\n    float _5954 = ty;\n    float _5957 = (_5954 > 0.0f) ? _5954 : 1000000015047466219876688855040.0f;\n    ty = _5957;\n    float _5967 = min(_5953, min(_5957, (_5925 > 0.0f) ? _5925 : 1000000015047466219876688855040.0f));\n    if (_5967 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _5983 = (fa_world_pos + (d * _5967)) - posw.xyz;\n    float3 _5988;\n    if (dot(_5983, _5983) > 1.0000000133514319600180897396058e-10f)\n    {\n        _5988 = normalize(_5983);\n    }\n    else\n    {\n        _5988 = d;\n    }\n    return _5988;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5664;\n    if (lv == 0)\n    {\n        _5664 = 0.0f;\n    }\n    else\n    {\n        _5664 = res + 2.0f;\n    }\n    float _5674;\n    if (lv == 0)\n    {\n        _5674 = 0.0f;\n    }\n    else\n    {\n        _5674 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5664, _5674)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5720;\n    if (res > 64.5f)\n    {\n        _5720 = 5.0f;\n    }\n    else\n    {\n        _5720 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5735 = clamp(rough, 0.0f, 1.0f) * (_5720 - 1.0f);\n    int _5742 = int(min(floor(_5735), _5720 - 2.0f));\n    float _5747 = _5735 - float(_5742);\n    float3 param = d;\n    float2 _5751 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5742;\n    float2 param_4 = _5751;\n    float3 _5761 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5747 < 0.00200000009499490261077880859375f)\n    {\n        return _5761;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5742 + 1;\n    float2 param_8 = _5751;\n    return lerp(_5761, fa_probe_level(param_5, param_6, param_7, param_8), _5747.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6014 = (1.0f - _843_fa_rpa_tile.w) - _843_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6018 = _6014 > 0.0005000000237487256526947021484375f;\n    bool _6024;\n    if (_6018)\n    {\n        _6024 = _843_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6024 = _6018;\n    }\n    if (_6024)\n    {\n        float _6030 = rough * rough;\n        float _6059 = 0.60000002384185791015625f * _6030;\n        outc = lerp(lerp(_843_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_843_fa_env_horizon.xyz, _843_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6030)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6059, 0.0500000007450580596923828125f + _6059, d.y).xxx), ((_843_fa_env_sky.xyz + _843_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6030 * 0.60000002384185791015625f).xxx) * _6014;\n    }\n    float4 _6123;\n    float4 _6144;\n    float4 _6158;\n    float4 _6172;\n    float4 _6186;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _843_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6014;\n        bool _6113;\n        if (_6018)\n        {\n            _6113 = _843_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6113 = _6018;\n        }\n        bool run = _6113;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6123 = _843_fa_rpa_tile;\n            }\n            else\n            {\n                _6123 = _843_fa_rpb_tile;\n            }\n            origin = _6123.xy;\n            res = _6123.z;\n            wgt = _6123.w;\n            run = _6123.w > 0.0f;\n            if (t == 1)\n            {\n                _6144 = _843_fa_rpa_pos;\n            }\n            else\n            {\n                _6144 = _843_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6158 = _843_fa_rpa_bx;\n            }\n            else\n            {\n                _6158 = _843_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6172 = _843_fa_rpa_by;\n            }\n            else\n            {\n                _6172 = _843_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6186 = _843_fa_rpa_bz;\n            }\n            else\n            {\n                _6186 = _843_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6144;\n                float4 param_2 = _6158;\n                float4 param_3 = _6172;\n                float4 param_4 = _6186;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _6952 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6952, _6952) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_6952), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _6980;\n            if (L.aniso >= 0.0f)\n            {\n                _6980 = L.b;\n            }\n            else\n            {\n                _6980 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_6980, v), _6980), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7011 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7011.x) + (L.f90.xxx * _7011.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7081 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7081.x) + _7081.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_843_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_843_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _7948 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _7952 = fa_xm_origin(param_1);\n    float2 _7958 = (uv * _7948) - 0.5f.xx;\n    float2 _7961 = frac(_7958);\n    float2 _7964 = floor(_7958);\n    float2 param_2 = _7948;\n    float2 param_3 = _7952;\n    float2 param_4 = _7964;\n    float2 param_5 = _7948;\n    float2 param_6 = _7952;\n    float2 param_7 = _7964 + float2(1.0f, 0.0f);\n    float2 param_8 = _7948;\n    float2 param_9 = _7952;\n    float2 param_10 = _7964 + float2(0.0f, 1.0f);\n    float2 param_11 = _7948;\n    float2 param_12 = _7952;\n    float2 param_13 = _7964 + 1.0f.xx;\n    float3 _8006 = _7961.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8006), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8006), _7961.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _8025 = max(_843_fa_tr_b.w - 1.0f, 0.0f);\n    float _8029 = clamp(lod, 0.0f, _8025);\n    int _8033 = int(floor(_8029));\n    int param = _8033;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _8043 = float(_8033);\n    float _8044 = _8029 - _8043;\n    bool _8046 = _8044 > 0.001000000047497451305389404296875f;\n    bool _8053;\n    if (_8046)\n    {\n        _8053 = _8043 < _8025;\n    }\n    else\n    {\n        _8053 = _8046;\n    }\n    if (_8053)\n    {\n        int param_2 = _8033 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _8044.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _8079 = fa_env_brdf(param, param_1);\n    float3 _8103 = ((1.0f.xxx - clamp((f0 * _8079.x) + (f90.xxx * _8079.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _8103;\n    float _8109 = max(s.thickness, 0.0f);\n    bool _8114 = _8109 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _8114)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _8109);\n    }\n    bool _8139 = _843_fa_tr_a.w > 1.5f;\n    bool _8145;\n    if (_8139)\n    {\n        _8145 = _843_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _8145 = _8139;\n    }\n    bool _8152;\n    if (!_8145)\n    {\n        _8152 = _843_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _8152 = _8145;\n    }\n    if (_8152)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _8167 = float4(fa_world_pos, 1.0f);\n    float _8172 = dot(_843_fa_ct_vpw, _8167);\n    float2 uv0 = 0.5f.xx;\n    if (_8172 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _8190 = float2(dot(_843_fa_ct_vpx, _8167), dot(_843_fa_ct_vpy, _8167)) / _8172.xx;\n        float _8198;\n        if (_843_fa_ct_a.y > 0.5f)\n        {\n            _8198 = (_8190.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8198 = 0.5f - (_8190.y * 0.5f);\n        }\n        uv0 = float2((_8190.x * 0.5f) + 0.5f, _8198);\n    }\n    if (_843_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _8219 = fa_xm_size(param_2);\n        float2 _8227 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _8219);\n        if (fa_screen_tex.Load(int3(int2(_8227), 0)).w > 0.5f)\n        {\n            int _8247 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8270 = abs(dx) > _8247;\n                    bool _8278;\n                    if (!_8270)\n                    {\n                        _8278 = abs(dy) > _8247;\n                    }\n                    else\n                    {\n                        _8278 = _8270;\n                    }\n                    if (_8278)\n                    {\n                        continue;\n                    }\n                    float4 _8299 = fa_screen_tex.Load(int3(int2(clamp(_8227 + float2(float(dx), float(dy)), 0.0f.xx, _8219 - 1.0f.xx)), 0));\n                    if (_8299.w > 0.5f)\n                    {\n                        acc += _8299.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _8103 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_8114)\n    {\n        float4 _8347 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _8109), 1.0f);\n        float _8352 = dot(_843_fa_ct_vpw, _8347);\n        uv = 0.5f.xx;\n        if (_8352 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _8369 = float2(dot(_843_fa_ct_vpx, _8347), dot(_843_fa_ct_vpy, _8347)) / _8352.xx;\n            float _8377;\n            if (_843_fa_ct_a.y > 0.5f)\n            {\n                _8377 = (_8369.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _8377 = 0.5f - (_8369.y * 0.5f);\n            }\n            uv = float2((_8369.x * 0.5f) + 0.5f, _8377);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_843_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2542_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2542_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4814 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4817;\n            if (_4814 == 0)\n            {\n                _4817 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4825;\n                if (_4814 == 1)\n                {\n                    _4825 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4833;\n                    if (_4814 == 2)\n                    {\n                        _4833 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4841;\n                        if (_4814 == 3)\n                        {\n                            _4841 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4851 = (_4814 == 4).xxx;\n                            _4841 = float3(_4851.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4851.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4851.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4833 = _4841;\n                    }\n                    _4825 = _4833;\n                }\n                _4817 = _4825;\n            }\n            paint = lerp(_4817, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4873 = int(_2542_fa_shadow_cfg.x + 0.5f);\n    float _4883 = dot(world - _2542_fa_shadow_eye.xyz, _2542_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4886 = _4873 > 0;\n    bool _4895;\n    if (_4886)\n    {\n        int param = _4873 - 1;\n        _4895 = _4883 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4895 = _4886;\n    }\n    if (_4895)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4899 = _4873 > 1;\n        bool _4906;\n        if (_4899)\n        {\n            _4906 = _4883 > _2542_fa_shadow_split.x;\n        }\n        else\n        {\n            _4906 = _4899;\n        }\n        if (_4906)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4910 = _4873 > 2;\n        bool _4917;\n        if (_4910)\n        {\n            _4917 = _4883 > _2542_fa_shadow_split.y;\n        }\n        else\n        {\n            _4917 = _4910;\n        }\n        if (_4917)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4921 = _4873 > 3;\n        bool _4928;\n        if (_4921)\n        {\n            _4928 = _4883 > _2542_fa_shadow_split.z;\n        }\n        else\n        {\n            _4928 = _4921;\n        }\n        if (_4928)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _9705 = int2(frag) & int2(3, 3);\n    int _9708 = _9705.x;\n    int _9711 = _9705.y;\n    int _9712 = _9711 & 1;\n    int _9725 = _9711 >> 1;\n    return (float((4 * ((2 * ((_9708 & 1) ^ _9712)) + _9712)) + ((2 * ((_9708 >> 1) ^ _9725)) + _9725)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _9748 = _843_fa_retro.z > 0.5f;\n    if (_9748)\n    {\n        float3 param = c;\n        float3 _9753 = fa_linear_to_srgb(param);\n        c = _9753;\n    }\n    float _9758 = exp2(_843_fa_retro.x) - 1.0f;\n    float _9763;\n    if (_843_fa_retro.y > 0.5f)\n    {\n        float _9773;\n        if (gl_FragCoord.x >= _843_fa_stereo_px.x)\n        {\n            _9773 = _843_fa_stereo_px.x;\n        }\n        else\n        {\n            _9773 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_9773, 0.0f);\n        _9763 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9763 = 0.5f;\n    }\n    c = floor((c * _9758) + _9763.xxx) / _9758.xxx;\n    if (_9748)\n    {\n        float3 param_2 = c;\n        float3 _9803 = fa_srgb_to_linear(param_2);\n        c = _9803;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _12512 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _12512 = -_12512;\n    }\n    float2 param = fa_uv;\n    float2 _11618 = fa_retro_uv(param);\n    float4 _12515 = fa_vertex_color;\n    bool _11626 = fa_vertex_color.w < (-0.5f);\n    if (_11626)\n    {\n        _12515 = 1.0f.xxxx;\n    }\n    bool _11634 = _843_fa_stereo_px.x > 0.0f;\n    bool _11642;\n    if (_11634)\n    {\n        _11642 = gl_FragCoord.x >= _843_fa_stereo_px.x;\n    }\n    else\n    {\n        _11642 = _11634;\n    }\n    float4 _11643;\n    if (_11642)\n    {\n        _11643 = _843_fa_camera_pos_r;\n    }\n    else\n    {\n        _11643 = _843_fa_camera_pos;\n    }\n    float3 _11655 = normalize(_11643.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _12525 = { fa_world_pos, _12512, fa_world_tangent, _11618, _12515, _11655, gl_FrontFacing };\n    SurfaceInput param_2 = _12525;\n    Surface _11663 = fa_standard_surface(param_2);\n    float3 _12543 = _11663.albedo;\n    float _12544 = _11663.alpha;\n    float3 _12545 = _11663.normal;\n    float _12546 = _11663.metallic;\n    float _12547 = _11663.roughness;\n    float _12548 = _11663.occlusion;\n    float3 _12549 = _11663.emission;\n    float _12550 = _11663.clearcoat;\n    float _12551 = _11663.clearcoat_roughness;\n    float3 _12552 = _11663.sheen_color;\n    float _12553 = _11663.sheen_roughness;\n    float _12554 = _11663.anisotropy;\n    float _12555 = _11663.anisotropy_rotation;\n    float _12556 = _11663.specular;\n    float _12557 = _11663.ior;\n    float3 _12558 = _11663.specular_color;\n    float _12559 = _11663.transmission;\n    float _12560 = _11663.thickness;\n    float3 _12561 = _11663.attenuation_color;\n    float _12562 = _11663.attenuation_distance;\n    float _12563 = _11663.hair;\n    float _12564 = _11663.hair_shift;\n    float _12565 = _11663.hair_secondary_shift;\n    float3 _12566 = _11663.hair_secondary_color;\n    float _12567 = _11663.hair_wrap;\n    float2 _12568 = _11663.hair_flow;\n    SurfaceInput _12533 = { fa_world_pos, _12512, fa_world_tangent, _11618, _12515, _11655, gl_FrontFacing };\n    SurfaceInput param_3 = _12533;\n    Surface param_4 = _11663;\n    surface(param_3, param_4);\n    _12543 = param_4.albedo;\n    _12544 = param_4.alpha;\n    _12545 = param_4.normal;\n    _12546 = param_4.metallic;\n    _12547 = param_4.roughness;\n    _12548 = param_4.occlusion;\n    _12549 = param_4.emission;\n    _12550 = param_4.clearcoat;\n    _12551 = param_4.clearcoat_roughness;\n    _12552 = param_4.sheen_color;\n    _12553 = param_4.sheen_roughness;\n    _12554 = param_4.anisotropy;\n    _12555 = param_4.anisotropy_rotation;\n    _12556 = param_4.specular;\n    _12557 = param_4.ior;\n    _12558 = param_4.specular_color;\n    _12559 = param_4.transmission;\n    _12560 = param_4.thickness;\n    _12561 = param_4.attenuation_color;\n    _12562 = param_4.attenuation_distance;\n    _12563 = param_4.hair;\n    _12564 = param_4.hair_shift;\n    _12565 = param_4.hair_secondary_shift;\n    _12566 = param_4.hair_secondary_color;\n    _12567 = param_4.hair_wrap;\n    _12568 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _12512;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _12543 = param_7;\n    _12545 = param_8;\n    if (_843_fa_emissive.w < 0.5f)\n    {\n        Surface _12674 = { _12543, _12544, _12545, _12546, _12547, _12548, _12549, _12550, _12551, _12552, _12553, _12554, _12555, _12556, _12557, _12558, _12559, _12560, _12561, _12562, _12563, _12564, _12565, _12566, _12567, _12568 };\n        Surface param_9 = _12674;\n        float3 param_10 = _12512;\n        fa_apply_weather(param_9, param_10);\n        _12543 = param_9.albedo;\n        _12544 = param_9.alpha;\n        _12545 = param_9.normal;\n        _12546 = param_9.metallic;\n        _12547 = param_9.roughness;\n        _12548 = param_9.occlusion;\n        _12549 = param_9.emission;\n        _12550 = param_9.clearcoat;\n        _12551 = param_9.clearcoat_roughness;\n        _12552 = param_9.sheen_color;\n        _12553 = param_9.sheen_roughness;\n        _12554 = param_9.anisotropy;\n        _12555 = param_9.anisotropy_rotation;\n        _12556 = param_9.specular;\n        _12557 = param_9.ior;\n        _12558 = param_9.specular_color;\n        _12559 = param_9.transmission;\n        _12560 = param_9.thickness;\n        _12561 = param_9.attenuation_color;\n        _12562 = param_9.attenuation_distance;\n        _12563 = param_9.hair;\n        _12564 = param_9.hair_shift;\n        _12565 = param_9.hair_secondary_shift;\n        _12566 = param_9.hair_secondary_color;\n        _12567 = param_9.hair_wrap;\n        _12568 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_11626)\n    {\n        float3 _11707;\n        if (_843_fa_retro.z > 0.5f)\n        {\n            float3 param_11 = fa_vertex_color.xyz;\n            float3 _11713 = fa_srgb_to_linear(param_11);\n            _11707 = _11713;\n        }\n        else\n        {\n            _11707 = fa_vertex_color.xyz;\n        }\n        result = _11707;\n    }\n    else\n    {\n        if (_843_fa_emissive.w > 0.5f)\n        {\n            result = _12543;\n        }\n        else\n        {\n            float3 _11733 = normalize(_12545);\n            float _11740 = clamp(_12546, 0.0f, 1.0f);\n            float _11744 = clamp(_12547, 0.0500000007450580596923828125f, 1.0f);\n            float _11748 = _11744 * _11744;\n            float _11752 = _11748 * _11748;\n            float _11757 = max(dot(_11733, _11655), 9.9999997473787516355514526367188e-05f);\n            float _11763 = 1.0f - _11740;\n            float _11764 = clamp(_12559, 0.0f, 1.0f) * _11763;\n            float3 _11773 = (_12543 * _11763) * (1.0f - _11764);\n            float3 _11780 = lerp(0.039999999105930328369140625f.xxx, _12543, _11740.xxx);\n            float3 f0 = _11780;\n            SurfaceInput _12541 = { fa_world_pos, _12512, fa_world_tangent, _11618, _12515, _11655, gl_FrontFacing };\n            SurfaceInput param_12 = _12541;\n            Surface _12727 = { _12543, _12544, _12545, _12546, _12547, _12548, _12549, _12550, _12551, _12552, _12553, _12554, _12555, _12556, _12557, _12558, _12559, _12560, _12561, _12562, _12563, _12564, _12565, _12566, _12567, _12568 };\n            Surface param_13 = _12727;\n            float3 param_14 = _11733;\n            float3 param_15 = _11655;\n            float param_16 = _11740;\n            float param_17 = _11744;\n            float3 param_18 = _11780;\n            FaLayers _11796 = fa_layers_setup(param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n            f0 = param_18;\n            float3 param_19 = _11733;\n            float3 lit = (fa_indirect_diffuse(param_19) * _11773) * _12548;\n            if (_11796.on)\n            {\n                lit *= _11796.base_scale;\n            }\n            int _11818 = fa_cl_ndir + fa_cl_local;\n            float _11906;\n            for (int ln = 0; ln < _11818; ln++)\n            {\n                int param_20 = ln;\n                int _11831 = fa_cl_light(param_20);\n                int param_21 = _11831;\n                if (fa_baked_keep(param_21) <= 0.0f)\n                {\n                    continue;\n                }\n                float3 sgn = _12512;\n                bool _11844 = _843_fa_leaf_a.x > 0.0f;\n                bool _11851;\n                if (_11844)\n                {\n                    int param_22 = _11831;\n                    _11851 = fa_light_type(param_22) < 2.5f;\n                }\n                else\n                {\n                    _11851 = _11844;\n                }\n                if (_11851)\n                {\n                    int param_23 = _11831;\n                    float3 param_24 = fa_world_pos;\n                    float3 param_25 = _12512;\n                    sgn = fa_leaf_shadow_normal(param_23, param_24, param_25);\n                }\n                int param_26 = _11831;\n                float3 param_27 = fa_world_pos;\n                float3 param_28 = sgn;\n                LightSample _11870 = fa_light_shadowed(param_26, param_27, param_28);\n                float _11877 = dot(_11733, _11870.direction);\n                float _11878 = max(_11877, 0.0f);\n                float _11884 = _11870.attenuation * _11870.shadow;\n                float3 _11889 = normalize(_11870.direction + _11655);\n                float _11894 = max(dot(_11733, _11889), 0.0f);\n                float _11899 = max(dot(_11655, _11889), 0.0f);\n                if (fa_light_is_area)\n                {\n                    if (_11796.on)\n                    {\n                        _11906 = _11796.f90;\n                    }\n                    else\n                    {\n                        _11906 = 1.0f;\n                    }\n                    int param_29 = _11831;\n                    float3 param_30 = fa_world_pos;\n                    float3 param_31 = _11733;\n                    float3 param_32 = _11655;\n                    float3 param_33 = _11773;\n                    float3 param_34 = f0;\n                    float param_35 = _11906;\n                    float param_36 = _11744;\n                    float param_37 = _11757;\n                    float param_38 = _11884;\n                    float3 area = fa_area_shade(param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n                    if (_11796.on)\n                    {\n                        FaLayers param_39 = _11796;\n                        float3 param_40 = area;\n                        int param_41 = _11831;\n                        float3 param_42 = _11733;\n                        float3 param_43 = _11655;\n                        float3 param_44 = _11870.direction;\n                        float param_45 = _11757;\n                        float param_46 = _11884;\n                        area = fa_area_layers(param_39, param_40, param_41, param_42, param_43, param_44, param_45, param_46);\n                    }\n                    lit += area;\n                }\n                else\n                {\n                    if (_11796.on)\n                    {\n                        FaLayers param_47 = _11796;\n                        float3 param_48 = _11773;\n                        float3 param_49 = f0;\n                        float3 param_50 = _11733;\n                        float3 param_51 = _11655;\n                        float3 param_52 = _11870.direction;\n                        float3 param_53 = _11889;\n                        float param_54 = _11878;\n                        float param_55 = _11757;\n                        float param_56 = _11894;\n                        float param_57 = _11899;\n                        float param_58 = _11748;\n                        float param_59 = _11752;\n                        int param_60 = _11831;\n                        lit += (fa_layers_light(param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59) * ((fa_light_rgb(param_60) * fa_light_tint) * _11884));\n                    }\n                    else\n                    {\n                        float _12008 = ((_11894 * _11894) * (_11752 - 1.0f)) + 1.0f;\n                        int param_61 = _11831;\n                        lit += (((_11773 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _11899, 5.0f))) * (((_11752 / ((3.1415927410125732421875f * _12008) * _12008)) * (0.5f / max(lerp((2.0f * _11878) * _11757, _11878 + _11757, _11748), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _11878))) * (fa_light_rgb(param_61) * fa_light_tint)) * (_11878 * _11884));\n                    }\n                }\n                if (_11844 && (!fa_light_is_area))\n                {\n                    float _12076 = clamp(-_11877, 0.0f, 1.0f);\n                    if (_12076 > 0.0f)\n                    {\n                        int param_62 = _11831;\n                        lit += (((_11773 * _843_fa_leaf_b.xyz) * (fa_light_rgb(param_62) * fa_light_tint)) * (((_11884 * _12076) * pow(clamp(dot(_11655, -_11870.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _843_fa_leaf_a.y)) * _843_fa_leaf_a.x));\n                    }\n                }\n            }\n            FaLayers param_63 = _11796;\n            float3 param_64 = _11733;\n            float3 param_65 = _11655;\n            float3 param_66 = f0;\n            float param_67 = _11744;\n            float param_68 = _12548;\n            lit += fa_layers_ibl(param_63, param_64, param_65, param_66, param_67, param_68);\n            if (_11764 > 0.0f)\n            {\n                float _12137;\n                if (_11796.on)\n                {\n                    _12137 = _11796.f90;\n                }\n                else\n                {\n                    _12137 = 1.0f;\n                }\n                float _12145;\n                if (_11796.on)\n                {\n                    _12145 = _11796.base_scale;\n                }\n                else\n                {\n                    _12145 = 1.0f;\n                }\n                Surface _12754 = { _12543, _12544, _12545, _12546, _12547, _12548, _12549, _12550, _12551, _12552, _12553, _12554, _12555, _12556, _12557, _12558, _12559, _12560, _12561, _12562, _12563, _12564, _12565, _12566, _12567, _12568 };\n                Surface param_69 = _12754;\n                float3 param_70 = _11733;\n                float3 param_71 = _11655;\n                float param_72 = _11744;\n                float3 param_73 = f0;\n                float param_74 = _12137;\n                float param_75 = _12145;\n                float param_76 = _11764;\n                float param_77 = fa_tr_blend;\n                float3 _12169 = fa_transmitted(param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76, param_77);\n                fa_tr_blend = param_77;\n                lit += _12169;\n            }\n            result = lit;\n        }\n    }\n    if (!_11626)\n    {\n        result += _12549;\n    }\n    float3 param_78 = result;\n    float3 param_79 = fa_world_pos;\n    result = fa_shadow_debug(param_78, param_79);\n    bool _12190 = _843_fa_fog.w > 0.0f;\n    bool _12197;\n    if (!_12190)\n    {\n        _12197 = _843_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _12197 = _12190;\n    }\n    if (_12197)\n    {\n        bool _12213;\n        if (_11634)\n        {\n            _12213 = gl_FragCoord.x >= _843_fa_stereo_px.x;\n        }\n        else\n        {\n            _12213 = _11634;\n        }\n        float4 _12214;\n        if (_12213)\n        {\n            _12214 = _843_fa_camera_pos_r;\n        }\n        else\n        {\n            _12214 = _843_fa_camera_pos;\n        }\n        float3 _12224 = fa_world_pos - _12214.xyz;\n        float _12230 = dot(_12224, _843_fa_fog_c.xyz);\n        bool _12234 = _843_fa_fog_c.w > 0.5f;\n        float _12235;\n        if (_12234)\n        {\n            _12235 = _12230;\n        }\n        else\n        {\n            _12235 = length(_12224);\n        }\n        float _12247 = _12235 - _843_fa_fog_b.x;\n        if (_12247 > 0.0f)\n        {\n            float _12256 = _843_fa_fog.w * _12247;\n            float tau = _12256 * _12256;\n            if (_843_fa_fog_b.y > 0.0f)\n            {\n                float _12272;\n                if (_12234)\n                {\n                    _12272 = fa_world_pos.y - (_843_fa_fog_c.y * _12230);\n                }\n                else\n                {\n                    bool _12292;\n                    if (_11634)\n                    {\n                        _12292 = gl_FragCoord.x >= _843_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _12292 = _11634;\n                    }\n                    float4 _12293;\n                    if (_12292)\n                    {\n                        _12293 = _843_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _12293 = _843_fa_camera_pos;\n                    }\n                    _12272 = _12293.y;\n                }\n                float _12312 = lerp(_12272, fa_world_pos.y, clamp(_843_fa_fog_b.x / _12235, 0.0f, 1.0f));\n                float _12316 = fa_world_pos.y - _12312;\n                float _12321 = _12312 - _843_fa_fog_b.z;\n                float _12326 = fa_world_pos.y - _843_fa_fog_b.z;\n                bool _12329 = _12321 <= 0.0f;\n                bool _12330 = !_12329;\n                bool _12336;\n                if (_12330)\n                {\n                    _12336 = _843_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12336 = _12329;\n                }\n                float _12337;\n                if (_12336)\n                {\n                    _12337 = _843_fa_fog_b.y;\n                }\n                else\n                {\n                    _12337 = _843_fa_fog_b.y * exp(-min(_843_fa_fog_b.w * _12321, 80.0f));\n                }\n                bool _12364;\n                if (_12330)\n                {\n                    _12364 = _843_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12364 = _12329;\n                }\n                float _12365;\n                if (_12364)\n                {\n                    _12365 = _843_fa_fog_b.y * _12321;\n                }\n                else\n                {\n                    _12365 = (_843_fa_fog_b.y * (1.0f - exp(-min(_843_fa_fog_b.w * _12321, 80.0f)))) / _843_fa_fog_b.w;\n                }\n                bool _12390 = _12326 <= 0.0f;\n                bool _12397;\n                if (!_12390)\n                {\n                    _12397 = _843_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12397 = _12390;\n                }\n                float _12398;\n                if (_12397)\n                {\n                    _12398 = _843_fa_fog_b.y * _12326;\n                }\n                else\n                {\n                    _12398 = (_843_fa_fog_b.y * (1.0f - exp(-min(_843_fa_fog_b.w * _12326, 80.0f)))) / _843_fa_fog_b.w;\n                }\n                float _12425;\n                if (abs(_12316) < 0.001000000047497451305389404296875f)\n                {\n                    _12425 = _12337;\n                }\n                else\n                {\n                    _12425 = (_12398 - _12365) / _12316;\n                }\n                tau += (_12247 * max(_12425, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_843_fa_retro.w > 0.5f)\n            {\n                f = clamp((_12235 - _843_fa_retro_b.x) / max(_843_fa_retro_b.y - _843_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _843_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _12478 = 1.0f - fa_tr_blend;\n        result /= _12478.xxx;\n        _12544 *= _12478;\n    }\n    if (_843_fa_retro.x > 0.0f)\n    {\n        float3 param_80 = result;\n        float3 _12495 = fa_retro_depth(param_80);\n        result = _12495;\n    }\n    fa_frag_color = float4(result, _12544);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_64",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_274",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_843",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2542",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 0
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
      }
    },
    "mesh_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _100_fa_view_proj : packoffset(c0);\n    row_major float4x4 _100_fa_light_vp : packoffset(c4);\n    float4 _100_fa_uv_scale : packoffset(c8);\n    float4 _100_fa_time : packoffset(c9);\n    float4 _100_fa_lm_so : packoffset(c10);\n    float4 _100_fa_retro : packoffset(c11);\n    float4 _100_fa_weather : packoffset(c12);\n    float4 _100_fa_weather2 : packoffset(c13);\n    float4 _100_fa_wind_a : packoffset(c14);\n    float4 _100_fa_wind_b : packoffset(c15);\n    row_major float4x4 _100_fa_view_proj_r : packoffset(c16);\n    float4 _100_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float4 _334_outlineColor : packoffset(c0);\n    float _334_outlineWidth : packoffset(c1);\n    float _334_fa_pad0 : packoffset(c1.y);\n    float _334_fa_pad1 : packoffset(c1.z);\n    float _334_fa_pad2 : packoffset(c1.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _474_fa_skin_info : packoffset(c0);\n    float4 _474_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_vs_outlineMask : register(t0);\nSamplerState fa_vs_outlineMask_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _207 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_207 >> 16) & 255), float((_207 >> 8) & 255), float(_207 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _477 = int(_474_fa_skin_info.y);\n    return (_477 == (-2)) ? fa_anim_header : _477;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _487 = fa_morph_header();\n    if (_487 < 0)\n    {\n        return;\n    }\n    int param = _487;\n    float4 _496 = fa_pal_texel(param);\n    int _502 = min(int(_496.x), 64);\n    int _506 = int(_496.y);\n    int _511 = max(int(_496.z), 1);\n    int _515 = int(_496.w);\n    int _518 = _515 & 1;\n    int _519 = 1 + _518;\n    int _523 = _519 + ((_515 >> 1) & 1);\n    if (gl_VertexIndex >= _506)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _562;\n    for (int i = 0; i < _502; i++)\n    {\n        int param_1 = (_487 + 1) + (i >> 1);\n        float4 _557 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _562 = _557.xy;\n        }\n        else\n        {\n            _562 = _557.zw;\n        }\n        int _580 = ((int(_562.x) * _506) + gl_VertexIndex) * _523;\n        int param_2 = _580;\n        int param_3 = _511;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _562.y);\n        if (shading)\n        {\n            if (_518 != 0)\n            {\n                int param_4 = _580 + 1;\n                int param_5 = _511;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _562.y);\n            }\n            if ((_515 & 2) != 0)\n            {\n                int param_6 = _580 + _519;\n                int param_7 = _511;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _562.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _639 = tangent;\n    float3 _641 = _639.xyz + dt;\n    tangent.x = _641.x;\n    tangent.y = _641.y;\n    tangent.z = _641.z;\n    bool _655;\n    if (shading)\n    {\n        _655 = int(_474_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _655 = shading;\n    }\n    if (_655)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_515 & 2) != 0)\n        {\n            float4 _671 = tangent;\n            float4 _673 = tangent;\n            float4 _678 = tangent;\n            float3 _680 = _678.xyz * rsqrt(max(dot(_671.xyz, _673.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _680.x;\n            tangent.y = _680.y;\n            tangent.z = _680.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _255 = cross(model[1].xyz, model[2].xyz);\n    float _259 = (dot(model[0].xyz, _255) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _917 = { mul(float4(position, 1.0f), model).xyz, (((_255 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _259, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _259), texcoord0 * _100_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _917;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _108 = _100_fa_stereo.x > 0.5f;\n    bool _118;\n    if (_108)\n    {\n        _118 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _118 = _108;\n    }\n    float4x4 _120;\n    if (_118)\n    {\n        _120 = _100_fa_view_proj_r;\n    }\n    else\n    {\n        _120 = _100_fa_view_proj;\n    }\n    return _120;\n}\n\nfloat4 fa_outline_hull(VertexData v, inout float4 clip, float3 world)\n{\n    float _353 = max(_334_outlineWidth, 0.0f) * fa_vs_outlineMask.SampleLevel(fa_vs_outlineMask_smp, v.uv, 0.0f).y;\n    float _357 = length(v.world_normal);\n    if ((_353 <= 0.0f) || (_357 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    float4 _381 = mul(float4(v.world_normal / _357.xxx, 0.0f), fa_view_proj_eye());\n    float2 _393 = (_381.xy * clip.w) - (clip.xy * _381.w);\n    float _398 = max(_100_fa_retro.y, 0.001000000047497451305389404296875f);\n    _393.x = _393.x * _398;\n    float _406 = length(_393);\n    if (_406 > 9.9999999392252902907785028219223e-09f)\n    {\n        float2 _420 = ((_393 / _406.xx) * _353) * 2.0f;\n        _420.x = _420.x / _398;\n        float _428 = clip.w;\n        float4 _430 = clip;\n        float2 _432 = _430.xy + (_420 * _428);\n        clip.x = _432.x;\n        clip.y = _432.y;\n    }\n    return clip;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _137 = _100_fa_retro.x > 0.0f;\n    bool _144;\n    if (_137)\n    {\n        _144 = p.w > 0.0f;\n    }\n    else\n    {\n        _144 = _137;\n    }\n    if (_144)\n    {\n        float2 _157 = float2(_100_fa_retro.x * _100_fa_retro.y, _100_fa_retro.x) * 0.5f;\n        float4 _158 = p;\n        float _161 = p.w;\n        float _172 = p.w;\n        float2 _173 = (floor(((_158.xy / _161.xx) * _157) + 0.5f.xx) / _157) * _172;\n        p.x = _173.x;\n        p.y = _173.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _185;\n    if (_100_fa_retro.z > 0.5f)\n    {\n        _185 = uv * p.w;\n    }\n    else\n    {\n        _185 = uv;\n    }\n    return _185;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _712 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _924 = _712.world_pos;\n    fa_world_pos = _924;\n    fa_world_normal = _712.world_normal;\n    fa_world_tangent = _712.world_tangent;\n    fa_vertex_color = _712.color;\n    float4 clip = mul(float4(_924, 1.0f), fa_view_proj_eye());\n    if (_100_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _712;\n        float4 param_7 = clip;\n        float3 param_8 = _924;\n        float4 _753 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _753;\n        fa_vertex_color = float4(_334_outlineColor.xyz, -1.0f);\n    }\n    float4 param_9 = clip;\n    float4 _764 = fa_retro_snap(param_9);\n    clip = _764;\n    float2 param_10 = _712.uv;\n    float4 param_11 = _764;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    float inside = 1.0f;\n    if (_100_fa_stereo.x > 0.5f)\n    {\n        float _783 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _952 = clip;\n        inside = _952.w + (_783 * _952.x);\n        _952.x = (0.5f * _952.x) + ((0.5f * _783) * _952.w);\n        clip = _952;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_96",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_304",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_447",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_843",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2542",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 0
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
          },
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
            "stage": "vertex",
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 14,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _91_fa_view_proj : packoffset(c0);\n    row_major float4x4 _91_fa_light_vp : packoffset(c4);\n    float4 _91_fa_uv_scale : packoffset(c8);\n    float4 _91_fa_time : packoffset(c9);\n    float4 _91_fa_lm_so : packoffset(c10);\n    float4 _91_fa_retro : packoffset(c11);\n    float4 _91_fa_weather : packoffset(c12);\n    float4 _91_fa_weather2 : packoffset(c13);\n    float4 _91_fa_wind_a : packoffset(c14);\n    float4 _91_fa_wind_b : packoffset(c15);\n    row_major float4x4 _91_fa_view_proj_r : packoffset(c16);\n    float4 _91_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float4 _324_outlineColor : packoffset(c0);\n    float _324_outlineWidth : packoffset(c1);\n    float _324_fa_pad0 : packoffset(c1.y);\n    float _324_fa_pad1 : packoffset(c1.z);\n    float _324_fa_pad2 : packoffset(c1.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _486_fa_skin_info : packoffset(c0);\n    float4 _486_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_vs_outlineMask : register(t0);\nSamplerState fa_vs_outlineMask_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _197 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_197 >> 16) & 255), float((_197 >> 8) & 255), float(_197 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _452 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _452) & 65535u);\n    return float((weights[i >> 1] >> _452) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_486_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _499 = int(_486_fa_skin_layout.x);\n    if (_499 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _516 = asfloat(weights[i]);\n            int _529 = base + ((int(joints[i]) + ((_516 < 0.0f) ? 256 : 0)) * 3);\n            float _532 = abs(_516);\n            int param = _529;\n            r0 += (fa_pal_texel(param) * _532);\n            int param_1 = _529 + 1;\n            r1 += (fa_pal_texel(param_1) * _532);\n            int param_2 = _529 + 2;\n            r2 += (fa_pal_texel(param_2) * _532);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _499)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _583 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_583 == 0.0f)\n            {\n                break;\n            }\n            int _594 = base + (param_6 * 3);\n            total += _583;\n            int param_7 = _594;\n            r0 += (fa_pal_texel(param_7) * _583);\n            int param_8 = _594 + 1;\n            r1 += (fa_pal_texel(param_8) * _583);\n            int param_9 = _594 + 2;\n            r2 += (fa_pal_texel(param_9) * _583);\n        }\n        if ((_499 < 8) && (total > 0.0f))\n        {\n            float4 _632 = total.xxxx;\n            r0 /= _632;\n            r1 /= _632;\n            r2 /= _632;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _245 = cross(model[1].xyz, model[2].xyz);\n    float _249 = (dot(model[0].xyz, _245) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _906 = { mul(float4(position, 1.0f), model).xyz, (((_245 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _249, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _249), texcoord0 * _91_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _906;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _98 = _91_fa_stereo.x > 0.5f;\n    bool _108;\n    if (_98)\n    {\n        _108 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _108 = _98;\n    }\n    float4x4 _110;\n    if (_108)\n    {\n        _110 = _91_fa_view_proj_r;\n    }\n    else\n    {\n        _110 = _91_fa_view_proj;\n    }\n    return _110;\n}\n\nfloat4 fa_outline_hull(VertexData v, inout float4 clip, float3 world)\n{\n    float _343 = max(_324_outlineWidth, 0.0f) * fa_vs_outlineMask.SampleLevel(fa_vs_outlineMask_smp, v.uv, 0.0f).y;\n    float _347 = length(v.world_normal);\n    if ((_343 <= 0.0f) || (_347 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    float4 _371 = mul(float4(v.world_normal / _347.xxx, 0.0f), fa_view_proj_eye());\n    float2 _383 = (_371.xy * clip.w) - (clip.xy * _371.w);\n    float _388 = max(_91_fa_retro.y, 0.001000000047497451305389404296875f);\n    _383.x = _383.x * _388;\n    float _396 = length(_383);\n    if (_396 > 9.9999999392252902907785028219223e-09f)\n    {\n        float2 _410 = ((_383 / _396.xx) * _343) * 2.0f;\n        _410.x = _410.x / _388;\n        float _418 = clip.w;\n        float4 _420 = clip;\n        float2 _422 = _420.xy + (_410 * _418);\n        clip.x = _422.x;\n        clip.y = _422.y;\n    }\n    return clip;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _127 = _91_fa_retro.x > 0.0f;\n    bool _134;\n    if (_127)\n    {\n        _134 = p.w > 0.0f;\n    }\n    else\n    {\n        _134 = _127;\n    }\n    if (_134)\n    {\n        float2 _147 = float2(_91_fa_retro.x * _91_fa_retro.y, _91_fa_retro.x) * 0.5f;\n        float4 _148 = p;\n        float _151 = p.w;\n        float _162 = p.w;\n        float2 _163 = (floor(((_148.xy / _151.xx) * _147) + 0.5f.xx) / _147) * _162;\n        p.x = _163.x;\n        p.y = _163.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _175;\n    if (_91_fa_retro.z > 0.5f)\n    {\n        _175 = uv * p.w;\n    }\n    else\n    {\n        _175 = uv;\n    }\n    return _175;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _706 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _913 = _706.world_pos;\n    fa_world_pos = _913;\n    fa_world_normal = _706.world_normal;\n    fa_world_tangent = _706.world_tangent;\n    fa_vertex_color = _706.color;\n    float4 clip = mul(float4(_913, 1.0f), fa_view_proj_eye());\n    if (_91_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _706;\n        float4 param_7 = clip;\n        float3 param_8 = _913;\n        float4 _747 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _747;\n        fa_vertex_color = float4(_324_outlineColor.xyz, -1.0f);\n    }\n    float4 param_9 = clip;\n    float4 _758 = fa_retro_snap(param_9);\n    clip = _758;\n    float2 param_10 = _706.uv;\n    float4 param_11 = _758;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    float inside = 1.0f;\n    if (_91_fa_stereo.x > 0.5f)\n    {\n        float _777 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _945 = clip;\n        inside = _945.w + (_777 * _945.x);\n        _945.x = (0.5f * _945.x) + ((0.5f * _777) * _945.w);\n        clip = _945;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _871 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_871, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_86",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_293",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_458",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_843",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2542",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 0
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
              "hlsl_register_t_n": 1
            }
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
          },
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
    "mesh_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _116_fa_view_proj : packoffset(c0);\n    row_major float4x4 _116_fa_light_vp : packoffset(c4);\n    float4 _116_fa_uv_scale : packoffset(c8);\n    float4 _116_fa_time : packoffset(c9);\n    float4 _116_fa_lm_so : packoffset(c10);\n    float4 _116_fa_retro : packoffset(c11);\n    float4 _116_fa_weather : packoffset(c12);\n    float4 _116_fa_weather2 : packoffset(c13);\n    float4 _116_fa_wind_a : packoffset(c14);\n    float4 _116_fa_wind_b : packoffset(c15);\n    row_major float4x4 _116_fa_view_proj_r : packoffset(c16);\n    float4 _116_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float4 _349_outlineColor : packoffset(c0);\n    float _349_outlineWidth : packoffset(c1);\n    float _349_fa_pad0 : packoffset(c1.y);\n    float _349_fa_pad1 : packoffset(c1.z);\n    float _349_fa_pad2 : packoffset(c1.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _511_fa_skin_info : packoffset(c0);\n    float4 _511_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_vs_outlineMask : register(t0);\nSamplerState fa_vs_outlineMask_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _222 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_222 >> 16) & 255), float((_222 >> 8) & 255), float(_222 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _736 = int(_511_fa_skin_info.y);\n    return (_736 == (-2)) ? fa_anim_header : _736;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _746 = fa_morph_header();\n    if (_746 < 0)\n    {\n        return;\n    }\n    int param = _746;\n    float4 _755 = fa_pal_texel(param);\n    int _761 = min(int(_755.x), 64);\n    int _765 = int(_755.y);\n    int _770 = max(int(_755.z), 1);\n    int _774 = int(_755.w);\n    int _777 = _774 & 1;\n    int _778 = 1 + _777;\n    int _782 = _778 + ((_774 >> 1) & 1);\n    if (gl_VertexIndex >= _765)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _821;\n    for (int i = 0; i < _761; i++)\n    {\n        int param_1 = (_746 + 1) + (i >> 1);\n        float4 _816 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _821 = _816.xy;\n        }\n        else\n        {\n            _821 = _816.zw;\n        }\n        int _839 = ((int(_821.x) * _765) + gl_VertexIndex) * _782;\n        int param_2 = _839;\n        int param_3 = _770;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _821.y);\n        if (shading)\n        {\n            if (_777 != 0)\n            {\n                int param_4 = _839 + 1;\n                int param_5 = _770;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _821.y);\n            }\n            if ((_774 & 2) != 0)\n            {\n                int param_6 = _839 + _778;\n                int param_7 = _770;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _821.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _898 = tangent;\n    float3 _900 = _898.xyz + dt;\n    tangent.x = _900.x;\n    tangent.y = _900.y;\n    tangent.z = _900.z;\n    bool _914;\n    if (shading)\n    {\n        _914 = int(_511_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _914 = shading;\n    }\n    if (_914)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_774 & 2) != 0)\n        {\n            float4 _930 = tangent;\n            float4 _932 = tangent;\n            float4 _937 = tangent;\n            float3 _939 = _937.xyz * rsqrt(max(dot(_930.xyz, _932.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _939.x;\n            tangent.y = _939.y;\n            tangent.z = _939.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _477 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _477) & 65535u);\n    return float((weights[i >> 1] >> _477) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_511_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _524 = int(_511_fa_skin_layout.x);\n    if (_524 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _541 = asfloat(weights[i]);\n            int _554 = base + ((int(joints[i]) + ((_541 < 0.0f) ? 256 : 0)) * 3);\n            float _557 = abs(_541);\n            int param = _554;\n            r0 += (fa_pal_texel(param) * _557);\n            int param_1 = _554 + 1;\n            r1 += (fa_pal_texel(param_1) * _557);\n            int param_2 = _554 + 2;\n            r2 += (fa_pal_texel(param_2) * _557);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _524)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _608 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_608 == 0.0f)\n            {\n                break;\n            }\n            int _619 = base + (param_6 * 3);\n            total += _608;\n            int param_7 = _619;\n            r0 += (fa_pal_texel(param_7) * _608);\n            int param_8 = _619 + 1;\n            r1 += (fa_pal_texel(param_8) * _608);\n            int param_9 = _619 + 2;\n            r2 += (fa_pal_texel(param_9) * _608);\n        }\n        if ((_524 < 8) && (total > 0.0f))\n        {\n            float4 _657 = total.xxxx;\n            r0 /= _657;\n            r1 /= _657;\n            r2 /= _657;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _270 = cross(model[1].xyz, model[2].xyz);\n    float _274 = (dot(model[0].xyz, _270) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1186 = { mul(float4(position, 1.0f), model).xyz, (((_270 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _274, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _274), texcoord0 * _116_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1186;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _123 = _116_fa_stereo.x > 0.5f;\n    bool _133;\n    if (_123)\n    {\n        _133 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _133 = _123;\n    }\n    float4x4 _135;\n    if (_133)\n    {\n        _135 = _116_fa_view_proj_r;\n    }\n    else\n    {\n        _135 = _116_fa_view_proj;\n    }\n    return _135;\n}\n\nfloat4 fa_outline_hull(VertexData v, inout float4 clip, float3 world)\n{\n    float _368 = max(_349_outlineWidth, 0.0f) * fa_vs_outlineMask.SampleLevel(fa_vs_outlineMask_smp, v.uv, 0.0f).y;\n    float _372 = length(v.world_normal);\n    if ((_368 <= 0.0f) || (_372 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    float4 _396 = mul(float4(v.world_normal / _372.xxx, 0.0f), fa_view_proj_eye());\n    float2 _408 = (_396.xy * clip.w) - (clip.xy * _396.w);\n    float _413 = max(_116_fa_retro.y, 0.001000000047497451305389404296875f);\n    _408.x = _408.x * _413;\n    float _421 = length(_408);\n    if (_421 > 9.9999999392252902907785028219223e-09f)\n    {\n        float2 _435 = ((_408 / _421.xx) * _368) * 2.0f;\n        _435.x = _435.x / _413;\n        float _443 = clip.w;\n        float4 _445 = clip;\n        float2 _447 = _445.xy + (_435 * _443);\n        clip.x = _447.x;\n        clip.y = _447.y;\n    }\n    return clip;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _152 = _116_fa_retro.x > 0.0f;\n    bool _159;\n    if (_152)\n    {\n        _159 = p.w > 0.0f;\n    }\n    else\n    {\n        _159 = _152;\n    }\n    if (_159)\n    {\n        float2 _172 = float2(_116_fa_retro.x * _116_fa_retro.y, _116_fa_retro.x) * 0.5f;\n        float4 _173 = p;\n        float _176 = p.w;\n        float _187 = p.w;\n        float2 _188 = (floor(((_173.xy / _176.xx) * _172) + 0.5f.xx) / _172) * _187;\n        p.x = _188.x;\n        p.y = _188.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _200;\n    if (_116_fa_retro.z > 0.5f)\n    {\n        _200 = uv * p.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _971 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1193 = _971.world_pos;\n    fa_world_pos = _1193;\n    fa_world_normal = _971.world_normal;\n    fa_world_tangent = _971.world_tangent;\n    fa_vertex_color = _971.color;\n    float4 clip = mul(float4(_1193, 1.0f), fa_view_proj_eye());\n    if (_116_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _971;\n        float4 param_7 = clip;\n        float3 param_8 = _1193;\n        float4 _1012 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _1012;\n        fa_vertex_color = float4(_349_outlineColor.xyz, -1.0f);\n    }\n    float4 param_9 = clip;\n    float4 _1023 = fa_retro_snap(param_9);\n    clip = _1023;\n    float2 param_10 = _971.uv;\n    float4 param_11 = _1023;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    float inside = 1.0f;\n    if (_116_fa_stereo.x > 0.5f)\n    {\n        float _1042 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _1233 = clip;\n        inside = _1233.w + (_1042 * _1233.x);\n        _1233.x = (0.5f * _1233.x) + ((0.5f * _1042) * _1233.w);\n        clip = _1233;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1156 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1156, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_112",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_319",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_484",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_843",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2542",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 0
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
          },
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
            "stage": "vertex",
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 14,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _85_fa_view_proj : packoffset(c0);\n    row_major float4x4 _85_fa_light_vp : packoffset(c4);\n    float4 _85_fa_uv_scale : packoffset(c8);\n    float4 _85_fa_time : packoffset(c9);\n    float4 _85_fa_lm_so : packoffset(c10);\n    float4 _85_fa_retro : packoffset(c11);\n    float4 _85_fa_weather : packoffset(c12);\n    float4 _85_fa_weather2 : packoffset(c13);\n    float4 _85_fa_wind_a : packoffset(c14);\n    float4 _85_fa_wind_b : packoffset(c15);\n    row_major float4x4 _85_fa_view_proj_r : packoffset(c16);\n    float4 _85_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float4 _324_outlineColor : packoffset(c0);\n    float _324_outlineWidth : packoffset(c1);\n    float _324_fa_pad0 : packoffset(c1.y);\n    float _324_fa_pad1 : packoffset(c1.z);\n    float _324_fa_pad2 : packoffset(c1.w);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _487_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _487_fa_vel_prev_vp : packoffset(c4);\n    float4 _487_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_vs_outlineMask : register(t0);\nSamplerState fa_vs_outlineMask_smp : register(s6);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _193 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_193 >> 16) & 255), float((_193 >> 8) & 255), float(_193 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _85_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _247 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _247) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _762 = { mul(float4(position, 1.0f), model).xyz, (((_247 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * _85_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _762;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _94 = _85_fa_stereo.x > 0.5f;\n    bool _104;\n    if (_94)\n    {\n        _104 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _104 = _94;\n    }\n    float4x4 _106;\n    if (_104)\n    {\n        _106 = _85_fa_view_proj_r;\n    }\n    else\n    {\n        _106 = _85_fa_view_proj;\n    }\n    return _106;\n}\n\nfloat4 fa_outline_hull(VertexData v, inout float4 clip, float3 world)\n{\n    float _343 = max(_324_outlineWidth, 0.0f) * fa_vs_outlineMask.SampleLevel(fa_vs_outlineMask_smp, v.uv, 0.0f).y;\n    float _347 = length(v.world_normal);\n    if ((_343 <= 0.0f) || (_347 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    float4 _371 = mul(float4(v.world_normal / _347.xxx, 0.0f), fa_view_proj_eye());\n    float2 _383 = (_371.xy * clip.w) - (clip.xy * _371.w);\n    float _388 = max(_85_fa_retro.y, 0.001000000047497451305389404296875f);\n    _383.x = _383.x * _388;\n    float _396 = length(_383);\n    if (_396 > 9.9999999392252902907785028219223e-09f)\n    {\n        float2 _410 = ((_383 / _396.xx) * _343) * 2.0f;\n        _410.x = _410.x / _388;\n        float _418 = clip.w;\n        float4 _420 = clip;\n        float2 _422 = _420.xy + (_410 * _418);\n        clip.x = _422.x;\n        clip.y = _422.y;\n    }\n    return clip;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _122 = _85_fa_retro.x > 0.0f;\n    bool _129;\n    if (_122)\n    {\n        _129 = p.w > 0.0f;\n    }\n    else\n    {\n        _129 = _122;\n    }\n    if (_129)\n    {\n        float2 _142 = float2(_85_fa_retro.x * _85_fa_retro.y, _85_fa_retro.x) * 0.5f;\n        float4 _143 = p;\n        float _146 = p.w;\n        float _157 = p.w;\n        float2 _158 = (floor(((_143.xy / _146.xx) * _142) + 0.5f.xx) / _142) * _157;\n        p.x = _158.x;\n        p.y = _158.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _170;\n    if (_85_fa_retro.z > 0.5f)\n    {\n        _170 = uv * p.w;\n    }\n    else\n    {\n        _170 = uv;\n    }\n    return _170;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _491;\n    if (has_prev)\n    {\n        _491 = _487_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _491 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _506 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _769 = _506.world_pos;\n    float4 _516 = float4(_769, 1.0f);\n    fa_world_pos = _769;\n    fa_world_normal = _506.world_normal;\n    fa_world_tangent = _506.world_tangent;\n    fa_vertex_color = _506.color;\n    float4 clip = mul(_516, fa_view_proj_eye());\n    float3 seen = _769;\n    if (_85_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _506;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _550 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _550;\n        fa_vertex_color = 1.0f.xxxx;\n    }\n    float4 param_9 = clip;\n    float4 _555 = fa_retro_snap(param_9);\n    clip = _555;\n    float2 param_10 = _506.uv;\n    float4 param_11 = _555;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -mul(float4(seen, 1.0f), _85_fa_light_vp).z;\n    fa_pre_r0 = float3(_85_fa_light_vp[0].x, _85_fa_light_vp[1].x, _85_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_85_fa_light_vp[0].y, _85_fa_light_vp[1].y, _85_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_85_fa_light_vp[0].z, _85_fa_light_vp[1].z, _85_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_491)\n    {\n        float4 _619 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_516, _487_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_769 + mul(_619, fa_prev_model()).xyz) - mul(_619, model).xyz, 1.0f), _487_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _199_fa_camera_pos : packoffset(c0);\n    float4 _199_fa_ambient : packoffset(c1);\n    float4 _199_fa_base_color : packoffset(c2);\n    float4 _199_fa_emissive : packoffset(c3);\n    float4 _199_fa_model_emissive : packoffset(c4);\n    float4 _199_fa_pbr : packoffset(c5);\n    float4 _199_fa_maps : packoffset(c6);\n    float4 _199_fa_fog : packoffset(c7);\n    float4 _199_fa_fog_b : packoffset(c8);\n    float4 _199_fa_fog_c : packoffset(c9);\n    float4 _199_fa_counts : packoffset(c10);\n    float4 _199_fa_env_sky : packoffset(c11);\n    float4 _199_fa_env_horizon : packoffset(c12);\n    float4 _199_fa_time : packoffset(c13);\n    float4 _199_fa_cl_vpx : packoffset(c14);\n    float4 _199_fa_cl_vpy : packoffset(c15);\n    float4 _199_fa_cl_vpw : packoffset(c16);\n    float4 _199_fa_cl_fwd : packoffset(c17);\n    float4 _199_fa_cl_grid : packoffset(c18);\n    float4 _199_fa_cl_info : packoffset(c19);\n    float4 _199_fa_layers_a : packoffset(c20);\n    float4 _199_fa_layers_b : packoffset(c21);\n    float4 _199_fa_layers_c : packoffset(c22);\n    float4 _199_fa_layers_d : packoffset(c23);\n    float4 _199_fa_ct_a : packoffset(c24);\n    float4 _199_fa_ct_b : packoffset(c25);\n    float4 _199_fa_ct_vpx : packoffset(c26);\n    float4 _199_fa_ct_vpy : packoffset(c27);\n    float4 _199_fa_ct_vpw : packoffset(c28);\n    float4 _199_fa_ct_fwd : packoffset(c29);\n    float4 _199_fa_tr_a : packoffset(c30);\n    float4 _199_fa_tr_b : packoffset(c31);\n    float4 _199_fa_probe_sh[9] : packoffset(c32);\n    float4 _199_fa_atlas : packoffset(c41);\n    float4 _199_fa_rpa_tile : packoffset(c42);\n    float4 _199_fa_rpa_pos : packoffset(c43);\n    float4 _199_fa_rpa_bx : packoffset(c44);\n    float4 _199_fa_rpa_by : packoffset(c45);\n    float4 _199_fa_rpa_bz : packoffset(c46);\n    float4 _199_fa_rpb_tile : packoffset(c47);\n    float4 _199_fa_rpb_pos : packoffset(c48);\n    float4 _199_fa_rpb_bx : packoffset(c49);\n    float4 _199_fa_rpb_by : packoffset(c50);\n    float4 _199_fa_rpb_bz : packoffset(c51);\n    float4 _199_fa_gi : packoffset(c52);\n    float4 _199_fa_gi_px : packoffset(c53);\n    float4 _199_fa_retro : packoffset(c54);\n    float4 _199_fa_retro_b : packoffset(c55);\n    float4 _199_fa_layers_e : packoffset(c56);\n    float4 _199_fa_layers_f : packoffset(c57);\n    float4 _199_fa_leaf_a : packoffset(c58);\n    float4 _199_fa_leaf_b : packoffset(c59);\n    float4 _199_fa_weather : packoffset(c60);\n    float4 _199_fa_weather2 : packoffset(c61);\n    float4 _199_fa_weather3 : packoffset(c62);\n    float4 _199_fa_weather4 : packoffset(c63);\n    float4 _199_fa_camera_pos_r : packoffset(c64);\n    float4 _199_fa_stereo_px : packoffset(c65);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _205;\n    if (_199_fa_retro_b.z > 0.5f)\n    {\n        _205 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _205 = uv;\n    }\n    return _205;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _182 = fa_linear_to_srgb(param);\n        c = _182;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _191 = fa_srgb_to_linear(param_1);\n            c = _191;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    float3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    float3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    float3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w);\n    float param = _199_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _258 = fa_tex_fix(param_2, param_3);\n    float4 _975 = base_t;\n    _975.x = _258.x;\n    _975.y = _258.y;\n    _975.z = _258.z;\n    base_t = _975;\n    float4 _274 = (_975 * _199_fa_base_color) * i.vertex_color;\n    float3 _918 = i.world_normal;\n    float2 _941 = 0.0f.xx;\n    if (_199_fa_maps.z > 0.5f)\n    {\n        float param_4 = _199_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _313 = fa_tex_fix(param_6, param_7);\n        float3 m = (_313 * 2.0f) - 1.0f.xxx;\n        bool _321 = _199_fa_layers_f.w > 0.5f;\n        bool _328;\n        if (_321)\n        {\n            _328 = _199_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _328 = _321;\n        }\n        if (_328)\n        {\n            _941 = m.xy;\n        }\n        else\n        {\n            float3 _337 = m;\n            float2 _339 = _337.xy * _199_fa_maps.x;\n            float3 _983 = _337;\n            _983.x = _339.x;\n            _983.y = _339.y;\n            m = _983;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _983;\n            _918 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w);\n    float param_10 = _199_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _370 = fa_tex_fix(param_12, param_13);\n    float4 _986 = mrt;\n    _986.x = _370.x;\n    _986.y = _370.y;\n    _986.z = _370.z;\n    mrt = _986;\n    float4 _402 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w);\n    float param_14 = _199_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _402.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _414 = fa_tex_fix(param_16, param_17);\n    float param_18 = _199_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _446 = fa_tex_fix(param_20, param_21);\n    float _923 = _199_fa_layers_a.x;\n    float _924 = _199_fa_layers_a.y;\n    float _927 = _199_fa_layers_a.z;\n    float _926 = _199_fa_layers_b.w;\n    float _929 = _199_fa_layers_c.x;\n    if (_199_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_199_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _923 *= _414.y;\n            _924 *= _414.z;\n            _926 *= _402.w;\n        }\n        if (_199_fa_layers_c.z > 1.5f)\n        {\n            _927 *= mrt.x;\n            _929 *= mrt.w;\n        }\n    }\n    Surface _968 = { _274.xyz, _274.w, _918, clamp(_199_fa_pbr.x * _370.z, 0.0f, 1.0f), clamp(_199_fa_pbr.y * _370.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_199_fa_maps.y * (_414.x - 1.0f)), _199_fa_emissive.xyz + (_199_fa_model_emissive.xyz * _446), _923, _924, _199_fa_layers_b.xyz, _926, _927, _199_fa_layers_a.w, _929, _199_fa_layers_c.y, _199_fa_layers_d.xyz, _199_fa_tr_a.x, _199_fa_tr_a.y, _199_fa_tr_b.xyz, _199_fa_tr_a.z, _199_fa_layers_e.x, _199_fa_layers_e.y, _199_fa_layers_e.z, _199_fa_layers_f.xyz, _199_fa_layers_e.w, _941 };\n    return _968;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _789 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _789 = -_789;\n    }\n    float2 param = fa_uv;\n    float2 _616 = fa_retro_uv(param);\n    bool _624 = _199_fa_stereo_px.x > 0.0f;\n    bool _632;\n    if (_624)\n    {\n        _632 = gl_FragCoord.x >= _199_fa_stereo_px.x;\n    }\n    else\n    {\n        _632 = _624;\n    }\n    float4 _633;\n    if (_632)\n    {\n        _633 = _199_fa_camera_pos_r;\n    }\n    else\n    {\n        _633 = _199_fa_camera_pos;\n    }\n    float3 _646 = normalize(_633.xyz - fa_world_pos);\n    SurfaceInput _802 = { fa_world_pos, _789, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing };\n    SurfaceInput param_1 = _802;\n    SurfaceInput _810 = { fa_world_pos, _789, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing };\n    SurfaceInput param_2 = _810;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _661 = normalize(param_3.normal);\n    float3 _676 = normalize(float3(dot(fa_pre_r0, _661), dot(fa_pre_r1, _661), dot(fa_pre_r2, _661)));\n    float _688 = _676.z;\n    float2 e = _676.xy / ((abs(_676.x) + abs(_676.y)) + abs(_688)).xx;\n    if (_688 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _731 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _738;\n    if (_731)\n    {\n        _738 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _738 = _731;\n    }\n    if (_738)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_82",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_295",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_460",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_199",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 0
            }
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _122_fa_view_proj : packoffset(c0);\n    row_major float4x4 _122_fa_light_vp : packoffset(c4);\n    float4 _122_fa_uv_scale : packoffset(c8);\n    float4 _122_fa_time : packoffset(c9);\n    float4 _122_fa_lm_so : packoffset(c10);\n    float4 _122_fa_retro : packoffset(c11);\n    float4 _122_fa_weather : packoffset(c12);\n    float4 _122_fa_weather2 : packoffset(c13);\n    float4 _122_fa_wind_a : packoffset(c14);\n    float4 _122_fa_wind_b : packoffset(c15);\n    row_major float4x4 _122_fa_view_proj_r : packoffset(c16);\n    float4 _122_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float4 _359_outlineColor : packoffset(c0);\n    float _359_outlineWidth : packoffset(c1);\n    float _359_fa_pad0 : packoffset(c1.y);\n    float _359_fa_pad1 : packoffset(c1.z);\n    float _359_fa_pad2 : packoffset(c1.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _499_fa_skin_info : packoffset(c0);\n    float4 _499_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _934_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _934_fa_vel_prev_vp : packoffset(c4);\n    float4 _934_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_vs_outlineMask : register(t0);\nSamplerState fa_vs_outlineMask_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _228 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_228 >> 16) & 255), float((_228 >> 8) & 255), float(_228 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _502 = int(_499_fa_skin_info.y);\n    return (_502 == (-2)) ? fa_anim_header : _502;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _512 = fa_morph_header();\n    if (_512 < 0)\n    {\n        return;\n    }\n    int param = _512;\n    float4 _521 = fa_pal_texel(param);\n    int _527 = min(int(_521.x), 64);\n    int _531 = int(_521.y);\n    int _536 = max(int(_521.z), 1);\n    int _540 = int(_521.w);\n    int _543 = _540 & 1;\n    int _544 = 1 + _543;\n    int _548 = _544 + ((_540 >> 1) & 1);\n    if (gl_VertexIndex >= _531)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _587;\n    for (int i = 0; i < _527; i++)\n    {\n        int param_1 = (_512 + 1) + (i >> 1);\n        float4 _582 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _587 = _582.xy;\n        }\n        else\n        {\n            _587 = _582.zw;\n        }\n        int _605 = ((int(_587.x) * _531) + gl_VertexIndex) * _548;\n        int param_2 = _605;\n        int param_3 = _536;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _587.y);\n        if (shading)\n        {\n            if (_543 != 0)\n            {\n                int param_4 = _605 + 1;\n                int param_5 = _536;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _587.y);\n            }\n            if ((_540 & 2) != 0)\n            {\n                int param_6 = _605 + _544;\n                int param_7 = _536;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _587.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _664 = tangent;\n    float3 _666 = _664.xyz + dt;\n    tangent.x = _666.x;\n    tangent.y = _666.y;\n    tangent.z = _666.z;\n    bool _680;\n    if (shading)\n    {\n        _680 = int(_499_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _680 = shading;\n    }\n    if (_680)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_540 & 2) != 0)\n        {\n            float4 _696 = tangent;\n            float4 _698 = tangent;\n            float4 _703 = tangent;\n            float3 _705 = _703.xyz * rsqrt(max(dot(_696.xyz, _698.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _705.x;\n            tangent.y = _705.y;\n            tangent.z = _705.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _122_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _282 = cross(model[1].xyz, model[2].xyz);\n    float _286 = (dot(model[0].xyz, _282) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1231 = { mul(float4(position, 1.0f), model).xyz, (((_282 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _286, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _286), texcoord0 * _122_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1231;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _130 = _122_fa_stereo.x > 0.5f;\n    bool _140;\n    if (_130)\n    {\n        _140 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _140 = _130;\n    }\n    float4x4 _142;\n    if (_140)\n    {\n        _142 = _122_fa_view_proj_r;\n    }\n    else\n    {\n        _142 = _122_fa_view_proj;\n    }\n    return _142;\n}\n\nfloat4 fa_outline_hull(VertexData v, inout float4 clip, float3 world)\n{\n    float _378 = max(_359_outlineWidth, 0.0f) * fa_vs_outlineMask.SampleLevel(fa_vs_outlineMask_smp, v.uv, 0.0f).y;\n    float _382 = length(v.world_normal);\n    if ((_378 <= 0.0f) || (_382 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    float4 _406 = mul(float4(v.world_normal / _382.xxx, 0.0f), fa_view_proj_eye());\n    float2 _418 = (_406.xy * clip.w) - (clip.xy * _406.w);\n    float _423 = max(_122_fa_retro.y, 0.001000000047497451305389404296875f);\n    _418.x = _418.x * _423;\n    float _431 = length(_418);\n    if (_431 > 9.9999999392252902907785028219223e-09f)\n    {\n        float2 _445 = ((_418 / _431.xx) * _378) * 2.0f;\n        _445.x = _445.x / _423;\n        float _453 = clip.w;\n        float4 _455 = clip;\n        float2 _457 = _455.xy + (_445 * _453);\n        clip.x = _457.x;\n        clip.y = _457.y;\n    }\n    return clip;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _158 = _122_fa_retro.x > 0.0f;\n    bool _165;\n    if (_158)\n    {\n        _165 = p.w > 0.0f;\n    }\n    else\n    {\n        _165 = _158;\n    }\n    if (_165)\n    {\n        float2 _178 = float2(_122_fa_retro.x * _122_fa_retro.y, _122_fa_retro.x) * 0.5f;\n        float4 _179 = p;\n        float _182 = p.w;\n        float _193 = p.w;\n        float2 _194 = (floor(((_179.xy / _182.xx) * _178) + 0.5f.xx) / _178) * _193;\n        p.x = _194.x;\n        p.y = _194.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _206;\n    if (_122_fa_retro.z > 0.5f)\n    {\n        _206 = uv * p.w;\n    }\n    else\n    {\n        _206 = uv;\n    }\n    return _206;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _732 = fa_pal_texel(param);\n    int _737 = min(int(_732.x), 64);\n    int _741 = int(_732.y);\n    int _746 = max(int(_732.z), 1);\n    int _750 = int(_732.w);\n    int _758 = (1 + (_750 & 1)) + ((_750 >> 1) & 1);\n    if (gl_VertexIndex >= _741)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _789;\n    for (int i = 0; i < _737; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _784 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _789 = _784.xy;\n        }\n        else\n        {\n            _789 = _784.zw;\n        }\n        int param_2 = ((int(_789.x) * _741) + gl_VertexIndex) * _758;\n        int param_3 = _746;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _789.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _825 = int(_499_fa_skin_info.z);\n    int hp = _825;\n    if (_825 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _938;\n    if (has_prev)\n    {\n        _938 = _934_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _938 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _953 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1238 = _953.world_pos;\n    float4 _963 = float4(_1238, 1.0f);\n    fa_world_pos = _1238;\n    fa_world_normal = _953.world_normal;\n    fa_world_tangent = _953.world_tangent;\n    fa_vertex_color = _953.color;\n    float4 clip = mul(_963, fa_view_proj_eye());\n    float3 seen = _1238;\n    if (_122_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _953;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _997 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _997;\n        fa_vertex_color = 1.0f.xxxx;\n    }\n    float4 param_9 = clip;\n    float4 _1002 = fa_retro_snap(param_9);\n    clip = _1002;\n    float2 param_10 = _953.uv;\n    float4 param_11 = _1002;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -mul(float4(seen, 1.0f), _122_fa_light_vp).z;\n    fa_pre_r0 = float3(_122_fa_light_vp[0].x, _122_fa_light_vp[1].x, _122_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_122_fa_light_vp[0].y, _122_fa_light_vp[1].y, _122_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_122_fa_light_vp[0].z, _122_fa_light_vp[1].z, _122_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_938)\n    {\n        float4 _1065 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_963, _934_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1238 + mul(_1065, fa_prev_model()).xyz) - mul(_1065, model).xyz, 1.0f), _934_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_119",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_330",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_473",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_909",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_199",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
          },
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _115_fa_view_proj : packoffset(c0);\n    row_major float4x4 _115_fa_light_vp : packoffset(c4);\n    float4 _115_fa_uv_scale : packoffset(c8);\n    float4 _115_fa_time : packoffset(c9);\n    float4 _115_fa_lm_so : packoffset(c10);\n    float4 _115_fa_retro : packoffset(c11);\n    float4 _115_fa_weather : packoffset(c12);\n    float4 _115_fa_weather2 : packoffset(c13);\n    float4 _115_fa_wind_a : packoffset(c14);\n    float4 _115_fa_wind_b : packoffset(c15);\n    row_major float4x4 _115_fa_view_proj_r : packoffset(c16);\n    float4 _115_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float4 _351_outlineColor : packoffset(c0);\n    float _351_outlineWidth : packoffset(c1);\n    float _351_fa_pad0 : packoffset(c1.y);\n    float _351_fa_pad1 : packoffset(c1.z);\n    float _351_fa_pad2 : packoffset(c1.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _513_fa_skin_info : packoffset(c0);\n    float4 _513_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _993_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _993_fa_vel_prev_vp : packoffset(c4);\n    float4 _993_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_vs_outlineMask : register(t0);\nSamplerState fa_vs_outlineMask_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _220 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_220 >> 16) & 255), float((_220 >> 8) & 255), float(_220 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _479 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _479) & 65535u);\n    return float((weights[i >> 1] >> _479) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_513_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _525 = int(_513_fa_skin_layout.x);\n    if (_525 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _542 = asfloat(weights[i]);\n            int _555 = base + ((int(joints[i]) + ((_542 < 0.0f) ? 256 : 0)) * 3);\n            float _558 = abs(_542);\n            int param = _555;\n            r0 += (fa_pal_texel(param) * _558);\n            int param_1 = _555 + 1;\n            r1 += (fa_pal_texel(param_1) * _558);\n            int param_2 = _555 + 2;\n            r2 += (fa_pal_texel(param_2) * _558);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _525)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _609 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_609 == 0.0f)\n            {\n                break;\n            }\n            int _620 = base + (param_6 * 3);\n            total += _609;\n            int param_7 = _620;\n            r0 += (fa_pal_texel(param_7) * _609);\n            int param_8 = _620 + 1;\n            r1 += (fa_pal_texel(param_8) * _609);\n            int param_9 = _620 + 2;\n            r2 += (fa_pal_texel(param_9) * _609);\n        }\n        if ((_525 < 8) && (total > 0.0f))\n        {\n            float4 _658 = total.xxxx;\n            r0 /= _658;\n            r1 /= _658;\n            r2 /= _658;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _115_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _274 = cross(model[1].xyz, model[2].xyz);\n    float _278 = (dot(model[0].xyz, _274) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1294 = { mul(float4(position, 1.0f), model).xyz, (((_274 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _278, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _278), texcoord0 * _115_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1294;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _122 = _115_fa_stereo.x > 0.5f;\n    bool _132;\n    if (_122)\n    {\n        _132 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _132 = _122;\n    }\n    float4x4 _134;\n    if (_132)\n    {\n        _134 = _115_fa_view_proj_r;\n    }\n    else\n    {\n        _134 = _115_fa_view_proj;\n    }\n    return _134;\n}\n\nfloat4 fa_outline_hull(VertexData v, inout float4 clip, float3 world)\n{\n    float _370 = max(_351_outlineWidth, 0.0f) * fa_vs_outlineMask.SampleLevel(fa_vs_outlineMask_smp, v.uv, 0.0f).y;\n    float _374 = length(v.world_normal);\n    if ((_370 <= 0.0f) || (_374 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    float4 _398 = mul(float4(v.world_normal / _374.xxx, 0.0f), fa_view_proj_eye());\n    float2 _410 = (_398.xy * clip.w) - (clip.xy * _398.w);\n    float _415 = max(_115_fa_retro.y, 0.001000000047497451305389404296875f);\n    _410.x = _410.x * _415;\n    float _423 = length(_410);\n    if (_423 > 9.9999999392252902907785028219223e-09f)\n    {\n        float2 _437 = ((_410 / _423.xx) * _370) * 2.0f;\n        _437.x = _437.x / _415;\n        float _445 = clip.w;\n        float4 _447 = clip;\n        float2 _449 = _447.xy + (_437 * _445);\n        clip.x = _449.x;\n        clip.y = _449.y;\n    }\n    return clip;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _150 = _115_fa_retro.x > 0.0f;\n    bool _157;\n    if (_150)\n    {\n        _157 = p.w > 0.0f;\n    }\n    else\n    {\n        _157 = _150;\n    }\n    if (_157)\n    {\n        float2 _170 = float2(_115_fa_retro.x * _115_fa_retro.y, _115_fa_retro.x) * 0.5f;\n        float4 _171 = p;\n        float _174 = p.w;\n        float _185 = p.w;\n        float2 _186 = (floor(((_171.xy / _174.xx) * _170) + 0.5f.xx) / _170) * _185;\n        p.x = _186.x;\n        p.y = _186.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _198;\n    if (_115_fa_retro.z > 0.5f)\n    {\n        _198 = uv * p.w;\n    }\n    else\n    {\n        _198 = uv;\n    }\n    return _198;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_513_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _743 = int(_513_fa_skin_layout.x);\n    if (_743 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _760 = asfloat(weights[i]);\n            int _772 = base + ((int(joints[i]) + ((_760 < 0.0f) ? 256 : 0)) * 3);\n            float _775 = abs(_760);\n            int param = _772;\n            r0 += (fa_prev_pal_texel(param) * _775);\n            int param_1 = _772 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _775);\n            int param_2 = _772 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _775);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _743)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _826 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_826 == 0.0f)\n            {\n                break;\n            }\n            int _837 = base + (param_6 * 3);\n            total += _826;\n            int param_7 = _837;\n            r0 += (fa_prev_pal_texel(param_7) * _826);\n            int param_8 = _837 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _826);\n            int param_9 = _837 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _826);\n        }\n        if ((_743 < 8) && (total > 0.0f))\n        {\n            float4 _875 = total.xxxx;\n            r0 /= _875;\n            r1 /= _875;\n            r2 /= _875;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1196 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(_1196, fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _997;\n    if (has_prev)\n    {\n        _997 = _993_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _997 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1012 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1301 = _1012.world_pos;\n    float4 _1022 = float4(_1301, 1.0f);\n    fa_world_pos = _1301;\n    fa_world_normal = _1012.world_normal;\n    fa_world_tangent = _1012.world_tangent;\n    fa_vertex_color = _1012.color;\n    float4 clip = mul(_1022, fa_view_proj_eye());\n    float3 seen = _1301;\n    if (_115_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _1012;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _1056 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _1056;\n        fa_vertex_color = 1.0f.xxxx;\n    }\n    float4 param_9 = clip;\n    float4 _1061 = fa_retro_snap(param_9);\n    clip = _1061;\n    float2 param_10 = _1012.uv;\n    float4 param_11 = _1061;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -mul(float4(seen, 1.0f), _115_fa_light_vp).z;\n    fa_pre_r0 = float3(_115_fa_light_vp[0].x, _115_fa_light_vp[1].x, _115_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_115_fa_light_vp[0].y, _115_fa_light_vp[1].y, _115_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_115_fa_light_vp[0].z, _115_fa_light_vp[1].z, _115_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_997)\n    {\n        float4 _1125 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_1022, _993_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1301 + mul(_1125, fa_prev_model()).xyz) - mul(_1125, model).xyz, 1.0f), _993_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _1256 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_1256, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_112",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_322",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_487",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_967",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_199",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 0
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
          },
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
    "prepass_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _146_fa_view_proj : packoffset(c0);\n    row_major float4x4 _146_fa_light_vp : packoffset(c4);\n    float4 _146_fa_uv_scale : packoffset(c8);\n    float4 _146_fa_time : packoffset(c9);\n    float4 _146_fa_lm_so : packoffset(c10);\n    float4 _146_fa_retro : packoffset(c11);\n    float4 _146_fa_weather : packoffset(c12);\n    float4 _146_fa_weather2 : packoffset(c13);\n    float4 _146_fa_wind_a : packoffset(c14);\n    float4 _146_fa_wind_b : packoffset(c15);\n    row_major float4x4 _146_fa_view_proj_r : packoffset(c16);\n    float4 _146_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float4 _382_outlineColor : packoffset(c0);\n    float _382_outlineWidth : packoffset(c1);\n    float _382_fa_pad0 : packoffset(c1.y);\n    float _382_fa_pad1 : packoffset(c1.z);\n    float _382_fa_pad2 : packoffset(c1.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _544_fa_skin_info : packoffset(c0);\n    float4 _544_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1412_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1412_fa_vel_prev_vp : packoffset(c4);\n    float4 _1412_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_vs_outlineMask : register(t0);\nSamplerState fa_vs_outlineMask_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t1);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _251 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_251 >> 16) & 255), float((_251 >> 8) & 255), float(_251 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _985 = int(_544_fa_skin_info.y);\n    return (_985 == (-2)) ? fa_anim_header : _985;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _995 = fa_morph_header();\n    if (_995 < 0)\n    {\n        return;\n    }\n    int param = _995;\n    float4 _1004 = fa_pal_texel(param);\n    int _1010 = min(int(_1004.x), 64);\n    int _1014 = int(_1004.y);\n    int _1019 = max(int(_1004.z), 1);\n    int _1023 = int(_1004.w);\n    int _1026 = _1023 & 1;\n    int _1027 = 1 + _1026;\n    int _1031 = _1027 + ((_1023 >> 1) & 1);\n    if (gl_VertexIndex >= _1014)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _1070;\n    for (int i = 0; i < _1010; i++)\n    {\n        int param_1 = (_995 + 1) + (i >> 1);\n        float4 _1065 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1070 = _1065.xy;\n        }\n        else\n        {\n            _1070 = _1065.zw;\n        }\n        int _1088 = ((int(_1070.x) * _1014) + gl_VertexIndex) * _1031;\n        int param_2 = _1088;\n        int param_3 = _1019;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1070.y);\n        if (shading)\n        {\n            if (_1026 != 0)\n            {\n                int param_4 = _1088 + 1;\n                int param_5 = _1019;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _1070.y);\n            }\n            if ((_1023 & 2) != 0)\n            {\n                int param_6 = _1088 + _1027;\n                int param_7 = _1019;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _1070.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1147 = tangent;\n    float3 _1149 = _1147.xyz + dt;\n    tangent.x = _1149.x;\n    tangent.y = _1149.y;\n    tangent.z = _1149.z;\n    bool _1163;\n    if (shading)\n    {\n        _1163 = int(_544_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1163 = shading;\n    }\n    if (_1163)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_1023 & 2) != 0)\n        {\n            float4 _1179 = tangent;\n            float4 _1181 = tangent;\n            float4 _1186 = tangent;\n            float3 _1188 = _1186.xyz * rsqrt(max(dot(_1179.xyz, _1181.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _1188.x;\n            tangent.y = _1188.y;\n            tangent.z = _1188.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _510 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _510) & 65535u);\n    return float((weights[i >> 1] >> _510) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_544_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _556 = int(_544_fa_skin_layout.x);\n    if (_556 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _573 = asfloat(weights[i]);\n            int _586 = base + ((int(joints[i]) + ((_573 < 0.0f) ? 256 : 0)) * 3);\n            float _589 = abs(_573);\n            int param = _586;\n            r0 += (fa_pal_texel(param) * _589);\n            int param_1 = _586 + 1;\n            r1 += (fa_pal_texel(param_1) * _589);\n            int param_2 = _586 + 2;\n            r2 += (fa_pal_texel(param_2) * _589);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _556)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _640 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_640 == 0.0f)\n            {\n                break;\n            }\n            int _651 = base + (param_6 * 3);\n            total += _640;\n            int param_7 = _651;\n            r0 += (fa_pal_texel(param_7) * _640);\n            int param_8 = _651 + 1;\n            r1 += (fa_pal_texel(param_8) * _640);\n            int param_9 = _651 + 2;\n            r2 += (fa_pal_texel(param_9) * _640);\n        }\n        if ((_556 < 8) && (total > 0.0f))\n        {\n            float4 _689 = total.xxxx;\n            r0 /= _689;\n            r1 /= _689;\n            r2 /= _689;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _146_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _305 = cross(model[1].xyz, model[2].xyz);\n    float _309 = (dot(model[0].xyz, _305) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1730 = { mul(float4(position, 1.0f), model).xyz, (((_305 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _309, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _309), texcoord0 * _146_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1730;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _153 = _146_fa_stereo.x > 0.5f;\n    bool _163;\n    if (_153)\n    {\n        _163 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _163 = _153;\n    }\n    float4x4 _165;\n    if (_163)\n    {\n        _165 = _146_fa_view_proj_r;\n    }\n    else\n    {\n        _165 = _146_fa_view_proj;\n    }\n    return _165;\n}\n\nfloat4 fa_outline_hull(VertexData v, inout float4 clip, float3 world)\n{\n    float _401 = max(_382_outlineWidth, 0.0f) * fa_vs_outlineMask.SampleLevel(fa_vs_outlineMask_smp, v.uv, 0.0f).y;\n    float _405 = length(v.world_normal);\n    if ((_401 <= 0.0f) || (_405 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    float4 _429 = mul(float4(v.world_normal / _405.xxx, 0.0f), fa_view_proj_eye());\n    float2 _441 = (_429.xy * clip.w) - (clip.xy * _429.w);\n    float _446 = max(_146_fa_retro.y, 0.001000000047497451305389404296875f);\n    _441.x = _441.x * _446;\n    float _454 = length(_441);\n    if (_454 > 9.9999999392252902907785028219223e-09f)\n    {\n        float2 _468 = ((_441 / _454.xx) * _401) * 2.0f;\n        _468.x = _468.x / _446;\n        float _476 = clip.w;\n        float4 _478 = clip;\n        float2 _480 = _478.xy + (_468 * _476);\n        clip.x = _480.x;\n        clip.y = _480.y;\n    }\n    return clip;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _181 = _146_fa_retro.x > 0.0f;\n    bool _188;\n    if (_181)\n    {\n        _188 = p.w > 0.0f;\n    }\n    else\n    {\n        _188 = _181;\n    }\n    if (_188)\n    {\n        float2 _201 = float2(_146_fa_retro.x * _146_fa_retro.y, _146_fa_retro.x) * 0.5f;\n        float4 _202 = p;\n        float _205 = p.w;\n        float _216 = p.w;\n        float2 _217 = (floor(((_202.xy / _205.xx) * _201) + 0.5f.xx) / _201) * _216;\n        p.x = _217.x;\n        p.y = _217.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _229;\n    if (_146_fa_retro.z > 0.5f)\n    {\n        _229 = uv * p.w;\n    }\n    else\n    {\n        _229 = uv;\n    }\n    return _229;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_544_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _774 = int(_544_fa_skin_layout.x);\n    if (_774 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _791 = asfloat(weights[i]);\n            int _803 = base + ((int(joints[i]) + ((_791 < 0.0f) ? 256 : 0)) * 3);\n            float _806 = abs(_791);\n            int param = _803;\n            r0 += (fa_prev_pal_texel(param) * _806);\n            int param_1 = _803 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _806);\n            int param_2 = _803 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _806);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _774)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _857 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_857 == 0.0f)\n            {\n                break;\n            }\n            int _868 = base + (param_6 * 3);\n            total += _857;\n            int param_7 = _868;\n            r0 += (fa_prev_pal_texel(param_7) * _857);\n            int param_8 = _868 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _857);\n            int param_9 = _868 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _857);\n        }\n        if ((_774 < 8) && (total > 0.0f))\n        {\n            float4 _906 = total.xxxx;\n            r0 /= _906;\n            r1 /= _906;\n            r2 /= _906;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _1215 = fa_pal_texel(param);\n    int _1220 = min(int(_1215.x), 64);\n    int _1224 = int(_1215.y);\n    int _1229 = max(int(_1215.z), 1);\n    int _1233 = int(_1215.w);\n    int _1241 = (1 + (_1233 & 1)) + ((_1233 >> 1) & 1);\n    if (gl_VertexIndex >= _1224)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _1272;\n    for (int i = 0; i < _1220; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1267 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1272 = _1267.xy;\n        }\n        else\n        {\n            _1272 = _1267.zw;\n        }\n        int param_2 = ((int(_1272.x) * _1224) + gl_VertexIndex) * _1241;\n        int param_3 = _1229;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1272.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _1308 = int(_544_fa_skin_info.z);\n    int hp = _1308;\n    if (_1308 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1614 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1614, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1416;\n    if (has_prev)\n    {\n        _1416 = _1412_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1416 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1431 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1737 = _1431.world_pos;\n    float4 _1441 = float4(_1737, 1.0f);\n    fa_world_pos = _1737;\n    fa_world_normal = _1431.world_normal;\n    fa_world_tangent = _1431.world_tangent;\n    fa_vertex_color = _1431.color;\n    float4 clip = mul(_1441, fa_view_proj_eye());\n    float3 seen = _1737;\n    if (_146_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _1431;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _1475 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _1475;\n        fa_vertex_color = 1.0f.xxxx;\n    }\n    float4 param_9 = clip;\n    float4 _1480 = fa_retro_snap(param_9);\n    clip = _1480;\n    float2 param_10 = _1431.uv;\n    float4 param_11 = _1480;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -mul(float4(seen, 1.0f), _146_fa_light_vp).z;\n    fa_pre_r0 = float3(_146_fa_light_vp[0].x, _146_fa_light_vp[1].x, _146_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_146_fa_light_vp[0].y, _146_fa_light_vp[1].y, _146_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_146_fa_light_vp[0].z, _146_fa_light_vp[1].z, _146_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1416)\n    {\n        float4 _1543 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_1441, _1412_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1737 + mul(_1543, fa_prev_model()).xyz) - mul(_1543, model).xyz, 1.0f), _1412_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1696 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1696, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_143",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_353",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_518",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1387",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_199",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 0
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
          },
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6
          },
          {
            "slot": 3,
            "stage": "vertex",
            "name": "fa_prev_pal_tex_fa_pal_smp",
            "view_name": "fa_prev_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 29,
            "sampler_slot": 11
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
    }
  },
  "outline": true
}
