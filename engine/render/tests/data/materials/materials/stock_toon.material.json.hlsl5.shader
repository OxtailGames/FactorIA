{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "a4bf7ef5a00915593762c45dd167b095002d8f1589140a8600b8ddf72f45d5e3",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _72_fa_view_proj : packoffset(c0);\n    row_major float4x4 _72_fa_light_vp : packoffset(c4);\n    float4 _72_fa_uv_scale : packoffset(c8);\n    float4 _72_fa_time : packoffset(c9);\n    float4 _72_fa_lm_so : packoffset(c10);\n    float4 _72_fa_retro : packoffset(c11);\n    float4 _72_fa_weather : packoffset(c12);\n    float4 _72_fa_weather2 : packoffset(c13);\n    float4 _72_fa_wind_a : packoffset(c14);\n    float4 _72_fa_wind_b : packoffset(c15);\n    row_major float4x4 _72_fa_view_proj_r : packoffset(c16);\n    float4 _72_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _308_ambientFlat : packoffset(c0);\n    float _308_fa_pad0 : packoffset(c0.y);\n    float _308_fa_pad1 : packoffset(c0.z);\n    float _308_fa_pad2 : packoffset(c0.w);\n    float4 _308_matcapColor : packoffset(c1);\n    float4 _308_outlineColor : packoffset(c2);\n    float _308_outlineWidth : packoffset(c3);\n    float _308_fa_pad3 : packoffset(c3.y);\n    float _308_fa_pad4 : packoffset(c3.z);\n    float _308_fa_pad5 : packoffset(c3.w);\n    float4 _308_rimColor : packoffset(c4);\n    float _308_rimLift : packoffset(c5);\n    float _308_fa_pad6 : packoffset(c5.y);\n    float _308_fa_pad7 : packoffset(c5.z);\n    float _308_fa_pad8 : packoffset(c5.w);\n    float _308_rimLighting : packoffset(c6);\n    float _308_fa_pad9 : packoffset(c6.y);\n    float _308_fa_pad10 : packoffset(c6.z);\n    float _308_fa_pad11 : packoffset(c6.w);\n    float _308_rimPower : packoffset(c7);\n    float _308_fa_pad12 : packoffset(c7.y);\n    float _308_fa_pad13 : packoffset(c7.z);\n    float _308_fa_pad14 : packoffset(c7.w);\n    float4 _308_shadeColor : packoffset(c8);\n    float _308_shadeFromBase : packoffset(c9);\n    float _308_fa_pad15 : packoffset(c9.y);\n    float _308_fa_pad16 : packoffset(c9.z);\n    float _308_fa_pad17 : packoffset(c9.w);\n    float _308_shadingShift : packoffset(c10);\n    float _308_fa_pad18 : packoffset(c10.y);\n    float _308_fa_pad19 : packoffset(c10.z);\n    float _308_fa_pad20 : packoffset(c10.w);\n    float _308_shadingToony : packoffset(c11);\n    float _308_fa_pad21 : packoffset(c11.y);\n    float _308_fa_pad22 : packoffset(c11.z);\n    float _308_fa_pad23 : packoffset(c11.w);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _181 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_181 >> 16) & 255), float((_181 >> 8) & 255), float(_181 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _229 = cross(model[1].xyz, model[2].xyz);\n    float _233 = (dot(model[0].xyz, _229) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _558 = { mul(float4(position, 1.0f), model).xyz, (((_229 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _233, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _233), texcoord0 * _72_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _558;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _81 = _72_fa_stereo.x > 0.5f;\n    bool _91;\n    if (_81)\n    {\n        _91 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _91 = _81;\n    }\n    float4x4 _93;\n    if (_91)\n    {\n        _93 = _72_fa_view_proj_r;\n    }\n    else\n    {\n        _93 = _72_fa_view_proj;\n    }\n    return _93;\n}\n\nfloat4 fa_outline_hull(VertexData v, float4 clip, inout float3 world)\n{\n    float _312 = max(_308_outlineWidth, 0.0f);\n    float _316 = length(v.world_normal);\n    if ((_312 <= 0.0f) || (_316 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / _316.xxx) * _312);\n    return mul(float4(world, 1.0f), fa_view_proj_eye());\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _110 = _72_fa_retro.x > 0.0f;\n    bool _117;\n    if (_110)\n    {\n        _117 = p.w > 0.0f;\n    }\n    else\n    {\n        _117 = _110;\n    }\n    if (_117)\n    {\n        float2 _130 = float2(_72_fa_retro.x * _72_fa_retro.y, _72_fa_retro.x) * 0.5f;\n        float4 _131 = p;\n        float _134 = p.w;\n        float _145 = p.w;\n        float2 _146 = (floor(((_131.xy / _134.xx) * _130) + 0.5f.xx) / _130) * _145;\n        p.x = _146.x;\n        p.y = _146.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _158;\n    if (_72_fa_retro.z > 0.5f)\n    {\n        _158 = uv * p.w;\n    }\n    else\n    {\n        _158 = uv;\n    }\n    return _158;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _361 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _565 = _361.world_pos;\n    fa_world_pos = _565;\n    fa_world_normal = _361.world_normal;\n    fa_world_tangent = _361.world_tangent;\n    fa_vertex_color = _361.color;\n    float4 clip = mul(float4(_565, 1.0f), fa_view_proj_eye());\n    if (_72_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _361;\n        float4 param_7 = clip;\n        float3 param_8 = _565;\n        float4 _402 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _402;\n        fa_vertex_color = float4(_308_outlineColor.xyz, -1.0f);\n    }\n    float4 param_9 = clip;\n    float4 _413 = fa_retro_snap(param_9);\n    clip = _413;\n    float2 param_10 = _361.uv;\n    float4 param_11 = _413;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    float inside = 1.0f;\n    if (_72_fa_stereo.x > 0.5f)\n    {\n        float _432 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _578 = clip;\n        inside = _578.w + (_432 * _578.x);\n        _578.x = (0.5f * _578.x) + ((0.5f * _432) * _578.w);\n        clip = _578;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstatic const LightSample _11161 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, 0 };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _593_fa_camera_pos : packoffset(c0);\n    float4 _593_fa_ambient : packoffset(c1);\n    float4 _593_fa_base_color : packoffset(c2);\n    float4 _593_fa_emissive : packoffset(c3);\n    float4 _593_fa_model_emissive : packoffset(c4);\n    float4 _593_fa_pbr : packoffset(c5);\n    float4 _593_fa_maps : packoffset(c6);\n    float4 _593_fa_fog : packoffset(c7);\n    float4 _593_fa_fog_b : packoffset(c8);\n    float4 _593_fa_fog_c : packoffset(c9);\n    float4 _593_fa_counts : packoffset(c10);\n    float4 _593_fa_env_sky : packoffset(c11);\n    float4 _593_fa_env_horizon : packoffset(c12);\n    float4 _593_fa_time : packoffset(c13);\n    float4 _593_fa_cl_vpx : packoffset(c14);\n    float4 _593_fa_cl_vpy : packoffset(c15);\n    float4 _593_fa_cl_vpw : packoffset(c16);\n    float4 _593_fa_cl_fwd : packoffset(c17);\n    float4 _593_fa_cl_grid : packoffset(c18);\n    float4 _593_fa_cl_info : packoffset(c19);\n    float4 _593_fa_layers_a : packoffset(c20);\n    float4 _593_fa_layers_b : packoffset(c21);\n    float4 _593_fa_layers_c : packoffset(c22);\n    float4 _593_fa_layers_d : packoffset(c23);\n    float4 _593_fa_ct_a : packoffset(c24);\n    float4 _593_fa_ct_b : packoffset(c25);\n    float4 _593_fa_ct_vpx : packoffset(c26);\n    float4 _593_fa_ct_vpy : packoffset(c27);\n    float4 _593_fa_ct_vpw : packoffset(c28);\n    float4 _593_fa_ct_fwd : packoffset(c29);\n    float4 _593_fa_tr_a : packoffset(c30);\n    float4 _593_fa_tr_b : packoffset(c31);\n    float4 _593_fa_probe_sh[9] : packoffset(c32);\n    float4 _593_fa_atlas : packoffset(c41);\n    float4 _593_fa_rpa_tile : packoffset(c42);\n    float4 _593_fa_rpa_pos : packoffset(c43);\n    float4 _593_fa_rpa_bx : packoffset(c44);\n    float4 _593_fa_rpa_by : packoffset(c45);\n    float4 _593_fa_rpa_bz : packoffset(c46);\n    float4 _593_fa_rpb_tile : packoffset(c47);\n    float4 _593_fa_rpb_pos : packoffset(c48);\n    float4 _593_fa_rpb_bx : packoffset(c49);\n    float4 _593_fa_rpb_by : packoffset(c50);\n    float4 _593_fa_rpb_bz : packoffset(c51);\n    float4 _593_fa_gi : packoffset(c52);\n    float4 _593_fa_gi_px : packoffset(c53);\n    float4 _593_fa_pv : packoffset(c54);\n    float4 _593_fa_retro : packoffset(c55);\n    float4 _593_fa_retro_b : packoffset(c56);\n    float4 _593_fa_layers_e : packoffset(c57);\n    float4 _593_fa_layers_f : packoffset(c58);\n    float4 _593_fa_leaf_a : packoffset(c59);\n    float4 _593_fa_leaf_b : packoffset(c60);\n    float4 _593_fa_weather : packoffset(c61);\n    float4 _593_fa_weather2 : packoffset(c62);\n    float4 _593_fa_vt[5] : packoffset(c63);\n    float4 _593_fa_weather3 : packoffset(c68);\n    float4 _593_fa_weather4 : packoffset(c69);\n    float4 _593_fa_camera_pos_r : packoffset(c70);\n    float4 _593_fa_stereo_px : packoffset(c71);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2388_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2388_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2388_fa_shadow_info[4] : packoffset(c20);\n    float4 _2388_fa_shadow_split : packoffset(c24);\n    float4 _2388_fa_shadow_cfg : packoffset(c25);\n    float4 _2388_fa_shadow_bias : packoffset(c26);\n    float4 _2388_fa_shadow_eye : packoffset(c27);\n    float4 _2388_fa_shadow_fwd : packoffset(c28);\n    float4 _2388_fa_shadow_lcfg : packoffset(c29);\n    float4 _2388_fa_vsm_win[12] : packoffset(c30);\n    float4 _2388_fa_vsm_ax : packoffset(c42);\n    float4 _2388_fa_vsm_ay : packoffset(c43);\n    float4 _2388_fa_vsm_az : packoffset(c44);\n    float4 _2388_fa_vsm_sel : packoffset(c45);\n    float4 _2388_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _6446_ambientFlat : packoffset(c0);\n    float _6446_fa_pad0 : packoffset(c0.y);\n    float _6446_fa_pad1 : packoffset(c0.z);\n    float _6446_fa_pad2 : packoffset(c0.w);\n    float4 _6446_matcapColor : packoffset(c1);\n    float4 _6446_outlineColor : packoffset(c2);\n    float _6446_outlineWidth : packoffset(c3);\n    float _6446_fa_pad3 : packoffset(c3.y);\n    float _6446_fa_pad4 : packoffset(c3.z);\n    float _6446_fa_pad5 : packoffset(c3.w);\n    float4 _6446_rimColor : packoffset(c4);\n    float _6446_rimLift : packoffset(c5);\n    float _6446_fa_pad6 : packoffset(c5.y);\n    float _6446_fa_pad7 : packoffset(c5.z);\n    float _6446_fa_pad8 : packoffset(c5.w);\n    float _6446_rimLighting : packoffset(c6);\n    float _6446_fa_pad9 : packoffset(c6.y);\n    float _6446_fa_pad10 : packoffset(c6.z);\n    float _6446_fa_pad11 : packoffset(c6.w);\n    float _6446_rimPower : packoffset(c7);\n    float _6446_fa_pad12 : packoffset(c7.y);\n    float _6446_fa_pad13 : packoffset(c7.z);\n    float _6446_fa_pad14 : packoffset(c7.w);\n    float4 _6446_shadeColor : packoffset(c8);\n    float _6446_shadeFromBase : packoffset(c9);\n    float _6446_fa_pad15 : packoffset(c9.y);\n    float _6446_fa_pad16 : packoffset(c9.z);\n    float _6446_fa_pad17 : packoffset(c9.w);\n    float _6446_shadingShift : packoffset(c10);\n    float _6446_fa_pad18 : packoffset(c10.y);\n    float _6446_fa_pad19 : packoffset(c10.z);\n    float _6446_fa_pad20 : packoffset(c10.w);\n    float _6446_shadingToony : packoffset(c11);\n    float _6446_fa_pad21 : packoffset(c11.y);\n    float _6446_fa_pad22 : packoffset(c11.z);\n    float _6446_fa_pad23 : packoffset(c11.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t10);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t11);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t12);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t13);\nTexture2D<float4> fa_probe_atlas : register(t9);\nTexture2D<float4> shadeTex : register(t8);\nSamplerState shadeTex_smp : register(s4);\nTexture2D<float4> matcapTex : register(t6);\nSamplerState matcapTex_smp : register(s2);\nTexture2D<float4> rimTex : register(t7);\nSamplerState rimTex_smp : register(s3);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _7051;\n    if (_593_fa_retro_b.z > 0.5f)\n    {\n        _7051 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7051 = uv;\n    }\n    return _7051;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1657 = _593_fa_cl_info.x < 0.0f;\n    bool _1664;\n    if (!_1657)\n    {\n        _1664 = _593_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1664 = _1657;\n    }\n    bool _1672;\n    if (!_1664)\n    {\n        _1672 = _593_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1672 = _1664;\n    }\n    bool _1679;\n    if (!_1672)\n    {\n        _1679 = _593_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1679 = _1672;\n    }\n    bool _1686;\n    if (!_1679)\n    {\n        _1686 = _593_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1686 = _1679;\n    }\n    if (_1686)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1696 = float4(world_pos, 1.0f);\n    float _1702 = dot(_593_fa_cl_vpw, _1696);\n    if (!(_1702 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1724 = float2(dot(_593_fa_cl_vpx, _1696), dot(_593_fa_cl_vpy, _1696)) / _1702.xx;\n    int _1728 = int(_593_fa_cl_grid.x);\n    int _1732 = int(_593_fa_cl_grid.y);\n    int param = (int(_593_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_593_fa_cl_fwd.xyz, world_pos) + _593_fa_cl_fwd.w, _593_fa_cl_grid.w) / _593_fa_cl_grid.w) * _593_fa_cl_grid.z)), 0, int(_593_fa_cl_info.y) - 1) * _1732) + clamp(int(floor(((_1724.y * 0.5f) + 0.5f) * _593_fa_cl_grid.y)), 0, _1732 - 1)) * _1728)) + clamp(int(floor(((_1724.x * 0.5f) + 0.5f) * _593_fa_cl_grid.x)), 0, _1728 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1808 = fa_cluster_texel(param);\n    return int2(int(_1808.x), int(_1808.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _6146 = dot(_593_fa_ct_fwd.xyz, world_pos) + _593_fa_ct_fwd.w;\n    float _6149 = fwidth(_6146);\n    bool _6152 = _593_fa_ct_b.y > 0.5f;\n    bool _6159;\n    if (!_6152)\n    {\n        _6159 = _593_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _6159 = _6152;\n    }\n    if (_6159)\n    {\n        fa_rt_slope = min(1.5f * _6149, 0.100000001490116119384765625f * _6146);\n    }\n    fa_cl_ndir = int(_593_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6174 = fa_cluster_lookup(param);\n    fa_cl_slot = _6174.x;\n    fa_cl_local = _6174.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _6628;\n    if (info.x < 0.0f)\n    {\n        _6628 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _6628 = info.x;\n    }\n    int _6639 = int(_6628);\n    int param = _6639 + (level >> 1);\n    float4 _6646 = fa_vt_texel(param);\n    float2 _6651;\n    if ((level & 1) == 0)\n    {\n        _6651 = _6646.xy;\n    }\n    else\n    {\n        _6651 = _6646.zw;\n    }\n    float2 _6669 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _6672 = frac(uv);\n    float2 _6686 = min(floor((_6672 * _6669) * 0.0078125f.xx), ceil(_6669 * 0.0078125f.xx) - 1.0f.xx);\n    int _6702 = (int(_6651.x) + (int(_6686.y) * int(_6651.y))) + int(_6686.x);\n    int param_1 = (_6639 + 8) + (_6702 >> 2);\n    float4 _6710 = fa_vt_texel(param_1);\n    int _6713 = _6702 & 3;\n    float _6717;\n    if (_6713 == 0)\n    {\n        _6717 = _6710.x;\n    }\n    else\n    {\n        float _6725;\n        if (_6713 == 1)\n        {\n            _6725 = _6710.y;\n        }\n        else\n        {\n            float _6733;\n            if (_6713 == 2)\n            {\n                _6733 = _6710.z;\n            }\n            else\n            {\n                _6733 = _6710.w;\n            }\n            _6725 = _6733;\n        }\n        _6717 = _6725;\n    }\n    float _6747 = max(_6717 - 1.0f, 0.0f);\n    float _6752 = floor(_6747 * 0.000244140625f);\n    float _6757 = _6747 - (_6752 * 4096.0f);\n    float _6761 = floor(_6757 * 0.015625f);\n    float2 _6777 = max(floor(info.yz * exp2(-_6752)), 1.0f.xx);\n    return float4((((float2(_6757 - (_6761 * 64.0f), _6761) * 136.0f) + 4.0f.xx) + clamp((_6672 * _6777) - (min(floor(_6686 * exp2(float(level) - _6752)), ceil(_6777 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _6777 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _6830 = dx * info.yz;\n    float2 _6835 = dy * info.yz;\n    float _6839 = dot(_6830, _6830);\n    float _6843 = dot(_6835, _6835);\n    float _6864 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _6873 = clamp((0.5f * log2(max(max(min(_6839, _6843), max(_6839, _6843) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _6864);\n    float _6876 = floor(_6873);\n    weight = _6873 - _6876;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_6876);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_6876 + 1.0f, _6864));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _6903 = dx * tap.zw;\n    float2 _6908 = dy * tap.zw;\n    float _6916 = max(length(_6903), length(_6908)) * side;\n    float _6920;\n    if (_6916 > 4.0f)\n    {\n        _6920 = 4.0f / _6916;\n    }\n    else\n    {\n        _6920 = 1.0f;\n    }\n    return float4(_6903 * _6920, _6908 * _6920);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _6962 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _6968 = min(_6962, 128.0f.xx - _6962);\n    float3 _6982 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _6990 = (min(_6968.x, _6968.y) < 2.0f).xxx;\n    return float4(float3(_6990.x ? 0.0f.xxx.x : _6982.x, _6990.y ? 0.0f.xxx.y : _6982.y, _6990.z ? 0.0f.xxx.z : _6982.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _7035 = fa_linear_to_srgb(param);\n        c = _7035;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _7043 = fa_srgb_to_linear(param_1);\n            c = _7043;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _501;\n    if (i.front_facing)\n    {\n        _501 = i.world_normal;\n    }\n    else\n    {\n        _501 = -i.world_normal;\n    }\n    float3 _525 = normalize(i.world_tangent.xyz - (_501 * dot(_501, i.world_tangent.xyz)));\n    float3 _552 = normalize(((_525 * m.x) + ((cross(_501, _525) * i.world_tangent.w) * m.y)) + (_501 * m.z));\n    float3 _555;\n    if (i.front_facing)\n    {\n        _555 = _552;\n    }\n    else\n    {\n        _555 = -_552;\n    }\n    return _555;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _7179 = ddx(i.uv);\n    float2 _7183 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_593_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _593_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _7179;\n        float2 param_3 = _7183;\n        float param_4 = _593_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _7179;\n        float2 param_9 = _7183;\n        float4 param_10 = param_5;\n        float param_11 = _593_fa_vt[0].w;\n        float4 _7223 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _7179;\n        float2 param_13 = _7183;\n        float4 param_14 = param_6;\n        float param_15 = _593_fa_vt[0].w;\n        float4 _7234 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _7223.xy, _7223.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _7234.xy, _7234.zw), param_7.xxxx);\n        if (_593_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _593_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _593_fa_env_horizon.w);\n    }\n    float param_19 = _593_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _7293 = fa_tex_fix(param_21, param_22);\n    float4 _11047 = base_t;\n    _11047.x = _7293.x;\n    _11047.y = _7293.y;\n    _11047.z = _7293.z;\n    base_t = _11047;\n    float4 _7307 = (_11047 * _593_fa_base_color) * i.vertex_color;\n    float3 _10770 = i.world_normal;\n    float2 _10793 = 0.0f.xx;\n    if (_593_fa_maps.z > 0.5f)\n    {\n        float2 _7327 = ddx(i.uv);\n        float2 _7331 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_593_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _593_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _7327;\n            float2 param_26 = _7331;\n            float param_27 = _593_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _7327;\n            float2 param_32 = _7331;\n            float4 param_33 = param_28;\n            float param_34 = _593_fa_vt[1].w;\n            float4 _7370 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _7327;\n            float2 param_36 = _7331;\n            float4 param_37 = param_29;\n            float param_38 = _593_fa_vt[1].w;\n            float4 _7381 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _7370.xy, _7370.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _7381.xy, _7381.zw), param_30.xxxx);\n            if (_593_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _593_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _593_fa_env_horizon.w);\n        }\n        float param_42 = _593_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _7440 = fa_tex_fix(param_44, param_45);\n        float3 m = (_7440 * 2.0f) - 1.0f.xxx;\n        bool _7447 = _593_fa_layers_f.w > 0.5f;\n        bool _7454;\n        if (_7447)\n        {\n            _7454 = _593_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _7454 = _7447;\n        }\n        if (_7454)\n        {\n            _10793 = m.xy;\n        }\n        else\n        {\n            float3 _7463 = m;\n            float2 _7465 = _7463.xy * _593_fa_maps.x;\n            float3 _11056 = _7463;\n            _11056.x = _7465.x;\n            _11056.y = _7465.y;\n            m = _11056;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _11056;\n            _10770 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _7479 = ddx(i.uv);\n    float2 _7483 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_593_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _593_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _7479;\n        float2 param_51 = _7483;\n        float param_52 = _593_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _7479;\n        float2 param_57 = _7483;\n        float4 param_58 = param_53;\n        float param_59 = _593_fa_vt[2].w;\n        float4 _7522 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _7479;\n        float2 param_61 = _7483;\n        float4 param_62 = param_54;\n        float param_63 = _593_fa_vt[2].w;\n        float4 _7533 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _7522.xy, _7522.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _7533.xy, _7533.zw), param_55.xxxx);\n        if (_593_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _593_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _593_fa_env_horizon.w);\n    }\n    float param_67 = _593_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _7591 = fa_tex_fix(param_69, param_70);\n    float4 _11060 = mrt;\n    _11060.x = _7591.x;\n    _11060.y = _7591.y;\n    _11060.z = _7591.z;\n    mrt = _11060;\n    float2 _7615 = ddx(i.uv);\n    float2 _7619 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_593_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _593_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _7615;\n        float2 param_74 = _7619;\n        float param_75 = _593_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _7615;\n        float2 param_80 = _7619;\n        float4 param_81 = param_76;\n        float param_82 = _593_fa_vt[3].w;\n        float4 _7658 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _7615;\n        float2 param_84 = _7619;\n        float4 param_85 = param_77;\n        float param_86 = _593_fa_vt[3].w;\n        float4 _7669 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _7658.xy, _7658.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _7669.xy, _7669.zw), param_78.xxxx);\n        if (_593_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _593_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _593_fa_env_horizon.w);\n    }\n    float param_90 = _593_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _7728 = fa_tex_fix(param_92, param_93);\n    float2 _7740 = ddx(i.uv);\n    float2 _7744 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_593_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _593_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _7740;\n        float2 param_97 = _7744;\n        float param_98 = _593_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _7740;\n        float2 param_103 = _7744;\n        float4 param_104 = param_99;\n        float param_105 = _593_fa_vt[4].w;\n        float4 _7783 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _7740;\n        float2 param_107 = _7744;\n        float4 param_108 = param_100;\n        float param_109 = _593_fa_vt[4].w;\n        float4 _7794 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _7783.xy, _7783.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _7794.xy, _7794.zw), param_101.xxxx);\n        if (_593_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _593_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _593_fa_env_horizon.w);\n    }\n    float param_113 = _593_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _7858 = fa_tex_fix(param_115, param_116);\n    float _10775 = _593_fa_layers_a.x;\n    float _10776 = _593_fa_layers_a.y;\n    float _10779 = _593_fa_layers_a.z;\n    float _10778 = _593_fa_layers_b.w;\n    float _10781 = _593_fa_layers_c.x;\n    if (_593_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_593_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _10775 *= _7728.y;\n            _10776 *= _7728.z;\n            _10778 *= occ_t.w;\n        }\n        if (_593_fa_layers_c.z > 1.5f)\n        {\n            _10779 *= mrt.x;\n            _10781 *= mrt.w;\n        }\n    }\n    Surface _10820 = { _7307.xyz, _7307.w, _10770, clamp(_593_fa_pbr.x * _7591.z, 0.0f, 1.0f), clamp(_593_fa_pbr.y * _7591.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_593_fa_maps.y * (_7728.x - 1.0f)), _593_fa_emissive.xyz + (_593_fa_model_emissive.xyz * _7858), _10775, _10776, _593_fa_layers_b.xyz, _10778, _10779, _593_fa_layers_a.w, _10781, _593_fa_layers_c.y, _593_fa_layers_d.xyz, _593_fa_tr_a.x, _593_fa_tr_a.y, _593_fa_tr_b.xyz, _593_fa_tr_a.z, _593_fa_layers_e.x, _593_fa_layers_e.y, _593_fa_layers_e.z, _593_fa_layers_f.xyz, _593_fa_layers_e.w, _10793 };\n    return _10820;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n    float3 _6373 = normalize(s.normal);\n    float3 _6386 = normalize(float3(i.view_dir.z, 0.0f, -i.view_dir.x) + float3(9.9999997473787516355514526367188e-06f, 0.0f, 0.0f));\n    toonShade = shadeTex.SampleBias(shadeTex_smp, i.uv, _593_fa_env_horizon.w).xyz;\n    toonMatcap = matcapTex.SampleBias(matcapTex_smp, (float2(dot(_6386, _6373), -dot(cross(i.view_dir, _6386), _6373)) * 0.49500000476837158203125f) + 0.5f.xx, _593_fa_env_horizon.w).xyz;\n    toonRim = rimTex.SampleBias(rimTex_smp, i.uv, _593_fa_env_horizon.w).xyz;\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1881 = rect.zw - rect.xy;\n    float2 _1885 = _1881 * atlas;\n    float2 _1889 = ddx * _1885;\n    float2 _1893 = ddy * _1885;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1881), clamp(0.5f * log2(max(max(dot(_1889, _1889), dot(_1893, _1893)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1926 = _593_fa_counts.y < 0.5f;\n    bool _1933;\n    if (!_1926)\n    {\n        _1933 = _593_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1933 = _1926;\n    }\n    if (_1933)\n    {\n        return;\n    }\n    float3 _1939 = ddx(world_pos);\n    float3 _1942 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1946 = fa_cluster_texel(param);\n    int _1950 = int(_1946.w);\n    if (_1950 < 1)\n    {\n        return;\n    }\n    int _1960 = int(_593_fa_counts.y + 0.5f);\n    int param_1 = _1960;\n    float4 _1964 = fa_light_texel(param_1);\n    float2 _1967 = _1964.yz;\n    int _1971 = int(_1964.w);\n    int param_2 = _1960 + 1;\n    float4 _1976 = fa_light_texel(param_2);\n    float _1977 = _1976.x;\n    int _1983 = int(_593_fa_counts.w + 0.5f) - 1;\n    int _1987 = int(_1946.z);\n    float3 _2252;\n    for (int k = 0; k < _1950; k++)\n    {\n        int _2000 = _1987 + k;\n        int param_3 = _1971 + (_2000 >> 2);\n        int _2017 = (_1960 + 2) + (int(fa_light_texel(param_3)[_2000 & 3]) * 7);\n        int param_4 = _2017 + 6;\n        float4 _2022 = fa_light_texel(param_4);\n        if (((int(_2022.w + 0.5f) >> _1983) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2017;\n        float4 _2037 = fa_light_texel(param_5);\n        int param_6 = _2017 + 1;\n        float4 _2042 = fa_light_texel(param_6);\n        int param_7 = _2017 + 2;\n        float4 _2047 = fa_light_texel(param_7);\n        float3 _2050 = _2037.xyz;\n        float _2055 = dot(_2050, world_pos) + _2037.w;\n        float3 _2057 = _2042.xyz;\n        float _2062 = dot(_2057, world_pos) + _2042.w;\n        float3 _2064 = _2047.xyz;\n        float _2069 = dot(_2064, world_pos) + _2047.w;\n        bool _2074 = abs(_2055) > 0.5f;\n        bool _2082;\n        if (!_2074)\n        {\n            _2082 = abs(_2062) > 0.5f;\n        }\n        else\n        {\n            _2082 = _2074;\n        }\n        bool _2090;\n        if (!_2082)\n        {\n            _2090 = abs(_2069) > 0.5f;\n        }\n        else\n        {\n            _2090 = _2082;\n        }\n        if (_2090)\n        {\n            continue;\n        }\n        float _2105 = clamp(dot(geo_normal, normalize(_2064)) * _2022.z, 0.0f, 1.0f);\n        if (_2105 <= 0.0f)\n        {\n            continue;\n        }\n        float _2125 = (clamp((0.5f - abs(_2069)) * 10.0f, 0.0f, 1.0f) * _2105) * _2022.x;\n        float2 _2133 = float2(_2055 + 0.5f, 0.5f - _2062);\n        float2 _2143 = float2(dot(_2050, _1939), dot(_2057, _1939));\n        float2 _2153 = float2(dot(_2050, _1942), dot(_2057, _1942));\n        int param_8 = _2017 + 5;\n        float4 _2158 = fa_light_texel(param_8);\n        int param_9 = _2017 + 3;\n        float4 _2163 = fa_light_texel(param_9);\n        int param_10 = _2017 + 4;\n        float4 _2168 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2158.xyz;\n        bool _2178 = _2163.z > _2163.x;\n        if (_2178)\n        {\n            float4 param_11 = _2163;\n            float2 param_12 = _2133;\n            float2 param_13 = _1967;\n            float2 param_14 = _2143;\n            float2 param_15 = _2153;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1977 > 0.5f) && (_1977 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2204 = fa_dc_to_linear(param_16);\n                float4 _10871 = tx;\n                _10871.x = _2204.x;\n                _10871.y = _2204.y;\n                _10871.z = _2204.z;\n                tx = _10871;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2125 * tex_a) * _2158.w, 0.0f, 1.0f).xxx);\n        if (_2168.z > _2168.x)\n        {\n            float4 param_17 = _2168;\n            float2 param_18 = _2133;\n            float2 param_19 = _1967;\n            float2 param_20 = _2143;\n            float2 param_21 = _2153;\n            float4 _2248 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1977 > 1.5f)\n            {\n                float3 param_22 = _2248.xyz;\n                float3 _2258 = fa_dc_to_srgb(param_22);\n                _2252 = _2258;\n            }\n            else\n            {\n                _2252 = _2248.xyz;\n            }\n            float3 _2267 = (_2252 * 2.0f) - 1.0f.xxx;\n            float2 _2272 = _2267.xy * _2022.y;\n            float3 _2294 = (normalize(_2050) * _2272.x) + (normalize(_2057) * _2272.y);\n            float3 _2297 = normalize(normal);\n            normal = normalize(lerp(_2297, normalize((_2297 * max(_2267.z, 0.0500000007450580596923828125f)) + (_2294 - (_2297 * dot(_2297, _2294)))), clamp(_2125 * (_2178 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _8192 = ix < org.x;\n    bool _8201;\n    if (!_8192)\n    {\n        _8201 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8201 = _8192;\n    }\n    bool _8209;\n    if (!_8201)\n    {\n        _8209 = iz < org.y;\n    }\n    else\n    {\n        _8209 = _8201;\n    }\n    bool _8218;\n    if (!_8209)\n    {\n        _8218 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8218 = _8209;\n    }\n    if (_8218)\n    {\n        return 0.0f;\n    }\n    int _8228 = ((ix & 31) * 32) + (iz & 31);\n    int _8233 = base + (_8228 >> 2);\n    float4 _8244 = fa_light_tex.Load(int3(int2(_8233 & 1023, _8233 >> 10), 0));\n    int _8247 = _8228 & 3;\n    float _8251;\n    if (_8247 == 0)\n    {\n        _8251 = _8244.x;\n    }\n    else\n    {\n        float _8259;\n        if (_8247 == 1)\n        {\n            _8259 = _8244.y;\n        }\n        else\n        {\n            float _8267;\n            if (_8247 == 2)\n            {\n                _8267 = _8244.z;\n            }\n            else\n            {\n                _8267 = _8244.w;\n            }\n            _8259 = _8267;\n        }\n        _8251 = _8259;\n    }\n    return float(y < (_8251 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_593_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _8297 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _8302 = _8297.xz - 0.5f.xx;\n    float2 _8305 = floor(_8302);\n    float2 _8309 = _8302 - _8305;\n    int _8313 = int(_8305.x);\n    int _8317 = int(_8305.y);\n    int _8321 = int(_593_fa_weather3.x);\n    int2 _8329 = int2(int(_593_fa_weather3.y), int(_593_fa_weather3.z));\n    int param = _8313;\n    int param_1 = _8317;\n    float _8337 = _8297.y;\n    float param_2 = _8337;\n    int param_3 = _8321;\n    int2 param_4 = _8329;\n    int _8345 = _8313 + 1;\n    int param_5 = _8345;\n    int param_6 = _8317;\n    float param_7 = _8337;\n    int param_8 = _8321;\n    int2 param_9 = _8329;\n    int _8359 = _8317 + 1;\n    int param_10 = _8313;\n    int param_11 = _8359;\n    float param_12 = _8337;\n    int param_13 = _8321;\n    int2 param_14 = _8329;\n    int param_15 = _8345;\n    int param_16 = _8359;\n    float param_17 = _8337;\n    int param_18 = _8321;\n    int2 param_19 = _8329;\n    float _8389 = _8309.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8389), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8389), _8309.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _593_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _7979 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _7989 = _7979 + dot(_7979, _7979.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_7989.x + _7989.y) * _7989.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _8003 = floor(p);\n    float2 _8006 = frac(p);\n    float2 _8014 = (_8006 * _8006) * (3.0f.xx - (_8006 * 2.0f));\n    float2 _8019 = mod(_8003, period.xx);\n    float2 _8026 = mod(_8003 + 1.0f.xx, period.xx);\n    float2 param = _8019;\n    float2 param_1 = float2(_8026.x, _8019.y);\n    float _8038 = _8014.x;\n    float2 param_2 = float2(_8019.x, _8026.y);\n    float2 param_3 = _8026;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _8038), lerp(fa_hash21(param_2), fa_hash21(param_3), _8038), _8014.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _8081 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_8081 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _8089 = xz * 3.0f;\n    float2 _8095 = mod(floor(_8089), 3840.0f.xx);\n    float2 param = _8095 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _8113 = frac(_8089) - 0.5f.xx;\n    float2 param_1 = _8095 + 3.0f.xx;\n    float2 param_2 = _8095 + 29.0f.xx;\n    float2 _8131 = _8113 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _8095 + 17.0f.xx;\n    float _8143 = frac((_593_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _8146 = length(_8131);\n    float _8151 = _8146 - (_8143 * 0.3499999940395355224609375f);\n    return (_8131 / max(_8146, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_8151 * 70.0f) * (((1.0f - _8143) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_8151)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_8113.x), abs(_8113.y))))) * _8081);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _8405 = clamp(_593_fa_weather.x, 0.0f, 1.0f);\n    float wet = _8405;\n    float _8409 = clamp(_593_fa_weather.y, 0.0f, 1.0f);\n    float snow = _8409;\n    float _8413 = clamp(_593_fa_weather.w, 0.0f, 1.0f);\n    float pud = _8413;\n    if (((_8405 <= 0.0f) && (_8409 <= 0.0f)) && (_8413 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _8431 = 1.0f - fa_shelter(param);\n    float _8433 = wet;\n    float _8434 = _8433 * _8431;\n    wet = _8434;\n    float _8436 = snow;\n    float _8437 = _8436 * _8431;\n    snow = _8437;\n    float _8439 = pud;\n    float _8440 = _8439 * _8431;\n    pud = _8440;\n    if (((_8434 <= 0.0f) && (_8437 <= 0.0f)) && (_8440 <= 0.0f))\n    {\n        return;\n    }\n    float3 _8455 = s.normal;\n    float _8459 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_8455).y);\n    float _8462 = s.metallic;\n    float _8464 = 1.0f - clamp(_8462, 0.0f, 1.0f);\n    float _8468 = 1.0f - _8459;\n    float _8469 = wet * _8468;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _8469) * _8464));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _8469);\n    float _8492 = (0.300000011920928955078125f * _8469) * _8464;\n    if (_8492 > s.clearcoat)\n    {\n        s.clearcoat = _8492;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _8505;\n    if (pud > 0.0f)\n    {\n        _8505 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _8505 = 0.0f;\n    }\n    if (_8505 > 0.0f)\n    {\n        float2 _8523 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _8523 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_8523 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _8557 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _8505) * _8468;\n        if (_8557 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _8557.xxx);\n            float _8572 = clamp(_593_fa_weather2.x, 0.0f, 1.0f);\n            if (_8572 > 0.0f)\n            {\n                float2 param_5 = _8523;\n                float param_6 = _8572;\n                float param_7 = fa_footprint;\n                float2 _8584 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_8584.x, 0.0f, _8584.y) * _8557);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _8557));\n            s.metallic *= (1.0f - _8557);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _8557);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _8557);\n            s.clearcoat = max(s.clearcoat, _8557);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_593_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_8459 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _8468;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _8459);\n    s.clearcoat *= _8468;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _8673 = float(3 << rootLevel);\n    float span = _8673;\n    float3 _8679 = floor(rel / _8673.xxx);\n    bool _8682 = any(bool3(_8679.x < 0.0f.xxx.x, _8679.y < 0.0f.xxx.y, _8679.z < 0.0f.xxx.z));\n    bool _8690;\n    if (!_8682)\n    {\n        _8690 = any(bool3(_8679.x >= dims.x, _8679.y >= dims.y, _8679.z >= dims.z));\n    }\n    else\n    {\n        _8690 = _8682;\n    }\n    if (_8690)\n    {\n        return 0;\n    }\n    int _8710 = int((_8679.x + (dims.x * (_8679.y + (dims.y * _8679.z)))) + 0.5f);\n    int param = base + (_8710 / 4);\n    int code = int(fa_light_texel(param)[_8710 & 3]);\n    float3 org = _8679 * span;\n    int _8728 = rootLevel + 2;\n    for (int k = 0; (k < _8728) && (code > 0); k++)\n    {\n        float _8741 = span;\n        float _8742 = _8741 * 0.5f;\n        span = _8742;\n        float3 _8744 = org;\n        float3 _8749 = step(_8744 + _8742.xxx, rel);\n        org = _8744 + (_8749 * _8742);\n        int _8767 = int(((_8749.x + (2.0f * _8749.y)) + (4.0f * _8749.z)) + 0.5f);\n        int param_1 = (base + code) + (_8767 / 4);\n        code = int(fa_light_texel(param_1)[_8767 & 3]);\n    }\n    int _8784;\n    if (code < 0)\n    {\n        _8784 = -code;\n    }\n    else\n    {\n        _8784 = 0;\n    }\n    return _8784;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5595_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5595_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5556 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5559 = _5556.x;\n    float _5561 = _5556.z;\n    float2 e = float2(_5559, _5561);\n    if (_5556.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5561)) * ((_5559 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5559)) * ((_5561 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _8799 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _8807 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _8815 = fa_light_texel(param_2);\n    float _8819 = max(_8799.w, 9.9999997473787516355514526367188e-05f);\n    float3 _8827 = (fa_world_pos - _8799.xyz) / _8819.xxx;\n    int _8834 = region + int(_8815.x + 0.5f);\n    int param_3 = _8834;\n    float3 param_4 = _8827;\n    float3 param_5 = _8807.xyz;\n    int param_6 = int(_8807.w + 0.5f);\n    int _8848 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_8848 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _8863 = _8827 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _8867 = _8834 + _8848;\n    int param_7 = _8867;\n    float4 _8869 = fa_light_texel(param_7);\n    bool _8873 = _8869.x < 0.0f;\n    int _8876;\n    if (_8873)\n    {\n        _8876 = min(int(_8869.y + 0.5f), 8);\n    }\n    else\n    {\n        _8876 = 1;\n    }\n    float _8890 = 0.3257350027561187744140625f * n.y;\n    float _8894 = 0.3257350027561187744140625f * n.z;\n    float _8898 = 0.3257350027561187744140625f * n.x;\n    float _8905 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _8912 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _8921 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _8928 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _8941 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _8951 = 8 + int(_8815.w);\n    int _8963;\n    float _9120;\n    float _9133;\n    float _9147;\n    for (int i = 0; i < _8876; i++)\n    {\n        if (_8873)\n        {\n            int param_8 = (_8867 + 1) + (i / 4);\n            _8963 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _8963 = _8848;\n        }\n        float4 brick = _8869;\n        if (_8873)\n        {\n            int param_9 = _8834 + _8963;\n            brick = fa_light_texel(param_9);\n        }\n        int _8996 = int(brick.x + 0.5f);\n        int _8999 = _8996 & 15;\n        float _9003 = float(1 << _8999);\n        bool _9006 = !_8873;\n        bool _9012;\n        if (_9006)\n        {\n            _9012 = (_8996 & 16) != 0;\n        }\n        else\n        {\n            _9012 = _9006;\n        }\n        bool _9016 = (_8996 & 32) != 0;\n        float3 spot = _8827;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_8873)\n        {\n            float3 _9025 = spot;\n            float3 _9034 = clamp(_9025, brick.yzw, brick.yzw + (3.0f * _9003).xxx);\n            float _9041 = 1.0f - (length(_9025 - _9034) / _9003);\n            within = _9041;\n            spot = _9034;\n            if (!(_9041 > 0.0f))\n            {\n                continue;\n            }\n            float _9051 = 1.0f - within;\n            pull = within / max(_9051 * _9051, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _8819 * _9003;\n            info.x = float(_8999);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _9078 = (spot - brick.yzw) / _9003.xxx;\n        float3 _9081 = floor(_9078);\n        float3 _9083 = clamp(_9081, 0.0f.xxx, 2.0f.xxx);\n        float3 _9088 = clamp(_9078 - _9083, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _8951; k++)\n        {\n            float _9106 = float(k & 1);\n            float _9110 = float((k >> 1) & 1);\n            float _9114 = float((k >> 2) & 1);\n            if (_9106 > 0.5f)\n            {\n                _9120 = _9088.x;\n            }\n            else\n            {\n                _9120 = 1.0f - _9088.x;\n            }\n            if (_9110 > 0.5f)\n            {\n                _9133 = _9088.y;\n            }\n            else\n            {\n                _9133 = 1.0f - _9088.y;\n            }\n            if (_9114 > 0.5f)\n            {\n                _9147 = _9088.z;\n            }\n            else\n            {\n                _9147 = 1.0f - _9088.z;\n            }\n            float w = (_9120 * _9133) * _9147;\n            float3 _9161 = _9083 + float3(_9106, _9110, _9114);\n            int _9174 = int(((_9161.x + (4.0f * _9161.y)) + (16.0f * _9161.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_8834 + _8963) + 1) + (_9174 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _9194 = int(blocks[_9174 & 3]);\n            if (_9194 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_9194 < 0))\n            {\n                continue;\n            }\n            float2 _9222 = float2(float(_9194 % 102) * 10.0f, 1024.0f + (float(_9194 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_9016)\n            {\n                float2 param_11 = _9222 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _9248 = ((_8863 - (brick.yzw + (_9161 * _9003))) * _8819) - moved;\n            float _9251 = length(_9248);\n            if (_9251 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _9260 = _9248 / _9251.xxx;\n                float _9267 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_9260, n)) * 0.5f);\n                w *= (_9267 * _9267);\n                if (!_9012)\n                {\n                    float3 param_12 = _9260;\n                    float2 param_13 = (_9222 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _9289 = fa_gi_fetch(param_13);\n                    float _9296 = min(_9251 / _8815.y, 1.0f);\n                    float _9299 = _9289.x;\n                    if (_9296 > _9299)\n                    {\n                        float _9312 = max(_9289.y - (_9299 * _9299), 0.0f);\n                        float _9317 = _9296 - _9299;\n                        float _9326 = _9312 / max(_9312 + (_9317 * _9317), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_9326 * _9326) * _9326);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _9222 + float2(0.5f, 10.5f);\n            float4 _9347 = fa_gi_fetch(param_14);\n            float2 param_15 = _9222 + float2(1.5f, 10.5f);\n            float4 _9353 = fa_gi_fetch(param_15);\n            float2 param_16 = _9222 + float2(2.5f, 10.5f);\n            float4 _9359 = fa_gi_fetch(param_16);\n            float2 param_17 = _9222 + float2(3.5f, 10.5f);\n            float4 _9365 = fa_gi_fetch(param_17);\n            float2 param_18 = _9222 + float2(4.5f, 10.5f);\n            float4 _9371 = fa_gi_fetch(param_18);\n            float2 param_19 = _9222 + float2(5.5f, 10.5f);\n            float4 _9378 = fa_gi_fetch(param_19);\n            float2 param_20 = _9222 + float2(6.5f, 10.5f);\n            here += ((((((((((_9347.xyz * 0.2820948064327239990234375f) + (float3(_9347.w, _9353.xy) * _8890)) + (float3(_9353.zw, _9359.x) * _8894)) + (_9359.yzw * _8898)) + (_9365.xyz * _8905)) + (float3(_9365.w, _9371.xy) * _8912)) + (float3(_9371.zw, _9378.x) * _8921)) + (_9378.yzw * _8928)) + (fa_gi_fetch(param_20).xyz * _8941)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _9471 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_9471 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_9471 / total));\n        weights += _9471;\n        if (_9006 || (_9471 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9081, 1.0f.xxx), 2.0f);\n        }\n        if (_8873 && (_9471 > strongest))\n        {\n            strongest = _9471;\n            spacing = _8819 * _9003;\n            info.x = float(_8999);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _8815.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _9545 = !moving;\n    bool _9552;\n    if (_9545)\n    {\n        _9552 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _9552 = _9545;\n    }\n    if (_9552)\n    {\n        return;\n    }\n    float4 _9557 = slot;\n    float _9559 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _9557;\n    spacing = _9559;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _9568 = left * layer.w;\n    bool _9571 = !(left > 0.001000000047497451305389404296875f);\n    bool _9578;\n    if (!_9571)\n    {\n        _9578 = !(_9568 > 0.0f);\n    }\n    else\n    {\n        _9578 = _9571;\n    }\n    if (_9578)\n    {\n        return;\n    }\n    acc += (layer.xyz * _9568);\n    left -= _9568;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _9596 = int(_593_fa_pv.x + 0.5f);\n    int _9601 = int(_593_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _9601) && (i < 8); i++)\n    {\n        int param = _9596;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _9644 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _9644;\n        if (!(_9644.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_9601 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat3 fa_param_color(float3 c)\n{\n    float3 _567 = max(c, 0.0f.xxx);\n    float3 _587 = lerp(pow((_567 + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), _567 * 0.077399380505084991455078125f.xxx, step(_567, 0.040449999272823333740234375f.xxx));\n    bool3 _603 = (_593_fa_retro.z > 0.5f).xxx;\n    return float3(_603.x ? _587.x : c.x, _603.y ? _587.y : c.y, _603.z ? _587.z : c.z);\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return _11161;\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_593_fa_cl_info.x) + int(_593_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_593_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6076;\n    if (fa_lm.z > 0.5f)\n    {\n        _6076 = 0.0f;\n    }\n    else\n    {\n        _6076 = (1.0f - clamp(_593_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _6092 = _593_fa_gi_px.y > 0.5f;\n    if ((_6076 >= 1.0f) && (!_6092))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _6107 = fa_light_texel(param_1);\n    bool _6122;\n    if (_6092)\n    {\n        _6122 = (int(_6107.y + 0.5f) & (int(_593_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _6122 = _6092;\n    }\n    if (_6122)\n    {\n        return 0.0f;\n    }\n    bool _6127 = _6076 < 1.0f;\n    bool _6133;\n    if (_6127)\n    {\n        _6133 = _6107.w > 0.5f;\n    }\n    else\n    {\n        _6133 = _6127;\n    }\n    return _6133 ? _6076 : 1.0f;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _886 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _899 = (c - (ru * hx)) - p;\n        float3 _905 = ru * (2.0f * hx);\n        float _911 = max(dot(_905, _905), 9.9999999392252902907785028219223e-09f);\n        float _915 = dot(_899, _905);\n        float t = clamp((-_915) / _911, 0.0f, 1.0f);\n        if (_886)\n        {\n            float _930 = dot(r, _905);\n            float _936 = _911 - (_930 * _930);\n            if (abs(_936) > (9.9999997473787516355514526367188e-06f * _911))\n            {\n                t = clamp(((dot(r, _899) * _930) - _915) / _936, 0.0f, 1.0f);\n            }\n        }\n        return (p + _899) + (_905 * t);\n    }\n    float3 q = p;\n    float _968 = dot(r, axis);\n    bool _976;\n    if (_886)\n    {\n        _976 = abs(_968) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _976 = _886;\n    }\n    if (_976)\n    {\n        float _986 = dot(c - p, axis) / _968;\n        if (_986 > 0.0f)\n        {\n            q = p + (r * _986);\n        }\n    }\n    float3 _999 = q - c;\n    float2 xy = float2(dot(_999, ru), dot(_999, uu));\n    if (shape > 0.5f)\n    {\n        float _1014 = length(xy);\n        if (_1014 > hx)\n        {\n            xy *= (hx / _1014);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _768_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _768_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _806 = dot(d, right);\n    float _810 = dot(d, up);\n    float _821;\n    if (((_806 * _806) + (_810 * _810)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _821 = atan2(_810, _806) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _821 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_821 - floor(_821)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _609 = abs(d);\n    float _611 = _609.x;\n    float _613 = _609.y;\n    bool _614 = _611 >= _613;\n    bool _622;\n    if (_614)\n    {\n        _622 = _611 >= _609.z;\n    }\n    else\n    {\n        _622 = _614;\n    }\n    int _623;\n    if (_622)\n    {\n        _623 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _636;\n        if (_613 >= _609.z)\n        {\n            _636 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _636 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _623 = _636;\n    }\n    return _623;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1052 = fa_light_base(param);\n    bool _1056 = _593_fa_ambient.w > 4.5f;\n    int param_1 = _1052;\n    float4 _1060 = fa_light_texel(param_1);\n    int param_2 = _1052 + 1;\n    float4 _1065 = fa_light_texel(param_2);\n    float _1068 = _1065.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1078 = _1056 && (_1068 > 2.5f);\n    fa_light_is_area = _1078;\n    bool _1080 = _1068 < 0.5f;\n    float3 l;\n    if (_1080)\n    {\n        l = normalize(_1060.xyz);\n        if (_1056)\n        {\n            int param_3 = _1052 + 6;\n            float4 _1094 = fa_light_texel(param_3);\n            if (_1094.z > 0.5f)\n            {\n                int param_4 = _1052 + 4;\n                float4 _1104 = fa_light_texel(param_4);\n                int param_5 = _1052 + 5;\n                float4 _1109 = fa_light_texel(param_5);\n                float2 param_6 = _1094.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1104.xyz) * _1104.w, (-dot(world_pos, _1109.xyz)) * _1109.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1139 = _1060.xyz;\n        float3 _1141 = _1139 - world_pos;\n        float3 to_light = _1141;\n        float _1144 = length(_1141);\n        float reach = _1144;\n        bool front = true;\n        if (_1078)\n        {\n            int param_8 = _1052 + 7;\n            reach = max(_1144 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1052 + 4;\n            float4 _1168 = fa_light_texel(param_9);\n            int param_10 = _1052 + 5;\n            float4 _1173 = fa_light_texel(param_10);\n            int param_11 = _1052 + 6;\n            float4 _1178 = fa_light_texel(param_11);\n            float _1179 = _1178.w;\n            int param_12 = _1052 + 2;\n            float3 _1186 = normalize(fa_light_texel(param_12).xyz);\n            bool _1188 = _1179 > 1.5f;\n            bool _1196;\n            if (!_1188)\n            {\n                _1196 = dot(_1186, to_light) < 0.0f;\n            }\n            else\n            {\n                _1196 = _1188;\n            }\n            front = _1196;\n            float3 r = 0.0f.xxx;\n            bool _1202 = _593_fa_stereo_px.x > 0.0f;\n            bool _1213;\n            if (_1202)\n            {\n                _1213 = gl_FragCoord.x >= _593_fa_stereo_px.x;\n            }\n            else\n            {\n                _1213 = _1202;\n            }\n            float4 _1214;\n            if (_1213)\n            {\n                _1214 = _593_fa_camera_pos_r;\n            }\n            else\n            {\n                _1214 = _593_fa_camera_pos;\n            }\n            float3 _1227 = _1214.xyz - world_pos;\n            bool _1231 = dot(n, n) > 0.5f;\n            bool _1239;\n            if (_1231)\n            {\n                _1239 = dot(_1227, _1227) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1239 = _1231;\n            }\n            if (_1239)\n            {\n                r = reflect(-normalize(_1227), normalize(n));\n            }\n            float3 param_13 = _1139;\n            float3 param_14 = _1186;\n            float3 param_15 = _1168.xyz;\n            float3 param_16 = _1173.xyz;\n            float param_17 = _1168.w;\n            float param_18 = _1173.w;\n            float param_19 = _1179;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1275 = length(to_light);\n        dist = _1275;\n        l = to_light / max(_1275, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1289 = reach / max(_1060.w, 0.001000000047497451305389404296875f);\n        float _1295 = clamp(1.0f - (_1289 * _1289), 0.0f, 1.0f);\n        float _1297;\n        if (front)\n        {\n            _1297 = _1295 * _1295;\n        }\n        else\n        {\n            _1297 = 0.0f;\n        }\n        atten = _1297;\n        bool _1308 = _1068 < 2.5f;\n        if ((_1068 > 1.5f) && _1308)\n        {\n            int param_22 = _1052 + 2;\n            float4 _1316 = fa_light_texel(param_22);\n            float _1326 = _1316.w;\n            int param_23 = _1052 + 3;\n            float4 _1331 = fa_light_texel(param_23);\n            float _1332 = _1331.x;\n            float cos_inner = _1332;\n            if (_1332 > 1.5f)\n            {\n                cos_inner = lerp(_1326, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1326, cos_inner, dot(-l, normalize(_1316.xyz)));\n        }\n        if (_1056 && (_1068 < 1.5f))\n        {\n            int param_24 = _1052 + 6;\n            float4 _1356 = fa_light_texel(param_24);\n            if (_1356.z > 0.5f)\n            {\n                float3 _1364 = -to_light;\n                int param_25 = _1052 + 4;\n                int param_26 = _1052 + 5;\n                float3 _1378 = fa_light_texel(param_25).xyz;\n                float3 _1382 = fa_light_texel(param_26).xyz;\n                float3 _1391 = float3(dot(_1364, _1378), dot(_1364, _1382), dot(_1364, cross(_1378, _1382)));\n                float3 param_27 = _1391;\n                int _1395 = fa_cube_face(param_27);\n                int param_28 = _1395;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1422 = float2(dot(_1391, cross(param_29, param_30)), dot(_1391, param_30)) / max(dot(_1391, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1426 = _1395 / 3;\n                float2 param_31 = _1356.xy + (float2(float(_1395 - (_1426 * 3)), float(_1426)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1422.x), 0.5f - (0.5f * _1422.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1052 + 7;\n            float4 _1456 = fa_light_texel(param_33);\n            if (_1456.z > 0.5f)\n            {\n                int param_34 = _1052 + 2;\n                int param_35 = _1052 + 4;\n                int param_36 = _1052 + 5;\n                float2 param_37 = _1456.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1056 && _1308)\n            {\n                int param_42 = _1052 + 6;\n                float4 _1503 = fa_light_texel(param_42);\n                int param_43 = _1052 + 7;\n                float4 _1508 = fa_light_texel(param_43);\n                bool _1511 = _1503.z > 0.5f;\n                bool _1518;\n                if (!_1511)\n                {\n                    _1518 = _1508.z > 0.5f;\n                }\n                else\n                {\n                    _1518 = _1511;\n                }\n                if (_1518)\n                {\n                    int param_44 = _1052 + 2;\n                    float4 _1525 = fa_light_texel(param_44);\n                    float3 _1529 = normalize(_1525.xyz);\n                    int param_45 = _1052 + 4;\n                    float4 _1534 = fa_light_texel(param_45);\n                    int param_46 = _1052 + 5;\n                    float4 _1539 = fa_light_texel(param_46);\n                    if (_1511)\n                    {\n                        float3 _1547 = -to_light;\n                        float _1554 = _1525.w;\n                        float _1570 = 0.5f / max(dot(_1547, _1529) * (sqrt(max(1.0f - (_1554 * _1554), 0.0f)) / max(_1554, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1503.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1547, _1534.xyz) * _1570), 0.5f - (dot(_1547, _1539.xyz) * _1570));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1508.z > 0.5f)\n                    {\n                        float2 param_49 = _1508.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1529;\n                        float3 param_52 = _1534.xyz;\n                        float3 param_53 = _1539.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _10717 = _1065.xyz * atten;\n    if (_1056)\n    {\n        _10717 *= fa_light_tint;\n    }\n    int _1639;\n    if (_1080)\n    {\n        _1639 = 0;\n    }\n    else\n    {\n        _1639 = ((_1068 > 1.5f) && (_1068 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _10728 = { l, _10717, atten, 1.0f, dist, _1639 };\n    return _10728;\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _6203 = n < 0;\n    bool _6210;\n    if (!_6203)\n    {\n        _6210 = n >= fa_light_count();\n    }\n    else\n    {\n        _6210 = _6203;\n    }\n    if (_6210)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _6218 = fa_cl_light(param);\n    int param_1 = _6218;\n    float _6222 = fa_baked_keep(param_1);\n    if (_6222 <= 0.0f)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _6218;\n    float3 param_3 = i.world_pos;\n    float3 param_4 = i.world_normal;\n    LightSample _6238 = fa_light_sample_n(param_2, param_3, param_4);\n    LightSample _10760 = { _6238.direction, _6238.color * _6222, _6238.attenuation * _6222, _6238.shadow, _6238._distance, _6238.type };\n    return _10760;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5026 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5033 = fa_screen_tex.Load(int3(_5026, 0));\n    bool _5036 = _5033.w > 0.5f;\n    bool _5046;\n    if (_5036)\n    {\n        _5046 = abs(d - _5033.x) <= tol;\n    }\n    else\n    {\n        _5046 = _5036;\n    }\n    if (_5046)\n    {\n        best = min(best, mod(floor(_5033.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5026;\n    }\n    return best;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3223 = int(face.y + 0.5f);\n    int _3234 = 32 >> _3223;\n    int _3237 = 32 >> ((want < _3223) ? _3223 : want);\n    int n = _3237;\n    float2 _3249 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3261 = int2(clamp(floor(_3249 * float(_3237)), 0.0f.xx, float(_3237 - 1).xx));\n    int2 page = _3261;\n    int _3279 = (((((_3234 * _3234) - (_3237 * _3237)) * 4) / 3) + (_3261.y * _3237)) + _3261.x;\n    int param = int(face.x + 0.5f) + (_3279 >> 2);\n    float4 _3289 = fa_light_texel(param);\n    int _3292 = _3279 & 3;\n    float _3296;\n    if (_3292 == 0)\n    {\n        _3296 = _3289.x;\n    }\n    else\n    {\n        float _3304;\n        if (_3292 == 1)\n        {\n            _3304 = _3289.y;\n        }\n        else\n        {\n            float _3312;\n            if (_3292 == 2)\n            {\n                _3312 = _3289.z;\n            }\n            else\n            {\n                _3312 = _3289.w;\n            }\n            _3304 = _3312;\n        }\n        _3296 = _3304;\n    }\n    if (_3296 < 0.5f)\n    {\n        return -1;\n    }\n    int _3331 = int(_3296 + 0.5f);\n    int _3335 = (_3331 >> 14) & 15;\n    int _3337 = 32 >> _3335;\n    n = _3337;\n    float _3340 = float(_3337);\n    page = int2(clamp(floor(_3249 * _3340), 0.0f.xx, float(_3337 - 1).xx));\n    int _3352 = (_3331 & 16383) - 1;\n    int _3357 = int(_2388_fa_vsm_az.w + 0.5f);\n    float _3368 = ((2.0f * face.z) * q.z) / (_3340 * 128.0f);\n    float _3373;\n    if (biases.y > 0.0f)\n    {\n        _3373 = biases.y;\n    }\n    else\n    {\n        _3373 = 1.5f * _3368;\n    }\n    float3 _3387 = q + (dq * _3373);\n    float _3395 = _3387.z;\n    int _3415 = _3352 / _3357;\n    float2 _3425 = float2(float(_3352 - (_3415 * _3357)), float(_3415)) * 136.0f;\n    uv = ((_3425 + 4.0f.xx) + clamp(((((_3387.xy / ((2.0f * face.z) * max(_3395, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2388_fa_vsm_atlas.xy;\n    rect = float4((_3425 + 0.5f.xx) / _2388_fa_vsm_atlas.xy, (_3425 + 135.5f.xx) / _2388_fa_vsm_atlas.xy);\n    float _3455;\n    if (biases.x > 0.0f)\n    {\n        _3455 = biases.x;\n    }\n    else\n    {\n        _3455 = 1.5f * _3368;\n    }\n    z = float4(_3395 - (_3455 * (1.0f + (0.5f * biases.z))), _3368, (_3368 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3331 >> 18);\n    return _3335;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2435 = fa_shadow_depth(param, param_1);\n    float _2439;\n    if (conv.x < 0.5f)\n    {\n        _2439 = _2435;\n    }\n    else\n    {\n        _2439 = (conv.y * conv.z) / (conv.z - (_2435 * (conv.z - conv.y)));\n    }\n    return _2439;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2337;\n    if (gl_FragCoord.x >= _593_fa_stereo_px.x)\n    {\n        _2337 = _593_fa_stereo_px.x;\n    }\n    else\n    {\n        _2337 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2337, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2485 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2491 = float2(cos(_2485), sin(_2485));\n    float2 dir = _2491;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2500;\n        if (k < 0.0f)\n        {\n            _2500 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2500 = k;\n        }\n        float _2523 = clamp((_2500 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2541 = sqrt((float(i) + 0.5f) * 0.0625f) * _2523;\n            float2 param_3 = uv + (dir * (_2388_fa_shadow_bias.zw * _2541));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2555 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2555 < (zr - (_2541 * plane)))\n            {\n                sum += _2555;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2583 = sum / cnt;\n        float _2593;\n        if (k < 0.0f)\n        {\n            _2593 = (-k) / max(_2583, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2593 = k;\n        }\n        fa_shadow_want = ((max(zr - _2583, 0.0f) * unit) * _2593) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2491;\n    }\n    float lit = 0.0f;\n    int _2627 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2627; i_1++)\n    {\n        float _2646 = sqrt((float(i_1) + 0.5f) / float(_2627)) * radius;\n        float2 param_7 = uv + (dir * (_2388_fa_shadow_bias.zw * _2646));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2646 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2627);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3489 = _593_fa_pbr.z < 0.5f;\n    bool _3496;\n    if (!_3489)\n    {\n        _3496 = _2388_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3496 = _3489;\n    }\n    if (_3496)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2388_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3509 = fa_light_texel(param);\n    float _3510 = _3509.x;\n    if (_3510 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3519 = int(_3510 + 0.5f);\n    int param_1 = _3519;\n    float4 _3523 = fa_light_texel(param_1);\n    int param_2 = _3519 + 1;\n    float4 _3528 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3531 = _3523.y;\n    if (_3531 > 0.0f)\n    {\n        float _3548 = 1.0f - smoothstep(0.75f * _3531, _3531, length(world - _2388_fa_shadow_eye.xyz));\n        fade = _3548;\n        if (_3548 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3556 = _3523.x;\n    bool _3557 = _3556 > 2.5f;\n    int face = 0;\n    bool _3561 = _3556 > 3.5f;\n    bool _3573;\n    if (!_3561)\n    {\n        bool _3566 = !_3557;\n        bool _3572;\n        if (_3566)\n        {\n            _3572 = _3556 > 1.5f;\n        }\n        else\n        {\n            _3572 = _3566;\n        }\n        _3573 = _3572;\n    }\n    else\n    {\n        _3573 = _3561;\n    }\n    if (_3573)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3587 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3593 = sqrt(1.0f - (_3587 * _3587));\n    int _3598 = int(_3523.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3557)\n    {\n        int param_4 = _3519 + 2;\n        float4 _3617 = fa_light_texel(param_4);\n        int param_5 = (_3519 + 3) + face;\n        float4 _3624 = fa_light_texel(param_5);\n        if (_3624.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3635 = world - lpos;\n        float3 axis;\n        if (_3561)\n        {\n            int param_6 = face;\n            float3 param_7 = _3635;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3593;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3519 + 4;\n            float3 _3665 = fa_light_texel(param_12).xyz;\n            int param_13 = _3519 + 5;\n            float3 _3671 = fa_light_texel(param_13).xyz;\n            int param_14 = _3519 + 6;\n            float3 _3677 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3635, _3665), dot(_3635, _3671), dot(_3635, _3677));\n            float3 _3697 = float3(dot(n, _3665), dot(n, _3671), dot(n, _3677));\n            axis = _3697;\n            dq = _3697 * _3593;\n        }\n        planes = _3617.xy;\n        bool _3707 = q.z < _3617.x;\n        bool _3716;\n        if (!_3707)\n        {\n            _3716 = q.z > planes.y;\n        }\n        else\n        {\n            _3716 = _3707;\n        }\n        bool _3729;\n        if (!_3716)\n        {\n            _3729 = abs(q.x) > (_3617.w * q.z);\n        }\n        else\n        {\n            _3729 = _3716;\n        }\n        bool _3742;\n        if (!_3729)\n        {\n            _3742 = abs(q.y) > (_3617.w * q.z);\n        }\n        else\n        {\n            _3742 = _3729;\n        }\n        if (_3742)\n        {\n            return 1.0f;\n        }\n        float _3749 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3528.xy, min(sqrt(1.0f - (_3749 * _3749)) / max(abs(dot(n, _3635)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3624.xy, _3617.w, 0.0f);\n        int _3822 = clamp(int(floor(log2(max(max((_2388_fa_vsm_sel.x * dot(world - _2388_fa_shadow_eye.xyz, _2388_fa_shadow_fwd.xyz)) + _2388_fa_vsm_sel.y, 0.0f) / max(_3617.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3528.z)), int(_3624.z + 0.5f), 5);\n        own = _3822;\n        bool _3827 = (_3598 == 2) && (_3822 < 5);\n        wide = _3827;\n        tries = _3827 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3836 = (_3519 + 2) + (face * 6);\n        int param_15 = _3836;\n        int param_16 = _3836 + 1;\n        int param_17 = _3836 + 3;\n        float4 _3850 = fa_light_texel(param_17);\n        int param_18 = _3836 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3836 + 5;\n        float4 _3859 = fa_light_texel(param_19);\n        float _3871 = _3859.x * max(dot(_3850, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3888 = clamp(dot(n, _3850.xyz), -1.0f, 1.0f);\n        float _3907 = min(sqrt(1.0f - (_3888 * _3888)) / max(abs(dot(n, world - lpos)) / max(dot(_3850, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3910 = _3528.y;\n        float _3912;\n        if (_3910 > 0.0f)\n        {\n            _3912 = _3910;\n        }\n        else\n        {\n            _3912 = 1.5f * _3871;\n        }\n        float4 _3932 = float4(world + (n * (_3912 * _3593)), 1.0f);\n        float _3936 = dot(_3850, _3932);\n        if (_3936 < _3859.y)\n        {\n            return 1.0f;\n        }\n        float2 _3953 = float2(dot(fa_light_texel(param_15), _3932), dot(fa_light_texel(param_16), _3932)) / _3936.xx;\n        uv = _3953;\n        bool _3958 = _3953.x < rect.x;\n        bool _3967;\n        if (!_3958)\n        {\n            _3967 = uv.x > rect.z;\n        }\n        else\n        {\n            _3967 = _3958;\n        }\n        bool _3976;\n        if (!_3967)\n        {\n            _3976 = uv.y < rect.y;\n        }\n        else\n        {\n            _3976 = _3967;\n        }\n        bool _3985;\n        if (!_3976)\n        {\n            _3985 = uv.y > rect.w;\n        }\n        else\n        {\n            _3985 = _3976;\n        }\n        if (_3985)\n        {\n            return 1.0f;\n        }\n        float _3991 = _3528.x;\n        float _3993;\n        if (_3991 > 0.0f)\n        {\n            _3993 = _3991;\n        }\n        else\n        {\n            _3993 = 1.5f * _3871;\n        }\n        z = float4(_3936 - (_3993 * (1.0f + (0.5f * _3907))), _3871, (_3871 * min(_3907, 3.0f)) * 0.5f, 0.0f);\n        planes = _3859.yz;\n    }\n    float s = -1.0f;\n    int _4033;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4065;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3557)\n        {\n            if (wide)\n            {\n                _4033 = min((own + 2), 5);\n            }\n            else\n            {\n                _4033 = own;\n            }\n            int param_20 = _4033;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4054 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4054;\n            if (_4054 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4065 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4065 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3598;\n        float param_37 = _3523.w;\n        float param_38 = _4065;\n        float _4108 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4108 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4108;\n        if (_3557)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4128;\n    if (s < 0.0f)\n    {\n        _4128 = 1.0f;\n    }\n    else\n    {\n        _4128 = lerp(1.0f, s, fade);\n    }\n    return _4128;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5066 = _593_fa_ct_b.w > 0.5f;\n    bool _5072;\n    if (_5066)\n    {\n        _5072 = _593_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5072 = _5066;\n    }\n    bool _5078;\n    if (_5072)\n    {\n        _5078 = _2388_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5078 = _5072;\n    }\n    if (_5078)\n    {\n        int param = (int(_2388_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5090 = fa_light_texel(param);\n        float _5091 = _5090.z;\n        if (_5091 > 0.5f)\n        {\n            traced = true;\n            float _5104 = dot(_593_fa_ct_fwd.xyz, world) + _593_fa_ct_fwd.w;\n            float _5109 = fa_rt_slope;\n            float _5110 = ((0.00200000009499490261077880859375f * _5104) + 0.00999999977648258209228515625f) + _5109;\n            float4 _5116 = float4(world, 1.0f);\n            float _5121 = dot(_593_fa_ct_vpw, _5116);\n            if (_5121 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5138 = float2(dot(_593_fa_ct_vpx, _5116), dot(_593_fa_ct_vpy, _5116)) / _5121.xx;\n                float _5143 = (_5138.x * 0.5f) + 0.5f;\n                float _5147;\n                if (_593_fa_ct_a.y > 0.5f)\n                {\n                    _5147 = (_5138.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5147 = 0.5f - (_5138.y * 0.5f);\n                }\n                bool _5163 = _5143 >= 0.0f;\n                bool _5169;\n                if (_5163)\n                {\n                    _5169 = _5143 < 1.0f;\n                }\n                else\n                {\n                    _5169 = _5163;\n                }\n                bool _5175;\n                if (_5169)\n                {\n                    _5175 = _5147 >= 0.0f;\n                }\n                else\n                {\n                    _5175 = _5169;\n                }\n                bool _5181;\n                if (_5175)\n                {\n                    _5181 = _5147 < 1.0f;\n                }\n                else\n                {\n                    _5181 = _5175;\n                }\n                if (_5181)\n                {\n                    int2 _5188 = int2(_593_fa_ct_a.zw);\n                    int2 _5199 = clamp(int2(float2(_5143, _5147) * _593_fa_ct_a.zw), int2(0, 0), _5188 - int2(1, 1));\n                    bool _5202 = _5091 < 1.5f;\n                    float _5203;\n                    if (_5202)\n                    {\n                        _5203 = 1.0f;\n                    }\n                    else\n                    {\n                        _5203 = (_5091 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5217 = fa_screen_tex.Load(int3(_5199, 0));\n                    bool _5220 = _5217.w > 0.5f;\n                    bool _5230;\n                    if (_5220)\n                    {\n                        _5230 = abs(_5104 - _5217.x) <= _5110;\n                    }\n                    else\n                    {\n                        _5230 = _5220;\n                    }\n                    if (_5230)\n                    {\n                        best = mod(floor(_5217.z / _5203), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5199;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5199 + int2(-1, -1);\n                        int2 param_2 = _5188;\n                        float param_3 = _5104;\n                        float param_4 = _5110;\n                        float param_5 = _5203;\n                        float param_6 = best;\n                        float _5255 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5255;\n                        int2 param_7 = _5199 + int2(0, -1);\n                        int2 param_8 = _5188;\n                        float param_9 = _5104;\n                        float param_10 = _5110;\n                        float param_11 = _5203;\n                        float param_12 = _5255;\n                        float _5270 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5270;\n                        int2 param_13 = _5199 + int2(1, -1);\n                        int2 param_14 = _5188;\n                        float param_15 = _5104;\n                        float param_16 = _5110;\n                        float param_17 = _5203;\n                        float param_18 = _5270;\n                        float _5285 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5285;\n                        int2 param_19 = _5199 + int2(-1, 0);\n                        int2 param_20 = _5188;\n                        float param_21 = _5104;\n                        float param_22 = _5110;\n                        float param_23 = _5203;\n                        float param_24 = _5285;\n                        float _5300 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5300;\n                        int2 param_25 = _5199 + int2(1, 0);\n                        int2 param_26 = _5188;\n                        float param_27 = _5104;\n                        float param_28 = _5110;\n                        float param_29 = _5203;\n                        float param_30 = _5300;\n                        float _5315 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5315;\n                        int2 param_31 = _5199 + int2(-1, 1);\n                        int2 param_32 = _5188;\n                        float param_33 = _5104;\n                        float param_34 = _5110;\n                        float param_35 = _5203;\n                        float param_36 = _5315;\n                        float _5330 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5330;\n                        int2 param_37 = _5199 + int2(0, 1);\n                        int2 param_38 = _5188;\n                        float param_39 = _5104;\n                        float param_40 = _5110;\n                        float param_41 = _5203;\n                        float param_42 = _5330;\n                        float _5345 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5345;\n                        int2 param_43 = _5199 + int2(1, 1);\n                        int2 param_44 = _5188;\n                        float param_45 = _5104;\n                        float param_46 = _5110;\n                        float param_47 = _5203;\n                        float param_48 = _5345;\n                        float _5360 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5360;\n                    }\n                    if ((_593_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _5379 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_5188.x, 0), 0));\n                        float _5383;\n                        if (_5202)\n                        {\n                            _5383 = _5379.y;\n                        }\n                        else\n                        {\n                            float _5391;\n                            if (_5091 < 2.5f)\n                            {\n                                _5391 = _5379.z;\n                            }\n                            else\n                            {\n                                _5391 = _5379.w;\n                            }\n                            _5383 = _5391;\n                        }\n                        if (_5383 < 16777214.0f)\n                        {\n                            float param_49 = _5383;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5410 = !traced;\n    bool _5417;\n    if (!_5410)\n    {\n        _5417 = _593_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5417 = _5410;\n    }\n    if (_5417)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5430 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5430;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2376;\n    if (i == 0)\n    {\n        _2376 = _2388_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2394;\n        if (i == 1)\n        {\n            _2394 = _2388_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2402;\n            if (i == 2)\n            {\n                _2402 = _2388_fa_shadow_split.z;\n            }\n            else\n            {\n                _2402 = _2388_fa_shadow_split.w;\n            }\n            _2394 = _2402;\n        }\n        _2376 = _2394;\n    }\n    return _2376;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2692 = max(_2388_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2697 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2703 = sqrt(1.0f - (_2697 * _2697));\n    float _2711 = min(_2703 / max(_2697, 0.20000000298023223876953125f), 4.0f);\n    float _2716;\n    if (_2388_fa_shadow_bias.y > 0.0f)\n    {\n        _2716 = _2388_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2716 = 1.5f * _2388_fa_shadow_info[ci].x;\n    }\n    float4 _2741 = mul(float4(world + (n * (_2716 * _2703)), 1.0f), _2388_fa_shadow_mat[ci]);\n    rect = _2388_fa_shadow_rect[ci];\n    uv = _2741.xy;\n    z = 0.0f.xxxx;\n    float _2749 = _2741.x;\n    bool _2752 = _2749 < rect.x;\n    bool _2761;\n    if (!_2752)\n    {\n        _2761 = _2749 > rect.z;\n    }\n    else\n    {\n        _2761 = _2752;\n    }\n    bool _2770;\n    if (!_2761)\n    {\n        _2770 = _2741.y < rect.y;\n    }\n    else\n    {\n        _2770 = _2761;\n    }\n    bool _2779;\n    if (!_2770)\n    {\n        _2779 = _2741.y > rect.w;\n    }\n    else\n    {\n        _2779 = _2770;\n    }\n    bool _2786;\n    if (!_2779)\n    {\n        _2786 = _2741.z > 1.0f;\n    }\n    else\n    {\n        _2786 = _2779;\n    }\n    if (_2786)\n    {\n        return false;\n    }\n    float _2795;\n    if (_2388_fa_shadow_bias.x > 0.0f)\n    {\n        _2795 = _2388_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2795 = 1.5f * _2388_fa_shadow_info[ci].x;\n    }\n    z = float4(_2741.z - ((_2795 * (1.0f + (0.5f * _2711))) / _2692), _2388_fa_shadow_info[ci].x, _2692, ((_2388_fa_shadow_info[ci].x * min(_2711, 3.0f)) * 0.5f) / _2692);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2388_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2845 = fa_vsm_texel(param);\n    int _2848 = entry & 3;\n    float _2851;\n    if (_2848 == 0)\n    {\n        _2851 = _2845.x;\n    }\n    else\n    {\n        float _2859;\n        if (_2848 == 1)\n        {\n            _2859 = _2845.y;\n        }\n        else\n        {\n            float _2867;\n            if (_2848 == 2)\n            {\n                _2867 = _2845.z;\n            }\n            else\n            {\n                _2867 = _2845.w;\n            }\n            _2859 = _2867;\n        }\n        _2851 = _2859;\n    }\n    return _2851;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2894 = 0.125f * exp2(float(level));\n    float _2900 = exp2(float(got - level));\n    float _2923 = _2894 * _2900;\n    return float4(_2388_fa_vsm_win[got].xy + (floor((page + floor(((_2388_fa_vsm_win[level].xy - _2388_fa_vsm_win[got].xy) / _2894.xx) + 0.5f.xx)) / _2900.xx) * _2923), _2923, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2942 = 0.125f * exp2(float(level));\n    float2 _2951 = floor((at - _2388_fa_vsm_win[level].xy) / _2942.xx);\n    float _2953 = _2951.x;\n    bool _2954 = _2953 < 0.0f;\n    bool _2961;\n    if (!_2954)\n    {\n        _2961 = _2951.y < 0.0f;\n    }\n    else\n    {\n        _2961 = _2954;\n    }\n    bool _2968;\n    if (!_2961)\n    {\n        _2968 = _2953 >= 64.0f;\n    }\n    else\n    {\n        _2968 = _2961;\n    }\n    bool _2975;\n    if (!_2968)\n    {\n        _2975 = _2951.y >= 64.0f;\n    }\n    else\n    {\n        _2975 = _2968;\n    }\n    if (_2975)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _2991 = (int2(_2388_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2951)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_2991.y * 64) + _2991.x;\n    float _3003 = fa_vsm_entry(param, param_1);\n    if (_3003 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3015 = (int(_3003 + 0.5f) >> 14) & 15;\n    if (_3015 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3015;\n        float2 param_4 = _2951;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3003);\n    }\n    return float4(_2388_fa_vsm_win[level].xy + (_2951 * _2942), _2942, _3003);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3052 = int(found.w + 0.5f);\n    int _3060 = (_3052 & 16383) - 1;\n    int _3066 = int(_2388_fa_vsm_az.w + 0.5f);\n    float _3070 = found.z * 0.0078125f;\n    float _3075;\n    if (_2388_fa_shadow_bias.y > 0.0f)\n    {\n        _3075 = _2388_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3075 = found.z * 0.01171875f;\n    }\n    float _3088 = _3075 * b.z;\n    int _3114 = _3060 / _3066;\n    float2 _3125 = float2(float(_3060 - (_3114 * _3066)), float(_3114)) * 136.0f;\n    uv = ((_3125 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3088)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2388_fa_vsm_atlas.xy;\n    rect = float4((_3125 + 0.5f.xx) / _2388_fa_vsm_atlas.xy, (_3125 + 135.5f.xx) / _2388_fa_vsm_atlas.xy);\n    float _3159 = max(_2388_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3164;\n    if (_2388_fa_shadow_bias.x > 0.0f)\n    {\n        _3164 = _2388_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3164 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3088)) - _2388_fa_vsm_ax.w) * _2388_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3164 * (1.0f + (0.5f * b.w))) / _3159), _3070, _3159, ((_3070 * min(b.w, 3.0f)) * 0.5f) / _3159);\n    fa_vsm_fresh = float(_3052 >> 18);\n    return (_3052 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_593_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4148 = int(_2388_fa_shadow_cfg.x + 0.5f);\n    if (_4148 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4157 = _2388_fa_shadow_lcfg.y > 0.5f;\n    float _4167 = dot(world - _2388_fa_shadow_eye.xyz, _2388_fa_shadow_fwd.xyz);\n    float _4170;\n    if (_4157)\n    {\n        _4170 = _2388_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4148 - 1;\n        _4170 = fa_shadow_split_at(param);\n    }\n    if (_4167 > _4170)\n    {\n        return 1.0f;\n    }\n    int _4192 = int(_2388_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4157)\n    {\n        int _4209 = int(_2388_fa_vsm_sel.w + 0.5f);\n        float _4224 = log2(max(((_2388_fa_vsm_sel.x * _4167) + _2388_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2388_fa_vsm_sel.z;\n        int _4229 = clamp(int(floor(_4224)), 0, _4209);\n        own = _4229;\n        if (((_2388_fa_shadow_cfg.y > 0.0f) && (_4224 > 0.0f)) && (_4229 < _4209))\n        {\n            t = clamp((frac(_4224) - (1.0f - _2388_fa_shadow_cfg.y)) / _2388_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4254 = (_4192 == 2) && (own < _4209);\n        wide = _4254;\n        int _4256;\n        if (_4254)\n        {\n            _4256 = min((own + 2), _4209);\n        }\n        else\n        {\n            _4256 = own;\n        }\n        m = _4256;\n        end = _4209 + 1;\n        tries = _4209 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4272 = _4148 > 1;\n        bool _4279;\n        if (_4272)\n        {\n            _4279 = _4167 > _2388_fa_shadow_split.x;\n        }\n        else\n        {\n            _4279 = _4272;\n        }\n        if (_4279)\n        {\n            m = 1;\n        }\n        bool _4283 = _4148 > 2;\n        bool _4290;\n        if (_4283)\n        {\n            _4290 = _4167 > _2388_fa_shadow_split.y;\n        }\n        else\n        {\n            _4290 = _4283;\n        }\n        if (_4290)\n        {\n            m = 2;\n        }\n        bool _4294 = _4148 > 3;\n        bool _4301;\n        if (_4294)\n        {\n            _4301 = _4167 > _2388_fa_shadow_split.z;\n        }\n        else\n        {\n            _4301 = _4294;\n        }\n        if (_4301)\n        {\n            m = 3;\n        }\n        int _4305 = min(_4148, 4);\n        end = _4305;\n        tries = _4305;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4157)\n    {\n        pa = float4(dot(world, _2388_fa_vsm_ax.xyz), dot(world, _2388_fa_vsm_ay.xyz), dot(n, _2388_fa_vsm_ax.xyz), dot(n, _2388_fa_vsm_ay.xyz));\n        float _4341 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4347 = sqrt(1.0f - (_4341 * _4341));\n        pb = float4(dot(world, _2388_fa_vsm_az.xyz), dot(n, _2388_fa_vsm_az.xyz), _4347, min(_4347 / max(_4341, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4440;\n    int _4511;\n    float _4539;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4157)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4394 = fa_vsm_page_at(param_1, param_2);\n            float _4396 = _4394.w;\n            bool _4397 = _4396 >= 0.0f;\n            has = _4397;\n            none = (_4396 > (-1.5f)) && (!_4397);\n            if (_4397)\n            {\n                float4 param_3 = _4394;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4417 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4417;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4433 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4433;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4440 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4440 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4192;\n            float param_25 = _2388_fa_shadow_cfg.w;\n            float param_26 = _4440;\n            float _4482 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4482;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4511 = end;\n            }\n            else\n            {\n                _4511 = m + 1;\n            }\n            m = _4511;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4157)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2388_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4539 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4539 = _2388_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4558 = _2388_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4539, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4167 - (fa_shadow_split_at(param_29) - _4558)) / _4558, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4157)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4157)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4607 = max(_2388_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2388_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4167 - (_2388_fa_shadow_split.x - _4607)) / _4607, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4628;\n        if ((found + 1) < _4148)\n        {\n            _4628 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4628 = 1.0f;\n        }\n        s = lerp(s, _4628, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _4817 = _593_fa_ct_b.y > 0.5f;\n    bool _4823;\n    if (_4817)\n    {\n        _4823 = _593_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4823 = _4817;\n    }\n    if (_4823)\n    {\n        float _4837 = dot(_593_fa_ct_fwd.xyz, fa_world_pos) + _593_fa_ct_fwd.w;\n        float4 _4845 = float4(fa_world_pos, 1.0f);\n        float _4851 = dot(_593_fa_ct_vpw, _4845);\n        if (_4851 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4870 = float2(dot(_593_fa_ct_vpx, _4845), dot(_593_fa_ct_vpy, _4845)) / _4851.xx;\n            float _4875 = (_4870.x * 0.5f) + 0.5f;\n            float _4879;\n            if (_593_fa_ct_a.y > 0.5f)\n            {\n                _4879 = (_4870.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4879 = 0.5f - (_4870.y * 0.5f);\n            }\n            bool _4895 = _4875 >= 0.0f;\n            bool _4901;\n            if (_4895)\n            {\n                _4901 = _4875 < 1.0f;\n            }\n            else\n            {\n                _4901 = _4895;\n            }\n            bool _4907;\n            if (_4901)\n            {\n                _4907 = _4879 >= 0.0f;\n            }\n            else\n            {\n                _4907 = _4901;\n            }\n            bool _4913;\n            if (_4907)\n            {\n                _4913 = _4879 < 1.0f;\n            }\n            else\n            {\n                _4913 = _4907;\n            }\n            if (_4913)\n            {\n                int2 _4929 = clamp(int2(float2(_4875, _4879) * _593_fa_ct_a.zw), int2(0, 0), int2(_593_fa_ct_a.zw) - int2(1, 1));\n                float4 _4937 = fa_screen_tex.Load(int3(_4929, 0));\n                bool _4940 = _4937.w > 0.5f;\n                bool _4956;\n                if (_4940)\n                {\n                    _4956 = abs(_4837 - _4937.x) <= (((0.00200000009499490261077880859375f * _4837) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4956 = _4940;\n                }\n                if (_4956)\n                {\n                    rt_hit = true;\n                    rt_vis = _4937.y;\n                    if (_593_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _4976 = fa_screen_tex.Load(int3(_4929 + int2(int(_593_fa_ct_a.z), 0), 0));\n                        float _4977 = _4976.x;\n                        if (_4977 < 16777214.0f)\n                        {\n                            float param = _4977;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _4990 = _593_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _4990)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5003 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5003;\n    }\n    if (rt_hit)\n    {\n        float _5008;\n        if (_4990)\n        {\n            _5008 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5008 = rt_vis;\n        }\n        return _5008;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _5802 = _593_fa_ct_a.x < 0.5f;\n    bool _5809;\n    if (!_5802)\n    {\n        _5809 = _2388_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _5809 = _5802;\n    }\n    if (_5809)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2388_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _5822 = fa_light_texel(param);\n    float _5823 = _5822.y;\n    float len = _5823;\n    if (_5823 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _5833 = _593_fa_stereo_px.x > 0.0f;\n    bool _5841;\n    if (_5833)\n    {\n        _5841 = gl_FragCoord.x >= _593_fa_stereo_px.x;\n    }\n    else\n    {\n        _5841 = _5833;\n    }\n    float4 _5842;\n    if (_5841)\n    {\n        _5842 = _593_fa_camera_pos_r;\n    }\n    else\n    {\n        _5842 = _593_fa_camera_pos;\n    }\n    float _5853 = length(world - _5842.xyz);\n    float _5862 = 1.0f - smoothstep(0.5f * _593_fa_ct_b.x, _593_fa_ct_b.x, _5853);\n    if (_5862 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _5868 = len;\n    float _5871 = min(_5868, 0.89999997615814208984375f * dist);\n    len = _5871;\n    float _5877 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _5853);\n    float _5882 = _5877 + (0.5f * _5871);\n    float3 _5888 = world + (gn * _5877);\n    float _5890 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _5951;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5905 = (float(k) + _5890) * 0.083333335816860198974609375f;\n        float3 _5913 = _5888 + (l * (_5905 * len));\n        float4 _5919 = float4(_5913, 1.0f);\n        float _5924 = dot(_593_fa_ct_vpw, _5919);\n        if (_5924 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _5942 = float2(dot(_593_fa_ct_vpx, _5919), dot(_593_fa_ct_vpy, _5919)) / _5924.xx;\n        float _5946 = _5942.x * 0.5f;\n        float _5947 = _5946 + 0.5f;\n        if (_593_fa_ct_a.y > 0.5f)\n        {\n            _5951 = (_5942.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _5951 = 0.5f - (_5942.y * 0.5f);\n        }\n        bool _5967 = _5947 < 0.0f;\n        bool _5974;\n        if (!_5967)\n        {\n            _5974 = _5947 >= 1.0f;\n        }\n        else\n        {\n            _5974 = _5967;\n        }\n        bool _5981;\n        if (!_5974)\n        {\n            _5981 = _5951 < 0.0f;\n        }\n        else\n        {\n            _5981 = _5974;\n        }\n        bool _5988;\n        if (!_5981)\n        {\n            _5988 = _5951 >= 1.0f;\n        }\n        else\n        {\n            _5988 = _5981;\n        }\n        if (_5988)\n        {\n            break;\n        }\n        float4 _6012 = fa_screen_tex.Load(int3(clamp(int2(float2(_5947, _5951) * _593_fa_ct_a.zw), int2(0, 0), int2(_593_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6012.w < 0.5f)\n        {\n            continue;\n        }\n        float _6030 = (dot(_593_fa_ct_fwd.xyz, _5913) + _593_fa_ct_fwd.w) - _6012.x;\n        if ((_6030 > _5877) && (_6030 < _5882))\n        {\n            occ = max(occ, (1.0f - (_5905 * _5905)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_5947, 0.5f - _5946), min(_5951, 1.0f - _5951))));\n        }\n    }\n    return 1.0f - (occ * _5862);\n}\n\nfloat fa_light_shadow(int n, SurfaceInput i)\n{\n    bool _6253 = n < 0;\n    bool _6260;\n    if (!_6253)\n    {\n        _6260 = n >= fa_light_count();\n    }\n    else\n    {\n        _6260 = _6253;\n    }\n    if (_6260)\n    {\n        return 1.0f;\n    }\n    int param = n;\n    int _6267 = fa_cl_light(param);\n    float dist = 1000000000.0f;\n    float sh = 1.0f;\n    float3 l;\n    if ((n == 0) && (fa_cl_ndir >= 1))\n    {\n        int param_1 = 0;\n        float3 _6282 = normalize(fa_light_texel(param_1).xyz);\n        l = _6282;\n        float3 param_2 = i.world_normal;\n        float3 param_3 = _6282;\n        float _6288 = fa_shadow_factor(param_2, param_3);\n        sh = _6288 * dot(fa_rt_tint, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f));\n    }\n    else\n    {\n        if (_6267 < fa_cl_ndir)\n        {\n            int param_4 = _6267;\n            int param_5 = fa_light_base(param_4);\n            l = normalize(fa_light_texel(param_5).xyz);\n        }\n        else\n        {\n            int param_6 = _6267;\n            int param_7 = fa_light_base(param_6);\n            float3 _6317 = fa_light_texel(param_7).xyz;\n            float3 _6322 = _6317 - i.world_pos;\n            float _6324 = length(_6322);\n            dist = _6324;\n            float3 _6329 = _6322 / max(_6324, 9.9999997473787516355514526367188e-05f).xxx;\n            l = _6329;\n            int param_8 = _6267;\n            float3 param_9 = _6317;\n            float3 param_10 = i.world_pos;\n            float3 param_11 = i.world_normal;\n            float3 param_12 = _6329;\n            float _6342 = fa_shadow_local_rt(param_8, param_9, param_10, param_11, param_12);\n            sh = _6342 * dot(fa_rt_tint, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f));\n        }\n    }\n    if (_593_fa_ct_a.x > 0.5f)\n    {\n        int param_13 = _6267;\n        float3 param_14 = i.world_pos;\n        float3 param_15 = i.world_normal;\n        float3 param_16 = l;\n        float param_17 = dist;\n        sh *= fa_contact_shadow(param_13, param_14, param_15, param_16, param_17);\n    }\n    return sh;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_593_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5536 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5536;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_593_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _5652 = (1.0f - _593_fa_rpa_tile.w) - _593_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _5657 = _593_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_5652 > 0.0005000000237487256526947021484375f)\n    {\n        if (_5657)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _593_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5652;\n            }\n        }\n        else\n        {\n            amb = _593_fa_ambient.xyz * _5652;\n        }\n    }\n    bool _5708 = _593_fa_rpa_tile.w > 0.0f;\n    if (_5708)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _593_fa_rpa_tile.xy;\n            float param_4 = _593_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _593_fa_rpa_tile.w);\n        }\n    }\n    bool _5739 = _593_fa_rpb_tile.w > 0.0f;\n    if (_5739)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _593_fa_rpb_tile.xy;\n            float param_7 = _593_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _593_fa_rpb_tile.w);\n        }\n    }\n    if ((_5657 || _5708) || _5739)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 lighting(SurfaceInput i, Surface s)\n{\n    float3 _6439 = normalize(s.normal);\n    float3 param = _6446_shadeColor.xyz;\n    float3 _6453 = toonShade;\n    float3 _6460 = (fa_param_color(param) * _6453) * lerp(1.0f.xxx, s.albedo, _6446_shadeFromBase.xxx);\n    float _6465 = clamp(_6446_shadingToony, 0.0f, 0.999000012874603271484375f);\n    float3 lit = 0.0f.xxx;\n    float3 direct = 0.0f.xxx;\n    int _6469 = fa_light_count();\n    float3 _6521;\n    for (int k = 0; k < _6469; k++)\n    {\n        int param_1 = k;\n        SurfaceInput param_2 = i;\n        LightSample _6484 = fa_light_unshadowed(param_1, param_2);\n        float _6500 = clamp((((dot(_6439, _6484.direction) + _6446_shadingShift) + 1.0f) - _6465) / (2.0f - (2.0f * _6465)), 0.0f, 1.0f);\n        float band = _6500;\n        if (_6500 > 0.0f)\n        {\n            int param_3 = k;\n            SurfaceInput param_4 = i;\n            float _6509 = fa_light_shadow(param_3, param_4);\n            band *= _6509;\n        }\n        direct += (_6484.color * band);\n        if (_6484.type == 0)\n        {\n            _6521 = lerp(_6460, s.albedo, band.xxx);\n        }\n        else\n        {\n            _6521 = s.albedo * band;\n        }\n        lit += (_6521 * _6484.color);\n    }\n    float3 param_5 = _6439;\n    float3 param_6 = float3(0.0f, 1.0f, 0.0f);\n    float3 param_7 = float3(0.0f, -1.0f, 0.0f);\n    float3 _6561 = lerp(fa_ambient_light(param_5), (fa_ambient_light(param_6) + fa_ambient_light(param_7)) * 0.5f, _6446_ambientFlat.xxx) * s.occlusion;\n    float3 param_8 = _6446_matcapColor.xyz;\n    float3 param_9 = _6446_rimColor.xyz;\n    return (lit + (_6561 * s.albedo)) + (((fa_param_color(param_8) * toonMatcap) + (fa_param_color(param_9) * pow(clamp((1.0f - dot(_6439, i.view_dir)) + _6446_rimLift, 0.0f, 1.0f), max(_6446_rimPower, 0.001000000047497451305389404296875f)))) * (toonRim * lerp(1.0f.xxx, direct + _6561, _6446_rimLighting.xxx)));\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2388_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2388_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4672 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4675;\n            if (_4672 == 0)\n            {\n                _4675 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4683;\n                if (_4672 == 1)\n                {\n                    _4683 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4691;\n                    if (_4672 == 2)\n                    {\n                        _4691 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4699;\n                        if (_4672 == 3)\n                        {\n                            _4699 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4708 = (_4672 == 4).xxx;\n                            _4699 = float3(_4708.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4708.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4708.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4691 = _4699;\n                    }\n                    _4683 = _4691;\n                }\n                _4675 = _4683;\n            }\n            paint = lerp(_4675, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4730 = int(_2388_fa_shadow_cfg.x + 0.5f);\n    float _4740 = dot(world - _2388_fa_shadow_eye.xyz, _2388_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4743 = _4730 > 0;\n    bool _4752;\n    if (_4743)\n    {\n        int param = _4730 - 1;\n        _4752 = _4740 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4752 = _4743;\n    }\n    if (_4752)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4756 = _4730 > 1;\n        bool _4763;\n        if (_4756)\n        {\n            _4763 = _4740 > _2388_fa_shadow_split.x;\n        }\n        else\n        {\n            _4763 = _4756;\n        }\n        if (_4763)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4767 = _4730 > 2;\n        bool _4774;\n        if (_4767)\n        {\n            _4774 = _4740 > _2388_fa_shadow_split.y;\n        }\n        else\n        {\n            _4774 = _4767;\n        }\n        if (_4774)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4778 = _4730 > 3;\n        bool _4785;\n        if (_4778)\n        {\n            _4785 = _4740 > _2388_fa_shadow_split.z;\n        }\n        else\n        {\n            _4785 = _4778;\n        }\n        if (_4785)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_593_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _9893 = int(fa_pv_info.x + 0.5f);\n    float3 _9897;\n    if (_9893 == 0)\n    {\n        _9897 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _9904;\n        if (_9893 == 1)\n        {\n            _9904 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _9914 = (_9893 == 2).xxx;\n            _9904 = float3(_9914.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _9914.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _9914.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _9897 = _9904;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _9897 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _7067 = int2(frag) & int2(3, 3);\n    int _7070 = _7067.x;\n    int _7073 = _7067.y;\n    int _7074 = _7073 & 1;\n    int _7087 = _7073 >> 1;\n    return (float((4 * ((2 * ((_7070 & 1) ^ _7074)) + _7074)) + ((2 * ((_7070 >> 1) ^ _7087)) + _7087)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _7109 = _593_fa_retro.z > 0.5f;\n    if (_7109)\n    {\n        float3 param = c;\n        float3 _7114 = fa_linear_to_srgb(param);\n        c = _7114;\n    }\n    float _7119 = exp2(_593_fa_retro.x) - 1.0f;\n    float _7124;\n    if (_593_fa_retro.y > 0.5f)\n    {\n        float _7134;\n        if (gl_FragCoord.x >= _593_fa_stereo_px.x)\n        {\n            _7134 = _593_fa_stereo_px.x;\n        }\n        else\n        {\n            _7134 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_7134, 0.0f);\n        _7124 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7124 = 0.5f;\n    }\n    c = floor((c * _7119) + _7124.xxx) / _7119.xxx;\n    if (_7109)\n    {\n        float3 param_2 = c;\n        float3 _7164 = fa_srgb_to_linear(param_2);\n        c = _7164;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _10500 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10500 = -_10500;\n    }\n    float2 param = fa_uv;\n    float2 _9970 = fa_retro_uv(param);\n    float4 _10503 = fa_vertex_color;\n    bool _9978 = fa_vertex_color.w < (-0.5f);\n    if (_9978)\n    {\n        _10503 = 1.0f.xxxx;\n    }\n    bool _9986 = _593_fa_stereo_px.x > 0.0f;\n    bool _9994;\n    if (_9986)\n    {\n        _9994 = gl_FragCoord.x >= _593_fa_stereo_px.x;\n    }\n    else\n    {\n        _9994 = _9986;\n    }\n    float4 _9995;\n    if (_9994)\n    {\n        _9995 = _593_fa_camera_pos_r;\n    }\n    else\n    {\n        _9995 = _593_fa_camera_pos;\n    }\n    float3 _10007 = normalize(_9995.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _10513 = { fa_world_pos, _10500, fa_world_tangent, _9970, _10503, _10007, gl_FrontFacing };\n    SurfaceInput param_2 = _10513;\n    Surface _10015 = fa_standard_surface(param_2);\n    float3 _10531 = _10015.albedo;\n    float _10532 = _10015.alpha;\n    float3 _10533 = _10015.normal;\n    float _10534 = _10015.metallic;\n    float _10535 = _10015.roughness;\n    float _10536 = _10015.occlusion;\n    float3 _10537 = _10015.emission;\n    float _10538 = _10015.clearcoat;\n    float _10539 = _10015.clearcoat_roughness;\n    float3 _10540 = _10015.sheen_color;\n    float _10541 = _10015.sheen_roughness;\n    float _10542 = _10015.anisotropy;\n    float _10543 = _10015.anisotropy_rotation;\n    float _10544 = _10015.specular;\n    float _10545 = _10015.ior;\n    float3 _10546 = _10015.specular_color;\n    float _10547 = _10015.transmission;\n    float _10548 = _10015.thickness;\n    float3 _10549 = _10015.attenuation_color;\n    float _10550 = _10015.attenuation_distance;\n    float _10551 = _10015.hair;\n    float _10552 = _10015.hair_shift;\n    float _10553 = _10015.hair_secondary_shift;\n    float3 _10554 = _10015.hair_secondary_color;\n    float _10555 = _10015.hair_wrap;\n    float2 _10556 = _10015.hair_flow;\n    SurfaceInput _10521 = { fa_world_pos, _10500, fa_world_tangent, _9970, _10503, _10007, gl_FrontFacing };\n    SurfaceInput param_3 = _10521;\n    Surface param_4 = _10015;\n    surface(param_3, param_4);\n    _10531 = param_4.albedo;\n    _10532 = param_4.alpha;\n    _10533 = param_4.normal;\n    _10534 = param_4.metallic;\n    _10535 = param_4.roughness;\n    _10536 = param_4.occlusion;\n    _10537 = param_4.emission;\n    _10538 = param_4.clearcoat;\n    _10539 = param_4.clearcoat_roughness;\n    _10540 = param_4.sheen_color;\n    _10541 = param_4.sheen_roughness;\n    _10542 = param_4.anisotropy;\n    _10543 = param_4.anisotropy_rotation;\n    _10544 = param_4.specular;\n    _10545 = param_4.ior;\n    _10546 = param_4.specular_color;\n    _10547 = param_4.transmission;\n    _10548 = param_4.thickness;\n    _10549 = param_4.attenuation_color;\n    _10550 = param_4.attenuation_distance;\n    _10551 = param_4.hair;\n    _10552 = param_4.hair_shift;\n    _10553 = param_4.hair_secondary_shift;\n    _10554 = param_4.hair_secondary_color;\n    _10555 = param_4.hair_wrap;\n    _10556 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _10500;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10531 = param_7;\n    _10533 = param_8;\n    if (_593_fa_emissive.w < 0.5f)\n    {\n        Surface _10662 = { _10531, _10532, _10533, _10534, _10535, _10536, _10537, _10538, _10539, _10540, _10541, _10542, _10543, _10544, _10545, _10546, _10547, _10548, _10549, _10550, _10551, _10552, _10553, _10554, _10555, _10556 };\n        Surface param_9 = _10662;\n        float3 param_10 = _10500;\n        fa_apply_weather(param_9, param_10);\n        _10531 = param_9.albedo;\n        _10532 = param_9.alpha;\n        _10533 = param_9.normal;\n        _10534 = param_9.metallic;\n        _10535 = param_9.roughness;\n        _10536 = param_9.occlusion;\n        _10537 = param_9.emission;\n        _10538 = param_9.clearcoat;\n        _10539 = param_9.clearcoat_roughness;\n        _10540 = param_9.sheen_color;\n        _10541 = param_9.sheen_roughness;\n        _10542 = param_9.anisotropy;\n        _10543 = param_9.anisotropy_rotation;\n        _10544 = param_9.specular;\n        _10545 = param_9.ior;\n        _10546 = param_9.specular_color;\n        _10547 = param_9.transmission;\n        _10548 = param_9.thickness;\n        _10549 = param_9.attenuation_color;\n        _10550 = param_9.attenuation_distance;\n        _10551 = param_9.hair;\n        _10552 = param_9.hair_shift;\n        _10553 = param_9.hair_secondary_shift;\n        _10554 = param_9.hair_secondary_color;\n        _10555 = param_9.hair_wrap;\n        _10556 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_9978)\n    {\n        float3 _10059;\n        if (_593_fa_retro.z > 0.5f)\n        {\n            float3 param_11 = fa_vertex_color.xyz;\n            float3 _10065 = fa_srgb_to_linear(param_11);\n            _10059 = _10065;\n        }\n        else\n        {\n            _10059 = fa_vertex_color.xyz;\n        }\n        result = _10059;\n    }\n    else\n    {\n        if (_593_fa_emissive.w > 0.5f)\n        {\n            result = _10531;\n        }\n        else\n        {\n            float3 _10084 = _10533;\n            float3 _10085 = normalize(_10084);\n            bool _10091 = _593_fa_pv.y > 0.5f;\n            bool _10097;\n            if (_10091)\n            {\n                _10097 = fa_lm.z <= 0.5f;\n            }\n            else\n            {\n                _10097 = _10091;\n            }\n            if (_10097)\n            {\n                float3 param_12 = _10085;\n                float3 param_13 = _10007;\n                fa_pv_apply(param_12, param_13);\n            }\n            _10533 = _10085;\n            SurfaceInput _10529 = { fa_world_pos, _10500, fa_world_tangent, _9970, _10503, _10007, gl_FrontFacing };\n            SurfaceInput param_14 = _10529;\n            Surface _10715 = { _10531, _10532, _10085, _10534, _10535, _10536, _10537, _10538, _10539, _10540, _10541, _10542, _10543, _10544, _10545, _10546, _10547, _10548, _10549, _10550, _10551, _10552, _10553, _10554, _10555, _10556 };\n            Surface param_15 = _10715;\n            float3 _10112 = lighting(param_14, param_15);\n            result = _10112;\n        }\n    }\n    if (!_9978)\n    {\n        result += _10537;\n    }\n    float3 param_16 = result;\n    float3 param_17 = fa_world_pos;\n    float3 _10127 = fa_shadow_debug(param_16, param_17);\n    result = _10127;\n    float3 param_18 = _10127;\n    result = fa_pv_debug(param_18);\n    bool _10133 = _593_fa_fog.w > 0.0f;\n    bool _10140;\n    if (!_10133)\n    {\n        _10140 = _593_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _10140 = _10133;\n    }\n    if (_10140)\n    {\n        bool _10156;\n        if (_9986)\n        {\n            _10156 = gl_FragCoord.x >= _593_fa_stereo_px.x;\n        }\n        else\n        {\n            _10156 = _9986;\n        }\n        float4 _10157;\n        if (_10156)\n        {\n            _10157 = _593_fa_camera_pos_r;\n        }\n        else\n        {\n            _10157 = _593_fa_camera_pos;\n        }\n        float3 _10167 = fa_world_pos - _10157.xyz;\n        float _10173 = dot(_10167, _593_fa_fog_c.xyz);\n        bool _10177 = _593_fa_fog_c.w > 0.5f;\n        float _10178;\n        if (_10177)\n        {\n            _10178 = _10173;\n        }\n        else\n        {\n            _10178 = length(_10167);\n        }\n        float _10190 = _10178 - _593_fa_fog_b.x;\n        if (_10190 > 0.0f)\n        {\n            float _10199 = _593_fa_fog.w * _10190;\n            float tau = _10199 * _10199;\n            if (_593_fa_fog_b.y > 0.0f)\n            {\n                float _10215;\n                if (_10177)\n                {\n                    _10215 = fa_world_pos.y - (_593_fa_fog_c.y * _10173);\n                }\n                else\n                {\n                    bool _10235;\n                    if (_9986)\n                    {\n                        _10235 = gl_FragCoord.x >= _593_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _10235 = _9986;\n                    }\n                    float4 _10236;\n                    if (_10235)\n                    {\n                        _10236 = _593_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _10236 = _593_fa_camera_pos;\n                    }\n                    _10215 = _10236.y;\n                }\n                float _10255 = lerp(_10215, fa_world_pos.y, clamp(_593_fa_fog_b.x / _10178, 0.0f, 1.0f));\n                float _10259 = fa_world_pos.y - _10255;\n                float _10264 = _10255 - _593_fa_fog_b.z;\n                float _10269 = fa_world_pos.y - _593_fa_fog_b.z;\n                bool _10272 = _10264 <= 0.0f;\n                bool _10273 = !_10272;\n                bool _10279;\n                if (_10273)\n                {\n                    _10279 = _593_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10279 = _10272;\n                }\n                float _10280;\n                if (_10279)\n                {\n                    _10280 = _593_fa_fog_b.y;\n                }\n                else\n                {\n                    _10280 = _593_fa_fog_b.y * exp(-min(_593_fa_fog_b.w * _10264, 80.0f));\n                }\n                bool _10307;\n                if (_10273)\n                {\n                    _10307 = _593_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10307 = _10272;\n                }\n                float _10308;\n                if (_10307)\n                {\n                    _10308 = _593_fa_fog_b.y * _10264;\n                }\n                else\n                {\n                    _10308 = (_593_fa_fog_b.y * (1.0f - exp(-min(_593_fa_fog_b.w * _10264, 80.0f)))) / _593_fa_fog_b.w;\n                }\n                bool _10333 = _10269 <= 0.0f;\n                bool _10340;\n                if (!_10333)\n                {\n                    _10340 = _593_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10340 = _10333;\n                }\n                float _10341;\n                if (_10340)\n                {\n                    _10341 = _593_fa_fog_b.y * _10269;\n                }\n                else\n                {\n                    _10341 = (_593_fa_fog_b.y * (1.0f - exp(-min(_593_fa_fog_b.w * _10269, 80.0f)))) / _593_fa_fog_b.w;\n                }\n                float _10368;\n                if (abs(_10259) < 0.001000000047497451305389404296875f)\n                {\n                    _10368 = _10280;\n                }\n                else\n                {\n                    _10368 = (_10341 - _10308) / _10259;\n                }\n                tau += (_10190 * max(_10368, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_593_fa_retro.w > 0.5f)\n            {\n                f = clamp((_10178 - _593_fa_retro_b.x) / max(_593_fa_retro_b.y - _593_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _593_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_593_fa_retro.x > 0.0f)\n    {\n        float3 param_19 = result;\n        float3 _10438 = fa_retro_depth(param_19);\n        result = _10438;\n    }\n    fa_frag_color = float4(result, _10532);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_593",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2388",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6446",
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
      }
    },
    "mesh_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _103_fa_view_proj : packoffset(c0);\n    row_major float4x4 _103_fa_light_vp : packoffset(c4);\n    float4 _103_fa_uv_scale : packoffset(c8);\n    float4 _103_fa_time : packoffset(c9);\n    float4 _103_fa_lm_so : packoffset(c10);\n    float4 _103_fa_retro : packoffset(c11);\n    float4 _103_fa_weather : packoffset(c12);\n    float4 _103_fa_weather2 : packoffset(c13);\n    float4 _103_fa_wind_a : packoffset(c14);\n    float4 _103_fa_wind_b : packoffset(c15);\n    row_major float4x4 _103_fa_view_proj_r : packoffset(c16);\n    float4 _103_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _337_ambientFlat : packoffset(c0);\n    float _337_fa_pad0 : packoffset(c0.y);\n    float _337_fa_pad1 : packoffset(c0.z);\n    float _337_fa_pad2 : packoffset(c0.w);\n    float4 _337_matcapColor : packoffset(c1);\n    float4 _337_outlineColor : packoffset(c2);\n    float _337_outlineWidth : packoffset(c3);\n    float _337_fa_pad3 : packoffset(c3.y);\n    float _337_fa_pad4 : packoffset(c3.z);\n    float _337_fa_pad5 : packoffset(c3.w);\n    float4 _337_rimColor : packoffset(c4);\n    float _337_rimLift : packoffset(c5);\n    float _337_fa_pad6 : packoffset(c5.y);\n    float _337_fa_pad7 : packoffset(c5.z);\n    float _337_fa_pad8 : packoffset(c5.w);\n    float _337_rimLighting : packoffset(c6);\n    float _337_fa_pad9 : packoffset(c6.y);\n    float _337_fa_pad10 : packoffset(c6.z);\n    float _337_fa_pad11 : packoffset(c6.w);\n    float _337_rimPower : packoffset(c7);\n    float _337_fa_pad12 : packoffset(c7.y);\n    float _337_fa_pad13 : packoffset(c7.z);\n    float _337_fa_pad14 : packoffset(c7.w);\n    float4 _337_shadeColor : packoffset(c8);\n    float _337_shadeFromBase : packoffset(c9);\n    float _337_fa_pad15 : packoffset(c9.y);\n    float _337_fa_pad16 : packoffset(c9.z);\n    float _337_fa_pad17 : packoffset(c9.w);\n    float _337_shadingShift : packoffset(c10);\n    float _337_fa_pad18 : packoffset(c10.y);\n    float _337_fa_pad19 : packoffset(c10.z);\n    float _337_fa_pad20 : packoffset(c10.w);\n    float _337_shadingToony : packoffset(c11);\n    float _337_fa_pad21 : packoffset(c11.y);\n    float _337_fa_pad22 : packoffset(c11.z);\n    float _337_fa_pad23 : packoffset(c11.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _416_fa_skin_info : packoffset(c0);\n    float4 _416_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _210 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_210 >> 16) & 255), float((_210 >> 8) & 255), float(_210 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _419 = int(_416_fa_skin_info.y);\n    return (_419 == (-2)) ? fa_anim_header : _419;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _429 = fa_morph_header();\n    if (_429 < 0)\n    {\n        return;\n    }\n    int param = _429;\n    float4 _438 = fa_pal_texel(param);\n    int _444 = min(int(_438.x), 64);\n    int _448 = int(_438.y);\n    int _453 = max(int(_438.z), 1);\n    int _457 = int(_438.w);\n    int _460 = _457 & 1;\n    int _461 = 1 + _460;\n    int _465 = _461 + ((_457 >> 1) & 1);\n    if (gl_VertexIndex >= _448)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _504;\n    for (int i = 0; i < _444; i++)\n    {\n        int param_1 = (_429 + 1) + (i >> 1);\n        float4 _499 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _504 = _499.xy;\n        }\n        else\n        {\n            _504 = _499.zw;\n        }\n        int _522 = ((int(_504.x) * _448) + gl_VertexIndex) * _465;\n        int param_2 = _522;\n        int param_3 = _453;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _504.y);\n        if (shading)\n        {\n            if (_460 != 0)\n            {\n                int param_4 = _522 + 1;\n                int param_5 = _453;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _504.y);\n            }\n            if ((_457 & 2) != 0)\n            {\n                int param_6 = _522 + _461;\n                int param_7 = _453;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _504.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _581 = tangent;\n    float3 _583 = _581.xyz + dt;\n    tangent.x = _583.x;\n    tangent.y = _583.y;\n    tangent.z = _583.z;\n    bool _597;\n    if (shading)\n    {\n        _597 = int(_416_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _597 = shading;\n    }\n    if (_597)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_457 & 2) != 0)\n        {\n            float4 _613 = tangent;\n            float4 _615 = tangent;\n            float4 _620 = tangent;\n            float3 _622 = _620.xyz * rsqrt(max(dot(_613.xyz, _615.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _622.x;\n            tangent.y = _622.y;\n            tangent.z = _622.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _258 = cross(model[1].xyz, model[2].xyz);\n    float _262 = (dot(model[0].xyz, _258) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _865 = { mul(float4(position, 1.0f), model).xyz, (((_258 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _262, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _262), texcoord0 * _103_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _865;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _111 = _103_fa_stereo.x > 0.5f;\n    bool _121;\n    if (_111)\n    {\n        _121 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _121 = _111;\n    }\n    float4x4 _123;\n    if (_121)\n    {\n        _123 = _103_fa_view_proj_r;\n    }\n    else\n    {\n        _123 = _103_fa_view_proj;\n    }\n    return _123;\n}\n\nfloat4 fa_outline_hull(VertexData v, float4 clip, inout float3 world)\n{\n    float _341 = max(_337_outlineWidth, 0.0f);\n    float _345 = length(v.world_normal);\n    if ((_341 <= 0.0f) || (_345 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / _345.xxx) * _341);\n    return mul(float4(world, 1.0f), fa_view_proj_eye());\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _140 = _103_fa_retro.x > 0.0f;\n    bool _147;\n    if (_140)\n    {\n        _147 = p.w > 0.0f;\n    }\n    else\n    {\n        _147 = _140;\n    }\n    if (_147)\n    {\n        float2 _160 = float2(_103_fa_retro.x * _103_fa_retro.y, _103_fa_retro.x) * 0.5f;\n        float4 _161 = p;\n        float _164 = p.w;\n        float _175 = p.w;\n        float2 _176 = (floor(((_161.xy / _164.xx) * _160) + 0.5f.xx) / _160) * _175;\n        p.x = _176.x;\n        p.y = _176.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _188;\n    if (_103_fa_retro.z > 0.5f)\n    {\n        _188 = uv * p.w;\n    }\n    else\n    {\n        _188 = uv;\n    }\n    return _188;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _654 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _872 = _654.world_pos;\n    fa_world_pos = _872;\n    fa_world_normal = _654.world_normal;\n    fa_world_tangent = _654.world_tangent;\n    fa_vertex_color = _654.color;\n    float4 clip = mul(float4(_872, 1.0f), fa_view_proj_eye());\n    if (_103_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _654;\n        float4 param_7 = clip;\n        float3 param_8 = _872;\n        float4 _695 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _695;\n        fa_vertex_color = float4(_337_outlineColor.xyz, -1.0f);\n    }\n    float4 param_9 = clip;\n    float4 _706 = fa_retro_snap(param_9);\n    clip = _706;\n    float2 param_10 = _654.uv;\n    float4 param_11 = _706;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    float inside = 1.0f;\n    if (_103_fa_stereo.x > 0.5f)\n    {\n        float _725 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _893 = clip;\n        inside = _893.w + (_725 * _893.x);\n        _893.x = (0.5f * _893.x) + ((0.5f * _725) * _893.w);\n        clip = _893;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_593",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2388",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6446",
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 15,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _94_fa_view_proj : packoffset(c0);\n    row_major float4x4 _94_fa_light_vp : packoffset(c4);\n    float4 _94_fa_uv_scale : packoffset(c8);\n    float4 _94_fa_time : packoffset(c9);\n    float4 _94_fa_lm_so : packoffset(c10);\n    float4 _94_fa_retro : packoffset(c11);\n    float4 _94_fa_weather : packoffset(c12);\n    float4 _94_fa_weather2 : packoffset(c13);\n    float4 _94_fa_wind_a : packoffset(c14);\n    float4 _94_fa_wind_b : packoffset(c15);\n    row_major float4x4 _94_fa_view_proj_r : packoffset(c16);\n    float4 _94_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _327_ambientFlat : packoffset(c0);\n    float _327_fa_pad0 : packoffset(c0.y);\n    float _327_fa_pad1 : packoffset(c0.z);\n    float _327_fa_pad2 : packoffset(c0.w);\n    float4 _327_matcapColor : packoffset(c1);\n    float4 _327_outlineColor : packoffset(c2);\n    float _327_outlineWidth : packoffset(c3);\n    float _327_fa_pad3 : packoffset(c3.y);\n    float _327_fa_pad4 : packoffset(c3.z);\n    float _327_fa_pad5 : packoffset(c3.w);\n    float4 _327_rimColor : packoffset(c4);\n    float _327_rimLift : packoffset(c5);\n    float _327_fa_pad6 : packoffset(c5.y);\n    float _327_fa_pad7 : packoffset(c5.z);\n    float _327_fa_pad8 : packoffset(c5.w);\n    float _327_rimLighting : packoffset(c6);\n    float _327_fa_pad9 : packoffset(c6.y);\n    float _327_fa_pad10 : packoffset(c6.z);\n    float _327_fa_pad11 : packoffset(c6.w);\n    float _327_rimPower : packoffset(c7);\n    float _327_fa_pad12 : packoffset(c7.y);\n    float _327_fa_pad13 : packoffset(c7.z);\n    float _327_fa_pad14 : packoffset(c7.w);\n    float4 _327_shadeColor : packoffset(c8);\n    float _327_shadeFromBase : packoffset(c9);\n    float _327_fa_pad15 : packoffset(c9.y);\n    float _327_fa_pad16 : packoffset(c9.z);\n    float _327_fa_pad17 : packoffset(c9.w);\n    float _327_shadingShift : packoffset(c10);\n    float _327_fa_pad18 : packoffset(c10.y);\n    float _327_fa_pad19 : packoffset(c10.z);\n    float _327_fa_pad20 : packoffset(c10.w);\n    float _327_shadingToony : packoffset(c11);\n    float _327_fa_pad21 : packoffset(c11.y);\n    float _327_fa_pad22 : packoffset(c11.z);\n    float _327_fa_pad23 : packoffset(c11.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _428_fa_skin_info : packoffset(c0);\n    float4 _428_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _200 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_200 >> 16) & 255), float((_200 >> 8) & 255), float(_200 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _394 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _394) & 65535u);\n    return float((weights[i >> 1] >> _394) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_428_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _441 = int(_428_fa_skin_layout.x);\n    if (_441 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _458 = asfloat(weights[i]);\n            int _471 = base + ((int(joints[i]) + ((_458 < 0.0f) ? 256 : 0)) * 3);\n            float _474 = abs(_458);\n            int param = _471;\n            r0 += (fa_pal_texel(param) * _474);\n            int param_1 = _471 + 1;\n            r1 += (fa_pal_texel(param_1) * _474);\n            int param_2 = _471 + 2;\n            r2 += (fa_pal_texel(param_2) * _474);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _441)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _525 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_525 == 0.0f)\n            {\n                break;\n            }\n            int _536 = base + (param_6 * 3);\n            total += _525;\n            int param_7 = _536;\n            r0 += (fa_pal_texel(param_7) * _525);\n            int param_8 = _536 + 1;\n            r1 += (fa_pal_texel(param_8) * _525);\n            int param_9 = _536 + 2;\n            r2 += (fa_pal_texel(param_9) * _525);\n        }\n        if ((_441 < 8) && (total > 0.0f))\n        {\n            float4 _574 = total.xxxx;\n            r0 /= _574;\n            r1 /= _574;\n            r2 /= _574;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _248 = cross(model[1].xyz, model[2].xyz);\n    float _252 = (dot(model[0].xyz, _248) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _854 = { mul(float4(position, 1.0f), model).xyz, (((_248 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _252, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _252), texcoord0 * _94_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _854;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _101 = _94_fa_stereo.x > 0.5f;\n    bool _111;\n    if (_101)\n    {\n        _111 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _111 = _101;\n    }\n    float4x4 _113;\n    if (_111)\n    {\n        _113 = _94_fa_view_proj_r;\n    }\n    else\n    {\n        _113 = _94_fa_view_proj;\n    }\n    return _113;\n}\n\nfloat4 fa_outline_hull(VertexData v, float4 clip, inout float3 world)\n{\n    float _331 = max(_327_outlineWidth, 0.0f);\n    float _335 = length(v.world_normal);\n    if ((_331 <= 0.0f) || (_335 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / _335.xxx) * _331);\n    return mul(float4(world, 1.0f), fa_view_proj_eye());\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _130 = _94_fa_retro.x > 0.0f;\n    bool _137;\n    if (_130)\n    {\n        _137 = p.w > 0.0f;\n    }\n    else\n    {\n        _137 = _130;\n    }\n    if (_137)\n    {\n        float2 _150 = float2(_94_fa_retro.x * _94_fa_retro.y, _94_fa_retro.x) * 0.5f;\n        float4 _151 = p;\n        float _154 = p.w;\n        float _165 = p.w;\n        float2 _166 = (floor(((_151.xy / _154.xx) * _150) + 0.5f.xx) / _150) * _165;\n        p.x = _166.x;\n        p.y = _166.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _178;\n    if (_94_fa_retro.z > 0.5f)\n    {\n        _178 = uv * p.w;\n    }\n    else\n    {\n        _178 = uv;\n    }\n    return _178;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _648 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _861 = _648.world_pos;\n    fa_world_pos = _861;\n    fa_world_normal = _648.world_normal;\n    fa_world_tangent = _648.world_tangent;\n    fa_vertex_color = _648.color;\n    float4 clip = mul(float4(_861, 1.0f), fa_view_proj_eye());\n    if (_94_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _648;\n        float4 param_7 = clip;\n        float3 param_8 = _861;\n        float4 _689 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _689;\n        fa_vertex_color = float4(_327_outlineColor.xyz, -1.0f);\n    }\n    float4 param_9 = clip;\n    float4 _700 = fa_retro_snap(param_9);\n    clip = _700;\n    float2 param_10 = _648.uv;\n    float4 param_11 = _700;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    float inside = 1.0f;\n    if (_94_fa_stereo.x > 0.5f)\n    {\n        float _719 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _886 = clip;\n        inside = _886.w + (_719 * _886.x);\n        _886.x = (0.5f * _886.x) + ((0.5f * _719) * _886.w);\n        clip = _886;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _813 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_813, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_593",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2388",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6446",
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
    "mesh_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _119_fa_view_proj : packoffset(c0);\n    row_major float4x4 _119_fa_light_vp : packoffset(c4);\n    float4 _119_fa_uv_scale : packoffset(c8);\n    float4 _119_fa_time : packoffset(c9);\n    float4 _119_fa_lm_so : packoffset(c10);\n    float4 _119_fa_retro : packoffset(c11);\n    float4 _119_fa_weather : packoffset(c12);\n    float4 _119_fa_weather2 : packoffset(c13);\n    float4 _119_fa_wind_a : packoffset(c14);\n    float4 _119_fa_wind_b : packoffset(c15);\n    row_major float4x4 _119_fa_view_proj_r : packoffset(c16);\n    float4 _119_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _352_ambientFlat : packoffset(c0);\n    float _352_fa_pad0 : packoffset(c0.y);\n    float _352_fa_pad1 : packoffset(c0.z);\n    float _352_fa_pad2 : packoffset(c0.w);\n    float4 _352_matcapColor : packoffset(c1);\n    float4 _352_outlineColor : packoffset(c2);\n    float _352_outlineWidth : packoffset(c3);\n    float _352_fa_pad3 : packoffset(c3.y);\n    float _352_fa_pad4 : packoffset(c3.z);\n    float _352_fa_pad5 : packoffset(c3.w);\n    float4 _352_rimColor : packoffset(c4);\n    float _352_rimLift : packoffset(c5);\n    float _352_fa_pad6 : packoffset(c5.y);\n    float _352_fa_pad7 : packoffset(c5.z);\n    float _352_fa_pad8 : packoffset(c5.w);\n    float _352_rimLighting : packoffset(c6);\n    float _352_fa_pad9 : packoffset(c6.y);\n    float _352_fa_pad10 : packoffset(c6.z);\n    float _352_fa_pad11 : packoffset(c6.w);\n    float _352_rimPower : packoffset(c7);\n    float _352_fa_pad12 : packoffset(c7.y);\n    float _352_fa_pad13 : packoffset(c7.z);\n    float _352_fa_pad14 : packoffset(c7.w);\n    float4 _352_shadeColor : packoffset(c8);\n    float _352_shadeFromBase : packoffset(c9);\n    float _352_fa_pad15 : packoffset(c9.y);\n    float _352_fa_pad16 : packoffset(c9.z);\n    float _352_fa_pad17 : packoffset(c9.w);\n    float _352_shadingShift : packoffset(c10);\n    float _352_fa_pad18 : packoffset(c10.y);\n    float _352_fa_pad19 : packoffset(c10.z);\n    float _352_fa_pad20 : packoffset(c10.w);\n    float _352_shadingToony : packoffset(c11);\n    float _352_fa_pad21 : packoffset(c11.y);\n    float _352_fa_pad22 : packoffset(c11.z);\n    float _352_fa_pad23 : packoffset(c11.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _453_fa_skin_info : packoffset(c0);\n    float4 _453_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _225 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_225 >> 16) & 255), float((_225 >> 8) & 255), float(_225 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _678 = int(_453_fa_skin_info.y);\n    return (_678 == (-2)) ? fa_anim_header : _678;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _688 = fa_morph_header();\n    if (_688 < 0)\n    {\n        return;\n    }\n    int param = _688;\n    float4 _697 = fa_pal_texel(param);\n    int _703 = min(int(_697.x), 64);\n    int _707 = int(_697.y);\n    int _712 = max(int(_697.z), 1);\n    int _716 = int(_697.w);\n    int _719 = _716 & 1;\n    int _720 = 1 + _719;\n    int _724 = _720 + ((_716 >> 1) & 1);\n    if (gl_VertexIndex >= _707)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _763;\n    for (int i = 0; i < _703; i++)\n    {\n        int param_1 = (_688 + 1) + (i >> 1);\n        float4 _758 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _763 = _758.xy;\n        }\n        else\n        {\n            _763 = _758.zw;\n        }\n        int _781 = ((int(_763.x) * _707) + gl_VertexIndex) * _724;\n        int param_2 = _781;\n        int param_3 = _712;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _763.y);\n        if (shading)\n        {\n            if (_719 != 0)\n            {\n                int param_4 = _781 + 1;\n                int param_5 = _712;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _763.y);\n            }\n            if ((_716 & 2) != 0)\n            {\n                int param_6 = _781 + _720;\n                int param_7 = _712;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _763.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _840 = tangent;\n    float3 _842 = _840.xyz + dt;\n    tangent.x = _842.x;\n    tangent.y = _842.y;\n    tangent.z = _842.z;\n    bool _856;\n    if (shading)\n    {\n        _856 = int(_453_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _856 = shading;\n    }\n    if (_856)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_716 & 2) != 0)\n        {\n            float4 _872 = tangent;\n            float4 _874 = tangent;\n            float4 _879 = tangent;\n            float3 _881 = _879.xyz * rsqrt(max(dot(_872.xyz, _874.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _881.x;\n            tangent.y = _881.y;\n            tangent.z = _881.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _419 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _419) & 65535u);\n    return float((weights[i >> 1] >> _419) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_453_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _466 = int(_453_fa_skin_layout.x);\n    if (_466 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _483 = asfloat(weights[i]);\n            int _496 = base + ((int(joints[i]) + ((_483 < 0.0f) ? 256 : 0)) * 3);\n            float _499 = abs(_483);\n            int param = _496;\n            r0 += (fa_pal_texel(param) * _499);\n            int param_1 = _496 + 1;\n            r1 += (fa_pal_texel(param_1) * _499);\n            int param_2 = _496 + 2;\n            r2 += (fa_pal_texel(param_2) * _499);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _466)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _550 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_550 == 0.0f)\n            {\n                break;\n            }\n            int _561 = base + (param_6 * 3);\n            total += _550;\n            int param_7 = _561;\n            r0 += (fa_pal_texel(param_7) * _550);\n            int param_8 = _561 + 1;\n            r1 += (fa_pal_texel(param_8) * _550);\n            int param_9 = _561 + 2;\n            r2 += (fa_pal_texel(param_9) * _550);\n        }\n        if ((_466 < 8) && (total > 0.0f))\n        {\n            float4 _599 = total.xxxx;\n            r0 /= _599;\n            r1 /= _599;\n            r2 /= _599;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _273 = cross(model[1].xyz, model[2].xyz);\n    float _277 = (dot(model[0].xyz, _273) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1134 = { mul(float4(position, 1.0f), model).xyz, (((_273 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _277, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _277), texcoord0 * _119_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1134;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _126 = _119_fa_stereo.x > 0.5f;\n    bool _136;\n    if (_126)\n    {\n        _136 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _136 = _126;\n    }\n    float4x4 _138;\n    if (_136)\n    {\n        _138 = _119_fa_view_proj_r;\n    }\n    else\n    {\n        _138 = _119_fa_view_proj;\n    }\n    return _138;\n}\n\nfloat4 fa_outline_hull(VertexData v, float4 clip, inout float3 world)\n{\n    float _356 = max(_352_outlineWidth, 0.0f);\n    float _360 = length(v.world_normal);\n    if ((_356 <= 0.0f) || (_360 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / _360.xxx) * _356);\n    return mul(float4(world, 1.0f), fa_view_proj_eye());\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _155 = _119_fa_retro.x > 0.0f;\n    bool _162;\n    if (_155)\n    {\n        _162 = p.w > 0.0f;\n    }\n    else\n    {\n        _162 = _155;\n    }\n    if (_162)\n    {\n        float2 _175 = float2(_119_fa_retro.x * _119_fa_retro.y, _119_fa_retro.x) * 0.5f;\n        float4 _176 = p;\n        float _179 = p.w;\n        float _190 = p.w;\n        float2 _191 = (floor(((_176.xy / _179.xx) * _175) + 0.5f.xx) / _175) * _190;\n        p.x = _191.x;\n        p.y = _191.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _203;\n    if (_119_fa_retro.z > 0.5f)\n    {\n        _203 = uv * p.w;\n    }\n    else\n    {\n        _203 = uv;\n    }\n    return _203;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _913 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1141 = _913.world_pos;\n    fa_world_pos = _1141;\n    fa_world_normal = _913.world_normal;\n    fa_world_tangent = _913.world_tangent;\n    fa_vertex_color = _913.color;\n    float4 clip = mul(float4(_1141, 1.0f), fa_view_proj_eye());\n    if (_119_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _913;\n        float4 param_7 = clip;\n        float3 param_8 = _1141;\n        float4 _954 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _954;\n        fa_vertex_color = float4(_352_outlineColor.xyz, -1.0f);\n    }\n    float4 param_9 = clip;\n    float4 _965 = fa_retro_snap(param_9);\n    clip = _965;\n    float2 param_10 = _913.uv;\n    float4 param_11 = _965;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    float inside = 1.0f;\n    if (_119_fa_stereo.x > 0.5f)\n    {\n        float _984 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _1174 = clip;\n        inside = _1174.w + (_984 * _1174.x);\n        _1174.x = (0.5f * _1174.x) + ((0.5f * _984) * _1174.w);\n        clip = _1174;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1098 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1098, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_593",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2388",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6446",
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 15,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _88_fa_view_proj : packoffset(c0);\n    row_major float4x4 _88_fa_light_vp : packoffset(c4);\n    float4 _88_fa_uv_scale : packoffset(c8);\n    float4 _88_fa_time : packoffset(c9);\n    float4 _88_fa_lm_so : packoffset(c10);\n    float4 _88_fa_retro : packoffset(c11);\n    float4 _88_fa_weather : packoffset(c12);\n    float4 _88_fa_weather2 : packoffset(c13);\n    float4 _88_fa_wind_a : packoffset(c14);\n    float4 _88_fa_wind_b : packoffset(c15);\n    row_major float4x4 _88_fa_view_proj_r : packoffset(c16);\n    float4 _88_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _327_ambientFlat : packoffset(c0);\n    float _327_fa_pad0 : packoffset(c0.y);\n    float _327_fa_pad1 : packoffset(c0.z);\n    float _327_fa_pad2 : packoffset(c0.w);\n    float4 _327_matcapColor : packoffset(c1);\n    float4 _327_outlineColor : packoffset(c2);\n    float _327_outlineWidth : packoffset(c3);\n    float _327_fa_pad3 : packoffset(c3.y);\n    float _327_fa_pad4 : packoffset(c3.z);\n    float _327_fa_pad5 : packoffset(c3.w);\n    float4 _327_rimColor : packoffset(c4);\n    float _327_rimLift : packoffset(c5);\n    float _327_fa_pad6 : packoffset(c5.y);\n    float _327_fa_pad7 : packoffset(c5.z);\n    float _327_fa_pad8 : packoffset(c5.w);\n    float _327_rimLighting : packoffset(c6);\n    float _327_fa_pad9 : packoffset(c6.y);\n    float _327_fa_pad10 : packoffset(c6.z);\n    float _327_fa_pad11 : packoffset(c6.w);\n    float _327_rimPower : packoffset(c7);\n    float _327_fa_pad12 : packoffset(c7.y);\n    float _327_fa_pad13 : packoffset(c7.z);\n    float _327_fa_pad14 : packoffset(c7.w);\n    float4 _327_shadeColor : packoffset(c8);\n    float _327_shadeFromBase : packoffset(c9);\n    float _327_fa_pad15 : packoffset(c9.y);\n    float _327_fa_pad16 : packoffset(c9.z);\n    float _327_fa_pad17 : packoffset(c9.w);\n    float _327_shadingShift : packoffset(c10);\n    float _327_fa_pad18 : packoffset(c10.y);\n    float _327_fa_pad19 : packoffset(c10.z);\n    float _327_fa_pad20 : packoffset(c10.w);\n    float _327_shadingToony : packoffset(c11);\n    float _327_fa_pad21 : packoffset(c11.y);\n    float _327_fa_pad22 : packoffset(c11.z);\n    float _327_fa_pad23 : packoffset(c11.w);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _424_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _424_fa_vel_prev_vp : packoffset(c4);\n    float4 _424_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _196 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_196 >> 16) & 255), float((_196 >> 8) & 255), float(_196 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _88_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _250 = cross(model[1].xyz, model[2].xyz);\n    float _254 = (dot(model[0].xyz, _250) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _709 = { mul(float4(position, 1.0f), model).xyz, (((_250 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _254, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _254), texcoord0 * _88_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _709;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _97 = _88_fa_stereo.x > 0.5f;\n    bool _107;\n    if (_97)\n    {\n        _107 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _107 = _97;\n    }\n    float4x4 _109;\n    if (_107)\n    {\n        _109 = _88_fa_view_proj_r;\n    }\n    else\n    {\n        _109 = _88_fa_view_proj;\n    }\n    return _109;\n}\n\nfloat4 fa_outline_hull(VertexData v, float4 clip, inout float3 world)\n{\n    float _331 = max(_327_outlineWidth, 0.0f);\n    float _335 = length(v.world_normal);\n    if ((_331 <= 0.0f) || (_335 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / _335.xxx) * _331);\n    return mul(float4(world, 1.0f), fa_view_proj_eye());\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _125 = _88_fa_retro.x > 0.0f;\n    bool _132;\n    if (_125)\n    {\n        _132 = p.w > 0.0f;\n    }\n    else\n    {\n        _132 = _125;\n    }\n    if (_132)\n    {\n        float2 _145 = float2(_88_fa_retro.x * _88_fa_retro.y, _88_fa_retro.x) * 0.5f;\n        float4 _146 = p;\n        float _149 = p.w;\n        float _160 = p.w;\n        float2 _161 = (floor(((_146.xy / _149.xx) * _145) + 0.5f.xx) / _145) * _160;\n        p.x = _161.x;\n        p.y = _161.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _173;\n    if (_88_fa_retro.z > 0.5f)\n    {\n        _173 = uv * p.w;\n    }\n    else\n    {\n        _173 = uv;\n    }\n    return _173;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _428;\n    if (has_prev)\n    {\n        _428 = _424_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _428 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _443 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _716 = _443.world_pos;\n    float4 _453 = float4(_716, 1.0f);\n    fa_world_pos = _716;\n    fa_world_normal = _443.world_normal;\n    fa_world_tangent = _443.world_tangent;\n    fa_vertex_color = _443.color;\n    float4 clip = mul(_453, fa_view_proj_eye());\n    float3 seen = _716;\n    if (_88_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _443;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _487 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _487;\n        fa_vertex_color = 1.0f.xxxx;\n    }\n    float4 param_9 = clip;\n    float4 _492 = fa_retro_snap(param_9);\n    clip = _492;\n    float2 param_10 = _443.uv;\n    float4 param_11 = _492;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -mul(float4(seen, 1.0f), _88_fa_light_vp).z;\n    fa_pre_r0 = float3(_88_fa_light_vp[0].x, _88_fa_light_vp[1].x, _88_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_88_fa_light_vp[0].y, _88_fa_light_vp[1].y, _88_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_88_fa_light_vp[0].z, _88_fa_light_vp[1].z, _88_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_428)\n    {\n        float4 _556 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_453, _424_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_716 + mul(_556, fa_prev_model()).xyz) - mul(_556, model).xyz, 1.0f), _424_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _234_fa_camera_pos : packoffset(c0);\n    float4 _234_fa_ambient : packoffset(c1);\n    float4 _234_fa_base_color : packoffset(c2);\n    float4 _234_fa_emissive : packoffset(c3);\n    float4 _234_fa_model_emissive : packoffset(c4);\n    float4 _234_fa_pbr : packoffset(c5);\n    float4 _234_fa_maps : packoffset(c6);\n    float4 _234_fa_fog : packoffset(c7);\n    float4 _234_fa_fog_b : packoffset(c8);\n    float4 _234_fa_fog_c : packoffset(c9);\n    float4 _234_fa_counts : packoffset(c10);\n    float4 _234_fa_env_sky : packoffset(c11);\n    float4 _234_fa_env_horizon : packoffset(c12);\n    float4 _234_fa_time : packoffset(c13);\n    float4 _234_fa_cl_vpx : packoffset(c14);\n    float4 _234_fa_cl_vpy : packoffset(c15);\n    float4 _234_fa_cl_vpw : packoffset(c16);\n    float4 _234_fa_cl_fwd : packoffset(c17);\n    float4 _234_fa_cl_grid : packoffset(c18);\n    float4 _234_fa_cl_info : packoffset(c19);\n    float4 _234_fa_layers_a : packoffset(c20);\n    float4 _234_fa_layers_b : packoffset(c21);\n    float4 _234_fa_layers_c : packoffset(c22);\n    float4 _234_fa_layers_d : packoffset(c23);\n    float4 _234_fa_ct_a : packoffset(c24);\n    float4 _234_fa_ct_b : packoffset(c25);\n    float4 _234_fa_ct_vpx : packoffset(c26);\n    float4 _234_fa_ct_vpy : packoffset(c27);\n    float4 _234_fa_ct_vpw : packoffset(c28);\n    float4 _234_fa_ct_fwd : packoffset(c29);\n    float4 _234_fa_tr_a : packoffset(c30);\n    float4 _234_fa_tr_b : packoffset(c31);\n    float4 _234_fa_probe_sh[9] : packoffset(c32);\n    float4 _234_fa_atlas : packoffset(c41);\n    float4 _234_fa_rpa_tile : packoffset(c42);\n    float4 _234_fa_rpa_pos : packoffset(c43);\n    float4 _234_fa_rpa_bx : packoffset(c44);\n    float4 _234_fa_rpa_by : packoffset(c45);\n    float4 _234_fa_rpa_bz : packoffset(c46);\n    float4 _234_fa_rpb_tile : packoffset(c47);\n    float4 _234_fa_rpb_pos : packoffset(c48);\n    float4 _234_fa_rpb_bx : packoffset(c49);\n    float4 _234_fa_rpb_by : packoffset(c50);\n    float4 _234_fa_rpb_bz : packoffset(c51);\n    float4 _234_fa_gi : packoffset(c52);\n    float4 _234_fa_gi_px : packoffset(c53);\n    float4 _234_fa_pv : packoffset(c54);\n    float4 _234_fa_retro : packoffset(c55);\n    float4 _234_fa_retro_b : packoffset(c56);\n    float4 _234_fa_layers_e : packoffset(c57);\n    float4 _234_fa_layers_f : packoffset(c58);\n    float4 _234_fa_leaf_a : packoffset(c59);\n    float4 _234_fa_leaf_b : packoffset(c60);\n    float4 _234_fa_weather : packoffset(c61);\n    float4 _234_fa_weather2 : packoffset(c62);\n    float4 _234_fa_vt[5] : packoffset(c63);\n    float4 _234_fa_weather3 : packoffset(c68);\n    float4 _234_fa_weather4 : packoffset(c69);\n    float4 _234_fa_camera_pos_r : packoffset(c70);\n    float4 _234_fa_stereo_px : packoffset(c71);\n};\n\nTexture2D<float4> shadeTex : register(t7);\nSamplerState shadeTex_smp : register(s4);\nTexture2D<float4> matcapTex : register(t5);\nSamplerState matcapTex_smp : register(s2);\nTexture2D<float4> rimTex : register(t6);\nSamplerState rimTex_smp : register(s3);\nTexture2D<float4> fa_light_tex : register(t8);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _732;\n    if (_234_fa_retro_b.z > 0.5f)\n    {\n        _732 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _732 = uv;\n    }\n    return _732;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _284;\n    if (info.x < 0.0f)\n    {\n        _284 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _284 = info.x;\n    }\n    int _295 = int(_284);\n    int param = _295 + (level >> 1);\n    float4 _302 = fa_vt_texel(param);\n    float2 _307;\n    if ((level & 1) == 0)\n    {\n        _307 = _302.xy;\n    }\n    else\n    {\n        _307 = _302.zw;\n    }\n    float2 _326 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _329 = frac(uv);\n    float2 _344 = min(floor((_329 * _326) * 0.0078125f.xx), ceil(_326 * 0.0078125f.xx) - 1.0f.xx);\n    int _360 = (int(_307.x) + (int(_344.y) * int(_307.y))) + int(_344.x);\n    int param_1 = (_295 + 8) + (_360 >> 2);\n    float4 _369 = fa_vt_texel(param_1);\n    int _372 = _360 & 3;\n    float _376;\n    if (_372 == 0)\n    {\n        _376 = _369.x;\n    }\n    else\n    {\n        float _384;\n        if (_372 == 1)\n        {\n            _384 = _369.y;\n        }\n        else\n        {\n            float _392;\n            if (_372 == 2)\n            {\n                _392 = _369.z;\n            }\n            else\n            {\n                _392 = _369.w;\n            }\n            _384 = _392;\n        }\n        _376 = _384;\n    }\n    float _406 = max(_376 - 1.0f, 0.0f);\n    float _411 = floor(_406 * 0.000244140625f);\n    float _416 = _406 - (_411 * 4096.0f);\n    float _421 = floor(_416 * 0.015625f);\n    float2 _437 = max(floor(info.yz * exp2(-_411)), 1.0f.xx);\n    return float4((((float2(_416 - (_421 * 64.0f), _421) * 136.0f) + 4.0f.xx) + clamp((_329 * _437) - (min(floor(_344 * exp2(float(level) - _411)), ceil(_437 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _437 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _494 = dx * info.yz;\n    float2 _499 = dy * info.yz;\n    float _503 = dot(_494, _494);\n    float _507 = dot(_499, _499);\n    float _529 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _539 = clamp((0.5f * log2(max(max(min(_503, _507), max(_503, _507) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _529);\n    float _542 = floor(_539);\n    weight = _539 - _542;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_542);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_542 + 1.0f, _529));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _569 = dx * tap.zw;\n    float2 _574 = dy * tap.zw;\n    float _582 = max(length(_569), length(_574)) * side;\n    float _586;\n    if (_582 > 4.0f)\n    {\n        _586 = 4.0f / _582;\n    }\n    else\n    {\n        _586 = 1.0f;\n    }\n    return float4(_569 * _586, _574 * _586);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _628 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _634 = min(_628, 128.0f.xx - _628);\n    float3 _649 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _659 = (min(_634.x, _634.y) < 2.0f).xxx;\n    return float4(float3(_659.x ? 0.0f.xxx.x : _649.x, _659.y ? 0.0f.xxx.y : _649.y, _659.z ? 0.0f.xxx.z : _649.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _716 = fa_linear_to_srgb(param);\n        c = _716;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _724 = fa_srgb_to_linear(param_1);\n            c = _724;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _113;\n    if (i.front_facing)\n    {\n        _113 = i.world_normal;\n    }\n    else\n    {\n        _113 = -i.world_normal;\n    }\n    float3 _137 = normalize(i.world_tangent.xyz - (_113 * dot(_113, i.world_tangent.xyz)));\n    float3 _165 = normalize(((_137 * m.x) + ((cross(_113, _137) * i.world_tangent.w) * m.y)) + (_113 * m.z));\n    float3 _168;\n    if (i.front_facing)\n    {\n        _168 = _165;\n    }\n    else\n    {\n        _168 = -_165;\n    }\n    return _168;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _759 = ddx(i.uv);\n    float2 _763 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_234_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _234_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _759;\n        float2 param_3 = _763;\n        float param_4 = _234_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _759;\n        float2 param_9 = _763;\n        float4 param_10 = param_5;\n        float param_11 = _234_fa_vt[0].w;\n        float4 _804 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _759;\n        float2 param_13 = _763;\n        float4 param_14 = param_6;\n        float param_15 = _234_fa_vt[0].w;\n        float4 _815 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _804.xy, _804.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _815.xy, _815.zw), param_7.xxxx);\n        if (_234_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _234_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _234_fa_env_horizon.w);\n    }\n    float param_19 = _234_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _874 = fa_tex_fix(param_21, param_22);\n    float4 _2028 = base_t;\n    _2028.x = _874.x;\n    _2028.y = _874.y;\n    _2028.z = _874.z;\n    base_t = _2028;\n    float4 _889 = (_2028 * _234_fa_base_color) * i.vertex_color;\n    float3 _1958 = i.world_normal;\n    float2 _1981 = 0.0f.xx;\n    if (_234_fa_maps.z > 0.5f)\n    {\n        float2 _911 = ddx(i.uv);\n        float2 _915 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_234_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _234_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _911;\n            float2 param_26 = _915;\n            float param_27 = _234_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _911;\n            float2 param_32 = _915;\n            float4 param_33 = param_28;\n            float param_34 = _234_fa_vt[1].w;\n            float4 _954 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _911;\n            float2 param_36 = _915;\n            float4 param_37 = param_29;\n            float param_38 = _234_fa_vt[1].w;\n            float4 _965 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _954.xy, _954.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _965.xy, _965.zw), param_30.xxxx);\n            if (_234_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _234_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _234_fa_env_horizon.w);\n        }\n        float param_42 = _234_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _1024 = fa_tex_fix(param_44, param_45);\n        float3 m = (_1024 * 2.0f) - 1.0f.xxx;\n        bool _1031 = _234_fa_layers_f.w > 0.5f;\n        bool _1038;\n        if (_1031)\n        {\n            _1038 = _234_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _1038 = _1031;\n        }\n        if (_1038)\n        {\n            _1981 = m.xy;\n        }\n        else\n        {\n            float3 _1047 = m;\n            float2 _1049 = _1047.xy * _234_fa_maps.x;\n            float3 _2037 = _1047;\n            _2037.x = _1049.x;\n            _2037.y = _1049.y;\n            m = _2037;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _2037;\n            _1958 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1063 = ddx(i.uv);\n    float2 _1067 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_234_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _234_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1063;\n        float2 param_51 = _1067;\n        float param_52 = _234_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _1063;\n        float2 param_57 = _1067;\n        float4 param_58 = param_53;\n        float param_59 = _234_fa_vt[2].w;\n        float4 _1106 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1063;\n        float2 param_61 = _1067;\n        float4 param_62 = param_54;\n        float param_63 = _234_fa_vt[2].w;\n        float4 _1117 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1106.xy, _1106.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1117.xy, _1117.zw), param_55.xxxx);\n        if (_234_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _234_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _234_fa_env_horizon.w);\n    }\n    float param_67 = _234_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1175 = fa_tex_fix(param_69, param_70);\n    float4 _2041 = mrt;\n    _2041.x = _1175.x;\n    _2041.y = _1175.y;\n    _2041.z = _1175.z;\n    mrt = _2041;\n    float2 _1200 = ddx(i.uv);\n    float2 _1204 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_234_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _234_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1200;\n        float2 param_74 = _1204;\n        float param_75 = _234_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1200;\n        float2 param_80 = _1204;\n        float4 param_81 = param_76;\n        float param_82 = _234_fa_vt[3].w;\n        float4 _1243 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1200;\n        float2 param_84 = _1204;\n        float4 param_85 = param_77;\n        float param_86 = _234_fa_vt[3].w;\n        float4 _1254 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1243.xy, _1243.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1254.xy, _1254.zw), param_78.xxxx);\n        if (_234_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _234_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _234_fa_env_horizon.w);\n    }\n    float param_90 = _234_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1314 = fa_tex_fix(param_92, param_93);\n    float2 _1326 = ddx(i.uv);\n    float2 _1330 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_234_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _234_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1326;\n        float2 param_97 = _1330;\n        float param_98 = _234_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1326;\n        float2 param_103 = _1330;\n        float4 param_104 = param_99;\n        float param_105 = _234_fa_vt[4].w;\n        float4 _1369 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1326;\n        float2 param_107 = _1330;\n        float4 param_108 = param_100;\n        float param_109 = _234_fa_vt[4].w;\n        float4 _1380 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1369.xy, _1369.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1380.xy, _1380.zw), param_101.xxxx);\n        if (_234_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _234_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _234_fa_env_horizon.w);\n    }\n    float param_113 = _234_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1444 = fa_tex_fix(param_115, param_116);\n    float _1963 = _234_fa_layers_a.x;\n    float _1964 = _234_fa_layers_a.y;\n    float _1967 = _234_fa_layers_a.z;\n    float _1966 = _234_fa_layers_b.w;\n    float _1969 = _234_fa_layers_c.x;\n    if (_234_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_234_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1963 *= _1314.y;\n            _1964 *= _1314.z;\n            _1966 *= occ_t.w;\n        }\n        if (_234_fa_layers_c.z > 1.5f)\n        {\n            _1967 *= mrt.x;\n            _1969 *= mrt.w;\n        }\n    }\n    Surface _2008 = { _889.xyz, _889.w, _1958, clamp(_234_fa_pbr.x * _1175.z, 0.0f, 1.0f), clamp(_234_fa_pbr.y * _1175.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_234_fa_maps.y * (_1314.x - 1.0f)), _234_fa_emissive.xyz + (_234_fa_model_emissive.xyz * _1444), _1963, _1964, _234_fa_layers_b.xyz, _1966, _1967, _234_fa_layers_a.w, _1969, _234_fa_layers_c.y, _234_fa_layers_d.xyz, _234_fa_tr_a.x, _234_fa_tr_a.y, _234_fa_tr_b.xyz, _234_fa_tr_a.z, _234_fa_layers_e.x, _234_fa_layers_e.y, _234_fa_layers_e.z, _234_fa_layers_f.xyz, _234_fa_layers_e.w, _1981 };\n    return _2008;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n    float3 _181 = normalize(s.normal);\n    float3 _196 = normalize(float3(i.view_dir.z, 0.0f, -i.view_dir.x) + float3(9.9999997473787516355514526367188e-06f, 0.0f, 0.0f));\n    toonShade = shadeTex.SampleBias(shadeTex_smp, i.uv, _234_fa_env_horizon.w).xyz;\n    toonMatcap = matcapTex.SampleBias(matcapTex_smp, (float2(dot(_196, _181), -dot(cross(i.view_dir, _196), _181)) * 0.49500000476837158203125f) + 0.5f.xx, _234_fa_env_horizon.w).xyz;\n    toonRim = rimTex.SampleBias(rimTex_smp, i.uv, _234_fa_env_horizon.w).xyz;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _1829 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1829 = -_1829;\n    }\n    float2 param = fa_uv;\n    float2 _1612 = fa_retro_uv(param);\n    bool _1620 = _234_fa_stereo_px.x > 0.0f;\n    bool _1628;\n    if (_1620)\n    {\n        _1628 = gl_FragCoord.x >= _234_fa_stereo_px.x;\n    }\n    else\n    {\n        _1628 = _1620;\n    }\n    float4 _1629;\n    if (_1628)\n    {\n        _1629 = _234_fa_camera_pos_r;\n    }\n    else\n    {\n        _1629 = _234_fa_camera_pos;\n    }\n    float3 _1642 = normalize(_1629.xyz - fa_world_pos);\n    SurfaceInput _1842 = { fa_world_pos, _1829, fa_world_tangent, _1612, fa_vertex_color, _1642, gl_FrontFacing };\n    SurfaceInput param_1 = _1842;\n    SurfaceInput _1850 = { fa_world_pos, _1829, fa_world_tangent, _1612, fa_vertex_color, _1642, gl_FrontFacing };\n    SurfaceInput param_2 = _1850;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _1657 = normalize(param_3.normal);\n    float3 _1672 = normalize(float3(dot(fa_pre_r0, _1657), dot(fa_pre_r1, _1657), dot(fa_pre_r2, _1657)));\n    float _1684 = _1672.z;\n    float2 e = _1672.xy / ((abs(_1672.x) + abs(_1672.y)) + abs(_1684)).xx;\n    if (_1684 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _1726 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _1733;\n    if (_1726)\n    {\n        _1733 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _1733 = _1726;\n    }\n    if (_1733)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_234",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "hlsl_register_t_n": 8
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
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _125_fa_view_proj : packoffset(c0);\n    row_major float4x4 _125_fa_light_vp : packoffset(c4);\n    float4 _125_fa_uv_scale : packoffset(c8);\n    float4 _125_fa_time : packoffset(c9);\n    float4 _125_fa_lm_so : packoffset(c10);\n    float4 _125_fa_retro : packoffset(c11);\n    float4 _125_fa_weather : packoffset(c12);\n    float4 _125_fa_weather2 : packoffset(c13);\n    float4 _125_fa_wind_a : packoffset(c14);\n    float4 _125_fa_wind_b : packoffset(c15);\n    row_major float4x4 _125_fa_view_proj_r : packoffset(c16);\n    float4 _125_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _362_ambientFlat : packoffset(c0);\n    float _362_fa_pad0 : packoffset(c0.y);\n    float _362_fa_pad1 : packoffset(c0.z);\n    float _362_fa_pad2 : packoffset(c0.w);\n    float4 _362_matcapColor : packoffset(c1);\n    float4 _362_outlineColor : packoffset(c2);\n    float _362_outlineWidth : packoffset(c3);\n    float _362_fa_pad3 : packoffset(c3.y);\n    float _362_fa_pad4 : packoffset(c3.z);\n    float _362_fa_pad5 : packoffset(c3.w);\n    float4 _362_rimColor : packoffset(c4);\n    float _362_rimLift : packoffset(c5);\n    float _362_fa_pad6 : packoffset(c5.y);\n    float _362_fa_pad7 : packoffset(c5.z);\n    float _362_fa_pad8 : packoffset(c5.w);\n    float _362_rimLighting : packoffset(c6);\n    float _362_fa_pad9 : packoffset(c6.y);\n    float _362_fa_pad10 : packoffset(c6.z);\n    float _362_fa_pad11 : packoffset(c6.w);\n    float _362_rimPower : packoffset(c7);\n    float _362_fa_pad12 : packoffset(c7.y);\n    float _362_fa_pad13 : packoffset(c7.z);\n    float _362_fa_pad14 : packoffset(c7.w);\n    float4 _362_shadeColor : packoffset(c8);\n    float _362_shadeFromBase : packoffset(c9);\n    float _362_fa_pad15 : packoffset(c9.y);\n    float _362_fa_pad16 : packoffset(c9.z);\n    float _362_fa_pad17 : packoffset(c9.w);\n    float _362_shadingShift : packoffset(c10);\n    float _362_fa_pad18 : packoffset(c10.y);\n    float _362_fa_pad19 : packoffset(c10.z);\n    float _362_fa_pad20 : packoffset(c10.w);\n    float _362_shadingToony : packoffset(c11);\n    float _362_fa_pad21 : packoffset(c11.y);\n    float _362_fa_pad22 : packoffset(c11.z);\n    float _362_fa_pad23 : packoffset(c11.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _441_fa_skin_info : packoffset(c0);\n    float4 _441_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _876_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _876_fa_vel_prev_vp : packoffset(c4);\n    float4 _876_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _231 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_231 >> 16) & 255), float((_231 >> 8) & 255), float(_231 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _444 = int(_441_fa_skin_info.y);\n    return (_444 == (-2)) ? fa_anim_header : _444;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _454 = fa_morph_header();\n    if (_454 < 0)\n    {\n        return;\n    }\n    int param = _454;\n    float4 _463 = fa_pal_texel(param);\n    int _469 = min(int(_463.x), 64);\n    int _473 = int(_463.y);\n    int _478 = max(int(_463.z), 1);\n    int _482 = int(_463.w);\n    int _485 = _482 & 1;\n    int _486 = 1 + _485;\n    int _490 = _486 + ((_482 >> 1) & 1);\n    if (gl_VertexIndex >= _473)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _529;\n    for (int i = 0; i < _469; i++)\n    {\n        int param_1 = (_454 + 1) + (i >> 1);\n        float4 _524 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _529 = _524.xy;\n        }\n        else\n        {\n            _529 = _524.zw;\n        }\n        int _547 = ((int(_529.x) * _473) + gl_VertexIndex) * _490;\n        int param_2 = _547;\n        int param_3 = _478;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _529.y);\n        if (shading)\n        {\n            if (_485 != 0)\n            {\n                int param_4 = _547 + 1;\n                int param_5 = _478;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _529.y);\n            }\n            if ((_482 & 2) != 0)\n            {\n                int param_6 = _547 + _486;\n                int param_7 = _478;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _529.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _606 = tangent;\n    float3 _608 = _606.xyz + dt;\n    tangent.x = _608.x;\n    tangent.y = _608.y;\n    tangent.z = _608.z;\n    bool _622;\n    if (shading)\n    {\n        _622 = int(_441_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _622 = shading;\n    }\n    if (_622)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_482 & 2) != 0)\n        {\n            float4 _638 = tangent;\n            float4 _640 = tangent;\n            float4 _645 = tangent;\n            float3 _647 = _645.xyz * rsqrt(max(dot(_638.xyz, _640.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _647.x;\n            tangent.y = _647.y;\n            tangent.z = _647.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _125_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _285 = cross(model[1].xyz, model[2].xyz);\n    float _289 = (dot(model[0].xyz, _285) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1179 = { mul(float4(position, 1.0f), model).xyz, (((_285 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _289, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _289), texcoord0 * _125_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1179;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _133 = _125_fa_stereo.x > 0.5f;\n    bool _143;\n    if (_133)\n    {\n        _143 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _143 = _133;\n    }\n    float4x4 _145;\n    if (_143)\n    {\n        _145 = _125_fa_view_proj_r;\n    }\n    else\n    {\n        _145 = _125_fa_view_proj;\n    }\n    return _145;\n}\n\nfloat4 fa_outline_hull(VertexData v, float4 clip, inout float3 world)\n{\n    float _366 = max(_362_outlineWidth, 0.0f);\n    float _370 = length(v.world_normal);\n    if ((_366 <= 0.0f) || (_370 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / _370.xxx) * _366);\n    return mul(float4(world, 1.0f), fa_view_proj_eye());\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _161 = _125_fa_retro.x > 0.0f;\n    bool _168;\n    if (_161)\n    {\n        _168 = p.w > 0.0f;\n    }\n    else\n    {\n        _168 = _161;\n    }\n    if (_168)\n    {\n        float2 _181 = float2(_125_fa_retro.x * _125_fa_retro.y, _125_fa_retro.x) * 0.5f;\n        float4 _182 = p;\n        float _185 = p.w;\n        float _196 = p.w;\n        float2 _197 = (floor(((_182.xy / _185.xx) * _181) + 0.5f.xx) / _181) * _196;\n        p.x = _197.x;\n        p.y = _197.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _209;\n    if (_125_fa_retro.z > 0.5f)\n    {\n        _209 = uv * p.w;\n    }\n    else\n    {\n        _209 = uv;\n    }\n    return _209;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _674 = fa_pal_texel(param);\n    int _679 = min(int(_674.x), 64);\n    int _683 = int(_674.y);\n    int _688 = max(int(_674.z), 1);\n    int _692 = int(_674.w);\n    int _700 = (1 + (_692 & 1)) + ((_692 >> 1) & 1);\n    if (gl_VertexIndex >= _683)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _731;\n    for (int i = 0; i < _679; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _726 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _731 = _726.xy;\n        }\n        else\n        {\n            _731 = _726.zw;\n        }\n        int param_2 = ((int(_731.x) * _683) + gl_VertexIndex) * _700;\n        int param_3 = _688;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _731.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _767 = int(_441_fa_skin_info.z);\n    int hp = _767;\n    if (_767 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _880;\n    if (has_prev)\n    {\n        _880 = _876_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _880 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _895 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1186 = _895.world_pos;\n    float4 _905 = float4(_1186, 1.0f);\n    fa_world_pos = _1186;\n    fa_world_normal = _895.world_normal;\n    fa_world_tangent = _895.world_tangent;\n    fa_vertex_color = _895.color;\n    float4 clip = mul(_905, fa_view_proj_eye());\n    float3 seen = _1186;\n    if (_125_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _895;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _939 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _939;\n        fa_vertex_color = 1.0f.xxxx;\n    }\n    float4 param_9 = clip;\n    float4 _944 = fa_retro_snap(param_9);\n    clip = _944;\n    float2 param_10 = _895.uv;\n    float4 param_11 = _944;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -mul(float4(seen, 1.0f), _125_fa_light_vp).z;\n    fa_pre_r0 = float3(_125_fa_light_vp[0].x, _125_fa_light_vp[1].x, _125_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_125_fa_light_vp[0].y, _125_fa_light_vp[1].y, _125_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_125_fa_light_vp[0].z, _125_fa_light_vp[1].z, _125_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_880)\n    {\n        float4 _1007 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_905, _876_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1186 + mul(_1007, fa_prev_model()).xyz) - mul(_1007, model).xyz, 1.0f), _876_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_234",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "hlsl_register_t_n": 8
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
    },
    "prepass_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _118_fa_view_proj : packoffset(c0);\n    row_major float4x4 _118_fa_light_vp : packoffset(c4);\n    float4 _118_fa_uv_scale : packoffset(c8);\n    float4 _118_fa_time : packoffset(c9);\n    float4 _118_fa_lm_so : packoffset(c10);\n    float4 _118_fa_retro : packoffset(c11);\n    float4 _118_fa_weather : packoffset(c12);\n    float4 _118_fa_weather2 : packoffset(c13);\n    float4 _118_fa_wind_a : packoffset(c14);\n    float4 _118_fa_wind_b : packoffset(c15);\n    row_major float4x4 _118_fa_view_proj_r : packoffset(c16);\n    float4 _118_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _354_ambientFlat : packoffset(c0);\n    float _354_fa_pad0 : packoffset(c0.y);\n    float _354_fa_pad1 : packoffset(c0.z);\n    float _354_fa_pad2 : packoffset(c0.w);\n    float4 _354_matcapColor : packoffset(c1);\n    float4 _354_outlineColor : packoffset(c2);\n    float _354_outlineWidth : packoffset(c3);\n    float _354_fa_pad3 : packoffset(c3.y);\n    float _354_fa_pad4 : packoffset(c3.z);\n    float _354_fa_pad5 : packoffset(c3.w);\n    float4 _354_rimColor : packoffset(c4);\n    float _354_rimLift : packoffset(c5);\n    float _354_fa_pad6 : packoffset(c5.y);\n    float _354_fa_pad7 : packoffset(c5.z);\n    float _354_fa_pad8 : packoffset(c5.w);\n    float _354_rimLighting : packoffset(c6);\n    float _354_fa_pad9 : packoffset(c6.y);\n    float _354_fa_pad10 : packoffset(c6.z);\n    float _354_fa_pad11 : packoffset(c6.w);\n    float _354_rimPower : packoffset(c7);\n    float _354_fa_pad12 : packoffset(c7.y);\n    float _354_fa_pad13 : packoffset(c7.z);\n    float _354_fa_pad14 : packoffset(c7.w);\n    float4 _354_shadeColor : packoffset(c8);\n    float _354_shadeFromBase : packoffset(c9);\n    float _354_fa_pad15 : packoffset(c9.y);\n    float _354_fa_pad16 : packoffset(c9.z);\n    float _354_fa_pad17 : packoffset(c9.w);\n    float _354_shadingShift : packoffset(c10);\n    float _354_fa_pad18 : packoffset(c10.y);\n    float _354_fa_pad19 : packoffset(c10.z);\n    float _354_fa_pad20 : packoffset(c10.w);\n    float _354_shadingToony : packoffset(c11);\n    float _354_fa_pad21 : packoffset(c11.y);\n    float _354_fa_pad22 : packoffset(c11.z);\n    float _354_fa_pad23 : packoffset(c11.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _455_fa_skin_info : packoffset(c0);\n    float4 _455_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _935_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _935_fa_vel_prev_vp : packoffset(c4);\n    float4 _935_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _223 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_223 >> 16) & 255), float((_223 >> 8) & 255), float(_223 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _421 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _421) & 65535u);\n    return float((weights[i >> 1] >> _421) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_455_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _467 = int(_455_fa_skin_layout.x);\n    if (_467 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _484 = asfloat(weights[i]);\n            int _497 = base + ((int(joints[i]) + ((_484 < 0.0f) ? 256 : 0)) * 3);\n            float _500 = abs(_484);\n            int param = _497;\n            r0 += (fa_pal_texel(param) * _500);\n            int param_1 = _497 + 1;\n            r1 += (fa_pal_texel(param_1) * _500);\n            int param_2 = _497 + 2;\n            r2 += (fa_pal_texel(param_2) * _500);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _467)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _551 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_551 == 0.0f)\n            {\n                break;\n            }\n            int _562 = base + (param_6 * 3);\n            total += _551;\n            int param_7 = _562;\n            r0 += (fa_pal_texel(param_7) * _551);\n            int param_8 = _562 + 1;\n            r1 += (fa_pal_texel(param_8) * _551);\n            int param_9 = _562 + 2;\n            r2 += (fa_pal_texel(param_9) * _551);\n        }\n        if ((_467 < 8) && (total > 0.0f))\n        {\n            float4 _600 = total.xxxx;\n            r0 /= _600;\n            r1 /= _600;\n            r2 /= _600;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _118_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _277 = cross(model[1].xyz, model[2].xyz);\n    float _281 = (dot(model[0].xyz, _277) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1242 = { mul(float4(position, 1.0f), model).xyz, (((_277 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _281, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _281), texcoord0 * _118_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1242;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _125 = _118_fa_stereo.x > 0.5f;\n    bool _135;\n    if (_125)\n    {\n        _135 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _135 = _125;\n    }\n    float4x4 _137;\n    if (_135)\n    {\n        _137 = _118_fa_view_proj_r;\n    }\n    else\n    {\n        _137 = _118_fa_view_proj;\n    }\n    return _137;\n}\n\nfloat4 fa_outline_hull(VertexData v, float4 clip, inout float3 world)\n{\n    float _358 = max(_354_outlineWidth, 0.0f);\n    float _362 = length(v.world_normal);\n    if ((_358 <= 0.0f) || (_362 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / _362.xxx) * _358);\n    return mul(float4(world, 1.0f), fa_view_proj_eye());\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _153 = _118_fa_retro.x > 0.0f;\n    bool _160;\n    if (_153)\n    {\n        _160 = p.w > 0.0f;\n    }\n    else\n    {\n        _160 = _153;\n    }\n    if (_160)\n    {\n        float2 _173 = float2(_118_fa_retro.x * _118_fa_retro.y, _118_fa_retro.x) * 0.5f;\n        float4 _174 = p;\n        float _177 = p.w;\n        float _188 = p.w;\n        float2 _189 = (floor(((_174.xy / _177.xx) * _173) + 0.5f.xx) / _173) * _188;\n        p.x = _189.x;\n        p.y = _189.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _201;\n    if (_118_fa_retro.z > 0.5f)\n    {\n        _201 = uv * p.w;\n    }\n    else\n    {\n        _201 = uv;\n    }\n    return _201;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_455_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _685 = int(_455_fa_skin_layout.x);\n    if (_685 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _702 = asfloat(weights[i]);\n            int _714 = base + ((int(joints[i]) + ((_702 < 0.0f) ? 256 : 0)) * 3);\n            float _717 = abs(_702);\n            int param = _714;\n            r0 += (fa_prev_pal_texel(param) * _717);\n            int param_1 = _714 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _717);\n            int param_2 = _714 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _717);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _685)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _768 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_768 == 0.0f)\n            {\n                break;\n            }\n            int _779 = base + (param_6 * 3);\n            total += _768;\n            int param_7 = _779;\n            r0 += (fa_prev_pal_texel(param_7) * _768);\n            int param_8 = _779 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _768);\n            int param_9 = _779 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _768);\n        }\n        if ((_685 < 8) && (total > 0.0f))\n        {\n            float4 _817 = total.xxxx;\n            r0 /= _817;\n            r1 /= _817;\n            r2 /= _817;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1138 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(_1138, fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _939;\n    if (has_prev)\n    {\n        _939 = _935_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _939 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _954 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1249 = _954.world_pos;\n    float4 _964 = float4(_1249, 1.0f);\n    fa_world_pos = _1249;\n    fa_world_normal = _954.world_normal;\n    fa_world_tangent = _954.world_tangent;\n    fa_vertex_color = _954.color;\n    float4 clip = mul(_964, fa_view_proj_eye());\n    float3 seen = _1249;\n    if (_118_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _954;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _998 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _998;\n        fa_vertex_color = 1.0f.xxxx;\n    }\n    float4 param_9 = clip;\n    float4 _1003 = fa_retro_snap(param_9);\n    clip = _1003;\n    float2 param_10 = _954.uv;\n    float4 param_11 = _1003;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -mul(float4(seen, 1.0f), _118_fa_light_vp).z;\n    fa_pre_r0 = float3(_118_fa_light_vp[0].x, _118_fa_light_vp[1].x, _118_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_118_fa_light_vp[0].y, _118_fa_light_vp[1].y, _118_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_118_fa_light_vp[0].z, _118_fa_light_vp[1].z, _118_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_939)\n    {\n        float4 _1067 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_964, _935_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1249 + mul(_1067, fa_prev_model()).xyz) - mul(_1067, model).xyz, 1.0f), _935_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _1198 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_1198, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_234",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "hlsl_register_t_n": 8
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
    },
    "prepass_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _149_fa_view_proj : packoffset(c0);\n    row_major float4x4 _149_fa_light_vp : packoffset(c4);\n    float4 _149_fa_uv_scale : packoffset(c8);\n    float4 _149_fa_time : packoffset(c9);\n    float4 _149_fa_lm_so : packoffset(c10);\n    float4 _149_fa_retro : packoffset(c11);\n    float4 _149_fa_weather : packoffset(c12);\n    float4 _149_fa_weather2 : packoffset(c13);\n    float4 _149_fa_wind_a : packoffset(c14);\n    float4 _149_fa_wind_b : packoffset(c15);\n    row_major float4x4 _149_fa_view_proj_r : packoffset(c16);\n    float4 _149_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _385_ambientFlat : packoffset(c0);\n    float _385_fa_pad0 : packoffset(c0.y);\n    float _385_fa_pad1 : packoffset(c0.z);\n    float _385_fa_pad2 : packoffset(c0.w);\n    float4 _385_matcapColor : packoffset(c1);\n    float4 _385_outlineColor : packoffset(c2);\n    float _385_outlineWidth : packoffset(c3);\n    float _385_fa_pad3 : packoffset(c3.y);\n    float _385_fa_pad4 : packoffset(c3.z);\n    float _385_fa_pad5 : packoffset(c3.w);\n    float4 _385_rimColor : packoffset(c4);\n    float _385_rimLift : packoffset(c5);\n    float _385_fa_pad6 : packoffset(c5.y);\n    float _385_fa_pad7 : packoffset(c5.z);\n    float _385_fa_pad8 : packoffset(c5.w);\n    float _385_rimLighting : packoffset(c6);\n    float _385_fa_pad9 : packoffset(c6.y);\n    float _385_fa_pad10 : packoffset(c6.z);\n    float _385_fa_pad11 : packoffset(c6.w);\n    float _385_rimPower : packoffset(c7);\n    float _385_fa_pad12 : packoffset(c7.y);\n    float _385_fa_pad13 : packoffset(c7.z);\n    float _385_fa_pad14 : packoffset(c7.w);\n    float4 _385_shadeColor : packoffset(c8);\n    float _385_shadeFromBase : packoffset(c9);\n    float _385_fa_pad15 : packoffset(c9.y);\n    float _385_fa_pad16 : packoffset(c9.z);\n    float _385_fa_pad17 : packoffset(c9.w);\n    float _385_shadingShift : packoffset(c10);\n    float _385_fa_pad18 : packoffset(c10.y);\n    float _385_fa_pad19 : packoffset(c10.z);\n    float _385_fa_pad20 : packoffset(c10.w);\n    float _385_shadingToony : packoffset(c11);\n    float _385_fa_pad21 : packoffset(c11.y);\n    float _385_fa_pad22 : packoffset(c11.z);\n    float _385_fa_pad23 : packoffset(c11.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _486_fa_skin_info : packoffset(c0);\n    float4 _486_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1354_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1354_fa_vel_prev_vp : packoffset(c4);\n    float4 _1354_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _254 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_254 >> 16) & 255), float((_254 >> 8) & 255), float(_254 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _927 = int(_486_fa_skin_info.y);\n    return (_927 == (-2)) ? fa_anim_header : _927;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _937 = fa_morph_header();\n    if (_937 < 0)\n    {\n        return;\n    }\n    int param = _937;\n    float4 _946 = fa_pal_texel(param);\n    int _952 = min(int(_946.x), 64);\n    int _956 = int(_946.y);\n    int _961 = max(int(_946.z), 1);\n    int _965 = int(_946.w);\n    int _968 = _965 & 1;\n    int _969 = 1 + _968;\n    int _973 = _969 + ((_965 >> 1) & 1);\n    if (gl_VertexIndex >= _956)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _1012;\n    for (int i = 0; i < _952; i++)\n    {\n        int param_1 = (_937 + 1) + (i >> 1);\n        float4 _1007 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1012 = _1007.xy;\n        }\n        else\n        {\n            _1012 = _1007.zw;\n        }\n        int _1030 = ((int(_1012.x) * _956) + gl_VertexIndex) * _973;\n        int param_2 = _1030;\n        int param_3 = _961;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1012.y);\n        if (shading)\n        {\n            if (_968 != 0)\n            {\n                int param_4 = _1030 + 1;\n                int param_5 = _961;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _1012.y);\n            }\n            if ((_965 & 2) != 0)\n            {\n                int param_6 = _1030 + _969;\n                int param_7 = _961;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _1012.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1089 = tangent;\n    float3 _1091 = _1089.xyz + dt;\n    tangent.x = _1091.x;\n    tangent.y = _1091.y;\n    tangent.z = _1091.z;\n    bool _1105;\n    if (shading)\n    {\n        _1105 = int(_486_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1105 = shading;\n    }\n    if (_1105)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_965 & 2) != 0)\n        {\n            float4 _1121 = tangent;\n            float4 _1123 = tangent;\n            float4 _1128 = tangent;\n            float3 _1130 = _1128.xyz * rsqrt(max(dot(_1121.xyz, _1123.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _1130.x;\n            tangent.y = _1130.y;\n            tangent.z = _1130.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _452 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _452) & 65535u);\n    return float((weights[i >> 1] >> _452) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_486_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _498 = int(_486_fa_skin_layout.x);\n    if (_498 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _515 = asfloat(weights[i]);\n            int _528 = base + ((int(joints[i]) + ((_515 < 0.0f) ? 256 : 0)) * 3);\n            float _531 = abs(_515);\n            int param = _528;\n            r0 += (fa_pal_texel(param) * _531);\n            int param_1 = _528 + 1;\n            r1 += (fa_pal_texel(param_1) * _531);\n            int param_2 = _528 + 2;\n            r2 += (fa_pal_texel(param_2) * _531);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _498)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _582 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_582 == 0.0f)\n            {\n                break;\n            }\n            int _593 = base + (param_6 * 3);\n            total += _582;\n            int param_7 = _593;\n            r0 += (fa_pal_texel(param_7) * _582);\n            int param_8 = _593 + 1;\n            r1 += (fa_pal_texel(param_8) * _582);\n            int param_9 = _593 + 2;\n            r2 += (fa_pal_texel(param_9) * _582);\n        }\n        if ((_498 < 8) && (total > 0.0f))\n        {\n            float4 _631 = total.xxxx;\n            r0 /= _631;\n            r1 /= _631;\n            r2 /= _631;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _149_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _308 = cross(model[1].xyz, model[2].xyz);\n    float _312 = (dot(model[0].xyz, _308) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1678 = { mul(float4(position, 1.0f), model).xyz, (((_308 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _312, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _312), texcoord0 * _149_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1678;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _156 = _149_fa_stereo.x > 0.5f;\n    bool _166;\n    if (_156)\n    {\n        _166 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _166 = _156;\n    }\n    float4x4 _168;\n    if (_166)\n    {\n        _168 = _149_fa_view_proj_r;\n    }\n    else\n    {\n        _168 = _149_fa_view_proj;\n    }\n    return _168;\n}\n\nfloat4 fa_outline_hull(VertexData v, float4 clip, inout float3 world)\n{\n    float _389 = max(_385_outlineWidth, 0.0f);\n    float _393 = length(v.world_normal);\n    if ((_389 <= 0.0f) || (_393 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / _393.xxx) * _389);\n    return mul(float4(world, 1.0f), fa_view_proj_eye());\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _184 = _149_fa_retro.x > 0.0f;\n    bool _191;\n    if (_184)\n    {\n        _191 = p.w > 0.0f;\n    }\n    else\n    {\n        _191 = _184;\n    }\n    if (_191)\n    {\n        float2 _204 = float2(_149_fa_retro.x * _149_fa_retro.y, _149_fa_retro.x) * 0.5f;\n        float4 _205 = p;\n        float _208 = p.w;\n        float _219 = p.w;\n        float2 _220 = (floor(((_205.xy / _208.xx) * _204) + 0.5f.xx) / _204) * _219;\n        p.x = _220.x;\n        p.y = _220.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _232;\n    if (_149_fa_retro.z > 0.5f)\n    {\n        _232 = uv * p.w;\n    }\n    else\n    {\n        _232 = uv;\n    }\n    return _232;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_486_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _716 = int(_486_fa_skin_layout.x);\n    if (_716 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _733 = asfloat(weights[i]);\n            int _745 = base + ((int(joints[i]) + ((_733 < 0.0f) ? 256 : 0)) * 3);\n            float _748 = abs(_733);\n            int param = _745;\n            r0 += (fa_prev_pal_texel(param) * _748);\n            int param_1 = _745 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _748);\n            int param_2 = _745 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _748);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _716)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _799 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_799 == 0.0f)\n            {\n                break;\n            }\n            int _810 = base + (param_6 * 3);\n            total += _799;\n            int param_7 = _810;\n            r0 += (fa_prev_pal_texel(param_7) * _799);\n            int param_8 = _810 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _799);\n            int param_9 = _810 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _799);\n        }\n        if ((_716 < 8) && (total > 0.0f))\n        {\n            float4 _848 = total.xxxx;\n            r0 /= _848;\n            r1 /= _848;\n            r2 /= _848;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _1157 = fa_pal_texel(param);\n    int _1162 = min(int(_1157.x), 64);\n    int _1166 = int(_1157.y);\n    int _1171 = max(int(_1157.z), 1);\n    int _1175 = int(_1157.w);\n    int _1183 = (1 + (_1175 & 1)) + ((_1175 >> 1) & 1);\n    if (gl_VertexIndex >= _1166)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _1214;\n    for (int i = 0; i < _1162; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1209 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1214 = _1209.xy;\n        }\n        else\n        {\n            _1214 = _1209.zw;\n        }\n        int param_2 = ((int(_1214.x) * _1166) + gl_VertexIndex) * _1183;\n        int param_3 = _1171;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1214.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _1250 = int(_486_fa_skin_info.z);\n    int hp = _1250;\n    if (_1250 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1556 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1556, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1358;\n    if (has_prev)\n    {\n        _1358 = _1354_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1358 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1373 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1685 = _1373.world_pos;\n    float4 _1383 = float4(_1685, 1.0f);\n    fa_world_pos = _1685;\n    fa_world_normal = _1373.world_normal;\n    fa_world_tangent = _1373.world_tangent;\n    fa_vertex_color = _1373.color;\n    float4 clip = mul(_1383, fa_view_proj_eye());\n    float3 seen = _1685;\n    if (_149_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _1373;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _1417 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _1417;\n        fa_vertex_color = 1.0f.xxxx;\n    }\n    float4 param_9 = clip;\n    float4 _1422 = fa_retro_snap(param_9);\n    clip = _1422;\n    float2 param_10 = _1373.uv;\n    float4 param_11 = _1422;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -mul(float4(seen, 1.0f), _149_fa_light_vp).z;\n    fa_pre_r0 = float3(_149_fa_light_vp[0].x, _149_fa_light_vp[1].x, _149_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_149_fa_light_vp[0].y, _149_fa_light_vp[1].y, _149_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_149_fa_light_vp[0].z, _149_fa_light_vp[1].z, _149_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1358)\n    {\n        float4 _1485 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_1383, _1354_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1685 + mul(_1485, fa_prev_model()).xyz) - mul(_1485, model).xyz, 1.0f), _1354_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1638 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1638, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_234",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "hlsl_register_t_n": 8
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
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 11,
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
