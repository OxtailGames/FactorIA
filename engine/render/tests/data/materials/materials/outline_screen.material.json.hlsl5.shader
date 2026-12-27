{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "ced0b3934f660b261f23c4c8a6bd15a0e58f9f94832ed49a9e60d18c6d0d304e",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6510[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _844_fa_camera_pos : packoffset(c0);\n    float4 _844_fa_ambient : packoffset(c1);\n    float4 _844_fa_base_color : packoffset(c2);\n    float4 _844_fa_emissive : packoffset(c3);\n    float4 _844_fa_model_emissive : packoffset(c4);\n    float4 _844_fa_pbr : packoffset(c5);\n    float4 _844_fa_maps : packoffset(c6);\n    float4 _844_fa_fog : packoffset(c7);\n    float4 _844_fa_fog_b : packoffset(c8);\n    float4 _844_fa_fog_c : packoffset(c9);\n    float4 _844_fa_counts : packoffset(c10);\n    float4 _844_fa_env_sky : packoffset(c11);\n    float4 _844_fa_env_horizon : packoffset(c12);\n    float4 _844_fa_time : packoffset(c13);\n    float4 _844_fa_cl_vpx : packoffset(c14);\n    float4 _844_fa_cl_vpy : packoffset(c15);\n    float4 _844_fa_cl_vpw : packoffset(c16);\n    float4 _844_fa_cl_fwd : packoffset(c17);\n    float4 _844_fa_cl_grid : packoffset(c18);\n    float4 _844_fa_cl_info : packoffset(c19);\n    float4 _844_fa_layers_a : packoffset(c20);\n    float4 _844_fa_layers_b : packoffset(c21);\n    float4 _844_fa_layers_c : packoffset(c22);\n    float4 _844_fa_layers_d : packoffset(c23);\n    float4 _844_fa_ct_a : packoffset(c24);\n    float4 _844_fa_ct_b : packoffset(c25);\n    float4 _844_fa_ct_vpx : packoffset(c26);\n    float4 _844_fa_ct_vpy : packoffset(c27);\n    float4 _844_fa_ct_vpw : packoffset(c28);\n    float4 _844_fa_ct_fwd : packoffset(c29);\n    float4 _844_fa_tr_a : packoffset(c30);\n    float4 _844_fa_tr_b : packoffset(c31);\n    float4 _844_fa_probe_sh[9] : packoffset(c32);\n    float4 _844_fa_atlas : packoffset(c41);\n    float4 _844_fa_rpa_tile : packoffset(c42);\n    float4 _844_fa_rpa_pos : packoffset(c43);\n    float4 _844_fa_rpa_bx : packoffset(c44);\n    float4 _844_fa_rpa_by : packoffset(c45);\n    float4 _844_fa_rpa_bz : packoffset(c46);\n    float4 _844_fa_rpb_tile : packoffset(c47);\n    float4 _844_fa_rpb_pos : packoffset(c48);\n    float4 _844_fa_rpb_bx : packoffset(c49);\n    float4 _844_fa_rpb_by : packoffset(c50);\n    float4 _844_fa_rpb_bz : packoffset(c51);\n    float4 _844_fa_gi : packoffset(c52);\n    float4 _844_fa_gi_px : packoffset(c53);\n    float4 _844_fa_retro : packoffset(c54);\n    float4 _844_fa_retro_b : packoffset(c55);\n    float4 _844_fa_layers_e : packoffset(c56);\n    float4 _844_fa_layers_f : packoffset(c57);\n    float4 _844_fa_leaf_a : packoffset(c58);\n    float4 _844_fa_leaf_b : packoffset(c59);\n    float4 _844_fa_weather : packoffset(c60);\n    float4 _844_fa_weather2 : packoffset(c61);\n    float4 _844_fa_weather3 : packoffset(c62);\n    float4 _844_fa_weather4 : packoffset(c63);\n    float4 _844_fa_camera_pos_r : packoffset(c64);\n    float4 _844_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2533_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2533_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2533_fa_shadow_info[4] : packoffset(c20);\n    float4 _2533_fa_shadow_split : packoffset(c24);\n    float4 _2533_fa_shadow_cfg : packoffset(c25);\n    float4 _2533_fa_shadow_bias : packoffset(c26);\n    float4 _2533_fa_shadow_eye : packoffset(c27);\n    float4 _2533_fa_shadow_fwd : packoffset(c28);\n    float4 _2533_fa_shadow_lcfg : packoffset(c29);\n    float4 _2533_fa_vsm_win[12] : packoffset(c30);\n    float4 _2533_fa_vsm_ax : packoffset(c42);\n    float4 _2533_fa_vsm_ay : packoffset(c43);\n    float4 _2533_fa_vsm_az : packoffset(c44);\n    float4 _2533_fa_vsm_sel : packoffset(c45);\n    float4 _2533_fa_vsm_atlas : packoffset(c46);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _9771;\n    if (_844_fa_retro_b.z > 0.5f)\n    {\n        _9771 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9771 = uv;\n    }\n    return _9771;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1795 = _844_fa_cl_info.x < 0.0f;\n    bool _1802;\n    if (!_1795)\n    {\n        _1802 = _844_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1802 = _1795;\n    }\n    bool _1810;\n    if (!_1802)\n    {\n        _1810 = _844_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1810 = _1802;\n    }\n    bool _1817;\n    if (!_1810)\n    {\n        _1817 = _844_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1817 = _1810;\n    }\n    bool _1824;\n    if (!_1817)\n    {\n        _1824 = _844_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1824 = _1817;\n    }\n    if (_1824)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1834 = float4(world_pos, 1.0f);\n    float _1840 = dot(_844_fa_cl_vpw, _1834);\n    if (!(_1840 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1862 = float2(dot(_844_fa_cl_vpx, _1834), dot(_844_fa_cl_vpy, _1834)) / _1840.xx;\n    int _1866 = int(_844_fa_cl_grid.x);\n    int _1870 = int(_844_fa_cl_grid.y);\n    int param = (int(_844_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_844_fa_cl_fwd.xyz, world_pos) + _844_fa_cl_fwd.w, _844_fa_cl_grid.w) / _844_fa_cl_grid.w) * _844_fa_cl_grid.z)), 0, int(_844_fa_cl_info.y) - 1) * _1870) + clamp(int(floor(((_1862.y * 0.5f) + 0.5f) * _844_fa_cl_grid.y)), 0, _1870 - 1)) * _1866)) + clamp(int(floor(((_1862.x * 0.5f) + 0.5f) * _844_fa_cl_grid.x)), 0, _1866 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1946 = fa_cluster_texel(param);\n    return int2(int(_1946.x), int(_1946.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _8490 = dot(_844_fa_ct_fwd.xyz, world_pos) + _844_fa_ct_fwd.w;\n    float _8493 = fwidth(_8490);\n    bool _8496 = _844_fa_ct_b.y > 0.5f;\n    bool _8503;\n    if (!_8496)\n    {\n        _8503 = _844_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _8503 = _8496;\n    }\n    if (_8503)\n    {\n        fa_rt_slope = min(1.5f * _8493, 0.100000001490116119384765625f * _8490);\n    }\n    fa_cl_ndir = int(_844_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8518 = fa_cluster_lookup(param);\n    fa_cl_slot = _8518.x;\n    fa_cl_local = _8518.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _9755 = fa_linear_to_srgb(param);\n        c = _9755;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _9763 = fa_srgb_to_linear(param_1);\n            c = _9763;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _652;\n    if (i.front_facing)\n    {\n        _652 = i.world_normal;\n    }\n    else\n    {\n        _652 = -i.world_normal;\n    }\n    float3 _676 = normalize(i.world_tangent.xyz - (_652 * dot(_652, i.world_tangent.xyz)));\n    float3 _703 = normalize(((_676 * m.x) + ((cross(_652, _676) * i.world_tangent.w) * m.y)) + (_652 * m.z));\n    float3 _706;\n    if (i.front_facing)\n    {\n        _706 = _703;\n    }\n    else\n    {\n        _706 = -_703;\n    }\n    return _706;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _844_fa_env_horizon.w);\n    float param = _844_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _9917 = fa_tex_fix(param_2, param_3);\n    float4 _13457 = base_t;\n    _13457.x = _9917.x;\n    _13457.y = _9917.y;\n    _13457.z = _9917.z;\n    base_t = _13457;\n    float4 _9931 = (_13457 * _844_fa_base_color) * i.vertex_color;\n    float3 _13128 = i.world_normal;\n    float2 _13151 = 0.0f.xx;\n    if (_844_fa_maps.z > 0.5f)\n    {\n        float param_4 = _844_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _844_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _9966 = fa_tex_fix(param_6, param_7);\n        float3 m = (_9966 * 2.0f) - 1.0f.xxx;\n        bool _9973 = _844_fa_layers_f.w > 0.5f;\n        bool _9980;\n        if (_9973)\n        {\n            _9980 = _844_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _9980 = _9973;\n        }\n        if (_9980)\n        {\n            _13151 = m.xy;\n        }\n        else\n        {\n            float3 _9989 = m;\n            float2 _9991 = _9989.xy * _844_fa_maps.x;\n            float3 _13465 = _9989;\n            _13465.x = _9991.x;\n            _13465.y = _9991.y;\n            m = _13465;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _13465;\n            _13128 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _844_fa_env_horizon.w);\n    float param_10 = _844_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _10021 = fa_tex_fix(param_12, param_13);\n    float4 _13468 = mrt;\n    _13468.x = _10021.x;\n    _13468.y = _10021.y;\n    _13468.z = _10021.z;\n    mrt = _13468;\n    float4 _10051 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _844_fa_env_horizon.w);\n    float param_14 = _844_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _10051.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _10062 = fa_tex_fix(param_16, param_17);\n    float param_18 = _844_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _844_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _10094 = fa_tex_fix(param_20, param_21);\n    float _13133 = _844_fa_layers_a.x;\n    float _13134 = _844_fa_layers_a.y;\n    float _13137 = _844_fa_layers_a.z;\n    float _13136 = _844_fa_layers_b.w;\n    float _13139 = _844_fa_layers_c.x;\n    if (_844_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_844_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _13133 *= _10062.y;\n            _13134 *= _10062.z;\n            _13136 *= _10051.w;\n        }\n        if (_844_fa_layers_c.z > 1.5f)\n        {\n            _13137 *= mrt.x;\n            _13139 *= mrt.w;\n        }\n    }\n    Surface _13178 = { _9931.xyz, _9931.w, _13128, clamp(_844_fa_pbr.x * _10021.z, 0.0f, 1.0f), clamp(_844_fa_pbr.y * _10021.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_844_fa_maps.y * (_10062.x - 1.0f)), _844_fa_emissive.xyz + (_844_fa_model_emissive.xyz * _10094), _13133, _13134, _844_fa_layers_b.xyz, _13136, _13137, _844_fa_layers_a.w, _13139, _844_fa_layers_c.y, _844_fa_layers_d.xyz, _844_fa_tr_a.x, _844_fa_tr_a.y, _844_fa_tr_b.xyz, _844_fa_tr_a.z, _844_fa_layers_e.x, _844_fa_layers_e.y, _844_fa_layers_e.z, _844_fa_layers_f.xyz, _844_fa_layers_e.w, _13151 };\n    return _13178;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2026 = rect.zw - rect.xy;\n    float2 _2030 = _2026 * atlas;\n    float2 _2034 = ddx * _2030;\n    float2 _2038 = ddy * _2030;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2026), clamp(0.5f * log2(max(max(dot(_2034, _2034), dot(_2038, _2038)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2071 = _844_fa_counts.y < 0.5f;\n    bool _2078;\n    if (!_2071)\n    {\n        _2078 = _844_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2078 = _2071;\n    }\n    if (_2078)\n    {\n        return;\n    }\n    float3 _2084 = ddx(world_pos);\n    float3 _2087 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2091 = fa_cluster_texel(param);\n    int _2095 = int(_2091.w);\n    if (_2095 < 1)\n    {\n        return;\n    }\n    int _2105 = int(_844_fa_counts.y + 0.5f);\n    int param_1 = _2105;\n    float4 _2109 = fa_light_texel(param_1);\n    float2 _2112 = _2109.yz;\n    int _2116 = int(_2109.w);\n    int param_2 = _2105 + 1;\n    float4 _2121 = fa_light_texel(param_2);\n    float _2122 = _2121.x;\n    int _2128 = int(_844_fa_counts.w + 0.5f) - 1;\n    int _2132 = int(_2091.z);\n    float3 _2397;\n    for (int k = 0; k < _2095; k++)\n    {\n        int _2145 = _2132 + k;\n        int param_3 = _2116 + (_2145 >> 2);\n        int _2162 = (_2105 + 2) + (int(fa_light_texel(param_3)[_2145 & 3]) * 7);\n        int param_4 = _2162 + 6;\n        float4 _2167 = fa_light_texel(param_4);\n        if (((int(_2167.w + 0.5f) >> _2128) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2162;\n        float4 _2182 = fa_light_texel(param_5);\n        int param_6 = _2162 + 1;\n        float4 _2187 = fa_light_texel(param_6);\n        int param_7 = _2162 + 2;\n        float4 _2192 = fa_light_texel(param_7);\n        float3 _2195 = _2182.xyz;\n        float _2200 = dot(_2195, world_pos) + _2182.w;\n        float3 _2202 = _2187.xyz;\n        float _2207 = dot(_2202, world_pos) + _2187.w;\n        float3 _2209 = _2192.xyz;\n        float _2214 = dot(_2209, world_pos) + _2192.w;\n        bool _2219 = abs(_2200) > 0.5f;\n        bool _2227;\n        if (!_2219)\n        {\n            _2227 = abs(_2207) > 0.5f;\n        }\n        else\n        {\n            _2227 = _2219;\n        }\n        bool _2235;\n        if (!_2227)\n        {\n            _2235 = abs(_2214) > 0.5f;\n        }\n        else\n        {\n            _2235 = _2227;\n        }\n        if (_2235)\n        {\n            continue;\n        }\n        float _2250 = clamp(dot(geo_normal, normalize(_2209)) * _2167.z, 0.0f, 1.0f);\n        if (_2250 <= 0.0f)\n        {\n            continue;\n        }\n        float _2270 = (clamp((0.5f - abs(_2214)) * 10.0f, 0.0f, 1.0f) * _2250) * _2167.x;\n        float2 _2278 = float2(_2200 + 0.5f, 0.5f - _2207);\n        float2 _2288 = float2(dot(_2195, _2084), dot(_2202, _2084));\n        float2 _2298 = float2(dot(_2195, _2087), dot(_2202, _2087));\n        int param_8 = _2162 + 5;\n        float4 _2303 = fa_light_texel(param_8);\n        int param_9 = _2162 + 3;\n        float4 _2308 = fa_light_texel(param_9);\n        int param_10 = _2162 + 4;\n        float4 _2313 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2303.xyz;\n        bool _2323 = _2308.z > _2308.x;\n        if (_2323)\n        {\n            float4 param_11 = _2308;\n            float2 param_12 = _2278;\n            float2 param_13 = _2112;\n            float2 param_14 = _2288;\n            float2 param_15 = _2298;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2122 > 0.5f) && (_2122 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2349 = fa_dc_to_linear(param_16);\n                float4 _13229 = tx;\n                _13229.x = _2349.x;\n                _13229.y = _2349.y;\n                _13229.z = _2349.z;\n                tx = _13229;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2270 * tex_a) * _2303.w, 0.0f, 1.0f).xxx);\n        if (_2313.z > _2313.x)\n        {\n            float4 param_17 = _2313;\n            float2 param_18 = _2278;\n            float2 param_19 = _2112;\n            float2 param_20 = _2288;\n            float2 param_21 = _2298;\n            float4 _2393 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2122 > 1.5f)\n            {\n                float3 param_22 = _2393.xyz;\n                float3 _2403 = fa_dc_to_srgb(param_22);\n                _2397 = _2403;\n            }\n            else\n            {\n                _2397 = _2393.xyz;\n            }\n            float3 _2412 = (_2397 * 2.0f) - 1.0f.xxx;\n            float2 _2417 = _2412.xy * _2167.y;\n            float3 _2439 = (normalize(_2195) * _2417.x) + (normalize(_2202) * _2417.y);\n            float3 _2442 = normalize(normal);\n            normal = normalize(lerp(_2442, normalize((_2442 * max(_2412.z, 0.0500000007450580596923828125f)) + (_2439 - (_2442 * dot(_2442, _2439)))), clamp(_2270 * (_2323 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _10423 = ix < org.x;\n    bool _10432;\n    if (!_10423)\n    {\n        _10432 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10432 = _10423;\n    }\n    bool _10440;\n    if (!_10432)\n    {\n        _10440 = iz < org.y;\n    }\n    else\n    {\n        _10440 = _10432;\n    }\n    bool _10449;\n    if (!_10440)\n    {\n        _10449 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10449 = _10440;\n    }\n    if (_10449)\n    {\n        return 0.0f;\n    }\n    int _10459 = ((ix & 31) * 32) + (iz & 31);\n    int _10464 = base + (_10459 >> 2);\n    float4 _10475 = fa_light_tex.Load(int3(int2(_10464 & 1023, _10464 >> 10), 0));\n    int _10478 = _10459 & 3;\n    float _10482;\n    if (_10478 == 0)\n    {\n        _10482 = _10475.x;\n    }\n    else\n    {\n        float _10490;\n        if (_10478 == 1)\n        {\n            _10490 = _10475.y;\n        }\n        else\n        {\n            float _10498;\n            if (_10478 == 2)\n            {\n                _10498 = _10475.z;\n            }\n            else\n            {\n                _10498 = _10475.w;\n            }\n            _10490 = _10498;\n        }\n        _10482 = _10490;\n    }\n    return float(y < (_10482 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_844_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _10528 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _10533 = _10528.xz - 0.5f.xx;\n    float2 _10536 = floor(_10533);\n    float2 _10540 = _10533 - _10536;\n    int _10544 = int(_10536.x);\n    int _10548 = int(_10536.y);\n    int _10552 = int(_844_fa_weather3.x);\n    int2 _10560 = int2(int(_844_fa_weather3.y), int(_844_fa_weather3.z));\n    int param = _10544;\n    int param_1 = _10548;\n    float _10568 = _10528.y;\n    float param_2 = _10568;\n    int param_3 = _10552;\n    int2 param_4 = _10560;\n    int _10576 = _10544 + 1;\n    int param_5 = _10576;\n    int param_6 = _10548;\n    float param_7 = _10568;\n    int param_8 = _10552;\n    int2 param_9 = _10560;\n    int _10590 = _10548 + 1;\n    int param_10 = _10544;\n    int param_11 = _10590;\n    float param_12 = _10568;\n    int param_13 = _10552;\n    int2 param_14 = _10560;\n    int param_15 = _10576;\n    int param_16 = _10590;\n    float param_17 = _10568;\n    int param_18 = _10552;\n    int2 param_19 = _10560;\n    float _10620 = _10540.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _10620), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _10620), _10540.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _844_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _10210 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _10220 = _10210 + dot(_10210, _10210.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_10220.x + _10220.y) * _10220.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _10234 = floor(p);\n    float2 _10237 = frac(p);\n    float2 _10245 = (_10237 * _10237) * (3.0f.xx - (_10237 * 2.0f));\n    float2 _10250 = mod(_10234, period.xx);\n    float2 _10257 = mod(_10234 + 1.0f.xx, period.xx);\n    float2 param = _10250;\n    float2 param_1 = float2(_10257.x, _10250.y);\n    float _10269 = _10245.x;\n    float2 param_2 = float2(_10250.x, _10257.y);\n    float2 param_3 = _10257;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _10269), lerp(fa_hash21(param_2), fa_hash21(param_3), _10269), _10245.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _10312 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_10312 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _10320 = xz * 3.0f;\n    float2 _10326 = mod(floor(_10320), 3840.0f.xx);\n    float2 param = _10326 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _10344 = frac(_10320) - 0.5f.xx;\n    float2 param_1 = _10326 + 3.0f.xx;\n    float2 param_2 = _10326 + 29.0f.xx;\n    float2 _10362 = _10344 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _10326 + 17.0f.xx;\n    float _10374 = frac((_844_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _10377 = length(_10362);\n    float _10382 = _10377 - (_10374 * 0.3499999940395355224609375f);\n    return (_10362 / max(_10377, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_10382 * 70.0f) * (((1.0f - _10374) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_10382)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_10344.x), abs(_10344.y))))) * _10312);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _10636 = clamp(_844_fa_weather.x, 0.0f, 1.0f);\n    float wet = _10636;\n    float _10640 = clamp(_844_fa_weather.y, 0.0f, 1.0f);\n    float snow = _10640;\n    float _10644 = clamp(_844_fa_weather.w, 0.0f, 1.0f);\n    float pud = _10644;\n    if (((_10636 <= 0.0f) && (_10640 <= 0.0f)) && (_10644 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _10662 = 1.0f - fa_shelter(param);\n    float _10664 = wet;\n    float _10665 = _10664 * _10662;\n    wet = _10665;\n    float _10667 = snow;\n    float _10668 = _10667 * _10662;\n    snow = _10668;\n    float _10670 = pud;\n    float _10671 = _10670 * _10662;\n    pud = _10671;\n    if (((_10665 <= 0.0f) && (_10668 <= 0.0f)) && (_10671 <= 0.0f))\n    {\n        return;\n    }\n    float3 _10686 = s.normal;\n    float _10690 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_10686).y);\n    float _10693 = s.metallic;\n    float _10695 = 1.0f - clamp(_10693, 0.0f, 1.0f);\n    float _10699 = 1.0f - _10690;\n    float _10700 = wet * _10699;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _10700) * _10695));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _10700);\n    float _10723 = (0.300000011920928955078125f * _10700) * _10695;\n    if (_10723 > s.clearcoat)\n    {\n        s.clearcoat = _10723;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _10736;\n    if (pud > 0.0f)\n    {\n        _10736 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _10736 = 0.0f;\n    }\n    if (_10736 > 0.0f)\n    {\n        float2 _10754 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _10754 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_10754 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _10787 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _10736) * _10699;\n        if (_10787 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _10787.xxx);\n            float _10802 = clamp(_844_fa_weather2.x, 0.0f, 1.0f);\n            if (_10802 > 0.0f)\n            {\n                float2 param_5 = _10754;\n                float param_6 = _10802;\n                float param_7 = fa_footprint;\n                float2 _10814 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_10814.x, 0.0f, _10814.y) * _10787);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _10787));\n            s.metallic *= (1.0f - _10787);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _10787);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _10787);\n            s.clearcoat = max(s.clearcoat, _10787);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_844_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_10690 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _10699;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _10690);\n    s.clearcoat *= _10699;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6435 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6443 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6446 = int(_6435);\n    int _6449 = int(_6443);\n    float _6459 = _6443 - float(_6449);\n    int _6514 = (_6446 * 9) + _6449;\n    int _6534 = ((_6446 + 1) * 9) + _6449;\n    return lerp(lerp(_6510[_6514], _6510[_6514 + 1], _6459), lerp(_6510[_6534], _6510[_6534 + 1], _6459), _6435 - float(_6446));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _13037 = false;\n    float _13038 = 1.0f;\n    float _13039 = 1.0f;\n    float _13040 = 1.0f;\n    float _13041 = 0.0f;\n    float _13042 = 0.0f;\n    float _13043 = 0.0f;\n    float _13044 = 0.0f;\n    float _13046 = 1.0f;\n    bool _13047 = false;\n    float3 _13048 = 0.0f.xxx;\n    float _13049 = 1.0f;\n    float _13050 = 1.0f;\n    float _13051 = 1.0f;\n    float _13052 = 0.0f;\n    float _13053 = 0.0f;\n    float3 _13054 = float3(1.0f, 0.0f, 0.0f);\n    float3 _13055 = float3(0.0f, 0.0f, 1.0f);\n    float _13056 = 1.0f;\n    float _13057 = 1.0f;\n    bool _13058 = false;\n    float _13059 = 0.0f;\n    float3 _13060 = float3(1.0f, 0.0f, 0.0f);\n    float _13061 = 0.0f;\n    float _13062 = 0.0f;\n    float3 _13063 = 1.0f.xxx;\n    float _13064 = 0.0f;\n    float _6593 = clamp(s.specular, 0.0f, 1.0f);\n    float _6597 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6602 = (_6593 != 1.0f) || (_6597 != 1.5f);\n    bool _6610;\n    if (!_6602)\n    {\n        _6610 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6610 = _6602;\n    }\n    if (_6610)\n    {\n        float _6618 = (_6597 - 1.0f) / (_6597 + 1.0f);\n        f0 = lerp(min((_6618 * _6618).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6593, s.albedo, metallic.xxx);\n        _13038 = lerp(_6593, 1.0f, metallic);\n        _13037 = true;\n    }\n    float _6645 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6645 > 0.0f)\n    {\n        float _6653 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _13041 = _6645;\n        _13042 = _6653;\n        float _6660 = _6653 * _6653;\n        _13043 = _6660;\n        _13044 = _6660 * _6660;\n        float _6672 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _13046 = _6672;\n        _13039 = 1.0f - (_6645 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6672, 0.0f, 1.0f), 5.0f))));\n        _13037 = true;\n    }\n    float3 _6691 = max(s.sheen_color, 0.0f.xxx);\n    float _6700 = max(_6691.x, max(_6691.y, _6691.z));\n    if (_6700 > 0.0f)\n    {\n        float _6708 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _13047 = true;\n        _13048 = _6691;\n        _13049 = _6708;\n        _13050 = _6708 * _6708;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6708;\n        float _6725 = fa_sheen_albedo(param, param_1);\n        _13052 = _6725;\n        _13051 = 1.0f - min(_6700 * _6725, 1.0f);\n        _13037 = true;\n    }\n    _13040 = _13039 * _13051;\n    float _6744 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6744 != 0.0f)\n    {\n        float3 _6759 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6759;\n        if (dot(_6759, _6759) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6771 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6771.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6771.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6771.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6775 = t;\n        float3 _6776 = normalize(_6775);\n        t = _6776;\n        float3 _6801 = normalize((_6776 * cos(s.anisotropy_rotation)) + ((cross(n, _6776) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _13054 = _6801;\n        _13055 = cross(n, _6801);\n        float _6811 = roughness * roughness;\n        float _6817 = lerp(_6811, 1.0f, _6744 * _6744);\n        bool _6819 = _6744 > 0.0f;\n        _13056 = _6819 ? _6817 : _6811;\n        _13057 = _6819 ? _6811 : _6817;\n        _13053 = _6744;\n        _13037 = true;\n    }\n    float _6836 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6836 > 0.0f)\n    {\n        float3 _6851 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6851;\n        if (dot(_6851, _6851) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6862 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6862.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6862.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6862.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6866 = t_1;\n        float3 _6867 = normalize(_6866);\n        t_1 = _6867;\n        float3 _6876 = cross(n, _6867) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _13060 = normalize((t_1 * s.hair_flow.x) + (_6876 * s.hair_flow.y));\n        }\n        else\n        {\n            _13060 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6876 * sin(s.anisotropy_rotation)));\n        }\n        _13058 = true;\n        _13059 = _6836;\n        _13061 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _13062 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _13063 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _13064 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6836;\n        _13037 = true;\n    }\n    FaLayers _13093 = { _13037, _13038, _13039, _13040, _13041, _13042, _13043, _13044, i.world_normal, _13046, _13047, _13048, _13049, _13050, _13051, _13052, _13053, _13054, _13055, _13056, _13057, _13058, _13059, _13060, _13061, _13062, _13063, _13064 };\n    return _13093;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5654_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5654_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_844_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5595 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5595;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_844_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6247 = (1.0f - _844_fa_rpa_tile.w) - _844_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6252 = _844_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6247 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6252)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _844_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6247;\n            }\n        }\n        else\n        {\n            amb = _844_fa_ambient.xyz * _6247;\n        }\n    }\n    bool _6302 = _844_fa_rpa_tile.w > 0.0f;\n    if (_6302)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _844_fa_rpa_tile.xy;\n            float param_4 = _844_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _844_fa_rpa_tile.w);\n        }\n    }\n    bool _6333 = _844_fa_rpb_tile.w > 0.0f;\n    if (_6333)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _844_fa_rpb_tile.xy;\n            float param_7 = _844_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _844_fa_rpb_tile.w);\n        }\n    }\n    if ((_6252 || _6302) || _6333)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5615 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5618 = _5615.x;\n    float _5620 = _5615.z;\n    float2 e = float2(_5618, _5620);\n    if (_5615.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5620)) * ((_5618 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5618)) * ((_5620 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _10902 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _10907 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _10912 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _10917 = fa_light_texel(param_3);\n    bool _10920 = _10917.z < 0.5f;\n    bool _10928;\n    if (!_10920)\n    {\n        _10928 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _10928 = _10920;\n    }\n    if (_10928)\n    {\n        return 0.0f.xxx;\n    }\n    float _10935 = max(_10902.w, 9.9999997473787516355514526367188e-05f);\n    float3 _10938 = _10907.xyz;\n    float3 _10942 = _10902.xyz;\n    float3 _10946 = (fa_world_pos - _10942) / _10935.xxx;\n    float3 _10955 = min(_10946 + 0.5f.xxx, (_10938 - 0.5f.xxx) - _10946);\n    float _10964 = min(_10955.x, min(_10955.y, _10955.z));\n    if (!(_10964 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _10979 = _10938 - 1.0f.xxx;\n    float3 _10980 = clamp(_10946, 0.0f.xxx, _10979);\n    float3 _10988 = min(floor(_10980), max(_10938 - 2.0f.xxx, 0.0f.xxx));\n    float3 _10992 = _10980 - _10988;\n    float3 _11003 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _10935));\n    int _11008 = int(_10912.y + 0.5f);\n    float _11013 = 0.3257350027561187744140625f * n.y;\n    float _11017 = 0.3257350027561187744140625f * n.z;\n    float _11021 = 0.3257350027561187744140625f * n.x;\n    float _11028 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _11035 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _11044 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _11051 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _11064 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _11071 = 8 + int(_10917.w);\n    float _11098;\n    float _11111;\n    float _11125;\n    for (int k = 0; k < _11071; k++)\n    {\n        float _11084 = float(k & 1);\n        float _11088 = float((k >> 1) & 1);\n        float _11092 = float((k >> 2) & 1);\n        if (_11084 > 0.5f)\n        {\n            _11098 = _10992.x;\n        }\n        else\n        {\n            _11098 = 1.0f - _10992.x;\n        }\n        if (_11088 > 0.5f)\n        {\n            _11111 = _10992.y;\n        }\n        else\n        {\n            _11111 = 1.0f - _10992.y;\n        }\n        if (_11092 > 0.5f)\n        {\n            _11125 = _10992.z;\n        }\n        else\n        {\n            _11125 = 1.0f - _10992.z;\n        }\n        float _11135 = (_11098 * _11111) * _11125;\n        if (!(_11135 > 0.0f))\n        {\n            continue;\n        }\n        float3 _11148 = min(_10988 + float3(_11084, _11088, _11092), _10979);\n        int _11168 = int(((_10912.x + _11148.x) + (_10907.x * (_11148.y + (_10907.y * _11148.z)))) + 0.5f);\n        float2 _11182 = float2(float(_11168 % _11008) * 10.0f, 1024.0f + (float(_11168 / _11008) * 11.0f));\n        float2 param_4 = _11182 + float2(9.5f, 10.5f);\n        float4 _11190 = fa_gi_fetch(param_4);\n        bool _11193 = _11190.y < 0.5f;\n        bool _11202;\n        if (!_11193)\n        {\n            _11202 = _11190.x > _10917.y;\n        }\n        else\n        {\n            _11202 = _11193;\n        }\n        if (_11202)\n        {\n            continue;\n        }\n        float3 _11214 = _11003 - (_10942 + (_11148 * _10935));\n        float _11217 = length(_11214);\n        float3 _11223 = _11214 / max(_11217, 9.9999997473787516355514526367188e-05f).xxx;\n        float _11233 = max(9.9999997473787516355514526367188e-05f, (dot(-_11223, n) + 1.0f) * 0.5f);\n        float w = _11135 * (_11233 * _11233);\n        float3 param_5 = _11223;\n        float2 param_6 = (_11182 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _11252 = fa_gi_fetch(param_6);\n        float _11259 = _11217 / max(_10912.z, 9.9999997473787516355514526367188e-05f);\n        float _11262 = _11252.x;\n        if (_11259 > _11262)\n        {\n            float _11275 = max(_11252.y - (_11262 * _11262), 0.0f);\n            float _11280 = _11259 - _11262;\n            float _11289 = _11275 / max(_11275 + (_11280 * _11280), 9.9999999600419720025001879548654e-13f);\n            w *= ((_11289 * _11289) * _11289);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _11182 + float2(0.5f, 10.5f);\n        float2 param_8 = _11182 + float2(1.5f, 10.5f);\n        float2 param_9 = _11182 + float2(2.5f, 10.5f);\n        float2 param_10 = _11182 + float2(3.5f, 10.5f);\n        float2 param_11 = _11182 + float2(4.5f, 10.5f);\n        float2 param_12 = _11182 + float2(5.5f, 10.5f);\n        float2 param_13 = _11182 + float2(6.5f, 10.5f);\n        float2 param_14 = _11182 + float2(7.5f, 10.5f);\n        float2 param_15 = _11182 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _11013)) + (fa_gi_fetch(param_9).xyz * _11017)) + (fa_gi_fetch(param_10).xyz * _11021)) + (fa_gi_fetch(param_11).xyz * _11028)) + (fa_gi_fetch(param_12).xyz * _11035)) + (fa_gi_fetch(param_13).xyz * _11044)) + (fa_gi_fetch(param_14).xyz * _11051)) + (fa_gi_fetch(param_15).xyz * _11064)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_10964 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _11413;\n    if (_844_fa_gi.z > 0.5f)\n    {\n        _11413 = _10917.x;\n    }\n    else\n    {\n        _11413 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_10912.w * _11413);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _11434 = _844_fa_stereo_px.x > 0.0f;\n    bool _11442;\n    if (_11434)\n    {\n        _11442 = gl_FragCoord.x >= _844_fa_stereo_px.x;\n    }\n    else\n    {\n        _11442 = _11434;\n    }\n    float4 _11443;\n    if (_11442)\n    {\n        _11443 = _844_fa_camera_pos_r;\n    }\n    else\n    {\n        _11443 = _844_fa_camera_pos;\n    }\n    float3 _11455 = normalize(_11443.xyz - fa_world_pos);\n    int _11460 = int(_844_fa_gi.x + 0.5f);\n    int _11465 = int(_844_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _11465) && (k < 8); k++)\n    {\n        int param = _11460 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _11455;\n        float3 _11490 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _11495 = param_3 * left;\n        acc += (_11490 * _11495);\n        left -= _11495;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_844_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _11524 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _11524;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_844_fa_gi_px.x > 0.5f)\n    {\n        float4 _11565 = float4(fa_world_pos, 1.0f);\n        float2 _11584 = float2(dot(_844_fa_ct_vpx, _11565), dot(_844_fa_ct_vpy, _11565)) / max(dot(_844_fa_ct_vpw, _11565), 9.9999997473787516355514526367188e-05f).xx;\n        float _11593;\n        if (_844_fa_ct_a.y > 0.5f)\n        {\n            _11593 = (_11584.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _11593 = 0.5f - (_11584.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_11584.x * 0.5f) + 0.5f, _11593) * _844_fa_ct_a.zw), int2(0, 0), int2(_844_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_844_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _844_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_844_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_844_fa_cl_info.x) + int(_844_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_844_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8423;\n    if (fa_lm.z > 0.5f)\n    {\n        _8423 = 0.0f;\n    }\n    else\n    {\n        _8423 = 1.0f - clamp(_844_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _8436 = _844_fa_gi_px.y > 0.5f;\n    if ((_8423 >= 1.0f) && (!_8436))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _8451 = fa_light_texel(param_1);\n    bool _8466;\n    if (_8436)\n    {\n        _8466 = (int(_8451.y + 0.5f) & (int(_844_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _8466 = _8436;\n    }\n    if (_8466)\n    {\n        return 0.0f;\n    }\n    bool _8471 = _8423 < 1.0f;\n    bool _8477;\n    if (_8471)\n    {\n        _8477 = _8451.w > 0.5f;\n    }\n    else\n    {\n        _8477 = _8471;\n    }\n    return _8477 ? _8423 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _8732 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _8738;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _8738 = normalize(_8732);\n    }\n    else\n    {\n        _8738 = normalize(_8732 - world_pos);\n    }\n    float3 _8753;\n    if (dot(gn, _8738) < 0.0f)\n    {\n        _8753 = -gn;\n    }\n    else\n    {\n        _8753 = gn;\n    }\n    return _8753;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _901_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _901_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1021 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1034 = (c - (ru * hx)) - p;\n        float3 _1040 = ru * (2.0f * hx);\n        float _1046 = max(dot(_1040, _1040), 9.9999999392252902907785028219223e-09f);\n        float _1050 = dot(_1034, _1040);\n        float t = clamp((-_1050) / _1046, 0.0f, 1.0f);\n        if (_1021)\n        {\n            float _1065 = dot(r, _1040);\n            float _1071 = _1046 - (_1065 * _1065);\n            if (abs(_1071) > (9.9999997473787516355514526367188e-06f * _1046))\n            {\n                t = clamp(((dot(r, _1034) * _1065) - _1050) / _1071, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1034) + (_1040 * t);\n    }\n    float3 q = p;\n    float _1103 = dot(r, axis);\n    bool _1111;\n    if (_1021)\n    {\n        _1111 = abs(_1103) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1111 = _1021;\n    }\n    if (_1111)\n    {\n        float _1121 = dot(c - p, axis) / _1103;\n        if (_1121 > 0.0f)\n        {\n            q = p + (r * _1121);\n        }\n    }\n    float3 _1134 = q - c;\n    float2 xy = float2(dot(_1134, ru), dot(_1134, uu));\n    if (shape > 0.5f)\n    {\n        float _1149 = length(xy);\n        if (_1149 > hx)\n        {\n            xy *= (hx / _1149);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _718 = abs(d);\n    float _720 = _718.x;\n    float _722 = _718.y;\n    bool _723 = _720 >= _722;\n    bool _731;\n    if (_723)\n    {\n        _731 = _720 >= _718.z;\n    }\n    else\n    {\n        _731 = _723;\n    }\n    int _732;\n    if (_731)\n    {\n        _732 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _746;\n        if (_722 >= _718.z)\n        {\n            _746 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _746 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _732 = _746;\n    }\n    return _732;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _940 = dot(d, right);\n    float _944 = dot(d, up);\n    float _955;\n    if (((_940 * _940) + (_944 * _944)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _955 = atan2(_944, _940) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _955 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_955 - floor(_955)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1187 = fa_light_base(param);\n    bool _1191 = _844_fa_ambient.w > 4.5f;\n    int param_1 = _1187;\n    float4 _1195 = fa_light_texel(param_1);\n    int param_2 = _1187 + 1;\n    float4 _1200 = fa_light_texel(param_2);\n    float _1203 = _1200.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1215 = _1191 && (_1203 > 2.5f);\n    fa_light_is_area = _1215;\n    bool _1217 = _1203 < 0.5f;\n    float3 l;\n    if (_1217)\n    {\n        l = normalize(_1195.xyz);\n        if (_1191)\n        {\n            int param_3 = _1187 + 6;\n            float4 _1231 = fa_light_texel(param_3);\n            if (_1231.z > 0.5f)\n            {\n                int param_4 = _1187 + 4;\n                float4 _1241 = fa_light_texel(param_4);\n                int param_5 = _1187 + 5;\n                float4 _1246 = fa_light_texel(param_5);\n                float2 param_6 = _1231.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1241.xyz) * _1241.w, (-dot(world_pos, _1246.xyz)) * _1246.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1276 = _1195.xyz;\n        float3 _1278 = _1276 - world_pos;\n        float3 to_light = _1278;\n        float _1281 = length(_1278);\n        float reach = _1281;\n        bool front = true;\n        if (_1215)\n        {\n            int param_8 = _1187 + 7;\n            reach = max(_1281 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1187 + 4;\n            float4 _1305 = fa_light_texel(param_9);\n            int param_10 = _1187 + 5;\n            float4 _1310 = fa_light_texel(param_10);\n            int param_11 = _1187 + 6;\n            float4 _1315 = fa_light_texel(param_11);\n            float _1316 = _1315.w;\n            int param_12 = _1187 + 2;\n            float3 _1323 = normalize(fa_light_texel(param_12).xyz);\n            bool _1325 = _1316 > 1.5f;\n            bool _1333;\n            if (!_1325)\n            {\n                _1333 = dot(_1323, to_light) < 0.0f;\n            }\n            else\n            {\n                _1333 = _1325;\n            }\n            front = _1333;\n            float3 r = 0.0f.xxx;\n            bool _1340 = _844_fa_stereo_px.x > 0.0f;\n            bool _1351;\n            if (_1340)\n            {\n                _1351 = gl_FragCoord.x >= _844_fa_stereo_px.x;\n            }\n            else\n            {\n                _1351 = _1340;\n            }\n            float4 _1352;\n            if (_1351)\n            {\n                _1352 = _844_fa_camera_pos_r;\n            }\n            else\n            {\n                _1352 = _844_fa_camera_pos;\n            }\n            float3 _1365 = _1352.xyz - world_pos;\n            bool _1369 = dot(n, n) > 0.5f;\n            bool _1377;\n            if (_1369)\n            {\n                _1377 = dot(_1365, _1365) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1377 = _1369;\n            }\n            if (_1377)\n            {\n                r = reflect(-normalize(_1365), normalize(n));\n            }\n            float3 param_13 = _1276;\n            float3 param_14 = _1323;\n            float3 param_15 = _1305.xyz;\n            float3 param_16 = _1310.xyz;\n            float param_17 = _1305.w;\n            float param_18 = _1310.w;\n            float param_19 = _1316;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1413 = length(to_light);\n        dist = _1413;\n        l = to_light / max(_1413, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1427 = reach / max(_1195.w, 0.001000000047497451305389404296875f);\n        float _1433 = clamp(1.0f - (_1427 * _1427), 0.0f, 1.0f);\n        float _1435;\n        if (front)\n        {\n            _1435 = _1433 * _1433;\n        }\n        else\n        {\n            _1435 = 0.0f;\n        }\n        atten = _1435;\n        bool _1446 = _1203 < 2.5f;\n        if ((_1203 > 1.5f) && _1446)\n        {\n            int param_22 = _1187 + 2;\n            float4 _1454 = fa_light_texel(param_22);\n            float _1464 = _1454.w;\n            int param_23 = _1187 + 3;\n            float4 _1469 = fa_light_texel(param_23);\n            float _1470 = _1469.x;\n            float cos_inner = _1470;\n            if (_1470 > 1.5f)\n            {\n                cos_inner = lerp(_1464, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1464, cos_inner, dot(-l, normalize(_1454.xyz)));\n        }\n        if (_1191 && (_1203 < 1.5f))\n        {\n            int param_24 = _1187 + 6;\n            float4 _1494 = fa_light_texel(param_24);\n            if (_1494.z > 0.5f)\n            {\n                float3 _1502 = -to_light;\n                int param_25 = _1187 + 4;\n                int param_26 = _1187 + 5;\n                float3 _1516 = fa_light_texel(param_25).xyz;\n                float3 _1520 = fa_light_texel(param_26).xyz;\n                float3 _1529 = float3(dot(_1502, _1516), dot(_1502, _1520), dot(_1502, cross(_1516, _1520)));\n                float3 param_27 = _1529;\n                int _1533 = fa_cube_face(param_27);\n                int param_28 = _1533;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1560 = float2(dot(_1529, cross(param_29, param_30)), dot(_1529, param_30)) / max(dot(_1529, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1564 = _1533 / 3;\n                float2 param_31 = _1494.xy + (float2(float(_1533 - (_1564 * 3)), float(_1564)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1560.x), 0.5f - (0.5f * _1560.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1187 + 7;\n            float4 _1594 = fa_light_texel(param_33);\n            if (_1594.z > 0.5f)\n            {\n                int param_34 = _1187 + 2;\n                int param_35 = _1187 + 4;\n                int param_36 = _1187 + 5;\n                float2 param_37 = _1594.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1191 && _1446)\n            {\n                int param_42 = _1187 + 6;\n                float4 _1641 = fa_light_texel(param_42);\n                int param_43 = _1187 + 7;\n                float4 _1646 = fa_light_texel(param_43);\n                bool _1649 = _1641.z > 0.5f;\n                bool _1656;\n                if (!_1649)\n                {\n                    _1656 = _1646.z > 0.5f;\n                }\n                else\n                {\n                    _1656 = _1649;\n                }\n                if (_1656)\n                {\n                    int param_44 = _1187 + 2;\n                    float4 _1663 = fa_light_texel(param_44);\n                    float3 _1667 = normalize(_1663.xyz);\n                    int param_45 = _1187 + 4;\n                    float4 _1672 = fa_light_texel(param_45);\n                    int param_46 = _1187 + 5;\n                    float4 _1677 = fa_light_texel(param_46);\n                    if (_1649)\n                    {\n                        float3 _1685 = -to_light;\n                        float _1692 = _1663.w;\n                        float _1708 = 0.5f / max(dot(_1685, _1667) * (sqrt(max(1.0f - (_1692 * _1692), 0.0f)) / max(_1692, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1641.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1685, _1672.xyz) * _1708), 0.5f - (dot(_1685, _1677.xyz) * _1708));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1646.z > 0.5f)\n                    {\n                        float2 param_49 = _1646.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1667;\n                        float3 param_52 = _1672.xyz;\n                        float3 param_53 = _1677.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _13025 = _1200.xyz * atten;\n    if (_1191)\n    {\n        _13025 *= fa_light_tint;\n    }\n    int _1777;\n    if (_1217)\n    {\n        _1777 = 0;\n    }\n    else\n    {\n        _1777 = ((_1203 > 1.5f) && (_1203 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _13036 = { l, _13025, atten, 1.0f, dist, _1777 };\n    return _13036;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2521;\n    if (i == 0)\n    {\n        _2521 = _2533_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2539;\n        if (i == 1)\n        {\n            _2539 = _2533_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2547;\n            if (i == 2)\n            {\n                _2547 = _2533_fa_shadow_split.z;\n            }\n            else\n            {\n                _2547 = _2533_fa_shadow_split.w;\n            }\n            _2539 = _2547;\n        }\n        _2521 = _2539;\n    }\n    return _2521;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2533_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2990 = fa_vsm_texel(param);\n    int _2993 = entry & 3;\n    float _2996;\n    if (_2993 == 0)\n    {\n        _2996 = _2990.x;\n    }\n    else\n    {\n        float _3004;\n        if (_2993 == 1)\n        {\n            _3004 = _2990.y;\n        }\n        else\n        {\n            float _3012;\n            if (_2993 == 2)\n            {\n                _3012 = _2990.z;\n            }\n            else\n            {\n                _3012 = _2990.w;\n            }\n            _3004 = _3012;\n        }\n        _2996 = _3004;\n    }\n    return _2996;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3039 = 0.125f * exp2(float(level));\n    float _3045 = exp2(float(got - level));\n    float _3068 = _3039 * _3045;\n    return float4(_2533_fa_vsm_win[got].xy + (floor((page + floor(((_2533_fa_vsm_win[level].xy - _2533_fa_vsm_win[got].xy) / _3039.xx) + 0.5f.xx)) / _3045.xx) * _3068), _3068, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3087 = 0.125f * exp2(float(level));\n    float2 _3096 = floor((at - _2533_fa_vsm_win[level].xy) / _3087.xx);\n    float _3098 = _3096.x;\n    bool _3099 = _3098 < 0.0f;\n    bool _3106;\n    if (!_3099)\n    {\n        _3106 = _3096.y < 0.0f;\n    }\n    else\n    {\n        _3106 = _3099;\n    }\n    bool _3113;\n    if (!_3106)\n    {\n        _3113 = _3098 >= 64.0f;\n    }\n    else\n    {\n        _3113 = _3106;\n    }\n    bool _3120;\n    if (!_3113)\n    {\n        _3120 = _3096.y >= 64.0f;\n    }\n    else\n    {\n        _3120 = _3113;\n    }\n    if (_3120)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3136 = (int2(_2533_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3096)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3136.y * 64) + _3136.x;\n    float _3148 = fa_vsm_entry(param, param_1);\n    if (_3148 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3160 = (int(_3148 + 0.5f) >> 14) & 15;\n    if (_3160 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3160;\n        float2 param_4 = _3096;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3148);\n    }\n    return float4(_2533_fa_vsm_win[level].xy + (_3096 * _3087), _3087, _3148);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3197 = int(found.w + 0.5f);\n    int _3205 = (_3197 & 16383) - 1;\n    int _3211 = int(_2533_fa_vsm_az.w + 0.5f);\n    float _3215 = found.z * 0.0078125f;\n    float _3220;\n    if (_2533_fa_shadow_bias.y > 0.0f)\n    {\n        _3220 = _2533_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3220 = found.z * 0.01171875f;\n    }\n    float _3233 = _3220 * b.z;\n    int _3259 = _3205 / _3211;\n    float2 _3270 = float2(float(_3205 - (_3259 * _3211)), float(_3259)) * 136.0f;\n    uv = ((_3270 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3233)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2533_fa_vsm_atlas.xy;\n    rect = float4((_3270 + 0.5f.xx) / _2533_fa_vsm_atlas.xy, (_3270 + 135.5f.xx) / _2533_fa_vsm_atlas.xy);\n    float _3304 = max(_2533_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3309;\n    if (_2533_fa_shadow_bias.x > 0.0f)\n    {\n        _3309 = _2533_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3309 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3233)) - _2533_fa_vsm_ax.w) * _2533_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3309 * (1.0f + (0.5f * b.w))) / _3304), _3215, _3304, ((_3215 * min(b.w, 3.0f)) * 0.5f) / _3304);\n    fa_vsm_fresh = float(_3197 >> 18);\n    return (_3197 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2837 = max(_2533_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2842 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2848 = sqrt(1.0f - (_2842 * _2842));\n    float _2856 = min(_2848 / max(_2842, 0.20000000298023223876953125f), 4.0f);\n    float _2861;\n    if (_2533_fa_shadow_bias.y > 0.0f)\n    {\n        _2861 = _2533_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2861 = 1.5f * _2533_fa_shadow_info[ci].x;\n    }\n    float4 _2886 = mul(float4(world + (n * (_2861 * _2848)), 1.0f), _2533_fa_shadow_mat[ci]);\n    rect = _2533_fa_shadow_rect[ci];\n    uv = _2886.xy;\n    z = 0.0f.xxxx;\n    float _2894 = _2886.x;\n    bool _2897 = _2894 < rect.x;\n    bool _2906;\n    if (!_2897)\n    {\n        _2906 = _2894 > rect.z;\n    }\n    else\n    {\n        _2906 = _2897;\n    }\n    bool _2915;\n    if (!_2906)\n    {\n        _2915 = _2886.y < rect.y;\n    }\n    else\n    {\n        _2915 = _2906;\n    }\n    bool _2924;\n    if (!_2915)\n    {\n        _2924 = _2886.y > rect.w;\n    }\n    else\n    {\n        _2924 = _2915;\n    }\n    bool _2931;\n    if (!_2924)\n    {\n        _2931 = _2886.z > 1.0f;\n    }\n    else\n    {\n        _2931 = _2924;\n    }\n    if (_2931)\n    {\n        return false;\n    }\n    float _2940;\n    if (_2533_fa_shadow_bias.x > 0.0f)\n    {\n        _2940 = _2533_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2940 = 1.5f * _2533_fa_shadow_info[ci].x;\n    }\n    z = float4(_2886.z - ((_2940 * (1.0f + (0.5f * _2856))) / _2837), _2533_fa_shadow_info[ci].x, _2837, ((_2533_fa_shadow_info[ci].x * min(_2856, 3.0f)) * 0.5f) / _2837);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2580 = fa_shadow_depth(param, param_1);\n    float _2584;\n    if (conv.x < 0.5f)\n    {\n        _2584 = _2580;\n    }\n    else\n    {\n        _2584 = (conv.y * conv.z) / (conv.z - (_2580 * (conv.z - conv.y)));\n    }\n    return _2584;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2482;\n    if (gl_FragCoord.x >= _844_fa_stereo_px.x)\n    {\n        _2482 = _844_fa_stereo_px.x;\n    }\n    else\n    {\n        _2482 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2482, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2630 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2636 = float2(cos(_2630), sin(_2630));\n    float2 dir = _2636;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2645;\n        if (k < 0.0f)\n        {\n            _2645 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2645 = k;\n        }\n        float _2668 = clamp((_2645 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2686 = sqrt((float(i) + 0.5f) * 0.0625f) * _2668;\n            float2 param_3 = uv + (dir * (_2533_fa_shadow_bias.zw * _2686));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2700 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2700 < (zr - (_2686 * plane)))\n            {\n                sum += _2700;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2728 = sum / cnt;\n        float _2738;\n        if (k < 0.0f)\n        {\n            _2738 = (-k) / max(_2728, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2738 = k;\n        }\n        fa_shadow_want = ((max(zr - _2728, 0.0f) * unit) * _2738) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2636;\n    }\n    float lit = 0.0f;\n    int _2772 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2772; i_1++)\n    {\n        float _2791 = sqrt((float(i_1) + 0.5f) / float(_2772)) * radius;\n        float2 param_7 = uv + (dir * (_2533_fa_shadow_bias.zw * _2791));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2791 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2772);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_844_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4293 = int(_2533_fa_shadow_cfg.x + 0.5f);\n    if (_4293 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4302 = _2533_fa_shadow_lcfg.y > 0.5f;\n    float _4312 = dot(world - _2533_fa_shadow_eye.xyz, _2533_fa_shadow_fwd.xyz);\n    float _4315;\n    if (_4302)\n    {\n        _4315 = _2533_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4293 - 1;\n        _4315 = fa_shadow_split_at(param);\n    }\n    if (_4312 > _4315)\n    {\n        return 1.0f;\n    }\n    int _4337 = int(_2533_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4302)\n    {\n        int _4354 = int(_2533_fa_vsm_sel.w + 0.5f);\n        float _4369 = log2(max(((_2533_fa_vsm_sel.x * _4312) + _2533_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2533_fa_vsm_sel.z;\n        int _4374 = clamp(int(floor(_4369)), 0, _4354);\n        own = _4374;\n        if (((_2533_fa_shadow_cfg.y > 0.0f) && (_4369 > 0.0f)) && (_4374 < _4354))\n        {\n            t = clamp((frac(_4369) - (1.0f - _2533_fa_shadow_cfg.y)) / _2533_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4399 = (_4337 == 2) && (own < _4354);\n        wide = _4399;\n        int _4401;\n        if (_4399)\n        {\n            _4401 = min((own + 2), _4354);\n        }\n        else\n        {\n            _4401 = own;\n        }\n        m = _4401;\n        end = _4354 + 1;\n        tries = _4354 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4417 = _4293 > 1;\n        bool _4424;\n        if (_4417)\n        {\n            _4424 = _4312 > _2533_fa_shadow_split.x;\n        }\n        else\n        {\n            _4424 = _4417;\n        }\n        if (_4424)\n        {\n            m = 1;\n        }\n        bool _4428 = _4293 > 2;\n        bool _4435;\n        if (_4428)\n        {\n            _4435 = _4312 > _2533_fa_shadow_split.y;\n        }\n        else\n        {\n            _4435 = _4428;\n        }\n        if (_4435)\n        {\n            m = 2;\n        }\n        bool _4439 = _4293 > 3;\n        bool _4446;\n        if (_4439)\n        {\n            _4446 = _4312 > _2533_fa_shadow_split.z;\n        }\n        else\n        {\n            _4446 = _4439;\n        }\n        if (_4446)\n        {\n            m = 3;\n        }\n        int _4450 = min(_4293, 4);\n        end = _4450;\n        tries = _4450;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4302)\n    {\n        pa = float4(dot(world, _2533_fa_vsm_ax.xyz), dot(world, _2533_fa_vsm_ay.xyz), dot(n, _2533_fa_vsm_ax.xyz), dot(n, _2533_fa_vsm_ay.xyz));\n        float _4486 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4492 = sqrt(1.0f - (_4486 * _4486));\n        pb = float4(dot(world, _2533_fa_vsm_az.xyz), dot(n, _2533_fa_vsm_az.xyz), _4492, min(_4492 / max(_4486, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4585;\n    int _4656;\n    float _4684;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4302)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4539 = fa_vsm_page_at(param_1, param_2);\n            float _4541 = _4539.w;\n            bool _4542 = _4541 >= 0.0f;\n            has = _4542;\n            none = (_4541 > (-1.5f)) && (!_4542);\n            if (_4542)\n            {\n                float4 param_3 = _4539;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4562 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4562;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4578 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4578;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4585 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4585 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4337;\n            float param_25 = _2533_fa_shadow_cfg.w;\n            float param_26 = _4585;\n            float _4627 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4627;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4656 = end;\n            }\n            else\n            {\n                _4656 = m + 1;\n            }\n            m = _4656;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4302)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2533_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4684 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4684 = _2533_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4703 = _2533_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4684, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4312 - (fa_shadow_split_at(param_29) - _4703)) / _4703, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4302)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4302)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4752 = max(_2533_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2533_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4312 - (_2533_fa_shadow_split.x - _4752)) / _4752, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4773;\n        if ((found + 1) < _4293)\n        {\n            _4773 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4773 = 1.0f;\n        }\n        s = lerp(s, _4773, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4945 = _844_fa_ct_b.y > 0.5f;\n    bool _4951;\n    if (_4945)\n    {\n        _4951 = _844_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4951 = _4945;\n    }\n    if (_4951)\n    {\n        float _4965 = dot(_844_fa_ct_fwd.xyz, fa_world_pos) + _844_fa_ct_fwd.w;\n        float4 _4973 = float4(fa_world_pos, 1.0f);\n        float _4979 = dot(_844_fa_ct_vpw, _4973);\n        if (_4979 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4998 = float2(dot(_844_fa_ct_vpx, _4973), dot(_844_fa_ct_vpy, _4973)) / _4979.xx;\n            float _5003 = (_4998.x * 0.5f) + 0.5f;\n            float _5007;\n            if (_844_fa_ct_a.y > 0.5f)\n            {\n                _5007 = (_4998.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5007 = 0.5f - (_4998.y * 0.5f);\n            }\n            bool _5023 = _5003 >= 0.0f;\n            bool _5029;\n            if (_5023)\n            {\n                _5029 = _5003 < 1.0f;\n            }\n            else\n            {\n                _5029 = _5023;\n            }\n            bool _5035;\n            if (_5029)\n            {\n                _5035 = _5007 >= 0.0f;\n            }\n            else\n            {\n                _5035 = _5029;\n            }\n            bool _5041;\n            if (_5035)\n            {\n                _5041 = _5007 < 1.0f;\n            }\n            else\n            {\n                _5041 = _5035;\n            }\n            if (_5041)\n            {\n                float4 _5066 = fa_screen_tex.Load(int3(clamp(int2(float2(_5003, _5007) * _844_fa_ct_a.zw), int2(0, 0), int2(_844_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _5069 = _5066.w > 0.5f;\n                bool _5085;\n                if (_5069)\n                {\n                    _5085 = abs(_4965 - _5066.x) <= (((0.00200000009499490261077880859375f * _4965) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5085 = _5069;\n                }\n                if (_5085)\n                {\n                    rt_hit = true;\n                    rt_vis = _5066.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5092 = !rt_hit;\n    bool _5099;\n    if (!_5092)\n    {\n        _5099 = _844_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5099 = _5092;\n    }\n    if (_5099)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5108 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5108;\n    }\n    if (rt_hit)\n    {\n        float _5115;\n        if (_844_fa_ct_b.z > 0.5f)\n        {\n            _5115 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5115 = rt_vis;\n        }\n        return _5115;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _5138 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _5141 = _5138.w > 0.5f;\n    bool _5151;\n    if (_5141)\n    {\n        _5151 = abs(d - _5138.x) <= tol;\n    }\n    else\n    {\n        _5151 = _5141;\n    }\n    if (_5151)\n    {\n        best = min(best, mod(floor(_5138.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3368 = int(face.y + 0.5f);\n    int _3379 = 32 >> _3368;\n    int _3382 = 32 >> ((want < _3368) ? _3368 : want);\n    int n = _3382;\n    float2 _3394 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3406 = int2(clamp(floor(_3394 * float(_3382)), 0.0f.xx, float(_3382 - 1).xx));\n    int2 page = _3406;\n    int _3424 = (((((_3379 * _3379) - (_3382 * _3382)) * 4) / 3) + (_3406.y * _3382)) + _3406.x;\n    int param = int(face.x + 0.5f) + (_3424 >> 2);\n    float4 _3434 = fa_light_texel(param);\n    int _3437 = _3424 & 3;\n    float _3441;\n    if (_3437 == 0)\n    {\n        _3441 = _3434.x;\n    }\n    else\n    {\n        float _3449;\n        if (_3437 == 1)\n        {\n            _3449 = _3434.y;\n        }\n        else\n        {\n            float _3457;\n            if (_3437 == 2)\n            {\n                _3457 = _3434.z;\n            }\n            else\n            {\n                _3457 = _3434.w;\n            }\n            _3449 = _3457;\n        }\n        _3441 = _3449;\n    }\n    if (_3441 < 0.5f)\n    {\n        return -1;\n    }\n    int _3476 = int(_3441 + 0.5f);\n    int _3480 = (_3476 >> 14) & 15;\n    int _3482 = 32 >> _3480;\n    n = _3482;\n    float _3485 = float(_3482);\n    page = int2(clamp(floor(_3394 * _3485), 0.0f.xx, float(_3482 - 1).xx));\n    int _3497 = (_3476 & 16383) - 1;\n    int _3502 = int(_2533_fa_vsm_az.w + 0.5f);\n    float _3513 = ((2.0f * face.z) * q.z) / (_3485 * 128.0f);\n    float _3518;\n    if (biases.y > 0.0f)\n    {\n        _3518 = biases.y;\n    }\n    else\n    {\n        _3518 = 1.5f * _3513;\n    }\n    float3 _3532 = q + (dq * _3518);\n    float _3540 = _3532.z;\n    int _3560 = _3497 / _3502;\n    float2 _3570 = float2(float(_3497 - (_3560 * _3502)), float(_3560)) * 136.0f;\n    uv = ((_3570 + 4.0f.xx) + clamp(((((_3532.xy / ((2.0f * face.z) * max(_3540, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2533_fa_vsm_atlas.xy;\n    rect = float4((_3570 + 0.5f.xx) / _2533_fa_vsm_atlas.xy, (_3570 + 135.5f.xx) / _2533_fa_vsm_atlas.xy);\n    float _3600;\n    if (biases.x > 0.0f)\n    {\n        _3600 = biases.x;\n    }\n    else\n    {\n        _3600 = 1.5f * _3513;\n    }\n    z = float4(_3540 - (_3600 * (1.0f + (0.5f * biases.z))), _3513, (_3513 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3476 >> 18);\n    return _3480;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3634 = _844_fa_pbr.z < 0.5f;\n    bool _3641;\n    if (!_3634)\n    {\n        _3641 = _2533_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3641 = _3634;\n    }\n    if (_3641)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2533_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3654 = fa_light_texel(param);\n    float _3655 = _3654.x;\n    if (_3655 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3664 = int(_3655 + 0.5f);\n    int param_1 = _3664;\n    float4 _3668 = fa_light_texel(param_1);\n    int param_2 = _3664 + 1;\n    float4 _3673 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3676 = _3668.y;\n    if (_3676 > 0.0f)\n    {\n        float _3693 = 1.0f - smoothstep(0.75f * _3676, _3676, length(world - _2533_fa_shadow_eye.xyz));\n        fade = _3693;\n        if (_3693 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3701 = _3668.x;\n    bool _3702 = _3701 > 2.5f;\n    int face = 0;\n    bool _3706 = _3701 > 3.5f;\n    bool _3718;\n    if (!_3706)\n    {\n        bool _3711 = !_3702;\n        bool _3717;\n        if (_3711)\n        {\n            _3717 = _3701 > 1.5f;\n        }\n        else\n        {\n            _3717 = _3711;\n        }\n        _3718 = _3717;\n    }\n    else\n    {\n        _3718 = _3706;\n    }\n    if (_3718)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3732 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3738 = sqrt(1.0f - (_3732 * _3732));\n    int _3743 = int(_3668.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3702)\n    {\n        int param_4 = _3664 + 2;\n        float4 _3762 = fa_light_texel(param_4);\n        int param_5 = (_3664 + 3) + face;\n        float4 _3769 = fa_light_texel(param_5);\n        if (_3769.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3780 = world - lpos;\n        float3 axis;\n        if (_3706)\n        {\n            int param_6 = face;\n            float3 param_7 = _3780;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3738;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3664 + 4;\n            float3 _3810 = fa_light_texel(param_12).xyz;\n            int param_13 = _3664 + 5;\n            float3 _3816 = fa_light_texel(param_13).xyz;\n            int param_14 = _3664 + 6;\n            float3 _3822 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3780, _3810), dot(_3780, _3816), dot(_3780, _3822));\n            float3 _3842 = float3(dot(n, _3810), dot(n, _3816), dot(n, _3822));\n            axis = _3842;\n            dq = _3842 * _3738;\n        }\n        planes = _3762.xy;\n        bool _3852 = q.z < _3762.x;\n        bool _3861;\n        if (!_3852)\n        {\n            _3861 = q.z > planes.y;\n        }\n        else\n        {\n            _3861 = _3852;\n        }\n        bool _3874;\n        if (!_3861)\n        {\n            _3874 = abs(q.x) > (_3762.w * q.z);\n        }\n        else\n        {\n            _3874 = _3861;\n        }\n        bool _3887;\n        if (!_3874)\n        {\n            _3887 = abs(q.y) > (_3762.w * q.z);\n        }\n        else\n        {\n            _3887 = _3874;\n        }\n        if (_3887)\n        {\n            return 1.0f;\n        }\n        float _3894 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3673.xy, min(sqrt(1.0f - (_3894 * _3894)) / max(abs(dot(n, _3780)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3769.xy, _3762.w, 0.0f);\n        int _3967 = clamp(int(floor(log2(max(max((_2533_fa_vsm_sel.x * dot(world - _2533_fa_shadow_eye.xyz, _2533_fa_shadow_fwd.xyz)) + _2533_fa_vsm_sel.y, 0.0f) / max(_3762.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3673.z)), int(_3769.z + 0.5f), 5);\n        own = _3967;\n        bool _3972 = (_3743 == 2) && (_3967 < 5);\n        wide = _3972;\n        tries = _3972 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3981 = (_3664 + 2) + (face * 6);\n        int param_15 = _3981;\n        int param_16 = _3981 + 1;\n        int param_17 = _3981 + 3;\n        float4 _3995 = fa_light_texel(param_17);\n        int param_18 = _3981 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3981 + 5;\n        float4 _4004 = fa_light_texel(param_19);\n        float _4016 = _4004.x * max(dot(_3995, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4033 = clamp(dot(n, _3995.xyz), -1.0f, 1.0f);\n        float _4052 = min(sqrt(1.0f - (_4033 * _4033)) / max(abs(dot(n, world - lpos)) / max(dot(_3995, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4055 = _3673.y;\n        float _4057;\n        if (_4055 > 0.0f)\n        {\n            _4057 = _4055;\n        }\n        else\n        {\n            _4057 = 1.5f * _4016;\n        }\n        float4 _4077 = float4(world + (n * (_4057 * _3738)), 1.0f);\n        float _4081 = dot(_3995, _4077);\n        if (_4081 < _4004.y)\n        {\n            return 1.0f;\n        }\n        float2 _4098 = float2(dot(fa_light_texel(param_15), _4077), dot(fa_light_texel(param_16), _4077)) / _4081.xx;\n        uv = _4098;\n        bool _4103 = _4098.x < rect.x;\n        bool _4112;\n        if (!_4103)\n        {\n            _4112 = uv.x > rect.z;\n        }\n        else\n        {\n            _4112 = _4103;\n        }\n        bool _4121;\n        if (!_4112)\n        {\n            _4121 = uv.y < rect.y;\n        }\n        else\n        {\n            _4121 = _4112;\n        }\n        bool _4130;\n        if (!_4121)\n        {\n            _4130 = uv.y > rect.w;\n        }\n        else\n        {\n            _4130 = _4121;\n        }\n        if (_4130)\n        {\n            return 1.0f;\n        }\n        float _4136 = _3673.x;\n        float _4138;\n        if (_4136 > 0.0f)\n        {\n            _4138 = _4136;\n        }\n        else\n        {\n            _4138 = 1.5f * _4016;\n        }\n        z = float4(_4081 - (_4138 * (1.0f + (0.5f * _4052))), _4016, (_4016 * min(_4052, 3.0f)) * 0.5f, 0.0f);\n        planes = _4004.yz;\n    }\n    float s = -1.0f;\n    int _4178;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4210;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3702)\n        {\n            if (wide)\n            {\n                _4178 = min((own + 2), 5);\n            }\n            else\n            {\n                _4178 = own;\n            }\n            int param_20 = _4178;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4199 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4199;\n            if (_4199 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4210 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4210 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3743;\n        float param_37 = _3668.w;\n        float param_38 = _4210;\n        float _4253 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4253 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4253;\n        if (_3702)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4273;\n    if (s < 0.0f)\n    {\n        _4273 = 1.0f;\n    }\n    else\n    {\n        _4273 = lerp(1.0f, s, fade);\n    }\n    return _4273;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _5171 = _844_fa_ct_b.w > 0.5f;\n    bool _5177;\n    if (_5171)\n    {\n        _5177 = _844_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5177 = _5171;\n    }\n    bool _5183;\n    if (_5177)\n    {\n        _5183 = _2533_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5183 = _5177;\n    }\n    if (_5183)\n    {\n        int param = (int(_2533_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5195 = fa_light_texel(param);\n        float _5196 = _5195.z;\n        if (_5196 > 0.5f)\n        {\n            traced = true;\n            float _5209 = dot(_844_fa_ct_fwd.xyz, world) + _844_fa_ct_fwd.w;\n            float _5215 = ((0.00200000009499490261077880859375f * _5209) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _5221 = float4(world, 1.0f);\n            float _5226 = dot(_844_fa_ct_vpw, _5221);\n            if (_5226 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5243 = float2(dot(_844_fa_ct_vpx, _5221), dot(_844_fa_ct_vpy, _5221)) / _5226.xx;\n                float _5248 = (_5243.x * 0.5f) + 0.5f;\n                float _5252;\n                if (_844_fa_ct_a.y > 0.5f)\n                {\n                    _5252 = (_5243.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5252 = 0.5f - (_5243.y * 0.5f);\n                }\n                bool _5268 = _5248 >= 0.0f;\n                bool _5274;\n                if (_5268)\n                {\n                    _5274 = _5248 < 1.0f;\n                }\n                else\n                {\n                    _5274 = _5268;\n                }\n                bool _5280;\n                if (_5274)\n                {\n                    _5280 = _5252 >= 0.0f;\n                }\n                else\n                {\n                    _5280 = _5274;\n                }\n                bool _5286;\n                if (_5280)\n                {\n                    _5286 = _5252 < 1.0f;\n                }\n                else\n                {\n                    _5286 = _5280;\n                }\n                if (_5286)\n                {\n                    int2 _5293 = int2(_844_fa_ct_a.zw);\n                    int2 _5304 = clamp(int2(float2(_5248, _5252) * _844_fa_ct_a.zw), int2(0, 0), _5293 - int2(1, 1));\n                    float _5308;\n                    if (_5196 < 1.5f)\n                    {\n                        _5308 = 1.0f;\n                    }\n                    else\n                    {\n                        _5308 = (_5196 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5323 = fa_screen_tex.Load(int3(_5304, 0));\n                    bool _5326 = _5323.w > 0.5f;\n                    bool _5336;\n                    if (_5326)\n                    {\n                        _5336 = abs(_5209 - _5323.x) <= _5215;\n                    }\n                    else\n                    {\n                        _5336 = _5326;\n                    }\n                    if (_5336)\n                    {\n                        best = mod(floor(_5323.z / _5308), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5304 + int2(-1, -1);\n                        int2 param_2 = _5293;\n                        float param_3 = _5209;\n                        float param_4 = _5215;\n                        float param_5 = _5308;\n                        float param_6 = best;\n                        float _5361 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5361;\n                        int2 param_7 = _5304 + int2(0, -1);\n                        int2 param_8 = _5293;\n                        float param_9 = _5209;\n                        float param_10 = _5215;\n                        float param_11 = _5308;\n                        float param_12 = _5361;\n                        float _5376 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5376;\n                        int2 param_13 = _5304 + int2(1, -1);\n                        int2 param_14 = _5293;\n                        float param_15 = _5209;\n                        float param_16 = _5215;\n                        float param_17 = _5308;\n                        float param_18 = _5376;\n                        float _5391 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5391;\n                        int2 param_19 = _5304 + int2(-1, 0);\n                        int2 param_20 = _5293;\n                        float param_21 = _5209;\n                        float param_22 = _5215;\n                        float param_23 = _5308;\n                        float param_24 = _5391;\n                        float _5406 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5406;\n                        int2 param_25 = _5304 + int2(1, 0);\n                        int2 param_26 = _5293;\n                        float param_27 = _5209;\n                        float param_28 = _5215;\n                        float param_29 = _5308;\n                        float param_30 = _5406;\n                        float _5421 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5421;\n                        int2 param_31 = _5304 + int2(-1, 1);\n                        int2 param_32 = _5293;\n                        float param_33 = _5209;\n                        float param_34 = _5215;\n                        float param_35 = _5308;\n                        float param_36 = _5421;\n                        float _5436 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5436;\n                        int2 param_37 = _5304 + int2(0, 1);\n                        int2 param_38 = _5293;\n                        float param_39 = _5209;\n                        float param_40 = _5215;\n                        float param_41 = _5308;\n                        float param_42 = _5436;\n                        float _5451 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5451;\n                        int2 param_43 = _5304 + int2(1, 1);\n                        int2 param_44 = _5293;\n                        float param_45 = _5209;\n                        float param_46 = _5215;\n                        float param_47 = _5308;\n                        float param_48 = _5451;\n                        float _5466 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5466;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5469 = !traced;\n    bool _5476;\n    if (!_5469)\n    {\n        _5476 = _844_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5476 = _5469;\n    }\n    if (_5476)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5489 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5489;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _7621 = _844_fa_ct_a.x < 0.5f;\n    bool _7628;\n    if (!_7621)\n    {\n        _7628 = _2533_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _7628 = _7621;\n    }\n    if (_7628)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2533_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _7641 = fa_light_texel(param);\n    float _7642 = _7641.y;\n    float len = _7642;\n    if (_7642 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _7652 = _844_fa_stereo_px.x > 0.0f;\n    bool _7660;\n    if (_7652)\n    {\n        _7660 = gl_FragCoord.x >= _844_fa_stereo_px.x;\n    }\n    else\n    {\n        _7660 = _7652;\n    }\n    float4 _7661;\n    if (_7660)\n    {\n        _7661 = _844_fa_camera_pos_r;\n    }\n    else\n    {\n        _7661 = _844_fa_camera_pos;\n    }\n    float _7672 = length(world - _7661.xyz);\n    float _7681 = 1.0f - smoothstep(0.5f * _844_fa_ct_b.x, _844_fa_ct_b.x, _7672);\n    if (_7681 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _7687 = len;\n    float _7690 = min(_7687, 0.89999997615814208984375f * dist);\n    len = _7690;\n    float _7695 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _7672);\n    float _7700 = _7695 + (0.5f * _7690);\n    float3 _7706 = world + (gn * _7695);\n    float _7708 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _7769;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7723 = (float(k) + _7708) * 0.083333335816860198974609375f;\n        float3 _7731 = _7706 + (l * (_7723 * len));\n        float4 _7737 = float4(_7731, 1.0f);\n        float _7742 = dot(_844_fa_ct_vpw, _7737);\n        if (_7742 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _7760 = float2(dot(_844_fa_ct_vpx, _7737), dot(_844_fa_ct_vpy, _7737)) / _7742.xx;\n        float _7764 = _7760.x * 0.5f;\n        float _7765 = _7764 + 0.5f;\n        if (_844_fa_ct_a.y > 0.5f)\n        {\n            _7769 = (_7760.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7769 = 0.5f - (_7760.y * 0.5f);\n        }\n        bool _7785 = _7765 < 0.0f;\n        bool _7792;\n        if (!_7785)\n        {\n            _7792 = _7765 >= 1.0f;\n        }\n        else\n        {\n            _7792 = _7785;\n        }\n        bool _7799;\n        if (!_7792)\n        {\n            _7799 = _7769 < 0.0f;\n        }\n        else\n        {\n            _7799 = _7792;\n        }\n        bool _7806;\n        if (!_7799)\n        {\n            _7806 = _7769 >= 1.0f;\n        }\n        else\n        {\n            _7806 = _7799;\n        }\n        if (_7806)\n        {\n            break;\n        }\n        float4 _7830 = fa_screen_tex.Load(int3(clamp(int2(float2(_7765, _7769) * _844_fa_ct_a.zw), int2(0, 0), int2(_844_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_7830.w < 0.5f)\n        {\n            continue;\n        }\n        float _7848 = (dot(_844_fa_ct_fwd.xyz, _7731) + _844_fa_ct_fwd.w) - _7830.x;\n        if ((_7848 > _7695) && (_7848 < _7700))\n        {\n            occ = max(occ, (1.0f - (_7723 * _7723)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_7765, 0.5f - _7764), min(_7769, 1.0f - _7769))));\n        }\n    }\n    return 1.0f - (occ * _7681);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _8544 = fa_baked_keep(param);\n    if (_8544 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _13106 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _13106;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8570 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _13108 = _8570.color;\n    float _13109 = _8570.attenuation;\n    float _13110 = _8570.shadow;\n    bool _8574 = shadow_always || fa_light_is_area;\n    bool _8581;\n    if (!_8574)\n    {\n        _8581 = _2533_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _8581 = _8574;\n    }\n    bool _8590;\n    if (!_8581)\n    {\n        _8590 = dot(seen, _8570.direction) > 0.0f;\n    }\n    else\n    {\n        _8590 = _8581;\n    }\n    bool _8599;\n    if (!_8590)\n    {\n        _8599 = dot(coat, _8570.direction) > 0.0f;\n    }\n    else\n    {\n        _8599 = _8590;\n    }\n    bool _8606;\n    if (_8599)\n    {\n        _8606 = _8570.type == 0;\n    }\n    else\n    {\n        _8606 = _8599;\n    }\n    if (_8606 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8570.direction;\n        float _8617 = fa_shadow_factor(param_5, param_6);\n        _13110 = _8617;\n        _13108 *= _8617;\n    }\n    else\n    {\n        bool _8632;\n        if (_8599)\n        {\n            _8632 = _8570.type != 0;\n        }\n        else\n        {\n            _8632 = _8599;\n        }\n        bool _8638;\n        if (_8632)\n        {\n            _8638 = _13109 > 0.0f;\n        }\n        else\n        {\n            _8638 = _8632;\n        }\n        if (_8638)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8570.direction;\n            float _8657 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _13110 = _8657;\n            _13108 *= _8657;\n        }\n    }\n    bool _8671;\n    if (_8599)\n    {\n        _8671 = _844_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _8671 = _8599;\n    }\n    bool _8677;\n    if (_8671)\n    {\n        _8677 = _13109 > 0.0f;\n    }\n    else\n    {\n        _8677 = _8671;\n    }\n    if (_8677)\n    {\n        float _8684;\n        if (_8570.type == 0)\n        {\n            _8684 = 1000000000.0f;\n        }\n        else\n        {\n            _8684 = _8570._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8570.direction;\n        float param_18 = _8684;\n        float _8702 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _13110 *= _8702;\n        _13108 *= _8702;\n    }\n    float _8715 = _13109;\n    float _8716 = _8715 * _8544;\n    _13109 = _8716;\n    float3 _8720 = _13108;\n    float3 _8721 = _8720 * _8544;\n    _13108 = _8721;\n    LightSample _13125 = { _8570.direction, _8721, _8716, _13110, _8570._distance, _8570.type };\n    return _13125;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _8792 = v - (n * dot(v, n));\n    float3 t = _8792;\n    float _8796 = dot(_8792, _8792);\n    float l2 = _8796;\n    if (_8796 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _8806;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _8806 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _8806 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _8806;\n        l2 = dot(_8806, _8806);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _9193;\n    if ((j == 0) || (j == 7))\n    {\n        _9193 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9203;\n        if ((j == 3) || (j == 4))\n        {\n            _9203 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9203 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9193 = _9203;\n    }\n    float _9224;\n    if ((j == 1) || (j == 2))\n    {\n        _9224 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9233;\n        if ((j == 5) || (j == 6))\n        {\n            _9233 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9233 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9224 = _9233;\n    }\n    return (pc + (ex * _9193)) + (ey * _9224);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _8841 = dot(a, a);\n    float _8845 = dot(b, b);\n    if ((_8841 < 1.0000000195414813782625560981111e-24f) || (_8845 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8859 = a * rsqrt(_8841);\n    float3 _8864 = b * rsqrt(_8845);\n    float _8868 = dot(_8859, _8864);\n    float _8871 = abs(_8868);\n    float g = (((((((((((0.0416471660137176513671875f * _8871) - 0.1924748718738555908203125f) * _8871) + 0.4179156124591827392578125f) * _8871) - 0.616057217121124267578125f) * _8871) + 0.777722418308258056640625f) * _8871) - 0.999542415142059326171875f) * _8871) + 1.570791721343994140625f;\n    if (_8868 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_8868 * _8868), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_8859, _8864) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _8928 = a.z > 0.0f;\n    bool _8932 = b.z > 0.0f;\n    if (_8928 && _8932)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8928 != _8932)\n        {\n            float3 _8967 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8967.z = 0.0f;\n            if (_8928)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _8967;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8967;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _8967;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8967;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _9016 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9042 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9068 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9094 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _9016;\n    float3 param_1 = _9042;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9042;\n    float3 param_7 = _9068;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9068;\n    float3 param_13 = _9094;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9094;\n    float3 param_19 = _9016;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _9262 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _9280;\n    for (int k = 0; k < (2 * _9262); k++)\n    {\n        bool _9277 = k >= _9262;\n        if (_9277)\n        {\n            _9280 = k - _9262;\n        }\n        else\n        {\n            _9280 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9262 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9326 = 2 * _9280;\n            int param_4 = _9326 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9326 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9326 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _9363 = _9277.xxxx;\n        float4 param_16 = float4(_9363.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _9363.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _9363.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _9363.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9374 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9277)\n        {\n            float2 _13434 = sum;\n            _13434.y = _13434.y + _9374;\n            sum = _13434;\n        }\n        else\n        {\n            float2 _13437 = sum;\n            _13437.x = _13437.x + _9374;\n            sum = _13437;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9398 = fa_light_base(param);\n    int param_1 = _9398;\n    int param_2 = _9398 + 1;\n    int param_3 = _9398 + 2;\n    int param_4 = _9398 + 4;\n    float4 _9420 = fa_light_texel(param_4);\n    int param_5 = _9398 + 5;\n    float4 _9425 = fa_light_texel(param_5);\n    int param_6 = _9398 + 6;\n    float4 _9430 = fa_light_texel(param_6);\n    float _9431 = _9430.w;\n    float3 _9436 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9438 = _9431 < 1.5f;\n    bool _9445;\n    if (_9438)\n    {\n        _9445 = dot(normalize(fa_light_texel(param_3).xyz), _9436) >= 0.0f;\n    }\n    else\n    {\n        _9445 = _9438;\n    }\n    if (_9445)\n    {\n        return 0.0f.xxx;\n    }\n    bool _9454 = (_9431 > 0.5f) && _9438;\n    float _9458 = _9454 ? 1.0539000034332275390625f : 1.0f;\n    float3 _9461 = _9420.xyz;\n    float _9463 = _9420.w;\n    float3 _9469 = _9425.xyz;\n    float _9471 = _9425.w;\n    float3 up = _9469 * (_9471 * _9458);\n    float _9477;\n    if (_9454)\n    {\n        _9477 = (3.1415927410125732421875f * _9463) * _9463;\n    }\n    else\n    {\n        _9477 = (4.0f * _9463) * _9471;\n    }\n    if (_9431 > 1.5f)\n    {\n        float3 _9503 = cross(_9461, -_9436);\n        float3 perp = _9503;\n        float _9507 = dot(_9503, _9503);\n        float3 _9510;\n        if (_9507 > 1.0000000133514319600180897396058e-10f)\n        {\n            _9510 = perp * rsqrt(_9507);\n        }\n        else\n        {\n            _9510 = _9469;\n        }\n        perp = _9510;\n        up = _9510 * _9471;\n    }\n    float _9531 = max(_9477, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _9541 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _9541;\n    float3 param_10 = n;\n    float3 param_11 = _9436;\n    float3 param_12 = _9541;\n    float3 param_13 = n;\n    float3 param_14 = _9461 * (_9463 * _9458);\n    float3 param_15 = _9541;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _9572 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _9572;\n    float2 param_21 = _9572 + float2(64.0f, 0.0f);\n    float4 _9582 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9431;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _9594 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9594.x) + (((f0 * _9582.x) + ((f90.xxx - f0) * _9582.y)) * _9594.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_9436, _9436)) + _9531) / _9531) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7232 = 1.0f / alpha;\n    return ((2.0f + _7232) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _7232)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _7267 = max(dot(L.nc, l), 0.0f);\n    float _7273 = max(dot(L.nc, h), 0.0f);\n    float _7282 = ((_7273 * _7273) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _7282) * _7282)) * (0.5f / max(lerp((2.0f * _7267) * L.coat_ndv, _7267 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _7267)) * _7267;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _9631;\n    if (L.sheen_on)\n    {\n        _9631 = L.sheen_scale;\n    }\n    else\n    {\n        _9631 = 1.0f;\n    }\n    float3 result = base * (L.keep * _9631);\n    float3 _9644 = normalize(l + v);\n    int param = li;\n    float3 _9655 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _9664 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _9644), 0.0f);\n        float param_3 = _9664;\n        float param_4 = ndv;\n        result += ((L.sheen * _9655) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _9664)) * _9664) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _9644;\n        float param_8 = max(dot(v, _9644), 0.0f);\n        result += (_9655 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7135 = tdh / at;\n    float _7139 = bdh / ab;\n    float _7151 = ((_7135 * _7135) + (_7139 * _7139)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _7151) * _7151);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _7335 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _7339 = max(_7335 * 0.25f, 1.0f);\n    float _7361 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7365 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _7361) * pow(sqrt(max(1.0f - (_7361 * _7361), 0.0f)), _7335)) * (_7335 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _7365) * pow(sqrt(max(1.0f - (_7365 * _7365), 0.0f)), _7339)) * (_7339 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7412 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _7425 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7491 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _7491) * _7491);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_7425 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7412);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7425;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_7425 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7412, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _7412));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6399 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6402 = _6399.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6402 * _6402, exp2((-9.27999973297119140625f) * ndv)) * _6402) + _6399.y)) + _6399.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5834 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5841 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5848 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5854 = dot(bx.xyz, d);\n    float _5858 = dot(by.xyz, d);\n    float _5862 = dot(bz.xyz, d);\n    float _5868;\n    if (_5854 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5868 = (1.0f - _5834) / _5854;\n    }\n    else\n    {\n        float _5882;\n        if (_5854 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5882 = ((-1.0f) - _5834) / _5854;\n        }\n        else\n        {\n            _5882 = 1000000015047466219876688855040.0f;\n        }\n        _5868 = _5882;\n    }\n    float tx = _5868;\n    float _5899;\n    if (_5858 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5899 = (1.0f - _5841) / _5858;\n    }\n    else\n    {\n        float _5912;\n        if (_5858 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5912 = ((-1.0f) - _5841) / _5858;\n        }\n        else\n        {\n            _5912 = 1000000015047466219876688855040.0f;\n        }\n        _5899 = _5912;\n    }\n    float ty = _5899;\n    float _5928;\n    if (_5862 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5928 = (1.0f - _5848) / _5862;\n    }\n    else\n    {\n        float _5941;\n        if (_5862 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5941 = ((-1.0f) - _5848) / _5862;\n        }\n        else\n        {\n            _5941 = 1000000015047466219876688855040.0f;\n        }\n        _5928 = _5941;\n    }\n    float _5953 = tx;\n    float _5956 = (_5953 > 0.0f) ? _5953 : 1000000015047466219876688855040.0f;\n    tx = _5956;\n    float _5957 = ty;\n    float _5960 = (_5957 > 0.0f) ? _5957 : 1000000015047466219876688855040.0f;\n    ty = _5960;\n    float _5970 = min(_5956, min(_5960, (_5928 > 0.0f) ? _5928 : 1000000015047466219876688855040.0f));\n    if (_5970 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _5986 = (fa_world_pos + (d * _5970)) - posw.xyz;\n    float3 _5991;\n    if (dot(_5986, _5986) > 1.0000000133514319600180897396058e-10f)\n    {\n        _5991 = normalize(_5986);\n    }\n    else\n    {\n        _5991 = d;\n    }\n    return _5991;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5667;\n    if (lv == 0)\n    {\n        _5667 = 0.0f;\n    }\n    else\n    {\n        _5667 = res + 2.0f;\n    }\n    float _5677;\n    if (lv == 0)\n    {\n        _5677 = 0.0f;\n    }\n    else\n    {\n        _5677 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5667, _5677)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5723;\n    if (res > 64.5f)\n    {\n        _5723 = 5.0f;\n    }\n    else\n    {\n        _5723 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5738 = clamp(rough, 0.0f, 1.0f) * (_5723 - 1.0f);\n    int _5745 = int(min(floor(_5738), _5723 - 2.0f));\n    float _5750 = _5738 - float(_5745);\n    float3 param = d;\n    float2 _5754 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5745;\n    float2 param_4 = _5754;\n    float3 _5764 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5750 < 0.00200000009499490261077880859375f)\n    {\n        return _5764;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5745 + 1;\n    float2 param_8 = _5754;\n    return lerp(_5764, fa_probe_level(param_5, param_6, param_7, param_8), _5750.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6017 = (1.0f - _844_fa_rpa_tile.w) - _844_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6021 = _6017 > 0.0005000000237487256526947021484375f;\n    bool _6027;\n    if (_6021)\n    {\n        _6027 = _844_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6027 = _6021;\n    }\n    if (_6027)\n    {\n        float _6033 = rough * rough;\n        float _6062 = 0.60000002384185791015625f * _6033;\n        outc = lerp(lerp(_844_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_844_fa_env_horizon.xyz, _844_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6033)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6062, 0.0500000007450580596923828125f + _6062, d.y).xxx), ((_844_fa_env_sky.xyz + _844_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6033 * 0.60000002384185791015625f).xxx) * _6017;\n    }\n    float4 _6126;\n    float4 _6147;\n    float4 _6161;\n    float4 _6175;\n    float4 _6189;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _844_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6017;\n        bool _6116;\n        if (_6021)\n        {\n            _6116 = _844_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6116 = _6021;\n        }\n        bool run = _6116;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6126 = _844_fa_rpa_tile;\n            }\n            else\n            {\n                _6126 = _844_fa_rpb_tile;\n            }\n            origin = _6126.xy;\n            res = _6126.z;\n            wgt = _6126.w;\n            run = _6126.w > 0.0f;\n            if (t == 1)\n            {\n                _6147 = _844_fa_rpa_pos;\n            }\n            else\n            {\n                _6147 = _844_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6161 = _844_fa_rpa_bx;\n            }\n            else\n            {\n                _6161 = _844_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6175 = _844_fa_rpa_by;\n            }\n            else\n            {\n                _6175 = _844_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6189 = _844_fa_rpa_bz;\n            }\n            else\n            {\n                _6189 = _844_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6147;\n                float4 param_2 = _6161;\n                float4 param_3 = _6175;\n                float4 param_4 = _6189;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _6955 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6955, _6955) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_6955), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _6983;\n            if (L.aniso >= 0.0f)\n            {\n                _6983 = L.b;\n            }\n            else\n            {\n                _6983 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_6983, v), _6983), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7014 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7014.x) + (L.f90.xxx * _7014.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7084 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7084.x) + _7084.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_844_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_844_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _7951 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _7955 = fa_xm_origin(param_1);\n    float2 _7961 = (uv * _7951) - 0.5f.xx;\n    float2 _7964 = frac(_7961);\n    float2 _7967 = floor(_7961);\n    float2 param_2 = _7951;\n    float2 param_3 = _7955;\n    float2 param_4 = _7967;\n    float2 param_5 = _7951;\n    float2 param_6 = _7955;\n    float2 param_7 = _7967 + float2(1.0f, 0.0f);\n    float2 param_8 = _7951;\n    float2 param_9 = _7955;\n    float2 param_10 = _7967 + float2(0.0f, 1.0f);\n    float2 param_11 = _7951;\n    float2 param_12 = _7955;\n    float2 param_13 = _7967 + 1.0f.xx;\n    float3 _8009 = _7964.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8009), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8009), _7964.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _8028 = max(_844_fa_tr_b.w - 1.0f, 0.0f);\n    float _8032 = clamp(lod, 0.0f, _8028);\n    int _8036 = int(floor(_8032));\n    int param = _8036;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _8046 = float(_8036);\n    float _8047 = _8032 - _8046;\n    bool _8049 = _8047 > 0.001000000047497451305389404296875f;\n    bool _8056;\n    if (_8049)\n    {\n        _8056 = _8046 < _8028;\n    }\n    else\n    {\n        _8056 = _8049;\n    }\n    if (_8056)\n    {\n        int param_2 = _8036 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _8047.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _8082 = fa_env_brdf(param, param_1);\n    float3 _8106 = ((1.0f.xxx - clamp((f0 * _8082.x) + (f90.xxx * _8082.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _8106;\n    float _8112 = max(s.thickness, 0.0f);\n    bool _8117 = _8112 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _8117)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _8112);\n    }\n    bool _8142 = _844_fa_tr_a.w > 1.5f;\n    bool _8148;\n    if (_8142)\n    {\n        _8148 = _844_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _8148 = _8142;\n    }\n    bool _8155;\n    if (!_8148)\n    {\n        _8155 = _844_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _8155 = _8148;\n    }\n    if (_8155)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _8170 = float4(fa_world_pos, 1.0f);\n    float _8175 = dot(_844_fa_ct_vpw, _8170);\n    float2 uv0 = 0.5f.xx;\n    if (_8175 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _8193 = float2(dot(_844_fa_ct_vpx, _8170), dot(_844_fa_ct_vpy, _8170)) / _8175.xx;\n        float _8201;\n        if (_844_fa_ct_a.y > 0.5f)\n        {\n            _8201 = (_8193.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8201 = 0.5f - (_8193.y * 0.5f);\n        }\n        uv0 = float2((_8193.x * 0.5f) + 0.5f, _8201);\n    }\n    if (_844_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _8222 = fa_xm_size(param_2);\n        float2 _8230 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _8222);\n        if (fa_screen_tex.Load(int3(int2(_8230), 0)).w > 0.5f)\n        {\n            int _8250 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8273 = abs(dx) > _8250;\n                    bool _8281;\n                    if (!_8273)\n                    {\n                        _8281 = abs(dy) > _8250;\n                    }\n                    else\n                    {\n                        _8281 = _8273;\n                    }\n                    if (_8281)\n                    {\n                        continue;\n                    }\n                    float4 _8302 = fa_screen_tex.Load(int3(int2(clamp(_8230 + float2(float(dx), float(dy)), 0.0f.xx, _8222 - 1.0f.xx)), 0));\n                    if (_8302.w > 0.5f)\n                    {\n                        acc += _8302.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _8106 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_8117)\n    {\n        float4 _8350 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _8112), 1.0f);\n        float _8355 = dot(_844_fa_ct_vpw, _8350);\n        uv = 0.5f.xx;\n        if (_8355 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _8372 = float2(dot(_844_fa_ct_vpx, _8350), dot(_844_fa_ct_vpy, _8350)) / _8355.xx;\n            float _8380;\n            if (_844_fa_ct_a.y > 0.5f)\n            {\n                _8380 = (_8372.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _8380 = 0.5f - (_8372.y * 0.5f);\n            }\n            uv = float2((_8372.x * 0.5f) + 0.5f, _8380);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_844_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2533_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2533_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4817 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4820;\n            if (_4817 == 0)\n            {\n                _4820 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4828;\n                if (_4817 == 1)\n                {\n                    _4828 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4836;\n                    if (_4817 == 2)\n                    {\n                        _4836 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4844;\n                        if (_4817 == 3)\n                        {\n                            _4844 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4854 = (_4817 == 4).xxx;\n                            _4844 = float3(_4854.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4854.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4854.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4836 = _4844;\n                    }\n                    _4828 = _4836;\n                }\n                _4820 = _4828;\n            }\n            paint = lerp(_4820, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4876 = int(_2533_fa_shadow_cfg.x + 0.5f);\n    float _4886 = dot(world - _2533_fa_shadow_eye.xyz, _2533_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4889 = _4876 > 0;\n    bool _4898;\n    if (_4889)\n    {\n        int param = _4876 - 1;\n        _4898 = _4886 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4898 = _4889;\n    }\n    if (_4898)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4902 = _4876 > 1;\n        bool _4909;\n        if (_4902)\n        {\n            _4909 = _4886 > _2533_fa_shadow_split.x;\n        }\n        else\n        {\n            _4909 = _4902;\n        }\n        if (_4909)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4913 = _4876 > 2;\n        bool _4920;\n        if (_4913)\n        {\n            _4920 = _4886 > _2533_fa_shadow_split.y;\n        }\n        else\n        {\n            _4920 = _4913;\n        }\n        if (_4920)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4924 = _4876 > 3;\n        bool _4931;\n        if (_4924)\n        {\n            _4931 = _4886 > _2533_fa_shadow_split.z;\n        }\n        else\n        {\n            _4931 = _4924;\n        }\n        if (_4931)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _9787 = int2(frag) & int2(3, 3);\n    int _9790 = _9787.x;\n    int _9793 = _9787.y;\n    int _9794 = _9793 & 1;\n    int _9807 = _9793 >> 1;\n    return (float((4 * ((2 * ((_9790 & 1) ^ _9794)) + _9794)) + ((2 * ((_9790 >> 1) ^ _9807)) + _9807)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _9830 = _844_fa_retro.z > 0.5f;\n    if (_9830)\n    {\n        float3 param = c;\n        float3 _9835 = fa_linear_to_srgb(param);\n        c = _9835;\n    }\n    float _9840 = exp2(_844_fa_retro.x) - 1.0f;\n    float _9845;\n    if (_844_fa_retro.y > 0.5f)\n    {\n        float _9855;\n        if (gl_FragCoord.x >= _844_fa_stereo_px.x)\n        {\n            _9855 = _844_fa_stereo_px.x;\n        }\n        else\n        {\n            _9855 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_9855, 0.0f);\n        _9845 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9845 = 0.5f;\n    }\n    c = floor((c * _9840) + _9845.xxx) / _9840.xxx;\n    if (_9830)\n    {\n        float3 param_2 = c;\n        float3 _9885 = fa_srgb_to_linear(param_2);\n        c = _9885;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _12629 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _12629 = -_12629;\n    }\n    float2 param = fa_uv;\n    float2 _11699 = fa_retro_uv(param);\n    float4 _12632 = fa_vertex_color;\n    bool _11707 = fa_vertex_color.w < (-0.5f);\n    if (_11707)\n    {\n        _12632 = 1.0f.xxxx;\n    }\n    bool _11715 = _844_fa_stereo_px.x > 0.0f;\n    bool _11723;\n    if (_11715)\n    {\n        _11723 = gl_FragCoord.x >= _844_fa_stereo_px.x;\n    }\n    else\n    {\n        _11723 = _11715;\n    }\n    float4 _11724;\n    if (_11723)\n    {\n        _11724 = _844_fa_camera_pos_r;\n    }\n    else\n    {\n        _11724 = _844_fa_camera_pos;\n    }\n    float3 _11736 = normalize(_11724.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _12642 = { fa_world_pos, _12629, fa_world_tangent, _11699, _12632, _11736, gl_FrontFacing };\n    SurfaceInput param_2 = _12642;\n    Surface _11744 = fa_standard_surface(param_2);\n    float3 _12660 = _11744.albedo;\n    float _12661 = _11744.alpha;\n    float3 _12662 = _11744.normal;\n    float _12663 = _11744.metallic;\n    float _12664 = _11744.roughness;\n    float _12665 = _11744.occlusion;\n    float3 _12666 = _11744.emission;\n    float _12667 = _11744.clearcoat;\n    float _12668 = _11744.clearcoat_roughness;\n    float3 _12669 = _11744.sheen_color;\n    float _12670 = _11744.sheen_roughness;\n    float _12671 = _11744.anisotropy;\n    float _12672 = _11744.anisotropy_rotation;\n    float _12673 = _11744.specular;\n    float _12674 = _11744.ior;\n    float3 _12675 = _11744.specular_color;\n    float _12676 = _11744.transmission;\n    float _12677 = _11744.thickness;\n    float3 _12678 = _11744.attenuation_color;\n    float _12679 = _11744.attenuation_distance;\n    float _12680 = _11744.hair;\n    float _12681 = _11744.hair_shift;\n    float _12682 = _11744.hair_secondary_shift;\n    float3 _12683 = _11744.hair_secondary_color;\n    float _12684 = _11744.hair_wrap;\n    float2 _12685 = _11744.hair_flow;\n    SurfaceInput _12650 = { fa_world_pos, _12629, fa_world_tangent, _11699, _12632, _11736, gl_FrontFacing };\n    SurfaceInput param_3 = _12650;\n    Surface param_4 = _11744;\n    surface(param_3, param_4);\n    _12660 = param_4.albedo;\n    _12661 = param_4.alpha;\n    _12662 = param_4.normal;\n    _12663 = param_4.metallic;\n    _12664 = param_4.roughness;\n    _12665 = param_4.occlusion;\n    _12666 = param_4.emission;\n    _12667 = param_4.clearcoat;\n    _12668 = param_4.clearcoat_roughness;\n    _12669 = param_4.sheen_color;\n    _12670 = param_4.sheen_roughness;\n    _12671 = param_4.anisotropy;\n    _12672 = param_4.anisotropy_rotation;\n    _12673 = param_4.specular;\n    _12674 = param_4.ior;\n    _12675 = param_4.specular_color;\n    _12676 = param_4.transmission;\n    _12677 = param_4.thickness;\n    _12678 = param_4.attenuation_color;\n    _12679 = param_4.attenuation_distance;\n    _12680 = param_4.hair;\n    _12681 = param_4.hair_shift;\n    _12682 = param_4.hair_secondary_shift;\n    _12683 = param_4.hair_secondary_color;\n    _12684 = param_4.hair_wrap;\n    _12685 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _12629;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _12660 = param_7;\n    _12662 = param_8;\n    if (_844_fa_emissive.w < 0.5f)\n    {\n        Surface _12791 = { _12660, _12661, _12662, _12663, _12664, _12665, _12666, _12667, _12668, _12669, _12670, _12671, _12672, _12673, _12674, _12675, _12676, _12677, _12678, _12679, _12680, _12681, _12682, _12683, _12684, _12685 };\n        Surface param_9 = _12791;\n        float3 param_10 = _12629;\n        fa_apply_weather(param_9, param_10);\n        _12660 = param_9.albedo;\n        _12661 = param_9.alpha;\n        _12662 = param_9.normal;\n        _12663 = param_9.metallic;\n        _12664 = param_9.roughness;\n        _12665 = param_9.occlusion;\n        _12666 = param_9.emission;\n        _12667 = param_9.clearcoat;\n        _12668 = param_9.clearcoat_roughness;\n        _12669 = param_9.sheen_color;\n        _12670 = param_9.sheen_roughness;\n        _12671 = param_9.anisotropy;\n        _12672 = param_9.anisotropy_rotation;\n        _12673 = param_9.specular;\n        _12674 = param_9.ior;\n        _12675 = param_9.specular_color;\n        _12676 = param_9.transmission;\n        _12677 = param_9.thickness;\n        _12678 = param_9.attenuation_color;\n        _12679 = param_9.attenuation_distance;\n        _12680 = param_9.hair;\n        _12681 = param_9.hair_shift;\n        _12682 = param_9.hair_secondary_shift;\n        _12683 = param_9.hair_secondary_color;\n        _12684 = param_9.hair_wrap;\n        _12685 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_11707)\n    {\n        float3 _11788;\n        if (_844_fa_retro.z > 0.5f)\n        {\n            float3 param_11 = fa_vertex_color.xyz;\n            float3 _11794 = fa_srgb_to_linear(param_11);\n            _11788 = _11794;\n        }\n        else\n        {\n            _11788 = fa_vertex_color.xyz;\n        }\n        result = _11788;\n    }\n    else\n    {\n        if (_844_fa_emissive.w > 0.5f)\n        {\n            result = _12660;\n        }\n        else\n        {\n            float3 _11814 = normalize(_12662);\n            float _11821 = clamp(_12663, 0.0f, 1.0f);\n            float _11825 = clamp(_12664, 0.0500000007450580596923828125f, 1.0f);\n            float _11829 = _11825 * _11825;\n            float _11833 = _11829 * _11829;\n            float _11838 = max(dot(_11814, _11736), 9.9999997473787516355514526367188e-05f);\n            float _11844 = 1.0f - _11821;\n            float _11845 = clamp(_12676, 0.0f, 1.0f) * _11844;\n            float3 _11854 = (_12660 * _11844) * (1.0f - _11845);\n            float3 _11861 = lerp(0.039999999105930328369140625f.xxx, _12660, _11821.xxx);\n            float3 f0 = _11861;\n            SurfaceInput _12658 = { fa_world_pos, _12629, fa_world_tangent, _11699, _12632, _11736, gl_FrontFacing };\n            SurfaceInput param_12 = _12658;\n            Surface _12844 = { _12660, _12661, _12662, _12663, _12664, _12665, _12666, _12667, _12668, _12669, _12670, _12671, _12672, _12673, _12674, _12675, _12676, _12677, _12678, _12679, _12680, _12681, _12682, _12683, _12684, _12685 };\n            Surface param_13 = _12844;\n            float3 param_14 = _11814;\n            float3 param_15 = _11736;\n            float param_16 = _11821;\n            float param_17 = _11825;\n            float3 param_18 = _11861;\n            FaLayers _11877 = fa_layers_setup(param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n            f0 = param_18;\n            float3 param_19 = _11814;\n            float3 lit = (fa_indirect_diffuse(param_19) * _11854) * _12665;\n            if (_11877.on)\n            {\n                lit *= _11877.base_scale;\n            }\n            int _11899 = fa_cl_ndir + fa_cl_local;\n            float3 _11952;\n            float _12023;\n            for (int ln = 0; ln < _11899; ln++)\n            {\n                int param_20 = ln;\n                int _11912 = fa_cl_light(param_20);\n                int param_21 = _11912;\n                if (fa_baked_keep(param_21) <= 0.0f)\n                {\n                    continue;\n                }\n                float3 sgn = _12629;\n                bool _11925 = _844_fa_leaf_a.x > 0.0f;\n                bool _11932;\n                if (_11925)\n                {\n                    int param_22 = _11912;\n                    _11932 = fa_light_type(param_22) < 2.5f;\n                }\n                else\n                {\n                    _11932 = _11925;\n                }\n                if (_11932)\n                {\n                    int param_23 = _11912;\n                    float3 param_24 = fa_world_pos;\n                    float3 param_25 = _12629;\n                    sgn = fa_leaf_shadow_normal(param_23, param_24, param_25);\n                }\n                bool _11951;\n                if (_11877.on)\n                {\n                    _11951 = _11877.coat > 0.0f;\n                }\n                else\n                {\n                    _11951 = _11877.on;\n                }\n                if (_11951)\n                {\n                    _11952 = _11877.nc;\n                }\n                else\n                {\n                    _11952 = _11814;\n                }\n                bool _11972;\n                if (!_11925)\n                {\n                    _11972 = _11877.on && _11877.hair_on;\n                }\n                else\n                {\n                    _11972 = _11925;\n                }\n                int param_26 = _11912;\n                float3 param_27 = fa_world_pos;\n                float3 param_28 = sgn;\n                float3 param_29 = _11814;\n                float3 param_30 = _11952;\n                bool param_31 = _11972;\n                LightSample _11987 = fa_light_shadowed(param_26, param_27, param_28, param_29, param_30, param_31);\n                float _11994 = dot(_11814, _11987.direction);\n                float _11995 = max(_11994, 0.0f);\n                float _12001 = _11987.attenuation * _11987.shadow;\n                float3 _12006 = normalize(_11987.direction + _11736);\n                float _12011 = max(dot(_11814, _12006), 0.0f);\n                float _12016 = max(dot(_11736, _12006), 0.0f);\n                if (fa_light_is_area)\n                {\n                    if (_11877.on)\n                    {\n                        _12023 = _11877.f90;\n                    }\n                    else\n                    {\n                        _12023 = 1.0f;\n                    }\n                    int param_32 = _11912;\n                    float3 param_33 = fa_world_pos;\n                    float3 param_34 = _11814;\n                    float3 param_35 = _11736;\n                    float3 param_36 = _11854;\n                    float3 param_37 = f0;\n                    float param_38 = _12023;\n                    float param_39 = _11825;\n                    float param_40 = _11838;\n                    float param_41 = _12001;\n                    float3 area = fa_area_shade(param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41);\n                    if (_11877.on)\n                    {\n                        FaLayers param_42 = _11877;\n                        float3 param_43 = area;\n                        int param_44 = _11912;\n                        float3 param_45 = _11814;\n                        float3 param_46 = _11736;\n                        float3 param_47 = _11987.direction;\n                        float param_48 = _11838;\n                        float param_49 = _12001;\n                        area = fa_area_layers(param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49);\n                    }\n                    lit += area;\n                }\n                else\n                {\n                    if (_11877.on)\n                    {\n                        FaLayers param_50 = _11877;\n                        float3 param_51 = _11854;\n                        float3 param_52 = f0;\n                        float3 param_53 = _11814;\n                        float3 param_54 = _11736;\n                        float3 param_55 = _11987.direction;\n                        float3 param_56 = _12006;\n                        float param_57 = _11995;\n                        float param_58 = _11838;\n                        float param_59 = _12011;\n                        float param_60 = _12016;\n                        float param_61 = _11829;\n                        float param_62 = _11833;\n                        int param_63 = _11912;\n                        lit += (fa_layers_light(param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62) * ((fa_light_rgb(param_63) * fa_light_tint) * _12001));\n                    }\n                    else\n                    {\n                        float _12125 = ((_12011 * _12011) * (_11833 - 1.0f)) + 1.0f;\n                        int param_64 = _11912;\n                        lit += (((_11854 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _12016, 5.0f))) * (((_11833 / ((3.1415927410125732421875f * _12125) * _12125)) * (0.5f / max(lerp((2.0f * _11995) * _11838, _11995 + _11838, _11829), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _11995))) * (fa_light_rgb(param_64) * fa_light_tint)) * (_11995 * _12001));\n                    }\n                }\n                if (_11925 && (!fa_light_is_area))\n                {\n                    float _12193 = clamp(-_11994, 0.0f, 1.0f);\n                    if (_12193 > 0.0f)\n                    {\n                        int param_65 = _11912;\n                        lit += (((_11854 * _844_fa_leaf_b.xyz) * (fa_light_rgb(param_65) * fa_light_tint)) * (((_12001 * _12193) * pow(clamp(dot(_11736, -_11987.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _844_fa_leaf_a.y)) * _844_fa_leaf_a.x));\n                    }\n                }\n            }\n            FaLayers param_66 = _11877;\n            float3 param_67 = _11814;\n            float3 param_68 = _11736;\n            float3 param_69 = f0;\n            float param_70 = _11825;\n            float param_71 = _12665;\n            lit += fa_layers_ibl(param_66, param_67, param_68, param_69, param_70, param_71);\n            if (_11845 > 0.0f)\n            {\n                float _12254;\n                if (_11877.on)\n                {\n                    _12254 = _11877.f90;\n                }\n                else\n                {\n                    _12254 = 1.0f;\n                }\n                float _12262;\n                if (_11877.on)\n                {\n                    _12262 = _11877.base_scale;\n                }\n                else\n                {\n                    _12262 = 1.0f;\n                }\n                Surface _12871 = { _12660, _12661, _12662, _12663, _12664, _12665, _12666, _12667, _12668, _12669, _12670, _12671, _12672, _12673, _12674, _12675, _12676, _12677, _12678, _12679, _12680, _12681, _12682, _12683, _12684, _12685 };\n                Surface param_72 = _12871;\n                float3 param_73 = _11814;\n                float3 param_74 = _11736;\n                float param_75 = _11825;\n                float3 param_76 = f0;\n                float param_77 = _12254;\n                float param_78 = _12262;\n                float param_79 = _11845;\n                float param_80 = fa_tr_blend;\n                float3 _12286 = fa_transmitted(param_72, param_73, param_74, param_75, param_76, param_77, param_78, param_79, param_80);\n                fa_tr_blend = param_80;\n                lit += _12286;\n            }\n            result = lit;\n        }\n    }\n    if (!_11707)\n    {\n        result += _12666;\n    }\n    float3 param_81 = result;\n    float3 param_82 = fa_world_pos;\n    result = fa_shadow_debug(param_81, param_82);\n    bool _12307 = _844_fa_fog.w > 0.0f;\n    bool _12314;\n    if (!_12307)\n    {\n        _12314 = _844_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _12314 = _12307;\n    }\n    if (_12314)\n    {\n        bool _12330;\n        if (_11715)\n        {\n            _12330 = gl_FragCoord.x >= _844_fa_stereo_px.x;\n        }\n        else\n        {\n            _12330 = _11715;\n        }\n        float4 _12331;\n        if (_12330)\n        {\n            _12331 = _844_fa_camera_pos_r;\n        }\n        else\n        {\n            _12331 = _844_fa_camera_pos;\n        }\n        float3 _12341 = fa_world_pos - _12331.xyz;\n        float _12347 = dot(_12341, _844_fa_fog_c.xyz);\n        bool _12351 = _844_fa_fog_c.w > 0.5f;\n        float _12352;\n        if (_12351)\n        {\n            _12352 = _12347;\n        }\n        else\n        {\n            _12352 = length(_12341);\n        }\n        float _12364 = _12352 - _844_fa_fog_b.x;\n        if (_12364 > 0.0f)\n        {\n            float _12373 = _844_fa_fog.w * _12364;\n            float tau = _12373 * _12373;\n            if (_844_fa_fog_b.y > 0.0f)\n            {\n                float _12389;\n                if (_12351)\n                {\n                    _12389 = fa_world_pos.y - (_844_fa_fog_c.y * _12347);\n                }\n                else\n                {\n                    bool _12409;\n                    if (_11715)\n                    {\n                        _12409 = gl_FragCoord.x >= _844_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _12409 = _11715;\n                    }\n                    float4 _12410;\n                    if (_12409)\n                    {\n                        _12410 = _844_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _12410 = _844_fa_camera_pos;\n                    }\n                    _12389 = _12410.y;\n                }\n                float _12429 = lerp(_12389, fa_world_pos.y, clamp(_844_fa_fog_b.x / _12352, 0.0f, 1.0f));\n                float _12433 = fa_world_pos.y - _12429;\n                float _12438 = _12429 - _844_fa_fog_b.z;\n                float _12443 = fa_world_pos.y - _844_fa_fog_b.z;\n                bool _12446 = _12438 <= 0.0f;\n                bool _12447 = !_12446;\n                bool _12453;\n                if (_12447)\n                {\n                    _12453 = _844_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12453 = _12446;\n                }\n                float _12454;\n                if (_12453)\n                {\n                    _12454 = _844_fa_fog_b.y;\n                }\n                else\n                {\n                    _12454 = _844_fa_fog_b.y * exp(-min(_844_fa_fog_b.w * _12438, 80.0f));\n                }\n                bool _12481;\n                if (_12447)\n                {\n                    _12481 = _844_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12481 = _12446;\n                }\n                float _12482;\n                if (_12481)\n                {\n                    _12482 = _844_fa_fog_b.y * _12438;\n                }\n                else\n                {\n                    _12482 = (_844_fa_fog_b.y * (1.0f - exp(-min(_844_fa_fog_b.w * _12438, 80.0f)))) / _844_fa_fog_b.w;\n                }\n                bool _12507 = _12443 <= 0.0f;\n                bool _12514;\n                if (!_12507)\n                {\n                    _12514 = _844_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12514 = _12507;\n                }\n                float _12515;\n                if (_12514)\n                {\n                    _12515 = _844_fa_fog_b.y * _12443;\n                }\n                else\n                {\n                    _12515 = (_844_fa_fog_b.y * (1.0f - exp(-min(_844_fa_fog_b.w * _12443, 80.0f)))) / _844_fa_fog_b.w;\n                }\n                float _12542;\n                if (abs(_12433) < 0.001000000047497451305389404296875f)\n                {\n                    _12542 = _12454;\n                }\n                else\n                {\n                    _12542 = (_12515 - _12482) / _12433;\n                }\n                tau += (_12364 * max(_12542, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_844_fa_retro.w > 0.5f)\n            {\n                f = clamp((_12352 - _844_fa_retro_b.x) / max(_844_fa_retro_b.y - _844_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _844_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _12595 = 1.0f - fa_tr_blend;\n        result /= _12595.xxx;\n        _12661 *= _12595;\n    }\n    if (_844_fa_retro.x > 0.0f)\n    {\n        float3 param_83 = result;\n        float3 _12612 = fa_retro_depth(param_83);\n        result = _12612;\n    }\n    fa_frag_color = float4(result, _12661);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_844",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2533",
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
            "inst_name": "_844",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2533",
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
            "inst_name": "_844",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2533",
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
            "inst_name": "_844",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2533",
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
