{
  "format": "factoria.shader/1",
  "engine": "0.85.0",
  "template": "e7ab4f46ee1961c80b76735e18c54c746e01f917723be2f71980bbecd0f6cfa0",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _5468[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _742_fa_camera_pos : packoffset(c0);\n    float4 _742_fa_ambient : packoffset(c1);\n    float4 _742_fa_base_color : packoffset(c2);\n    float4 _742_fa_emissive : packoffset(c3);\n    float4 _742_fa_model_emissive : packoffset(c4);\n    float4 _742_fa_pbr : packoffset(c5);\n    float4 _742_fa_maps : packoffset(c6);\n    float4 _742_fa_fog : packoffset(c7);\n    float4 _742_fa_fog_b : packoffset(c8);\n    float4 _742_fa_fog_c : packoffset(c9);\n    float4 _742_fa_counts : packoffset(c10);\n    float4 _742_fa_env_sky : packoffset(c11);\n    float4 _742_fa_env_horizon : packoffset(c12);\n    float4 _742_fa_time : packoffset(c13);\n    float4 _742_fa_cl_vpx : packoffset(c14);\n    float4 _742_fa_cl_vpy : packoffset(c15);\n    float4 _742_fa_cl_vpw : packoffset(c16);\n    float4 _742_fa_cl_fwd : packoffset(c17);\n    float4 _742_fa_cl_grid : packoffset(c18);\n    float4 _742_fa_cl_info : packoffset(c19);\n    float4 _742_fa_layers_a : packoffset(c20);\n    float4 _742_fa_layers_b : packoffset(c21);\n    float4 _742_fa_layers_c : packoffset(c22);\n    float4 _742_fa_layers_d : packoffset(c23);\n    float4 _742_fa_ct_a : packoffset(c24);\n    float4 _742_fa_ct_b : packoffset(c25);\n    float4 _742_fa_ct_vpx : packoffset(c26);\n    float4 _742_fa_ct_vpy : packoffset(c27);\n    float4 _742_fa_ct_vpw : packoffset(c28);\n    float4 _742_fa_ct_fwd : packoffset(c29);\n    float4 _742_fa_tr_a : packoffset(c30);\n    float4 _742_fa_tr_b : packoffset(c31);\n    float4 _742_fa_probe_sh[9] : packoffset(c32);\n    float4 _742_fa_atlas : packoffset(c41);\n    float4 _742_fa_rpa_tile : packoffset(c42);\n    float4 _742_fa_rpa_pos : packoffset(c43);\n    float4 _742_fa_rpa_bx : packoffset(c44);\n    float4 _742_fa_rpa_by : packoffset(c45);\n    float4 _742_fa_rpa_bz : packoffset(c46);\n    float4 _742_fa_rpb_tile : packoffset(c47);\n    float4 _742_fa_rpb_pos : packoffset(c48);\n    float4 _742_fa_rpb_bx : packoffset(c49);\n    float4 _742_fa_rpb_by : packoffset(c50);\n    float4 _742_fa_rpb_bz : packoffset(c51);\n    float4 _742_fa_gi : packoffset(c52);\n    float4 _742_fa_gi_px : packoffset(c53);\n    float4 _742_fa_retro : packoffset(c54);\n    float4 _742_fa_retro_b : packoffset(c55);\n    float4 _742_fa_layers_e : packoffset(c56);\n    float4 _742_fa_layers_f : packoffset(c57);\n    float4 _742_fa_leaf_a : packoffset(c58);\n    float4 _742_fa_leaf_b : packoffset(c59);\n    float4 _742_fa_weather : packoffset(c60);\n    float4 _742_fa_weather2 : packoffset(c61);\n    float4 _742_fa_weather3 : packoffset(c62);\n    float4 _742_fa_weather4 : packoffset(c63);\n    float4 _742_fa_camera_pos_r : packoffset(c64);\n    float4 _742_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2436_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2436_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2436_fa_shadow_info[4] : packoffset(c20);\n    float4 _2436_fa_shadow_split : packoffset(c24);\n    float4 _2436_fa_shadow_cfg : packoffset(c25);\n    float4 _2436_fa_shadow_bias : packoffset(c26);\n    float4 _2436_fa_shadow_eye : packoffset(c27);\n    float4 _2436_fa_shadow_fwd : packoffset(c28);\n    float4 _2436_fa_shadow_lcfg : packoffset(c29);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_water_see;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8682;\n    if (_742_fa_retro_b.z > 0.5f)\n    {\n        _8682 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8682 = uv;\n    }\n    return _8682;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1700 = _742_fa_cl_info.x < 0.0f;\n    bool _1707;\n    if (!_1700)\n    {\n        _1707 = _742_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1707 = _1700;\n    }\n    bool _1715;\n    if (!_1707)\n    {\n        _1715 = _742_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1715 = _1707;\n    }\n    bool _1722;\n    if (!_1715)\n    {\n        _1722 = _742_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1722 = _1715;\n    }\n    bool _1729;\n    if (!_1722)\n    {\n        _1729 = _742_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1729 = _1722;\n    }\n    if (_1729)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1739 = float4(world_pos, 1.0f);\n    float _1745 = dot(_742_fa_cl_vpw, _1739);\n    if (!(_1745 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1767 = float2(dot(_742_fa_cl_vpx, _1739), dot(_742_fa_cl_vpy, _1739)) / _1745.xx;\n    int _1771 = int(_742_fa_cl_grid.x);\n    int _1775 = int(_742_fa_cl_grid.y);\n    int param = (int(_742_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_742_fa_cl_fwd.xyz, world_pos) + _742_fa_cl_fwd.w, _742_fa_cl_grid.w) / _742_fa_cl_grid.w) * _742_fa_cl_grid.z)), 0, int(_742_fa_cl_info.y) - 1) * _1775) + clamp(int(floor(((_1767.y * 0.5f) + 0.5f) * _742_fa_cl_grid.y)), 0, _1775 - 1)) * _1771)) + clamp(int(floor(((_1767.x * 0.5f) + 0.5f) * _742_fa_cl_grid.x)), 0, _1771 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1851 = fa_cluster_texel(param);\n    return int2(int(_1851.x), int(_1851.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _7435 = dot(_742_fa_ct_fwd.xyz, world_pos) + _742_fa_ct_fwd.w;\n    float _7438 = fwidth(_7435);\n    bool _7441 = _742_fa_ct_b.y > 0.5f;\n    bool _7448;\n    if (!_7441)\n    {\n        _7448 = _742_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7448 = _7441;\n    }\n    if (_7448)\n    {\n        fa_rt_slope = min(1.5f * _7438, 0.100000001490116119384765625f * _7435);\n    }\n    fa_cl_ndir = int(_742_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7463 = fa_cluster_lookup(param);\n    fa_cl_slot = _7463.x;\n    fa_cl_local = _7463.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8666 = fa_linear_to_srgb(param);\n        c = _8666;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8674 = fa_srgb_to_linear(param_1);\n            c = _8674;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _626;\n    if (i.front_facing)\n    {\n        _626 = i.world_normal;\n    }\n    else\n    {\n        _626 = -i.world_normal;\n    }\n    float3 _650 = normalize(i.world_tangent.xyz - (_626 * dot(_626, i.world_tangent.xyz)));\n    float3 _677 = normalize(((_650 * m.x) + ((cross(_626, _650) * i.world_tangent.w) * m.y)) + (_626 * m.z));\n    float3 _680;\n    if (i.front_facing)\n    {\n        _680 = _677;\n    }\n    else\n    {\n        _680 = -_677;\n    }\n    return _680;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _742_fa_env_horizon.w);\n    float param = _742_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8828 = fa_tex_fix(param_2, param_3);\n    float4 _12338 = base_t;\n    _12338.x = _8828.x;\n    _12338.y = _8828.y;\n    _12338.z = _8828.z;\n    base_t = _12338;\n    float4 _8842 = (_12338 * _742_fa_base_color) * i.vertex_color;\n    float3 _12052 = i.world_normal;\n    float2 _12075 = 0.0f.xx;\n    if (_742_fa_maps.z > 0.5f)\n    {\n        float param_4 = _742_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _742_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8877 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8877 * 2.0f) - 1.0f.xxx;\n        bool _8884 = _742_fa_layers_f.w > 0.5f;\n        bool _8891;\n        if (_8884)\n        {\n            _8891 = _742_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8891 = _8884;\n        }\n        if (_8891)\n        {\n            _12075 = m.xy;\n        }\n        else\n        {\n            float3 _8900 = m;\n            float2 _8902 = _8900.xy * _742_fa_maps.x;\n            float3 _12346 = _8900;\n            _12346.x = _8902.x;\n            _12346.y = _8902.y;\n            m = _12346;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _12346;\n            _12052 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _742_fa_env_horizon.w);\n    float param_10 = _742_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8932 = fa_tex_fix(param_12, param_13);\n    float4 _12349 = mrt;\n    _12349.x = _8932.x;\n    _12349.y = _8932.y;\n    _12349.z = _8932.z;\n    mrt = _12349;\n    float4 _8962 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _742_fa_env_horizon.w);\n    float param_14 = _742_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _8962.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8973 = fa_tex_fix(param_16, param_17);\n    float param_18 = _742_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _742_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _9005 = fa_tex_fix(param_20, param_21);\n    float _12057 = _742_fa_layers_a.x;\n    float _12058 = _742_fa_layers_a.y;\n    float _12061 = _742_fa_layers_a.z;\n    float _12060 = _742_fa_layers_b.w;\n    float _12063 = _742_fa_layers_c.x;\n    if (_742_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_742_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _12057 *= _8973.y;\n            _12058 *= _8973.z;\n            _12060 *= _8962.w;\n        }\n        if (_742_fa_layers_c.z > 1.5f)\n        {\n            _12061 *= mrt.x;\n            _12063 *= mrt.w;\n        }\n    }\n    Surface _12102 = { _8842.xyz, _8842.w, _12052, clamp(_742_fa_pbr.x * _8932.z, 0.0f, 1.0f), clamp(_742_fa_pbr.y * _8932.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_742_fa_maps.y * (_8973.x - 1.0f)), _742_fa_emissive.xyz + (_742_fa_model_emissive.xyz * _9005), _12057, _12058, _742_fa_layers_b.xyz, _12060, _12061, _742_fa_layers_a.w, _12063, _742_fa_layers_c.y, _742_fa_layers_d.xyz, _742_fa_tr_a.x, _742_fa_tr_a.y, _742_fa_tr_b.xyz, _742_fa_tr_a.z, _742_fa_layers_e.x, _742_fa_layers_e.y, _742_fa_layers_e.z, _742_fa_layers_f.xyz, _742_fa_layers_e.w, _12075 };\n    return _12102;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1931 = rect.zw - rect.xy;\n    float2 _1935 = _1931 * atlas;\n    float2 _1939 = ddx * _1935;\n    float2 _1943 = ddy * _1935;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1931), clamp(0.5f * log2(max(max(dot(_1939, _1939), dot(_1943, _1943)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1976 = _742_fa_counts.y < 0.5f;\n    bool _1983;\n    if (!_1976)\n    {\n        _1983 = _742_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1983 = _1976;\n    }\n    if (_1983)\n    {\n        return;\n    }\n    float3 _1989 = ddx(world_pos);\n    float3 _1992 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1996 = fa_cluster_texel(param);\n    int _2000 = int(_1996.w);\n    if (_2000 < 1)\n    {\n        return;\n    }\n    int _2010 = int(_742_fa_counts.y + 0.5f);\n    int param_1 = _2010;\n    float4 _2014 = fa_light_texel(param_1);\n    float2 _2017 = _2014.yz;\n    int _2021 = int(_2014.w);\n    int param_2 = _2010 + 1;\n    float4 _2026 = fa_light_texel(param_2);\n    float _2027 = _2026.x;\n    int _2033 = int(_742_fa_counts.w + 0.5f) - 1;\n    int _2037 = int(_1996.z);\n    float3 _2302;\n    for (int k = 0; k < _2000; k++)\n    {\n        int _2050 = _2037 + k;\n        int param_3 = _2021 + (_2050 >> 2);\n        int _2067 = (_2010 + 2) + (int(fa_light_texel(param_3)[_2050 & 3]) * 7);\n        int param_4 = _2067 + 6;\n        float4 _2072 = fa_light_texel(param_4);\n        if (((int(_2072.w + 0.5f) >> _2033) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2067;\n        float4 _2087 = fa_light_texel(param_5);\n        int param_6 = _2067 + 1;\n        float4 _2092 = fa_light_texel(param_6);\n        int param_7 = _2067 + 2;\n        float4 _2097 = fa_light_texel(param_7);\n        float3 _2100 = _2087.xyz;\n        float _2105 = dot(_2100, world_pos) + _2087.w;\n        float3 _2107 = _2092.xyz;\n        float _2112 = dot(_2107, world_pos) + _2092.w;\n        float3 _2114 = _2097.xyz;\n        float _2119 = dot(_2114, world_pos) + _2097.w;\n        bool _2124 = abs(_2105) > 0.5f;\n        bool _2132;\n        if (!_2124)\n        {\n            _2132 = abs(_2112) > 0.5f;\n        }\n        else\n        {\n            _2132 = _2124;\n        }\n        bool _2140;\n        if (!_2132)\n        {\n            _2140 = abs(_2119) > 0.5f;\n        }\n        else\n        {\n            _2140 = _2132;\n        }\n        if (_2140)\n        {\n            continue;\n        }\n        float _2155 = clamp(dot(geo_normal, normalize(_2114)) * _2072.z, 0.0f, 1.0f);\n        if (_2155 <= 0.0f)\n        {\n            continue;\n        }\n        float _2175 = (clamp((0.5f - abs(_2119)) * 10.0f, 0.0f, 1.0f) * _2155) * _2072.x;\n        float2 _2183 = float2(_2105 + 0.5f, 0.5f - _2112);\n        float2 _2193 = float2(dot(_2100, _1989), dot(_2107, _1989));\n        float2 _2203 = float2(dot(_2100, _1992), dot(_2107, _1992));\n        int param_8 = _2067 + 5;\n        float4 _2208 = fa_light_texel(param_8);\n        int param_9 = _2067 + 3;\n        float4 _2213 = fa_light_texel(param_9);\n        int param_10 = _2067 + 4;\n        float4 _2218 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2208.xyz;\n        bool _2228 = _2213.z > _2213.x;\n        if (_2228)\n        {\n            float4 param_11 = _2213;\n            float2 param_12 = _2183;\n            float2 param_13 = _2017;\n            float2 param_14 = _2193;\n            float2 param_15 = _2203;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2027 > 0.5f) && (_2027 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2254 = fa_dc_to_linear(param_16);\n                float4 _12153 = tx;\n                _12153.x = _2254.x;\n                _12153.y = _2254.y;\n                _12153.z = _2254.z;\n                tx = _12153;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2175 * tex_a) * _2208.w, 0.0f, 1.0f).xxx);\n        if (_2218.z > _2218.x)\n        {\n            float4 param_17 = _2218;\n            float2 param_18 = _2183;\n            float2 param_19 = _2017;\n            float2 param_20 = _2193;\n            float2 param_21 = _2203;\n            float4 _2298 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2027 > 1.5f)\n            {\n                float3 param_22 = _2298.xyz;\n                float3 _2308 = fa_dc_to_srgb(param_22);\n                _2302 = _2308;\n            }\n            else\n            {\n                _2302 = _2298.xyz;\n            }\n            float3 _2317 = (_2302 * 2.0f) - 1.0f.xxx;\n            float2 _2322 = _2317.xy * _2072.y;\n            float3 _2344 = (normalize(_2100) * _2322.x) + (normalize(_2107) * _2322.y);\n            float3 _2347 = normalize(normal);\n            normal = normalize(lerp(_2347, normalize((_2347 * max(_2317.z, 0.0500000007450580596923828125f)) + (_2344 - (_2347 * dot(_2347, _2344)))), clamp(_2175 * (_2228 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _9334 = ix < org.x;\n    bool _9343;\n    if (!_9334)\n    {\n        _9343 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9343 = _9334;\n    }\n    bool _9351;\n    if (!_9343)\n    {\n        _9351 = iz < org.y;\n    }\n    else\n    {\n        _9351 = _9343;\n    }\n    bool _9360;\n    if (!_9351)\n    {\n        _9360 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9360 = _9351;\n    }\n    if (_9360)\n    {\n        return 0.0f;\n    }\n    int _9370 = ((ix & 31) * 32) + (iz & 31);\n    int _9375 = base + (_9370 >> 2);\n    float4 _9386 = fa_light_tex.Load(int3(int2(_9375 & 1023, _9375 >> 10), 0));\n    int _9389 = _9370 & 3;\n    float _9393;\n    if (_9389 == 0)\n    {\n        _9393 = _9386.x;\n    }\n    else\n    {\n        float _9401;\n        if (_9389 == 1)\n        {\n            _9401 = _9386.y;\n        }\n        else\n        {\n            float _9409;\n            if (_9389 == 2)\n            {\n                _9409 = _9386.z;\n            }\n            else\n            {\n                _9409 = _9386.w;\n            }\n            _9401 = _9409;\n        }\n        _9393 = _9401;\n    }\n    return float(y < (_9393 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_742_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _9439 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _9444 = _9439.xz - 0.5f.xx;\n    float2 _9447 = floor(_9444);\n    float2 _9451 = _9444 - _9447;\n    int _9455 = int(_9447.x);\n    int _9459 = int(_9447.y);\n    int _9463 = int(_742_fa_weather3.x);\n    int2 _9471 = int2(int(_742_fa_weather3.y), int(_742_fa_weather3.z));\n    int param = _9455;\n    int param_1 = _9459;\n    float _9479 = _9439.y;\n    float param_2 = _9479;\n    int param_3 = _9463;\n    int2 param_4 = _9471;\n    int _9487 = _9455 + 1;\n    int param_5 = _9487;\n    int param_6 = _9459;\n    float param_7 = _9479;\n    int param_8 = _9463;\n    int2 param_9 = _9471;\n    int _9501 = _9459 + 1;\n    int param_10 = _9455;\n    int param_11 = _9501;\n    float param_12 = _9479;\n    int param_13 = _9463;\n    int2 param_14 = _9471;\n    int param_15 = _9487;\n    int param_16 = _9501;\n    float param_17 = _9479;\n    int param_18 = _9463;\n    int2 param_19 = _9471;\n    float _9531 = _9451.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9531), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9531), _9451.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _742_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _9121 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _9131 = _9121 + dot(_9121, _9121.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_9131.x + _9131.y) * _9131.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _9145 = floor(p);\n    float2 _9148 = frac(p);\n    float2 _9156 = (_9148 * _9148) * (3.0f.xx - (_9148 * 2.0f));\n    float2 _9161 = mod(_9145, period.xx);\n    float2 _9168 = mod(_9145 + 1.0f.xx, period.xx);\n    float2 param = _9161;\n    float2 param_1 = float2(_9168.x, _9161.y);\n    float _9180 = _9156.x;\n    float2 param_2 = float2(_9161.x, _9168.y);\n    float2 param_3 = _9168;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _9180), lerp(fa_hash21(param_2), fa_hash21(param_3), _9180), _9156.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _9223 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_9223 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _9231 = xz * 3.0f;\n    float2 _9237 = mod(floor(_9231), 3840.0f.xx);\n    float2 param = _9237 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _9255 = frac(_9231) - 0.5f.xx;\n    float2 param_1 = _9237 + 3.0f.xx;\n    float2 param_2 = _9237 + 29.0f.xx;\n    float2 _9273 = _9255 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _9237 + 17.0f.xx;\n    float _9285 = frac((_742_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _9288 = length(_9273);\n    float _9293 = _9288 - (_9285 * 0.3499999940395355224609375f);\n    return (_9273 / max(_9288, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_9293 * 70.0f) * (((1.0f - _9285) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_9293)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_9255.x), abs(_9255.y))))) * _9223);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _9547 = clamp(_742_fa_weather.x, 0.0f, 1.0f);\n    float wet = _9547;\n    float _9551 = clamp(_742_fa_weather.y, 0.0f, 1.0f);\n    float snow = _9551;\n    float _9555 = clamp(_742_fa_weather.w, 0.0f, 1.0f);\n    float pud = _9555;\n    if (((_9547 <= 0.0f) && (_9551 <= 0.0f)) && (_9555 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9573 = 1.0f - fa_shelter(param);\n    float _9575 = wet;\n    float _9576 = _9575 * _9573;\n    wet = _9576;\n    float _9578 = snow;\n    float _9579 = _9578 * _9573;\n    snow = _9579;\n    float _9581 = pud;\n    float _9582 = _9581 * _9573;\n    pud = _9582;\n    if (((_9576 <= 0.0f) && (_9579 <= 0.0f)) && (_9582 <= 0.0f))\n    {\n        return;\n    }\n    float3 _9597 = s.normal;\n    float _9601 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_9597).y);\n    float _9604 = s.metallic;\n    float _9606 = 1.0f - clamp(_9604, 0.0f, 1.0f);\n    float _9610 = 1.0f - _9601;\n    float _9611 = wet * _9610;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9611) * _9606));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9611);\n    float _9634 = (0.300000011920928955078125f * _9611) * _9606;\n    if (_9634 > s.clearcoat)\n    {\n        s.clearcoat = _9634;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9647;\n    if (pud > 0.0f)\n    {\n        _9647 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9647 = 0.0f;\n    }\n    if (_9647 > 0.0f)\n    {\n        float2 _9665 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _9665 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_9665 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _9698 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _9647) * _9610;\n        if (_9698 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _9698.xxx);\n            float _9713 = clamp(_742_fa_weather2.x, 0.0f, 1.0f);\n            if (_9713 > 0.0f)\n            {\n                float2 param_5 = _9665;\n                float param_6 = _9713;\n                float param_7 = fa_footprint;\n                float2 _9725 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_9725.x, 0.0f, _9725.y) * _9698);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _9698));\n            s.metallic *= (1.0f - _9698);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _9698);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _9698);\n            s.clearcoat = max(s.clearcoat, _9698);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_742_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_9601 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9610;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _9601);\n    s.clearcoat *= _9610;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5394 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _5402 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _5405 = int(_5394);\n    int _5408 = int(_5402);\n    float _5418 = _5402 - float(_5408);\n    int _5472 = (_5405 * 9) + _5408;\n    int _5492 = ((_5405 + 1) * 9) + _5408;\n    return lerp(lerp(_5468[_5472], _5468[_5472 + 1], _5418), lerp(_5468[_5492], _5468[_5492 + 1], _5418), _5394 - float(_5405));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _11961 = false;\n    float _11962 = 1.0f;\n    float _11963 = 1.0f;\n    float _11964 = 1.0f;\n    float _11965 = 0.0f;\n    float _11966 = 0.0f;\n    float _11967 = 0.0f;\n    float _11968 = 0.0f;\n    float _11970 = 1.0f;\n    bool _11971 = false;\n    float3 _11972 = 0.0f.xxx;\n    float _11973 = 1.0f;\n    float _11974 = 1.0f;\n    float _11975 = 1.0f;\n    float _11976 = 0.0f;\n    float _11977 = 0.0f;\n    float3 _11978 = float3(1.0f, 0.0f, 0.0f);\n    float3 _11979 = float3(0.0f, 0.0f, 1.0f);\n    float _11980 = 1.0f;\n    float _11981 = 1.0f;\n    bool _11982 = false;\n    float _11983 = 0.0f;\n    float3 _11984 = float3(1.0f, 0.0f, 0.0f);\n    float _11985 = 0.0f;\n    float _11986 = 0.0f;\n    float3 _11987 = 1.0f.xxx;\n    float _11988 = 0.0f;\n    float _5552 = clamp(s.specular, 0.0f, 1.0f);\n    float _5556 = clamp(s.ior, 1.0f, 3.0f);\n    bool _5561 = (_5552 != 1.0f) || (_5556 != 1.5f);\n    bool _5570;\n    if (!_5561)\n    {\n        _5570 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _5570 = _5561;\n    }\n    if (_5570)\n    {\n        float _5578 = (_5556 - 1.0f) / (_5556 + 1.0f);\n        f0 = lerp(min((_5578 * _5578).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _5552, s.albedo, metallic.xxx);\n        _11962 = lerp(_5552, 1.0f, metallic);\n        _11961 = true;\n    }\n    float _5605 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_5605 > 0.0f)\n    {\n        float _5613 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _11965 = _5605;\n        _11966 = _5613;\n        float _5620 = _5613 * _5613;\n        _11967 = _5620;\n        _11968 = _5620 * _5620;\n        float _5632 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _11970 = _5632;\n        _11963 = 1.0f - (_5605 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5632, 0.0f, 1.0f), 5.0f))));\n        _11961 = true;\n    }\n    float3 _5651 = max(s.sheen_color, 0.0f.xxx);\n    float _5660 = max(_5651.x, max(_5651.y, _5651.z));\n    if (_5660 > 0.0f)\n    {\n        float _5668 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _11971 = true;\n        _11972 = _5651;\n        _11973 = _5668;\n        _11974 = _5668 * _5668;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _5668;\n        float _5685 = fa_sheen_albedo(param, param_1);\n        _11976 = _5685;\n        _11975 = 1.0f - min(_5660 * _5685, 1.0f);\n        _11961 = true;\n    }\n    _11964 = _11963 * _11975;\n    float _5704 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5704 != 0.0f)\n    {\n        float3 _5719 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5719;\n        if (dot(_5719, _5719) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5731 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5731.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5731.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5731.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5735 = t;\n        float3 _5736 = normalize(_5735);\n        t = _5736;\n        float3 _5761 = normalize((_5736 * cos(s.anisotropy_rotation)) + ((cross(n, _5736) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _11978 = _5761;\n        _11979 = cross(n, _5761);\n        float _5771 = roughness * roughness;\n        float _5777 = lerp(_5771, 1.0f, _5704 * _5704);\n        bool _5779 = _5704 > 0.0f;\n        _11980 = _5779 ? _5777 : _5771;\n        _11981 = _5779 ? _5771 : _5777;\n        _11977 = _5704;\n        _11961 = true;\n    }\n    float _5796 = clamp(s.hair, 0.0f, 1.0f);\n    if (_5796 > 0.0f)\n    {\n        float3 _5811 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5811;\n        if (dot(_5811, _5811) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5822 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_5822.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5822.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5822.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5826 = t_1;\n        float3 _5827 = normalize(_5826);\n        t_1 = _5827;\n        float3 _5836 = cross(n, _5827) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _11984 = normalize((t_1 * s.hair_flow.x) + (_5836 * s.hair_flow.y));\n        }\n        else\n        {\n            _11984 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5836 * sin(s.anisotropy_rotation)));\n        }\n        _11982 = true;\n        _11983 = _5796;\n        _11985 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _11986 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _11987 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _11988 = clamp(s.hair_wrap, 0.0f, 1.0f) * _5796;\n        _11961 = true;\n    }\n    FaLayers _12017 = { _11961, _11962, _11963, _11964, _11965, _11966, _11967, _11968, i.world_normal, _11970, _11971, _11972, _11973, _11974, _11975, _11976, _11977, _11978, _11979, _11980, _11981, _11982, _11983, _11984, _11985, _11986, _11987, _11988 };\n    return _12017;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4608_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4608_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_742_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4549 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4549;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_742_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _5205 = (1.0f - _742_fa_rpa_tile.w) - _742_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _5210 = _742_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_5205 > 0.0005000000237487256526947021484375f)\n    {\n        if (_5210)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _742_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5205;\n            }\n        }\n        else\n        {\n            amb = _742_fa_ambient.xyz * _5205;\n        }\n    }\n    bool _5261 = _742_fa_rpa_tile.w > 0.0f;\n    if (_5261)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _742_fa_rpa_tile.xy;\n            float param_4 = _742_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _742_fa_rpa_tile.w);\n        }\n    }\n    bool _5292 = _742_fa_rpb_tile.w > 0.0f;\n    if (_5292)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _742_fa_rpb_tile.xy;\n            float param_7 = _742_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _742_fa_rpb_tile.w);\n        }\n    }\n    if ((_5210 || _5261) || _5292)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _4569 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _4572 = _4569.x;\n    float _4574 = _4569.z;\n    float2 e = float2(_4572, _4574);\n    if (_4569.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_4574)) * ((_4572 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_4572)) * ((_4574 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _9814 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _9819 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _9824 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _9829 = fa_light_texel(param_3);\n    bool _9832 = _9829.z < 0.5f;\n    bool _9840;\n    if (!_9832)\n    {\n        _9840 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _9840 = _9832;\n    }\n    if (_9840)\n    {\n        return 0.0f.xxx;\n    }\n    float _9847 = max(_9814.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9850 = _9819.xyz;\n    float3 _9854 = _9814.xyz;\n    float3 _9858 = (fa_world_pos - _9854) / _9847.xxx;\n    float3 _9867 = min(_9858 + 0.5f.xxx, (_9850 - 0.5f.xxx) - _9858);\n    float _9876 = min(_9867.x, min(_9867.y, _9867.z));\n    if (!(_9876 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9891 = _9850 - 1.0f.xxx;\n    float3 _9892 = clamp(_9858, 0.0f.xxx, _9891);\n    float3 _9900 = min(floor(_9892), max(_9850 - 2.0f.xxx, 0.0f.xxx));\n    float3 _9904 = _9892 - _9900;\n    float3 _9915 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _9847));\n    int _9920 = int(_9824.y + 0.5f);\n    float _9925 = 0.3257350027561187744140625f * n.y;\n    float _9929 = 0.3257350027561187744140625f * n.z;\n    float _9933 = 0.3257350027561187744140625f * n.x;\n    float _9940 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9947 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9956 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9963 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9976 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _9983 = 8 + int(_9829.w);\n    float _10010;\n    float _10023;\n    float _10037;\n    for (int k = 0; k < _9983; k++)\n    {\n        float _9996 = float(k & 1);\n        float _10000 = float((k >> 1) & 1);\n        float _10004 = float((k >> 2) & 1);\n        if (_9996 > 0.5f)\n        {\n            _10010 = _9904.x;\n        }\n        else\n        {\n            _10010 = 1.0f - _9904.x;\n        }\n        if (_10000 > 0.5f)\n        {\n            _10023 = _9904.y;\n        }\n        else\n        {\n            _10023 = 1.0f - _9904.y;\n        }\n        if (_10004 > 0.5f)\n        {\n            _10037 = _9904.z;\n        }\n        else\n        {\n            _10037 = 1.0f - _9904.z;\n        }\n        float _10047 = (_10010 * _10023) * _10037;\n        if (!(_10047 > 0.0f))\n        {\n            continue;\n        }\n        float3 _10060 = min(_9900 + float3(_9996, _10000, _10004), _9891);\n        int _10080 = int(((_9824.x + _10060.x) + (_9819.x * (_10060.y + (_9819.y * _10060.z)))) + 0.5f);\n        float2 _10095 = float2(float(_10080 % _9920) * 10.0f, 1024.0f + (float(_10080 / _9920) * 11.0f));\n        float2 param_4 = _10095 + float2(9.5f, 10.5f);\n        float4 _10103 = fa_gi_fetch(param_4);\n        bool _10106 = _10103.y < 0.5f;\n        bool _10115;\n        if (!_10106)\n        {\n            _10115 = _10103.x > _9829.y;\n        }\n        else\n        {\n            _10115 = _10106;\n        }\n        if (_10115)\n        {\n            continue;\n        }\n        float3 _10127 = _9915 - (_9854 + (_10060 * _9847));\n        float _10130 = length(_10127);\n        float3 _10136 = _10127 / max(_10130, 9.9999997473787516355514526367188e-05f).xxx;\n        float _10146 = max(9.9999997473787516355514526367188e-05f, (dot(-_10136, n) + 1.0f) * 0.5f);\n        float w = _10047 * (_10146 * _10146);\n        float3 param_5 = _10136;\n        float2 param_6 = (_10095 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _10165 = fa_gi_fetch(param_6);\n        float _10172 = _10130 / max(_9824.z, 9.9999997473787516355514526367188e-05f);\n        float _10175 = _10165.x;\n        if (_10172 > _10175)\n        {\n            float _10188 = max(_10165.y - (_10175 * _10175), 0.0f);\n            float _10193 = _10172 - _10175;\n            float _10202 = _10188 / max(_10188 + (_10193 * _10193), 9.9999999600419720025001879548654e-13f);\n            w *= ((_10202 * _10202) * _10202);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _10095 + float2(0.5f, 10.5f);\n        float2 param_8 = _10095 + float2(1.5f, 10.5f);\n        float2 param_9 = _10095 + float2(2.5f, 10.5f);\n        float2 param_10 = _10095 + float2(3.5f, 10.5f);\n        float2 param_11 = _10095 + float2(4.5f, 10.5f);\n        float2 param_12 = _10095 + float2(5.5f, 10.5f);\n        float2 param_13 = _10095 + float2(6.5f, 10.5f);\n        float2 param_14 = _10095 + float2(7.5f, 10.5f);\n        float2 param_15 = _10095 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _9925)) + (fa_gi_fetch(param_9).xyz * _9929)) + (fa_gi_fetch(param_10).xyz * _9933)) + (fa_gi_fetch(param_11).xyz * _9940)) + (fa_gi_fetch(param_12).xyz * _9947)) + (fa_gi_fetch(param_13).xyz * _9956)) + (fa_gi_fetch(param_14).xyz * _9963)) + (fa_gi_fetch(param_15).xyz * _9976)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_9876 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _10326;\n    if (_742_fa_gi.z > 0.5f)\n    {\n        _10326 = _9829.x;\n    }\n    else\n    {\n        _10326 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_9824.w * _10326);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _10347 = _742_fa_stereo_px.x > 0.0f;\n    bool _10355;\n    if (_10347)\n    {\n        _10355 = gl_FragCoord.x >= _742_fa_stereo_px.x;\n    }\n    else\n    {\n        _10355 = _10347;\n    }\n    float4 _10356;\n    if (_10355)\n    {\n        _10356 = _742_fa_camera_pos_r;\n    }\n    else\n    {\n        _10356 = _742_fa_camera_pos;\n    }\n    float3 _10368 = normalize(_10356.xyz - fa_world_pos);\n    int _10373 = int(_742_fa_gi.x + 0.5f);\n    int _10378 = int(_742_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _10378) && (k < 8); k++)\n    {\n        int param = _10373 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _10368;\n        float3 _10403 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10408 = param_3 * left;\n        acc += (_10403 * _10408);\n        left -= _10408;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_742_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _10437 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _10437;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_742_fa_gi_px.x > 0.5f)\n    {\n        float4 _10479 = float4(fa_world_pos, 1.0f);\n        float2 _10498 = float2(dot(_742_fa_ct_vpx, _10479), dot(_742_fa_ct_vpy, _10479)) / max(dot(_742_fa_ct_vpw, _10479), 9.9999997473787516355514526367188e-05f).xx;\n        float _10507;\n        if (_742_fa_ct_a.y > 0.5f)\n        {\n            _10507 = (_10498.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _10507 = 0.5f - (_10498.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_10498.x * 0.5f) + 0.5f, _10507) * _742_fa_ct_a.zw), int2(0, 0), int2(_742_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_742_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _742_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_742_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_742_fa_cl_info.x) + int(_742_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_742_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7405;\n    if (fa_lm.z > 0.5f)\n    {\n        _7405 = 0.0f;\n    }\n    else\n    {\n        _7405 = 1.0f - clamp(_742_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _7416 = _7405 < 1.0f;\n    bool _7422;\n    if (_7416)\n    {\n        int param = li;\n        _7422 = fa_light_baked(param);\n    }\n    else\n    {\n        _7422 = _7416;\n    }\n    return _7422 ? _7405 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _7643 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _7649;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _7649 = normalize(_7643);\n    }\n    else\n    {\n        _7649 = normalize(_7643 - world_pos);\n    }\n    float3 _7664;\n    if (dot(gn, _7649) < 0.0f)\n    {\n        _7664 = -gn;\n    }\n    else\n    {\n        _7664 = gn;\n    }\n    return _7664;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _810_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _810_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _928 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _941 = (c - (ru * hx)) - p;\n        float3 _947 = ru * (2.0f * hx);\n        float _953 = max(dot(_947, _947), 9.9999999392252902907785028219223e-09f);\n        float _957 = dot(_941, _947);\n        float t = clamp((-_957) / _953, 0.0f, 1.0f);\n        if (_928)\n        {\n            float _972 = dot(r, _947);\n            float _978 = _953 - (_972 * _972);\n            if (abs(_978) > (9.9999997473787516355514526367188e-06f * _953))\n            {\n                t = clamp(((dot(r, _941) * _972) - _957) / _978, 0.0f, 1.0f);\n            }\n        }\n        return (p + _941) + (_947 * t);\n    }\n    float3 q = p;\n    float _1010 = dot(r, axis);\n    bool _1018;\n    if (_928)\n    {\n        _1018 = abs(_1010) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1018 = _928;\n    }\n    if (_1018)\n    {\n        float _1028 = dot(c - p, axis) / _1010;\n        if (_1028 > 0.0f)\n        {\n            q = p + (r * _1028);\n        }\n    }\n    float3 _1041 = q - c;\n    float2 xy = float2(dot(_1041, ru), dot(_1041, uu));\n    if (shape > 0.5f)\n    {\n        float _1056 = length(xy);\n        if (_1056 > hx)\n        {\n            xy *= (hx / _1056);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _692 = abs(d);\n    float _694 = _692.x;\n    float _696 = _692.y;\n    bool _697 = _694 >= _696;\n    bool _705;\n    if (_697)\n    {\n        _705 = _694 >= _692.z;\n    }\n    else\n    {\n        _705 = _697;\n    }\n    int _706;\n    if (_705)\n    {\n        _706 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _719;\n        if (_696 >= _692.z)\n        {\n            _719 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _719 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _706 = _719;\n    }\n    return _706;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _848 = dot(d, right);\n    float _852 = dot(d, up);\n    float _863;\n    if (((_848 * _848) + (_852 * _852)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _863 = atan2(_852, _848) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _863 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_863 - floor(_863)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1094 = fa_light_base(param);\n    bool _1098 = _742_fa_ambient.w > 4.5f;\n    int param_1 = _1094;\n    float4 _1102 = fa_light_texel(param_1);\n    int param_2 = _1094 + 1;\n    float4 _1107 = fa_light_texel(param_2);\n    float _1110 = _1107.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1120 = _1098 && (_1110 > 2.5f);\n    fa_light_is_area = _1120;\n    bool _1122 = _1110 < 0.5f;\n    float3 l;\n    if (_1122)\n    {\n        l = normalize(_1102.xyz);\n        if (_1098)\n        {\n            int param_3 = _1094 + 6;\n            float4 _1136 = fa_light_texel(param_3);\n            if (_1136.z > 0.5f)\n            {\n                int param_4 = _1094 + 4;\n                float4 _1146 = fa_light_texel(param_4);\n                int param_5 = _1094 + 5;\n                float4 _1151 = fa_light_texel(param_5);\n                float2 param_6 = _1136.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1146.xyz) * _1146.w, (-dot(world_pos, _1151.xyz)) * _1151.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1181 = _1102.xyz;\n        float3 _1183 = _1181 - world_pos;\n        float3 to_light = _1183;\n        float _1186 = length(_1183);\n        float reach = _1186;\n        bool front = true;\n        if (_1120)\n        {\n            int param_8 = _1094 + 7;\n            reach = max(_1186 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1094 + 4;\n            float4 _1210 = fa_light_texel(param_9);\n            int param_10 = _1094 + 5;\n            float4 _1215 = fa_light_texel(param_10);\n            int param_11 = _1094 + 6;\n            float4 _1220 = fa_light_texel(param_11);\n            float _1221 = _1220.w;\n            int param_12 = _1094 + 2;\n            float3 _1228 = normalize(fa_light_texel(param_12).xyz);\n            bool _1230 = _1221 > 1.5f;\n            bool _1238;\n            if (!_1230)\n            {\n                _1238 = dot(_1228, to_light) < 0.0f;\n            }\n            else\n            {\n                _1238 = _1230;\n            }\n            front = _1238;\n            float3 r = 0.0f.xxx;\n            bool _1245 = _742_fa_stereo_px.x > 0.0f;\n            bool _1256;\n            if (_1245)\n            {\n                _1256 = gl_FragCoord.x >= _742_fa_stereo_px.x;\n            }\n            else\n            {\n                _1256 = _1245;\n            }\n            float4 _1257;\n            if (_1256)\n            {\n                _1257 = _742_fa_camera_pos_r;\n            }\n            else\n            {\n                _1257 = _742_fa_camera_pos;\n            }\n            float3 _1270 = _1257.xyz - world_pos;\n            bool _1274 = dot(n, n) > 0.5f;\n            bool _1282;\n            if (_1274)\n            {\n                _1282 = dot(_1270, _1270) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1282 = _1274;\n            }\n            if (_1282)\n            {\n                r = reflect(-normalize(_1270), normalize(n));\n            }\n            float3 param_13 = _1181;\n            float3 param_14 = _1228;\n            float3 param_15 = _1210.xyz;\n            float3 param_16 = _1215.xyz;\n            float param_17 = _1210.w;\n            float param_18 = _1215.w;\n            float param_19 = _1221;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1318 = length(to_light);\n        dist = _1318;\n        l = to_light / max(_1318, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1332 = reach / max(_1102.w, 0.001000000047497451305389404296875f);\n        float _1338 = clamp(1.0f - (_1332 * _1332), 0.0f, 1.0f);\n        float _1340;\n        if (front)\n        {\n            _1340 = _1338 * _1338;\n        }\n        else\n        {\n            _1340 = 0.0f;\n        }\n        atten = _1340;\n        bool _1351 = _1110 < 2.5f;\n        if ((_1110 > 1.5f) && _1351)\n        {\n            int param_22 = _1094 + 2;\n            float4 _1359 = fa_light_texel(param_22);\n            float _1369 = _1359.w;\n            int param_23 = _1094 + 3;\n            float4 _1374 = fa_light_texel(param_23);\n            float _1375 = _1374.x;\n            float cos_inner = _1375;\n            if (_1375 > 1.5f)\n            {\n                cos_inner = lerp(_1369, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1369, cos_inner, dot(-l, normalize(_1359.xyz)));\n        }\n        if (_1098 && (_1110 < 1.5f))\n        {\n            int param_24 = _1094 + 6;\n            float4 _1399 = fa_light_texel(param_24);\n            if (_1399.z > 0.5f)\n            {\n                float3 _1407 = -to_light;\n                int param_25 = _1094 + 4;\n                int param_26 = _1094 + 5;\n                float3 _1421 = fa_light_texel(param_25).xyz;\n                float3 _1425 = fa_light_texel(param_26).xyz;\n                float3 _1434 = float3(dot(_1407, _1421), dot(_1407, _1425), dot(_1407, cross(_1421, _1425)));\n                float3 param_27 = _1434;\n                int _1438 = fa_cube_face(param_27);\n                int param_28 = _1438;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1465 = float2(dot(_1434, cross(param_29, param_30)), dot(_1434, param_30)) / max(dot(_1434, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1469 = _1438 / 3;\n                float2 param_31 = _1399.xy + (float2(float(_1438 - (_1469 * 3)), float(_1469)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1465.x), 0.5f - (0.5f * _1465.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1094 + 7;\n            float4 _1499 = fa_light_texel(param_33);\n            if (_1499.z > 0.5f)\n            {\n                int param_34 = _1094 + 2;\n                int param_35 = _1094 + 4;\n                int param_36 = _1094 + 5;\n                float2 param_37 = _1499.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1098 && _1351)\n            {\n                int param_42 = _1094 + 6;\n                float4 _1546 = fa_light_texel(param_42);\n                int param_43 = _1094 + 7;\n                float4 _1551 = fa_light_texel(param_43);\n                bool _1554 = _1546.z > 0.5f;\n                bool _1561;\n                if (!_1554)\n                {\n                    _1561 = _1551.z > 0.5f;\n                }\n                else\n                {\n                    _1561 = _1554;\n                }\n                if (_1561)\n                {\n                    int param_44 = _1094 + 2;\n                    float4 _1568 = fa_light_texel(param_44);\n                    float3 _1572 = normalize(_1568.xyz);\n                    int param_45 = _1094 + 4;\n                    float4 _1577 = fa_light_texel(param_45);\n                    int param_46 = _1094 + 5;\n                    float4 _1582 = fa_light_texel(param_46);\n                    if (_1554)\n                    {\n                        float3 _1590 = -to_light;\n                        float _1597 = _1568.w;\n                        float _1613 = 0.5f / max(dot(_1590, _1572) * (sqrt(max(1.0f - (_1597 * _1597), 0.0f)) / max(_1597, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1546.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1590, _1577.xyz) * _1613), 0.5f - (dot(_1590, _1582.xyz) * _1613));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1551.z > 0.5f)\n                    {\n                        float2 param_49 = _1551.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1572;\n                        float3 param_52 = _1577.xyz;\n                        float3 param_53 = _1582.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11949 = _1107.xyz * atten;\n    if (_1098)\n    {\n        _11949 *= fa_light_tint;\n    }\n    int _1682;\n    if (_1122)\n    {\n        _1682 = 0;\n    }\n    else\n    {\n        _1682 = ((_1110 > 1.5f) && (_1110 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _11960 = { l, _11949, atten, 1.0f, dist, _1682 };\n    return _11960;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2426;\n    if (i == 0)\n    {\n        _2426 = _2436_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2442;\n        if (i == 1)\n        {\n            _2442 = _2436_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2450;\n            if (i == 2)\n            {\n                _2450 = _2436_fa_shadow_split.z;\n            }\n            else\n            {\n                _2450 = _2436_fa_shadow_split.w;\n            }\n            _2442 = _2450;\n        }\n        _2426 = _2442;\n    }\n    return _2426;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2483 = fa_shadow_depth(param, param_1);\n    float _2487;\n    if (conv.x < 0.5f)\n    {\n        _2487 = _2483;\n    }\n    else\n    {\n        _2487 = (conv.y * conv.z) / (conv.z - (_2483 * (conv.z - conv.y)));\n    }\n    return _2487;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2387;\n    if (gl_FragCoord.x >= _742_fa_stereo_px.x)\n    {\n        _2387 = _742_fa_stereo_px.x;\n    }\n    else\n    {\n        _2387 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2387, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2533 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2539 = float2(cos(_2533), sin(_2533));\n    float2 dir = _2539;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2548;\n        if (k < 0.0f)\n        {\n            _2548 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2548 = k;\n        }\n        float _2567 = clamp((_2548 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2586 = sqrt((float(i) + 0.5f) * 0.0625f) * _2567;\n            float2 param_3 = uv + (dir * (_2436_fa_shadow_bias.zw * _2586));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2600 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2600 < (zr - (_2586 * plane)))\n            {\n                sum += _2600;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2628 = sum / cnt;\n        float _2638;\n        if (k < 0.0f)\n        {\n            _2638 = (-k) / max(_2628, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2638 = k;\n        }\n        radius = clamp(((max(zr - _2628, 0.0f) * unit) * _2638) / texel_m, 1.5f, 16.0f);\n        dir = _2539;\n    }\n    float lit = 0.0f;\n    int _2664 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2664; i_1++)\n    {\n        float _2683 = sqrt((float(i_1) + 0.5f) / float(_2664)) * radius;\n        float2 param_7 = uv + (dir * (_2436_fa_shadow_bias.zw * _2683));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2683 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2664);\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2729 = max(_2436_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2734 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2740 = sqrt(1.0f - (_2734 * _2734));\n    float _2748 = min(_2740 / max(_2734, 0.20000000298023223876953125f), 4.0f);\n    float _2753;\n    if (_2436_fa_shadow_bias.y > 0.0f)\n    {\n        _2753 = _2436_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2753 = 1.5f * _2436_fa_shadow_info[ci].x;\n    }\n    float4 _2778 = mul(float4(world + (n * (_2753 * _2740)), 1.0f), _2436_fa_shadow_mat[ci]);\n    float _2785 = _2778.x;\n    bool _2788 = _2785 < _2436_fa_shadow_rect[ci].x;\n    bool _2797;\n    if (!_2788)\n    {\n        _2797 = _2785 > _2436_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2797 = _2788;\n    }\n    bool _2806;\n    if (!_2797)\n    {\n        _2806 = _2778.y < _2436_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2806 = _2797;\n    }\n    bool _2815;\n    if (!_2806)\n    {\n        _2815 = _2778.y > _2436_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2815 = _2806;\n    }\n    bool _2822;\n    if (!_2815)\n    {\n        _2822 = _2778.z > 1.0f;\n    }\n    else\n    {\n        _2822 = _2815;\n    }\n    if (_2822)\n    {\n        return -1.0f;\n    }\n    float _2830;\n    if (_2436_fa_shadow_bias.x > 0.0f)\n    {\n        _2830 = _2436_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2830 = 1.5f * _2436_fa_shadow_info[ci].x;\n    }\n    float2 param = _2778.xy;\n    float4 param_1 = _2436_fa_shadow_rect[ci];\n    float param_2 = _2778.z - ((_2830 * (1.0f + (0.5f * _2748))) / _2729);\n    float param_3 = _2436_fa_shadow_info[ci].x;\n    float param_4 = _2729;\n    float param_5 = _2729 * 0.25f;\n    float param_6 = ((_2436_fa_shadow_info[ci].x * min(_2748, 3.0f)) * 0.5f) / _2729;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2436_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2436_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_742_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3208 = int(_2436_fa_shadow_cfg.x + 0.5f);\n    if (_3208 < 1)\n    {\n        return 1.0f;\n    }\n    float _3223 = dot(world - _2436_fa_shadow_eye.xyz, _2436_fa_shadow_fwd.xyz);\n    int param = _3208 - 1;\n    if (_3223 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _3235 = _3208 > 1;\n    bool _3242;\n    if (_3235)\n    {\n        _3242 = _3223 > _2436_fa_shadow_split.x;\n    }\n    else\n    {\n        _3242 = _3235;\n    }\n    if (_3242)\n    {\n        ci = 1;\n    }\n    bool _3246 = _3208 > 2;\n    bool _3253;\n    if (_3246)\n    {\n        _3253 = _3223 > _2436_fa_shadow_split.y;\n    }\n    else\n    {\n        _3253 = _3246;\n    }\n    if (_3253)\n    {\n        ci = 2;\n    }\n    bool _3257 = _3208 > 3;\n    bool _3264;\n    if (_3257)\n    {\n        _3264 = _3223 > _2436_fa_shadow_split.z;\n    }\n    else\n    {\n        _3264 = _3257;\n    }\n    if (_3264)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3275 = min(_3208, 4);\n    float _3316;\n    for (int c = ci; c < _3275; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3295 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3295;\n            break;\n        }\n        if (_3295 < 0.0f)\n        {\n            continue;\n        }\n        s = _3295;\n        ci = c;\n        if (_2436_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3316 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3316 = _2436_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3335 = _2436_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3316, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_3223 - (fa_shadow_split_at(param_7) - _3335)) / _3335, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3367;\n        if ((ci + 1) < _3208)\n        {\n            _3367 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3367 = 1.0f;\n        }\n        s = lerp(s, _3367, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _3493 = _742_fa_ct_b.y > 0.5f;\n    bool _3499;\n    if (_3493)\n    {\n        _3499 = _742_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3499 = _3493;\n    }\n    if (_3499)\n    {\n        float _3513 = dot(_742_fa_ct_fwd.xyz, fa_world_pos) + _742_fa_ct_fwd.w;\n        float4 _3521 = float4(fa_world_pos, 1.0f);\n        float _3527 = dot(_742_fa_ct_vpw, _3521);\n        if (_3527 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3546 = float2(dot(_742_fa_ct_vpx, _3521), dot(_742_fa_ct_vpy, _3521)) / _3527.xx;\n            float _3551 = (_3546.x * 0.5f) + 0.5f;\n            float _3555;\n            if (_742_fa_ct_a.y > 0.5f)\n            {\n                _3555 = (_3546.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3555 = 0.5f - (_3546.y * 0.5f);\n            }\n            bool _3571 = _3551 >= 0.0f;\n            bool _3577;\n            if (_3571)\n            {\n                _3577 = _3551 < 1.0f;\n            }\n            else\n            {\n                _3577 = _3571;\n            }\n            bool _3583;\n            if (_3577)\n            {\n                _3583 = _3555 >= 0.0f;\n            }\n            else\n            {\n                _3583 = _3577;\n            }\n            bool _3589;\n            if (_3583)\n            {\n                _3589 = _3555 < 1.0f;\n            }\n            else\n            {\n                _3589 = _3583;\n            }\n            if (_3589)\n            {\n                int2 _3605 = clamp(int2(float2(_3551, _3555) * _742_fa_ct_a.zw), int2(0, 0), int2(_742_fa_ct_a.zw) - int2(1, 1));\n                float4 _3613 = fa_screen_tex.Load(int3(_3605, 0));\n                bool _3616 = _3613.w > 0.5f;\n                bool _3632;\n                if (_3616)\n                {\n                    _3632 = abs(_3513 - _3613.x) <= (((0.00200000009499490261077880859375f * _3513) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3632 = _3616;\n                }\n                if (_3632)\n                {\n                    rt_hit = true;\n                    rt_vis = _3613.y;\n                    if (_742_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _3652 = fa_screen_tex.Load(int3(_3605 + int2(int(_742_fa_ct_a.z), 0), 0));\n                        float _3653 = _3652.x;\n                        if (_3653 < 16777214.0f)\n                        {\n                            float param = _3653;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3666 = _742_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _3666)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        sun = fa_shadow_sun(param_1, param_2, param_3);\n    }\n    if (rt_hit)\n    {\n        float _3684;\n        if (_3666)\n        {\n            _3684 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3684 = rt_vis;\n        }\n        return _3684;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _3702 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _3709 = fa_screen_tex.Load(int3(_3702, 0));\n    bool _3712 = _3709.w > 0.5f;\n    bool _3722;\n    if (_3712)\n    {\n        _3722 = abs(d - _3709.x) <= tol;\n    }\n    else\n    {\n        _3722 = _3712;\n    }\n    if (_3722)\n    {\n        best = min(best, mod(floor(_3709.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _3702;\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2888 = _742_fa_pbr.z < 0.5f;\n    bool _2895;\n    if (!_2888)\n    {\n        _2895 = _2436_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2895 = _2888;\n    }\n    if (_2895)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2436_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2908 = fa_light_texel(param);\n    float _2909 = _2908.x;\n    if (_2909 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2918 = int(_2909 + 0.5f);\n    int param_1 = _2918;\n    float4 _2922 = fa_light_texel(param_1);\n    int param_2 = _2918 + 1;\n    float4 _2927 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2930 = _2922.y;\n    if (_2930 > 0.0f)\n    {\n        float _2947 = 1.0f - smoothstep(0.75f * _2930, _2930, length(world - _2436_fa_shadow_eye.xyz));\n        fade = _2947;\n        if (_2947 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2922.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2971 = (_2918 + 2) + (face * 6);\n    int param_4 = _2971;\n    int param_5 = _2971 + 1;\n    int param_6 = _2971 + 3;\n    float4 _2985 = fa_light_texel(param_6);\n    int param_7 = _2971 + 4;\n    float4 _2990 = fa_light_texel(param_7);\n    int param_8 = _2971 + 5;\n    float4 _2995 = fa_light_texel(param_8);\n    float _3007 = _2995.x * max(dot(_2985, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _3012 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3035 = clamp(dot(n, _2985.xyz), -1.0f, 1.0f);\n    float _3054 = min(sqrt(1.0f - (_3035 * _3035)) / max(abs(dot(n, world - lpos)) / max(dot(_2985, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _3057 = _2927.y;\n    float _3059;\n    if (_3057 > 0.0f)\n    {\n        _3059 = _3057;\n    }\n    else\n    {\n        _3059 = 1.5f * _3007;\n    }\n    float4 _3079 = float4(world + (n * (_3059 * sqrt(1.0f - (_3012 * _3012)))), 1.0f);\n    float _3083 = dot(_2985, _3079);\n    float _3086 = _2995.y;\n    if (_3083 < _3086)\n    {\n        return 1.0f;\n    }\n    float2 _3101 = float2(dot(fa_light_texel(param_4), _3079), dot(fa_light_texel(param_5), _3079)) / _3083.xx;\n    float _3103 = _3101.x;\n    bool _3106 = _3103 < _2990.x;\n    bool _3115;\n    if (!_3106)\n    {\n        _3115 = _3103 > _2990.z;\n    }\n    else\n    {\n        _3115 = _3106;\n    }\n    bool _3124;\n    if (!_3115)\n    {\n        _3124 = _3101.y < _2990.y;\n    }\n    else\n    {\n        _3124 = _3115;\n    }\n    bool _3133;\n    if (!_3124)\n    {\n        _3133 = _3101.y > _2990.w;\n    }\n    else\n    {\n        _3133 = _3124;\n    }\n    if (_3133)\n    {\n        return 1.0f;\n    }\n    float _3139 = _2927.x;\n    float _3141;\n    if (_3139 > 0.0f)\n    {\n        _3141 = _3139;\n    }\n    else\n    {\n        _3141 = 1.5f * _3007;\n    }\n    float2 param_9 = _3101;\n    float4 param_10 = _2990;\n    float param_11 = _3083 - (_3141 * (1.0f + (0.5f * _3054)));\n    float param_12 = _3007;\n    float param_13 = 1.0f;\n    float param_14 = _2995.z * 0.25f;\n    float param_15 = (_3007 * min(_3054, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _3086, _2995.z);\n    int param_17 = int(_2922.z + 0.5f);\n    float param_18 = _2922.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _4086 = _742_fa_ct_b.w > 0.5f;\n    bool _4092;\n    if (_4086)\n    {\n        _4092 = _742_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4092 = _4086;\n    }\n    bool _4098;\n    if (_4092)\n    {\n        _4098 = _2436_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _4098 = _4092;\n    }\n    if (_4098)\n    {\n        int param = (int(_2436_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _4110 = fa_light_texel(param);\n        float _4111 = _4110.z;\n        if (_4111 > 0.5f)\n        {\n            traced = true;\n            float _4124 = dot(_742_fa_ct_fwd.xyz, world) + _742_fa_ct_fwd.w;\n            float _4129 = fa_rt_slope;\n            float _4130 = ((0.00200000009499490261077880859375f * _4124) + 0.00999999977648258209228515625f) + _4129;\n            float4 _4136 = float4(world, 1.0f);\n            float _4141 = dot(_742_fa_ct_vpw, _4136);\n            if (_4141 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _4158 = float2(dot(_742_fa_ct_vpx, _4136), dot(_742_fa_ct_vpy, _4136)) / _4141.xx;\n                float _4163 = (_4158.x * 0.5f) + 0.5f;\n                float _4167;\n                if (_742_fa_ct_a.y > 0.5f)\n                {\n                    _4167 = (_4158.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _4167 = 0.5f - (_4158.y * 0.5f);\n                }\n                bool _4183 = _4163 >= 0.0f;\n                bool _4189;\n                if (_4183)\n                {\n                    _4189 = _4163 < 1.0f;\n                }\n                else\n                {\n                    _4189 = _4183;\n                }\n                bool _4195;\n                if (_4189)\n                {\n                    _4195 = _4167 >= 0.0f;\n                }\n                else\n                {\n                    _4195 = _4189;\n                }\n                bool _4201;\n                if (_4195)\n                {\n                    _4201 = _4167 < 1.0f;\n                }\n                else\n                {\n                    _4201 = _4195;\n                }\n                if (_4201)\n                {\n                    int2 _4208 = int2(_742_fa_ct_a.zw);\n                    int2 _4219 = clamp(int2(float2(_4163, _4167) * _742_fa_ct_a.zw), int2(0, 0), _4208 - int2(1, 1));\n                    bool _4222 = _4111 < 1.5f;\n                    float _4223;\n                    if (_4222)\n                    {\n                        _4223 = 1.0f;\n                    }\n                    else\n                    {\n                        _4223 = (_4111 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _4237 = fa_screen_tex.Load(int3(_4219, 0));\n                    bool _4240 = _4237.w > 0.5f;\n                    bool _4250;\n                    if (_4240)\n                    {\n                        _4250 = abs(_4124 - _4237.x) <= _4130;\n                    }\n                    else\n                    {\n                        _4250 = _4240;\n                    }\n                    if (_4250)\n                    {\n                        best = mod(floor(_4237.z / _4223), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _4219;\n                    }\n                    else\n                    {\n                        int2 param_1 = _4219 + int2(-1, -1);\n                        int2 param_2 = _4208;\n                        float param_3 = _4124;\n                        float param_4 = _4130;\n                        float param_5 = _4223;\n                        float param_6 = best;\n                        float _4275 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _4275;\n                        int2 param_7 = _4219 + int2(0, -1);\n                        int2 param_8 = _4208;\n                        float param_9 = _4124;\n                        float param_10 = _4130;\n                        float param_11 = _4223;\n                        float param_12 = _4275;\n                        float _4289 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _4289;\n                        int2 param_13 = _4219 + int2(1, -1);\n                        int2 param_14 = _4208;\n                        float param_15 = _4124;\n                        float param_16 = _4130;\n                        float param_17 = _4223;\n                        float param_18 = _4289;\n                        float _4303 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _4303;\n                        int2 param_19 = _4219 + int2(-1, 0);\n                        int2 param_20 = _4208;\n                        float param_21 = _4124;\n                        float param_22 = _4130;\n                        float param_23 = _4223;\n                        float param_24 = _4303;\n                        float _4317 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _4317;\n                        int2 param_25 = _4219 + int2(1, 0);\n                        int2 param_26 = _4208;\n                        float param_27 = _4124;\n                        float param_28 = _4130;\n                        float param_29 = _4223;\n                        float param_30 = _4317;\n                        float _4331 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _4331;\n                        int2 param_31 = _4219 + int2(-1, 1);\n                        int2 param_32 = _4208;\n                        float param_33 = _4124;\n                        float param_34 = _4130;\n                        float param_35 = _4223;\n                        float param_36 = _4331;\n                        float _4345 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _4345;\n                        int2 param_37 = _4219 + int2(0, 1);\n                        int2 param_38 = _4208;\n                        float param_39 = _4124;\n                        float param_40 = _4130;\n                        float param_41 = _4223;\n                        float param_42 = _4345;\n                        float _4359 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _4359;\n                        int2 param_43 = _4219 + int2(1, 1);\n                        int2 param_44 = _4208;\n                        float param_45 = _4124;\n                        float param_46 = _4130;\n                        float param_47 = _4223;\n                        float param_48 = _4359;\n                        float _4373 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _4373;\n                    }\n                    if ((_742_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _4392 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_4208.x, 0), 0));\n                        float _4396;\n                        if (_4222)\n                        {\n                            _4396 = _4392.y;\n                        }\n                        else\n                        {\n                            float _4404;\n                            if (_4111 < 2.5f)\n                            {\n                                _4404 = _4392.z;\n                            }\n                            else\n                            {\n                                _4404 = _4392.w;\n                            }\n                            _4396 = _4404;\n                        }\n                        if (_4396 < 16777214.0f)\n                        {\n                            float param_49 = _4396;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _4423 = !traced;\n    bool _4430;\n    if (!_4423)\n    {\n        _4430 = _742_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4430 = _4423;\n    }\n    if (_4430)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        m = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6581 = _742_fa_ct_a.x < 0.5f;\n    bool _6588;\n    if (!_6581)\n    {\n        _6588 = _2436_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6588 = _6581;\n    }\n    if (_6588)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2436_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6601 = fa_light_texel(param);\n    float _6602 = _6601.y;\n    float len = _6602;\n    if (_6602 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _6612 = _742_fa_stereo_px.x > 0.0f;\n    bool _6620;\n    if (_6612)\n    {\n        _6620 = gl_FragCoord.x >= _742_fa_stereo_px.x;\n    }\n    else\n    {\n        _6620 = _6612;\n    }\n    float4 _6621;\n    if (_6620)\n    {\n        _6621 = _742_fa_camera_pos_r;\n    }\n    else\n    {\n        _6621 = _742_fa_camera_pos;\n    }\n    float _6632 = length(world - _6621.xyz);\n    float _6641 = 1.0f - smoothstep(0.5f * _742_fa_ct_b.x, _742_fa_ct_b.x, _6632);\n    if (_6641 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6647 = len;\n    float _6650 = min(_6647, 0.89999997615814208984375f * dist);\n    len = _6650;\n    float _6655 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6632);\n    float _6660 = _6655 + (0.5f * _6650);\n    float3 _6666 = world + (gn * _6655);\n    float _6668 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6729;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6683 = (float(k) + _6668) * 0.083333335816860198974609375f;\n        float3 _6691 = _6666 + (l * (_6683 * len));\n        float4 _6697 = float4(_6691, 1.0f);\n        float _6702 = dot(_742_fa_ct_vpw, _6697);\n        if (_6702 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6720 = float2(dot(_742_fa_ct_vpx, _6697), dot(_742_fa_ct_vpy, _6697)) / _6702.xx;\n        float _6724 = _6720.x * 0.5f;\n        float _6725 = _6724 + 0.5f;\n        if (_742_fa_ct_a.y > 0.5f)\n        {\n            _6729 = (_6720.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6729 = 0.5f - (_6720.y * 0.5f);\n        }\n        bool _6745 = _6725 < 0.0f;\n        bool _6752;\n        if (!_6745)\n        {\n            _6752 = _6725 >= 1.0f;\n        }\n        else\n        {\n            _6752 = _6745;\n        }\n        bool _6759;\n        if (!_6752)\n        {\n            _6759 = _6729 < 0.0f;\n        }\n        else\n        {\n            _6759 = _6752;\n        }\n        bool _6766;\n        if (!_6759)\n        {\n            _6766 = _6729 >= 1.0f;\n        }\n        else\n        {\n            _6766 = _6759;\n        }\n        if (_6766)\n        {\n            break;\n        }\n        float4 _6790 = fa_screen_tex.Load(int3(clamp(int2(float2(_6725, _6729) * _742_fa_ct_a.zw), int2(0, 0), int2(_742_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6790.w < 0.5f)\n        {\n            continue;\n        }\n        float _6808 = (dot(_742_fa_ct_fwd.xyz, _6691) + _742_fa_ct_fwd.w) - _6790.x;\n        if ((_6808 > _6655) && (_6808 < _6660))\n        {\n            occ = max(occ, (1.0f - (_6683 * _6683)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6725, 0.5f - _6724), min(_6729, 1.0f - _6729))));\n        }\n    }\n    return 1.0f - (occ * _6641);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _7489 = fa_baked_keep(param);\n    if (_7489 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _12030 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _12030;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7515 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _12032 = _7515.color;\n    float _12033 = _7515.attenuation;\n    float _12034 = _7515.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _7518 = _7515.type == 0;\n    if (_7518 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7515.direction;\n        float _7529 = fa_shadow_factor(param_5, param_6);\n        _12034 = _7529;\n        _12032 = (_12032 * _7529) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7542 = _7515.type != 0;\n        bool _7548;\n        if (_7542)\n        {\n            _7548 = _12033 > 0.0f;\n        }\n        else\n        {\n            _7548 = _7542;\n        }\n        if (_7548)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7515.direction;\n            float _7567 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12034 = _7567;\n            _12032 = (_12032 * _7567) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7582 = _742_fa_ct_a.x > 0.5f;\n    bool _7588;\n    if (_7582)\n    {\n        _7588 = _12033 > 0.0f;\n    }\n    else\n    {\n        _7588 = _7582;\n    }\n    if (_7588)\n    {\n        float _7595;\n        if (_7518)\n        {\n            _7595 = 1000000000.0f;\n        }\n        else\n        {\n            _7595 = _7515._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7515.direction;\n        float param_18 = _7595;\n        float _7613 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12034 *= _7613;\n        _12032 *= _7613;\n    }\n    float _7626 = _12033;\n    float _7627 = _7626 * _7489;\n    _12033 = _7627;\n    float3 _7631 = _12032;\n    float3 _7632 = _7631 * _7489;\n    _12032 = _7632;\n    LightSample _12049 = { _7515.direction, _7632, _7627, _12034, _7515._distance, _7515.type };\n    return _12049;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _7703 = v - (n * dot(v, n));\n    float3 t = _7703;\n    float _7707 = dot(_7703, _7703);\n    float l2 = _7707;\n    if (_7707 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _7717;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _7717 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _7717 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _7717;\n        l2 = dot(_7717, _7717);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _8104;\n    if ((j == 0) || (j == 7))\n    {\n        _8104 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _8114;\n        if ((j == 3) || (j == 4))\n        {\n            _8114 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _8114 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _8104 = _8114;\n    }\n    float _8135;\n    if ((j == 1) || (j == 2))\n    {\n        _8135 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _8144;\n        if ((j == 5) || (j == 6))\n        {\n            _8144 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _8144 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _8135 = _8144;\n    }\n    return (pc + (ex * _8104)) + (ey * _8135);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _7752 = dot(a, a);\n    float _7756 = dot(b, b);\n    if ((_7752 < 1.0000000195414813782625560981111e-24f) || (_7756 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7770 = a * rsqrt(_7752);\n    float3 _7775 = b * rsqrt(_7756);\n    float _7779 = dot(_7770, _7775);\n    float _7782 = abs(_7779);\n    float g = (((((((((((0.0416471660137176513671875f * _7782) - 0.1924748718738555908203125f) * _7782) + 0.4179156124591827392578125f) * _7782) - 0.616057217121124267578125f) * _7782) + 0.777722418308258056640625f) * _7782) - 0.999542415142059326171875f) * _7782) + 1.570791721343994140625f;\n    if (_7779 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_7779 * _7779), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_7770, _7775) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _7839 = a.z > 0.0f;\n    bool _7843 = b.z > 0.0f;\n    if (_7839 && _7843)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7839 != _7843)\n        {\n            float3 _7878 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7878.z = 0.0f;\n            if (_7839)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7878;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7878;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _7878;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7878;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _7927 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7953 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7979 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _8005 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _7927;\n    float3 param_1 = _7953;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7953;\n    float3 param_7 = _7979;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7979;\n    float3 param_13 = _8005;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _8005;\n    float3 param_19 = _7927;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _8173 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _8191;\n    for (int k = 0; k < (2 * _8173); k++)\n    {\n        bool _8188 = k >= _8173;\n        if (_8188)\n        {\n            _8191 = k - _8173;\n        }\n        else\n        {\n            _8191 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_8173 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _8237 = 2 * _8191;\n            int param_4 = _8237 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _8237 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _8237 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _8274 = _8188.xxxx;\n        float4 param_16 = float4(_8274.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _8274.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _8274.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _8274.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _8285 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_8188)\n        {\n            float2 _12315 = sum;\n            _12315.y = _12315.y + _8285;\n            sum = _12315;\n        }\n        else\n        {\n            float2 _12318 = sum;\n            _12318.x = _12318.x + _8285;\n            sum = _12318;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _8309 = fa_light_base(param);\n    int param_1 = _8309;\n    int param_2 = _8309 + 1;\n    int param_3 = _8309 + 2;\n    int param_4 = _8309 + 4;\n    float4 _8331 = fa_light_texel(param_4);\n    int param_5 = _8309 + 5;\n    float4 _8336 = fa_light_texel(param_5);\n    int param_6 = _8309 + 6;\n    float4 _8341 = fa_light_texel(param_6);\n    float _8342 = _8341.w;\n    float3 _8347 = fa_light_texel(param_1).xyz - world_pos;\n    bool _8349 = _8342 < 1.5f;\n    bool _8356;\n    if (_8349)\n    {\n        _8356 = dot(normalize(fa_light_texel(param_3).xyz), _8347) >= 0.0f;\n    }\n    else\n    {\n        _8356 = _8349;\n    }\n    if (_8356)\n    {\n        return 0.0f.xxx;\n    }\n    bool _8365 = (_8342 > 0.5f) && _8349;\n    float _8369 = _8365 ? 1.0539000034332275390625f : 1.0f;\n    float3 _8372 = _8331.xyz;\n    float _8374 = _8331.w;\n    float3 _8380 = _8336.xyz;\n    float _8382 = _8336.w;\n    float3 up = _8380 * (_8382 * _8369);\n    float _8388;\n    if (_8365)\n    {\n        _8388 = (3.1415927410125732421875f * _8374) * _8374;\n    }\n    else\n    {\n        _8388 = (4.0f * _8374) * _8382;\n    }\n    if (_8342 > 1.5f)\n    {\n        float3 _8414 = cross(_8372, -_8347);\n        float3 perp = _8414;\n        float _8418 = dot(_8414, _8414);\n        float3 _8421;\n        if (_8418 > 1.0000000133514319600180897396058e-10f)\n        {\n            _8421 = perp * rsqrt(_8418);\n        }\n        else\n        {\n            _8421 = _8380;\n        }\n        perp = _8421;\n        up = _8421 * _8382;\n    }\n    float _8442 = max(_8388, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _8452 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _8452;\n    float3 param_10 = n;\n    float3 param_11 = _8347;\n    float3 param_12 = _8452;\n    float3 param_13 = n;\n    float3 param_14 = _8372 * (_8374 * _8369);\n    float3 param_15 = _8452;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _8483 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _8483;\n    float2 param_21 = _8483 + float2(64.0f, 0.0f);\n    float4 _8493 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _8342;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _8505 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8505.x) + (((f0 * _8493.x) + ((f90.xxx - f0) * _8493.y)) * _8505.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_8347, _8347)) + _8442) / _8442) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _6192 = 1.0f / alpha;\n    return ((2.0f + _6192) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _6192)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _6227 = max(dot(L.nc, l), 0.0f);\n    float _6233 = max(dot(L.nc, h), 0.0f);\n    float _6242 = ((_6233 * _6233) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _6242) * _6242)) * (0.5f / max(lerp((2.0f * _6227) * L.coat_ndv, _6227 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _6227)) * _6227;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _8542;\n    if (L.sheen_on)\n    {\n        _8542 = L.sheen_scale;\n    }\n    else\n    {\n        _8542 = 1.0f;\n    }\n    float3 result = base * (L.keep * _8542);\n    float3 _8555 = normalize(l + v);\n    int param = li;\n    float3 _8566 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8575 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8555), 0.0f);\n        float param_3 = _8575;\n        float param_4 = ndv;\n        result += ((L.sheen * _8566) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _8575)) * _8575) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _8555;\n        float param_8 = max(dot(v, _8555), 0.0f);\n        result += (_8566 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _6095 = tdh / at;\n    float _6099 = bdh / ab;\n    float _6111 = ((_6095 * _6095) + (_6099 * _6099)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _6111) * _6111);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _6295 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _6299 = max(_6295 * 0.25f, 1.0f);\n    float _6321 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _6325 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _6321) * pow(sqrt(max(1.0f - (_6321 * _6321), 0.0f)), _6295)) * (_6295 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _6325) * pow(sqrt(max(1.0f - (_6325 * _6325), 0.0f)), _6299)) * (_6299 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _6372 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _6385 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6451 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _6451) * _6451);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_6385 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _6372);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _6385;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_6385 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _6372, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _6372));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(int2 p, int2 size, float d)\n{\n    int2 _3743 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _3750 = fa_screen_tex.Load(int3(_3743, 0));\n    float _3756 = abs(d - _3750.x);\n    if ((_3750.w > 0.5f) && (_3756 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _3756;\n        fa_rt_many_px = _3743;\n    }\n}\n\nfloat3 fa_rt_many(float3 world, float3 diffuse_color, float3 spec_color)\n{\n    float4 _3773 = float4(world, 1.0f);\n    float2 _3792 = float2(dot(_742_fa_ct_vpx, _3773), dot(_742_fa_ct_vpy, _3773)) / max(dot(_742_fa_ct_vpw, _3773), 9.9999997473787516355514526367188e-05f).xx;\n    float _3801;\n    if (_742_fa_ct_a.y > 0.5f)\n    {\n        _3801 = (_3792.y * 0.5f) + 0.5f;\n    }\n    else\n    {\n        _3801 = 0.5f - (_3792.y * 0.5f);\n    }\n    int2 _3819 = int2(_742_fa_ct_a.zw);\n    int2 _3830 = clamp(int2(float2((_3792.x * 0.5f) + 0.5f, _3801) * _742_fa_ct_a.zw), int2(0, 0), _3819 - int2(1, 1));\n    float _3839 = dot(_742_fa_ct_fwd.xyz, world) + _742_fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    int2 param = _3830;\n    int2 param_1 = _3819;\n    float param_2 = _3839;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625f + (0.0040000001899898052215576171875f * _3839)))\n    {\n        int2 param_3 = _3830 + int2(-1, 0);\n        int2 param_4 = _3819;\n        float param_5 = _3839;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        int2 param_6 = _3830 + int2(1, 0);\n        int2 param_7 = _3819;\n        float param_8 = _3839;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        int2 param_9 = _3830 + int2(0, -1);\n        int2 param_10 = _3819;\n        float param_11 = _3839;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        int2 param_12 = _3830 + int2(0, 1);\n        int2 param_13 = _3819;\n        float param_14 = _3839;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        int2 param_15 = _3830 + int2(-1, -1);\n        int2 param_16 = _3819;\n        float param_17 = _3839;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        int2 param_18 = _3830 + int2(1, -1);\n        int2 param_19 = _3819;\n        float param_20 = _3839;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        int2 param_21 = _3830 + int2(-1, 1);\n        int2 param_22 = _3819;\n        float param_23 = _3839;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        int2 param_24 = _3830 + int2(1, 1);\n        int2 param_25 = _3819;\n        float param_26 = _3839;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _3830 + int2(-2, 0);\n        int2 param_28 = _3819;\n        float param_29 = _3839;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        int2 param_30 = _3830 + int2(2, 0);\n        int2 param_31 = _3819;\n        float param_32 = _3839;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        int2 param_33 = _3830 + int2(0, -2);\n        int2 param_34 = _3819;\n        float param_35 = _3839;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        int2 param_36 = _3830 + int2(0, 2);\n        int2 param_37 = _3819;\n        float param_38 = _3839;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        int2 param_39 = _3830 + int2(-2, -2);\n        int2 param_40 = _3819;\n        float param_41 = _3839;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        int2 param_42 = _3830 + int2(2, -2);\n        int2 param_43 = _3819;\n        float param_44 = _3839;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        int2 param_45 = _3830 + int2(-2, 2);\n        int2 param_46 = _3819;\n        float param_47 = _3839;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        int2 param_48 = _3830 + int2(2, 2);\n        int2 param_49 = _3819;\n        float param_50 = _3839;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        int2 param_51 = _3830 + int2(-3, 0);\n        int2 param_52 = _3819;\n        float param_53 = _3839;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        int2 param_54 = _3830 + int2(3, 0);\n        int2 param_55 = _3819;\n        float param_56 = _3839;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        int2 param_57 = _3830 + int2(0, -3);\n        int2 param_58 = _3819;\n        float param_59 = _3839;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        int2 param_60 = _3830 + int2(0, 3);\n        int2 param_61 = _3819;\n        float param_62 = _3839;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int _4054 = _3819.x;\n    return (diffuse_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(2 * _4054, 0), 0)).xyz) + (spec_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(_4054, 0), 0)).yzw);\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _5358 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _5361 = _5358.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_5361 * _5361, exp2((-9.27999973297119140625f) * ndv)) * _5361) + _5358.y)) + _5358.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _4789 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4796 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4803 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4809 = dot(bx.xyz, d);\n    float _4813 = dot(by.xyz, d);\n    float _4817 = dot(bz.xyz, d);\n    float _4823;\n    if (_4809 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4823 = (1.0f - _4789) / _4809;\n    }\n    else\n    {\n        float _4837;\n        if (_4809 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4837 = ((-1.0f) - _4789) / _4809;\n        }\n        else\n        {\n            _4837 = 1000000015047466219876688855040.0f;\n        }\n        _4823 = _4837;\n    }\n    float tx = _4823;\n    float _4854;\n    if (_4813 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4854 = (1.0f - _4796) / _4813;\n    }\n    else\n    {\n        float _4867;\n        if (_4813 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4867 = ((-1.0f) - _4796) / _4813;\n        }\n        else\n        {\n            _4867 = 1000000015047466219876688855040.0f;\n        }\n        _4854 = _4867;\n    }\n    float ty = _4854;\n    float _4883;\n    if (_4817 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4883 = (1.0f - _4803) / _4817;\n    }\n    else\n    {\n        float _4896;\n        if (_4817 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4896 = ((-1.0f) - _4803) / _4817;\n        }\n        else\n        {\n            _4896 = 1000000015047466219876688855040.0f;\n        }\n        _4883 = _4896;\n    }\n    float _4908 = tx;\n    float _4911 = (_4908 > 0.0f) ? _4908 : 1000000015047466219876688855040.0f;\n    tx = _4911;\n    float _4912 = ty;\n    float _4915 = (_4912 > 0.0f) ? _4912 : 1000000015047466219876688855040.0f;\n    ty = _4915;\n    float _4925 = min(_4911, min(_4915, (_4883 > 0.0f) ? _4883 : 1000000015047466219876688855040.0f));\n    if (_4925 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _4941 = (fa_world_pos + (d * _4925)) - posw.xyz;\n    float3 _4946;\n    if (dot(_4941, _4941) > 1.0000000133514319600180897396058e-10f)\n    {\n        _4946 = normalize(_4941);\n    }\n    else\n    {\n        _4946 = d;\n    }\n    return _4946;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _4621;\n    if (lv == 0)\n    {\n        _4621 = 0.0f;\n    }\n    else\n    {\n        _4621 = res + 2.0f;\n    }\n    float _4631;\n    if (lv == 0)\n    {\n        _4631 = 0.0f;\n    }\n    else\n    {\n        _4631 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_4621, _4631)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _4677;\n    if (res > 64.5f)\n    {\n        _4677 = 5.0f;\n    }\n    else\n    {\n        _4677 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4692 = clamp(rough, 0.0f, 1.0f) * (_4677 - 1.0f);\n    int _4699 = int(min(floor(_4692), _4677 - 2.0f));\n    float _4704 = _4692 - float(_4699);\n    float3 param = d;\n    float2 _4708 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4699;\n    float2 param_4 = _4708;\n    float3 _4718 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4704 < 0.00200000009499490261077880859375f)\n    {\n        return _4718;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4699 + 1;\n    float2 param_8 = _4708;\n    return lerp(_4718, fa_probe_level(param_5, param_6, param_7, param_8), _4704.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _4972 = (1.0f - _742_fa_rpa_tile.w) - _742_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _4976 = _4972 > 0.0005000000237487256526947021484375f;\n    bool _4983;\n    if (_4976)\n    {\n        _4983 = _742_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _4983 = _4976;\n    }\n    if (_4983)\n    {\n        float _4989 = rough * rough;\n        float _5020 = 0.60000002384185791015625f * _4989;\n        outc = lerp(lerp(_742_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_742_fa_env_horizon.xyz, _742_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _4989)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _5020, 0.0500000007450580596923828125f + _5020, d.y).xxx), ((_742_fa_env_sky.xyz + _742_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_4989 * 0.60000002384185791015625f).xxx) * _4972;\n    }\n    float4 _5084;\n    float4 _5105;\n    float4 _5119;\n    float4 _5133;\n    float4 _5147;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _742_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _4972;\n        bool _5074;\n        if (_4976)\n        {\n            _5074 = _742_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _5074 = _4976;\n        }\n        bool run = _5074;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5084 = _742_fa_rpa_tile;\n            }\n            else\n            {\n                _5084 = _742_fa_rpb_tile;\n            }\n            origin = _5084.xy;\n            res = _5084.z;\n            wgt = _5084.w;\n            run = _5084.w > 0.0f;\n            if (t == 1)\n            {\n                _5105 = _742_fa_rpa_pos;\n            }\n            else\n            {\n                _5105 = _742_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _5119 = _742_fa_rpa_bx;\n            }\n            else\n            {\n                _5119 = _742_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _5133 = _742_fa_rpa_by;\n            }\n            else\n            {\n                _5133 = _742_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _5147 = _742_fa_rpa_bz;\n            }\n            else\n            {\n                _5147 = _742_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _5105;\n                float4 param_2 = _5119;\n                float4 param_3 = _5133;\n                float4 param_4 = _5147;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _5915 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5915, _5915) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_5915), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _5943;\n            if (L.aniso >= 0.0f)\n            {\n                _5943 = L.b;\n            }\n            else\n            {\n                _5943 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_5943, v), _5943), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _5974 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5974.x) + (L.f90.xxx * _5974.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _6044 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _6044.x) + _6044.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_742_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_742_fa_ct_a.z, y);\n}\n\nfloat4 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0));\n}\n\nfloat4 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _6911 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _6915 = fa_xm_origin(param_1);\n    float2 _6921 = (uv * _6911) - 0.5f.xx;\n    float2 _6924 = frac(_6921);\n    float2 _6927 = floor(_6921);\n    float2 param_2 = _6911;\n    float2 param_3 = _6915;\n    float2 param_4 = _6927;\n    float2 param_5 = _6911;\n    float2 param_6 = _6915;\n    float2 param_7 = _6927 + float2(1.0f, 0.0f);\n    float2 param_8 = _6911;\n    float2 param_9 = _6915;\n    float2 param_10 = _6927 + float2(0.0f, 1.0f);\n    float2 param_11 = _6911;\n    float2 param_12 = _6915;\n    float2 param_13 = _6927 + 1.0f.xx;\n    float4 _6969 = _6924.x.xxxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6969), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6969), _6924.y.xxxx);\n}\n\nfloat4 fa_xm_sample(float2 uv, float lod)\n{\n    float _6988 = max(_742_fa_tr_b.w - 1.0f, 0.0f);\n    float _6992 = clamp(lod, 0.0f, _6988);\n    int _6996 = int(floor(_6992));\n    int param = _6996;\n    float2 param_1 = uv;\n    float4 c = fa_xm_level(param, param_1);\n    float _7006 = float(_6996);\n    float _7007 = _6992 - _7006;\n    bool _7009 = _7007 > 0.001000000047497451305389404296875f;\n    bool _7016;\n    if (_7009)\n    {\n        _7016 = _7006 < _6988;\n    }\n    else\n    {\n        _7016 = _7009;\n    }\n    if (_7016)\n    {\n        int param_2 = _6996 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _7007.xxxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7042 = fa_env_brdf(param, param_1);\n    float3 _7066 = ((1.0f.xxx - clamp((f0 * _7042.x) + (f90.xxx * _7042.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _7066;\n    float _7072 = max(s.thickness, 0.0f);\n    bool _7077 = _7072 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _7077)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _7072);\n    }\n    bool _7102 = _742_fa_tr_a.w > 1.5f;\n    bool _7108;\n    if (_7102)\n    {\n        _7108 = _742_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _7108 = _7102;\n    }\n    bool _7115;\n    if (!_7108)\n    {\n        _7115 = _742_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _7115 = _7108;\n    }\n    if (_7115)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _7130 = float4(fa_world_pos, 1.0f);\n    float _7135 = dot(_742_fa_ct_vpw, _7130);\n    float2 uv0 = 0.5f.xx;\n    if (_7135 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _7153 = float2(dot(_742_fa_ct_vpx, _7130), dot(_742_fa_ct_vpy, _7130)) / _7135.xx;\n        float _7161;\n        if (_742_fa_ct_a.y > 0.5f)\n        {\n            _7161 = (_7153.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7161 = 0.5f - (_7153.y * 0.5f);\n        }\n        uv0 = float2((_7153.x * 0.5f) + 0.5f, _7161);\n    }\n    if (_742_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _7182 = fa_xm_size(param_2);\n        float2 _7190 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _7182);\n        if (fa_screen_tex.Load(int3(int2(_7190), 0)).w > 0.5f)\n        {\n            int _7210 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _7232 = abs(dx) > _7210;\n                    bool _7240;\n                    if (!_7232)\n                    {\n                        _7240 = abs(dy) > _7210;\n                    }\n                    else\n                    {\n                        _7240 = _7232;\n                    }\n                    if (_7240)\n                    {\n                        continue;\n                    }\n                    float4 _7261 = fa_screen_tex.Load(int3(int2(clamp(_7190 + float2(float(dx), float(dy)), 0.0f.xx, _7182 - 1.0f.xx)), 0));\n                    if (_7261.w > 0.5f)\n                    {\n                        acc += _7261.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _7066 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_7077)\n    {\n        float4 _7309 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _7072), 1.0f);\n        float _7314 = dot(_742_fa_ct_vpw, _7309);\n        uv = 0.5f.xx;\n        if (_7314 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _7331 = float2(dot(_742_fa_ct_vpx, _7309), dot(_742_fa_ct_vpy, _7309)) / _7314.xx;\n            float _7339;\n            if (_742_fa_ct_a.y > 0.5f)\n            {\n                _7339 = (_7331.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _7339 = 0.5f - (_7331.y * 0.5f);\n            }\n            uv = float2((_7331.x * 0.5f) + 0.5f, _7339);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_742_fa_tr_b.w - 1.0f, 0.0f);\n    float4 _7373 = fa_xm_sample(param_3, param_4);\n    bool _7377 = _742_fa_tr_a.w > 1.10000002384185791015625f;\n    bool _7383;\n    if (_7377)\n    {\n        _7383 = _742_fa_tr_a.w < 1.5f;\n    }\n    else\n    {\n        _7383 = _7377;\n    }\n    if (_7383)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx) * (1.0f - clamp(_7373.w, 0.0f, 1.0f)), 0.0f, 0.980000019073486328125f);\n    }\n    return through * _7373.xyz;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2436_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3395 = int(_2436_fa_shadow_cfg.x + 0.5f);\n    float _3405 = dot(world - _2436_fa_shadow_eye.xyz, _2436_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3410 = _3395 > 0;\n    bool _3419;\n    if (_3410)\n    {\n        int param = _3395 - 1;\n        _3419 = _3405 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3419 = _3410;\n    }\n    if (_3419)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3425 = _3395 > 1;\n        bool _3432;\n        if (_3425)\n        {\n            _3432 = _3405 > _2436_fa_shadow_split.x;\n        }\n        else\n        {\n            _3432 = _3425;\n        }\n        if (_3432)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3438 = _3395 > 2;\n        bool _3445;\n        if (_3438)\n        {\n            _3445 = _3405 > _2436_fa_shadow_split.y;\n        }\n        else\n        {\n            _3445 = _3438;\n        }\n        if (_3445)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3451 = _3395 > 3;\n        bool _3458;\n        if (_3451)\n        {\n            _3458 = _3405 > _2436_fa_shadow_split.z;\n        }\n        else\n        {\n            _3458 = _3451;\n        }\n        if (_3458)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8698 = int2(frag) & int2(3, 3);\n    int _8701 = _8698.x;\n    int _8704 = _8698.y;\n    int _8705 = _8704 & 1;\n    int _8718 = _8704 >> 1;\n    return (float((4 * ((2 * ((_8701 & 1) ^ _8705)) + _8705)) + ((2 * ((_8701 >> 1) ^ _8718)) + _8718)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8741 = _742_fa_retro.z > 0.5f;\n    if (_8741)\n    {\n        float3 param = c;\n        float3 _8746 = fa_linear_to_srgb(param);\n        c = _8746;\n    }\n    float _8751 = exp2(_742_fa_retro.x) - 1.0f;\n    float _8756;\n    if (_742_fa_retro.y > 0.5f)\n    {\n        float _8766;\n        if (gl_FragCoord.x >= _742_fa_stereo_px.x)\n        {\n            _8766 = _742_fa_stereo_px.x;\n        }\n        else\n        {\n            _8766 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8766, 0.0f);\n        _8756 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8756 = 0.5f;\n    }\n    c = floor((c * _8751) + _8756.xxx) / _8751.xxx;\n    if (_8741)\n    {\n        float3 param_2 = c;\n        float3 _8796 = fa_srgb_to_linear(param_2);\n        c = _8796;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _11553 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11553 = -_11553;\n    }\n    float2 param = fa_uv;\n    float2 _10613 = fa_retro_uv(param);\n    float4 _11556 = fa_vertex_color;\n    bool _10622 = fa_vertex_color.w < (-0.5f);\n    if (_10622)\n    {\n        _11556 = 1.0f.xxxx;\n    }\n    bool _10630 = _742_fa_stereo_px.x > 0.0f;\n    bool _10638;\n    if (_10630)\n    {\n        _10638 = gl_FragCoord.x >= _742_fa_stereo_px.x;\n    }\n    else\n    {\n        _10638 = _10630;\n    }\n    float4 _10639;\n    if (_10638)\n    {\n        _10639 = _742_fa_camera_pos_r;\n    }\n    else\n    {\n        _10639 = _742_fa_camera_pos;\n    }\n    float3 _10651 = normalize(_10639.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _11566 = { fa_world_pos, _11553, fa_world_tangent, _10613, _11556, _10651, gl_FrontFacing };\n    SurfaceInput param_2 = _11566;\n    Surface _10659 = fa_standard_surface(param_2);\n    float3 _11584 = _10659.albedo;\n    float _11585 = _10659.alpha;\n    float3 _11586 = _10659.normal;\n    float _11587 = _10659.metallic;\n    float _11588 = _10659.roughness;\n    float _11589 = _10659.occlusion;\n    float3 _11590 = _10659.emission;\n    float _11591 = _10659.clearcoat;\n    float _11592 = _10659.clearcoat_roughness;\n    float3 _11593 = _10659.sheen_color;\n    float _11594 = _10659.sheen_roughness;\n    float _11595 = _10659.anisotropy;\n    float _11596 = _10659.anisotropy_rotation;\n    float _11597 = _10659.specular;\n    float _11598 = _10659.ior;\n    float3 _11599 = _10659.specular_color;\n    float _11600 = _10659.transmission;\n    float _11601 = _10659.thickness;\n    float3 _11602 = _10659.attenuation_color;\n    float _11603 = _10659.attenuation_distance;\n    float _11604 = _10659.hair;\n    float _11605 = _10659.hair_shift;\n    float _11606 = _10659.hair_secondary_shift;\n    float3 _11607 = _10659.hair_secondary_color;\n    float _11608 = _10659.hair_wrap;\n    float2 _11609 = _10659.hair_flow;\n    SurfaceInput _11574 = { fa_world_pos, _11553, fa_world_tangent, _10613, _11556, _10651, gl_FrontFacing };\n    SurfaceInput param_3 = _11574;\n    Surface param_4 = _10659;\n    surface(param_3, param_4);\n    _11584 = param_4.albedo;\n    _11585 = param_4.alpha;\n    _11586 = param_4.normal;\n    _11587 = param_4.metallic;\n    _11588 = param_4.roughness;\n    _11589 = param_4.occlusion;\n    _11590 = param_4.emission;\n    _11591 = param_4.clearcoat;\n    _11592 = param_4.clearcoat_roughness;\n    _11593 = param_4.sheen_color;\n    _11594 = param_4.sheen_roughness;\n    _11595 = param_4.anisotropy;\n    _11596 = param_4.anisotropy_rotation;\n    _11597 = param_4.specular;\n    _11598 = param_4.ior;\n    _11599 = param_4.specular_color;\n    _11600 = param_4.transmission;\n    _11601 = param_4.thickness;\n    _11602 = param_4.attenuation_color;\n    _11603 = param_4.attenuation_distance;\n    _11604 = param_4.hair;\n    _11605 = param_4.hair_shift;\n    _11606 = param_4.hair_secondary_shift;\n    _11607 = param_4.hair_secondary_color;\n    _11608 = param_4.hair_wrap;\n    _11609 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _11553;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11584 = param_7;\n    _11586 = param_8;\n    if (_742_fa_emissive.w < 0.5f)\n    {\n        Surface _11715 = { _11584, _11585, _11586, _11587, _11588, _11589, _11590, _11591, _11592, _11593, _11594, _11595, _11596, _11597, _11598, _11599, _11600, _11601, _11602, _11603, _11604, _11605, _11606, _11607, _11608, _11609 };\n        Surface param_9 = _11715;\n        float3 param_10 = _11553;\n        fa_apply_weather(param_9, param_10);\n        _11584 = param_9.albedo;\n        _11585 = param_9.alpha;\n        _11586 = param_9.normal;\n        _11587 = param_9.metallic;\n        _11588 = param_9.roughness;\n        _11589 = param_9.occlusion;\n        _11590 = param_9.emission;\n        _11591 = param_9.clearcoat;\n        _11592 = param_9.clearcoat_roughness;\n        _11593 = param_9.sheen_color;\n        _11594 = param_9.sheen_roughness;\n        _11595 = param_9.anisotropy;\n        _11596 = param_9.anisotropy_rotation;\n        _11597 = param_9.specular;\n        _11598 = param_9.ior;\n        _11599 = param_9.specular_color;\n        _11600 = param_9.transmission;\n        _11601 = param_9.thickness;\n        _11602 = param_9.attenuation_color;\n        _11603 = param_9.attenuation_distance;\n        _11604 = param_9.hair;\n        _11605 = param_9.hair_shift;\n        _11606 = param_9.hair_secondary_shift;\n        _11607 = param_9.hair_secondary_color;\n        _11608 = param_9.hair_wrap;\n        _11609 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_10622)\n    {\n        float3 _10703;\n        if (_742_fa_retro.z > 0.5f)\n        {\n            float3 param_11 = fa_vertex_color.xyz;\n            float3 _10709 = fa_srgb_to_linear(param_11);\n            _10703 = _10709;\n        }\n        else\n        {\n            _10703 = fa_vertex_color.xyz;\n        }\n        result = _10703;\n    }\n    else\n    {\n        if (_742_fa_emissive.w > 0.5f)\n        {\n            result = _11584;\n        }\n        else\n        {\n            float3 _10729 = normalize(_11586);\n            float _10736 = clamp(_11587, 0.0f, 1.0f);\n            float _10740 = clamp(_11588, 0.0500000007450580596923828125f, 1.0f);\n            float _10744 = _10740 * _10740;\n            float _10748 = _10744 * _10744;\n            float _10753 = max(dot(_10729, _10651), 9.9999997473787516355514526367188e-05f);\n            float _10759 = 1.0f - _10736;\n            float _10760 = clamp(_11600, 0.0f, 1.0f) * _10759;\n            float3 _10769 = (_11584 * _10759) * (1.0f - _10760);\n            float3 _10776 = lerp(0.039999999105930328369140625f.xxx, _11584, _10736.xxx);\n            float3 f0 = _10776;\n            SurfaceInput _11582 = { fa_world_pos, _11553, fa_world_tangent, _10613, _11556, _10651, gl_FrontFacing };\n            SurfaceInput param_12 = _11582;\n            Surface _11768 = { _11584, _11585, _11586, _11587, _11588, _11589, _11590, _11591, _11592, _11593, _11594, _11595, _11596, _11597, _11598, _11599, _11600, _11601, _11602, _11603, _11604, _11605, _11606, _11607, _11608, _11609 };\n            Surface param_13 = _11768;\n            float3 param_14 = _10729;\n            float3 param_15 = _10651;\n            float param_16 = _10736;\n            float param_17 = _10740;\n            float3 param_18 = _10776;\n            FaLayers _10792 = fa_layers_setup(param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n            f0 = param_18;\n            float3 param_19 = _10729;\n            float3 lit = (fa_indirect_diffuse(param_19) * _10769) * _11589;\n            if (_10792.on)\n            {\n                lit *= _10792.base_scale;\n            }\n            int count = fa_cl_ndir + fa_cl_local;\n            if (_742_fa_gi_px.y > 1.5f)\n            {\n                count = fa_cl_ndir;\n            }\n            float _10925;\n            for (int ln = 0; ln < count; ln++)\n            {\n                int param_20 = ln;\n                int _10833 = fa_cl_light(param_20);\n                int param_21 = _10833;\n                if (fa_baked_keep(param_21) <= 0.0f)\n                {\n                    continue;\n                }\n                bool _10847 = (_742_fa_gi_px.y > 0.5f) && (ln >= fa_cl_ndir);\n                bool _10854;\n                if (_10847)\n                {\n                    int param_22 = _10833;\n                    _10854 = !fa_light_baked(param_22);\n                }\n                else\n                {\n                    _10854 = _10847;\n                }\n                if (_10854)\n                {\n                    continue;\n                }\n                float3 sgn = _11553;\n                bool _10863 = _742_fa_leaf_a.x > 0.0f;\n                bool _10870;\n                if (_10863)\n                {\n                    int param_23 = _10833;\n                    _10870 = fa_light_type(param_23) < 2.5f;\n                }\n                else\n                {\n                    _10870 = _10863;\n                }\n                if (_10870)\n                {\n                    int param_24 = _10833;\n                    float3 param_25 = fa_world_pos;\n                    float3 param_26 = _11553;\n                    sgn = fa_leaf_shadow_normal(param_24, param_25, param_26);\n                }\n                int param_27 = _10833;\n                float3 param_28 = fa_world_pos;\n                float3 param_29 = sgn;\n                LightSample _10889 = fa_light_shadowed(param_27, param_28, param_29);\n                float _10896 = dot(_10729, _10889.direction);\n                float _10897 = max(_10896, 0.0f);\n                float _10903 = _10889.attenuation * _10889.shadow;\n                float3 _10908 = normalize(_10889.direction + _10651);\n                float _10913 = max(dot(_10729, _10908), 0.0f);\n                float _10918 = max(dot(_10651, _10908), 0.0f);\n                if (fa_light_is_area)\n                {\n                    if (_10792.on)\n                    {\n                        _10925 = _10792.f90;\n                    }\n                    else\n                    {\n                        _10925 = 1.0f;\n                    }\n                    int param_30 = _10833;\n                    float3 param_31 = fa_world_pos;\n                    float3 param_32 = _10729;\n                    float3 param_33 = _10651;\n                    float3 param_34 = _10769;\n                    float3 param_35 = f0;\n                    float param_36 = _10925;\n                    float param_37 = _10740;\n                    float param_38 = _10753;\n                    float param_39 = _10903;\n                    float3 area = fa_area_shade(param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39);\n                    if (_10792.on)\n                    {\n                        FaLayers param_40 = _10792;\n                        float3 param_41 = area;\n                        int param_42 = _10833;\n                        float3 param_43 = _10729;\n                        float3 param_44 = _10651;\n                        float3 param_45 = _10889.direction;\n                        float param_46 = _10753;\n                        float param_47 = _10903;\n                        area = fa_area_layers(param_40, param_41, param_42, param_43, param_44, param_45, param_46, param_47);\n                    }\n                    lit += (area * fa_rt_tint);\n                }\n                else\n                {\n                    if (_10792.on)\n                    {\n                        FaLayers param_48 = _10792;\n                        float3 param_49 = _10769;\n                        float3 param_50 = f0;\n                        float3 param_51 = _10729;\n                        float3 param_52 = _10651;\n                        float3 param_53 = _10889.direction;\n                        float3 param_54 = _10908;\n                        float param_55 = _10897;\n                        float param_56 = _10753;\n                        float param_57 = _10913;\n                        float param_58 = _10918;\n                        float param_59 = _10744;\n                        float param_60 = _10748;\n                        int param_61 = _10833;\n                        lit += (fa_layers_light(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60) * ((fa_light_rgb(param_61) * fa_light_tint) * _10903));\n                    }\n                    else\n                    {\n                        float _11029 = ((_10913 * _10913) * (_10748 - 1.0f)) + 1.0f;\n                        int param_62 = _10833;\n                        lit += (((_10769 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _10918, 5.0f))) * (((_10748 / ((3.1415927410125732421875f * _11029) * _11029)) * (0.5f / max(lerp((2.0f * _10897) * _10753, _10897 + _10753, _10744), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _10897))) * (fa_light_rgb(param_62) * fa_light_tint)) * (_10897 * _10903));\n                    }\n                }\n                if (_10863 && (!fa_light_is_area))\n                {\n                    float _11097 = clamp(-_10896, 0.0f, 1.0f);\n                    if (_11097 > 0.0f)\n                    {\n                        int param_63 = _10833;\n                        lit += (((_10769 * _742_fa_leaf_b.xyz) * (fa_light_rgb(param_63) * fa_light_tint)) * (((_10903 * _11097) * pow(clamp(dot(_10651, -_10889.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _742_fa_leaf_a.y)) * _742_fa_leaf_a.x));\n                    }\n                }\n            }\n            if (_742_fa_gi_px.y > 0.5f)\n            {\n                float3 param_64 = fa_world_pos;\n                float3 param_65 = _10769;\n                float3 param_66 = max(f0, 0.039999999105930328369140625f.xxx);\n                float3 _11149 = fa_rt_many(param_64, param_65, param_66);\n                lit += _11149;\n            }\n            FaLayers param_67 = _10792;\n            float3 param_68 = _10729;\n            float3 param_69 = _10651;\n            float3 param_70 = f0;\n            float param_71 = _10740;\n            float param_72 = _11589;\n            lit += fa_layers_ibl(param_67, param_68, param_69, param_70, param_71, param_72);\n            if (_10760 > 0.0f)\n            {\n                float _11174;\n                if (_10792.on)\n                {\n                    _11174 = _10792.f90;\n                }\n                else\n                {\n                    _11174 = 1.0f;\n                }\n                float _11182;\n                if (_10792.on)\n                {\n                    _11182 = _10792.base_scale;\n                }\n                else\n                {\n                    _11182 = 1.0f;\n                }\n                Surface _11795 = { _11584, _11585, _11586, _11587, _11588, _11589, _11590, _11591, _11592, _11593, _11594, _11595, _11596, _11597, _11598, _11599, _11600, _11601, _11602, _11603, _11604, _11605, _11606, _11607, _11608, _11609 };\n                Surface param_73 = _11795;\n                float3 param_74 = _10729;\n                float3 param_75 = _10651;\n                float param_76 = _10740;\n                float3 param_77 = f0;\n                float param_78 = _11174;\n                float param_79 = _11182;\n                float param_80 = _10760;\n                float param_81 = fa_tr_blend;\n                float3 _11206 = fa_transmitted(param_73, param_74, param_75, param_76, param_77, param_78, param_79, param_80, param_81);\n                fa_tr_blend = param_81;\n                lit += _11206;\n            }\n            result = lit;\n        }\n    }\n    if (!_10622)\n    {\n        result += _11590;\n    }\n    float3 param_82 = result;\n    float3 param_83 = fa_world_pos;\n    result = fa_shadow_debug(param_82, param_83);\n    bool _11227 = _742_fa_fog.w > 0.0f;\n    bool _11234;\n    if (!_11227)\n    {\n        _11234 = _742_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _11234 = _11227;\n    }\n    if (_11234)\n    {\n        bool _11250;\n        if (_10630)\n        {\n            _11250 = gl_FragCoord.x >= _742_fa_stereo_px.x;\n        }\n        else\n        {\n            _11250 = _10630;\n        }\n        float4 _11251;\n        if (_11250)\n        {\n            _11251 = _742_fa_camera_pos_r;\n        }\n        else\n        {\n            _11251 = _742_fa_camera_pos;\n        }\n        float3 _11261 = fa_world_pos - _11251.xyz;\n        float _11267 = dot(_11261, _742_fa_fog_c.xyz);\n        bool _11271 = _742_fa_fog_c.w > 0.5f;\n        float _11272;\n        if (_11271)\n        {\n            _11272 = _11267;\n        }\n        else\n        {\n            _11272 = length(_11261);\n        }\n        float _11284 = _11272 - _742_fa_fog_b.x;\n        if (_11284 > 0.0f)\n        {\n            float _11293 = _742_fa_fog.w * _11284;\n            float tau = _11293 * _11293;\n            if (_742_fa_fog_b.y > 0.0f)\n            {\n                float _11309;\n                if (_11271)\n                {\n                    _11309 = fa_world_pos.y - (_742_fa_fog_c.y * _11267);\n                }\n                else\n                {\n                    bool _11329;\n                    if (_10630)\n                    {\n                        _11329 = gl_FragCoord.x >= _742_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _11329 = _10630;\n                    }\n                    float4 _11330;\n                    if (_11329)\n                    {\n                        _11330 = _742_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _11330 = _742_fa_camera_pos;\n                    }\n                    _11309 = _11330.y;\n                }\n                float _11349 = lerp(_11309, fa_world_pos.y, clamp(_742_fa_fog_b.x / _11272, 0.0f, 1.0f));\n                float _11353 = fa_world_pos.y - _11349;\n                float _11358 = _11349 - _742_fa_fog_b.z;\n                float _11363 = fa_world_pos.y - _742_fa_fog_b.z;\n                bool _11366 = _11358 <= 0.0f;\n                bool _11367 = !_11366;\n                bool _11373;\n                if (_11367)\n                {\n                    _11373 = _742_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11373 = _11366;\n                }\n                float _11374;\n                if (_11373)\n                {\n                    _11374 = _742_fa_fog_b.y;\n                }\n                else\n                {\n                    _11374 = _742_fa_fog_b.y * exp(-min(_742_fa_fog_b.w * _11358, 80.0f));\n                }\n                bool _11401;\n                if (_11367)\n                {\n                    _11401 = _742_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11401 = _11366;\n                }\n                float _11402;\n                if (_11401)\n                {\n                    _11402 = _742_fa_fog_b.y * _11358;\n                }\n                else\n                {\n                    _11402 = (_742_fa_fog_b.y * (1.0f - exp(-min(_742_fa_fog_b.w * _11358, 80.0f)))) / _742_fa_fog_b.w;\n                }\n                bool _11427 = _11363 <= 0.0f;\n                bool _11434;\n                if (!_11427)\n                {\n                    _11434 = _742_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11434 = _11427;\n                }\n                float _11435;\n                if (_11434)\n                {\n                    _11435 = _742_fa_fog_b.y * _11363;\n                }\n                else\n                {\n                    _11435 = (_742_fa_fog_b.y * (1.0f - exp(-min(_742_fa_fog_b.w * _11363, 80.0f)))) / _742_fa_fog_b.w;\n                }\n                float _11462;\n                if (abs(_11353) < 0.001000000047497451305389404296875f)\n                {\n                    _11462 = _11374;\n                }\n                else\n                {\n                    _11462 = (_11435 - _11402) / _11353;\n                }\n                tau += (_11284 * max(_11462, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_742_fa_retro.w > 0.5f)\n            {\n                f = clamp((_11272 - _742_fa_retro_b.x) / max(_742_fa_retro_b.y - _742_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _742_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    float _11510 = fa_tr_blend;\n    float _11513 = max(_11510, min(fa_water_see, 0.980000019073486328125f));\n    fa_tr_blend = _11513;\n    if (_11513 > 0.0f)\n    {\n        float _11519 = 1.0f - fa_tr_blend;\n        result /= _11519.xxx;\n        _11585 *= _11519;\n    }\n    if (_742_fa_retro.x > 0.0f)\n    {\n        float3 param_84 = result;\n        float3 _11536 = fa_retro_depth(param_84);\n        result = _11536;\n    }\n    fa_frag_color = float4(result, _11585);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_742",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2436",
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
            "inst_name": "_742",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2436",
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
            "inst_name": "_742",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2436",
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
            "inst_name": "_742",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2436",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _200_fa_camera_pos : packoffset(c0);\n    float4 _200_fa_ambient : packoffset(c1);\n    float4 _200_fa_base_color : packoffset(c2);\n    float4 _200_fa_emissive : packoffset(c3);\n    float4 _200_fa_model_emissive : packoffset(c4);\n    float4 _200_fa_pbr : packoffset(c5);\n    float4 _200_fa_maps : packoffset(c6);\n    float4 _200_fa_fog : packoffset(c7);\n    float4 _200_fa_fog_b : packoffset(c8);\n    float4 _200_fa_fog_c : packoffset(c9);\n    float4 _200_fa_counts : packoffset(c10);\n    float4 _200_fa_env_sky : packoffset(c11);\n    float4 _200_fa_env_horizon : packoffset(c12);\n    float4 _200_fa_time : packoffset(c13);\n    float4 _200_fa_cl_vpx : packoffset(c14);\n    float4 _200_fa_cl_vpy : packoffset(c15);\n    float4 _200_fa_cl_vpw : packoffset(c16);\n    float4 _200_fa_cl_fwd : packoffset(c17);\n    float4 _200_fa_cl_grid : packoffset(c18);\n    float4 _200_fa_cl_info : packoffset(c19);\n    float4 _200_fa_layers_a : packoffset(c20);\n    float4 _200_fa_layers_b : packoffset(c21);\n    float4 _200_fa_layers_c : packoffset(c22);\n    float4 _200_fa_layers_d : packoffset(c23);\n    float4 _200_fa_ct_a : packoffset(c24);\n    float4 _200_fa_ct_b : packoffset(c25);\n    float4 _200_fa_ct_vpx : packoffset(c26);\n    float4 _200_fa_ct_vpy : packoffset(c27);\n    float4 _200_fa_ct_vpw : packoffset(c28);\n    float4 _200_fa_ct_fwd : packoffset(c29);\n    float4 _200_fa_tr_a : packoffset(c30);\n    float4 _200_fa_tr_b : packoffset(c31);\n    float4 _200_fa_probe_sh[9] : packoffset(c32);\n    float4 _200_fa_atlas : packoffset(c41);\n    float4 _200_fa_rpa_tile : packoffset(c42);\n    float4 _200_fa_rpa_pos : packoffset(c43);\n    float4 _200_fa_rpa_bx : packoffset(c44);\n    float4 _200_fa_rpa_by : packoffset(c45);\n    float4 _200_fa_rpa_bz : packoffset(c46);\n    float4 _200_fa_rpb_tile : packoffset(c47);\n    float4 _200_fa_rpb_pos : packoffset(c48);\n    float4 _200_fa_rpb_bx : packoffset(c49);\n    float4 _200_fa_rpb_by : packoffset(c50);\n    float4 _200_fa_rpb_bz : packoffset(c51);\n    float4 _200_fa_gi : packoffset(c52);\n    float4 _200_fa_gi_px : packoffset(c53);\n    float4 _200_fa_retro : packoffset(c54);\n    float4 _200_fa_retro_b : packoffset(c55);\n    float4 _200_fa_layers_e : packoffset(c56);\n    float4 _200_fa_layers_f : packoffset(c57);\n    float4 _200_fa_leaf_a : packoffset(c58);\n    float4 _200_fa_leaf_b : packoffset(c59);\n    float4 _200_fa_weather : packoffset(c60);\n    float4 _200_fa_weather2 : packoffset(c61);\n    float4 _200_fa_weather3 : packoffset(c62);\n    float4 _200_fa_weather4 : packoffset(c63);\n    float4 _200_fa_camera_pos_r : packoffset(c64);\n    float4 _200_fa_stereo_px : packoffset(c65);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_water_see;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _206;\n    if (_200_fa_retro_b.z > 0.5f)\n    {\n        _206 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _206 = uv;\n    }\n    return _206;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _183 = fa_linear_to_srgb(param);\n        c = _183;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _192 = fa_srgb_to_linear(param_1);\n            c = _192;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _68;\n    if (i.front_facing)\n    {\n        _68 = i.world_normal;\n    }\n    else\n    {\n        _68 = -i.world_normal;\n    }\n    float3 _93 = normalize(i.world_tangent.xyz - (_68 * dot(_68, i.world_tangent.xyz)));\n    float3 _121 = normalize(((_93 * m.x) + ((cross(_68, _93) * i.world_tangent.w) * m.y)) + (_68 * m.z));\n    float3 _124;\n    if (i.front_facing)\n    {\n        _124 = _121;\n    }\n    else\n    {\n        _124 = -_121;\n    }\n    return _124;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _200_fa_env_horizon.w);\n    float param = _200_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _259 = fa_tex_fix(param_2, param_3);\n    float4 _976 = base_t;\n    _976.x = _259.x;\n    _976.y = _259.y;\n    _976.z = _259.z;\n    base_t = _976;\n    float4 _275 = (_976 * _200_fa_base_color) * i.vertex_color;\n    float3 _919 = i.world_normal;\n    float2 _942 = 0.0f.xx;\n    if (_200_fa_maps.z > 0.5f)\n    {\n        float param_4 = _200_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _200_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _314 = fa_tex_fix(param_6, param_7);\n        float3 m = (_314 * 2.0f) - 1.0f.xxx;\n        bool _322 = _200_fa_layers_f.w > 0.5f;\n        bool _329;\n        if (_322)\n        {\n            _329 = _200_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _329 = _322;\n        }\n        if (_329)\n        {\n            _942 = m.xy;\n        }\n        else\n        {\n            float3 _338 = m;\n            float2 _340 = _338.xy * _200_fa_maps.x;\n            float3 _984 = _338;\n            _984.x = _340.x;\n            _984.y = _340.y;\n            m = _984;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _984;\n            _919 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _200_fa_env_horizon.w);\n    float param_10 = _200_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _371 = fa_tex_fix(param_12, param_13);\n    float4 _987 = mrt;\n    _987.x = _371.x;\n    _987.y = _371.y;\n    _987.z = _371.z;\n    mrt = _987;\n    float4 _403 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _200_fa_env_horizon.w);\n    float param_14 = _200_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _403.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _415 = fa_tex_fix(param_16, param_17);\n    float param_18 = _200_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _200_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _447 = fa_tex_fix(param_20, param_21);\n    float _924 = _200_fa_layers_a.x;\n    float _925 = _200_fa_layers_a.y;\n    float _928 = _200_fa_layers_a.z;\n    float _927 = _200_fa_layers_b.w;\n    float _930 = _200_fa_layers_c.x;\n    if (_200_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_200_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _924 *= _415.y;\n            _925 *= _415.z;\n            _927 *= _403.w;\n        }\n        if (_200_fa_layers_c.z > 1.5f)\n        {\n            _928 *= mrt.x;\n            _930 *= mrt.w;\n        }\n    }\n    Surface _969 = { _275.xyz, _275.w, _919, clamp(_200_fa_pbr.x * _371.z, 0.0f, 1.0f), clamp(_200_fa_pbr.y * _371.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_200_fa_maps.y * (_415.x - 1.0f)), _200_fa_emissive.xyz + (_200_fa_model_emissive.xyz * _447), _924, _925, _200_fa_layers_b.xyz, _927, _928, _200_fa_layers_a.w, _930, _200_fa_layers_c.y, _200_fa_layers_d.xyz, _200_fa_tr_a.x, _200_fa_tr_a.y, _200_fa_tr_b.xyz, _200_fa_tr_a.z, _200_fa_layers_e.x, _200_fa_layers_e.y, _200_fa_layers_e.z, _200_fa_layers_f.xyz, _200_fa_layers_e.w, _942 };\n    return _969;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _790 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _790 = -_790;\n    }\n    float2 param = fa_uv;\n    float2 _617 = fa_retro_uv(param);\n    bool _625 = _200_fa_stereo_px.x > 0.0f;\n    bool _633;\n    if (_625)\n    {\n        _633 = gl_FragCoord.x >= _200_fa_stereo_px.x;\n    }\n    else\n    {\n        _633 = _625;\n    }\n    float4 _634;\n    if (_633)\n    {\n        _634 = _200_fa_camera_pos_r;\n    }\n    else\n    {\n        _634 = _200_fa_camera_pos;\n    }\n    float3 _647 = normalize(_634.xyz - fa_world_pos);\n    SurfaceInput _803 = { fa_world_pos, _790, fa_world_tangent, _617, fa_vertex_color, _647, gl_FrontFacing };\n    SurfaceInput param_1 = _803;\n    SurfaceInput _811 = { fa_world_pos, _790, fa_world_tangent, _617, fa_vertex_color, _647, gl_FrontFacing };\n    SurfaceInput param_2 = _811;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _662 = normalize(param_3.normal);\n    float3 _677 = normalize(float3(dot(fa_pre_r0, _662), dot(fa_pre_r1, _662), dot(fa_pre_r2, _662)));\n    float _689 = _677.z;\n    float2 e = _677.xy / ((abs(_677.x) + abs(_677.y)) + abs(_689)).xx;\n    if (_689 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _732 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _739;\n    if (_732)\n    {\n        _739 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _739 = _732;\n    }\n    if (_739)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_200",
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
            "inst_name": "_200",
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
            "inst_name": "_200",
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
            "inst_name": "_200",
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
