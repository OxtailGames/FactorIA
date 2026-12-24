{
  "format": "factoria.shader/1",
  "engine": "0.79.0",
  "template": "5c318d801aa107855a5d20a6b3635804b50d78bb15df7b3f4dcccb4f9458d420",
  "slang": "hlsl5",
  "params": [
    "ambientFlat",
    "matcapColor",
    "outlineColor",
    "outlineWidth",
    "rimColor",
    "rimLift",
    "rimLighting",
    "rimPower",
    "shadeColor",
    "shadeFromBase",
    "shadingShift",
    "shadingToony"
  ],
  "textures": [
    "matcapTex",
    "rimTex",
    "shadeTex"
  ],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _67_fa_view_proj : packoffset(c0);\n    row_major float4x4 _67_fa_light_vp : packoffset(c4);\n    float4 _67_fa_uv_scale : packoffset(c8);\n    float4 _67_fa_time : packoffset(c9);\n    float4 _67_fa_lm_so : packoffset(c10);\n    float4 _67_fa_retro : packoffset(c11);\n    float4 _67_fa_weather : packoffset(c12);\n    float4 _67_fa_weather2 : packoffset(c13);\n    float4 _67_fa_wind_a : packoffset(c14);\n    float4 _67_fa_wind_b : packoffset(c15);\n    row_major float4x4 _67_fa_view_proj_r : packoffset(c16);\n    float4 _67_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _277_ambientFlat : packoffset(c0);\n    float _277_fa_pad0 : packoffset(c0.y);\n    float _277_fa_pad1 : packoffset(c0.z);\n    float _277_fa_pad2 : packoffset(c0.w);\n    float4 _277_matcapColor : packoffset(c1);\n    float4 _277_outlineColor : packoffset(c2);\n    float _277_outlineWidth : packoffset(c3);\n    float _277_fa_pad3 : packoffset(c3.y);\n    float _277_fa_pad4 : packoffset(c3.z);\n    float _277_fa_pad5 : packoffset(c3.w);\n    float4 _277_rimColor : packoffset(c4);\n    float _277_rimLift : packoffset(c5);\n    float _277_fa_pad6 : packoffset(c5.y);\n    float _277_fa_pad7 : packoffset(c5.z);\n    float _277_fa_pad8 : packoffset(c5.w);\n    float _277_rimLighting : packoffset(c6);\n    float _277_fa_pad9 : packoffset(c6.y);\n    float _277_fa_pad10 : packoffset(c6.z);\n    float _277_fa_pad11 : packoffset(c6.w);\n    float _277_rimPower : packoffset(c7);\n    float _277_fa_pad12 : packoffset(c7.y);\n    float _277_fa_pad13 : packoffset(c7.z);\n    float _277_fa_pad14 : packoffset(c7.w);\n    float4 _277_shadeColor : packoffset(c8);\n    float _277_shadeFromBase : packoffset(c9);\n    float _277_fa_pad15 : packoffset(c9.y);\n    float _277_fa_pad16 : packoffset(c9.z);\n    float _277_fa_pad17 : packoffset(c9.w);\n    float _277_shadingShift : packoffset(c10);\n    float _277_fa_pad18 : packoffset(c10.y);\n    float _277_fa_pad19 : packoffset(c10.z);\n    float _277_fa_pad20 : packoffset(c10.w);\n    float _277_shadingToony : packoffset(c11);\n    float _277_fa_pad21 : packoffset(c11.y);\n    float _277_fa_pad22 : packoffset(c11.z);\n    float _277_fa_pad23 : packoffset(c11.w);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _149 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_149 >> 16) & 255), float((_149 >> 8) & 255), float(_149 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _198 = cross(model[1].xyz, model[2].xyz);\n    float _202 = (dot(model[0].xyz, _198) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _553 = { mul(float4(position, 1.0f), model).xyz, (((_198 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _202, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _202), texcoord0 * _67_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _553;\n}\n\nfloat4 fa_outline_hull(VertexData v, float4 clip, inout float3 world)\n{\n    float _281 = max(_277_outlineWidth, 0.0f);\n    float _285 = length(v.world_normal);\n    if ((_281 <= 0.0f) || (_285 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / _285.xxx) * _281);\n    return mul(float4(world, 1.0f), _67_fa_view_proj);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _76 = _67_fa_retro.x > 0.0f;\n    bool _83;\n    if (_76)\n    {\n        _83 = p.w > 0.0f;\n    }\n    else\n    {\n        _83 = _76;\n    }\n    if (_83)\n    {\n        float2 _97 = float2(_67_fa_retro.x * _67_fa_retro.y, _67_fa_retro.x) * 0.5f;\n        float4 _98 = p;\n        float _101 = p.w;\n        float _112 = p.w;\n        float2 _113 = (floor(((_98.xy / _101.xx) * _97) + 0.5f.xx) / _97) * _112;\n        p.x = _113.x;\n        p.y = _113.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _125;\n    if (_67_fa_retro.z > 0.5f)\n    {\n        _125 = uv * p.w;\n    }\n    else\n    {\n        _125 = uv;\n    }\n    return _125;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _332 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _560 = _332.world_pos;\n    fa_world_pos = _560;\n    fa_world_normal = _332.world_normal;\n    fa_world_tangent = _332.world_tangent;\n    fa_vertex_color = _332.color;\n    bool _358 = _67_fa_stereo.x > 0.5f;\n    int _359;\n    if (_358)\n    {\n        _359 = gl_InstanceIndex & 1;\n    }\n    else\n    {\n        _359 = 0;\n    }\n    bool _370 = _359 == 1;\n    float4x4 _371;\n    if (_370)\n    {\n        _371 = _67_fa_view_proj_r;\n    }\n    else\n    {\n        _371 = _67_fa_view_proj;\n    }\n    float4 clip = mul(float4(_560, 1.0f), _371);\n    if (_67_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _332;\n        float4 param_7 = clip;\n        float3 param_8 = _560;\n        float4 _398 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _398;\n        fa_vertex_color = float4(_277_outlineColor.xyz, -1.0f);\n    }\n    float4 param_9 = clip;\n    float4 _409 = fa_retro_snap(param_9);\n    clip = _409;\n    float2 param_10 = _332.uv;\n    float4 param_11 = _409;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    float inside = 1.0f;\n    if (_358)\n    {\n        float _427 = _370 ? 1.0f : (-1.0f);\n        float4 _573 = clip;\n        inside = _573.w + (_427 * _573.x);\n        _573.x = (0.5f * _573.x) + ((0.5f * _427) * _573.w);\n        clip = _573;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstatic const LightSample _7101 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, 0 };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _446_fa_camera_pos : packoffset(c0);\n    float4 _446_fa_ambient : packoffset(c1);\n    float4 _446_fa_base_color : packoffset(c2);\n    float4 _446_fa_emissive : packoffset(c3);\n    float4 _446_fa_model_emissive : packoffset(c4);\n    float4 _446_fa_pbr : packoffset(c5);\n    float4 _446_fa_maps : packoffset(c6);\n    float4 _446_fa_fog : packoffset(c7);\n    float4 _446_fa_fog_b : packoffset(c8);\n    float4 _446_fa_fog_c : packoffset(c9);\n    float4 _446_fa_counts : packoffset(c10);\n    float4 _446_fa_env_sky : packoffset(c11);\n    float4 _446_fa_env_horizon : packoffset(c12);\n    float4 _446_fa_time : packoffset(c13);\n    float4 _446_fa_cl_vpx : packoffset(c14);\n    float4 _446_fa_cl_vpy : packoffset(c15);\n    float4 _446_fa_cl_vpw : packoffset(c16);\n    float4 _446_fa_cl_fwd : packoffset(c17);\n    float4 _446_fa_cl_grid : packoffset(c18);\n    float4 _446_fa_cl_info : packoffset(c19);\n    float4 _446_fa_layers_a : packoffset(c20);\n    float4 _446_fa_layers_b : packoffset(c21);\n    float4 _446_fa_layers_c : packoffset(c22);\n    float4 _446_fa_layers_d : packoffset(c23);\n    float4 _446_fa_ct_a : packoffset(c24);\n    float4 _446_fa_ct_b : packoffset(c25);\n    float4 _446_fa_ct_vpx : packoffset(c26);\n    float4 _446_fa_ct_vpy : packoffset(c27);\n    float4 _446_fa_ct_vpw : packoffset(c28);\n    float4 _446_fa_ct_fwd : packoffset(c29);\n    float4 _446_fa_tr_a : packoffset(c30);\n    float4 _446_fa_tr_b : packoffset(c31);\n    float4 _446_fa_probe_sh[9] : packoffset(c32);\n    float4 _446_fa_atlas : packoffset(c41);\n    float4 _446_fa_rpa_tile : packoffset(c42);\n    float4 _446_fa_rpa_pos : packoffset(c43);\n    float4 _446_fa_rpa_bx : packoffset(c44);\n    float4 _446_fa_rpa_by : packoffset(c45);\n    float4 _446_fa_rpa_bz : packoffset(c46);\n    float4 _446_fa_rpb_tile : packoffset(c47);\n    float4 _446_fa_rpb_pos : packoffset(c48);\n    float4 _446_fa_rpb_bx : packoffset(c49);\n    float4 _446_fa_rpb_by : packoffset(c50);\n    float4 _446_fa_rpb_bz : packoffset(c51);\n    float4 _446_fa_gi : packoffset(c52);\n    float4 _446_fa_gi_px : packoffset(c53);\n    float4 _446_fa_retro : packoffset(c54);\n    float4 _446_fa_retro_b : packoffset(c55);\n    float4 _446_fa_layers_e : packoffset(c56);\n    float4 _446_fa_layers_f : packoffset(c57);\n    float4 _446_fa_leaf_a : packoffset(c58);\n    float4 _446_fa_leaf_b : packoffset(c59);\n    float4 _446_fa_weather : packoffset(c60);\n    float4 _446_fa_weather2 : packoffset(c61);\n    float4 _446_fa_weather3 : packoffset(c62);\n    float4 _446_fa_weather4 : packoffset(c63);\n    float4 _446_fa_camera_pos_r : packoffset(c64);\n    float4 _446_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2175_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2175_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2175_fa_shadow_info[4] : packoffset(c20);\n    float4 _2175_fa_shadow_split : packoffset(c24);\n    float4 _2175_fa_shadow_cfg : packoffset(c25);\n    float4 _2175_fa_shadow_bias : packoffset(c26);\n    float4 _2175_fa_shadow_eye : packoffset(c27);\n    float4 _2175_fa_shadow_fwd : packoffset(c28);\n    float4 _2175_fa_shadow_lcfg : packoffset(c29);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _4677_ambientFlat : packoffset(c0);\n    float _4677_fa_pad0 : packoffset(c0.y);\n    float _4677_fa_pad1 : packoffset(c0.z);\n    float _4677_fa_pad2 : packoffset(c0.w);\n    float4 _4677_matcapColor : packoffset(c1);\n    float4 _4677_outlineColor : packoffset(c2);\n    float _4677_outlineWidth : packoffset(c3);\n    float _4677_fa_pad3 : packoffset(c3.y);\n    float _4677_fa_pad4 : packoffset(c3.z);\n    float _4677_fa_pad5 : packoffset(c3.w);\n    float4 _4677_rimColor : packoffset(c4);\n    float _4677_rimLift : packoffset(c5);\n    float _4677_fa_pad6 : packoffset(c5.y);\n    float _4677_fa_pad7 : packoffset(c5.z);\n    float _4677_fa_pad8 : packoffset(c5.w);\n    float _4677_rimLighting : packoffset(c6);\n    float _4677_fa_pad9 : packoffset(c6.y);\n    float _4677_fa_pad10 : packoffset(c6.z);\n    float _4677_fa_pad11 : packoffset(c6.w);\n    float _4677_rimPower : packoffset(c7);\n    float _4677_fa_pad12 : packoffset(c7.y);\n    float _4677_fa_pad13 : packoffset(c7.z);\n    float _4677_fa_pad14 : packoffset(c7.w);\n    float4 _4677_shadeColor : packoffset(c8);\n    float _4677_shadeFromBase : packoffset(c9);\n    float _4677_fa_pad15 : packoffset(c9.y);\n    float _4677_fa_pad16 : packoffset(c9.z);\n    float _4677_fa_pad17 : packoffset(c9.w);\n    float _4677_shadingShift : packoffset(c10);\n    float _4677_fa_pad18 : packoffset(c10.y);\n    float _4677_fa_pad19 : packoffset(c10.z);\n    float _4677_fa_pad20 : packoffset(c10.w);\n    float _4677_shadingToony : packoffset(c11);\n    float _4677_fa_pad21 : packoffset(c11.y);\n    float _4677_fa_pad22 : packoffset(c11.z);\n    float _4677_fa_pad23 : packoffset(c11.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t10);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t11);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t12);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t13);\nTexture2D<float4> fa_probe_atlas : register(t9);\nTexture2D<float4> shadeTex : register(t8);\nSamplerState shadeTex_smp : register(s4);\nTexture2D<float4> matcapTex : register(t6);\nSamplerState matcapTex_smp : register(s2);\nTexture2D<float4> rimTex : register(t7);\nSamplerState rimTex_smp : register(s3);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _4895;\n    if (_446_fa_retro_b.z > 0.5f)\n    {\n        _4895 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _4895 = uv;\n    }\n    return _4895;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1446 = _446_fa_cl_info.x < 0.0f;\n    bool _1453;\n    if (!_1446)\n    {\n        _1453 = _446_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1453 = _1446;\n    }\n    bool _1461;\n    if (!_1453)\n    {\n        _1461 = _446_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1461 = _1453;\n    }\n    bool _1468;\n    if (!_1461)\n    {\n        _1468 = _446_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1468 = _1461;\n    }\n    bool _1475;\n    if (!_1468)\n    {\n        _1475 = _446_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1475 = _1468;\n    }\n    if (_1475)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1485 = float4(world_pos, 1.0f);\n    float _1491 = dot(_446_fa_cl_vpw, _1485);\n    if (!(_1491 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1513 = float2(dot(_446_fa_cl_vpx, _1485), dot(_446_fa_cl_vpy, _1485)) / _1491.xx;\n    int _1517 = int(_446_fa_cl_grid.x);\n    int _1521 = int(_446_fa_cl_grid.y);\n    int param = (int(_446_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_446_fa_cl_fwd.xyz, world_pos) + _446_fa_cl_fwd.w, _446_fa_cl_grid.w) / _446_fa_cl_grid.w) * _446_fa_cl_grid.z)), 0, int(_446_fa_cl_info.y) - 1) * _1521) + clamp(int(floor(((_1513.y * 0.5f) + 0.5f) * _446_fa_cl_grid.y)), 0, _1521 - 1)) * _1517)) + clamp(int(floor(((_1513.x * 0.5f) + 0.5f) * _446_fa_cl_grid.x)), 0, _1517 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1597 = fa_cluster_texel(param);\n    return int2(int(_1597.x), int(_1597.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _4388 = dot(_446_fa_ct_fwd.xyz, world_pos) + _446_fa_ct_fwd.w;\n    float _4391 = fwidth(_4388);\n    bool _4394 = _446_fa_ct_b.y > 0.5f;\n    bool _4401;\n    if (!_4394)\n    {\n        _4401 = _446_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _4401 = _4394;\n    }\n    if (_4401)\n    {\n        fa_rt_slope = min(1.5f * _4391, 0.100000001490116119384765625f * _4388);\n    }\n    fa_cl_ndir = int(_446_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _4417 = fa_cluster_lookup(param);\n    fa_cl_slot = _4417.x;\n    fa_cl_local = _4417.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _4879 = fa_linear_to_srgb(param);\n        c = _4879;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _4887 = fa_srgb_to_linear(param_1);\n            c = _4887;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _355;\n    if (i.front_facing)\n    {\n        _355 = i.world_normal;\n    }\n    else\n    {\n        _355 = -i.world_normal;\n    }\n    float3 _379 = normalize(i.world_tangent.xyz - (_355 * dot(_355, i.world_tangent.xyz)));\n    float3 _406 = normalize(((_379 * m.x) + ((cross(_355, _379) * i.world_tangent.w) * m.y)) + (_355 * m.z));\n    float3 _409;\n    if (i.front_facing)\n    {\n        _409 = _406;\n    }\n    else\n    {\n        _409 = -_406;\n    }\n    return _409;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _446_fa_env_horizon.w);\n    float param = _446_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _5040 = fa_tex_fix(param_2, param_3);\n    float4 _7036 = base_t;\n    _7036.x = _5040.x;\n    _7036.y = _5040.y;\n    _7036.z = _5040.z;\n    base_t = _7036;\n    float4 _5054 = (_7036 * _446_fa_base_color) * i.vertex_color;\n    float3 _6836 = i.world_normal;\n    float2 _6859 = 0.0f.xx;\n    if (_446_fa_maps.z > 0.5f)\n    {\n        float param_4 = _446_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _446_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _5090 = fa_tex_fix(param_6, param_7);\n        float3 m = (_5090 * 2.0f) - 1.0f.xxx;\n        bool _5097 = _446_fa_layers_f.w > 0.5f;\n        bool _5104;\n        if (_5097)\n        {\n            _5104 = _446_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _5104 = _5097;\n        }\n        if (_5104)\n        {\n            _6859 = m.xy;\n        }\n        else\n        {\n            float3 _5113 = m;\n            float2 _5115 = _5113.xy * _446_fa_maps.x;\n            float3 _7044 = _5113;\n            _7044.x = _5115.x;\n            _7044.y = _5115.y;\n            m = _7044;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _7044;\n            _6836 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _446_fa_env_horizon.w);\n    float param_10 = _446_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _5145 = fa_tex_fix(param_12, param_13);\n    float4 _7047 = mrt;\n    _7047.x = _5145.x;\n    _7047.y = _5145.y;\n    _7047.z = _5145.z;\n    mrt = _7047;\n    float4 _5175 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _446_fa_env_horizon.w);\n    float param_14 = _446_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _5175.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _5186 = fa_tex_fix(param_16, param_17);\n    float param_18 = _446_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _446_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _5218 = fa_tex_fix(param_20, param_21);\n    float _6841 = _446_fa_layers_a.x;\n    float _6842 = _446_fa_layers_a.y;\n    float _6845 = _446_fa_layers_a.z;\n    float _6844 = _446_fa_layers_b.w;\n    float _6847 = _446_fa_layers_c.x;\n    if (_446_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_446_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _6841 *= _5186.y;\n            _6842 *= _5186.z;\n            _6844 *= _5175.w;\n        }\n        if (_446_fa_layers_c.z > 1.5f)\n        {\n            _6845 *= mrt.x;\n            _6847 *= mrt.w;\n        }\n    }\n    Surface _6886 = { _5054.xyz, _5054.w, _6836, clamp(_446_fa_pbr.x * _5145.z, 0.0f, 1.0f), clamp(_446_fa_pbr.y * _5145.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_446_fa_maps.y * (_5186.x - 1.0f)), _446_fa_emissive.xyz + (_446_fa_model_emissive.xyz * _5218), _6841, _6842, _446_fa_layers_b.xyz, _6844, _6845, _446_fa_layers_a.w, _6847, _446_fa_layers_c.y, _446_fa_layers_d.xyz, _446_fa_tr_a.x, _446_fa_tr_a.y, _446_fa_tr_b.xyz, _446_fa_tr_a.z, _446_fa_layers_e.x, _446_fa_layers_e.y, _446_fa_layers_e.z, _446_fa_layers_f.xyz, _446_fa_layers_e.w, _6859 };\n    return _6886;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n    float3 _4604 = normalize(s.normal);\n    float3 _4617 = normalize(float3(i.view_dir.z, 0.0f, -i.view_dir.x) + float3(9.9999997473787516355514526367188e-06f, 0.0f, 0.0f));\n    toonShade = shadeTex.SampleBias(shadeTex_smp, i.uv, _446_fa_env_horizon.w).xyz;\n    toonMatcap = matcapTex.SampleBias(matcapTex_smp, (float2(dot(_4617, _4604), -dot(cross(i.view_dir, _4617), _4604)) * 0.49500000476837158203125f) + 0.5f.xx, _446_fa_env_horizon.w).xyz;\n    toonRim = rimTex.SampleBias(rimTex_smp, i.uv, _446_fa_env_horizon.w).xyz;\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1670 = rect.zw - rect.xy;\n    float2 _1674 = _1670 * atlas;\n    float2 _1678 = ddx * _1674;\n    float2 _1682 = ddy * _1674;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1670), clamp(0.5f * log2(max(max(dot(_1678, _1678), dot(_1682, _1682)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1715 = _446_fa_counts.y < 0.5f;\n    bool _1722;\n    if (!_1715)\n    {\n        _1722 = _446_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1722 = _1715;\n    }\n    if (_1722)\n    {\n        return;\n    }\n    float3 _1728 = ddx(world_pos);\n    float3 _1731 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1735 = fa_cluster_texel(param);\n    int _1739 = int(_1735.w);\n    if (_1739 < 1)\n    {\n        return;\n    }\n    int _1749 = int(_446_fa_counts.y + 0.5f);\n    int param_1 = _1749;\n    float4 _1753 = fa_light_texel(param_1);\n    float2 _1756 = _1753.yz;\n    int _1760 = int(_1753.w);\n    int param_2 = _1749 + 1;\n    float4 _1765 = fa_light_texel(param_2);\n    float _1766 = _1765.x;\n    int _1772 = int(_446_fa_counts.w + 0.5f) - 1;\n    int _1776 = int(_1735.z);\n    float3 _2041;\n    for (int k = 0; k < _1739; k++)\n    {\n        int _1789 = _1776 + k;\n        int param_3 = _1760 + (_1789 >> 2);\n        int _1806 = (_1749 + 2) + (int(fa_light_texel(param_3)[_1789 & 3]) * 7);\n        int param_4 = _1806 + 6;\n        float4 _1811 = fa_light_texel(param_4);\n        if (((int(_1811.w + 0.5f) >> _1772) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1806;\n        float4 _1826 = fa_light_texel(param_5);\n        int param_6 = _1806 + 1;\n        float4 _1831 = fa_light_texel(param_6);\n        int param_7 = _1806 + 2;\n        float4 _1836 = fa_light_texel(param_7);\n        float3 _1839 = _1826.xyz;\n        float _1844 = dot(_1839, world_pos) + _1826.w;\n        float3 _1846 = _1831.xyz;\n        float _1851 = dot(_1846, world_pos) + _1831.w;\n        float3 _1853 = _1836.xyz;\n        float _1858 = dot(_1853, world_pos) + _1836.w;\n        bool _1863 = abs(_1844) > 0.5f;\n        bool _1871;\n        if (!_1863)\n        {\n            _1871 = abs(_1851) > 0.5f;\n        }\n        else\n        {\n            _1871 = _1863;\n        }\n        bool _1879;\n        if (!_1871)\n        {\n            _1879 = abs(_1858) > 0.5f;\n        }\n        else\n        {\n            _1879 = _1871;\n        }\n        if (_1879)\n        {\n            continue;\n        }\n        float _1894 = clamp(dot(geo_normal, normalize(_1853)) * _1811.z, 0.0f, 1.0f);\n        if (_1894 <= 0.0f)\n        {\n            continue;\n        }\n        float _1914 = (clamp((0.5f - abs(_1858)) * 10.0f, 0.0f, 1.0f) * _1894) * _1811.x;\n        float2 _1922 = float2(_1844 + 0.5f, 0.5f - _1851);\n        float2 _1932 = float2(dot(_1839, _1728), dot(_1846, _1728));\n        float2 _1942 = float2(dot(_1839, _1731), dot(_1846, _1731));\n        int param_8 = _1806 + 5;\n        float4 _1947 = fa_light_texel(param_8);\n        int param_9 = _1806 + 3;\n        float4 _1952 = fa_light_texel(param_9);\n        int param_10 = _1806 + 4;\n        float4 _1957 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _1947.xyz;\n        bool _1967 = _1952.z > _1952.x;\n        if (_1967)\n        {\n            float4 param_11 = _1952;\n            float2 param_12 = _1922;\n            float2 param_13 = _1756;\n            float2 param_14 = _1932;\n            float2 param_15 = _1942;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1766 > 0.5f) && (_1766 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _1993 = fa_dc_to_linear(param_16);\n                float4 _6937 = tx;\n                _6937.x = _1993.x;\n                _6937.y = _1993.y;\n                _6937.z = _1993.z;\n                tx = _6937;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_1914 * tex_a) * _1947.w, 0.0f, 1.0f).xxx);\n        if (_1957.z > _1957.x)\n        {\n            float4 param_17 = _1957;\n            float2 param_18 = _1922;\n            float2 param_19 = _1756;\n            float2 param_20 = _1932;\n            float2 param_21 = _1942;\n            float4 _2037 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1766 > 1.5f)\n            {\n                float3 param_22 = _2037.xyz;\n                float3 _2047 = fa_dc_to_srgb(param_22);\n                _2041 = _2047;\n            }\n            else\n            {\n                _2041 = _2037.xyz;\n            }\n            float3 _2056 = (_2041 * 2.0f) - 1.0f.xxx;\n            float2 _2061 = _2056.xy * _1811.y;\n            float3 _2083 = (normalize(_1839) * _2061.x) + (normalize(_1846) * _2061.y);\n            float3 _2086 = normalize(normal);\n            normal = normalize(lerp(_2086, normalize((_2086 * max(_2056.z, 0.0500000007450580596923828125f)) + (_2083 - (_2086 * dot(_2086, _2083)))), clamp(_1914 * (_1967 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _5554 = ix < org.x;\n    bool _5563;\n    if (!_5554)\n    {\n        _5563 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _5563 = _5554;\n    }\n    bool _5571;\n    if (!_5563)\n    {\n        _5571 = iz < org.y;\n    }\n    else\n    {\n        _5571 = _5563;\n    }\n    bool _5580;\n    if (!_5571)\n    {\n        _5580 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _5580 = _5571;\n    }\n    if (_5580)\n    {\n        return 0.0f;\n    }\n    int _5590 = ((ix & 31) * 32) + (iz & 31);\n    int _5595 = base + (_5590 >> 2);\n    float4 _5606 = fa_light_tex.Load(int3(int2(_5595 & 1023, _5595 >> 10), 0));\n    int _5609 = _5590 & 3;\n    float _5613;\n    if (_5609 == 0)\n    {\n        _5613 = _5606.x;\n    }\n    else\n    {\n        float _5621;\n        if (_5609 == 1)\n        {\n            _5621 = _5606.y;\n        }\n        else\n        {\n            float _5629;\n            if (_5609 == 2)\n            {\n                _5629 = _5606.z;\n            }\n            else\n            {\n                _5629 = _5606.w;\n            }\n            _5621 = _5629;\n        }\n        _5613 = _5621;\n    }\n    return float(y < (_5613 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_446_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _5659 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _5664 = _5659.xz - 0.5f.xx;\n    float2 _5667 = floor(_5664);\n    float2 _5671 = _5664 - _5667;\n    int _5675 = int(_5667.x);\n    int _5679 = int(_5667.y);\n    int _5683 = int(_446_fa_weather3.x);\n    int2 _5691 = int2(int(_446_fa_weather3.y), int(_446_fa_weather3.z));\n    int param = _5675;\n    int param_1 = _5679;\n    float _5699 = _5659.y;\n    float param_2 = _5699;\n    int param_3 = _5683;\n    int2 param_4 = _5691;\n    int _5707 = _5675 + 1;\n    int param_5 = _5707;\n    int param_6 = _5679;\n    float param_7 = _5699;\n    int param_8 = _5683;\n    int2 param_9 = _5691;\n    int _5721 = _5679 + 1;\n    int param_10 = _5675;\n    int param_11 = _5721;\n    float param_12 = _5699;\n    int param_13 = _5683;\n    int2 param_14 = _5691;\n    int param_15 = _5707;\n    int param_16 = _5721;\n    float param_17 = _5699;\n    int param_18 = _5683;\n    int2 param_19 = _5691;\n    float _5751 = _5671.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _5751), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _5751), _5671.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _446_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _5340 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _5350 = _5340 + dot(_5340, _5340.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_5350.x + _5350.y) * _5350.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _5364 = floor(p);\n    float2 _5367 = frac(p);\n    float2 _5375 = (_5367 * _5367) * (3.0f.xx - (_5367 * 2.0f));\n    float2 _5380 = mod(_5364, period.xx);\n    float2 _5387 = mod(_5364 + 1.0f.xx, period.xx);\n    float2 param = _5380;\n    float2 param_1 = float2(_5387.x, _5380.y);\n    float _5399 = _5375.x;\n    float2 param_2 = float2(_5380.x, _5387.y);\n    float2 param_3 = _5387;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _5399), lerp(fa_hash21(param_2), fa_hash21(param_3), _5399), _5375.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _5442 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_5442 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _5450 = xz * 3.0f;\n    float2 _5456 = mod(floor(_5450), 3840.0f.xx);\n    float2 param = _5456 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _5475 = frac(_5450) - 0.5f.xx;\n    float2 param_1 = _5456 + 3.0f.xx;\n    float2 param_2 = _5456 + 29.0f.xx;\n    float2 _5493 = _5475 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _5456 + 17.0f.xx;\n    float _5505 = frac((_446_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _5508 = length(_5493);\n    float _5513 = _5508 - (_5505 * 0.3499999940395355224609375f);\n    return (_5493 / max(_5508, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_5513 * 70.0f) * (((1.0f - _5505) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_5513)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_5475.x), abs(_5475.y))))) * _5442);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _5767 = clamp(_446_fa_weather.x, 0.0f, 1.0f);\n    float wet = _5767;\n    float _5771 = clamp(_446_fa_weather.y, 0.0f, 1.0f);\n    float snow = _5771;\n    float _5775 = clamp(_446_fa_weather.w, 0.0f, 1.0f);\n    float pud = _5775;\n    if (((_5767 <= 0.0f) && (_5771 <= 0.0f)) && (_5775 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _5793 = 1.0f - fa_shelter(param);\n    float _5795 = wet;\n    float _5796 = _5795 * _5793;\n    wet = _5796;\n    float _5798 = snow;\n    float _5799 = _5798 * _5793;\n    snow = _5799;\n    float _5801 = pud;\n    float _5802 = _5801 * _5793;\n    pud = _5802;\n    if (((_5796 <= 0.0f) && (_5799 <= 0.0f)) && (_5802 <= 0.0f))\n    {\n        return;\n    }\n    float3 _5817 = s.normal;\n    float _5821 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_5817).y);\n    float _5824 = s.metallic;\n    float _5826 = 1.0f - clamp(_5824, 0.0f, 1.0f);\n    float _5830 = 1.0f - _5821;\n    float _5831 = wet * _5830;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _5831) * _5826));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _5831);\n    float _5854 = (0.300000011920928955078125f * _5831) * _5826;\n    if (_5854 > s.clearcoat)\n    {\n        s.clearcoat = _5854;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _5867;\n    if (pud > 0.0f)\n    {\n        _5867 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _5867 = 0.0f;\n    }\n    if (_5867 > 0.0f)\n    {\n        float2 _5885 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _5885 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_5885 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _5919 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _5867) * _5830;\n        if (_5919 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _5919.xxx);\n            float _5934 = clamp(_446_fa_weather2.x, 0.0f, 1.0f);\n            if (_5934 > 0.0f)\n            {\n                float2 param_5 = _5885;\n                float param_6 = _5934;\n                float param_7 = fa_footprint;\n                float2 _5946 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_5946.x, 0.0f, _5946.y) * _5919);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _5919));\n            s.metallic *= (1.0f - _5919);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _5919);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _5919);\n            s.clearcoat = max(s.clearcoat, _5919);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_446_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_5821 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _5830;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _5821);\n    s.clearcoat *= _5830;\n}\n\nfloat3 fa_param_color(float3 c)\n{\n    float3 _422 = max(c, 0.0f.xxx);\n    float3 _442 = lerp(pow((_422 + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), _422 * 0.077399380505084991455078125f.xxx, step(_422, 0.040449999272823333740234375f.xxx));\n    bool3 _456 = (_446_fa_retro.z > 0.5f).xxx;\n    return float3(_456.x ? _442.x : c.x, _456.y ? _442.y : c.y, _456.z ? _442.z : c.z);\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return _7101;\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_446_fa_cl_info.x) + int(_446_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_446_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _4358;\n    if (fa_lm.z > 0.5f)\n    {\n        _4358 = 0.0f;\n    }\n    else\n    {\n        _4358 = 1.0f - clamp(_446_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _4369 = _4358 < 1.0f;\n    bool _4375;\n    if (_4369)\n    {\n        int param = li;\n        _4375 = fa_light_baked(param);\n    }\n    else\n    {\n        _4375 = _4369;\n    }\n    return _4375 ? _4358 : 1.0f;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _675 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _688 = (c - (ru * hx)) - p;\n        float3 _694 = ru * (2.0f * hx);\n        float _700 = max(dot(_694, _694), 9.9999999392252902907785028219223e-09f);\n        float _704 = dot(_688, _694);\n        float t = clamp((-_704) / _700, 0.0f, 1.0f);\n        if (_675)\n        {\n            float _719 = dot(r, _694);\n            float _725 = _700 - (_719 * _719);\n            if (abs(_725) > (9.9999997473787516355514526367188e-06f * _700))\n            {\n                t = clamp(((dot(r, _688) * _719) - _704) / _725, 0.0f, 1.0f);\n            }\n        }\n        return (p + _688) + (_694 * t);\n    }\n    float3 q = p;\n    float _757 = dot(r, axis);\n    bool _765;\n    if (_675)\n    {\n        _765 = abs(_757) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _765 = _675;\n    }\n    if (_765)\n    {\n        float _775 = dot(c - p, axis) / _757;\n        if (_775 > 0.0f)\n        {\n            q = p + (r * _775);\n        }\n    }\n    float3 _788 = q - c;\n    float2 xy = float2(dot(_788, ru), dot(_788, uu));\n    if (shape > 0.5f)\n    {\n        float _803 = length(xy);\n        if (_803 > hx)\n        {\n            xy *= (hx / _803);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _557_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _557_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _595 = dot(d, right);\n    float _599 = dot(d, up);\n    float _610;\n    if (((_595 * _595) + (_599 * _599)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _610 = atan2(_599, _595) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _610 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_610 - floor(_610)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _462 = abs(d);\n    float _464 = _462.x;\n    float _466 = _462.y;\n    bool _467 = _464 >= _466;\n    bool _475;\n    if (_467)\n    {\n        _475 = _464 >= _462.z;\n    }\n    else\n    {\n        _475 = _467;\n    }\n    int _476;\n    if (_475)\n    {\n        _476 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _490;\n        if (_466 >= _462.z)\n        {\n            _490 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _490 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _476 = _490;\n    }\n    return _476;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _841 = fa_light_base(param);\n    bool _845 = _446_fa_ambient.w > 4.5f;\n    int param_1 = _841;\n    float4 _849 = fa_light_texel(param_1);\n    int param_2 = _841 + 1;\n    float4 _854 = fa_light_texel(param_2);\n    float _857 = _854.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _867 = _845 && (_857 > 2.5f);\n    fa_light_is_area = _867;\n    bool _869 = _857 < 0.5f;\n    float3 l;\n    if (_869)\n    {\n        l = normalize(_849.xyz);\n        if (_845)\n        {\n            int param_3 = _841 + 6;\n            float4 _883 = fa_light_texel(param_3);\n            if (_883.z > 0.5f)\n            {\n                int param_4 = _841 + 4;\n                float4 _893 = fa_light_texel(param_4);\n                int param_5 = _841 + 5;\n                float4 _898 = fa_light_texel(param_5);\n                float2 param_6 = _883.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _893.xyz) * _893.w, (-dot(world_pos, _898.xyz)) * _898.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _928 = _849.xyz;\n        float3 _930 = _928 - world_pos;\n        float3 to_light = _930;\n        float _933 = length(_930);\n        float reach = _933;\n        bool front = true;\n        if (_867)\n        {\n            int param_8 = _841 + 7;\n            reach = max(_933 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _841 + 4;\n            float4 _957 = fa_light_texel(param_9);\n            int param_10 = _841 + 5;\n            float4 _962 = fa_light_texel(param_10);\n            int param_11 = _841 + 6;\n            float4 _967 = fa_light_texel(param_11);\n            float _968 = _967.w;\n            int param_12 = _841 + 2;\n            float3 _975 = normalize(fa_light_texel(param_12).xyz);\n            bool _977 = _968 > 1.5f;\n            bool _985;\n            if (!_977)\n            {\n                _985 = dot(_975, to_light) < 0.0f;\n            }\n            else\n            {\n                _985 = _977;\n            }\n            front = _985;\n            float3 r = 0.0f.xxx;\n            bool _991 = _446_fa_stereo_px.x > 0.0f;\n            bool _1002;\n            if (_991)\n            {\n                _1002 = gl_FragCoord.x >= _446_fa_stereo_px.x;\n            }\n            else\n            {\n                _1002 = _991;\n            }\n            float4 _1003;\n            if (_1002)\n            {\n                _1003 = _446_fa_camera_pos_r;\n            }\n            else\n            {\n                _1003 = _446_fa_camera_pos;\n            }\n            float3 _1016 = _1003.xyz - world_pos;\n            bool _1020 = dot(n, n) > 0.5f;\n            bool _1028;\n            if (_1020)\n            {\n                _1028 = dot(_1016, _1016) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1028 = _1020;\n            }\n            if (_1028)\n            {\n                r = reflect(-normalize(_1016), normalize(n));\n            }\n            float3 param_13 = _928;\n            float3 param_14 = _975;\n            float3 param_15 = _957.xyz;\n            float3 param_16 = _962.xyz;\n            float param_17 = _957.w;\n            float param_18 = _962.w;\n            float param_19 = _968;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1064 = length(to_light);\n        dist = _1064;\n        l = to_light / max(_1064, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1078 = reach / max(_849.w, 0.001000000047497451305389404296875f);\n        float _1084 = clamp(1.0f - (_1078 * _1078), 0.0f, 1.0f);\n        float _1086;\n        if (front)\n        {\n            _1086 = _1084 * _1084;\n        }\n        else\n        {\n            _1086 = 0.0f;\n        }\n        atten = _1086;\n        bool _1097 = _857 < 2.5f;\n        if ((_857 > 1.5f) && _1097)\n        {\n            int param_22 = _841 + 2;\n            float4 _1105 = fa_light_texel(param_22);\n            float _1115 = _1105.w;\n            int param_23 = _841 + 3;\n            float4 _1120 = fa_light_texel(param_23);\n            float _1121 = _1120.x;\n            float cos_inner = _1121;\n            if (_1121 > 1.5f)\n            {\n                cos_inner = lerp(_1115, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1115, cos_inner, dot(-l, normalize(_1105.xyz)));\n        }\n        if (_845 && (_857 < 1.5f))\n        {\n            int param_24 = _841 + 6;\n            float4 _1145 = fa_light_texel(param_24);\n            if (_1145.z > 0.5f)\n            {\n                float3 _1153 = -to_light;\n                int param_25 = _841 + 4;\n                int param_26 = _841 + 5;\n                float3 _1167 = fa_light_texel(param_25).xyz;\n                float3 _1171 = fa_light_texel(param_26).xyz;\n                float3 _1180 = float3(dot(_1153, _1167), dot(_1153, _1171), dot(_1153, cross(_1167, _1171)));\n                float3 param_27 = _1180;\n                int _1184 = fa_cube_face(param_27);\n                int param_28 = _1184;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1211 = float2(dot(_1180, cross(param_29, param_30)), dot(_1180, param_30)) / max(dot(_1180, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1215 = _1184 / 3;\n                float2 param_31 = _1145.xy + (float2(float(_1184 - (_1215 * 3)), float(_1215)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1211.x), 0.5f - (0.5f * _1211.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _841 + 7;\n            float4 _1245 = fa_light_texel(param_33);\n            if (_1245.z > 0.5f)\n            {\n                int param_34 = _841 + 2;\n                int param_35 = _841 + 4;\n                int param_36 = _841 + 5;\n                float2 param_37 = _1245.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_845 && _1097)\n            {\n                int param_42 = _841 + 6;\n                float4 _1292 = fa_light_texel(param_42);\n                int param_43 = _841 + 7;\n                float4 _1297 = fa_light_texel(param_43);\n                bool _1300 = _1292.z > 0.5f;\n                bool _1307;\n                if (!_1300)\n                {\n                    _1307 = _1297.z > 0.5f;\n                }\n                else\n                {\n                    _1307 = _1300;\n                }\n                if (_1307)\n                {\n                    int param_44 = _841 + 2;\n                    float4 _1314 = fa_light_texel(param_44);\n                    float3 _1318 = normalize(_1314.xyz);\n                    int param_45 = _841 + 4;\n                    float4 _1323 = fa_light_texel(param_45);\n                    int param_46 = _841 + 5;\n                    float4 _1328 = fa_light_texel(param_46);\n                    if (_1300)\n                    {\n                        float3 _1336 = -to_light;\n                        float _1343 = _1314.w;\n                        float _1359 = 0.5f / max(dot(_1336, _1318) * (sqrt(max(1.0f - (_1343 * _1343), 0.0f)) / max(_1343, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1292.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1336, _1323.xyz) * _1359), 0.5f - (dot(_1336, _1328.xyz) * _1359));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1297.z > 0.5f)\n                    {\n                        float2 param_49 = _1297.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1318;\n                        float3 param_52 = _1323.xyz;\n                        float3 param_53 = _1328.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _6783 = _854.xyz * atten;\n    if (_845)\n    {\n        _6783 *= fa_light_tint;\n    }\n    int _1428;\n    if (_869)\n    {\n        _1428 = 0;\n    }\n    else\n    {\n        _1428 = ((_857 > 1.5f) && (_857 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _6794 = { l, _6783, atten, 1.0f, dist, _1428 };\n    return _6794;\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _4446 = n < 0;\n    bool _4453;\n    if (!_4446)\n    {\n        _4453 = n >= fa_light_count();\n    }\n    else\n    {\n        _4453 = _4446;\n    }\n    if (_4453)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _4461 = fa_cl_light(param);\n    int param_1 = _4461;\n    float _4465 = fa_baked_keep(param_1);\n    if (_4465 <= 0.0f)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _4461;\n    float3 param_3 = i.world_pos;\n    float3 param_4 = i.world_normal;\n    LightSample _4481 = fa_light_sample_n(param_2, param_3, param_4);\n    LightSample _6826 = { _4481.direction, _4481.color * _4465, _4481.attenuation * _4465, _4481.shadow, _4481._distance, _4481.type };\n    return _6826;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _3407 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _3410 = _3407.w > 0.5f;\n    bool _3420;\n    if (_3410)\n    {\n        _3420 = abs(d - _3407.x) <= tol;\n    }\n    else\n    {\n        _3420 = _3410;\n    }\n    if (_3420)\n    {\n        best = min(best, mod(floor(_3407.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2222 = fa_shadow_depth(param, param_1);\n    float _2226;\n    if (conv.x < 0.5f)\n    {\n        _2226 = _2222;\n    }\n    else\n    {\n        _2226 = (conv.y * conv.z) / (conv.z - (_2222 * (conv.z - conv.y)));\n    }\n    return _2226;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2126;\n    if (gl_FragCoord.x >= _446_fa_stereo_px.x)\n    {\n        _2126 = _446_fa_stereo_px.x;\n    }\n    else\n    {\n        _2126 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2126, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2272 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2278 = float2(cos(_2272), sin(_2272));\n    float2 dir = _2278;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2287;\n        if (k < 0.0f)\n        {\n            _2287 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2287 = k;\n        }\n        float _2306 = clamp((_2287 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2325 = sqrt((float(i) + 0.5f) * 0.0625f) * _2306;\n            float2 param_3 = uv + (dir * (_2175_fa_shadow_bias.zw * _2325));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2339 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2339 < (zr - (_2325 * plane)))\n            {\n                sum += _2339;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2367 = sum / cnt;\n        float _2377;\n        if (k < 0.0f)\n        {\n            _2377 = (-k) / max(_2367, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2377 = k;\n        }\n        radius = clamp(((max(zr - _2367, 0.0f) * unit) * _2377) / texel_m, 1.5f, 16.0f);\n        dir = _2278;\n    }\n    float lit = 0.0f;\n    int _2403 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2403; i_1++)\n    {\n        float _2422 = sqrt((float(i_1) + 0.5f) / float(_2403)) * radius;\n        float2 param_7 = uv + (dir * (_2175_fa_shadow_bias.zw * _2422));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2422 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2403);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2627 = _446_fa_pbr.z < 0.5f;\n    bool _2634;\n    if (!_2627)\n    {\n        _2634 = _2175_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2634 = _2627;\n    }\n    if (_2634)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2175_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2647 = fa_light_texel(param);\n    float _2648 = _2647.x;\n    if (_2648 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2657 = int(_2648 + 0.5f);\n    int param_1 = _2657;\n    float4 _2661 = fa_light_texel(param_1);\n    int param_2 = _2657 + 1;\n    float4 _2666 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2669 = _2661.y;\n    if (_2669 > 0.0f)\n    {\n        float _2686 = 1.0f - smoothstep(0.75f * _2669, _2669, length(world - _2175_fa_shadow_eye.xyz));\n        fade = _2686;\n        if (_2686 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2661.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2710 = (_2657 + 2) + (face * 6);\n    int param_4 = _2710;\n    int param_5 = _2710 + 1;\n    int param_6 = _2710 + 3;\n    float4 _2724 = fa_light_texel(param_6);\n    int param_7 = _2710 + 4;\n    float4 _2729 = fa_light_texel(param_7);\n    int param_8 = _2710 + 5;\n    float4 _2734 = fa_light_texel(param_8);\n    float _2746 = _2734.x * max(dot(_2724, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2751 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2774 = clamp(dot(n, _2724.xyz), -1.0f, 1.0f);\n    float _2793 = min(sqrt(1.0f - (_2774 * _2774)) / max(abs(dot(n, world - lpos)) / max(dot(_2724, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _2796 = _2666.y;\n    float _2798;\n    if (_2796 > 0.0f)\n    {\n        _2798 = _2796;\n    }\n    else\n    {\n        _2798 = 1.5f * _2746;\n    }\n    float4 _2818 = float4(world + (n * (_2798 * sqrt(1.0f - (_2751 * _2751)))), 1.0f);\n    float _2822 = dot(_2724, _2818);\n    float _2825 = _2734.y;\n    if (_2822 < _2825)\n    {\n        return 1.0f;\n    }\n    float2 _2840 = float2(dot(fa_light_texel(param_4), _2818), dot(fa_light_texel(param_5), _2818)) / _2822.xx;\n    float _2842 = _2840.x;\n    bool _2845 = _2842 < _2729.x;\n    bool _2854;\n    if (!_2845)\n    {\n        _2854 = _2842 > _2729.z;\n    }\n    else\n    {\n        _2854 = _2845;\n    }\n    bool _2863;\n    if (!_2854)\n    {\n        _2863 = _2840.y < _2729.y;\n    }\n    else\n    {\n        _2863 = _2854;\n    }\n    bool _2872;\n    if (!_2863)\n    {\n        _2872 = _2840.y > _2729.w;\n    }\n    else\n    {\n        _2872 = _2863;\n    }\n    if (_2872)\n    {\n        return 1.0f;\n    }\n    float _2878 = _2666.x;\n    float _2880;\n    if (_2878 > 0.0f)\n    {\n        _2880 = _2878;\n    }\n    else\n    {\n        _2880 = 1.5f * _2746;\n    }\n    float2 param_9 = _2840;\n    float4 param_10 = _2729;\n    float param_11 = _2822 - (_2880 * (1.0f + (0.5f * _2793)));\n    float param_12 = _2746;\n    float param_13 = 1.0f;\n    float param_14 = _2734.z * 0.25f;\n    float param_15 = (_2746 * min(_2793, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _2825, _2734.z);\n    int param_17 = int(_2661.z + 0.5f);\n    float param_18 = _2661.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _3440 = _446_fa_ct_b.w > 0.5f;\n    bool _3446;\n    if (_3440)\n    {\n        _3446 = _446_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3446 = _3440;\n    }\n    bool _3452;\n    if (_3446)\n    {\n        _3452 = _2175_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3452 = _3446;\n    }\n    if (_3452)\n    {\n        int param = (int(_2175_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3464 = fa_light_texel(param);\n        float _3465 = _3464.z;\n        if (_3465 > 0.5f)\n        {\n            traced = true;\n            float _3478 = dot(_446_fa_ct_fwd.xyz, world) + _446_fa_ct_fwd.w;\n            float _3484 = ((0.00200000009499490261077880859375f * _3478) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _3490 = float4(world, 1.0f);\n            float _3495 = dot(_446_fa_ct_vpw, _3490);\n            if (_3495 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3512 = float2(dot(_446_fa_ct_vpx, _3490), dot(_446_fa_ct_vpy, _3490)) / _3495.xx;\n                float _3517 = (_3512.x * 0.5f) + 0.5f;\n                float _3521;\n                if (_446_fa_ct_a.y > 0.5f)\n                {\n                    _3521 = (_3512.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3521 = 0.5f - (_3512.y * 0.5f);\n                }\n                bool _3537 = _3517 >= 0.0f;\n                bool _3543;\n                if (_3537)\n                {\n                    _3543 = _3517 < 1.0f;\n                }\n                else\n                {\n                    _3543 = _3537;\n                }\n                bool _3549;\n                if (_3543)\n                {\n                    _3549 = _3521 >= 0.0f;\n                }\n                else\n                {\n                    _3549 = _3543;\n                }\n                bool _3555;\n                if (_3549)\n                {\n                    _3555 = _3521 < 1.0f;\n                }\n                else\n                {\n                    _3555 = _3549;\n                }\n                if (_3555)\n                {\n                    int2 _3562 = int2(_446_fa_ct_a.zw);\n                    int2 _3573 = clamp(int2(float2(_3517, _3521) * _446_fa_ct_a.zw), int2(0, 0), _3562 - int2(1, 1));\n                    float _3577;\n                    if (_3465 < 1.5f)\n                    {\n                        _3577 = 1.0f;\n                    }\n                    else\n                    {\n                        _3577 = (_3465 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3592 = fa_screen_tex.Load(int3(_3573, 0));\n                    bool _3595 = _3592.w > 0.5f;\n                    bool _3605;\n                    if (_3595)\n                    {\n                        _3605 = abs(_3478 - _3592.x) <= _3484;\n                    }\n                    else\n                    {\n                        _3605 = _3595;\n                    }\n                    if (_3605)\n                    {\n                        best = mod(floor(_3592.z / _3577), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3573 + int2(-1, -1);\n                        int2 param_2 = _3562;\n                        float param_3 = _3478;\n                        float param_4 = _3484;\n                        float param_5 = _3577;\n                        float param_6 = best;\n                        float _3631 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3631;\n                        int2 param_7 = _3573 + int2(0, -1);\n                        int2 param_8 = _3562;\n                        float param_9 = _3478;\n                        float param_10 = _3484;\n                        float param_11 = _3577;\n                        float param_12 = _3631;\n                        float _3646 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3646;\n                        int2 param_13 = _3573 + int2(1, -1);\n                        int2 param_14 = _3562;\n                        float param_15 = _3478;\n                        float param_16 = _3484;\n                        float param_17 = _3577;\n                        float param_18 = _3646;\n                        float _3661 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3661;\n                        int2 param_19 = _3573 + int2(-1, 0);\n                        int2 param_20 = _3562;\n                        float param_21 = _3478;\n                        float param_22 = _3484;\n                        float param_23 = _3577;\n                        float param_24 = _3661;\n                        float _3676 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3676;\n                        int2 param_25 = _3573 + int2(1, 0);\n                        int2 param_26 = _3562;\n                        float param_27 = _3478;\n                        float param_28 = _3484;\n                        float param_29 = _3577;\n                        float param_30 = _3676;\n                        float _3691 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3691;\n                        int2 param_31 = _3573 + int2(-1, 1);\n                        int2 param_32 = _3562;\n                        float param_33 = _3478;\n                        float param_34 = _3484;\n                        float param_35 = _3577;\n                        float param_36 = _3691;\n                        float _3706 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3706;\n                        int2 param_37 = _3573 + int2(0, 1);\n                        int2 param_38 = _3562;\n                        float param_39 = _3478;\n                        float param_40 = _3484;\n                        float param_41 = _3577;\n                        float param_42 = _3706;\n                        float _3721 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3721;\n                        int2 param_43 = _3573 + int2(1, 1);\n                        int2 param_44 = _3562;\n                        float param_45 = _3478;\n                        float param_46 = _3484;\n                        float param_47 = _3577;\n                        float param_48 = _3721;\n                        float _3736 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3736;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _3739 = !traced;\n    bool _3746;\n    if (!_3739)\n    {\n        _3746 = _446_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3746 = _3739;\n    }\n    if (_3746)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2165;\n    if (i == 0)\n    {\n        _2165 = _2175_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2181;\n        if (i == 1)\n        {\n            _2181 = _2175_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2189;\n            if (i == 2)\n            {\n                _2189 = _2175_fa_shadow_split.z;\n            }\n            else\n            {\n                _2189 = _2175_fa_shadow_split.w;\n            }\n            _2181 = _2189;\n        }\n        _2165 = _2181;\n    }\n    return _2165;\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2468 = max(_2175_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2473 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2479 = sqrt(1.0f - (_2473 * _2473));\n    float _2487 = min(_2479 / max(_2473, 0.20000000298023223876953125f), 4.0f);\n    float _2492;\n    if (_2175_fa_shadow_bias.y > 0.0f)\n    {\n        _2492 = _2175_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2492 = 1.5f * _2175_fa_shadow_info[ci].x;\n    }\n    float4 _2517 = mul(float4(world + (n * (_2492 * _2479)), 1.0f), _2175_fa_shadow_mat[ci]);\n    float _2524 = _2517.x;\n    bool _2527 = _2524 < _2175_fa_shadow_rect[ci].x;\n    bool _2536;\n    if (!_2527)\n    {\n        _2536 = _2524 > _2175_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2536 = _2527;\n    }\n    bool _2545;\n    if (!_2536)\n    {\n        _2545 = _2517.y < _2175_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2545 = _2536;\n    }\n    bool _2554;\n    if (!_2545)\n    {\n        _2554 = _2517.y > _2175_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2554 = _2545;\n    }\n    bool _2561;\n    if (!_2554)\n    {\n        _2561 = _2517.z > 1.0f;\n    }\n    else\n    {\n        _2561 = _2554;\n    }\n    if (_2561)\n    {\n        return -1.0f;\n    }\n    float _2569;\n    if (_2175_fa_shadow_bias.x > 0.0f)\n    {\n        _2569 = _2175_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2569 = 1.5f * _2175_fa_shadow_info[ci].x;\n    }\n    float2 param = _2517.xy;\n    float4 param_1 = _2175_fa_shadow_rect[ci];\n    float param_2 = _2517.z - ((_2569 * (1.0f + (0.5f * _2487))) / _2468);\n    float param_3 = _2175_fa_shadow_info[ci].x;\n    float param_4 = _2468;\n    float param_5 = _2468 * 0.25f;\n    float param_6 = ((_2175_fa_shadow_info[ci].x * min(_2487, 3.0f)) * 0.5f) / _2468;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2175_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2175_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_446_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _2947 = int(_2175_fa_shadow_cfg.x + 0.5f);\n    if (_2947 < 1)\n    {\n        return 1.0f;\n    }\n    float _2962 = dot(world - _2175_fa_shadow_eye.xyz, _2175_fa_shadow_fwd.xyz);\n    int param = _2947 - 1;\n    if (_2962 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _2974 = _2947 > 1;\n    bool _2981;\n    if (_2974)\n    {\n        _2981 = _2962 > _2175_fa_shadow_split.x;\n    }\n    else\n    {\n        _2981 = _2974;\n    }\n    if (_2981)\n    {\n        ci = 1;\n    }\n    bool _2985 = _2947 > 2;\n    bool _2992;\n    if (_2985)\n    {\n        _2992 = _2962 > _2175_fa_shadow_split.y;\n    }\n    else\n    {\n        _2992 = _2985;\n    }\n    if (_2992)\n    {\n        ci = 2;\n    }\n    bool _2996 = _2947 > 3;\n    bool _3003;\n    if (_2996)\n    {\n        _3003 = _2962 > _2175_fa_shadow_split.z;\n    }\n    else\n    {\n        _3003 = _2996;\n    }\n    if (_3003)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3014 = min(_2947, 4);\n    float _3055;\n    for (int c = ci; c < _3014; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3034 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3034;\n            break;\n        }\n        if (_3034 < 0.0f)\n        {\n            continue;\n        }\n        s = _3034;\n        ci = c;\n        if (_2175_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3055 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3055 = _2175_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3074 = _2175_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3055, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_2962 - (fa_shadow_split_at(param_7) - _3074)) / _3074, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3106;\n        if ((ci + 1) < _2947)\n        {\n            _3106 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3106 = 1.0f;\n        }\n        s = lerp(s, _3106, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _3214 = _446_fa_ct_b.y > 0.5f;\n    bool _3220;\n    if (_3214)\n    {\n        _3220 = _446_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3220 = _3214;\n    }\n    if (_3220)\n    {\n        float _3234 = dot(_446_fa_ct_fwd.xyz, fa_world_pos) + _446_fa_ct_fwd.w;\n        float4 _3242 = float4(fa_world_pos, 1.0f);\n        float _3248 = dot(_446_fa_ct_vpw, _3242);\n        if (_3248 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3267 = float2(dot(_446_fa_ct_vpx, _3242), dot(_446_fa_ct_vpy, _3242)) / _3248.xx;\n            float _3272 = (_3267.x * 0.5f) + 0.5f;\n            float _3276;\n            if (_446_fa_ct_a.y > 0.5f)\n            {\n                _3276 = (_3267.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3276 = 0.5f - (_3267.y * 0.5f);\n            }\n            bool _3292 = _3272 >= 0.0f;\n            bool _3298;\n            if (_3292)\n            {\n                _3298 = _3272 < 1.0f;\n            }\n            else\n            {\n                _3298 = _3292;\n            }\n            bool _3304;\n            if (_3298)\n            {\n                _3304 = _3276 >= 0.0f;\n            }\n            else\n            {\n                _3304 = _3298;\n            }\n            bool _3310;\n            if (_3304)\n            {\n                _3310 = _3276 < 1.0f;\n            }\n            else\n            {\n                _3310 = _3304;\n            }\n            if (_3310)\n            {\n                float4 _3335 = fa_screen_tex.Load(int3(clamp(int2(float2(_3272, _3276) * _446_fa_ct_a.zw), int2(0, 0), int2(_446_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3338 = _3335.w > 0.5f;\n                bool _3354;\n                if (_3338)\n                {\n                    _3354 = abs(_3234 - _3335.x) <= (((0.00200000009499490261077880859375f * _3234) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3354 = _3338;\n                }\n                if (_3354)\n                {\n                    rt_hit = true;\n                    rt_vis = _3335.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3361 = !rt_hit;\n    bool _3368;\n    if (!_3361)\n    {\n        _3368 = _446_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3368 = _3361;\n    }\n    if (_3368)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3384;\n        if (_446_fa_ct_b.z > 0.5f)\n        {\n            _3384 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3384 = rt_vis;\n        }\n        return _3384;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _4083 = _446_fa_ct_a.x < 0.5f;\n    bool _4090;\n    if (!_4083)\n    {\n        _4090 = _2175_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _4090 = _4083;\n    }\n    if (_4090)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2175_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _4103 = fa_light_texel(param);\n    float _4104 = _4103.y;\n    float len = _4104;\n    if (_4104 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _4114 = _446_fa_stereo_px.x > 0.0f;\n    bool _4122;\n    if (_4114)\n    {\n        _4122 = gl_FragCoord.x >= _446_fa_stereo_px.x;\n    }\n    else\n    {\n        _4122 = _4114;\n    }\n    float4 _4123;\n    if (_4122)\n    {\n        _4123 = _446_fa_camera_pos_r;\n    }\n    else\n    {\n        _4123 = _446_fa_camera_pos;\n    }\n    float _4134 = length(world - _4123.xyz);\n    float _4143 = 1.0f - smoothstep(0.5f * _446_fa_ct_b.x, _446_fa_ct_b.x, _4134);\n    if (_4143 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _4149 = len;\n    float _4152 = min(_4149, 0.89999997615814208984375f * dist);\n    len = _4152;\n    float _4158 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _4134);\n    float _4163 = _4158 + (0.5f * _4152);\n    float3 _4169 = world + (gn * _4158);\n    float _4171 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _4233;\n    for (int k = 0; k < 12; k++)\n    {\n        float _4187 = (float(k) + _4171) * 0.083333335816860198974609375f;\n        float3 _4195 = _4169 + (l * (_4187 * len));\n        float4 _4201 = float4(_4195, 1.0f);\n        float _4206 = dot(_446_fa_ct_vpw, _4201);\n        if (_4206 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _4224 = float2(dot(_446_fa_ct_vpx, _4201), dot(_446_fa_ct_vpy, _4201)) / _4206.xx;\n        float _4228 = _4224.x * 0.5f;\n        float _4229 = _4228 + 0.5f;\n        if (_446_fa_ct_a.y > 0.5f)\n        {\n            _4233 = (_4224.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _4233 = 0.5f - (_4224.y * 0.5f);\n        }\n        bool _4249 = _4229 < 0.0f;\n        bool _4256;\n        if (!_4249)\n        {\n            _4256 = _4229 >= 1.0f;\n        }\n        else\n        {\n            _4256 = _4249;\n        }\n        bool _4263;\n        if (!_4256)\n        {\n            _4263 = _4233 < 0.0f;\n        }\n        else\n        {\n            _4263 = _4256;\n        }\n        bool _4270;\n        if (!_4263)\n        {\n            _4270 = _4233 >= 1.0f;\n        }\n        else\n        {\n            _4270 = _4263;\n        }\n        if (_4270)\n        {\n            break;\n        }\n        float4 _4294 = fa_screen_tex.Load(int3(clamp(int2(float2(_4229, _4233) * _446_fa_ct_a.zw), int2(0, 0), int2(_446_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_4294.w < 0.5f)\n        {\n            continue;\n        }\n        float _4312 = (dot(_446_fa_ct_fwd.xyz, _4195) + _446_fa_ct_fwd.w) - _4294.x;\n        if ((_4312 > _4158) && (_4312 < _4163))\n        {\n            occ = max(occ, (1.0f - (_4187 * _4187)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_4229, 0.5f - _4228), min(_4233, 1.0f - _4233))));\n        }\n    }\n    return 1.0f - (occ * _4143);\n}\n\nfloat fa_light_shadow(int n, SurfaceInput i)\n{\n    bool _4496 = n < 0;\n    bool _4503;\n    if (!_4496)\n    {\n        _4503 = n >= fa_light_count();\n    }\n    else\n    {\n        _4503 = _4496;\n    }\n    if (_4503)\n    {\n        return 1.0f;\n    }\n    int param = n;\n    int _4510 = fa_cl_light(param);\n    float dist = 1000000000.0f;\n    float sh = 1.0f;\n    float3 l;\n    if ((n == 0) && (fa_cl_ndir >= 1))\n    {\n        int param_1 = 0;\n        float3 _4525 = normalize(fa_light_texel(param_1).xyz);\n        l = _4525;\n        float3 param_2 = i.world_normal;\n        float3 param_3 = _4525;\n        sh = fa_shadow_factor(param_2, param_3);\n    }\n    else\n    {\n        if (_4510 < fa_cl_ndir)\n        {\n            int param_4 = _4510;\n            int param_5 = fa_light_base(param_4);\n            l = normalize(fa_light_texel(param_5).xyz);\n        }\n        else\n        {\n            int param_6 = _4510;\n            int param_7 = fa_light_base(param_6);\n            float3 _4552 = fa_light_texel(param_7).xyz;\n            float3 _4557 = _4552 - i.world_pos;\n            float _4559 = length(_4557);\n            dist = _4559;\n            float3 _4564 = _4557 / max(_4559, 9.9999997473787516355514526367188e-05f).xxx;\n            l = _4564;\n            int param_8 = _4510;\n            float3 param_9 = _4552;\n            float3 param_10 = i.world_pos;\n            float3 param_11 = i.world_normal;\n            float3 param_12 = _4564;\n            sh = fa_shadow_local_rt(param_8, param_9, param_10, param_11, param_12);\n        }\n    }\n    if (_446_fa_ct_a.x > 0.5f)\n    {\n        int param_13 = _4510;\n        float3 param_14 = i.world_pos;\n        float3 param_15 = i.world_normal;\n        float3 param_16 = l;\n        float param_17 = dist;\n        sh *= fa_contact_shadow(param_13, param_14, param_15, param_16, param_17);\n    }\n    return sh;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _3873_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _3873_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_446_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _3865 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _3865;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_446_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _3931 = (1.0f - _446_fa_rpa_tile.w) - _446_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _3937 = _446_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_3931 > 0.0005000000237487256526947021484375f)\n    {\n        if (_3937)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _446_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _3931;\n            }\n        }\n        else\n        {\n            amb = _446_fa_ambient.xyz * _3931;\n        }\n    }\n    bool _3989 = _446_fa_rpa_tile.w > 0.0f;\n    if (_3989)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _446_fa_rpa_tile.xy;\n            float param_4 = _446_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _446_fa_rpa_tile.w);\n        }\n    }\n    bool _4020 = _446_fa_rpb_tile.w > 0.0f;\n    if (_4020)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _446_fa_rpb_tile.xy;\n            float param_7 = _446_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _446_fa_rpb_tile.w);\n        }\n    }\n    if ((_3937 || _3989) || _4020)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 lighting(SurfaceInput i, Surface s)\n{\n    float3 _4670 = normalize(s.normal);\n    float3 param = _4677_shadeColor.xyz;\n    float3 _4684 = toonShade;\n    float3 _4691 = (fa_param_color(param) * _4684) * lerp(1.0f.xxx, s.albedo, _4677_shadeFromBase.xxx);\n    float _4696 = clamp(_4677_shadingToony, 0.0f, 0.999000012874603271484375f);\n    float3 lit = 0.0f.xxx;\n    float3 direct = 0.0f.xxx;\n    int _4700 = fa_light_count();\n    float3 _4752;\n    for (int k = 0; k < _4700; k++)\n    {\n        int param_1 = k;\n        SurfaceInput param_2 = i;\n        LightSample _4715 = fa_light_unshadowed(param_1, param_2);\n        float _4731 = clamp((((dot(_4670, _4715.direction) + _4677_shadingShift) + 1.0f) - _4696) / (2.0f - (2.0f * _4696)), 0.0f, 1.0f);\n        float band = _4731;\n        if (_4731 > 0.0f)\n        {\n            int param_3 = k;\n            SurfaceInput param_4 = i;\n            band *= fa_light_shadow(param_3, param_4);\n        }\n        direct += (_4715.color * band);\n        if (_4715.type == 0)\n        {\n            _4752 = lerp(_4691, s.albedo, band.xxx);\n        }\n        else\n        {\n            _4752 = s.albedo * band;\n        }\n        lit += (_4752 * _4715.color);\n    }\n    float3 param_5 = _4670;\n    float3 param_6 = float3(0.0f, 1.0f, 0.0f);\n    float3 param_7 = float3(0.0f, -1.0f, 0.0f);\n    float3 _4792 = lerp(fa_ambient_light(param_5), (fa_ambient_light(param_6) + fa_ambient_light(param_7)) * 0.5f, _4677_ambientFlat.xxx) * s.occlusion;\n    float3 param_8 = _4677_matcapColor.xyz;\n    float3 param_9 = _4677_rimColor.xyz;\n    return (lit + (_4792 * s.albedo)) + (((fa_param_color(param_8) * toonMatcap) + (fa_param_color(param_9) * pow(clamp((1.0f - dot(_4670, i.view_dir)) + _4677_rimLift, 0.0f, 1.0f), max(_4677_rimPower, 0.001000000047497451305389404296875f)))) * (toonRim * lerp(1.0f.xxx, direct + _4792, _4677_rimLighting.xxx)));\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2175_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3134 = int(_2175_fa_shadow_cfg.x + 0.5f);\n    float _3144 = dot(world - _2175_fa_shadow_eye.xyz, _2175_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3149 = _3134 > 0;\n    bool _3158;\n    if (_3149)\n    {\n        int param = _3134 - 1;\n        _3158 = _3144 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3158 = _3149;\n    }\n    if (_3158)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3164 = _3134 > 1;\n        bool _3171;\n        if (_3164)\n        {\n            _3171 = _3144 > _2175_fa_shadow_split.x;\n        }\n        else\n        {\n            _3171 = _3164;\n        }\n        if (_3171)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3177 = _3134 > 2;\n        bool _3184;\n        if (_3177)\n        {\n            _3184 = _3144 > _2175_fa_shadow_split.y;\n        }\n        else\n        {\n            _3184 = _3177;\n        }\n        if (_3184)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3190 = _3134 > 3;\n        bool _3197;\n        if (_3190)\n        {\n            _3197 = _3144 > _2175_fa_shadow_split.z;\n        }\n        else\n        {\n            _3197 = _3190;\n        }\n        if (_3197)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _4911 = int2(frag) & int2(3, 3);\n    int _4914 = _4911.x;\n    int _4917 = _4911.y;\n    int _4918 = _4917 & 1;\n    int _4931 = _4917 >> 1;\n    return (float((4 * ((2 * ((_4914 & 1) ^ _4918)) + _4918)) + ((2 * ((_4914 >> 1) ^ _4931)) + _4931)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _4953 = _446_fa_retro.z > 0.5f;\n    if (_4953)\n    {\n        float3 param = c;\n        float3 _4958 = fa_linear_to_srgb(param);\n        c = _4958;\n    }\n    float _4963 = exp2(_446_fa_retro.x) - 1.0f;\n    float _4968;\n    if (_446_fa_retro.y > 0.5f)\n    {\n        float _4978;\n        if (gl_FragCoord.x >= _446_fa_stereo_px.x)\n        {\n            _4978 = _446_fa_stereo_px.x;\n        }\n        else\n        {\n            _4978 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_4978, 0.0f);\n        _4968 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _4968 = 0.5f;\n    }\n    c = floor((c * _4963) + _4968.xxx) / _4963.xxx;\n    if (_4953)\n    {\n        float3 param_2 = c;\n        float3 _5008 = fa_srgb_to_linear(param_2);\n        c = _5008;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _6566 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _6566 = -_6566;\n    }\n    float2 param = fa_uv;\n    float2 _6053 = fa_retro_uv(param);\n    float4 _6569 = fa_vertex_color;\n    bool _6062 = fa_vertex_color.w < (-0.5f);\n    if (_6062)\n    {\n        _6569 = 1.0f.xxxx;\n    }\n    bool _6070 = _446_fa_stereo_px.x > 0.0f;\n    bool _6078;\n    if (_6070)\n    {\n        _6078 = gl_FragCoord.x >= _446_fa_stereo_px.x;\n    }\n    else\n    {\n        _6078 = _6070;\n    }\n    float4 _6079;\n    if (_6078)\n    {\n        _6079 = _446_fa_camera_pos_r;\n    }\n    else\n    {\n        _6079 = _446_fa_camera_pos;\n    }\n    float3 _6091 = normalize(_6079.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _6579 = { fa_world_pos, _6566, fa_world_tangent, _6053, _6569, _6091, gl_FrontFacing };\n    SurfaceInput param_2 = _6579;\n    Surface _6099 = fa_standard_surface(param_2);\n    float3 _6597 = _6099.albedo;\n    float _6598 = _6099.alpha;\n    float3 _6599 = _6099.normal;\n    float _6600 = _6099.metallic;\n    float _6601 = _6099.roughness;\n    float _6602 = _6099.occlusion;\n    float3 _6603 = _6099.emission;\n    float _6604 = _6099.clearcoat;\n    float _6605 = _6099.clearcoat_roughness;\n    float3 _6606 = _6099.sheen_color;\n    float _6607 = _6099.sheen_roughness;\n    float _6608 = _6099.anisotropy;\n    float _6609 = _6099.anisotropy_rotation;\n    float _6610 = _6099.specular;\n    float _6611 = _6099.ior;\n    float3 _6612 = _6099.specular_color;\n    float _6613 = _6099.transmission;\n    float _6614 = _6099.thickness;\n    float3 _6615 = _6099.attenuation_color;\n    float _6616 = _6099.attenuation_distance;\n    float _6617 = _6099.hair;\n    float _6618 = _6099.hair_shift;\n    float _6619 = _6099.hair_secondary_shift;\n    float3 _6620 = _6099.hair_secondary_color;\n    float _6621 = _6099.hair_wrap;\n    float2 _6622 = _6099.hair_flow;\n    SurfaceInput _6587 = { fa_world_pos, _6566, fa_world_tangent, _6053, _6569, _6091, gl_FrontFacing };\n    SurfaceInput param_3 = _6587;\n    Surface param_4 = _6099;\n    surface(param_3, param_4);\n    _6597 = param_4.albedo;\n    _6598 = param_4.alpha;\n    _6599 = param_4.normal;\n    _6600 = param_4.metallic;\n    _6601 = param_4.roughness;\n    _6602 = param_4.occlusion;\n    _6603 = param_4.emission;\n    _6604 = param_4.clearcoat;\n    _6605 = param_4.clearcoat_roughness;\n    _6606 = param_4.sheen_color;\n    _6607 = param_4.sheen_roughness;\n    _6608 = param_4.anisotropy;\n    _6609 = param_4.anisotropy_rotation;\n    _6610 = param_4.specular;\n    _6611 = param_4.ior;\n    _6612 = param_4.specular_color;\n    _6613 = param_4.transmission;\n    _6614 = param_4.thickness;\n    _6615 = param_4.attenuation_color;\n    _6616 = param_4.attenuation_distance;\n    _6617 = param_4.hair;\n    _6618 = param_4.hair_shift;\n    _6619 = param_4.hair_secondary_shift;\n    _6620 = param_4.hair_secondary_color;\n    _6621 = param_4.hair_wrap;\n    _6622 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _6566;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _6597 = param_7;\n    _6599 = param_8;\n    if (_446_fa_emissive.w < 0.5f)\n    {\n        Surface _6728 = { _6597, _6598, _6599, _6600, _6601, _6602, _6603, _6604, _6605, _6606, _6607, _6608, _6609, _6610, _6611, _6612, _6613, _6614, _6615, _6616, _6617, _6618, _6619, _6620, _6621, _6622 };\n        Surface param_9 = _6728;\n        float3 param_10 = _6566;\n        fa_apply_weather(param_9, param_10);\n        _6597 = param_9.albedo;\n        _6598 = param_9.alpha;\n        _6599 = param_9.normal;\n        _6600 = param_9.metallic;\n        _6601 = param_9.roughness;\n        _6602 = param_9.occlusion;\n        _6603 = param_9.emission;\n        _6604 = param_9.clearcoat;\n        _6605 = param_9.clearcoat_roughness;\n        _6606 = param_9.sheen_color;\n        _6607 = param_9.sheen_roughness;\n        _6608 = param_9.anisotropy;\n        _6609 = param_9.anisotropy_rotation;\n        _6610 = param_9.specular;\n        _6611 = param_9.ior;\n        _6612 = param_9.specular_color;\n        _6613 = param_9.transmission;\n        _6614 = param_9.thickness;\n        _6615 = param_9.attenuation_color;\n        _6616 = param_9.attenuation_distance;\n        _6617 = param_9.hair;\n        _6618 = param_9.hair_shift;\n        _6619 = param_9.hair_secondary_shift;\n        _6620 = param_9.hair_secondary_color;\n        _6621 = param_9.hair_wrap;\n        _6622 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_6062)\n    {\n        float3 _6143;\n        if (_446_fa_retro.z > 0.5f)\n        {\n            float3 param_11 = fa_vertex_color.xyz;\n            float3 _6149 = fa_srgb_to_linear(param_11);\n            _6143 = _6149;\n        }\n        else\n        {\n            _6143 = fa_vertex_color.xyz;\n        }\n        result = _6143;\n    }\n    else\n    {\n        if (_446_fa_emissive.w > 0.5f)\n        {\n            result = _6597;\n        }\n        else\n        {\n            float3 _6168 = _6599;\n            float3 _6169 = normalize(_6168);\n            _6599 = _6169;\n            SurfaceInput _6595 = { fa_world_pos, _6566, fa_world_tangent, _6053, _6569, _6091, gl_FrontFacing };\n            SurfaceInput param_12 = _6595;\n            Surface _6781 = { _6597, _6598, _6169, _6600, _6601, _6602, _6603, _6604, _6605, _6606, _6607, _6608, _6609, _6610, _6611, _6612, _6613, _6614, _6615, _6616, _6617, _6618, _6619, _6620, _6621, _6622 };\n            Surface param_13 = _6781;\n            float3 _6180 = lighting(param_12, param_13);\n            result = _6180;\n        }\n    }\n    if (!_6062)\n    {\n        result += _6603;\n    }\n    float3 param_14 = result;\n    float3 param_15 = fa_world_pos;\n    result = fa_shadow_debug(param_14, param_15);\n    bool _6198 = _446_fa_fog.w > 0.0f;\n    bool _6205;\n    if (!_6198)\n    {\n        _6205 = _446_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _6205 = _6198;\n    }\n    if (_6205)\n    {\n        bool _6221;\n        if (_6070)\n        {\n            _6221 = gl_FragCoord.x >= _446_fa_stereo_px.x;\n        }\n        else\n        {\n            _6221 = _6070;\n        }\n        float4 _6222;\n        if (_6221)\n        {\n            _6222 = _446_fa_camera_pos_r;\n        }\n        else\n        {\n            _6222 = _446_fa_camera_pos;\n        }\n        float3 _6232 = fa_world_pos - _6222.xyz;\n        float _6238 = dot(_6232, _446_fa_fog_c.xyz);\n        bool _6242 = _446_fa_fog_c.w > 0.5f;\n        float _6243;\n        if (_6242)\n        {\n            _6243 = _6238;\n        }\n        else\n        {\n            _6243 = length(_6232);\n        }\n        float _6255 = _6243 - _446_fa_fog_b.x;\n        if (_6255 > 0.0f)\n        {\n            float _6264 = _446_fa_fog.w * _6255;\n            float tau = _6264 * _6264;\n            if (_446_fa_fog_b.y > 0.0f)\n            {\n                float _6280;\n                if (_6242)\n                {\n                    _6280 = fa_world_pos.y - (_446_fa_fog_c.y * _6238);\n                }\n                else\n                {\n                    bool _6300;\n                    if (_6070)\n                    {\n                        _6300 = gl_FragCoord.x >= _446_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _6300 = _6070;\n                    }\n                    float4 _6301;\n                    if (_6300)\n                    {\n                        _6301 = _446_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _6301 = _446_fa_camera_pos;\n                    }\n                    _6280 = _6301.y;\n                }\n                float _6320 = lerp(_6280, fa_world_pos.y, clamp(_446_fa_fog_b.x / _6243, 0.0f, 1.0f));\n                float _6324 = fa_world_pos.y - _6320;\n                float _6329 = _6320 - _446_fa_fog_b.z;\n                float _6334 = fa_world_pos.y - _446_fa_fog_b.z;\n                bool _6337 = _6329 <= 0.0f;\n                bool _6338 = !_6337;\n                bool _6344;\n                if (_6338)\n                {\n                    _6344 = _446_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _6344 = _6337;\n                }\n                float _6345;\n                if (_6344)\n                {\n                    _6345 = _446_fa_fog_b.y;\n                }\n                else\n                {\n                    _6345 = _446_fa_fog_b.y * exp(-min(_446_fa_fog_b.w * _6329, 80.0f));\n                }\n                bool _6372;\n                if (_6338)\n                {\n                    _6372 = _446_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _6372 = _6337;\n                }\n                float _6373;\n                if (_6372)\n                {\n                    _6373 = _446_fa_fog_b.y * _6329;\n                }\n                else\n                {\n                    _6373 = (_446_fa_fog_b.y * (1.0f - exp(-min(_446_fa_fog_b.w * _6329, 80.0f)))) / _446_fa_fog_b.w;\n                }\n                bool _6398 = _6334 <= 0.0f;\n                bool _6405;\n                if (!_6398)\n                {\n                    _6405 = _446_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _6405 = _6398;\n                }\n                float _6406;\n                if (_6405)\n                {\n                    _6406 = _446_fa_fog_b.y * _6334;\n                }\n                else\n                {\n                    _6406 = (_446_fa_fog_b.y * (1.0f - exp(-min(_446_fa_fog_b.w * _6334, 80.0f)))) / _446_fa_fog_b.w;\n                }\n                float _6433;\n                if (abs(_6324) < 0.001000000047497451305389404296875f)\n                {\n                    _6433 = _6345;\n                }\n                else\n                {\n                    _6433 = (_6406 - _6373) / _6324;\n                }\n                tau += (_6255 * max(_6433, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_446_fa_retro.w > 0.5f)\n            {\n                f = clamp((_6243 - _446_fa_retro_b.x) / max(_446_fa_retro_b.y - _446_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _446_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_446_fa_retro.x > 0.0f)\n    {\n        float3 param_16 = result;\n        float3 _6503 = fa_retro_depth(param_16);\n        result = _6503;\n    }\n    fa_frag_color = float4(result, _6598);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_67",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_277",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_446",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2175",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_4677",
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
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 6
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 7
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 8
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
              "hlsl_register_t_n": 9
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
              "hlsl_register_t_n": 10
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
              "hlsl_register_t_n": 11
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
              "hlsl_register_t_n": 12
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
              "hlsl_register_t_n": 13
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
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 4
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 3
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
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3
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
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          }
        ]
      }
    },
    "mesh_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _99_fa_view_proj : packoffset(c0);\n    row_major float4x4 _99_fa_light_vp : packoffset(c4);\n    float4 _99_fa_uv_scale : packoffset(c8);\n    float4 _99_fa_time : packoffset(c9);\n    float4 _99_fa_lm_so : packoffset(c10);\n    float4 _99_fa_retro : packoffset(c11);\n    float4 _99_fa_weather : packoffset(c12);\n    float4 _99_fa_weather2 : packoffset(c13);\n    float4 _99_fa_wind_a : packoffset(c14);\n    float4 _99_fa_wind_b : packoffset(c15);\n    row_major float4x4 _99_fa_view_proj_r : packoffset(c16);\n    float4 _99_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _307_ambientFlat : packoffset(c0);\n    float _307_fa_pad0 : packoffset(c0.y);\n    float _307_fa_pad1 : packoffset(c0.z);\n    float _307_fa_pad2 : packoffset(c0.w);\n    float4 _307_matcapColor : packoffset(c1);\n    float4 _307_outlineColor : packoffset(c2);\n    float _307_outlineWidth : packoffset(c3);\n    float _307_fa_pad3 : packoffset(c3.y);\n    float _307_fa_pad4 : packoffset(c3.z);\n    float _307_fa_pad5 : packoffset(c3.w);\n    float4 _307_rimColor : packoffset(c4);\n    float _307_rimLift : packoffset(c5);\n    float _307_fa_pad6 : packoffset(c5.y);\n    float _307_fa_pad7 : packoffset(c5.z);\n    float _307_fa_pad8 : packoffset(c5.w);\n    float _307_rimLighting : packoffset(c6);\n    float _307_fa_pad9 : packoffset(c6.y);\n    float _307_fa_pad10 : packoffset(c6.z);\n    float _307_fa_pad11 : packoffset(c6.w);\n    float _307_rimPower : packoffset(c7);\n    float _307_fa_pad12 : packoffset(c7.y);\n    float _307_fa_pad13 : packoffset(c7.z);\n    float _307_fa_pad14 : packoffset(c7.w);\n    float4 _307_shadeColor : packoffset(c8);\n    float _307_shadeFromBase : packoffset(c9);\n    float _307_fa_pad15 : packoffset(c9.y);\n    float _307_fa_pad16 : packoffset(c9.z);\n    float _307_fa_pad17 : packoffset(c9.w);\n    float _307_shadingShift : packoffset(c10);\n    float _307_fa_pad18 : packoffset(c10.y);\n    float _307_fa_pad19 : packoffset(c10.z);\n    float _307_fa_pad20 : packoffset(c10.w);\n    float _307_shadingToony : packoffset(c11);\n    float _307_fa_pad21 : packoffset(c11.y);\n    float _307_fa_pad22 : packoffset(c11.z);\n    float _307_fa_pad23 : packoffset(c11.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _389_fa_skin_info : packoffset(c0);\n    float4 _389_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _179 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_179 >> 16) & 255), float((_179 >> 8) & 255), float(_179 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _392 = int(_389_fa_skin_info.y);\n    return (_392 == (-2)) ? fa_anim_header : _392;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _402 = fa_morph_header();\n    if (_402 < 0)\n    {\n        return;\n    }\n    int param = _402;\n    float4 _411 = fa_pal_texel(param);\n    int _417 = min(int(_411.x), 64);\n    int _421 = int(_411.y);\n    int _426 = max(int(_411.z), 1);\n    int _430 = int(_411.w);\n    int _433 = _430 & 1;\n    int _434 = 1 + _433;\n    int _438 = _434 + ((_430 >> 1) & 1);\n    if (gl_VertexIndex >= _421)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _478;\n    for (int i = 0; i < _417; i++)\n    {\n        int param_1 = (_402 + 1) + (i >> 1);\n        float4 _473 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _478 = _473.xy;\n        }\n        else\n        {\n            _478 = _473.zw;\n        }\n        int _496 = ((int(_478.x) * _421) + gl_VertexIndex) * _438;\n        int param_2 = _496;\n        int param_3 = _426;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _478.y);\n        if (shading)\n        {\n            if (_433 != 0)\n            {\n                int param_4 = _496 + 1;\n                int param_5 = _426;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _478.y);\n            }\n            if ((_430 & 2) != 0)\n            {\n                int param_6 = _496 + _434;\n                int param_7 = _426;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _478.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _555 = tangent;\n    float3 _557 = _555.xyz + dt;\n    tangent.x = _557.x;\n    tangent.y = _557.y;\n    tangent.z = _557.z;\n    bool _571;\n    if (shading)\n    {\n        _571 = int(_389_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _571 = shading;\n    }\n    if (_571)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_430 & 2) != 0)\n        {\n            float4 _587 = tangent;\n            float4 _589 = tangent;\n            float4 _594 = tangent;\n            float3 _596 = _594.xyz * rsqrt(max(dot(_587.xyz, _589.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _596.x;\n            tangent.y = _596.y;\n            tangent.z = _596.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _228 = cross(model[1].xyz, model[2].xyz);\n    float _232 = (dot(model[0].xyz, _228) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _861 = { mul(float4(position, 1.0f), model).xyz, (((_228 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _232, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _232), texcoord0 * _99_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _861;\n}\n\nfloat4 fa_outline_hull(VertexData v, float4 clip, inout float3 world)\n{\n    float _311 = max(_307_outlineWidth, 0.0f);\n    float _315 = length(v.world_normal);\n    if ((_311 <= 0.0f) || (_315 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / _315.xxx) * _311);\n    return mul(float4(world, 1.0f), _99_fa_view_proj);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _107 = _99_fa_retro.x > 0.0f;\n    bool _114;\n    if (_107)\n    {\n        _114 = p.w > 0.0f;\n    }\n    else\n    {\n        _114 = _107;\n    }\n    if (_114)\n    {\n        float2 _128 = float2(_99_fa_retro.x * _99_fa_retro.y, _99_fa_retro.x) * 0.5f;\n        float4 _129 = p;\n        float _132 = p.w;\n        float _143 = p.w;\n        float2 _144 = (floor(((_129.xy / _132.xx) * _128) + 0.5f.xx) / _128) * _143;\n        p.x = _144.x;\n        p.y = _144.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _156;\n    if (_99_fa_retro.z > 0.5f)\n    {\n        _156 = uv * p.w;\n    }\n    else\n    {\n        _156 = uv;\n    }\n    return _156;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _628 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _868 = _628.world_pos;\n    fa_world_pos = _868;\n    fa_world_normal = _628.world_normal;\n    fa_world_tangent = _628.world_tangent;\n    fa_vertex_color = _628.color;\n    bool _654 = _99_fa_stereo.x > 0.5f;\n    int _655;\n    if (_654)\n    {\n        _655 = gl_InstanceIndex & 1;\n    }\n    else\n    {\n        _655 = 0;\n    }\n    bool _665 = _655 == 1;\n    float4x4 _666;\n    if (_665)\n    {\n        _666 = _99_fa_view_proj_r;\n    }\n    else\n    {\n        _666 = _99_fa_view_proj;\n    }\n    float4 clip = mul(float4(_868, 1.0f), _666);\n    if (_99_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _628;\n        float4 param_7 = clip;\n        float3 param_8 = _868;\n        float4 _692 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _692;\n        fa_vertex_color = float4(_307_outlineColor.xyz, -1.0f);\n    }\n    float4 param_9 = clip;\n    float4 _703 = fa_retro_snap(param_9);\n    clip = _703;\n    float2 param_10 = _628.uv;\n    float4 param_11 = _703;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    float inside = 1.0f;\n    if (_654)\n    {\n        float _721 = _665 ? 1.0f : (-1.0f);\n        float4 _889 = clip;\n        inside = _889.w + (_721 * _889.x);\n        _889.x = (0.5f * _889.x) + ((0.5f * _721) * _889.w);\n        clip = _889;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_99",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_307",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_389",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_446",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2175",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_4677",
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
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 6
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 7
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 8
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
              "hlsl_register_t_n": 9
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
              "hlsl_register_t_n": 10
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
              "hlsl_register_t_n": 11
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
              "hlsl_register_t_n": 12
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
              "hlsl_register_t_n": 13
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
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 4
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 3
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
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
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
          },
          {
            "slot": 15,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          }
        ]
      },
      "fsFrom": "mesh"
    },
    "mesh_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _89_fa_view_proj : packoffset(c0);\n    row_major float4x4 _89_fa_light_vp : packoffset(c4);\n    float4 _89_fa_uv_scale : packoffset(c8);\n    float4 _89_fa_time : packoffset(c9);\n    float4 _89_fa_lm_so : packoffset(c10);\n    float4 _89_fa_retro : packoffset(c11);\n    float4 _89_fa_weather : packoffset(c12);\n    float4 _89_fa_weather2 : packoffset(c13);\n    float4 _89_fa_wind_a : packoffset(c14);\n    float4 _89_fa_wind_b : packoffset(c15);\n    row_major float4x4 _89_fa_view_proj_r : packoffset(c16);\n    float4 _89_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _296_ambientFlat : packoffset(c0);\n    float _296_fa_pad0 : packoffset(c0.y);\n    float _296_fa_pad1 : packoffset(c0.z);\n    float _296_fa_pad2 : packoffset(c0.w);\n    float4 _296_matcapColor : packoffset(c1);\n    float4 _296_outlineColor : packoffset(c2);\n    float _296_outlineWidth : packoffset(c3);\n    float _296_fa_pad3 : packoffset(c3.y);\n    float _296_fa_pad4 : packoffset(c3.z);\n    float _296_fa_pad5 : packoffset(c3.w);\n    float4 _296_rimColor : packoffset(c4);\n    float _296_rimLift : packoffset(c5);\n    float _296_fa_pad6 : packoffset(c5.y);\n    float _296_fa_pad7 : packoffset(c5.z);\n    float _296_fa_pad8 : packoffset(c5.w);\n    float _296_rimLighting : packoffset(c6);\n    float _296_fa_pad9 : packoffset(c6.y);\n    float _296_fa_pad10 : packoffset(c6.z);\n    float _296_fa_pad11 : packoffset(c6.w);\n    float _296_rimPower : packoffset(c7);\n    float _296_fa_pad12 : packoffset(c7.y);\n    float _296_fa_pad13 : packoffset(c7.z);\n    float _296_fa_pad14 : packoffset(c7.w);\n    float4 _296_shadeColor : packoffset(c8);\n    float _296_shadeFromBase : packoffset(c9);\n    float _296_fa_pad15 : packoffset(c9.y);\n    float _296_fa_pad16 : packoffset(c9.z);\n    float _296_fa_pad17 : packoffset(c9.w);\n    float _296_shadingShift : packoffset(c10);\n    float _296_fa_pad18 : packoffset(c10.y);\n    float _296_fa_pad19 : packoffset(c10.z);\n    float _296_fa_pad20 : packoffset(c10.w);\n    float _296_shadingToony : packoffset(c11);\n    float _296_fa_pad21 : packoffset(c11.y);\n    float _296_fa_pad22 : packoffset(c11.z);\n    float _296_fa_pad23 : packoffset(c11.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _400_fa_skin_info : packoffset(c0);\n    float4 _400_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _168 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_168 >> 16) & 255), float((_168 >> 8) & 255), float(_168 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _366 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _366) & 65535u);\n    return float((weights[i >> 1] >> _366) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_400_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _413 = int(_400_fa_skin_layout.x);\n    if (_413 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _430 = asfloat(weights[i]);\n            int _443 = base + ((int(joints[i]) + ((_430 < 0.0f) ? 256 : 0)) * 3);\n            float _446 = abs(_430);\n            int param = _443;\n            r0 += (fa_pal_texel(param) * _446);\n            int param_1 = _443 + 1;\n            r1 += (fa_pal_texel(param_1) * _446);\n            int param_2 = _443 + 2;\n            r2 += (fa_pal_texel(param_2) * _446);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _413)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _497 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_497 == 0.0f)\n            {\n                break;\n            }\n            int _508 = base + (param_6 * 3);\n            total += _497;\n            int param_7 = _508;\n            r0 += (fa_pal_texel(param_7) * _497);\n            int param_8 = _508 + 1;\n            r1 += (fa_pal_texel(param_8) * _497);\n            int param_9 = _508 + 2;\n            r2 += (fa_pal_texel(param_9) * _497);\n        }\n        if ((_413 < 8) && (total > 0.0f))\n        {\n            float4 _546 = total.xxxx;\n            r0 /= _546;\n            r1 /= _546;\n            r2 /= _546;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _217 = cross(model[1].xyz, model[2].xyz);\n    float _221 = (dot(model[0].xyz, _217) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _849 = { mul(float4(position, 1.0f), model).xyz, (((_217 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _221, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _221), texcoord0 * _89_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _849;\n}\n\nfloat4 fa_outline_hull(VertexData v, float4 clip, inout float3 world)\n{\n    float _300 = max(_296_outlineWidth, 0.0f);\n    float _304 = length(v.world_normal);\n    if ((_300 <= 0.0f) || (_304 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / _304.xxx) * _300);\n    return mul(float4(world, 1.0f), _89_fa_view_proj);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _96 = _89_fa_retro.x > 0.0f;\n    bool _103;\n    if (_96)\n    {\n        _103 = p.w > 0.0f;\n    }\n    else\n    {\n        _103 = _96;\n    }\n    if (_103)\n    {\n        float2 _117 = float2(_89_fa_retro.x * _89_fa_retro.y, _89_fa_retro.x) * 0.5f;\n        float4 _118 = p;\n        float _121 = p.w;\n        float _132 = p.w;\n        float2 _133 = (floor(((_118.xy / _121.xx) * _117) + 0.5f.xx) / _117) * _132;\n        p.x = _133.x;\n        p.y = _133.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _145;\n    if (_89_fa_retro.z > 0.5f)\n    {\n        _145 = uv * p.w;\n    }\n    else\n    {\n        _145 = uv;\n    }\n    return _145;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _620 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _856 = _620.world_pos;\n    fa_world_pos = _856;\n    fa_world_normal = _620.world_normal;\n    fa_world_tangent = _620.world_tangent;\n    fa_vertex_color = _620.color;\n    bool _646 = _89_fa_stereo.x > 0.5f;\n    int _647;\n    if (_646)\n    {\n        _647 = gl_InstanceIndex & 1;\n    }\n    else\n    {\n        _647 = 0;\n    }\n    bool _658 = _647 == 1;\n    float4x4 _659;\n    if (_658)\n    {\n        _659 = _89_fa_view_proj_r;\n    }\n    else\n    {\n        _659 = _89_fa_view_proj;\n    }\n    float4 clip = mul(float4(_856, 1.0f), _659);\n    if (_89_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _620;\n        float4 param_7 = clip;\n        float3 param_8 = _856;\n        float4 _685 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _685;\n        fa_vertex_color = float4(_296_outlineColor.xyz, -1.0f);\n    }\n    float4 param_9 = clip;\n    float4 _696 = fa_retro_snap(param_9);\n    clip = _696;\n    float2 param_10 = _620.uv;\n    float4 param_11 = _696;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    float inside = 1.0f;\n    if (_646)\n    {\n        float _714 = _658 ? 1.0f : (-1.0f);\n        float4 _881 = clip;\n        inside = _881.w + (_714 * _881.x);\n        _881.x = (0.5f * _881.x) + ((0.5f * _714) * _881.w);\n        clip = _881;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _808 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_808, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_89",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_296",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_400",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_446",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2175",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_4677",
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
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 6
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 7
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 8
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
              "hlsl_register_t_n": 9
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
              "hlsl_register_t_n": 10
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
              "hlsl_register_t_n": 11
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
              "hlsl_register_t_n": 12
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
              "hlsl_register_t_n": 13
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
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 4
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 3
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
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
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
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          }
        ]
      },
      "fsFrom": "mesh"
    },
    "mesh_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _115_fa_view_proj : packoffset(c0);\n    row_major float4x4 _115_fa_light_vp : packoffset(c4);\n    float4 _115_fa_uv_scale : packoffset(c8);\n    float4 _115_fa_time : packoffset(c9);\n    float4 _115_fa_lm_so : packoffset(c10);\n    float4 _115_fa_retro : packoffset(c11);\n    float4 _115_fa_weather : packoffset(c12);\n    float4 _115_fa_weather2 : packoffset(c13);\n    float4 _115_fa_wind_a : packoffset(c14);\n    float4 _115_fa_wind_b : packoffset(c15);\n    row_major float4x4 _115_fa_view_proj_r : packoffset(c16);\n    float4 _115_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _322_ambientFlat : packoffset(c0);\n    float _322_fa_pad0 : packoffset(c0.y);\n    float _322_fa_pad1 : packoffset(c0.z);\n    float _322_fa_pad2 : packoffset(c0.w);\n    float4 _322_matcapColor : packoffset(c1);\n    float4 _322_outlineColor : packoffset(c2);\n    float _322_outlineWidth : packoffset(c3);\n    float _322_fa_pad3 : packoffset(c3.y);\n    float _322_fa_pad4 : packoffset(c3.z);\n    float _322_fa_pad5 : packoffset(c3.w);\n    float4 _322_rimColor : packoffset(c4);\n    float _322_rimLift : packoffset(c5);\n    float _322_fa_pad6 : packoffset(c5.y);\n    float _322_fa_pad7 : packoffset(c5.z);\n    float _322_fa_pad8 : packoffset(c5.w);\n    float _322_rimLighting : packoffset(c6);\n    float _322_fa_pad9 : packoffset(c6.y);\n    float _322_fa_pad10 : packoffset(c6.z);\n    float _322_fa_pad11 : packoffset(c6.w);\n    float _322_rimPower : packoffset(c7);\n    float _322_fa_pad12 : packoffset(c7.y);\n    float _322_fa_pad13 : packoffset(c7.z);\n    float _322_fa_pad14 : packoffset(c7.w);\n    float4 _322_shadeColor : packoffset(c8);\n    float _322_shadeFromBase : packoffset(c9);\n    float _322_fa_pad15 : packoffset(c9.y);\n    float _322_fa_pad16 : packoffset(c9.z);\n    float _322_fa_pad17 : packoffset(c9.w);\n    float _322_shadingShift : packoffset(c10);\n    float _322_fa_pad18 : packoffset(c10.y);\n    float _322_fa_pad19 : packoffset(c10.z);\n    float _322_fa_pad20 : packoffset(c10.w);\n    float _322_shadingToony : packoffset(c11);\n    float _322_fa_pad21 : packoffset(c11.y);\n    float _322_fa_pad22 : packoffset(c11.z);\n    float _322_fa_pad23 : packoffset(c11.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _426_fa_skin_info : packoffset(c0);\n    float4 _426_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _194 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_194 >> 16) & 255), float((_194 >> 8) & 255), float(_194 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _651 = int(_426_fa_skin_info.y);\n    return (_651 == (-2)) ? fa_anim_header : _651;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _661 = fa_morph_header();\n    if (_661 < 0)\n    {\n        return;\n    }\n    int param = _661;\n    float4 _670 = fa_pal_texel(param);\n    int _676 = min(int(_670.x), 64);\n    int _680 = int(_670.y);\n    int _685 = max(int(_670.z), 1);\n    int _689 = int(_670.w);\n    int _692 = _689 & 1;\n    int _693 = 1 + _692;\n    int _697 = _693 + ((_689 >> 1) & 1);\n    if (gl_VertexIndex >= _680)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _737;\n    for (int i = 0; i < _676; i++)\n    {\n        int param_1 = (_661 + 1) + (i >> 1);\n        float4 _732 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _737 = _732.xy;\n        }\n        else\n        {\n            _737 = _732.zw;\n        }\n        int _755 = ((int(_737.x) * _680) + gl_VertexIndex) * _697;\n        int param_2 = _755;\n        int param_3 = _685;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _737.y);\n        if (shading)\n        {\n            if (_692 != 0)\n            {\n                int param_4 = _755 + 1;\n                int param_5 = _685;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _737.y);\n            }\n            if ((_689 & 2) != 0)\n            {\n                int param_6 = _755 + _693;\n                int param_7 = _685;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _737.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _814 = tangent;\n    float3 _816 = _814.xyz + dt;\n    tangent.x = _816.x;\n    tangent.y = _816.y;\n    tangent.z = _816.z;\n    bool _830;\n    if (shading)\n    {\n        _830 = int(_426_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _830 = shading;\n    }\n    if (_830)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_689 & 2) != 0)\n        {\n            float4 _846 = tangent;\n            float4 _848 = tangent;\n            float4 _853 = tangent;\n            float3 _855 = _853.xyz * rsqrt(max(dot(_846.xyz, _848.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _855.x;\n            tangent.y = _855.y;\n            tangent.z = _855.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _392 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _392) & 65535u);\n    return float((weights[i >> 1] >> _392) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_426_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _439 = int(_426_fa_skin_layout.x);\n    if (_439 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _456 = asfloat(weights[i]);\n            int _469 = base + ((int(joints[i]) + ((_456 < 0.0f) ? 256 : 0)) * 3);\n            float _472 = abs(_456);\n            int param = _469;\n            r0 += (fa_pal_texel(param) * _472);\n            int param_1 = _469 + 1;\n            r1 += (fa_pal_texel(param_1) * _472);\n            int param_2 = _469 + 2;\n            r2 += (fa_pal_texel(param_2) * _472);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _439)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _523 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_523 == 0.0f)\n            {\n                break;\n            }\n            int _534 = base + (param_6 * 3);\n            total += _523;\n            int param_7 = _534;\n            r0 += (fa_pal_texel(param_7) * _523);\n            int param_8 = _534 + 1;\n            r1 += (fa_pal_texel(param_8) * _523);\n            int param_9 = _534 + 2;\n            r2 += (fa_pal_texel(param_9) * _523);\n        }\n        if ((_439 < 8) && (total > 0.0f))\n        {\n            float4 _572 = total.xxxx;\n            r0 /= _572;\n            r1 /= _572;\n            r2 /= _572;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _243 = cross(model[1].xyz, model[2].xyz);\n    float _247 = (dot(model[0].xyz, _243) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1130 = { mul(float4(position, 1.0f), model).xyz, (((_243 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _247, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _247), texcoord0 * _115_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1130;\n}\n\nfloat4 fa_outline_hull(VertexData v, float4 clip, inout float3 world)\n{\n    float _326 = max(_322_outlineWidth, 0.0f);\n    float _330 = length(v.world_normal);\n    if ((_326 <= 0.0f) || (_330 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / _330.xxx) * _326);\n    return mul(float4(world, 1.0f), _115_fa_view_proj);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _122 = _115_fa_retro.x > 0.0f;\n    bool _129;\n    if (_122)\n    {\n        _129 = p.w > 0.0f;\n    }\n    else\n    {\n        _129 = _122;\n    }\n    if (_129)\n    {\n        float2 _143 = float2(_115_fa_retro.x * _115_fa_retro.y, _115_fa_retro.x) * 0.5f;\n        float4 _144 = p;\n        float _147 = p.w;\n        float _158 = p.w;\n        float2 _159 = (floor(((_144.xy / _147.xx) * _143) + 0.5f.xx) / _143) * _158;\n        p.x = _159.x;\n        p.y = _159.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _171;\n    if (_115_fa_retro.z > 0.5f)\n    {\n        _171 = uv * p.w;\n    }\n    else\n    {\n        _171 = uv;\n    }\n    return _171;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _887 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1137 = _887.world_pos;\n    fa_world_pos = _1137;\n    fa_world_normal = _887.world_normal;\n    fa_world_tangent = _887.world_tangent;\n    fa_vertex_color = _887.color;\n    bool _913 = _115_fa_stereo.x > 0.5f;\n    int _914;\n    if (_913)\n    {\n        _914 = gl_InstanceIndex & 1;\n    }\n    else\n    {\n        _914 = 0;\n    }\n    bool _924 = _914 == 1;\n    float4x4 _925;\n    if (_924)\n    {\n        _925 = _115_fa_view_proj_r;\n    }\n    else\n    {\n        _925 = _115_fa_view_proj;\n    }\n    float4 clip = mul(float4(_1137, 1.0f), _925);\n    if (_115_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _887;\n        float4 param_7 = clip;\n        float3 param_8 = _1137;\n        float4 _951 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _951;\n        fa_vertex_color = float4(_322_outlineColor.xyz, -1.0f);\n    }\n    float4 param_9 = clip;\n    float4 _962 = fa_retro_snap(param_9);\n    clip = _962;\n    float2 param_10 = _887.uv;\n    float4 param_11 = _962;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    float inside = 1.0f;\n    if (_913)\n    {\n        float _980 = _924 ? 1.0f : (-1.0f);\n        float4 _1170 = clip;\n        inside = _1170.w + (_980 * _1170.x);\n        _1170.x = (0.5f * _1170.x) + ((0.5f * _980) * _1170.w);\n        clip = _1170;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1094 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1094, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_115",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_322",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_426",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_446",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2175",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_4677",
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
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 6
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 7
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 8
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
              "hlsl_register_t_n": 9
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
              "hlsl_register_t_n": 10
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
              "hlsl_register_t_n": 11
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
              "hlsl_register_t_n": 12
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
              "hlsl_register_t_n": 13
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
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 4
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 3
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
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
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
          },
          {
            "slot": 15,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          }
        ]
      },
      "fsFrom": "mesh"
    },
    "prepass": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _85_fa_view_proj : packoffset(c0);\n    row_major float4x4 _85_fa_light_vp : packoffset(c4);\n    float4 _85_fa_uv_scale : packoffset(c8);\n    float4 _85_fa_time : packoffset(c9);\n    float4 _85_fa_lm_so : packoffset(c10);\n    float4 _85_fa_retro : packoffset(c11);\n    float4 _85_fa_weather : packoffset(c12);\n    float4 _85_fa_weather2 : packoffset(c13);\n    float4 _85_fa_wind_a : packoffset(c14);\n    float4 _85_fa_wind_b : packoffset(c15);\n    row_major float4x4 _85_fa_view_proj_r : packoffset(c16);\n    float4 _85_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _298_ambientFlat : packoffset(c0);\n    float _298_fa_pad0 : packoffset(c0.y);\n    float _298_fa_pad1 : packoffset(c0.z);\n    float _298_fa_pad2 : packoffset(c0.w);\n    float4 _298_matcapColor : packoffset(c1);\n    float4 _298_outlineColor : packoffset(c2);\n    float _298_outlineWidth : packoffset(c3);\n    float _298_fa_pad3 : packoffset(c3.y);\n    float _298_fa_pad4 : packoffset(c3.z);\n    float _298_fa_pad5 : packoffset(c3.w);\n    float4 _298_rimColor : packoffset(c4);\n    float _298_rimLift : packoffset(c5);\n    float _298_fa_pad6 : packoffset(c5.y);\n    float _298_fa_pad7 : packoffset(c5.z);\n    float _298_fa_pad8 : packoffset(c5.w);\n    float _298_rimLighting : packoffset(c6);\n    float _298_fa_pad9 : packoffset(c6.y);\n    float _298_fa_pad10 : packoffset(c6.z);\n    float _298_fa_pad11 : packoffset(c6.w);\n    float _298_rimPower : packoffset(c7);\n    float _298_fa_pad12 : packoffset(c7.y);\n    float _298_fa_pad13 : packoffset(c7.z);\n    float _298_fa_pad14 : packoffset(c7.w);\n    float4 _298_shadeColor : packoffset(c8);\n    float _298_shadeFromBase : packoffset(c9);\n    float _298_fa_pad15 : packoffset(c9.y);\n    float _298_fa_pad16 : packoffset(c9.z);\n    float _298_fa_pad17 : packoffset(c9.w);\n    float _298_shadingShift : packoffset(c10);\n    float _298_fa_pad18 : packoffset(c10.y);\n    float _298_fa_pad19 : packoffset(c10.z);\n    float _298_fa_pad20 : packoffset(c10.w);\n    float _298_shadingToony : packoffset(c11);\n    float _298_fa_pad21 : packoffset(c11.y);\n    float _298_fa_pad22 : packoffset(c11.z);\n    float _298_fa_pad23 : packoffset(c11.w);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _397_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _397_fa_vel_prev_vp : packoffset(c4);\n    float4 _397_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _166 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_166 >> 16) & 255), float((_166 >> 8) & 255), float(_166 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _85_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _221 = cross(model[1].xyz, model[2].xyz);\n    float _225 = (dot(model[0].xyz, _221) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _683 = { mul(float4(position, 1.0f), model).xyz, (((_221 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _225, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _225), texcoord0 * _85_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _683;\n}\n\nfloat4 fa_outline_hull(VertexData v, float4 clip, inout float3 world)\n{\n    float _302 = max(_298_outlineWidth, 0.0f);\n    float _306 = length(v.world_normal);\n    if ((_302 <= 0.0f) || (_306 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / _306.xxx) * _302);\n    return mul(float4(world, 1.0f), _85_fa_view_proj);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _93 = _85_fa_retro.x > 0.0f;\n    bool _100;\n    if (_93)\n    {\n        _100 = p.w > 0.0f;\n    }\n    else\n    {\n        _100 = _93;\n    }\n    if (_100)\n    {\n        float2 _114 = float2(_85_fa_retro.x * _85_fa_retro.y, _85_fa_retro.x) * 0.5f;\n        float4 _115 = p;\n        float _118 = p.w;\n        float _129 = p.w;\n        float2 _130 = (floor(((_115.xy / _118.xx) * _114) + 0.5f.xx) / _114) * _129;\n        p.x = _130.x;\n        p.y = _130.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _142;\n    if (_85_fa_retro.z > 0.5f)\n    {\n        _142 = uv * p.w;\n    }\n    else\n    {\n        _142 = uv;\n    }\n    return _142;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _401;\n    if (has_prev)\n    {\n        _401 = _397_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _401 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _416 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _690 = _416.world_pos;\n    float4 _426 = float4(_690, 1.0f);\n    fa_world_pos = _690;\n    fa_world_normal = _416.world_normal;\n    fa_world_tangent = _416.world_tangent;\n    fa_vertex_color = _416.color;\n    float4 clip = mul(_426, _85_fa_view_proj);\n    float3 seen = _690;\n    if (_85_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _416;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _461 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _461;\n        fa_vertex_color = 1.0f.xxxx;\n    }\n    float4 param_9 = clip;\n    float4 _466 = fa_retro_snap(param_9);\n    clip = _466;\n    float2 param_10 = _416.uv;\n    float4 param_11 = _466;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -mul(float4(seen, 1.0f), _85_fa_light_vp).z;\n    fa_pre_r0 = float3(_85_fa_light_vp[0].x, _85_fa_light_vp[1].x, _85_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_85_fa_light_vp[0].y, _85_fa_light_vp[1].y, _85_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_85_fa_light_vp[0].z, _85_fa_light_vp[1].z, _85_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_401)\n    {\n        float4 _530 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_426, _397_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_690 + mul(_530, fa_prev_model()).xyz) - mul(_530, model).xyz, 1.0f), _397_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _193_fa_camera_pos : packoffset(c0);\n    float4 _193_fa_ambient : packoffset(c1);\n    float4 _193_fa_base_color : packoffset(c2);\n    float4 _193_fa_emissive : packoffset(c3);\n    float4 _193_fa_model_emissive : packoffset(c4);\n    float4 _193_fa_pbr : packoffset(c5);\n    float4 _193_fa_maps : packoffset(c6);\n    float4 _193_fa_fog : packoffset(c7);\n    float4 _193_fa_fog_b : packoffset(c8);\n    float4 _193_fa_fog_c : packoffset(c9);\n    float4 _193_fa_counts : packoffset(c10);\n    float4 _193_fa_env_sky : packoffset(c11);\n    float4 _193_fa_env_horizon : packoffset(c12);\n    float4 _193_fa_time : packoffset(c13);\n    float4 _193_fa_cl_vpx : packoffset(c14);\n    float4 _193_fa_cl_vpy : packoffset(c15);\n    float4 _193_fa_cl_vpw : packoffset(c16);\n    float4 _193_fa_cl_fwd : packoffset(c17);\n    float4 _193_fa_cl_grid : packoffset(c18);\n    float4 _193_fa_cl_info : packoffset(c19);\n    float4 _193_fa_layers_a : packoffset(c20);\n    float4 _193_fa_layers_b : packoffset(c21);\n    float4 _193_fa_layers_c : packoffset(c22);\n    float4 _193_fa_layers_d : packoffset(c23);\n    float4 _193_fa_ct_a : packoffset(c24);\n    float4 _193_fa_ct_b : packoffset(c25);\n    float4 _193_fa_ct_vpx : packoffset(c26);\n    float4 _193_fa_ct_vpy : packoffset(c27);\n    float4 _193_fa_ct_vpw : packoffset(c28);\n    float4 _193_fa_ct_fwd : packoffset(c29);\n    float4 _193_fa_tr_a : packoffset(c30);\n    float4 _193_fa_tr_b : packoffset(c31);\n    float4 _193_fa_probe_sh[9] : packoffset(c32);\n    float4 _193_fa_atlas : packoffset(c41);\n    float4 _193_fa_rpa_tile : packoffset(c42);\n    float4 _193_fa_rpa_pos : packoffset(c43);\n    float4 _193_fa_rpa_bx : packoffset(c44);\n    float4 _193_fa_rpa_by : packoffset(c45);\n    float4 _193_fa_rpa_bz : packoffset(c46);\n    float4 _193_fa_rpb_tile : packoffset(c47);\n    float4 _193_fa_rpb_pos : packoffset(c48);\n    float4 _193_fa_rpb_bx : packoffset(c49);\n    float4 _193_fa_rpb_by : packoffset(c50);\n    float4 _193_fa_rpb_bz : packoffset(c51);\n    float4 _193_fa_gi : packoffset(c52);\n    float4 _193_fa_gi_px : packoffset(c53);\n    float4 _193_fa_retro : packoffset(c54);\n    float4 _193_fa_retro_b : packoffset(c55);\n    float4 _193_fa_layers_e : packoffset(c56);\n    float4 _193_fa_layers_f : packoffset(c57);\n    float4 _193_fa_leaf_a : packoffset(c58);\n    float4 _193_fa_leaf_b : packoffset(c59);\n    float4 _193_fa_weather : packoffset(c60);\n    float4 _193_fa_weather2 : packoffset(c61);\n    float4 _193_fa_weather3 : packoffset(c62);\n    float4 _193_fa_weather4 : packoffset(c63);\n    float4 _193_fa_camera_pos_r : packoffset(c64);\n    float4 _193_fa_stereo_px : packoffset(c65);\n};\n\nTexture2D<float4> shadeTex : register(t7);\nSamplerState shadeTex_smp : register(s4);\nTexture2D<float4> matcapTex : register(t5);\nSamplerState matcapTex_smp : register(s2);\nTexture2D<float4> rimTex : register(t6);\nSamplerState rimTex_smp : register(s3);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _286;\n    if (_193_fa_retro_b.z > 0.5f)\n    {\n        _286 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _286 = uv;\n    }\n    return _286;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _270 = fa_linear_to_srgb(param);\n        c = _270;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _278 = fa_srgb_to_linear(param_1);\n            c = _278;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _73;\n    if (i.front_facing)\n    {\n        _73 = i.world_normal;\n    }\n    else\n    {\n        _73 = -i.world_normal;\n    }\n    float3 _98 = normalize(i.world_tangent.xyz - (_73 * dot(_73, i.world_tangent.xyz)));\n    float3 _126 = normalize(((_98 * m.x) + ((cross(_73, _98) * i.world_tangent.w) * m.y)) + (_73 * m.z));\n    float3 _129;\n    if (i.front_facing)\n    {\n        _129 = _126;\n    }\n    else\n    {\n        _129 = -_126;\n    }\n    return _129;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _193_fa_env_horizon.w);\n    float param = _193_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _331 = fa_tex_fix(param_2, param_3);\n    float4 _1096 = base_t;\n    _1096.x = _331.x;\n    _1096.y = _331.y;\n    _1096.z = _331.z;\n    base_t = _1096;\n    float4 _347 = (_1096 * _193_fa_base_color) * i.vertex_color;\n    float3 _1037 = i.world_normal;\n    float2 _1060 = 0.0f.xx;\n    if (_193_fa_maps.z > 0.5f)\n    {\n        float param_4 = _193_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _193_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _386 = fa_tex_fix(param_6, param_7);\n        float3 m = (_386 * 2.0f) - 1.0f.xxx;\n        bool _394 = _193_fa_layers_f.w > 0.5f;\n        bool _401;\n        if (_394)\n        {\n            _401 = _193_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _401 = _394;\n        }\n        if (_401)\n        {\n            _1060 = m.xy;\n        }\n        else\n        {\n            float3 _410 = m;\n            float2 _412 = _410.xy * _193_fa_maps.x;\n            float3 _1104 = _410;\n            _1104.x = _412.x;\n            _1104.y = _412.y;\n            m = _1104;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1104;\n            _1037 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _193_fa_env_horizon.w);\n    float param_10 = _193_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _443 = fa_tex_fix(param_12, param_13);\n    float4 _1107 = mrt;\n    _1107.x = _443.x;\n    _1107.y = _443.y;\n    _1107.z = _443.z;\n    mrt = _1107;\n    float4 _474 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _193_fa_env_horizon.w);\n    float param_14 = _193_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _474.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _486 = fa_tex_fix(param_16, param_17);\n    float param_18 = _193_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _193_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _518 = fa_tex_fix(param_20, param_21);\n    float _1042 = _193_fa_layers_a.x;\n    float _1043 = _193_fa_layers_a.y;\n    float _1046 = _193_fa_layers_a.z;\n    float _1045 = _193_fa_layers_b.w;\n    float _1048 = _193_fa_layers_c.x;\n    if (_193_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_193_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1042 *= _486.y;\n            _1043 *= _486.z;\n            _1045 *= _474.w;\n        }\n        if (_193_fa_layers_c.z > 1.5f)\n        {\n            _1046 *= mrt.x;\n            _1048 *= mrt.w;\n        }\n    }\n    Surface _1087 = { _347.xyz, _347.w, _1037, clamp(_193_fa_pbr.x * _443.z, 0.0f, 1.0f), clamp(_193_fa_pbr.y * _443.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_193_fa_maps.y * (_486.x - 1.0f)), _193_fa_emissive.xyz + (_193_fa_model_emissive.xyz * _518), _1042, _1043, _193_fa_layers_b.xyz, _1045, _1046, _193_fa_layers_a.w, _1048, _193_fa_layers_c.y, _193_fa_layers_d.xyz, _193_fa_tr_a.x, _193_fa_tr_a.y, _193_fa_tr_b.xyz, _193_fa_tr_a.z, _193_fa_layers_e.x, _193_fa_layers_e.y, _193_fa_layers_e.z, _193_fa_layers_f.xyz, _193_fa_layers_e.w, _1060 };\n    return _1087;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n    float3 _142 = normalize(s.normal);\n    float3 _157 = normalize(float3(i.view_dir.z, 0.0f, -i.view_dir.x) + float3(9.9999997473787516355514526367188e-06f, 0.0f, 0.0f));\n    toonShade = shadeTex.SampleBias(shadeTex_smp, i.uv, _193_fa_env_horizon.w).xyz;\n    toonMatcap = matcapTex.SampleBias(matcapTex_smp, (float2(dot(_157, _142), -dot(cross(i.view_dir, _157), _142)) * 0.49500000476837158203125f) + 0.5f.xx, _193_fa_env_horizon.w).xyz;\n    toonRim = rimTex.SampleBias(rimTex_smp, i.uv, _193_fa_env_horizon.w).xyz;\n}\n\nvoid frag_main()\n{\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _908 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _908 = -_908;\n    }\n    float2 param = fa_uv;\n    float2 _688 = fa_retro_uv(param);\n    bool _696 = _193_fa_stereo_px.x > 0.0f;\n    bool _704;\n    if (_696)\n    {\n        _704 = gl_FragCoord.x >= _193_fa_stereo_px.x;\n    }\n    else\n    {\n        _704 = _696;\n    }\n    float4 _705;\n    if (_704)\n    {\n        _705 = _193_fa_camera_pos_r;\n    }\n    else\n    {\n        _705 = _193_fa_camera_pos;\n    }\n    float3 _718 = normalize(_705.xyz - fa_world_pos);\n    SurfaceInput _921 = { fa_world_pos, _908, fa_world_tangent, _688, fa_vertex_color, _718, gl_FrontFacing };\n    SurfaceInput param_1 = _921;\n    SurfaceInput _929 = { fa_world_pos, _908, fa_world_tangent, _688, fa_vertex_color, _718, gl_FrontFacing };\n    SurfaceInput param_2 = _929;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _733 = normalize(param_3.normal);\n    float3 _748 = normalize(float3(dot(fa_pre_r0, _733), dot(fa_pre_r1, _733), dot(fa_pre_r2, _733)));\n    float _760 = _748.z;\n    float2 e = _748.xy / ((abs(_748.x) + abs(_748.y)) + abs(_760)).xx;\n    if (_760 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _802 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _809;\n    if (_802)\n    {\n        _809 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _809 = _802;\n    }\n    if (_809)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_85",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_298",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_397",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_193",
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
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 6
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 7
            }
          }
        ],
        "samplers": [
          {
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 4
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 3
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
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _122_fa_view_proj : packoffset(c0);\n    row_major float4x4 _122_fa_light_vp : packoffset(c4);\n    float4 _122_fa_uv_scale : packoffset(c8);\n    float4 _122_fa_time : packoffset(c9);\n    float4 _122_fa_lm_so : packoffset(c10);\n    float4 _122_fa_retro : packoffset(c11);\n    float4 _122_fa_weather : packoffset(c12);\n    float4 _122_fa_weather2 : packoffset(c13);\n    float4 _122_fa_wind_a : packoffset(c14);\n    float4 _122_fa_wind_b : packoffset(c15);\n    row_major float4x4 _122_fa_view_proj_r : packoffset(c16);\n    float4 _122_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _333_ambientFlat : packoffset(c0);\n    float _333_fa_pad0 : packoffset(c0.y);\n    float _333_fa_pad1 : packoffset(c0.z);\n    float _333_fa_pad2 : packoffset(c0.w);\n    float4 _333_matcapColor : packoffset(c1);\n    float4 _333_outlineColor : packoffset(c2);\n    float _333_outlineWidth : packoffset(c3);\n    float _333_fa_pad3 : packoffset(c3.y);\n    float _333_fa_pad4 : packoffset(c3.z);\n    float _333_fa_pad5 : packoffset(c3.w);\n    float4 _333_rimColor : packoffset(c4);\n    float _333_rimLift : packoffset(c5);\n    float _333_fa_pad6 : packoffset(c5.y);\n    float _333_fa_pad7 : packoffset(c5.z);\n    float _333_fa_pad8 : packoffset(c5.w);\n    float _333_rimLighting : packoffset(c6);\n    float _333_fa_pad9 : packoffset(c6.y);\n    float _333_fa_pad10 : packoffset(c6.z);\n    float _333_fa_pad11 : packoffset(c6.w);\n    float _333_rimPower : packoffset(c7);\n    float _333_fa_pad12 : packoffset(c7.y);\n    float _333_fa_pad13 : packoffset(c7.z);\n    float _333_fa_pad14 : packoffset(c7.w);\n    float4 _333_shadeColor : packoffset(c8);\n    float _333_shadeFromBase : packoffset(c9);\n    float _333_fa_pad15 : packoffset(c9.y);\n    float _333_fa_pad16 : packoffset(c9.z);\n    float _333_fa_pad17 : packoffset(c9.w);\n    float _333_shadingShift : packoffset(c10);\n    float _333_fa_pad18 : packoffset(c10.y);\n    float _333_fa_pad19 : packoffset(c10.z);\n    float _333_fa_pad20 : packoffset(c10.w);\n    float _333_shadingToony : packoffset(c11);\n    float _333_fa_pad21 : packoffset(c11.y);\n    float _333_fa_pad22 : packoffset(c11.z);\n    float _333_fa_pad23 : packoffset(c11.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _415_fa_skin_info : packoffset(c0);\n    float4 _415_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _851_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _851_fa_vel_prev_vp : packoffset(c4);\n    float4 _851_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _201 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_201 >> 16) & 255), float((_201 >> 8) & 255), float(_201 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _418 = int(_415_fa_skin_info.y);\n    return (_418 == (-2)) ? fa_anim_header : _418;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _428 = fa_morph_header();\n    if (_428 < 0)\n    {\n        return;\n    }\n    int param = _428;\n    float4 _437 = fa_pal_texel(param);\n    int _443 = min(int(_437.x), 64);\n    int _447 = int(_437.y);\n    int _452 = max(int(_437.z), 1);\n    int _456 = int(_437.w);\n    int _459 = _456 & 1;\n    int _460 = 1 + _459;\n    int _464 = _460 + ((_456 >> 1) & 1);\n    if (gl_VertexIndex >= _447)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _504;\n    for (int i = 0; i < _443; i++)\n    {\n        int param_1 = (_428 + 1) + (i >> 1);\n        float4 _499 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _504 = _499.xy;\n        }\n        else\n        {\n            _504 = _499.zw;\n        }\n        int _522 = ((int(_504.x) * _447) + gl_VertexIndex) * _464;\n        int param_2 = _522;\n        int param_3 = _452;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _504.y);\n        if (shading)\n        {\n            if (_459 != 0)\n            {\n                int param_4 = _522 + 1;\n                int param_5 = _452;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _504.y);\n            }\n            if ((_456 & 2) != 0)\n            {\n                int param_6 = _522 + _460;\n                int param_7 = _452;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _504.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _581 = tangent;\n    float3 _583 = _581.xyz + dt;\n    tangent.x = _583.x;\n    tangent.y = _583.y;\n    tangent.z = _583.z;\n    bool _597;\n    if (shading)\n    {\n        _597 = int(_415_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _597 = shading;\n    }\n    if (_597)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_456 & 2) != 0)\n        {\n            float4 _613 = tangent;\n            float4 _615 = tangent;\n            float4 _620 = tangent;\n            float3 _622 = _620.xyz * rsqrt(max(dot(_613.xyz, _615.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _622.x;\n            tangent.y = _622.y;\n            tangent.z = _622.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _122_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _256 = cross(model[1].xyz, model[2].xyz);\n    float _260 = (dot(model[0].xyz, _256) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1155 = { mul(float4(position, 1.0f), model).xyz, (((_256 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _260, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _260), texcoord0 * _122_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1155;\n}\n\nfloat4 fa_outline_hull(VertexData v, float4 clip, inout float3 world)\n{\n    float _337 = max(_333_outlineWidth, 0.0f);\n    float _341 = length(v.world_normal);\n    if ((_337 <= 0.0f) || (_341 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / _341.xxx) * _337);\n    return mul(float4(world, 1.0f), _122_fa_view_proj);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _129 = _122_fa_retro.x > 0.0f;\n    bool _136;\n    if (_129)\n    {\n        _136 = p.w > 0.0f;\n    }\n    else\n    {\n        _136 = _129;\n    }\n    if (_136)\n    {\n        float2 _150 = float2(_122_fa_retro.x * _122_fa_retro.y, _122_fa_retro.x) * 0.5f;\n        float4 _151 = p;\n        float _154 = p.w;\n        float _165 = p.w;\n        float2 _166 = (floor(((_151.xy / _154.xx) * _150) + 0.5f.xx) / _150) * _165;\n        p.x = _166.x;\n        p.y = _166.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _178;\n    if (_122_fa_retro.z > 0.5f)\n    {\n        _178 = uv * p.w;\n    }\n    else\n    {\n        _178 = uv;\n    }\n    return _178;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _649 = fa_pal_texel(param);\n    int _654 = min(int(_649.x), 64);\n    int _658 = int(_649.y);\n    int _663 = max(int(_649.z), 1);\n    int _667 = int(_649.w);\n    int _675 = (1 + (_667 & 1)) + ((_667 >> 1) & 1);\n    if (gl_VertexIndex >= _658)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _706;\n    for (int i = 0; i < _654; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _701 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _706 = _701.xy;\n        }\n        else\n        {\n            _706 = _701.zw;\n        }\n        int param_2 = ((int(_706.x) * _658) + gl_VertexIndex) * _675;\n        int param_3 = _663;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _706.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _742 = int(_415_fa_skin_info.z);\n    int hp = _742;\n    if (_742 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _855;\n    if (has_prev)\n    {\n        _855 = _851_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _855 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _870 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1162 = _870.world_pos;\n    float4 _880 = float4(_1162, 1.0f);\n    fa_world_pos = _1162;\n    fa_world_normal = _870.world_normal;\n    fa_world_tangent = _870.world_tangent;\n    fa_vertex_color = _870.color;\n    float4 clip = mul(_880, _122_fa_view_proj);\n    float3 seen = _1162;\n    if (_122_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _870;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _915 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _915;\n        fa_vertex_color = 1.0f.xxxx;\n    }\n    float4 param_9 = clip;\n    float4 _920 = fa_retro_snap(param_9);\n    clip = _920;\n    float2 param_10 = _870.uv;\n    float4 param_11 = _920;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -mul(float4(seen, 1.0f), _122_fa_light_vp).z;\n    fa_pre_r0 = float3(_122_fa_light_vp[0].x, _122_fa_light_vp[1].x, _122_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_122_fa_light_vp[0].y, _122_fa_light_vp[1].y, _122_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_122_fa_light_vp[0].z, _122_fa_light_vp[1].z, _122_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_855)\n    {\n        float4 _983 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_880, _851_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1162 + mul(_983, fa_prev_model()).xyz) - mul(_983, model).xyz, 1.0f), _851_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_122",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_333",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_415",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_851",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_193",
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
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 6
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 7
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
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 4
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 3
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
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _115_fa_view_proj : packoffset(c0);\n    row_major float4x4 _115_fa_light_vp : packoffset(c4);\n    float4 _115_fa_uv_scale : packoffset(c8);\n    float4 _115_fa_time : packoffset(c9);\n    float4 _115_fa_lm_so : packoffset(c10);\n    float4 _115_fa_retro : packoffset(c11);\n    float4 _115_fa_weather : packoffset(c12);\n    float4 _115_fa_weather2 : packoffset(c13);\n    float4 _115_fa_wind_a : packoffset(c14);\n    float4 _115_fa_wind_b : packoffset(c15);\n    row_major float4x4 _115_fa_view_proj_r : packoffset(c16);\n    float4 _115_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _325_ambientFlat : packoffset(c0);\n    float _325_fa_pad0 : packoffset(c0.y);\n    float _325_fa_pad1 : packoffset(c0.z);\n    float _325_fa_pad2 : packoffset(c0.w);\n    float4 _325_matcapColor : packoffset(c1);\n    float4 _325_outlineColor : packoffset(c2);\n    float _325_outlineWidth : packoffset(c3);\n    float _325_fa_pad3 : packoffset(c3.y);\n    float _325_fa_pad4 : packoffset(c3.z);\n    float _325_fa_pad5 : packoffset(c3.w);\n    float4 _325_rimColor : packoffset(c4);\n    float _325_rimLift : packoffset(c5);\n    float _325_fa_pad6 : packoffset(c5.y);\n    float _325_fa_pad7 : packoffset(c5.z);\n    float _325_fa_pad8 : packoffset(c5.w);\n    float _325_rimLighting : packoffset(c6);\n    float _325_fa_pad9 : packoffset(c6.y);\n    float _325_fa_pad10 : packoffset(c6.z);\n    float _325_fa_pad11 : packoffset(c6.w);\n    float _325_rimPower : packoffset(c7);\n    float _325_fa_pad12 : packoffset(c7.y);\n    float _325_fa_pad13 : packoffset(c7.z);\n    float _325_fa_pad14 : packoffset(c7.w);\n    float4 _325_shadeColor : packoffset(c8);\n    float _325_shadeFromBase : packoffset(c9);\n    float _325_fa_pad15 : packoffset(c9.y);\n    float _325_fa_pad16 : packoffset(c9.z);\n    float _325_fa_pad17 : packoffset(c9.w);\n    float _325_shadingShift : packoffset(c10);\n    float _325_fa_pad18 : packoffset(c10.y);\n    float _325_fa_pad19 : packoffset(c10.z);\n    float _325_fa_pad20 : packoffset(c10.w);\n    float _325_shadingToony : packoffset(c11);\n    float _325_fa_pad21 : packoffset(c11.y);\n    float _325_fa_pad22 : packoffset(c11.z);\n    float _325_fa_pad23 : packoffset(c11.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _429_fa_skin_info : packoffset(c0);\n    float4 _429_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _909_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _909_fa_vel_prev_vp : packoffset(c4);\n    float4 _909_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _193 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_193 >> 16) & 255), float((_193 >> 8) & 255), float(_193 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _395 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _395) & 65535u);\n    return float((weights[i >> 1] >> _395) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_429_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _441 = int(_429_fa_skin_layout.x);\n    if (_441 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _458 = asfloat(weights[i]);\n            int _471 = base + ((int(joints[i]) + ((_458 < 0.0f) ? 256 : 0)) * 3);\n            float _474 = abs(_458);\n            int param = _471;\n            r0 += (fa_pal_texel(param) * _474);\n            int param_1 = _471 + 1;\n            r1 += (fa_pal_texel(param_1) * _474);\n            int param_2 = _471 + 2;\n            r2 += (fa_pal_texel(param_2) * _474);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _441)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _525 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_525 == 0.0f)\n            {\n                break;\n            }\n            int _536 = base + (param_6 * 3);\n            total += _525;\n            int param_7 = _536;\n            r0 += (fa_pal_texel(param_7) * _525);\n            int param_8 = _536 + 1;\n            r1 += (fa_pal_texel(param_8) * _525);\n            int param_9 = _536 + 2;\n            r2 += (fa_pal_texel(param_9) * _525);\n        }\n        if ((_441 < 8) && (total > 0.0f))\n        {\n            float4 _574 = total.xxxx;\n            r0 /= _574;\n            r1 /= _574;\n            r2 /= _574;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _115_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _248 = cross(model[1].xyz, model[2].xyz);\n    float _252 = (dot(model[0].xyz, _248) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1217 = { mul(float4(position, 1.0f), model).xyz, (((_248 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _252, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _252), texcoord0 * _115_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1217;\n}\n\nfloat4 fa_outline_hull(VertexData v, float4 clip, inout float3 world)\n{\n    float _329 = max(_325_outlineWidth, 0.0f);\n    float _333 = length(v.world_normal);\n    if ((_329 <= 0.0f) || (_333 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / _333.xxx) * _329);\n    return mul(float4(world, 1.0f), _115_fa_view_proj);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _121 = _115_fa_retro.x > 0.0f;\n    bool _128;\n    if (_121)\n    {\n        _128 = p.w > 0.0f;\n    }\n    else\n    {\n        _128 = _121;\n    }\n    if (_128)\n    {\n        float2 _142 = float2(_115_fa_retro.x * _115_fa_retro.y, _115_fa_retro.x) * 0.5f;\n        float4 _143 = p;\n        float _146 = p.w;\n        float _157 = p.w;\n        float2 _158 = (floor(((_143.xy / _146.xx) * _142) + 0.5f.xx) / _142) * _157;\n        p.x = _158.x;\n        p.y = _158.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _170;\n    if (_115_fa_retro.z > 0.5f)\n    {\n        _170 = uv * p.w;\n    }\n    else\n    {\n        _170 = uv;\n    }\n    return _170;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_429_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _659 = int(_429_fa_skin_layout.x);\n    if (_659 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _676 = asfloat(weights[i]);\n            int _688 = base + ((int(joints[i]) + ((_676 < 0.0f) ? 256 : 0)) * 3);\n            float _691 = abs(_676);\n            int param = _688;\n            r0 += (fa_prev_pal_texel(param) * _691);\n            int param_1 = _688 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _691);\n            int param_2 = _688 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _691);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _659)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _742 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_742 == 0.0f)\n            {\n                break;\n            }\n            int _753 = base + (param_6 * 3);\n            total += _742;\n            int param_7 = _753;\n            r0 += (fa_prev_pal_texel(param_7) * _742);\n            int param_8 = _753 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _742);\n            int param_9 = _753 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _742);\n        }\n        if ((_659 < 8) && (total > 0.0f))\n        {\n            float4 _791 = total.xxxx;\n            r0 /= _791;\n            r1 /= _791;\n            r2 /= _791;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1113 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(_1113, fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _913;\n    if (has_prev)\n    {\n        _913 = _909_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _913 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _928 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1224 = _928.world_pos;\n    float4 _938 = float4(_1224, 1.0f);\n    fa_world_pos = _1224;\n    fa_world_normal = _928.world_normal;\n    fa_world_tangent = _928.world_tangent;\n    fa_vertex_color = _928.color;\n    float4 clip = mul(_938, _115_fa_view_proj);\n    float3 seen = _1224;\n    if (_115_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _928;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _973 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _973;\n        fa_vertex_color = 1.0f.xxxx;\n    }\n    float4 param_9 = clip;\n    float4 _978 = fa_retro_snap(param_9);\n    clip = _978;\n    float2 param_10 = _928.uv;\n    float4 param_11 = _978;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -mul(float4(seen, 1.0f), _115_fa_light_vp).z;\n    fa_pre_r0 = float3(_115_fa_light_vp[0].x, _115_fa_light_vp[1].x, _115_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_115_fa_light_vp[0].y, _115_fa_light_vp[1].y, _115_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_115_fa_light_vp[0].z, _115_fa_light_vp[1].z, _115_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_913)\n    {\n        float4 _1042 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_938, _909_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1224 + mul(_1042, fa_prev_model()).xyz) - mul(_1042, model).xyz, 1.0f), _909_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _1173 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_1173, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_115",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_325",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_429",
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
            "inst_name": "_193",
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
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 6
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 7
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
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 4
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 3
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
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _146_fa_view_proj : packoffset(c0);\n    row_major float4x4 _146_fa_light_vp : packoffset(c4);\n    float4 _146_fa_uv_scale : packoffset(c8);\n    float4 _146_fa_time : packoffset(c9);\n    float4 _146_fa_lm_so : packoffset(c10);\n    float4 _146_fa_retro : packoffset(c11);\n    float4 _146_fa_weather : packoffset(c12);\n    float4 _146_fa_weather2 : packoffset(c13);\n    float4 _146_fa_wind_a : packoffset(c14);\n    float4 _146_fa_wind_b : packoffset(c15);\n    row_major float4x4 _146_fa_view_proj_r : packoffset(c16);\n    float4 _146_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _356_ambientFlat : packoffset(c0);\n    float _356_fa_pad0 : packoffset(c0.y);\n    float _356_fa_pad1 : packoffset(c0.z);\n    float _356_fa_pad2 : packoffset(c0.w);\n    float4 _356_matcapColor : packoffset(c1);\n    float4 _356_outlineColor : packoffset(c2);\n    float _356_outlineWidth : packoffset(c3);\n    float _356_fa_pad3 : packoffset(c3.y);\n    float _356_fa_pad4 : packoffset(c3.z);\n    float _356_fa_pad5 : packoffset(c3.w);\n    float4 _356_rimColor : packoffset(c4);\n    float _356_rimLift : packoffset(c5);\n    float _356_fa_pad6 : packoffset(c5.y);\n    float _356_fa_pad7 : packoffset(c5.z);\n    float _356_fa_pad8 : packoffset(c5.w);\n    float _356_rimLighting : packoffset(c6);\n    float _356_fa_pad9 : packoffset(c6.y);\n    float _356_fa_pad10 : packoffset(c6.z);\n    float _356_fa_pad11 : packoffset(c6.w);\n    float _356_rimPower : packoffset(c7);\n    float _356_fa_pad12 : packoffset(c7.y);\n    float _356_fa_pad13 : packoffset(c7.z);\n    float _356_fa_pad14 : packoffset(c7.w);\n    float4 _356_shadeColor : packoffset(c8);\n    float _356_shadeFromBase : packoffset(c9);\n    float _356_fa_pad15 : packoffset(c9.y);\n    float _356_fa_pad16 : packoffset(c9.z);\n    float _356_fa_pad17 : packoffset(c9.w);\n    float _356_shadingShift : packoffset(c10);\n    float _356_fa_pad18 : packoffset(c10.y);\n    float _356_fa_pad19 : packoffset(c10.z);\n    float _356_fa_pad20 : packoffset(c10.w);\n    float _356_shadingToony : packoffset(c11);\n    float _356_fa_pad21 : packoffset(c11.y);\n    float _356_fa_pad22 : packoffset(c11.z);\n    float _356_fa_pad23 : packoffset(c11.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _460_fa_skin_info : packoffset(c0);\n    float4 _460_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1329_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1329_fa_vel_prev_vp : packoffset(c4);\n    float4 _1329_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _224 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_224 >> 16) & 255), float((_224 >> 8) & 255), float(_224 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _901 = int(_460_fa_skin_info.y);\n    return (_901 == (-2)) ? fa_anim_header : _901;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _911 = fa_morph_header();\n    if (_911 < 0)\n    {\n        return;\n    }\n    int param = _911;\n    float4 _920 = fa_pal_texel(param);\n    int _926 = min(int(_920.x), 64);\n    int _930 = int(_920.y);\n    int _935 = max(int(_920.z), 1);\n    int _939 = int(_920.w);\n    int _942 = _939 & 1;\n    int _943 = 1 + _942;\n    int _947 = _943 + ((_939 >> 1) & 1);\n    if (gl_VertexIndex >= _930)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _987;\n    for (int i = 0; i < _926; i++)\n    {\n        int param_1 = (_911 + 1) + (i >> 1);\n        float4 _982 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _987 = _982.xy;\n        }\n        else\n        {\n            _987 = _982.zw;\n        }\n        int _1005 = ((int(_987.x) * _930) + gl_VertexIndex) * _947;\n        int param_2 = _1005;\n        int param_3 = _935;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _987.y);\n        if (shading)\n        {\n            if (_942 != 0)\n            {\n                int param_4 = _1005 + 1;\n                int param_5 = _935;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _987.y);\n            }\n            if ((_939 & 2) != 0)\n            {\n                int param_6 = _1005 + _943;\n                int param_7 = _935;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _987.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1064 = tangent;\n    float3 _1066 = _1064.xyz + dt;\n    tangent.x = _1066.x;\n    tangent.y = _1066.y;\n    tangent.z = _1066.z;\n    bool _1080;\n    if (shading)\n    {\n        _1080 = int(_460_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1080 = shading;\n    }\n    if (_1080)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_939 & 2) != 0)\n        {\n            float4 _1096 = tangent;\n            float4 _1098 = tangent;\n            float4 _1103 = tangent;\n            float3 _1105 = _1103.xyz * rsqrt(max(dot(_1096.xyz, _1098.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _1105.x;\n            tangent.y = _1105.y;\n            tangent.z = _1105.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _426 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _426) & 65535u);\n    return float((weights[i >> 1] >> _426) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_460_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _472 = int(_460_fa_skin_layout.x);\n    if (_472 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _489 = asfloat(weights[i]);\n            int _502 = base + ((int(joints[i]) + ((_489 < 0.0f) ? 256 : 0)) * 3);\n            float _505 = abs(_489);\n            int param = _502;\n            r0 += (fa_pal_texel(param) * _505);\n            int param_1 = _502 + 1;\n            r1 += (fa_pal_texel(param_1) * _505);\n            int param_2 = _502 + 2;\n            r2 += (fa_pal_texel(param_2) * _505);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _472)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _556 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_556 == 0.0f)\n            {\n                break;\n            }\n            int _567 = base + (param_6 * 3);\n            total += _556;\n            int param_7 = _567;\n            r0 += (fa_pal_texel(param_7) * _556);\n            int param_8 = _567 + 1;\n            r1 += (fa_pal_texel(param_8) * _556);\n            int param_9 = _567 + 2;\n            r2 += (fa_pal_texel(param_9) * _556);\n        }\n        if ((_472 < 8) && (total > 0.0f))\n        {\n            float4 _605 = total.xxxx;\n            r0 /= _605;\n            r1 /= _605;\n            r2 /= _605;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _146_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _279 = cross(model[1].xyz, model[2].xyz);\n    float _283 = (dot(model[0].xyz, _279) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1654 = { mul(float4(position, 1.0f), model).xyz, (((_279 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _283, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _283), texcoord0 * _146_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1654;\n}\n\nfloat4 fa_outline_hull(VertexData v, float4 clip, inout float3 world)\n{\n    float _360 = max(_356_outlineWidth, 0.0f);\n    float _364 = length(v.world_normal);\n    if ((_360 <= 0.0f) || (_364 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / _364.xxx) * _360);\n    return mul(float4(world, 1.0f), _146_fa_view_proj);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _152 = _146_fa_retro.x > 0.0f;\n    bool _159;\n    if (_152)\n    {\n        _159 = p.w > 0.0f;\n    }\n    else\n    {\n        _159 = _152;\n    }\n    if (_159)\n    {\n        float2 _173 = float2(_146_fa_retro.x * _146_fa_retro.y, _146_fa_retro.x) * 0.5f;\n        float4 _174 = p;\n        float _177 = p.w;\n        float _188 = p.w;\n        float2 _189 = (floor(((_174.xy / _177.xx) * _173) + 0.5f.xx) / _173) * _188;\n        p.x = _189.x;\n        p.y = _189.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _201;\n    if (_146_fa_retro.z > 0.5f)\n    {\n        _201 = uv * p.w;\n    }\n    else\n    {\n        _201 = uv;\n    }\n    return _201;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_460_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _690 = int(_460_fa_skin_layout.x);\n    if (_690 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _707 = asfloat(weights[i]);\n            int _719 = base + ((int(joints[i]) + ((_707 < 0.0f) ? 256 : 0)) * 3);\n            float _722 = abs(_707);\n            int param = _719;\n            r0 += (fa_prev_pal_texel(param) * _722);\n            int param_1 = _719 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _722);\n            int param_2 = _719 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _722);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _690)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _773 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_773 == 0.0f)\n            {\n                break;\n            }\n            int _784 = base + (param_6 * 3);\n            total += _773;\n            int param_7 = _784;\n            r0 += (fa_prev_pal_texel(param_7) * _773);\n            int param_8 = _784 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _773);\n            int param_9 = _784 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _773);\n        }\n        if ((_690 < 8) && (total > 0.0f))\n        {\n            float4 _822 = total.xxxx;\n            r0 /= _822;\n            r1 /= _822;\n            r2 /= _822;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _1132 = fa_pal_texel(param);\n    int _1137 = min(int(_1132.x), 64);\n    int _1141 = int(_1132.y);\n    int _1146 = max(int(_1132.z), 1);\n    int _1150 = int(_1132.w);\n    int _1158 = (1 + (_1150 & 1)) + ((_1150 >> 1) & 1);\n    if (gl_VertexIndex >= _1141)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _1189;\n    for (int i = 0; i < _1137; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1184 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1189 = _1184.xy;\n        }\n        else\n        {\n            _1189 = _1184.zw;\n        }\n        int param_2 = ((int(_1189.x) * _1141) + gl_VertexIndex) * _1158;\n        int param_3 = _1146;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1189.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _1225 = int(_460_fa_skin_info.z);\n    int hp = _1225;\n    if (_1225 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1532 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1532, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1333;\n    if (has_prev)\n    {\n        _1333 = _1329_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1333 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1348 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1661 = _1348.world_pos;\n    float4 _1358 = float4(_1661, 1.0f);\n    fa_world_pos = _1661;\n    fa_world_normal = _1348.world_normal;\n    fa_world_tangent = _1348.world_tangent;\n    fa_vertex_color = _1348.color;\n    float4 clip = mul(_1358, _146_fa_view_proj);\n    float3 seen = _1661;\n    if (_146_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _1348;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _1393 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _1393;\n        fa_vertex_color = 1.0f.xxxx;\n    }\n    float4 param_9 = clip;\n    float4 _1398 = fa_retro_snap(param_9);\n    clip = _1398;\n    float2 param_10 = _1348.uv;\n    float4 param_11 = _1398;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -mul(float4(seen, 1.0f), _146_fa_light_vp).z;\n    fa_pre_r0 = float3(_146_fa_light_vp[0].x, _146_fa_light_vp[1].x, _146_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_146_fa_light_vp[0].y, _146_fa_light_vp[1].y, _146_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_146_fa_light_vp[0].z, _146_fa_light_vp[1].z, _146_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1333)\n    {\n        float4 _1461 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_1358, _1329_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1661 + mul(_1461, fa_prev_model()).xyz) - mul(_1461, model).xyz, 1.0f), _1329_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1614 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1614, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_146",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_356",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_460",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1329",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_193",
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
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 6
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 7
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
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 4
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 3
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
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3
          }
        ]
      },
      "fsFrom": "prepass"
    }
  },
  "outline": true
}
