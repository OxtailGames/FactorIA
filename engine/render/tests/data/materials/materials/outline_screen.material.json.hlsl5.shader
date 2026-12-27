{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "54c2d2d049bb631435358fc61075b2f02188874b6784bb426df2f8527ff0b82b",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _5125[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _725_fa_camera_pos : packoffset(c0);\n    float4 _725_fa_ambient : packoffset(c1);\n    float4 _725_fa_base_color : packoffset(c2);\n    float4 _725_fa_emissive : packoffset(c3);\n    float4 _725_fa_model_emissive : packoffset(c4);\n    float4 _725_fa_pbr : packoffset(c5);\n    float4 _725_fa_maps : packoffset(c6);\n    float4 _725_fa_fog : packoffset(c7);\n    float4 _725_fa_fog_b : packoffset(c8);\n    float4 _725_fa_fog_c : packoffset(c9);\n    float4 _725_fa_counts : packoffset(c10);\n    float4 _725_fa_env_sky : packoffset(c11);\n    float4 _725_fa_env_horizon : packoffset(c12);\n    float4 _725_fa_time : packoffset(c13);\n    float4 _725_fa_cl_vpx : packoffset(c14);\n    float4 _725_fa_cl_vpy : packoffset(c15);\n    float4 _725_fa_cl_vpw : packoffset(c16);\n    float4 _725_fa_cl_fwd : packoffset(c17);\n    float4 _725_fa_cl_grid : packoffset(c18);\n    float4 _725_fa_cl_info : packoffset(c19);\n    float4 _725_fa_layers_a : packoffset(c20);\n    float4 _725_fa_layers_b : packoffset(c21);\n    float4 _725_fa_layers_c : packoffset(c22);\n    float4 _725_fa_layers_d : packoffset(c23);\n    float4 _725_fa_ct_a : packoffset(c24);\n    float4 _725_fa_ct_b : packoffset(c25);\n    float4 _725_fa_ct_vpx : packoffset(c26);\n    float4 _725_fa_ct_vpy : packoffset(c27);\n    float4 _725_fa_ct_vpw : packoffset(c28);\n    float4 _725_fa_ct_fwd : packoffset(c29);\n    float4 _725_fa_tr_a : packoffset(c30);\n    float4 _725_fa_tr_b : packoffset(c31);\n    float4 _725_fa_probe_sh[9] : packoffset(c32);\n    float4 _725_fa_atlas : packoffset(c41);\n    float4 _725_fa_rpa_tile : packoffset(c42);\n    float4 _725_fa_rpa_pos : packoffset(c43);\n    float4 _725_fa_rpa_bx : packoffset(c44);\n    float4 _725_fa_rpa_by : packoffset(c45);\n    float4 _725_fa_rpa_bz : packoffset(c46);\n    float4 _725_fa_rpb_tile : packoffset(c47);\n    float4 _725_fa_rpb_pos : packoffset(c48);\n    float4 _725_fa_rpb_bx : packoffset(c49);\n    float4 _725_fa_rpb_by : packoffset(c50);\n    float4 _725_fa_rpb_bz : packoffset(c51);\n    float4 _725_fa_gi : packoffset(c52);\n    float4 _725_fa_gi_px : packoffset(c53);\n    float4 _725_fa_retro : packoffset(c54);\n    float4 _725_fa_retro_b : packoffset(c55);\n    float4 _725_fa_layers_e : packoffset(c56);\n    float4 _725_fa_layers_f : packoffset(c57);\n    float4 _725_fa_leaf_a : packoffset(c58);\n    float4 _725_fa_leaf_b : packoffset(c59);\n    float4 _725_fa_weather : packoffset(c60);\n    float4 _725_fa_weather2 : packoffset(c61);\n    float4 _725_fa_weather3 : packoffset(c62);\n    float4 _725_fa_weather4 : packoffset(c63);\n    float4 _725_fa_camera_pos_r : packoffset(c64);\n    float4 _725_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2419_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2419_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2419_fa_shadow_info[4] : packoffset(c20);\n    float4 _2419_fa_shadow_split : packoffset(c24);\n    float4 _2419_fa_shadow_cfg : packoffset(c25);\n    float4 _2419_fa_shadow_bias : packoffset(c26);\n    float4 _2419_fa_shadow_eye : packoffset(c27);\n    float4 _2419_fa_shadow_fwd : packoffset(c28);\n    float4 _2419_fa_shadow_lcfg : packoffset(c29);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8316;\n    if (_725_fa_retro_b.z > 0.5f)\n    {\n        _8316 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8316 = uv;\n    }\n    return _8316;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1683 = _725_fa_cl_info.x < 0.0f;\n    bool _1690;\n    if (!_1683)\n    {\n        _1690 = _725_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1690 = _1683;\n    }\n    bool _1698;\n    if (!_1690)\n    {\n        _1698 = _725_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1698 = _1690;\n    }\n    bool _1705;\n    if (!_1698)\n    {\n        _1705 = _725_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1705 = _1698;\n    }\n    bool _1712;\n    if (!_1705)\n    {\n        _1712 = _725_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1712 = _1705;\n    }\n    if (_1712)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1722 = float4(world_pos, 1.0f);\n    float _1728 = dot(_725_fa_cl_vpw, _1722);\n    if (!(_1728 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1750 = float2(dot(_725_fa_cl_vpx, _1722), dot(_725_fa_cl_vpy, _1722)) / _1728.xx;\n    int _1754 = int(_725_fa_cl_grid.x);\n    int _1758 = int(_725_fa_cl_grid.y);\n    int param = (int(_725_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_725_fa_cl_fwd.xyz, world_pos) + _725_fa_cl_fwd.w, _725_fa_cl_grid.w) / _725_fa_cl_grid.w) * _725_fa_cl_grid.z)), 0, int(_725_fa_cl_info.y) - 1) * _1758) + clamp(int(floor(((_1750.y * 0.5f) + 0.5f) * _725_fa_cl_grid.y)), 0, _1758 - 1)) * _1754)) + clamp(int(floor(((_1750.x * 0.5f) + 0.5f) * _725_fa_cl_grid.x)), 0, _1754 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1834 = fa_cluster_texel(param);\n    return int2(int(_1834.x), int(_1834.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _7071 = dot(_725_fa_ct_fwd.xyz, world_pos) + _725_fa_ct_fwd.w;\n    float _7074 = fwidth(_7071);\n    bool _7077 = _725_fa_ct_b.y > 0.5f;\n    bool _7084;\n    if (!_7077)\n    {\n        _7084 = _725_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7084 = _7077;\n    }\n    if (_7084)\n    {\n        fa_rt_slope = min(1.5f * _7074, 0.100000001490116119384765625f * _7071);\n    }\n    fa_cl_ndir = int(_725_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7100 = fa_cluster_lookup(param);\n    fa_cl_slot = _7100.x;\n    fa_cl_local = _7100.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8300 = fa_linear_to_srgb(param);\n        c = _8300;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8308 = fa_srgb_to_linear(param_1);\n            c = _8308;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _609;\n    if (i.front_facing)\n    {\n        _609 = i.world_normal;\n    }\n    else\n    {\n        _609 = -i.world_normal;\n    }\n    float3 _633 = normalize(i.world_tangent.xyz - (_609 * dot(_609, i.world_tangent.xyz)));\n    float3 _660 = normalize(((_633 * m.x) + ((cross(_609, _633) * i.world_tangent.w) * m.y)) + (_609 * m.z));\n    float3 _663;\n    if (i.front_facing)\n    {\n        _663 = _660;\n    }\n    else\n    {\n        _663 = -_660;\n    }\n    return _663;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _725_fa_env_horizon.w);\n    float param = _725_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8462 = fa_tex_fix(param_2, param_3);\n    float4 _11919 = base_t;\n    _11919.x = _8462.x;\n    _11919.y = _8462.y;\n    _11919.z = _8462.z;\n    base_t = _11919;\n    float4 _8476 = (_11919 * _725_fa_base_color) * i.vertex_color;\n    float3 _11641 = i.world_normal;\n    float2 _11664 = 0.0f.xx;\n    if (_725_fa_maps.z > 0.5f)\n    {\n        float param_4 = _725_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _725_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8511 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8511 * 2.0f) - 1.0f.xxx;\n        bool _8518 = _725_fa_layers_f.w > 0.5f;\n        bool _8525;\n        if (_8518)\n        {\n            _8525 = _725_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8525 = _8518;\n        }\n        if (_8525)\n        {\n            _11664 = m.xy;\n        }\n        else\n        {\n            float3 _8534 = m;\n            float2 _8536 = _8534.xy * _725_fa_maps.x;\n            float3 _11927 = _8534;\n            _11927.x = _8536.x;\n            _11927.y = _8536.y;\n            m = _11927;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _11927;\n            _11641 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _725_fa_env_horizon.w);\n    float param_10 = _725_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8566 = fa_tex_fix(param_12, param_13);\n    float4 _11930 = mrt;\n    _11930.x = _8566.x;\n    _11930.y = _8566.y;\n    _11930.z = _8566.z;\n    mrt = _11930;\n    float4 _8596 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _725_fa_env_horizon.w);\n    float param_14 = _725_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _8596.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8607 = fa_tex_fix(param_16, param_17);\n    float param_18 = _725_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _725_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8639 = fa_tex_fix(param_20, param_21);\n    float _11646 = _725_fa_layers_a.x;\n    float _11647 = _725_fa_layers_a.y;\n    float _11650 = _725_fa_layers_a.z;\n    float _11649 = _725_fa_layers_b.w;\n    float _11652 = _725_fa_layers_c.x;\n    if (_725_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_725_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _11646 *= _8607.y;\n            _11647 *= _8607.z;\n            _11649 *= _8596.w;\n        }\n        if (_725_fa_layers_c.z > 1.5f)\n        {\n            _11650 *= mrt.x;\n            _11652 *= mrt.w;\n        }\n    }\n    Surface _11691 = { _8476.xyz, _8476.w, _11641, clamp(_725_fa_pbr.x * _8566.z, 0.0f, 1.0f), clamp(_725_fa_pbr.y * _8566.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_725_fa_maps.y * (_8607.x - 1.0f)), _725_fa_emissive.xyz + (_725_fa_model_emissive.xyz * _8639), _11646, _11647, _725_fa_layers_b.xyz, _11649, _11650, _725_fa_layers_a.w, _11652, _725_fa_layers_c.y, _725_fa_layers_d.xyz, _725_fa_tr_a.x, _725_fa_tr_a.y, _725_fa_tr_b.xyz, _725_fa_tr_a.z, _725_fa_layers_e.x, _725_fa_layers_e.y, _725_fa_layers_e.z, _725_fa_layers_f.xyz, _725_fa_layers_e.w, _11664 };\n    return _11691;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1914 = rect.zw - rect.xy;\n    float2 _1918 = _1914 * atlas;\n    float2 _1922 = ddx * _1918;\n    float2 _1926 = ddy * _1918;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1914), clamp(0.5f * log2(max(max(dot(_1922, _1922), dot(_1926, _1926)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1959 = _725_fa_counts.y < 0.5f;\n    bool _1966;\n    if (!_1959)\n    {\n        _1966 = _725_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1966 = _1959;\n    }\n    if (_1966)\n    {\n        return;\n    }\n    float3 _1972 = ddx(world_pos);\n    float3 _1975 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1979 = fa_cluster_texel(param);\n    int _1983 = int(_1979.w);\n    if (_1983 < 1)\n    {\n        return;\n    }\n    int _1993 = int(_725_fa_counts.y + 0.5f);\n    int param_1 = _1993;\n    float4 _1997 = fa_light_texel(param_1);\n    float2 _2000 = _1997.yz;\n    int _2004 = int(_1997.w);\n    int param_2 = _1993 + 1;\n    float4 _2009 = fa_light_texel(param_2);\n    float _2010 = _2009.x;\n    int _2016 = int(_725_fa_counts.w + 0.5f) - 1;\n    int _2020 = int(_1979.z);\n    float3 _2285;\n    for (int k = 0; k < _1983; k++)\n    {\n        int _2033 = _2020 + k;\n        int param_3 = _2004 + (_2033 >> 2);\n        int _2050 = (_1993 + 2) + (int(fa_light_texel(param_3)[_2033 & 3]) * 7);\n        int param_4 = _2050 + 6;\n        float4 _2055 = fa_light_texel(param_4);\n        if (((int(_2055.w + 0.5f) >> _2016) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2050;\n        float4 _2070 = fa_light_texel(param_5);\n        int param_6 = _2050 + 1;\n        float4 _2075 = fa_light_texel(param_6);\n        int param_7 = _2050 + 2;\n        float4 _2080 = fa_light_texel(param_7);\n        float3 _2083 = _2070.xyz;\n        float _2088 = dot(_2083, world_pos) + _2070.w;\n        float3 _2090 = _2075.xyz;\n        float _2095 = dot(_2090, world_pos) + _2075.w;\n        float3 _2097 = _2080.xyz;\n        float _2102 = dot(_2097, world_pos) + _2080.w;\n        bool _2107 = abs(_2088) > 0.5f;\n        bool _2115;\n        if (!_2107)\n        {\n            _2115 = abs(_2095) > 0.5f;\n        }\n        else\n        {\n            _2115 = _2107;\n        }\n        bool _2123;\n        if (!_2115)\n        {\n            _2123 = abs(_2102) > 0.5f;\n        }\n        else\n        {\n            _2123 = _2115;\n        }\n        if (_2123)\n        {\n            continue;\n        }\n        float _2138 = clamp(dot(geo_normal, normalize(_2097)) * _2055.z, 0.0f, 1.0f);\n        if (_2138 <= 0.0f)\n        {\n            continue;\n        }\n        float _2158 = (clamp((0.5f - abs(_2102)) * 10.0f, 0.0f, 1.0f) * _2138) * _2055.x;\n        float2 _2166 = float2(_2088 + 0.5f, 0.5f - _2095);\n        float2 _2176 = float2(dot(_2083, _1972), dot(_2090, _1972));\n        float2 _2186 = float2(dot(_2083, _1975), dot(_2090, _1975));\n        int param_8 = _2050 + 5;\n        float4 _2191 = fa_light_texel(param_8);\n        int param_9 = _2050 + 3;\n        float4 _2196 = fa_light_texel(param_9);\n        int param_10 = _2050 + 4;\n        float4 _2201 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2191.xyz;\n        bool _2211 = _2196.z > _2196.x;\n        if (_2211)\n        {\n            float4 param_11 = _2196;\n            float2 param_12 = _2166;\n            float2 param_13 = _2000;\n            float2 param_14 = _2176;\n            float2 param_15 = _2186;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2010 > 0.5f) && (_2010 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2237 = fa_dc_to_linear(param_16);\n                float4 _11742 = tx;\n                _11742.x = _2237.x;\n                _11742.y = _2237.y;\n                _11742.z = _2237.z;\n                tx = _11742;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2158 * tex_a) * _2191.w, 0.0f, 1.0f).xxx);\n        if (_2201.z > _2201.x)\n        {\n            float4 param_17 = _2201;\n            float2 param_18 = _2166;\n            float2 param_19 = _2000;\n            float2 param_20 = _2176;\n            float2 param_21 = _2186;\n            float4 _2281 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2010 > 1.5f)\n            {\n                float3 param_22 = _2281.xyz;\n                float3 _2291 = fa_dc_to_srgb(param_22);\n                _2285 = _2291;\n            }\n            else\n            {\n                _2285 = _2281.xyz;\n            }\n            float3 _2300 = (_2285 * 2.0f) - 1.0f.xxx;\n            float2 _2305 = _2300.xy * _2055.y;\n            float3 _2327 = (normalize(_2083) * _2305.x) + (normalize(_2090) * _2305.y);\n            float3 _2330 = normalize(normal);\n            normal = normalize(lerp(_2330, normalize((_2330 * max(_2300.z, 0.0500000007450580596923828125f)) + (_2327 - (_2330 * dot(_2330, _2327)))), clamp(_2158 * (_2211 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _8968 = ix < org.x;\n    bool _8977;\n    if (!_8968)\n    {\n        _8977 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8977 = _8968;\n    }\n    bool _8985;\n    if (!_8977)\n    {\n        _8985 = iz < org.y;\n    }\n    else\n    {\n        _8985 = _8977;\n    }\n    bool _8994;\n    if (!_8985)\n    {\n        _8994 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8994 = _8985;\n    }\n    if (_8994)\n    {\n        return 0.0f;\n    }\n    int _9004 = ((ix & 31) * 32) + (iz & 31);\n    int _9009 = base + (_9004 >> 2);\n    float4 _9020 = fa_light_tex.Load(int3(int2(_9009 & 1023, _9009 >> 10), 0));\n    int _9023 = _9004 & 3;\n    float _9027;\n    if (_9023 == 0)\n    {\n        _9027 = _9020.x;\n    }\n    else\n    {\n        float _9035;\n        if (_9023 == 1)\n        {\n            _9035 = _9020.y;\n        }\n        else\n        {\n            float _9043;\n            if (_9023 == 2)\n            {\n                _9043 = _9020.z;\n            }\n            else\n            {\n                _9043 = _9020.w;\n            }\n            _9035 = _9043;\n        }\n        _9027 = _9035;\n    }\n    return float(y < (_9027 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_725_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _9073 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _9078 = _9073.xz - 0.5f.xx;\n    float2 _9081 = floor(_9078);\n    float2 _9085 = _9078 - _9081;\n    int _9089 = int(_9081.x);\n    int _9093 = int(_9081.y);\n    int _9097 = int(_725_fa_weather3.x);\n    int2 _9105 = int2(int(_725_fa_weather3.y), int(_725_fa_weather3.z));\n    int param = _9089;\n    int param_1 = _9093;\n    float _9113 = _9073.y;\n    float param_2 = _9113;\n    int param_3 = _9097;\n    int2 param_4 = _9105;\n    int _9121 = _9089 + 1;\n    int param_5 = _9121;\n    int param_6 = _9093;\n    float param_7 = _9113;\n    int param_8 = _9097;\n    int2 param_9 = _9105;\n    int _9135 = _9093 + 1;\n    int param_10 = _9089;\n    int param_11 = _9135;\n    float param_12 = _9113;\n    int param_13 = _9097;\n    int2 param_14 = _9105;\n    int param_15 = _9121;\n    int param_16 = _9135;\n    float param_17 = _9113;\n    int param_18 = _9097;\n    int2 param_19 = _9105;\n    float _9165 = _9085.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9165), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9165), _9085.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _725_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _8755 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _8765 = _8755 + dot(_8755, _8755.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_8765.x + _8765.y) * _8765.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _8779 = floor(p);\n    float2 _8782 = frac(p);\n    float2 _8790 = (_8782 * _8782) * (3.0f.xx - (_8782 * 2.0f));\n    float2 _8795 = mod(_8779, period.xx);\n    float2 _8802 = mod(_8779 + 1.0f.xx, period.xx);\n    float2 param = _8795;\n    float2 param_1 = float2(_8802.x, _8795.y);\n    float _8814 = _8790.x;\n    float2 param_2 = float2(_8795.x, _8802.y);\n    float2 param_3 = _8802;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _8814), lerp(fa_hash21(param_2), fa_hash21(param_3), _8814), _8790.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _8857 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_8857 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _8865 = xz * 3.0f;\n    float2 _8871 = mod(floor(_8865), 3840.0f.xx);\n    float2 param = _8871 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _8889 = frac(_8865) - 0.5f.xx;\n    float2 param_1 = _8871 + 3.0f.xx;\n    float2 param_2 = _8871 + 29.0f.xx;\n    float2 _8907 = _8889 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _8871 + 17.0f.xx;\n    float _8919 = frac((_725_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _8922 = length(_8907);\n    float _8927 = _8922 - (_8919 * 0.3499999940395355224609375f);\n    return (_8907 / max(_8922, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_8927 * 70.0f) * (((1.0f - _8919) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_8927)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_8889.x), abs(_8889.y))))) * _8857);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _9181 = clamp(_725_fa_weather.x, 0.0f, 1.0f);\n    float wet = _9181;\n    float _9185 = clamp(_725_fa_weather.y, 0.0f, 1.0f);\n    float snow = _9185;\n    float _9189 = clamp(_725_fa_weather.w, 0.0f, 1.0f);\n    float pud = _9189;\n    if (((_9181 <= 0.0f) && (_9185 <= 0.0f)) && (_9189 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9207 = 1.0f - fa_shelter(param);\n    float _9209 = wet;\n    float _9210 = _9209 * _9207;\n    wet = _9210;\n    float _9212 = snow;\n    float _9213 = _9212 * _9207;\n    snow = _9213;\n    float _9215 = pud;\n    float _9216 = _9215 * _9207;\n    pud = _9216;\n    if (((_9210 <= 0.0f) && (_9213 <= 0.0f)) && (_9216 <= 0.0f))\n    {\n        return;\n    }\n    float3 _9231 = s.normal;\n    float _9235 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_9231).y);\n    float _9238 = s.metallic;\n    float _9240 = 1.0f - clamp(_9238, 0.0f, 1.0f);\n    float _9244 = 1.0f - _9235;\n    float _9245 = wet * _9244;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9245) * _9240));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9245);\n    float _9268 = (0.300000011920928955078125f * _9245) * _9240;\n    if (_9268 > s.clearcoat)\n    {\n        s.clearcoat = _9268;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9281;\n    if (pud > 0.0f)\n    {\n        _9281 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9281 = 0.0f;\n    }\n    if (_9281 > 0.0f)\n    {\n        float2 _9299 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _9299 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_9299 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _9332 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _9281) * _9244;\n        if (_9332 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _9332.xxx);\n            float _9347 = clamp(_725_fa_weather2.x, 0.0f, 1.0f);\n            if (_9347 > 0.0f)\n            {\n                float2 param_5 = _9299;\n                float param_6 = _9347;\n                float param_7 = fa_footprint;\n                float2 _9359 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_9359.x, 0.0f, _9359.y) * _9332);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _9332));\n            s.metallic *= (1.0f - _9332);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _9332);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _9332);\n            s.clearcoat = max(s.clearcoat, _9332);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_725_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_9235 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9244;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _9235);\n    s.clearcoat *= _9244;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5050 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _5058 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _5061 = int(_5050);\n    int _5064 = int(_5058);\n    float _5074 = _5058 - float(_5064);\n    int _5129 = (_5061 * 9) + _5064;\n    int _5149 = ((_5061 + 1) * 9) + _5064;\n    return lerp(lerp(_5125[_5129], _5125[_5129 + 1], _5074), lerp(_5125[_5149], _5125[_5149 + 1], _5074), _5050 - float(_5061));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _11550 = false;\n    float _11551 = 1.0f;\n    float _11552 = 1.0f;\n    float _11553 = 1.0f;\n    float _11554 = 0.0f;\n    float _11555 = 0.0f;\n    float _11556 = 0.0f;\n    float _11557 = 0.0f;\n    float _11559 = 1.0f;\n    bool _11560 = false;\n    float3 _11561 = 0.0f.xxx;\n    float _11562 = 1.0f;\n    float _11563 = 1.0f;\n    float _11564 = 1.0f;\n    float _11565 = 0.0f;\n    float _11566 = 0.0f;\n    float3 _11567 = float3(1.0f, 0.0f, 0.0f);\n    float3 _11568 = float3(0.0f, 0.0f, 1.0f);\n    float _11569 = 1.0f;\n    float _11570 = 1.0f;\n    bool _11571 = false;\n    float _11572 = 0.0f;\n    float3 _11573 = float3(1.0f, 0.0f, 0.0f);\n    float _11574 = 0.0f;\n    float _11575 = 0.0f;\n    float3 _11576 = 1.0f.xxx;\n    float _11577 = 0.0f;\n    float _5209 = clamp(s.specular, 0.0f, 1.0f);\n    float _5213 = clamp(s.ior, 1.0f, 3.0f);\n    bool _5218 = (_5209 != 1.0f) || (_5213 != 1.5f);\n    bool _5227;\n    if (!_5218)\n    {\n        _5227 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _5227 = _5218;\n    }\n    if (_5227)\n    {\n        float _5235 = (_5213 - 1.0f) / (_5213 + 1.0f);\n        f0 = lerp(min((_5235 * _5235).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _5209, s.albedo, metallic.xxx);\n        _11551 = lerp(_5209, 1.0f, metallic);\n        _11550 = true;\n    }\n    float _5262 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_5262 > 0.0f)\n    {\n        float _5270 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _11554 = _5262;\n        _11555 = _5270;\n        float _5277 = _5270 * _5270;\n        _11556 = _5277;\n        _11557 = _5277 * _5277;\n        float _5289 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _11559 = _5289;\n        _11552 = 1.0f - (_5262 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5289, 0.0f, 1.0f), 5.0f))));\n        _11550 = true;\n    }\n    float3 _5308 = max(s.sheen_color, 0.0f.xxx);\n    float _5317 = max(_5308.x, max(_5308.y, _5308.z));\n    if (_5317 > 0.0f)\n    {\n        float _5325 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _11560 = true;\n        _11561 = _5308;\n        _11562 = _5325;\n        _11563 = _5325 * _5325;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _5325;\n        float _5342 = fa_sheen_albedo(param, param_1);\n        _11565 = _5342;\n        _11564 = 1.0f - min(_5317 * _5342, 1.0f);\n        _11550 = true;\n    }\n    _11553 = _11552 * _11564;\n    float _5361 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5361 != 0.0f)\n    {\n        float3 _5376 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5376;\n        if (dot(_5376, _5376) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5388 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5388.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5388.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5388.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5392 = t;\n        float3 _5393 = normalize(_5392);\n        t = _5393;\n        float3 _5418 = normalize((_5393 * cos(s.anisotropy_rotation)) + ((cross(n, _5393) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _11567 = _5418;\n        _11568 = cross(n, _5418);\n        float _5428 = roughness * roughness;\n        float _5434 = lerp(_5428, 1.0f, _5361 * _5361);\n        bool _5436 = _5361 > 0.0f;\n        _11569 = _5436 ? _5434 : _5428;\n        _11570 = _5436 ? _5428 : _5434;\n        _11566 = _5361;\n        _11550 = true;\n    }\n    float _5453 = clamp(s.hair, 0.0f, 1.0f);\n    if (_5453 > 0.0f)\n    {\n        float3 _5468 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5468;\n        if (dot(_5468, _5468) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5479 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_5479.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5479.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5479.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5483 = t_1;\n        float3 _5484 = normalize(_5483);\n        t_1 = _5484;\n        float3 _5493 = cross(n, _5484) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _11573 = normalize((t_1 * s.hair_flow.x) + (_5493 * s.hair_flow.y));\n        }\n        else\n        {\n            _11573 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5493 * sin(s.anisotropy_rotation)));\n        }\n        _11571 = true;\n        _11572 = _5453;\n        _11574 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _11575 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _11576 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _11577 = clamp(s.hair_wrap, 0.0f, 1.0f) * _5453;\n        _11550 = true;\n    }\n    FaLayers _11606 = { _11550, _11551, _11552, _11553, _11554, _11555, _11556, _11557, i.world_normal, _11559, _11560, _11561, _11562, _11563, _11564, _11565, _11566, _11567, _11568, _11569, _11570, _11571, _11572, _11573, _11574, _11575, _11576, _11577 };\n    return _11606;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4264_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4264_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_725_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4205 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4205;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_725_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _4861 = (1.0f - _725_fa_rpa_tile.w) - _725_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _4866 = _725_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_4861 > 0.0005000000237487256526947021484375f)\n    {\n        if (_4866)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _725_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4861;\n            }\n        }\n        else\n        {\n            amb = _725_fa_ambient.xyz * _4861;\n        }\n    }\n    bool _4917 = _725_fa_rpa_tile.w > 0.0f;\n    if (_4917)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _725_fa_rpa_tile.xy;\n            float param_4 = _725_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _725_fa_rpa_tile.w);\n        }\n    }\n    bool _4948 = _725_fa_rpb_tile.w > 0.0f;\n    if (_4948)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _725_fa_rpb_tile.xy;\n            float param_7 = _725_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _725_fa_rpb_tile.w);\n        }\n    }\n    if ((_4866 || _4917) || _4948)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _4225 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _4228 = _4225.x;\n    float _4230 = _4225.z;\n    float2 e = float2(_4228, _4230);\n    if (_4225.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_4230)) * ((_4228 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_4228)) * ((_4230 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _9448 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _9453 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _9458 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _9463 = fa_light_texel(param_3);\n    bool _9466 = _9463.z < 0.5f;\n    bool _9474;\n    if (!_9466)\n    {\n        _9474 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _9474 = _9466;\n    }\n    if (_9474)\n    {\n        return 0.0f.xxx;\n    }\n    float _9481 = max(_9448.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9484 = _9453.xyz;\n    float3 _9488 = _9448.xyz;\n    float3 _9492 = (fa_world_pos - _9488) / _9481.xxx;\n    float3 _9501 = min(_9492 + 0.5f.xxx, (_9484 - 0.5f.xxx) - _9492);\n    float _9510 = min(_9501.x, min(_9501.y, _9501.z));\n    if (!(_9510 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9525 = _9484 - 1.0f.xxx;\n    float3 _9526 = clamp(_9492, 0.0f.xxx, _9525);\n    float3 _9534 = min(floor(_9526), max(_9484 - 2.0f.xxx, 0.0f.xxx));\n    float3 _9538 = _9526 - _9534;\n    float3 _9549 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _9481));\n    int _9554 = int(_9458.y + 0.5f);\n    float _9559 = 0.3257350027561187744140625f * n.y;\n    float _9563 = 0.3257350027561187744140625f * n.z;\n    float _9567 = 0.3257350027561187744140625f * n.x;\n    float _9574 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9581 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9590 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9597 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9610 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _9617 = 8 + int(_9463.w);\n    float _9644;\n    float _9657;\n    float _9671;\n    for (int k = 0; k < _9617; k++)\n    {\n        float _9630 = float(k & 1);\n        float _9634 = float((k >> 1) & 1);\n        float _9638 = float((k >> 2) & 1);\n        if (_9630 > 0.5f)\n        {\n            _9644 = _9538.x;\n        }\n        else\n        {\n            _9644 = 1.0f - _9538.x;\n        }\n        if (_9634 > 0.5f)\n        {\n            _9657 = _9538.y;\n        }\n        else\n        {\n            _9657 = 1.0f - _9538.y;\n        }\n        if (_9638 > 0.5f)\n        {\n            _9671 = _9538.z;\n        }\n        else\n        {\n            _9671 = 1.0f - _9538.z;\n        }\n        float _9681 = (_9644 * _9657) * _9671;\n        if (!(_9681 > 0.0f))\n        {\n            continue;\n        }\n        float3 _9694 = min(_9534 + float3(_9630, _9634, _9638), _9525);\n        int _9714 = int(((_9458.x + _9694.x) + (_9453.x * (_9694.y + (_9453.y * _9694.z)))) + 0.5f);\n        float2 _9729 = float2(float(_9714 % _9554) * 10.0f, 1024.0f + (float(_9714 / _9554) * 11.0f));\n        float2 param_4 = _9729 + float2(9.5f, 10.5f);\n        float4 _9737 = fa_gi_fetch(param_4);\n        bool _9740 = _9737.y < 0.5f;\n        bool _9749;\n        if (!_9740)\n        {\n            _9749 = _9737.x > _9463.y;\n        }\n        else\n        {\n            _9749 = _9740;\n        }\n        if (_9749)\n        {\n            continue;\n        }\n        float3 _9761 = _9549 - (_9488 + (_9694 * _9481));\n        float _9764 = length(_9761);\n        float3 _9770 = _9761 / max(_9764, 9.9999997473787516355514526367188e-05f).xxx;\n        float _9780 = max(9.9999997473787516355514526367188e-05f, (dot(-_9770, n) + 1.0f) * 0.5f);\n        float w = _9681 * (_9780 * _9780);\n        float3 param_5 = _9770;\n        float2 param_6 = (_9729 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _9799 = fa_gi_fetch(param_6);\n        float _9806 = _9764 / max(_9458.z, 9.9999997473787516355514526367188e-05f);\n        float _9809 = _9799.x;\n        if (_9806 > _9809)\n        {\n            float _9822 = max(_9799.y - (_9809 * _9809), 0.0f);\n            float _9827 = _9806 - _9809;\n            float _9836 = _9822 / max(_9822 + (_9827 * _9827), 9.9999999600419720025001879548654e-13f);\n            w *= ((_9836 * _9836) * _9836);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _9729 + float2(0.5f, 10.5f);\n        float2 param_8 = _9729 + float2(1.5f, 10.5f);\n        float2 param_9 = _9729 + float2(2.5f, 10.5f);\n        float2 param_10 = _9729 + float2(3.5f, 10.5f);\n        float2 param_11 = _9729 + float2(4.5f, 10.5f);\n        float2 param_12 = _9729 + float2(5.5f, 10.5f);\n        float2 param_13 = _9729 + float2(6.5f, 10.5f);\n        float2 param_14 = _9729 + float2(7.5f, 10.5f);\n        float2 param_15 = _9729 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _9559)) + (fa_gi_fetch(param_9).xyz * _9563)) + (fa_gi_fetch(param_10).xyz * _9567)) + (fa_gi_fetch(param_11).xyz * _9574)) + (fa_gi_fetch(param_12).xyz * _9581)) + (fa_gi_fetch(param_13).xyz * _9590)) + (fa_gi_fetch(param_14).xyz * _9597)) + (fa_gi_fetch(param_15).xyz * _9610)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_9510 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _9960;\n    if (_725_fa_gi.z > 0.5f)\n    {\n        _9960 = _9463.x;\n    }\n    else\n    {\n        _9960 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_9458.w * _9960);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _9981 = _725_fa_stereo_px.x > 0.0f;\n    bool _9989;\n    if (_9981)\n    {\n        _9989 = gl_FragCoord.x >= _725_fa_stereo_px.x;\n    }\n    else\n    {\n        _9989 = _9981;\n    }\n    float4 _9990;\n    if (_9989)\n    {\n        _9990 = _725_fa_camera_pos_r;\n    }\n    else\n    {\n        _9990 = _725_fa_camera_pos;\n    }\n    float3 _10002 = normalize(_9990.xyz - fa_world_pos);\n    int _10007 = int(_725_fa_gi.x + 0.5f);\n    int _10012 = int(_725_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _10012) && (k < 8); k++)\n    {\n        int param = _10007 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _10002;\n        float3 _10037 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10042 = param_3 * left;\n        acc += (_10037 * _10042);\n        left -= _10042;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_725_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _10071 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _10071;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_725_fa_gi_px.x > 0.5f)\n    {\n        float4 _10113 = float4(fa_world_pos, 1.0f);\n        float2 _10132 = float2(dot(_725_fa_ct_vpx, _10113), dot(_725_fa_ct_vpy, _10113)) / max(dot(_725_fa_ct_vpw, _10113), 9.9999997473787516355514526367188e-05f).xx;\n        float _10141;\n        if (_725_fa_ct_a.y > 0.5f)\n        {\n            _10141 = (_10132.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _10141 = 0.5f - (_10132.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_10132.x * 0.5f) + 0.5f, _10141) * _725_fa_ct_a.zw), int2(0, 0), int2(_725_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_725_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _725_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_725_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_725_fa_cl_info.x) + int(_725_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_725_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7041;\n    if (fa_lm.z > 0.5f)\n    {\n        _7041 = 0.0f;\n    }\n    else\n    {\n        _7041 = 1.0f - clamp(_725_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _7052 = _7041 < 1.0f;\n    bool _7058;\n    if (_7052)\n    {\n        int param = li;\n        _7058 = fa_light_baked(param);\n    }\n    else\n    {\n        _7058 = _7052;\n    }\n    return _7058 ? _7041 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _7277 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _7283;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _7283 = normalize(_7277);\n    }\n    else\n    {\n        _7283 = normalize(_7277 - world_pos);\n    }\n    float3 _7298;\n    if (dot(gn, _7283) < 0.0f)\n    {\n        _7298 = -gn;\n    }\n    else\n    {\n        _7298 = gn;\n    }\n    return _7298;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _793_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _793_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _911 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _924 = (c - (ru * hx)) - p;\n        float3 _930 = ru * (2.0f * hx);\n        float _936 = max(dot(_930, _930), 9.9999999392252902907785028219223e-09f);\n        float _940 = dot(_924, _930);\n        float t = clamp((-_940) / _936, 0.0f, 1.0f);\n        if (_911)\n        {\n            float _955 = dot(r, _930);\n            float _961 = _936 - (_955 * _955);\n            if (abs(_961) > (9.9999997473787516355514526367188e-06f * _936))\n            {\n                t = clamp(((dot(r, _924) * _955) - _940) / _961, 0.0f, 1.0f);\n            }\n        }\n        return (p + _924) + (_930 * t);\n    }\n    float3 q = p;\n    float _993 = dot(r, axis);\n    bool _1001;\n    if (_911)\n    {\n        _1001 = abs(_993) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1001 = _911;\n    }\n    if (_1001)\n    {\n        float _1011 = dot(c - p, axis) / _993;\n        if (_1011 > 0.0f)\n        {\n            q = p + (r * _1011);\n        }\n    }\n    float3 _1024 = q - c;\n    float2 xy = float2(dot(_1024, ru), dot(_1024, uu));\n    if (shape > 0.5f)\n    {\n        float _1039 = length(xy);\n        if (_1039 > hx)\n        {\n            xy *= (hx / _1039);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _675 = abs(d);\n    float _677 = _675.x;\n    float _679 = _675.y;\n    bool _680 = _677 >= _679;\n    bool _688;\n    if (_680)\n    {\n        _688 = _677 >= _675.z;\n    }\n    else\n    {\n        _688 = _680;\n    }\n    int _689;\n    if (_688)\n    {\n        _689 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _702;\n        if (_679 >= _675.z)\n        {\n            _702 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _702 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _689 = _702;\n    }\n    return _689;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _831 = dot(d, right);\n    float _835 = dot(d, up);\n    float _846;\n    if (((_831 * _831) + (_835 * _835)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _846 = atan2(_835, _831) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _846 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_846 - floor(_846)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1077 = fa_light_base(param);\n    bool _1081 = _725_fa_ambient.w > 4.5f;\n    int param_1 = _1077;\n    float4 _1085 = fa_light_texel(param_1);\n    int param_2 = _1077 + 1;\n    float4 _1090 = fa_light_texel(param_2);\n    float _1093 = _1090.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1103 = _1081 && (_1093 > 2.5f);\n    fa_light_is_area = _1103;\n    bool _1105 = _1093 < 0.5f;\n    float3 l;\n    if (_1105)\n    {\n        l = normalize(_1085.xyz);\n        if (_1081)\n        {\n            int param_3 = _1077 + 6;\n            float4 _1119 = fa_light_texel(param_3);\n            if (_1119.z > 0.5f)\n            {\n                int param_4 = _1077 + 4;\n                float4 _1129 = fa_light_texel(param_4);\n                int param_5 = _1077 + 5;\n                float4 _1134 = fa_light_texel(param_5);\n                float2 param_6 = _1119.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1129.xyz) * _1129.w, (-dot(world_pos, _1134.xyz)) * _1134.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1164 = _1085.xyz;\n        float3 _1166 = _1164 - world_pos;\n        float3 to_light = _1166;\n        float _1169 = length(_1166);\n        float reach = _1169;\n        bool front = true;\n        if (_1103)\n        {\n            int param_8 = _1077 + 7;\n            reach = max(_1169 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1077 + 4;\n            float4 _1193 = fa_light_texel(param_9);\n            int param_10 = _1077 + 5;\n            float4 _1198 = fa_light_texel(param_10);\n            int param_11 = _1077 + 6;\n            float4 _1203 = fa_light_texel(param_11);\n            float _1204 = _1203.w;\n            int param_12 = _1077 + 2;\n            float3 _1211 = normalize(fa_light_texel(param_12).xyz);\n            bool _1213 = _1204 > 1.5f;\n            bool _1221;\n            if (!_1213)\n            {\n                _1221 = dot(_1211, to_light) < 0.0f;\n            }\n            else\n            {\n                _1221 = _1213;\n            }\n            front = _1221;\n            float3 r = 0.0f.xxx;\n            bool _1228 = _725_fa_stereo_px.x > 0.0f;\n            bool _1239;\n            if (_1228)\n            {\n                _1239 = gl_FragCoord.x >= _725_fa_stereo_px.x;\n            }\n            else\n            {\n                _1239 = _1228;\n            }\n            float4 _1240;\n            if (_1239)\n            {\n                _1240 = _725_fa_camera_pos_r;\n            }\n            else\n            {\n                _1240 = _725_fa_camera_pos;\n            }\n            float3 _1253 = _1240.xyz - world_pos;\n            bool _1257 = dot(n, n) > 0.5f;\n            bool _1265;\n            if (_1257)\n            {\n                _1265 = dot(_1253, _1253) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1265 = _1257;\n            }\n            if (_1265)\n            {\n                r = reflect(-normalize(_1253), normalize(n));\n            }\n            float3 param_13 = _1164;\n            float3 param_14 = _1211;\n            float3 param_15 = _1193.xyz;\n            float3 param_16 = _1198.xyz;\n            float param_17 = _1193.w;\n            float param_18 = _1198.w;\n            float param_19 = _1204;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1301 = length(to_light);\n        dist = _1301;\n        l = to_light / max(_1301, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1315 = reach / max(_1085.w, 0.001000000047497451305389404296875f);\n        float _1321 = clamp(1.0f - (_1315 * _1315), 0.0f, 1.0f);\n        float _1323;\n        if (front)\n        {\n            _1323 = _1321 * _1321;\n        }\n        else\n        {\n            _1323 = 0.0f;\n        }\n        atten = _1323;\n        bool _1334 = _1093 < 2.5f;\n        if ((_1093 > 1.5f) && _1334)\n        {\n            int param_22 = _1077 + 2;\n            float4 _1342 = fa_light_texel(param_22);\n            float _1352 = _1342.w;\n            int param_23 = _1077 + 3;\n            float4 _1357 = fa_light_texel(param_23);\n            float _1358 = _1357.x;\n            float cos_inner = _1358;\n            if (_1358 > 1.5f)\n            {\n                cos_inner = lerp(_1352, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1352, cos_inner, dot(-l, normalize(_1342.xyz)));\n        }\n        if (_1081 && (_1093 < 1.5f))\n        {\n            int param_24 = _1077 + 6;\n            float4 _1382 = fa_light_texel(param_24);\n            if (_1382.z > 0.5f)\n            {\n                float3 _1390 = -to_light;\n                int param_25 = _1077 + 4;\n                int param_26 = _1077 + 5;\n                float3 _1404 = fa_light_texel(param_25).xyz;\n                float3 _1408 = fa_light_texel(param_26).xyz;\n                float3 _1417 = float3(dot(_1390, _1404), dot(_1390, _1408), dot(_1390, cross(_1404, _1408)));\n                float3 param_27 = _1417;\n                int _1421 = fa_cube_face(param_27);\n                int param_28 = _1421;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1448 = float2(dot(_1417, cross(param_29, param_30)), dot(_1417, param_30)) / max(dot(_1417, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1452 = _1421 / 3;\n                float2 param_31 = _1382.xy + (float2(float(_1421 - (_1452 * 3)), float(_1452)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1448.x), 0.5f - (0.5f * _1448.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1077 + 7;\n            float4 _1482 = fa_light_texel(param_33);\n            if (_1482.z > 0.5f)\n            {\n                int param_34 = _1077 + 2;\n                int param_35 = _1077 + 4;\n                int param_36 = _1077 + 5;\n                float2 param_37 = _1482.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1081 && _1334)\n            {\n                int param_42 = _1077 + 6;\n                float4 _1529 = fa_light_texel(param_42);\n                int param_43 = _1077 + 7;\n                float4 _1534 = fa_light_texel(param_43);\n                bool _1537 = _1529.z > 0.5f;\n                bool _1544;\n                if (!_1537)\n                {\n                    _1544 = _1534.z > 0.5f;\n                }\n                else\n                {\n                    _1544 = _1537;\n                }\n                if (_1544)\n                {\n                    int param_44 = _1077 + 2;\n                    float4 _1551 = fa_light_texel(param_44);\n                    float3 _1555 = normalize(_1551.xyz);\n                    int param_45 = _1077 + 4;\n                    float4 _1560 = fa_light_texel(param_45);\n                    int param_46 = _1077 + 5;\n                    float4 _1565 = fa_light_texel(param_46);\n                    if (_1537)\n                    {\n                        float3 _1573 = -to_light;\n                        float _1580 = _1551.w;\n                        float _1596 = 0.5f / max(dot(_1573, _1555) * (sqrt(max(1.0f - (_1580 * _1580), 0.0f)) / max(_1580, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1529.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1573, _1560.xyz) * _1596), 0.5f - (dot(_1573, _1565.xyz) * _1596));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1534.z > 0.5f)\n                    {\n                        float2 param_49 = _1534.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1555;\n                        float3 param_52 = _1560.xyz;\n                        float3 param_53 = _1565.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11538 = _1090.xyz * atten;\n    if (_1081)\n    {\n        _11538 *= fa_light_tint;\n    }\n    int _1665;\n    if (_1105)\n    {\n        _1665 = 0;\n    }\n    else\n    {\n        _1665 = ((_1093 > 1.5f) && (_1093 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _11549 = { l, _11538, atten, 1.0f, dist, _1665 };\n    return _11549;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2409;\n    if (i == 0)\n    {\n        _2409 = _2419_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2425;\n        if (i == 1)\n        {\n            _2425 = _2419_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2433;\n            if (i == 2)\n            {\n                _2433 = _2419_fa_shadow_split.z;\n            }\n            else\n            {\n                _2433 = _2419_fa_shadow_split.w;\n            }\n            _2425 = _2433;\n        }\n        _2409 = _2425;\n    }\n    return _2409;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2466 = fa_shadow_depth(param, param_1);\n    float _2470;\n    if (conv.x < 0.5f)\n    {\n        _2470 = _2466;\n    }\n    else\n    {\n        _2470 = (conv.y * conv.z) / (conv.z - (_2466 * (conv.z - conv.y)));\n    }\n    return _2470;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2370;\n    if (gl_FragCoord.x >= _725_fa_stereo_px.x)\n    {\n        _2370 = _725_fa_stereo_px.x;\n    }\n    else\n    {\n        _2370 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2370, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2516 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2522 = float2(cos(_2516), sin(_2516));\n    float2 dir = _2522;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2531;\n        if (k < 0.0f)\n        {\n            _2531 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2531 = k;\n        }\n        float _2550 = clamp((_2531 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2569 = sqrt((float(i) + 0.5f) * 0.0625f) * _2550;\n            float2 param_3 = uv + (dir * (_2419_fa_shadow_bias.zw * _2569));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2583 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2583 < (zr - (_2569 * plane)))\n            {\n                sum += _2583;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2611 = sum / cnt;\n        float _2621;\n        if (k < 0.0f)\n        {\n            _2621 = (-k) / max(_2611, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2621 = k;\n        }\n        radius = clamp(((max(zr - _2611, 0.0f) * unit) * _2621) / texel_m, 1.5f, 16.0f);\n        dir = _2522;\n    }\n    float lit = 0.0f;\n    int _2647 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2647; i_1++)\n    {\n        float _2666 = sqrt((float(i_1) + 0.5f) / float(_2647)) * radius;\n        float2 param_7 = uv + (dir * (_2419_fa_shadow_bias.zw * _2666));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2666 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2647);\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2712 = max(_2419_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2717 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2723 = sqrt(1.0f - (_2717 * _2717));\n    float _2731 = min(_2723 / max(_2717, 0.20000000298023223876953125f), 4.0f);\n    float _2736;\n    if (_2419_fa_shadow_bias.y > 0.0f)\n    {\n        _2736 = _2419_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2736 = 1.5f * _2419_fa_shadow_info[ci].x;\n    }\n    float4 _2761 = mul(float4(world + (n * (_2736 * _2723)), 1.0f), _2419_fa_shadow_mat[ci]);\n    float _2768 = _2761.x;\n    bool _2771 = _2768 < _2419_fa_shadow_rect[ci].x;\n    bool _2780;\n    if (!_2771)\n    {\n        _2780 = _2768 > _2419_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2780 = _2771;\n    }\n    bool _2789;\n    if (!_2780)\n    {\n        _2789 = _2761.y < _2419_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2789 = _2780;\n    }\n    bool _2798;\n    if (!_2789)\n    {\n        _2798 = _2761.y > _2419_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2798 = _2789;\n    }\n    bool _2805;\n    if (!_2798)\n    {\n        _2805 = _2761.z > 1.0f;\n    }\n    else\n    {\n        _2805 = _2798;\n    }\n    if (_2805)\n    {\n        return -1.0f;\n    }\n    float _2813;\n    if (_2419_fa_shadow_bias.x > 0.0f)\n    {\n        _2813 = _2419_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2813 = 1.5f * _2419_fa_shadow_info[ci].x;\n    }\n    float2 param = _2761.xy;\n    float4 param_1 = _2419_fa_shadow_rect[ci];\n    float param_2 = _2761.z - ((_2813 * (1.0f + (0.5f * _2731))) / _2712);\n    float param_3 = _2419_fa_shadow_info[ci].x;\n    float param_4 = _2712;\n    float param_5 = _2712 * 0.25f;\n    float param_6 = ((_2419_fa_shadow_info[ci].x * min(_2731, 3.0f)) * 0.5f) / _2712;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2419_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2419_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_725_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3191 = int(_2419_fa_shadow_cfg.x + 0.5f);\n    if (_3191 < 1)\n    {\n        return 1.0f;\n    }\n    float _3206 = dot(world - _2419_fa_shadow_eye.xyz, _2419_fa_shadow_fwd.xyz);\n    int param = _3191 - 1;\n    if (_3206 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _3218 = _3191 > 1;\n    bool _3225;\n    if (_3218)\n    {\n        _3225 = _3206 > _2419_fa_shadow_split.x;\n    }\n    else\n    {\n        _3225 = _3218;\n    }\n    if (_3225)\n    {\n        ci = 1;\n    }\n    bool _3229 = _3191 > 2;\n    bool _3236;\n    if (_3229)\n    {\n        _3236 = _3206 > _2419_fa_shadow_split.y;\n    }\n    else\n    {\n        _3236 = _3229;\n    }\n    if (_3236)\n    {\n        ci = 2;\n    }\n    bool _3240 = _3191 > 3;\n    bool _3247;\n    if (_3240)\n    {\n        _3247 = _3206 > _2419_fa_shadow_split.z;\n    }\n    else\n    {\n        _3247 = _3240;\n    }\n    if (_3247)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3258 = min(_3191, 4);\n    float _3299;\n    for (int c = ci; c < _3258; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3278 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3278;\n            break;\n        }\n        if (_3278 < 0.0f)\n        {\n            continue;\n        }\n        s = _3278;\n        ci = c;\n        if (_2419_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3299 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3299 = _2419_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3318 = _2419_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3299, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_3206 - (fa_shadow_split_at(param_7) - _3318)) / _3318, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3350;\n        if ((ci + 1) < _3191)\n        {\n            _3350 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3350 = 1.0f;\n        }\n        s = lerp(s, _3350, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    bool tinted = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _3477 = _725_fa_ct_b.y > 0.5f;\n    bool _3483;\n    if (_3477)\n    {\n        _3483 = _725_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3483 = _3477;\n    }\n    if (_3483)\n    {\n        float _3497 = dot(_725_fa_ct_fwd.xyz, fa_world_pos) + _725_fa_ct_fwd.w;\n        float4 _3505 = float4(fa_world_pos, 1.0f);\n        float _3511 = dot(_725_fa_ct_vpw, _3505);\n        if (_3511 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3530 = float2(dot(_725_fa_ct_vpx, _3505), dot(_725_fa_ct_vpy, _3505)) / _3511.xx;\n            float _3535 = (_3530.x * 0.5f) + 0.5f;\n            float _3539;\n            if (_725_fa_ct_a.y > 0.5f)\n            {\n                _3539 = (_3530.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3539 = 0.5f - (_3530.y * 0.5f);\n            }\n            bool _3555 = _3535 >= 0.0f;\n            bool _3561;\n            if (_3555)\n            {\n                _3561 = _3535 < 1.0f;\n            }\n            else\n            {\n                _3561 = _3555;\n            }\n            bool _3567;\n            if (_3561)\n            {\n                _3567 = _3539 >= 0.0f;\n            }\n            else\n            {\n                _3567 = _3561;\n            }\n            bool _3573;\n            if (_3567)\n            {\n                _3573 = _3539 < 1.0f;\n            }\n            else\n            {\n                _3573 = _3567;\n            }\n            if (_3573)\n            {\n                int2 _3589 = clamp(int2(float2(_3535, _3539) * _725_fa_ct_a.zw), int2(0, 0), int2(_725_fa_ct_a.zw) - int2(1, 1));\n                float4 _3597 = fa_screen_tex.Load(int3(_3589, 0));\n                bool _3600 = _3597.w > 0.5f;\n                bool _3616;\n                if (_3600)\n                {\n                    _3616 = abs(_3497 - _3597.x) <= (((0.00200000009499490261077880859375f * _3497) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3616 = _3600;\n                }\n                if (_3616)\n                {\n                    rt_hit = true;\n                    rt_vis = _3597.y;\n                    if (_725_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _3636 = fa_screen_tex.Load(int3(_3589 + int2(int(_725_fa_ct_a.z), 0), 0));\n                        float _3637 = _3636.x;\n                        if (_3637 < 16777214.0f)\n                        {\n                            tinted = true;\n                            float param = _3637;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3653 = (_725_fa_ct_b.z > 0.5f) && (!tinted);\n    if ((!rt_hit) || _3653)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        sun = fa_shadow_sun(param_1, param_2, param_3);\n    }\n    if (rt_hit)\n    {\n        float _3671;\n        if (_3653)\n        {\n            _3671 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3671 = rt_vis;\n        }\n        return _3671;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _3689 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _3696 = fa_screen_tex.Load(int3(_3689, 0));\n    bool _3699 = _3696.w > 0.5f;\n    bool _3709;\n    if (_3699)\n    {\n        _3709 = abs(d - _3696.x) <= tol;\n    }\n    else\n    {\n        _3709 = _3699;\n    }\n    if (_3709)\n    {\n        best = min(best, mod(floor(_3696.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _3689;\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2871 = _725_fa_pbr.z < 0.5f;\n    bool _2878;\n    if (!_2871)\n    {\n        _2878 = _2419_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2878 = _2871;\n    }\n    if (_2878)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2419_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2891 = fa_light_texel(param);\n    float _2892 = _2891.x;\n    if (_2892 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2901 = int(_2892 + 0.5f);\n    int param_1 = _2901;\n    float4 _2905 = fa_light_texel(param_1);\n    int param_2 = _2901 + 1;\n    float4 _2910 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2913 = _2905.y;\n    if (_2913 > 0.0f)\n    {\n        float _2930 = 1.0f - smoothstep(0.75f * _2913, _2913, length(world - _2419_fa_shadow_eye.xyz));\n        fade = _2930;\n        if (_2930 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2905.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2954 = (_2901 + 2) + (face * 6);\n    int param_4 = _2954;\n    int param_5 = _2954 + 1;\n    int param_6 = _2954 + 3;\n    float4 _2968 = fa_light_texel(param_6);\n    int param_7 = _2954 + 4;\n    float4 _2973 = fa_light_texel(param_7);\n    int param_8 = _2954 + 5;\n    float4 _2978 = fa_light_texel(param_8);\n    float _2990 = _2978.x * max(dot(_2968, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2995 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3018 = clamp(dot(n, _2968.xyz), -1.0f, 1.0f);\n    float _3037 = min(sqrt(1.0f - (_3018 * _3018)) / max(abs(dot(n, world - lpos)) / max(dot(_2968, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _3040 = _2910.y;\n    float _3042;\n    if (_3040 > 0.0f)\n    {\n        _3042 = _3040;\n    }\n    else\n    {\n        _3042 = 1.5f * _2990;\n    }\n    float4 _3062 = float4(world + (n * (_3042 * sqrt(1.0f - (_2995 * _2995)))), 1.0f);\n    float _3066 = dot(_2968, _3062);\n    float _3069 = _2978.y;\n    if (_3066 < _3069)\n    {\n        return 1.0f;\n    }\n    float2 _3084 = float2(dot(fa_light_texel(param_4), _3062), dot(fa_light_texel(param_5), _3062)) / _3066.xx;\n    float _3086 = _3084.x;\n    bool _3089 = _3086 < _2973.x;\n    bool _3098;\n    if (!_3089)\n    {\n        _3098 = _3086 > _2973.z;\n    }\n    else\n    {\n        _3098 = _3089;\n    }\n    bool _3107;\n    if (!_3098)\n    {\n        _3107 = _3084.y < _2973.y;\n    }\n    else\n    {\n        _3107 = _3098;\n    }\n    bool _3116;\n    if (!_3107)\n    {\n        _3116 = _3084.y > _2973.w;\n    }\n    else\n    {\n        _3116 = _3107;\n    }\n    if (_3116)\n    {\n        return 1.0f;\n    }\n    float _3122 = _2910.x;\n    float _3124;\n    if (_3122 > 0.0f)\n    {\n        _3124 = _3122;\n    }\n    else\n    {\n        _3124 = 1.5f * _2990;\n    }\n    float2 param_9 = _3084;\n    float4 param_10 = _2973;\n    float param_11 = _3066 - (_3124 * (1.0f + (0.5f * _3037)));\n    float param_12 = _2990;\n    float param_13 = 1.0f;\n    float param_14 = _2978.z * 0.25f;\n    float param_15 = (_2990 * min(_3037, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _3069, _2978.z);\n    int param_17 = int(_2905.z + 0.5f);\n    float param_18 = _2905.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool tinted = false;\n    fa_rt_tint = 1.0f.xxx;\n    bool _3730 = _725_fa_ct_b.w > 0.5f;\n    bool _3736;\n    if (_3730)\n    {\n        _3736 = _725_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3736 = _3730;\n    }\n    bool _3742;\n    if (_3736)\n    {\n        _3742 = _2419_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3742 = _3736;\n    }\n    if (_3742)\n    {\n        int param = (int(_2419_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3754 = fa_light_texel(param);\n        float _3755 = _3754.z;\n        if (_3755 > 0.5f)\n        {\n            traced = true;\n            float _3768 = dot(_725_fa_ct_fwd.xyz, world) + _725_fa_ct_fwd.w;\n            float _3773 = fa_rt_slope;\n            float _3774 = ((0.00200000009499490261077880859375f * _3768) + 0.00999999977648258209228515625f) + _3773;\n            float4 _3780 = float4(world, 1.0f);\n            float _3785 = dot(_725_fa_ct_vpw, _3780);\n            if (_3785 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3802 = float2(dot(_725_fa_ct_vpx, _3780), dot(_725_fa_ct_vpy, _3780)) / _3785.xx;\n                float _3807 = (_3802.x * 0.5f) + 0.5f;\n                float _3811;\n                if (_725_fa_ct_a.y > 0.5f)\n                {\n                    _3811 = (_3802.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3811 = 0.5f - (_3802.y * 0.5f);\n                }\n                bool _3827 = _3807 >= 0.0f;\n                bool _3833;\n                if (_3827)\n                {\n                    _3833 = _3807 < 1.0f;\n                }\n                else\n                {\n                    _3833 = _3827;\n                }\n                bool _3839;\n                if (_3833)\n                {\n                    _3839 = _3811 >= 0.0f;\n                }\n                else\n                {\n                    _3839 = _3833;\n                }\n                bool _3845;\n                if (_3839)\n                {\n                    _3845 = _3811 < 1.0f;\n                }\n                else\n                {\n                    _3845 = _3839;\n                }\n                if (_3845)\n                {\n                    int2 _3852 = int2(_725_fa_ct_a.zw);\n                    int2 _3863 = clamp(int2(float2(_3807, _3811) * _725_fa_ct_a.zw), int2(0, 0), _3852 - int2(1, 1));\n                    bool _3866 = _3755 < 1.5f;\n                    float _3867;\n                    if (_3866)\n                    {\n                        _3867 = 1.0f;\n                    }\n                    else\n                    {\n                        _3867 = (_3755 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3881 = fa_screen_tex.Load(int3(_3863, 0));\n                    bool _3884 = _3881.w > 0.5f;\n                    bool _3894;\n                    if (_3884)\n                    {\n                        _3894 = abs(_3768 - _3881.x) <= _3774;\n                    }\n                    else\n                    {\n                        _3894 = _3884;\n                    }\n                    if (_3894)\n                    {\n                        best = mod(floor(_3881.z / _3867), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _3863;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3863 + int2(-1, -1);\n                        int2 param_2 = _3852;\n                        float param_3 = _3768;\n                        float param_4 = _3774;\n                        float param_5 = _3867;\n                        float param_6 = best;\n                        float _3921 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3921;\n                        int2 param_7 = _3863 + int2(0, -1);\n                        int2 param_8 = _3852;\n                        float param_9 = _3768;\n                        float param_10 = _3774;\n                        float param_11 = _3867;\n                        float param_12 = _3921;\n                        float _3936 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3936;\n                        int2 param_13 = _3863 + int2(1, -1);\n                        int2 param_14 = _3852;\n                        float param_15 = _3768;\n                        float param_16 = _3774;\n                        float param_17 = _3867;\n                        float param_18 = _3936;\n                        float _3951 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3951;\n                        int2 param_19 = _3863 + int2(-1, 0);\n                        int2 param_20 = _3852;\n                        float param_21 = _3768;\n                        float param_22 = _3774;\n                        float param_23 = _3867;\n                        float param_24 = _3951;\n                        float _3966 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3966;\n                        int2 param_25 = _3863 + int2(1, 0);\n                        int2 param_26 = _3852;\n                        float param_27 = _3768;\n                        float param_28 = _3774;\n                        float param_29 = _3867;\n                        float param_30 = _3966;\n                        float _3981 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3981;\n                        int2 param_31 = _3863 + int2(-1, 1);\n                        int2 param_32 = _3852;\n                        float param_33 = _3768;\n                        float param_34 = _3774;\n                        float param_35 = _3867;\n                        float param_36 = _3981;\n                        float _3996 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3996;\n                        int2 param_37 = _3863 + int2(0, 1);\n                        int2 param_38 = _3852;\n                        float param_39 = _3768;\n                        float param_40 = _3774;\n                        float param_41 = _3867;\n                        float param_42 = _3996;\n                        float _4011 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _4011;\n                        int2 param_43 = _3863 + int2(1, 1);\n                        int2 param_44 = _3852;\n                        float param_45 = _3768;\n                        float param_46 = _3774;\n                        float param_47 = _3867;\n                        float param_48 = _4011;\n                        float _4026 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _4026;\n                    }\n                    if ((_725_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _4045 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_3852.x, 0), 0));\n                        float _4049;\n                        if (_3866)\n                        {\n                            _4049 = _4045.y;\n                        }\n                        else\n                        {\n                            float _4057;\n                            if (_3755 < 2.5f)\n                            {\n                                _4057 = _4045.z;\n                            }\n                            else\n                            {\n                                _4057 = _4045.w;\n                            }\n                            _4049 = _4057;\n                        }\n                        if (_4049 < 16777214.0f)\n                        {\n                            tinted = true;\n                            float param_49 = _4049;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _4076 = !traced;\n    bool _4086;\n    if (!_4076)\n    {\n        _4086 = (_725_fa_ct_b.z > 0.5f) && (!tinted);\n    }\n    else\n    {\n        _4086 = _4076;\n    }\n    if (_4086)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        m = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6238 = _725_fa_ct_a.x < 0.5f;\n    bool _6245;\n    if (!_6238)\n    {\n        _6245 = _2419_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6245 = _6238;\n    }\n    if (_6245)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2419_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6258 = fa_light_texel(param);\n    float _6259 = _6258.y;\n    float len = _6259;\n    if (_6259 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _6269 = _725_fa_stereo_px.x > 0.0f;\n    bool _6277;\n    if (_6269)\n    {\n        _6277 = gl_FragCoord.x >= _725_fa_stereo_px.x;\n    }\n    else\n    {\n        _6277 = _6269;\n    }\n    float4 _6278;\n    if (_6277)\n    {\n        _6278 = _725_fa_camera_pos_r;\n    }\n    else\n    {\n        _6278 = _725_fa_camera_pos;\n    }\n    float _6289 = length(world - _6278.xyz);\n    float _6298 = 1.0f - smoothstep(0.5f * _725_fa_ct_b.x, _725_fa_ct_b.x, _6289);\n    if (_6298 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6304 = len;\n    float _6307 = min(_6304, 0.89999997615814208984375f * dist);\n    len = _6307;\n    float _6312 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6289);\n    float _6317 = _6312 + (0.5f * _6307);\n    float3 _6323 = world + (gn * _6312);\n    float _6325 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6386;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6340 = (float(k) + _6325) * 0.083333335816860198974609375f;\n        float3 _6348 = _6323 + (l * (_6340 * len));\n        float4 _6354 = float4(_6348, 1.0f);\n        float _6359 = dot(_725_fa_ct_vpw, _6354);\n        if (_6359 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6377 = float2(dot(_725_fa_ct_vpx, _6354), dot(_725_fa_ct_vpy, _6354)) / _6359.xx;\n        float _6381 = _6377.x * 0.5f;\n        float _6382 = _6381 + 0.5f;\n        if (_725_fa_ct_a.y > 0.5f)\n        {\n            _6386 = (_6377.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6386 = 0.5f - (_6377.y * 0.5f);\n        }\n        bool _6402 = _6382 < 0.0f;\n        bool _6409;\n        if (!_6402)\n        {\n            _6409 = _6382 >= 1.0f;\n        }\n        else\n        {\n            _6409 = _6402;\n        }\n        bool _6416;\n        if (!_6409)\n        {\n            _6416 = _6386 < 0.0f;\n        }\n        else\n        {\n            _6416 = _6409;\n        }\n        bool _6423;\n        if (!_6416)\n        {\n            _6423 = _6386 >= 1.0f;\n        }\n        else\n        {\n            _6423 = _6416;\n        }\n        if (_6423)\n        {\n            break;\n        }\n        float4 _6447 = fa_screen_tex.Load(int3(clamp(int2(float2(_6382, _6386) * _725_fa_ct_a.zw), int2(0, 0), int2(_725_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6447.w < 0.5f)\n        {\n            continue;\n        }\n        float _6465 = (dot(_725_fa_ct_fwd.xyz, _6348) + _725_fa_ct_fwd.w) - _6447.x;\n        if ((_6465 > _6312) && (_6465 < _6317))\n        {\n            occ = max(occ, (1.0f - (_6340 * _6340)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6382, 0.5f - _6381), min(_6386, 1.0f - _6386))));\n        }\n    }\n    return 1.0f - (occ * _6298);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _7126 = fa_baked_keep(param);\n    if (_7126 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _11619 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _11619;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7152 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _11621 = _7152.color;\n    float _11622 = _7152.attenuation;\n    float _11623 = _7152.shadow;\n    bool _7155 = _7152.type == 0;\n    if (_7155 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7152.direction;\n        float _7166 = fa_shadow_factor(param_5, param_6);\n        _11623 = _7166;\n        _11621 = (_11621 * _7166) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7179 = _7152.type != 0;\n        bool _7185;\n        if (_7179)\n        {\n            _7185 = _11622 > 0.0f;\n        }\n        else\n        {\n            _7185 = _7179;\n        }\n        if (_7185)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7152.direction;\n            float _7204 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11623 = _7204;\n            _11621 = (_11621 * _7204) * fa_rt_tint;\n        }\n    }\n    bool _7216 = _725_fa_ct_a.x > 0.5f;\n    bool _7222;\n    if (_7216)\n    {\n        _7222 = _11622 > 0.0f;\n    }\n    else\n    {\n        _7222 = _7216;\n    }\n    if (_7222)\n    {\n        float _7229;\n        if (_7155)\n        {\n            _7229 = 1000000000.0f;\n        }\n        else\n        {\n            _7229 = _7152._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7152.direction;\n        float param_18 = _7229;\n        float _7247 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11623 *= _7247;\n        _11621 *= _7247;\n    }\n    float _7260 = _11622;\n    float _7261 = _7260 * _7126;\n    _11622 = _7261;\n    float3 _7265 = _11621;\n    float3 _7266 = _7265 * _7126;\n    _11621 = _7266;\n    LightSample _11638 = { _7152.direction, _7266, _7261, _11623, _7152._distance, _7152.type };\n    return _11638;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _7337 = v - (n * dot(v, n));\n    float3 t = _7337;\n    float _7341 = dot(_7337, _7337);\n    float l2 = _7341;\n    if (_7341 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _7351;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _7351 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _7351 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _7351;\n        l2 = dot(_7351, _7351);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _7738;\n    if ((j == 0) || (j == 7))\n    {\n        _7738 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7748;\n        if ((j == 3) || (j == 4))\n        {\n            _7748 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7748 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7738 = _7748;\n    }\n    float _7769;\n    if ((j == 1) || (j == 2))\n    {\n        _7769 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7778;\n        if ((j == 5) || (j == 6))\n        {\n            _7778 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7778 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7769 = _7778;\n    }\n    return (pc + (ex * _7738)) + (ey * _7769);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _7386 = dot(a, a);\n    float _7390 = dot(b, b);\n    if ((_7386 < 1.0000000195414813782625560981111e-24f) || (_7390 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7404 = a * rsqrt(_7386);\n    float3 _7409 = b * rsqrt(_7390);\n    float _7413 = dot(_7404, _7409);\n    float _7416 = abs(_7413);\n    float g = (((((((((((0.0416471660137176513671875f * _7416) - 0.1924748718738555908203125f) * _7416) + 0.4179156124591827392578125f) * _7416) - 0.616057217121124267578125f) * _7416) + 0.777722418308258056640625f) * _7416) - 0.999542415142059326171875f) * _7416) + 1.570791721343994140625f;\n    if (_7413 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_7413 * _7413), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_7404, _7409) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _7473 = a.z > 0.0f;\n    bool _7477 = b.z > 0.0f;\n    if (_7473 && _7477)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7473 != _7477)\n        {\n            float3 _7512 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7512.z = 0.0f;\n            if (_7473)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7512;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7512;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _7512;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7512;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _7561 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7587 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7613 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7639 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _7561;\n    float3 param_1 = _7587;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7587;\n    float3 param_7 = _7613;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7613;\n    float3 param_13 = _7639;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7639;\n    float3 param_19 = _7561;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _7807 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _7825;\n    for (int k = 0; k < (2 * _7807); k++)\n    {\n        bool _7822 = k >= _7807;\n        if (_7822)\n        {\n            _7825 = k - _7807;\n        }\n        else\n        {\n            _7825 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7807 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7871 = 2 * _7825;\n            int param_4 = _7871 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7871 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7871 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _7908 = _7822.xxxx;\n        float4 param_16 = float4(_7908.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _7908.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _7908.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _7908.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7919 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7822)\n        {\n            float2 _11896 = sum;\n            _11896.y = _11896.y + _7919;\n            sum = _11896;\n        }\n        else\n        {\n            float2 _11899 = sum;\n            _11899.x = _11899.x + _7919;\n            sum = _11899;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7943 = fa_light_base(param);\n    int param_1 = _7943;\n    int param_2 = _7943 + 1;\n    int param_3 = _7943 + 2;\n    int param_4 = _7943 + 4;\n    float4 _7965 = fa_light_texel(param_4);\n    int param_5 = _7943 + 5;\n    float4 _7970 = fa_light_texel(param_5);\n    int param_6 = _7943 + 6;\n    float4 _7975 = fa_light_texel(param_6);\n    float _7976 = _7975.w;\n    float3 _7981 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7983 = _7976 < 1.5f;\n    bool _7990;\n    if (_7983)\n    {\n        _7990 = dot(normalize(fa_light_texel(param_3).xyz), _7981) >= 0.0f;\n    }\n    else\n    {\n        _7990 = _7983;\n    }\n    if (_7990)\n    {\n        return 0.0f.xxx;\n    }\n    bool _7999 = (_7976 > 0.5f) && _7983;\n    float _8003 = _7999 ? 1.0539000034332275390625f : 1.0f;\n    float3 _8006 = _7965.xyz;\n    float _8008 = _7965.w;\n    float3 _8014 = _7970.xyz;\n    float _8016 = _7970.w;\n    float3 up = _8014 * (_8016 * _8003);\n    float _8022;\n    if (_7999)\n    {\n        _8022 = (3.1415927410125732421875f * _8008) * _8008;\n    }\n    else\n    {\n        _8022 = (4.0f * _8008) * _8016;\n    }\n    if (_7976 > 1.5f)\n    {\n        float3 _8048 = cross(_8006, -_7981);\n        float3 perp = _8048;\n        float _8052 = dot(_8048, _8048);\n        float3 _8055;\n        if (_8052 > 1.0000000133514319600180897396058e-10f)\n        {\n            _8055 = perp * rsqrt(_8052);\n        }\n        else\n        {\n            _8055 = _8014;\n        }\n        perp = _8055;\n        up = _8055 * _8016;\n    }\n    float _8076 = max(_8022, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _8086 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _8086;\n    float3 param_10 = n;\n    float3 param_11 = _7981;\n    float3 param_12 = _8086;\n    float3 param_13 = n;\n    float3 param_14 = _8006 * (_8008 * _8003);\n    float3 param_15 = _8086;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _8117 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _8117;\n    float2 param_21 = _8117 + float2(64.0f, 0.0f);\n    float4 _8127 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7976;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _8139 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8139.x) + (((f0 * _8127.x) + ((f90.xxx - f0) * _8127.y)) * _8139.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_7981, _7981)) + _8076) / _8076) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5849 = 1.0f / alpha;\n    return ((2.0f + _5849) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _5849)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _5884 = max(dot(L.nc, l), 0.0f);\n    float _5890 = max(dot(L.nc, h), 0.0f);\n    float _5899 = ((_5890 * _5890) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _5899) * _5899)) * (0.5f / max(lerp((2.0f * _5884) * L.coat_ndv, _5884 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _5884)) * _5884;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _8176;\n    if (L.sheen_on)\n    {\n        _8176 = L.sheen_scale;\n    }\n    else\n    {\n        _8176 = 1.0f;\n    }\n    float3 result = base * (L.keep * _8176);\n    float3 _8189 = normalize(l + v);\n    int param = li;\n    float3 _8200 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8209 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8189), 0.0f);\n        float param_3 = _8209;\n        float param_4 = ndv;\n        result += ((L.sheen * _8200) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _8209)) * _8209) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _8189;\n        float param_8 = max(dot(v, _8189), 0.0f);\n        result += (_8200 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5752 = tdh / at;\n    float _5756 = bdh / ab;\n    float _5768 = ((_5752 * _5752) + (_5756 * _5756)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _5768) * _5768);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _5952 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _5956 = max(_5952 * 0.25f, 1.0f);\n    float _5978 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5982 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _5978) * pow(sqrt(max(1.0f - (_5978 * _5978), 0.0f)), _5952)) * (_5952 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _5982) * pow(sqrt(max(1.0f - (_5982 * _5982), 0.0f)), _5956)) * (_5956 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _6029 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _6042 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6108 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _6108) * _6108);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_6042 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _6029);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _6042;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_6042 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _6029, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _6029));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _5014 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _5017 = _5014.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_5017 * _5017, exp2((-9.27999973297119140625f) * ndv)) * _5017) + _5014.y)) + _5014.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _4445 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4452 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4459 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4465 = dot(bx.xyz, d);\n    float _4469 = dot(by.xyz, d);\n    float _4473 = dot(bz.xyz, d);\n    float _4479;\n    if (_4465 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4479 = (1.0f - _4445) / _4465;\n    }\n    else\n    {\n        float _4493;\n        if (_4465 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4493 = ((-1.0f) - _4445) / _4465;\n        }\n        else\n        {\n            _4493 = 1000000015047466219876688855040.0f;\n        }\n        _4479 = _4493;\n    }\n    float tx = _4479;\n    float _4510;\n    if (_4469 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4510 = (1.0f - _4452) / _4469;\n    }\n    else\n    {\n        float _4523;\n        if (_4469 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4523 = ((-1.0f) - _4452) / _4469;\n        }\n        else\n        {\n            _4523 = 1000000015047466219876688855040.0f;\n        }\n        _4510 = _4523;\n    }\n    float ty = _4510;\n    float _4539;\n    if (_4473 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4539 = (1.0f - _4459) / _4473;\n    }\n    else\n    {\n        float _4552;\n        if (_4473 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4552 = ((-1.0f) - _4459) / _4473;\n        }\n        else\n        {\n            _4552 = 1000000015047466219876688855040.0f;\n        }\n        _4539 = _4552;\n    }\n    float _4564 = tx;\n    float _4567 = (_4564 > 0.0f) ? _4564 : 1000000015047466219876688855040.0f;\n    tx = _4567;\n    float _4568 = ty;\n    float _4571 = (_4568 > 0.0f) ? _4568 : 1000000015047466219876688855040.0f;\n    ty = _4571;\n    float _4581 = min(_4567, min(_4571, (_4539 > 0.0f) ? _4539 : 1000000015047466219876688855040.0f));\n    if (_4581 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _4597 = (fa_world_pos + (d * _4581)) - posw.xyz;\n    float3 _4602;\n    if (dot(_4597, _4597) > 1.0000000133514319600180897396058e-10f)\n    {\n        _4602 = normalize(_4597);\n    }\n    else\n    {\n        _4602 = d;\n    }\n    return _4602;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _4277;\n    if (lv == 0)\n    {\n        _4277 = 0.0f;\n    }\n    else\n    {\n        _4277 = res + 2.0f;\n    }\n    float _4287;\n    if (lv == 0)\n    {\n        _4287 = 0.0f;\n    }\n    else\n    {\n        _4287 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_4277, _4287)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _4333;\n    if (res > 64.5f)\n    {\n        _4333 = 5.0f;\n    }\n    else\n    {\n        _4333 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4348 = clamp(rough, 0.0f, 1.0f) * (_4333 - 1.0f);\n    int _4355 = int(min(floor(_4348), _4333 - 2.0f));\n    float _4360 = _4348 - float(_4355);\n    float3 param = d;\n    float2 _4364 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4355;\n    float2 param_4 = _4364;\n    float3 _4374 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4360 < 0.00200000009499490261077880859375f)\n    {\n        return _4374;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4355 + 1;\n    float2 param_8 = _4364;\n    return lerp(_4374, fa_probe_level(param_5, param_6, param_7, param_8), _4360.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _4628 = (1.0f - _725_fa_rpa_tile.w) - _725_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _4632 = _4628 > 0.0005000000237487256526947021484375f;\n    bool _4639;\n    if (_4632)\n    {\n        _4639 = _725_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _4639 = _4632;\n    }\n    if (_4639)\n    {\n        float _4645 = rough * rough;\n        float _4676 = 0.60000002384185791015625f * _4645;\n        outc = lerp(lerp(_725_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_725_fa_env_horizon.xyz, _725_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _4645)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _4676, 0.0500000007450580596923828125f + _4676, d.y).xxx), ((_725_fa_env_sky.xyz + _725_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_4645 * 0.60000002384185791015625f).xxx) * _4628;\n    }\n    float4 _4740;\n    float4 _4761;\n    float4 _4775;\n    float4 _4789;\n    float4 _4803;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _725_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _4628;\n        bool _4730;\n        if (_4632)\n        {\n            _4730 = _725_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _4730 = _4632;\n        }\n        bool run = _4730;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4740 = _725_fa_rpa_tile;\n            }\n            else\n            {\n                _4740 = _725_fa_rpb_tile;\n            }\n            origin = _4740.xy;\n            res = _4740.z;\n            wgt = _4740.w;\n            run = _4740.w > 0.0f;\n            if (t == 1)\n            {\n                _4761 = _725_fa_rpa_pos;\n            }\n            else\n            {\n                _4761 = _725_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4775 = _725_fa_rpa_bx;\n            }\n            else\n            {\n                _4775 = _725_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4789 = _725_fa_rpa_by;\n            }\n            else\n            {\n                _4789 = _725_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4803 = _725_fa_rpa_bz;\n            }\n            else\n            {\n                _4803 = _725_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4761;\n                float4 param_2 = _4775;\n                float4 param_3 = _4789;\n                float4 param_4 = _4803;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _5572 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5572, _5572) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_5572), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _5600;\n            if (L.aniso >= 0.0f)\n            {\n                _5600 = L.b;\n            }\n            else\n            {\n                _5600 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_5600, v), _5600), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _5631 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5631.x) + (L.f90.xxx * _5631.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5701 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _5701.x) + _5701.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_725_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_725_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _6569 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _6573 = fa_xm_origin(param_1);\n    float2 _6579 = (uv * _6569) - 0.5f.xx;\n    float2 _6582 = frac(_6579);\n    float2 _6585 = floor(_6579);\n    float2 param_2 = _6569;\n    float2 param_3 = _6573;\n    float2 param_4 = _6585;\n    float2 param_5 = _6569;\n    float2 param_6 = _6573;\n    float2 param_7 = _6585 + float2(1.0f, 0.0f);\n    float2 param_8 = _6569;\n    float2 param_9 = _6573;\n    float2 param_10 = _6585 + float2(0.0f, 1.0f);\n    float2 param_11 = _6569;\n    float2 param_12 = _6573;\n    float2 param_13 = _6585 + 1.0f.xx;\n    float3 _6627 = _6582.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6627), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6627), _6582.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _6646 = max(_725_fa_tr_b.w - 1.0f, 0.0f);\n    float _6650 = clamp(lod, 0.0f, _6646);\n    int _6654 = int(floor(_6650));\n    int param = _6654;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _6664 = float(_6654);\n    float _6665 = _6650 - _6664;\n    bool _6667 = _6665 > 0.001000000047497451305389404296875f;\n    bool _6674;\n    if (_6667)\n    {\n        _6674 = _6664 < _6646;\n    }\n    else\n    {\n        _6674 = _6667;\n    }\n    if (_6674)\n    {\n        int param_2 = _6654 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _6665.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6700 = fa_env_brdf(param, param_1);\n    float3 _6724 = ((1.0f.xxx - clamp((f0 * _6700.x) + (f90.xxx * _6700.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _6724;\n    float _6730 = max(s.thickness, 0.0f);\n    bool _6735 = _6730 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _6735)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _6730);\n    }\n    bool _6760 = _725_fa_tr_a.w > 1.5f;\n    bool _6766;\n    if (_6760)\n    {\n        _6766 = _725_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _6766 = _6760;\n    }\n    bool _6773;\n    if (!_6766)\n    {\n        _6773 = _725_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _6773 = _6766;\n    }\n    if (_6773)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _6788 = float4(fa_world_pos, 1.0f);\n    float _6793 = dot(_725_fa_ct_vpw, _6788);\n    float2 uv0 = 0.5f.xx;\n    if (_6793 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _6811 = float2(dot(_725_fa_ct_vpx, _6788), dot(_725_fa_ct_vpy, _6788)) / _6793.xx;\n        float _6819;\n        if (_725_fa_ct_a.y > 0.5f)\n        {\n            _6819 = (_6811.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6819 = 0.5f - (_6811.y * 0.5f);\n        }\n        uv0 = float2((_6811.x * 0.5f) + 0.5f, _6819);\n    }\n    if (_725_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _6840 = fa_xm_size(param_2);\n        float2 _6848 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _6840);\n        if (fa_screen_tex.Load(int3(int2(_6848), 0)).w > 0.5f)\n        {\n            int _6868 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6891 = abs(dx) > _6868;\n                    bool _6899;\n                    if (!_6891)\n                    {\n                        _6899 = abs(dy) > _6868;\n                    }\n                    else\n                    {\n                        _6899 = _6891;\n                    }\n                    if (_6899)\n                    {\n                        continue;\n                    }\n                    float4 _6920 = fa_screen_tex.Load(int3(int2(clamp(_6848 + float2(float(dx), float(dy)), 0.0f.xx, _6840 - 1.0f.xx)), 0));\n                    if (_6920.w > 0.5f)\n                    {\n                        acc += _6920.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _6724 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_6735)\n    {\n        float4 _6968 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _6730), 1.0f);\n        float _6973 = dot(_725_fa_ct_vpw, _6968);\n        uv = 0.5f.xx;\n        if (_6973 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _6990 = float2(dot(_725_fa_ct_vpx, _6968), dot(_725_fa_ct_vpy, _6968)) / _6973.xx;\n            float _6998;\n            if (_725_fa_ct_a.y > 0.5f)\n            {\n                _6998 = (_6990.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _6998 = 0.5f - (_6990.y * 0.5f);\n            }\n            uv = float2((_6990.x * 0.5f) + 0.5f, _6998);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_725_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2419_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3378 = int(_2419_fa_shadow_cfg.x + 0.5f);\n    float _3388 = dot(world - _2419_fa_shadow_eye.xyz, _2419_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3393 = _3378 > 0;\n    bool _3402;\n    if (_3393)\n    {\n        int param = _3378 - 1;\n        _3402 = _3388 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3402 = _3393;\n    }\n    if (_3402)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3408 = _3378 > 1;\n        bool _3415;\n        if (_3408)\n        {\n            _3415 = _3388 > _2419_fa_shadow_split.x;\n        }\n        else\n        {\n            _3415 = _3408;\n        }\n        if (_3415)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3421 = _3378 > 2;\n        bool _3428;\n        if (_3421)\n        {\n            _3428 = _3388 > _2419_fa_shadow_split.y;\n        }\n        else\n        {\n            _3428 = _3421;\n        }\n        if (_3428)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3434 = _3378 > 3;\n        bool _3441;\n        if (_3434)\n        {\n            _3441 = _3388 > _2419_fa_shadow_split.z;\n        }\n        else\n        {\n            _3441 = _3434;\n        }\n        if (_3441)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8332 = int2(frag) & int2(3, 3);\n    int _8335 = _8332.x;\n    int _8338 = _8332.y;\n    int _8339 = _8338 & 1;\n    int _8352 = _8338 >> 1;\n    return (float((4 * ((2 * ((_8335 & 1) ^ _8339)) + _8339)) + ((2 * ((_8335 >> 1) ^ _8352)) + _8352)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8375 = _725_fa_retro.z > 0.5f;\n    if (_8375)\n    {\n        float3 param = c;\n        float3 _8380 = fa_linear_to_srgb(param);\n        c = _8380;\n    }\n    float _8385 = exp2(_725_fa_retro.x) - 1.0f;\n    float _8390;\n    if (_725_fa_retro.y > 0.5f)\n    {\n        float _8400;\n        if (gl_FragCoord.x >= _725_fa_stereo_px.x)\n        {\n            _8400 = _725_fa_stereo_px.x;\n        }\n        else\n        {\n            _8400 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8400, 0.0f);\n        _8390 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8390 = 0.5f;\n    }\n    c = floor((c * _8385) + _8390.xxx) / _8385.xxx;\n    if (_8375)\n    {\n        float3 param_2 = c;\n        float3 _8430 = fa_srgb_to_linear(param_2);\n        c = _8430;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _11142 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11142 = -_11142;\n    }\n    float2 param = fa_uv;\n    float2 _10247 = fa_retro_uv(param);\n    float4 _11145 = fa_vertex_color;\n    bool _10256 = fa_vertex_color.w < (-0.5f);\n    if (_10256)\n    {\n        _11145 = 1.0f.xxxx;\n    }\n    bool _10264 = _725_fa_stereo_px.x > 0.0f;\n    bool _10272;\n    if (_10264)\n    {\n        _10272 = gl_FragCoord.x >= _725_fa_stereo_px.x;\n    }\n    else\n    {\n        _10272 = _10264;\n    }\n    float4 _10273;\n    if (_10272)\n    {\n        _10273 = _725_fa_camera_pos_r;\n    }\n    else\n    {\n        _10273 = _725_fa_camera_pos;\n    }\n    float3 _10285 = normalize(_10273.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _11155 = { fa_world_pos, _11142, fa_world_tangent, _10247, _11145, _10285, gl_FrontFacing };\n    SurfaceInput param_2 = _11155;\n    Surface _10293 = fa_standard_surface(param_2);\n    float3 _11173 = _10293.albedo;\n    float _11174 = _10293.alpha;\n    float3 _11175 = _10293.normal;\n    float _11176 = _10293.metallic;\n    float _11177 = _10293.roughness;\n    float _11178 = _10293.occlusion;\n    float3 _11179 = _10293.emission;\n    float _11180 = _10293.clearcoat;\n    float _11181 = _10293.clearcoat_roughness;\n    float3 _11182 = _10293.sheen_color;\n    float _11183 = _10293.sheen_roughness;\n    float _11184 = _10293.anisotropy;\n    float _11185 = _10293.anisotropy_rotation;\n    float _11186 = _10293.specular;\n    float _11187 = _10293.ior;\n    float3 _11188 = _10293.specular_color;\n    float _11189 = _10293.transmission;\n    float _11190 = _10293.thickness;\n    float3 _11191 = _10293.attenuation_color;\n    float _11192 = _10293.attenuation_distance;\n    float _11193 = _10293.hair;\n    float _11194 = _10293.hair_shift;\n    float _11195 = _10293.hair_secondary_shift;\n    float3 _11196 = _10293.hair_secondary_color;\n    float _11197 = _10293.hair_wrap;\n    float2 _11198 = _10293.hair_flow;\n    SurfaceInput _11163 = { fa_world_pos, _11142, fa_world_tangent, _10247, _11145, _10285, gl_FrontFacing };\n    SurfaceInput param_3 = _11163;\n    Surface param_4 = _10293;\n    surface(param_3, param_4);\n    _11173 = param_4.albedo;\n    _11174 = param_4.alpha;\n    _11175 = param_4.normal;\n    _11176 = param_4.metallic;\n    _11177 = param_4.roughness;\n    _11178 = param_4.occlusion;\n    _11179 = param_4.emission;\n    _11180 = param_4.clearcoat;\n    _11181 = param_4.clearcoat_roughness;\n    _11182 = param_4.sheen_color;\n    _11183 = param_4.sheen_roughness;\n    _11184 = param_4.anisotropy;\n    _11185 = param_4.anisotropy_rotation;\n    _11186 = param_4.specular;\n    _11187 = param_4.ior;\n    _11188 = param_4.specular_color;\n    _11189 = param_4.transmission;\n    _11190 = param_4.thickness;\n    _11191 = param_4.attenuation_color;\n    _11192 = param_4.attenuation_distance;\n    _11193 = param_4.hair;\n    _11194 = param_4.hair_shift;\n    _11195 = param_4.hair_secondary_shift;\n    _11196 = param_4.hair_secondary_color;\n    _11197 = param_4.hair_wrap;\n    _11198 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _11142;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11173 = param_7;\n    _11175 = param_8;\n    if (_725_fa_emissive.w < 0.5f)\n    {\n        Surface _11304 = { _11173, _11174, _11175, _11176, _11177, _11178, _11179, _11180, _11181, _11182, _11183, _11184, _11185, _11186, _11187, _11188, _11189, _11190, _11191, _11192, _11193, _11194, _11195, _11196, _11197, _11198 };\n        Surface param_9 = _11304;\n        float3 param_10 = _11142;\n        fa_apply_weather(param_9, param_10);\n        _11173 = param_9.albedo;\n        _11174 = param_9.alpha;\n        _11175 = param_9.normal;\n        _11176 = param_9.metallic;\n        _11177 = param_9.roughness;\n        _11178 = param_9.occlusion;\n        _11179 = param_9.emission;\n        _11180 = param_9.clearcoat;\n        _11181 = param_9.clearcoat_roughness;\n        _11182 = param_9.sheen_color;\n        _11183 = param_9.sheen_roughness;\n        _11184 = param_9.anisotropy;\n        _11185 = param_9.anisotropy_rotation;\n        _11186 = param_9.specular;\n        _11187 = param_9.ior;\n        _11188 = param_9.specular_color;\n        _11189 = param_9.transmission;\n        _11190 = param_9.thickness;\n        _11191 = param_9.attenuation_color;\n        _11192 = param_9.attenuation_distance;\n        _11193 = param_9.hair;\n        _11194 = param_9.hair_shift;\n        _11195 = param_9.hair_secondary_shift;\n        _11196 = param_9.hair_secondary_color;\n        _11197 = param_9.hair_wrap;\n        _11198 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_10256)\n    {\n        float3 _10337;\n        if (_725_fa_retro.z > 0.5f)\n        {\n            float3 param_11 = fa_vertex_color.xyz;\n            float3 _10343 = fa_srgb_to_linear(param_11);\n            _10337 = _10343;\n        }\n        else\n        {\n            _10337 = fa_vertex_color.xyz;\n        }\n        result = _10337;\n    }\n    else\n    {\n        if (_725_fa_emissive.w > 0.5f)\n        {\n            result = _11173;\n        }\n        else\n        {\n            float3 _10363 = normalize(_11175);\n            float _10370 = clamp(_11176, 0.0f, 1.0f);\n            float _10374 = clamp(_11177, 0.0500000007450580596923828125f, 1.0f);\n            float _10378 = _10374 * _10374;\n            float _10382 = _10378 * _10378;\n            float _10387 = max(dot(_10363, _10285), 9.9999997473787516355514526367188e-05f);\n            float _10393 = 1.0f - _10370;\n            float _10394 = clamp(_11189, 0.0f, 1.0f) * _10393;\n            float3 _10403 = (_11173 * _10393) * (1.0f - _10394);\n            float3 _10410 = lerp(0.039999999105930328369140625f.xxx, _11173, _10370.xxx);\n            float3 f0 = _10410;\n            SurfaceInput _11171 = { fa_world_pos, _11142, fa_world_tangent, _10247, _11145, _10285, gl_FrontFacing };\n            SurfaceInput param_12 = _11171;\n            Surface _11357 = { _11173, _11174, _11175, _11176, _11177, _11178, _11179, _11180, _11181, _11182, _11183, _11184, _11185, _11186, _11187, _11188, _11189, _11190, _11191, _11192, _11193, _11194, _11195, _11196, _11197, _11198 };\n            Surface param_13 = _11357;\n            float3 param_14 = _10363;\n            float3 param_15 = _10285;\n            float param_16 = _10370;\n            float param_17 = _10374;\n            float3 param_18 = _10410;\n            FaLayers _10426 = fa_layers_setup(param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n            f0 = param_18;\n            float3 param_19 = _10363;\n            float3 lit = (fa_indirect_diffuse(param_19) * _10403) * _11178;\n            if (_10426.on)\n            {\n                lit *= _10426.base_scale;\n            }\n            int _10448 = fa_cl_ndir + fa_cl_local;\n            float _10536;\n            for (int ln = 0; ln < _10448; ln++)\n            {\n                int param_20 = ln;\n                int _10461 = fa_cl_light(param_20);\n                int param_21 = _10461;\n                if (fa_baked_keep(param_21) <= 0.0f)\n                {\n                    continue;\n                }\n                float3 sgn = _11142;\n                bool _10474 = _725_fa_leaf_a.x > 0.0f;\n                bool _10481;\n                if (_10474)\n                {\n                    int param_22 = _10461;\n                    _10481 = fa_light_type(param_22) < 2.5f;\n                }\n                else\n                {\n                    _10481 = _10474;\n                }\n                if (_10481)\n                {\n                    int param_23 = _10461;\n                    float3 param_24 = fa_world_pos;\n                    float3 param_25 = _11142;\n                    sgn = fa_leaf_shadow_normal(param_23, param_24, param_25);\n                }\n                int param_26 = _10461;\n                float3 param_27 = fa_world_pos;\n                float3 param_28 = sgn;\n                LightSample _10500 = fa_light_shadowed(param_26, param_27, param_28);\n                float _10507 = dot(_10363, _10500.direction);\n                float _10508 = max(_10507, 0.0f);\n                float _10514 = _10500.attenuation * _10500.shadow;\n                float3 _10519 = normalize(_10500.direction + _10285);\n                float _10524 = max(dot(_10363, _10519), 0.0f);\n                float _10529 = max(dot(_10285, _10519), 0.0f);\n                if (fa_light_is_area)\n                {\n                    if (_10426.on)\n                    {\n                        _10536 = _10426.f90;\n                    }\n                    else\n                    {\n                        _10536 = 1.0f;\n                    }\n                    int param_29 = _10461;\n                    float3 param_30 = fa_world_pos;\n                    float3 param_31 = _10363;\n                    float3 param_32 = _10285;\n                    float3 param_33 = _10403;\n                    float3 param_34 = f0;\n                    float param_35 = _10536;\n                    float param_36 = _10374;\n                    float param_37 = _10387;\n                    float param_38 = _10514;\n                    float3 area = fa_area_shade(param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n                    if (_10426.on)\n                    {\n                        FaLayers param_39 = _10426;\n                        float3 param_40 = area;\n                        int param_41 = _10461;\n                        float3 param_42 = _10363;\n                        float3 param_43 = _10285;\n                        float3 param_44 = _10500.direction;\n                        float param_45 = _10387;\n                        float param_46 = _10514;\n                        area = fa_area_layers(param_39, param_40, param_41, param_42, param_43, param_44, param_45, param_46);\n                    }\n                    lit += area;\n                }\n                else\n                {\n                    if (_10426.on)\n                    {\n                        FaLayers param_47 = _10426;\n                        float3 param_48 = _10403;\n                        float3 param_49 = f0;\n                        float3 param_50 = _10363;\n                        float3 param_51 = _10285;\n                        float3 param_52 = _10500.direction;\n                        float3 param_53 = _10519;\n                        float param_54 = _10508;\n                        float param_55 = _10387;\n                        float param_56 = _10524;\n                        float param_57 = _10529;\n                        float param_58 = _10378;\n                        float param_59 = _10382;\n                        int param_60 = _10461;\n                        lit += (fa_layers_light(param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59) * ((fa_light_rgb(param_60) * fa_light_tint) * _10514));\n                    }\n                    else\n                    {\n                        float _10638 = ((_10524 * _10524) * (_10382 - 1.0f)) + 1.0f;\n                        int param_61 = _10461;\n                        lit += (((_10403 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _10529, 5.0f))) * (((_10382 / ((3.1415927410125732421875f * _10638) * _10638)) * (0.5f / max(lerp((2.0f * _10508) * _10387, _10508 + _10387, _10378), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _10508))) * (fa_light_rgb(param_61) * fa_light_tint)) * (_10508 * _10514));\n                    }\n                }\n                if (_10474 && (!fa_light_is_area))\n                {\n                    float _10706 = clamp(-_10507, 0.0f, 1.0f);\n                    if (_10706 > 0.0f)\n                    {\n                        int param_62 = _10461;\n                        lit += (((_10403 * _725_fa_leaf_b.xyz) * (fa_light_rgb(param_62) * fa_light_tint)) * (((_10514 * _10706) * pow(clamp(dot(_10285, -_10500.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _725_fa_leaf_a.y)) * _725_fa_leaf_a.x));\n                    }\n                }\n            }\n            FaLayers param_63 = _10426;\n            float3 param_64 = _10363;\n            float3 param_65 = _10285;\n            float3 param_66 = f0;\n            float param_67 = _10374;\n            float param_68 = _11178;\n            lit += fa_layers_ibl(param_63, param_64, param_65, param_66, param_67, param_68);\n            if (_10394 > 0.0f)\n            {\n                float _10767;\n                if (_10426.on)\n                {\n                    _10767 = _10426.f90;\n                }\n                else\n                {\n                    _10767 = 1.0f;\n                }\n                float _10775;\n                if (_10426.on)\n                {\n                    _10775 = _10426.base_scale;\n                }\n                else\n                {\n                    _10775 = 1.0f;\n                }\n                Surface _11384 = { _11173, _11174, _11175, _11176, _11177, _11178, _11179, _11180, _11181, _11182, _11183, _11184, _11185, _11186, _11187, _11188, _11189, _11190, _11191, _11192, _11193, _11194, _11195, _11196, _11197, _11198 };\n                Surface param_69 = _11384;\n                float3 param_70 = _10363;\n                float3 param_71 = _10285;\n                float param_72 = _10374;\n                float3 param_73 = f0;\n                float param_74 = _10767;\n                float param_75 = _10775;\n                float param_76 = _10394;\n                float param_77 = fa_tr_blend;\n                float3 _10799 = fa_transmitted(param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76, param_77);\n                fa_tr_blend = param_77;\n                lit += _10799;\n            }\n            result = lit;\n        }\n    }\n    if (!_10256)\n    {\n        result += _11179;\n    }\n    float3 param_78 = result;\n    float3 param_79 = fa_world_pos;\n    result = fa_shadow_debug(param_78, param_79);\n    bool _10820 = _725_fa_fog.w > 0.0f;\n    bool _10827;\n    if (!_10820)\n    {\n        _10827 = _725_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _10827 = _10820;\n    }\n    if (_10827)\n    {\n        bool _10843;\n        if (_10264)\n        {\n            _10843 = gl_FragCoord.x >= _725_fa_stereo_px.x;\n        }\n        else\n        {\n            _10843 = _10264;\n        }\n        float4 _10844;\n        if (_10843)\n        {\n            _10844 = _725_fa_camera_pos_r;\n        }\n        else\n        {\n            _10844 = _725_fa_camera_pos;\n        }\n        float3 _10854 = fa_world_pos - _10844.xyz;\n        float _10860 = dot(_10854, _725_fa_fog_c.xyz);\n        bool _10864 = _725_fa_fog_c.w > 0.5f;\n        float _10865;\n        if (_10864)\n        {\n            _10865 = _10860;\n        }\n        else\n        {\n            _10865 = length(_10854);\n        }\n        float _10877 = _10865 - _725_fa_fog_b.x;\n        if (_10877 > 0.0f)\n        {\n            float _10886 = _725_fa_fog.w * _10877;\n            float tau = _10886 * _10886;\n            if (_725_fa_fog_b.y > 0.0f)\n            {\n                float _10902;\n                if (_10864)\n                {\n                    _10902 = fa_world_pos.y - (_725_fa_fog_c.y * _10860);\n                }\n                else\n                {\n                    bool _10922;\n                    if (_10264)\n                    {\n                        _10922 = gl_FragCoord.x >= _725_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _10922 = _10264;\n                    }\n                    float4 _10923;\n                    if (_10922)\n                    {\n                        _10923 = _725_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _10923 = _725_fa_camera_pos;\n                    }\n                    _10902 = _10923.y;\n                }\n                float _10942 = lerp(_10902, fa_world_pos.y, clamp(_725_fa_fog_b.x / _10865, 0.0f, 1.0f));\n                float _10946 = fa_world_pos.y - _10942;\n                float _10951 = _10942 - _725_fa_fog_b.z;\n                float _10956 = fa_world_pos.y - _725_fa_fog_b.z;\n                bool _10959 = _10951 <= 0.0f;\n                bool _10960 = !_10959;\n                bool _10966;\n                if (_10960)\n                {\n                    _10966 = _725_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10966 = _10959;\n                }\n                float _10967;\n                if (_10966)\n                {\n                    _10967 = _725_fa_fog_b.y;\n                }\n                else\n                {\n                    _10967 = _725_fa_fog_b.y * exp(-min(_725_fa_fog_b.w * _10951, 80.0f));\n                }\n                bool _10994;\n                if (_10960)\n                {\n                    _10994 = _725_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10994 = _10959;\n                }\n                float _10995;\n                if (_10994)\n                {\n                    _10995 = _725_fa_fog_b.y * _10951;\n                }\n                else\n                {\n                    _10995 = (_725_fa_fog_b.y * (1.0f - exp(-min(_725_fa_fog_b.w * _10951, 80.0f)))) / _725_fa_fog_b.w;\n                }\n                bool _11020 = _10956 <= 0.0f;\n                bool _11027;\n                if (!_11020)\n                {\n                    _11027 = _725_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11027 = _11020;\n                }\n                float _11028;\n                if (_11027)\n                {\n                    _11028 = _725_fa_fog_b.y * _10956;\n                }\n                else\n                {\n                    _11028 = (_725_fa_fog_b.y * (1.0f - exp(-min(_725_fa_fog_b.w * _10956, 80.0f)))) / _725_fa_fog_b.w;\n                }\n                float _11055;\n                if (abs(_10946) < 0.001000000047497451305389404296875f)\n                {\n                    _11055 = _10967;\n                }\n                else\n                {\n                    _11055 = (_11028 - _10995) / _10946;\n                }\n                tau += (_10877 * max(_11055, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_725_fa_retro.w > 0.5f)\n            {\n                f = clamp((_10865 - _725_fa_retro_b.x) / max(_725_fa_retro_b.y - _725_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _725_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _11108 = 1.0f - fa_tr_blend;\n        result /= _11108.xxx;\n        _11174 *= _11108;\n    }\n    if (_725_fa_retro.x > 0.0f)\n    {\n        float3 param_80 = result;\n        float3 _11125 = fa_retro_depth(param_80);\n        result = _11125;\n    }\n    fa_frag_color = float4(result, _11174);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_725",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2419",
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
            "inst_name": "_725",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2419",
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
            "inst_name": "_725",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2419",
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
            "inst_name": "_725",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2419",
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
