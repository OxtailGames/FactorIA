{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "1c73ed6f6adb19679bdf3914e9ccddce43b4517c51932d1154c754f8b234ef93",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstatic const LightSample _8650 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, 0 };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _501_fa_camera_pos : packoffset(c0);\n    float4 _501_fa_ambient : packoffset(c1);\n    float4 _501_fa_base_color : packoffset(c2);\n    float4 _501_fa_emissive : packoffset(c3);\n    float4 _501_fa_model_emissive : packoffset(c4);\n    float4 _501_fa_pbr : packoffset(c5);\n    float4 _501_fa_maps : packoffset(c6);\n    float4 _501_fa_fog : packoffset(c7);\n    float4 _501_fa_fog_b : packoffset(c8);\n    float4 _501_fa_fog_c : packoffset(c9);\n    float4 _501_fa_counts : packoffset(c10);\n    float4 _501_fa_env_sky : packoffset(c11);\n    float4 _501_fa_env_horizon : packoffset(c12);\n    float4 _501_fa_time : packoffset(c13);\n    float4 _501_fa_cl_vpx : packoffset(c14);\n    float4 _501_fa_cl_vpy : packoffset(c15);\n    float4 _501_fa_cl_vpw : packoffset(c16);\n    float4 _501_fa_cl_fwd : packoffset(c17);\n    float4 _501_fa_cl_grid : packoffset(c18);\n    float4 _501_fa_cl_info : packoffset(c19);\n    float4 _501_fa_layers_a : packoffset(c20);\n    float4 _501_fa_layers_b : packoffset(c21);\n    float4 _501_fa_layers_c : packoffset(c22);\n    float4 _501_fa_layers_d : packoffset(c23);\n    float4 _501_fa_ct_a : packoffset(c24);\n    float4 _501_fa_ct_b : packoffset(c25);\n    float4 _501_fa_ct_vpx : packoffset(c26);\n    float4 _501_fa_ct_vpy : packoffset(c27);\n    float4 _501_fa_ct_vpw : packoffset(c28);\n    float4 _501_fa_ct_fwd : packoffset(c29);\n    float4 _501_fa_tr_a : packoffset(c30);\n    float4 _501_fa_tr_b : packoffset(c31);\n    float4 _501_fa_probe_sh[9] : packoffset(c32);\n    float4 _501_fa_atlas : packoffset(c41);\n    float4 _501_fa_rpa_tile : packoffset(c42);\n    float4 _501_fa_rpa_pos : packoffset(c43);\n    float4 _501_fa_rpa_bx : packoffset(c44);\n    float4 _501_fa_rpa_by : packoffset(c45);\n    float4 _501_fa_rpa_bz : packoffset(c46);\n    float4 _501_fa_rpb_tile : packoffset(c47);\n    float4 _501_fa_rpb_pos : packoffset(c48);\n    float4 _501_fa_rpb_bx : packoffset(c49);\n    float4 _501_fa_rpb_by : packoffset(c50);\n    float4 _501_fa_rpb_bz : packoffset(c51);\n    float4 _501_fa_gi : packoffset(c52);\n    float4 _501_fa_gi_px : packoffset(c53);\n    float4 _501_fa_retro : packoffset(c54);\n    float4 _501_fa_retro_b : packoffset(c55);\n    float4 _501_fa_layers_e : packoffset(c56);\n    float4 _501_fa_layers_f : packoffset(c57);\n    float4 _501_fa_leaf_a : packoffset(c58);\n    float4 _501_fa_leaf_b : packoffset(c59);\n    float4 _501_fa_weather : packoffset(c60);\n    float4 _501_fa_weather2 : packoffset(c61);\n    float4 _501_fa_weather3 : packoffset(c62);\n    float4 _501_fa_weather4 : packoffset(c63);\n    float4 _501_fa_camera_pos_r : packoffset(c64);\n    float4 _501_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2307_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2307_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2307_fa_shadow_info[4] : packoffset(c20);\n    float4 _2307_fa_shadow_split : packoffset(c24);\n    float4 _2307_fa_shadow_cfg : packoffset(c25);\n    float4 _2307_fa_shadow_bias : packoffset(c26);\n    float4 _2307_fa_shadow_eye : packoffset(c27);\n    float4 _2307_fa_shadow_fwd : packoffset(c28);\n    float4 _2307_fa_shadow_lcfg : packoffset(c29);\n    float4 _2307_fa_vsm_win[12] : packoffset(c30);\n    float4 _2307_fa_vsm_ax : packoffset(c42);\n    float4 _2307_fa_vsm_ay : packoffset(c43);\n    float4 _2307_fa_vsm_az : packoffset(c44);\n    float4 _2307_fa_vsm_sel : packoffset(c45);\n    float4 _2307_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _6174_ambientFlat : packoffset(c0);\n    float _6174_fa_pad0 : packoffset(c0.y);\n    float _6174_fa_pad1 : packoffset(c0.z);\n    float _6174_fa_pad2 : packoffset(c0.w);\n    float4 _6174_matcapColor : packoffset(c1);\n    float4 _6174_outlineColor : packoffset(c2);\n    float _6174_outlineWidth : packoffset(c3);\n    float _6174_fa_pad3 : packoffset(c3.y);\n    float _6174_fa_pad4 : packoffset(c3.z);\n    float _6174_fa_pad5 : packoffset(c3.w);\n    float4 _6174_rimColor : packoffset(c4);\n    float _6174_rimLift : packoffset(c5);\n    float _6174_fa_pad6 : packoffset(c5.y);\n    float _6174_fa_pad7 : packoffset(c5.z);\n    float _6174_fa_pad8 : packoffset(c5.w);\n    float _6174_rimLighting : packoffset(c6);\n    float _6174_fa_pad9 : packoffset(c6.y);\n    float _6174_fa_pad10 : packoffset(c6.z);\n    float _6174_fa_pad11 : packoffset(c6.w);\n    float _6174_rimPower : packoffset(c7);\n    float _6174_fa_pad12 : packoffset(c7.y);\n    float _6174_fa_pad13 : packoffset(c7.z);\n    float _6174_fa_pad14 : packoffset(c7.w);\n    float4 _6174_shadeColor : packoffset(c8);\n    float _6174_shadeFromBase : packoffset(c9);\n    float _6174_fa_pad15 : packoffset(c9.y);\n    float _6174_fa_pad16 : packoffset(c9.z);\n    float _6174_fa_pad17 : packoffset(c9.w);\n    float _6174_shadingShift : packoffset(c10);\n    float _6174_fa_pad18 : packoffset(c10.y);\n    float _6174_fa_pad19 : packoffset(c10.z);\n    float _6174_fa_pad20 : packoffset(c10.w);\n    float _6174_shadingToony : packoffset(c11);\n    float _6174_fa_pad21 : packoffset(c11.y);\n    float _6174_fa_pad22 : packoffset(c11.z);\n    float _6174_fa_pad23 : packoffset(c11.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t10);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t11);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t12);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t13);\nTexture2D<float4> fa_probe_atlas : register(t9);\nTexture2D<float4> shadeTex : register(t8);\nSamplerState shadeTex_smp : register(s4);\nTexture2D<float4> matcapTex : register(t6);\nSamplerState matcapTex_smp : register(s2);\nTexture2D<float4> rimTex : register(t7);\nSamplerState rimTex_smp : register(s3);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _6392;\n    if (_501_fa_retro_b.z > 0.5f)\n    {\n        _6392 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6392 = uv;\n    }\n    return _6392;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1576 = _501_fa_cl_info.x < 0.0f;\n    bool _1583;\n    if (!_1576)\n    {\n        _1583 = _501_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1583 = _1576;\n    }\n    bool _1591;\n    if (!_1583)\n    {\n        _1591 = _501_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1591 = _1583;\n    }\n    bool _1598;\n    if (!_1591)\n    {\n        _1598 = _501_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1598 = _1591;\n    }\n    bool _1605;\n    if (!_1598)\n    {\n        _1605 = _501_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1605 = _1598;\n    }\n    if (_1605)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1615 = float4(world_pos, 1.0f);\n    float _1621 = dot(_501_fa_cl_vpw, _1615);\n    if (!(_1621 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1643 = float2(dot(_501_fa_cl_vpx, _1615), dot(_501_fa_cl_vpy, _1615)) / _1621.xx;\n    int _1647 = int(_501_fa_cl_grid.x);\n    int _1651 = int(_501_fa_cl_grid.y);\n    int param = (int(_501_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_501_fa_cl_fwd.xyz, world_pos) + _501_fa_cl_fwd.w, _501_fa_cl_grid.w) / _501_fa_cl_grid.w) * _501_fa_cl_grid.z)), 0, int(_501_fa_cl_info.y) - 1) * _1651) + clamp(int(floor(((_1643.y * 0.5f) + 0.5f) * _501_fa_cl_grid.y)), 0, _1651 - 1)) * _1647)) + clamp(int(floor(((_1643.x * 0.5f) + 0.5f) * _501_fa_cl_grid.x)), 0, _1647 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1727 = fa_cluster_texel(param);\n    return int2(int(_1727.x), int(_1727.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _5886 = dot(_501_fa_ct_fwd.xyz, world_pos) + _501_fa_ct_fwd.w;\n    float _5889 = fwidth(_5886);\n    bool _5892 = _501_fa_ct_b.y > 0.5f;\n    bool _5899;\n    if (!_5892)\n    {\n        _5899 = _501_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _5899 = _5892;\n    }\n    if (_5899)\n    {\n        fa_rt_slope = min(1.5f * _5889, 0.100000001490116119384765625f * _5886);\n    }\n    fa_cl_ndir = int(_501_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _5914 = fa_cluster_lookup(param);\n    fa_cl_slot = _5914.x;\n    fa_cl_local = _5914.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _6376 = fa_linear_to_srgb(param);\n        c = _6376;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _6384 = fa_srgb_to_linear(param_1);\n            c = _6384;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _410;\n    if (i.front_facing)\n    {\n        _410 = i.world_normal;\n    }\n    else\n    {\n        _410 = -i.world_normal;\n    }\n    float3 _434 = normalize(i.world_tangent.xyz - (_410 * dot(_410, i.world_tangent.xyz)));\n    float3 _461 = normalize(((_434 * m.x) + ((cross(_410, _434) * i.world_tangent.w) * m.y)) + (_410 * m.z));\n    float3 _464;\n    if (i.front_facing)\n    {\n        _464 = _461;\n    }\n    else\n    {\n        _464 = -_461;\n    }\n    return _464;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _501_fa_env_horizon.w);\n    float param = _501_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _6537 = fa_tex_fix(param_2, param_3);\n    float4 _8581 = base_t;\n    _8581.x = _6537.x;\n    _8581.y = _6537.y;\n    _8581.z = _6537.z;\n    base_t = _8581;\n    float4 _6551 = (_8581 * _501_fa_base_color) * i.vertex_color;\n    float3 _8328 = i.world_normal;\n    float2 _8351 = 0.0f.xx;\n    if (_501_fa_maps.z > 0.5f)\n    {\n        float param_4 = _501_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _501_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _6586 = fa_tex_fix(param_6, param_7);\n        float3 m = (_6586 * 2.0f) - 1.0f.xxx;\n        bool _6593 = _501_fa_layers_f.w > 0.5f;\n        bool _6600;\n        if (_6593)\n        {\n            _6600 = _501_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _6600 = _6593;\n        }\n        if (_6600)\n        {\n            _8351 = m.xy;\n        }\n        else\n        {\n            float3 _6609 = m;\n            float2 _6611 = _6609.xy * _501_fa_maps.x;\n            float3 _8589 = _6609;\n            _8589.x = _6611.x;\n            _8589.y = _6611.y;\n            m = _8589;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _8589;\n            _8328 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _501_fa_env_horizon.w);\n    float param_10 = _501_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _6641 = fa_tex_fix(param_12, param_13);\n    float4 _8592 = mrt;\n    _8592.x = _6641.x;\n    _8592.y = _6641.y;\n    _8592.z = _6641.z;\n    mrt = _8592;\n    float4 _6671 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _501_fa_env_horizon.w);\n    float param_14 = _501_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _6671.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _6682 = fa_tex_fix(param_16, param_17);\n    float param_18 = _501_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _501_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _6714 = fa_tex_fix(param_20, param_21);\n    float _8333 = _501_fa_layers_a.x;\n    float _8334 = _501_fa_layers_a.y;\n    float _8337 = _501_fa_layers_a.z;\n    float _8336 = _501_fa_layers_b.w;\n    float _8339 = _501_fa_layers_c.x;\n    if (_501_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_501_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _8333 *= _6682.y;\n            _8334 *= _6682.z;\n            _8336 *= _6671.w;\n        }\n        if (_501_fa_layers_c.z > 1.5f)\n        {\n            _8337 *= mrt.x;\n            _8339 *= mrt.w;\n        }\n    }\n    Surface _8378 = { _6551.xyz, _6551.w, _8328, clamp(_501_fa_pbr.x * _6641.z, 0.0f, 1.0f), clamp(_501_fa_pbr.y * _6641.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_501_fa_maps.y * (_6682.x - 1.0f)), _501_fa_emissive.xyz + (_501_fa_model_emissive.xyz * _6714), _8333, _8334, _501_fa_layers_b.xyz, _8336, _8337, _501_fa_layers_a.w, _8339, _501_fa_layers_c.y, _501_fa_layers_d.xyz, _501_fa_tr_a.x, _501_fa_tr_a.y, _501_fa_tr_b.xyz, _501_fa_tr_a.z, _501_fa_layers_e.x, _501_fa_layers_e.y, _501_fa_layers_e.z, _501_fa_layers_f.xyz, _501_fa_layers_e.w, _8351 };\n    return _8378;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n    float3 _6101 = normalize(s.normal);\n    float3 _6114 = normalize(float3(i.view_dir.z, 0.0f, -i.view_dir.x) + float3(9.9999997473787516355514526367188e-06f, 0.0f, 0.0f));\n    toonShade = shadeTex.SampleBias(shadeTex_smp, i.uv, _501_fa_env_horizon.w).xyz;\n    toonMatcap = matcapTex.SampleBias(matcapTex_smp, (float2(dot(_6114, _6101), -dot(cross(i.view_dir, _6114), _6101)) * 0.49500000476837158203125f) + 0.5f.xx, _501_fa_env_horizon.w).xyz;\n    toonRim = rimTex.SampleBias(rimTex_smp, i.uv, _501_fa_env_horizon.w).xyz;\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1800 = rect.zw - rect.xy;\n    float2 _1804 = _1800 * atlas;\n    float2 _1808 = ddx * _1804;\n    float2 _1812 = ddy * _1804;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1800), clamp(0.5f * log2(max(max(dot(_1808, _1808), dot(_1812, _1812)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1845 = _501_fa_counts.y < 0.5f;\n    bool _1852;\n    if (!_1845)\n    {\n        _1852 = _501_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1852 = _1845;\n    }\n    if (_1852)\n    {\n        return;\n    }\n    float3 _1858 = ddx(world_pos);\n    float3 _1861 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1865 = fa_cluster_texel(param);\n    int _1869 = int(_1865.w);\n    if (_1869 < 1)\n    {\n        return;\n    }\n    int _1879 = int(_501_fa_counts.y + 0.5f);\n    int param_1 = _1879;\n    float4 _1883 = fa_light_texel(param_1);\n    float2 _1886 = _1883.yz;\n    int _1890 = int(_1883.w);\n    int param_2 = _1879 + 1;\n    float4 _1895 = fa_light_texel(param_2);\n    float _1896 = _1895.x;\n    int _1902 = int(_501_fa_counts.w + 0.5f) - 1;\n    int _1906 = int(_1865.z);\n    float3 _2171;\n    for (int k = 0; k < _1869; k++)\n    {\n        int _1919 = _1906 + k;\n        int param_3 = _1890 + (_1919 >> 2);\n        int _1936 = (_1879 + 2) + (int(fa_light_texel(param_3)[_1919 & 3]) * 7);\n        int param_4 = _1936 + 6;\n        float4 _1941 = fa_light_texel(param_4);\n        if (((int(_1941.w + 0.5f) >> _1902) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1936;\n        float4 _1956 = fa_light_texel(param_5);\n        int param_6 = _1936 + 1;\n        float4 _1961 = fa_light_texel(param_6);\n        int param_7 = _1936 + 2;\n        float4 _1966 = fa_light_texel(param_7);\n        float3 _1969 = _1956.xyz;\n        float _1974 = dot(_1969, world_pos) + _1956.w;\n        float3 _1976 = _1961.xyz;\n        float _1981 = dot(_1976, world_pos) + _1961.w;\n        float3 _1983 = _1966.xyz;\n        float _1988 = dot(_1983, world_pos) + _1966.w;\n        bool _1993 = abs(_1974) > 0.5f;\n        bool _2001;\n        if (!_1993)\n        {\n            _2001 = abs(_1981) > 0.5f;\n        }\n        else\n        {\n            _2001 = _1993;\n        }\n        bool _2009;\n        if (!_2001)\n        {\n            _2009 = abs(_1988) > 0.5f;\n        }\n        else\n        {\n            _2009 = _2001;\n        }\n        if (_2009)\n        {\n            continue;\n        }\n        float _2024 = clamp(dot(geo_normal, normalize(_1983)) * _1941.z, 0.0f, 1.0f);\n        if (_2024 <= 0.0f)\n        {\n            continue;\n        }\n        float _2044 = (clamp((0.5f - abs(_1988)) * 10.0f, 0.0f, 1.0f) * _2024) * _1941.x;\n        float2 _2052 = float2(_1974 + 0.5f, 0.5f - _1981);\n        float2 _2062 = float2(dot(_1969, _1858), dot(_1976, _1858));\n        float2 _2072 = float2(dot(_1969, _1861), dot(_1976, _1861));\n        int param_8 = _1936 + 5;\n        float4 _2077 = fa_light_texel(param_8);\n        int param_9 = _1936 + 3;\n        float4 _2082 = fa_light_texel(param_9);\n        int param_10 = _1936 + 4;\n        float4 _2087 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2077.xyz;\n        bool _2097 = _2082.z > _2082.x;\n        if (_2097)\n        {\n            float4 param_11 = _2082;\n            float2 param_12 = _2052;\n            float2 param_13 = _1886;\n            float2 param_14 = _2062;\n            float2 param_15 = _2072;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1896 > 0.5f) && (_1896 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2123 = fa_dc_to_linear(param_16);\n                float4 _8429 = tx;\n                _8429.x = _2123.x;\n                _8429.y = _2123.y;\n                _8429.z = _2123.z;\n                tx = _8429;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2044 * tex_a) * _2077.w, 0.0f, 1.0f).xxx);\n        if (_2087.z > _2087.x)\n        {\n            float4 param_17 = _2087;\n            float2 param_18 = _2052;\n            float2 param_19 = _1886;\n            float2 param_20 = _2062;\n            float2 param_21 = _2072;\n            float4 _2167 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1896 > 1.5f)\n            {\n                float3 param_22 = _2167.xyz;\n                float3 _2177 = fa_dc_to_srgb(param_22);\n                _2171 = _2177;\n            }\n            else\n            {\n                _2171 = _2167.xyz;\n            }\n            float3 _2186 = (_2171 * 2.0f) - 1.0f.xxx;\n            float2 _2191 = _2186.xy * _1941.y;\n            float3 _2213 = (normalize(_1969) * _2191.x) + (normalize(_1976) * _2191.y);\n            float3 _2216 = normalize(normal);\n            normal = normalize(lerp(_2216, normalize((_2216 * max(_2186.z, 0.0500000007450580596923828125f)) + (_2213 - (_2216 * dot(_2216, _2213)))), clamp(_2044 * (_2097 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _7048 = ix < org.x;\n    bool _7057;\n    if (!_7048)\n    {\n        _7057 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _7057 = _7048;\n    }\n    bool _7065;\n    if (!_7057)\n    {\n        _7065 = iz < org.y;\n    }\n    else\n    {\n        _7065 = _7057;\n    }\n    bool _7074;\n    if (!_7065)\n    {\n        _7074 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _7074 = _7065;\n    }\n    if (_7074)\n    {\n        return 0.0f;\n    }\n    int _7084 = ((ix & 31) * 32) + (iz & 31);\n    int _7089 = base + (_7084 >> 2);\n    float4 _7100 = fa_light_tex.Load(int3(int2(_7089 & 1023, _7089 >> 10), 0));\n    int _7103 = _7084 & 3;\n    float _7107;\n    if (_7103 == 0)\n    {\n        _7107 = _7100.x;\n    }\n    else\n    {\n        float _7115;\n        if (_7103 == 1)\n        {\n            _7115 = _7100.y;\n        }\n        else\n        {\n            float _7123;\n            if (_7103 == 2)\n            {\n                _7123 = _7100.z;\n            }\n            else\n            {\n                _7123 = _7100.w;\n            }\n            _7115 = _7123;\n        }\n        _7107 = _7115;\n    }\n    return float(y < (_7107 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_501_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _7153 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _7158 = _7153.xz - 0.5f.xx;\n    float2 _7161 = floor(_7158);\n    float2 _7165 = _7158 - _7161;\n    int _7169 = int(_7161.x);\n    int _7173 = int(_7161.y);\n    int _7177 = int(_501_fa_weather3.x);\n    int2 _7185 = int2(int(_501_fa_weather3.y), int(_501_fa_weather3.z));\n    int param = _7169;\n    int param_1 = _7173;\n    float _7193 = _7153.y;\n    float param_2 = _7193;\n    int param_3 = _7177;\n    int2 param_4 = _7185;\n    int _7201 = _7169 + 1;\n    int param_5 = _7201;\n    int param_6 = _7173;\n    float param_7 = _7193;\n    int param_8 = _7177;\n    int2 param_9 = _7185;\n    int _7215 = _7173 + 1;\n    int param_10 = _7169;\n    int param_11 = _7215;\n    float param_12 = _7193;\n    int param_13 = _7177;\n    int2 param_14 = _7185;\n    int param_15 = _7201;\n    int param_16 = _7215;\n    float param_17 = _7193;\n    int param_18 = _7177;\n    int2 param_19 = _7185;\n    float _7245 = _7165.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _7245), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _7245), _7165.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _501_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _6835 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _6845 = _6835 + dot(_6835, _6835.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_6845.x + _6845.y) * _6845.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _6859 = floor(p);\n    float2 _6862 = frac(p);\n    float2 _6870 = (_6862 * _6862) * (3.0f.xx - (_6862 * 2.0f));\n    float2 _6875 = mod(_6859, period.xx);\n    float2 _6882 = mod(_6859 + 1.0f.xx, period.xx);\n    float2 param = _6875;\n    float2 param_1 = float2(_6882.x, _6875.y);\n    float _6894 = _6870.x;\n    float2 param_2 = float2(_6875.x, _6882.y);\n    float2 param_3 = _6882;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _6894), lerp(fa_hash21(param_2), fa_hash21(param_3), _6894), _6870.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _6937 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_6937 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _6945 = xz * 3.0f;\n    float2 _6951 = mod(floor(_6945), 3840.0f.xx);\n    float2 param = _6951 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _6969 = frac(_6945) - 0.5f.xx;\n    float2 param_1 = _6951 + 3.0f.xx;\n    float2 param_2 = _6951 + 29.0f.xx;\n    float2 _6987 = _6969 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _6951 + 17.0f.xx;\n    float _6999 = frac((_501_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _7002 = length(_6987);\n    float _7007 = _7002 - (_6999 * 0.3499999940395355224609375f);\n    return (_6987 / max(_7002, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_7007 * 70.0f) * (((1.0f - _6999) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_7007)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_6969.x), abs(_6969.y))))) * _6937);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _7261 = clamp(_501_fa_weather.x, 0.0f, 1.0f);\n    float wet = _7261;\n    float _7265 = clamp(_501_fa_weather.y, 0.0f, 1.0f);\n    float snow = _7265;\n    float _7269 = clamp(_501_fa_weather.w, 0.0f, 1.0f);\n    float pud = _7269;\n    if (((_7261 <= 0.0f) && (_7265 <= 0.0f)) && (_7269 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _7287 = 1.0f - fa_shelter(param);\n    float _7289 = wet;\n    float _7290 = _7289 * _7287;\n    wet = _7290;\n    float _7292 = snow;\n    float _7293 = _7292 * _7287;\n    snow = _7293;\n    float _7295 = pud;\n    float _7296 = _7295 * _7287;\n    pud = _7296;\n    if (((_7290 <= 0.0f) && (_7293 <= 0.0f)) && (_7296 <= 0.0f))\n    {\n        return;\n    }\n    float3 _7311 = s.normal;\n    float _7315 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_7311).y);\n    float _7318 = s.metallic;\n    float _7320 = 1.0f - clamp(_7318, 0.0f, 1.0f);\n    float _7324 = 1.0f - _7315;\n    float _7325 = wet * _7324;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _7325) * _7320));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _7325);\n    float _7348 = (0.300000011920928955078125f * _7325) * _7320;\n    if (_7348 > s.clearcoat)\n    {\n        s.clearcoat = _7348;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _7361;\n    if (pud > 0.0f)\n    {\n        _7361 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _7361 = 0.0f;\n    }\n    if (_7361 > 0.0f)\n    {\n        float2 _7379 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _7379 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_7379 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _7413 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _7361) * _7324;\n        if (_7413 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _7413.xxx);\n            float _7428 = clamp(_501_fa_weather2.x, 0.0f, 1.0f);\n            if (_7428 > 0.0f)\n            {\n                float2 param_5 = _7379;\n                float param_6 = _7428;\n                float param_7 = fa_footprint;\n                float2 _7440 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_7440.x, 0.0f, _7440.y) * _7413);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _7413));\n            s.metallic *= (1.0f - _7413);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _7413);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _7413);\n            s.clearcoat = max(s.clearcoat, _7413);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_501_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_7315 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _7324;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _7315);\n    s.clearcoat *= _7324;\n}\n\nfloat3 fa_param_color(float3 c)\n{\n    float3 _477 = max(c, 0.0f.xxx);\n    float3 _497 = lerp(pow((_477 + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), _477 * 0.077399380505084991455078125f.xxx, step(_477, 0.040449999272823333740234375f.xxx));\n    bool3 _511 = (_501_fa_retro.z > 0.5f).xxx;\n    return float3(_511.x ? _497.x : c.x, _511.y ? _497.y : c.y, _511.z ? _497.z : c.z);\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return _8650;\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_501_fa_cl_info.x) + int(_501_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_501_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5857;\n    if (fa_lm.z > 0.5f)\n    {\n        _5857 = 0.0f;\n    }\n    else\n    {\n        _5857 = 1.0f - clamp(_501_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _5867 = _5857 < 1.0f;\n    bool _5873;\n    if (_5867)\n    {\n        int param = li;\n        _5873 = fa_light_baked(param);\n    }\n    else\n    {\n        _5873 = _5867;\n    }\n    return _5873 ? _5857 : 1.0f;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _805 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _818 = (c - (ru * hx)) - p;\n        float3 _824 = ru * (2.0f * hx);\n        float _830 = max(dot(_824, _824), 9.9999999392252902907785028219223e-09f);\n        float _834 = dot(_818, _824);\n        float t = clamp((-_834) / _830, 0.0f, 1.0f);\n        if (_805)\n        {\n            float _849 = dot(r, _824);\n            float _855 = _830 - (_849 * _849);\n            if (abs(_855) > (9.9999997473787516355514526367188e-06f * _830))\n            {\n                t = clamp(((dot(r, _818) * _849) - _834) / _855, 0.0f, 1.0f);\n            }\n        }\n        return (p + _818) + (_824 * t);\n    }\n    float3 q = p;\n    float _887 = dot(r, axis);\n    bool _895;\n    if (_805)\n    {\n        _895 = abs(_887) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _895 = _805;\n    }\n    if (_895)\n    {\n        float _905 = dot(c - p, axis) / _887;\n        if (_905 > 0.0f)\n        {\n            q = p + (r * _905);\n        }\n    }\n    float3 _918 = q - c;\n    float2 xy = float2(dot(_918, ru), dot(_918, uu));\n    if (shape > 0.5f)\n    {\n        float _933 = length(xy);\n        if (_933 > hx)\n        {\n            xy *= (hx / _933);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _687_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _687_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _725 = dot(d, right);\n    float _729 = dot(d, up);\n    float _740;\n    if (((_725 * _725) + (_729 * _729)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _740 = atan2(_729, _725) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _740 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_740 - floor(_740)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _517 = abs(d);\n    float _519 = _517.x;\n    float _521 = _517.y;\n    bool _522 = _519 >= _521;\n    bool _530;\n    if (_522)\n    {\n        _530 = _519 >= _517.z;\n    }\n    else\n    {\n        _530 = _522;\n    }\n    int _531;\n    if (_530)\n    {\n        _531 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _545;\n        if (_521 >= _517.z)\n        {\n            _545 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _545 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _531 = _545;\n    }\n    return _531;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _971 = fa_light_base(param);\n    bool _975 = _501_fa_ambient.w > 4.5f;\n    int param_1 = _971;\n    float4 _979 = fa_light_texel(param_1);\n    int param_2 = _971 + 1;\n    float4 _984 = fa_light_texel(param_2);\n    float _987 = _984.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _997 = _975 && (_987 > 2.5f);\n    fa_light_is_area = _997;\n    bool _999 = _987 < 0.5f;\n    float3 l;\n    if (_999)\n    {\n        l = normalize(_979.xyz);\n        if (_975)\n        {\n            int param_3 = _971 + 6;\n            float4 _1013 = fa_light_texel(param_3);\n            if (_1013.z > 0.5f)\n            {\n                int param_4 = _971 + 4;\n                float4 _1023 = fa_light_texel(param_4);\n                int param_5 = _971 + 5;\n                float4 _1028 = fa_light_texel(param_5);\n                float2 param_6 = _1013.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1023.xyz) * _1023.w, (-dot(world_pos, _1028.xyz)) * _1028.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1058 = _979.xyz;\n        float3 _1060 = _1058 - world_pos;\n        float3 to_light = _1060;\n        float _1063 = length(_1060);\n        float reach = _1063;\n        bool front = true;\n        if (_997)\n        {\n            int param_8 = _971 + 7;\n            reach = max(_1063 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _971 + 4;\n            float4 _1087 = fa_light_texel(param_9);\n            int param_10 = _971 + 5;\n            float4 _1092 = fa_light_texel(param_10);\n            int param_11 = _971 + 6;\n            float4 _1097 = fa_light_texel(param_11);\n            float _1098 = _1097.w;\n            int param_12 = _971 + 2;\n            float3 _1105 = normalize(fa_light_texel(param_12).xyz);\n            bool _1107 = _1098 > 1.5f;\n            bool _1115;\n            if (!_1107)\n            {\n                _1115 = dot(_1105, to_light) < 0.0f;\n            }\n            else\n            {\n                _1115 = _1107;\n            }\n            front = _1115;\n            float3 r = 0.0f.xxx;\n            bool _1121 = _501_fa_stereo_px.x > 0.0f;\n            bool _1132;\n            if (_1121)\n            {\n                _1132 = gl_FragCoord.x >= _501_fa_stereo_px.x;\n            }\n            else\n            {\n                _1132 = _1121;\n            }\n            float4 _1133;\n            if (_1132)\n            {\n                _1133 = _501_fa_camera_pos_r;\n            }\n            else\n            {\n                _1133 = _501_fa_camera_pos;\n            }\n            float3 _1146 = _1133.xyz - world_pos;\n            bool _1150 = dot(n, n) > 0.5f;\n            bool _1158;\n            if (_1150)\n            {\n                _1158 = dot(_1146, _1146) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1158 = _1150;\n            }\n            if (_1158)\n            {\n                r = reflect(-normalize(_1146), normalize(n));\n            }\n            float3 param_13 = _1058;\n            float3 param_14 = _1105;\n            float3 param_15 = _1087.xyz;\n            float3 param_16 = _1092.xyz;\n            float param_17 = _1087.w;\n            float param_18 = _1092.w;\n            float param_19 = _1098;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1194 = length(to_light);\n        dist = _1194;\n        l = to_light / max(_1194, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1208 = reach / max(_979.w, 0.001000000047497451305389404296875f);\n        float _1214 = clamp(1.0f - (_1208 * _1208), 0.0f, 1.0f);\n        float _1216;\n        if (front)\n        {\n            _1216 = _1214 * _1214;\n        }\n        else\n        {\n            _1216 = 0.0f;\n        }\n        atten = _1216;\n        bool _1227 = _987 < 2.5f;\n        if ((_987 > 1.5f) && _1227)\n        {\n            int param_22 = _971 + 2;\n            float4 _1235 = fa_light_texel(param_22);\n            float _1245 = _1235.w;\n            int param_23 = _971 + 3;\n            float4 _1250 = fa_light_texel(param_23);\n            float _1251 = _1250.x;\n            float cos_inner = _1251;\n            if (_1251 > 1.5f)\n            {\n                cos_inner = lerp(_1245, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1245, cos_inner, dot(-l, normalize(_1235.xyz)));\n        }\n        if (_975 && (_987 < 1.5f))\n        {\n            int param_24 = _971 + 6;\n            float4 _1275 = fa_light_texel(param_24);\n            if (_1275.z > 0.5f)\n            {\n                float3 _1283 = -to_light;\n                int param_25 = _971 + 4;\n                int param_26 = _971 + 5;\n                float3 _1297 = fa_light_texel(param_25).xyz;\n                float3 _1301 = fa_light_texel(param_26).xyz;\n                float3 _1310 = float3(dot(_1283, _1297), dot(_1283, _1301), dot(_1283, cross(_1297, _1301)));\n                float3 param_27 = _1310;\n                int _1314 = fa_cube_face(param_27);\n                int param_28 = _1314;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1341 = float2(dot(_1310, cross(param_29, param_30)), dot(_1310, param_30)) / max(dot(_1310, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1345 = _1314 / 3;\n                float2 param_31 = _1275.xy + (float2(float(_1314 - (_1345 * 3)), float(_1345)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1341.x), 0.5f - (0.5f * _1341.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _971 + 7;\n            float4 _1375 = fa_light_texel(param_33);\n            if (_1375.z > 0.5f)\n            {\n                int param_34 = _971 + 2;\n                int param_35 = _971 + 4;\n                int param_36 = _971 + 5;\n                float2 param_37 = _1375.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_975 && _1227)\n            {\n                int param_42 = _971 + 6;\n                float4 _1422 = fa_light_texel(param_42);\n                int param_43 = _971 + 7;\n                float4 _1427 = fa_light_texel(param_43);\n                bool _1430 = _1422.z > 0.5f;\n                bool _1437;\n                if (!_1430)\n                {\n                    _1437 = _1427.z > 0.5f;\n                }\n                else\n                {\n                    _1437 = _1430;\n                }\n                if (_1437)\n                {\n                    int param_44 = _971 + 2;\n                    float4 _1444 = fa_light_texel(param_44);\n                    float3 _1448 = normalize(_1444.xyz);\n                    int param_45 = _971 + 4;\n                    float4 _1453 = fa_light_texel(param_45);\n                    int param_46 = _971 + 5;\n                    float4 _1458 = fa_light_texel(param_46);\n                    if (_1430)\n                    {\n                        float3 _1466 = -to_light;\n                        float _1473 = _1444.w;\n                        float _1489 = 0.5f / max(dot(_1466, _1448) * (sqrt(max(1.0f - (_1473 * _1473), 0.0f)) / max(_1473, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1422.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1466, _1453.xyz) * _1489), 0.5f - (dot(_1466, _1458.xyz) * _1489));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1427.z > 0.5f)\n                    {\n                        float2 param_49 = _1427.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1448;\n                        float3 param_52 = _1453.xyz;\n                        float3 param_53 = _1458.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _8275 = _984.xyz * atten;\n    if (_975)\n    {\n        _8275 *= fa_light_tint;\n    }\n    int _1558;\n    if (_999)\n    {\n        _1558 = 0;\n    }\n    else\n    {\n        _1558 = ((_987 > 1.5f) && (_987 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _8286 = { l, _8275, atten, 1.0f, dist, _1558 };\n    return _8286;\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _5943 = n < 0;\n    bool _5950;\n    if (!_5943)\n    {\n        _5950 = n >= fa_light_count();\n    }\n    else\n    {\n        _5950 = _5943;\n    }\n    if (_5950)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _5958 = fa_cl_light(param);\n    int param_1 = _5958;\n    float _5962 = fa_baked_keep(param_1);\n    if (_5962 <= 0.0f)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _5958;\n    float3 param_3 = i.world_pos;\n    float3 param_4 = i.world_normal;\n    LightSample _5978 = fa_light_sample_n(param_2, param_3, param_4);\n    LightSample _8318 = { _5978.direction, _5978.color * _5962, _5978.attenuation * _5962, _5978.shadow, _5978._distance, _5978.type };\n    return _8318;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _4911 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _4914 = _4911.w > 0.5f;\n    bool _4924;\n    if (_4914)\n    {\n        _4924 = abs(d - _4911.x) <= tol;\n    }\n    else\n    {\n        _4924 = _4914;\n    }\n    if (_4924)\n    {\n        best = min(best, mod(floor(_4911.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3142 = int(face.y + 0.5f);\n    int _3153 = 32 >> _3142;\n    int _3156 = 32 >> ((want < _3142) ? _3142 : want);\n    int n = _3156;\n    float2 _3168 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3180 = int2(clamp(floor(_3168 * float(_3156)), 0.0f.xx, float(_3156 - 1).xx));\n    int2 page = _3180;\n    int _3198 = (((((_3153 * _3153) - (_3156 * _3156)) * 4) / 3) + (_3180.y * _3156)) + _3180.x;\n    int param = int(face.x + 0.5f) + (_3198 >> 2);\n    float4 _3208 = fa_light_texel(param);\n    int _3211 = _3198 & 3;\n    float _3215;\n    if (_3211 == 0)\n    {\n        _3215 = _3208.x;\n    }\n    else\n    {\n        float _3223;\n        if (_3211 == 1)\n        {\n            _3223 = _3208.y;\n        }\n        else\n        {\n            float _3231;\n            if (_3211 == 2)\n            {\n                _3231 = _3208.z;\n            }\n            else\n            {\n                _3231 = _3208.w;\n            }\n            _3223 = _3231;\n        }\n        _3215 = _3223;\n    }\n    if (_3215 < 0.5f)\n    {\n        return -1;\n    }\n    int _3250 = int(_3215 + 0.5f);\n    int _3254 = (_3250 >> 14) & 15;\n    int _3256 = 32 >> _3254;\n    n = _3256;\n    float _3259 = float(_3256);\n    page = int2(clamp(floor(_3168 * _3259), 0.0f.xx, float(_3256 - 1).xx));\n    int _3271 = (_3250 & 16383) - 1;\n    int _3276 = int(_2307_fa_vsm_az.w + 0.5f);\n    float _3287 = ((2.0f * face.z) * q.z) / (_3259 * 128.0f);\n    float _3292;\n    if (biases.y > 0.0f)\n    {\n        _3292 = biases.y;\n    }\n    else\n    {\n        _3292 = 1.5f * _3287;\n    }\n    float3 _3306 = q + (dq * _3292);\n    float _3314 = _3306.z;\n    int _3334 = _3271 / _3276;\n    float2 _3344 = float2(float(_3271 - (_3334 * _3276)), float(_3334)) * 136.0f;\n    uv = ((_3344 + 4.0f.xx) + clamp(((((_3306.xy / ((2.0f * face.z) * max(_3314, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2307_fa_vsm_atlas.xy;\n    rect = float4((_3344 + 0.5f.xx) / _2307_fa_vsm_atlas.xy, (_3344 + 135.5f.xx) / _2307_fa_vsm_atlas.xy);\n    float _3374;\n    if (biases.x > 0.0f)\n    {\n        _3374 = biases.x;\n    }\n    else\n    {\n        _3374 = 1.5f * _3287;\n    }\n    z = float4(_3314 - (_3374 * (1.0f + (0.5f * biases.z))), _3287, (_3287 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3250 >> 18);\n    return _3254;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2354 = fa_shadow_depth(param, param_1);\n    float _2358;\n    if (conv.x < 0.5f)\n    {\n        _2358 = _2354;\n    }\n    else\n    {\n        _2358 = (conv.y * conv.z) / (conv.z - (_2354 * (conv.z - conv.y)));\n    }\n    return _2358;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2256;\n    if (gl_FragCoord.x >= _501_fa_stereo_px.x)\n    {\n        _2256 = _501_fa_stereo_px.x;\n    }\n    else\n    {\n        _2256 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2256, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2404 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2410 = float2(cos(_2404), sin(_2404));\n    float2 dir = _2410;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2419;\n        if (k < 0.0f)\n        {\n            _2419 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2419 = k;\n        }\n        float _2442 = clamp((_2419 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2460 = sqrt((float(i) + 0.5f) * 0.0625f) * _2442;\n            float2 param_3 = uv + (dir * (_2307_fa_shadow_bias.zw * _2460));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2474 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2474 < (zr - (_2460 * plane)))\n            {\n                sum += _2474;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2502 = sum / cnt;\n        float _2512;\n        if (k < 0.0f)\n        {\n            _2512 = (-k) / max(_2502, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2512 = k;\n        }\n        fa_shadow_want = ((max(zr - _2502, 0.0f) * unit) * _2512) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2410;\n    }\n    float lit = 0.0f;\n    int _2546 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2546; i_1++)\n    {\n        float _2565 = sqrt((float(i_1) + 0.5f) / float(_2546)) * radius;\n        float2 param_7 = uv + (dir * (_2307_fa_shadow_bias.zw * _2565));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2565 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2546);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3408 = _501_fa_pbr.z < 0.5f;\n    bool _3415;\n    if (!_3408)\n    {\n        _3415 = _2307_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3415 = _3408;\n    }\n    if (_3415)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2307_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3428 = fa_light_texel(param);\n    float _3429 = _3428.x;\n    if (_3429 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3438 = int(_3429 + 0.5f);\n    int param_1 = _3438;\n    float4 _3442 = fa_light_texel(param_1);\n    int param_2 = _3438 + 1;\n    float4 _3447 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3450 = _3442.y;\n    if (_3450 > 0.0f)\n    {\n        float _3467 = 1.0f - smoothstep(0.75f * _3450, _3450, length(world - _2307_fa_shadow_eye.xyz));\n        fade = _3467;\n        if (_3467 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3475 = _3442.x;\n    bool _3476 = _3475 > 2.5f;\n    int face = 0;\n    bool _3480 = _3475 > 3.5f;\n    bool _3492;\n    if (!_3480)\n    {\n        bool _3485 = !_3476;\n        bool _3491;\n        if (_3485)\n        {\n            _3491 = _3475 > 1.5f;\n        }\n        else\n        {\n            _3491 = _3485;\n        }\n        _3492 = _3491;\n    }\n    else\n    {\n        _3492 = _3480;\n    }\n    if (_3492)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3506 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3512 = sqrt(1.0f - (_3506 * _3506));\n    int _3517 = int(_3442.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3476)\n    {\n        int param_4 = _3438 + 2;\n        float4 _3536 = fa_light_texel(param_4);\n        int param_5 = (_3438 + 3) + face;\n        float4 _3543 = fa_light_texel(param_5);\n        if (_3543.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3554 = world - lpos;\n        float3 axis;\n        if (_3480)\n        {\n            int param_6 = face;\n            float3 param_7 = _3554;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3512;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3438 + 4;\n            float3 _3584 = fa_light_texel(param_12).xyz;\n            int param_13 = _3438 + 5;\n            float3 _3590 = fa_light_texel(param_13).xyz;\n            int param_14 = _3438 + 6;\n            float3 _3596 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3554, _3584), dot(_3554, _3590), dot(_3554, _3596));\n            float3 _3616 = float3(dot(n, _3584), dot(n, _3590), dot(n, _3596));\n            axis = _3616;\n            dq = _3616 * _3512;\n        }\n        planes = _3536.xy;\n        bool _3626 = q.z < _3536.x;\n        bool _3635;\n        if (!_3626)\n        {\n            _3635 = q.z > planes.y;\n        }\n        else\n        {\n            _3635 = _3626;\n        }\n        bool _3648;\n        if (!_3635)\n        {\n            _3648 = abs(q.x) > (_3536.w * q.z);\n        }\n        else\n        {\n            _3648 = _3635;\n        }\n        bool _3661;\n        if (!_3648)\n        {\n            _3661 = abs(q.y) > (_3536.w * q.z);\n        }\n        else\n        {\n            _3661 = _3648;\n        }\n        if (_3661)\n        {\n            return 1.0f;\n        }\n        float _3668 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3447.xy, min(sqrt(1.0f - (_3668 * _3668)) / max(abs(dot(n, _3554)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3543.xy, _3536.w, 0.0f);\n        int _3741 = clamp(int(floor(log2(max(max((_2307_fa_vsm_sel.x * dot(world - _2307_fa_shadow_eye.xyz, _2307_fa_shadow_fwd.xyz)) + _2307_fa_vsm_sel.y, 0.0f) / max(_3536.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3447.z)), int(_3543.z + 0.5f), 5);\n        own = _3741;\n        bool _3746 = (_3517 == 2) && (_3741 < 5);\n        wide = _3746;\n        tries = _3746 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3755 = (_3438 + 2) + (face * 6);\n        int param_15 = _3755;\n        int param_16 = _3755 + 1;\n        int param_17 = _3755 + 3;\n        float4 _3769 = fa_light_texel(param_17);\n        int param_18 = _3755 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3755 + 5;\n        float4 _3778 = fa_light_texel(param_19);\n        float _3790 = _3778.x * max(dot(_3769, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3807 = clamp(dot(n, _3769.xyz), -1.0f, 1.0f);\n        float _3826 = min(sqrt(1.0f - (_3807 * _3807)) / max(abs(dot(n, world - lpos)) / max(dot(_3769, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3829 = _3447.y;\n        float _3831;\n        if (_3829 > 0.0f)\n        {\n            _3831 = _3829;\n        }\n        else\n        {\n            _3831 = 1.5f * _3790;\n        }\n        float4 _3851 = float4(world + (n * (_3831 * _3512)), 1.0f);\n        float _3855 = dot(_3769, _3851);\n        if (_3855 < _3778.y)\n        {\n            return 1.0f;\n        }\n        float2 _3872 = float2(dot(fa_light_texel(param_15), _3851), dot(fa_light_texel(param_16), _3851)) / _3855.xx;\n        uv = _3872;\n        bool _3877 = _3872.x < rect.x;\n        bool _3886;\n        if (!_3877)\n        {\n            _3886 = uv.x > rect.z;\n        }\n        else\n        {\n            _3886 = _3877;\n        }\n        bool _3895;\n        if (!_3886)\n        {\n            _3895 = uv.y < rect.y;\n        }\n        else\n        {\n            _3895 = _3886;\n        }\n        bool _3904;\n        if (!_3895)\n        {\n            _3904 = uv.y > rect.w;\n        }\n        else\n        {\n            _3904 = _3895;\n        }\n        if (_3904)\n        {\n            return 1.0f;\n        }\n        float _3910 = _3447.x;\n        float _3912;\n        if (_3910 > 0.0f)\n        {\n            _3912 = _3910;\n        }\n        else\n        {\n            _3912 = 1.5f * _3790;\n        }\n        z = float4(_3855 - (_3912 * (1.0f + (0.5f * _3826))), _3790, (_3790 * min(_3826, 3.0f)) * 0.5f, 0.0f);\n        planes = _3778.yz;\n    }\n    float s = -1.0f;\n    int _3952;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _3984;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3476)\n        {\n            if (wide)\n            {\n                _3952 = min((own + 2), 5);\n            }\n            else\n            {\n                _3952 = own;\n            }\n            int param_20 = _3952;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _3973 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _3973;\n            if (_3973 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _3984 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _3984 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3517;\n        float param_37 = _3442.w;\n        float param_38 = _3984;\n        float _4027 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4027 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4027;\n        if (_3476)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4047;\n    if (s < 0.0f)\n    {\n        _4047 = 1.0f;\n    }\n    else\n    {\n        _4047 = lerp(1.0f, s, fade);\n    }\n    return _4047;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _4944 = _501_fa_ct_b.w > 0.5f;\n    bool _4950;\n    if (_4944)\n    {\n        _4950 = _501_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4950 = _4944;\n    }\n    bool _4956;\n    if (_4950)\n    {\n        _4956 = _2307_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _4956 = _4950;\n    }\n    if (_4956)\n    {\n        int param = (int(_2307_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _4968 = fa_light_texel(param);\n        float _4969 = _4968.z;\n        if (_4969 > 0.5f)\n        {\n            traced = true;\n            float _4982 = dot(_501_fa_ct_fwd.xyz, world) + _501_fa_ct_fwd.w;\n            float _4988 = ((0.00200000009499490261077880859375f * _4982) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _4994 = float4(world, 1.0f);\n            float _4999 = dot(_501_fa_ct_vpw, _4994);\n            if (_4999 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5016 = float2(dot(_501_fa_ct_vpx, _4994), dot(_501_fa_ct_vpy, _4994)) / _4999.xx;\n                float _5021 = (_5016.x * 0.5f) + 0.5f;\n                float _5025;\n                if (_501_fa_ct_a.y > 0.5f)\n                {\n                    _5025 = (_5016.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5025 = 0.5f - (_5016.y * 0.5f);\n                }\n                bool _5041 = _5021 >= 0.0f;\n                bool _5047;\n                if (_5041)\n                {\n                    _5047 = _5021 < 1.0f;\n                }\n                else\n                {\n                    _5047 = _5041;\n                }\n                bool _5053;\n                if (_5047)\n                {\n                    _5053 = _5025 >= 0.0f;\n                }\n                else\n                {\n                    _5053 = _5047;\n                }\n                bool _5059;\n                if (_5053)\n                {\n                    _5059 = _5025 < 1.0f;\n                }\n                else\n                {\n                    _5059 = _5053;\n                }\n                if (_5059)\n                {\n                    int2 _5066 = int2(_501_fa_ct_a.zw);\n                    int2 _5077 = clamp(int2(float2(_5021, _5025) * _501_fa_ct_a.zw), int2(0, 0), _5066 - int2(1, 1));\n                    float _5081;\n                    if (_4969 < 1.5f)\n                    {\n                        _5081 = 1.0f;\n                    }\n                    else\n                    {\n                        _5081 = (_4969 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5096 = fa_screen_tex.Load(int3(_5077, 0));\n                    bool _5099 = _5096.w > 0.5f;\n                    bool _5109;\n                    if (_5099)\n                    {\n                        _5109 = abs(_4982 - _5096.x) <= _4988;\n                    }\n                    else\n                    {\n                        _5109 = _5099;\n                    }\n                    if (_5109)\n                    {\n                        best = mod(floor(_5096.z / _5081), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5077 + int2(-1, -1);\n                        int2 param_2 = _5066;\n                        float param_3 = _4982;\n                        float param_4 = _4988;\n                        float param_5 = _5081;\n                        float param_6 = best;\n                        float _5134 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5134;\n                        int2 param_7 = _5077 + int2(0, -1);\n                        int2 param_8 = _5066;\n                        float param_9 = _4982;\n                        float param_10 = _4988;\n                        float param_11 = _5081;\n                        float param_12 = _5134;\n                        float _5149 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5149;\n                        int2 param_13 = _5077 + int2(1, -1);\n                        int2 param_14 = _5066;\n                        float param_15 = _4982;\n                        float param_16 = _4988;\n                        float param_17 = _5081;\n                        float param_18 = _5149;\n                        float _5164 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5164;\n                        int2 param_19 = _5077 + int2(-1, 0);\n                        int2 param_20 = _5066;\n                        float param_21 = _4982;\n                        float param_22 = _4988;\n                        float param_23 = _5081;\n                        float param_24 = _5164;\n                        float _5179 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5179;\n                        int2 param_25 = _5077 + int2(1, 0);\n                        int2 param_26 = _5066;\n                        float param_27 = _4982;\n                        float param_28 = _4988;\n                        float param_29 = _5081;\n                        float param_30 = _5179;\n                        float _5194 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5194;\n                        int2 param_31 = _5077 + int2(-1, 1);\n                        int2 param_32 = _5066;\n                        float param_33 = _4982;\n                        float param_34 = _4988;\n                        float param_35 = _5081;\n                        float param_36 = _5194;\n                        float _5209 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5209;\n                        int2 param_37 = _5077 + int2(0, 1);\n                        int2 param_38 = _5066;\n                        float param_39 = _4982;\n                        float param_40 = _4988;\n                        float param_41 = _5081;\n                        float param_42 = _5209;\n                        float _5224 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5224;\n                        int2 param_43 = _5077 + int2(1, 1);\n                        int2 param_44 = _5066;\n                        float param_45 = _4982;\n                        float param_46 = _4988;\n                        float param_47 = _5081;\n                        float param_48 = _5224;\n                        float _5239 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5239;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5242 = !traced;\n    bool _5249;\n    if (!_5242)\n    {\n        _5249 = _501_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5249 = _5242;\n    }\n    if (_5249)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5262 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5262;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2295;\n    if (i == 0)\n    {\n        _2295 = _2307_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2313;\n        if (i == 1)\n        {\n            _2313 = _2307_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2321;\n            if (i == 2)\n            {\n                _2321 = _2307_fa_shadow_split.z;\n            }\n            else\n            {\n                _2321 = _2307_fa_shadow_split.w;\n            }\n            _2313 = _2321;\n        }\n        _2295 = _2313;\n    }\n    return _2295;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2611 = max(_2307_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2616 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2622 = sqrt(1.0f - (_2616 * _2616));\n    float _2630 = min(_2622 / max(_2616, 0.20000000298023223876953125f), 4.0f);\n    float _2635;\n    if (_2307_fa_shadow_bias.y > 0.0f)\n    {\n        _2635 = _2307_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2635 = 1.5f * _2307_fa_shadow_info[ci].x;\n    }\n    float4 _2660 = mul(float4(world + (n * (_2635 * _2622)), 1.0f), _2307_fa_shadow_mat[ci]);\n    rect = _2307_fa_shadow_rect[ci];\n    uv = _2660.xy;\n    z = 0.0f.xxxx;\n    float _2668 = _2660.x;\n    bool _2671 = _2668 < rect.x;\n    bool _2680;\n    if (!_2671)\n    {\n        _2680 = _2668 > rect.z;\n    }\n    else\n    {\n        _2680 = _2671;\n    }\n    bool _2689;\n    if (!_2680)\n    {\n        _2689 = _2660.y < rect.y;\n    }\n    else\n    {\n        _2689 = _2680;\n    }\n    bool _2698;\n    if (!_2689)\n    {\n        _2698 = _2660.y > rect.w;\n    }\n    else\n    {\n        _2698 = _2689;\n    }\n    bool _2705;\n    if (!_2698)\n    {\n        _2705 = _2660.z > 1.0f;\n    }\n    else\n    {\n        _2705 = _2698;\n    }\n    if (_2705)\n    {\n        return false;\n    }\n    float _2714;\n    if (_2307_fa_shadow_bias.x > 0.0f)\n    {\n        _2714 = _2307_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2714 = 1.5f * _2307_fa_shadow_info[ci].x;\n    }\n    z = float4(_2660.z - ((_2714 * (1.0f + (0.5f * _2630))) / _2611), _2307_fa_shadow_info[ci].x, _2611, ((_2307_fa_shadow_info[ci].x * min(_2630, 3.0f)) * 0.5f) / _2611);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2307_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2764 = fa_vsm_texel(param);\n    int _2767 = entry & 3;\n    float _2770;\n    if (_2767 == 0)\n    {\n        _2770 = _2764.x;\n    }\n    else\n    {\n        float _2778;\n        if (_2767 == 1)\n        {\n            _2778 = _2764.y;\n        }\n        else\n        {\n            float _2786;\n            if (_2767 == 2)\n            {\n                _2786 = _2764.z;\n            }\n            else\n            {\n                _2786 = _2764.w;\n            }\n            _2778 = _2786;\n        }\n        _2770 = _2778;\n    }\n    return _2770;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2813 = 0.125f * exp2(float(level));\n    float _2819 = exp2(float(got - level));\n    float _2842 = _2813 * _2819;\n    return float4(_2307_fa_vsm_win[got].xy + (floor((page + floor(((_2307_fa_vsm_win[level].xy - _2307_fa_vsm_win[got].xy) / _2813.xx) + 0.5f.xx)) / _2819.xx) * _2842), _2842, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2861 = 0.125f * exp2(float(level));\n    float2 _2870 = floor((at - _2307_fa_vsm_win[level].xy) / _2861.xx);\n    float _2872 = _2870.x;\n    bool _2873 = _2872 < 0.0f;\n    bool _2880;\n    if (!_2873)\n    {\n        _2880 = _2870.y < 0.0f;\n    }\n    else\n    {\n        _2880 = _2873;\n    }\n    bool _2887;\n    if (!_2880)\n    {\n        _2887 = _2872 >= 64.0f;\n    }\n    else\n    {\n        _2887 = _2880;\n    }\n    bool _2894;\n    if (!_2887)\n    {\n        _2894 = _2870.y >= 64.0f;\n    }\n    else\n    {\n        _2894 = _2887;\n    }\n    if (_2894)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _2910 = (int2(_2307_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2870)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_2910.y * 64) + _2910.x;\n    float _2922 = fa_vsm_entry(param, param_1);\n    if (_2922 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _2934 = (int(_2922 + 0.5f) >> 14) & 15;\n    if (_2934 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2934;\n        float2 param_4 = _2870;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2922);\n    }\n    return float4(_2307_fa_vsm_win[level].xy + (_2870 * _2861), _2861, _2922);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _2971 = int(found.w + 0.5f);\n    int _2979 = (_2971 & 16383) - 1;\n    int _2985 = int(_2307_fa_vsm_az.w + 0.5f);\n    float _2989 = found.z * 0.0078125f;\n    float _2994;\n    if (_2307_fa_shadow_bias.y > 0.0f)\n    {\n        _2994 = _2307_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2994 = found.z * 0.01171875f;\n    }\n    float _3007 = _2994 * b.z;\n    int _3033 = _2979 / _2985;\n    float2 _3044 = float2(float(_2979 - (_3033 * _2985)), float(_3033)) * 136.0f;\n    uv = ((_3044 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3007)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2307_fa_vsm_atlas.xy;\n    rect = float4((_3044 + 0.5f.xx) / _2307_fa_vsm_atlas.xy, (_3044 + 135.5f.xx) / _2307_fa_vsm_atlas.xy);\n    float _3078 = max(_2307_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3083;\n    if (_2307_fa_shadow_bias.x > 0.0f)\n    {\n        _3083 = _2307_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3083 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3007)) - _2307_fa_vsm_ax.w) * _2307_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3083 * (1.0f + (0.5f * b.w))) / _3078), _2989, _3078, ((_2989 * min(b.w, 3.0f)) * 0.5f) / _3078);\n    fa_vsm_fresh = float(_2971 >> 18);\n    return (_2971 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_501_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4067 = int(_2307_fa_shadow_cfg.x + 0.5f);\n    if (_4067 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4076 = _2307_fa_shadow_lcfg.y > 0.5f;\n    float _4086 = dot(world - _2307_fa_shadow_eye.xyz, _2307_fa_shadow_fwd.xyz);\n    float _4089;\n    if (_4076)\n    {\n        _4089 = _2307_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4067 - 1;\n        _4089 = fa_shadow_split_at(param);\n    }\n    if (_4086 > _4089)\n    {\n        return 1.0f;\n    }\n    int _4111 = int(_2307_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4076)\n    {\n        int _4128 = int(_2307_fa_vsm_sel.w + 0.5f);\n        float _4143 = log2(max(((_2307_fa_vsm_sel.x * _4086) + _2307_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2307_fa_vsm_sel.z;\n        int _4148 = clamp(int(floor(_4143)), 0, _4128);\n        own = _4148;\n        if (((_2307_fa_shadow_cfg.y > 0.0f) && (_4143 > 0.0f)) && (_4148 < _4128))\n        {\n            t = clamp((frac(_4143) - (1.0f - _2307_fa_shadow_cfg.y)) / _2307_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4173 = (_4111 == 2) && (own < _4128);\n        wide = _4173;\n        int _4175;\n        if (_4173)\n        {\n            _4175 = min((own + 2), _4128);\n        }\n        else\n        {\n            _4175 = own;\n        }\n        m = _4175;\n        end = _4128 + 1;\n        tries = _4128 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4191 = _4067 > 1;\n        bool _4198;\n        if (_4191)\n        {\n            _4198 = _4086 > _2307_fa_shadow_split.x;\n        }\n        else\n        {\n            _4198 = _4191;\n        }\n        if (_4198)\n        {\n            m = 1;\n        }\n        bool _4202 = _4067 > 2;\n        bool _4209;\n        if (_4202)\n        {\n            _4209 = _4086 > _2307_fa_shadow_split.y;\n        }\n        else\n        {\n            _4209 = _4202;\n        }\n        if (_4209)\n        {\n            m = 2;\n        }\n        bool _4213 = _4067 > 3;\n        bool _4220;\n        if (_4213)\n        {\n            _4220 = _4086 > _2307_fa_shadow_split.z;\n        }\n        else\n        {\n            _4220 = _4213;\n        }\n        if (_4220)\n        {\n            m = 3;\n        }\n        int _4224 = min(_4067, 4);\n        end = _4224;\n        tries = _4224;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4076)\n    {\n        pa = float4(dot(world, _2307_fa_vsm_ax.xyz), dot(world, _2307_fa_vsm_ay.xyz), dot(n, _2307_fa_vsm_ax.xyz), dot(n, _2307_fa_vsm_ay.xyz));\n        float _4260 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4266 = sqrt(1.0f - (_4260 * _4260));\n        pb = float4(dot(world, _2307_fa_vsm_az.xyz), dot(n, _2307_fa_vsm_az.xyz), _4266, min(_4266 / max(_4260, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4359;\n    int _4430;\n    float _4458;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4076)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4313 = fa_vsm_page_at(param_1, param_2);\n            float _4315 = _4313.w;\n            bool _4316 = _4315 >= 0.0f;\n            has = _4316;\n            none = (_4315 > (-1.5f)) && (!_4316);\n            if (_4316)\n            {\n                float4 param_3 = _4313;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4336 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4336;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4352 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4352;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4359 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4359 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4111;\n            float param_25 = _2307_fa_shadow_cfg.w;\n            float param_26 = _4359;\n            float _4401 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4401;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4430 = end;\n            }\n            else\n            {\n                _4430 = m + 1;\n            }\n            m = _4430;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4076)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2307_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4458 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4458 = _2307_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4477 = _2307_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4458, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4086 - (fa_shadow_split_at(param_29) - _4477)) / _4477, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4076)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4076)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4526 = max(_2307_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2307_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4086 - (_2307_fa_shadow_split.x - _4526)) / _4526, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4547;\n        if ((found + 1) < _4067)\n        {\n            _4547 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4547 = 1.0f;\n        }\n        s = lerp(s, _4547, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4718 = _501_fa_ct_b.y > 0.5f;\n    bool _4724;\n    if (_4718)\n    {\n        _4724 = _501_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4724 = _4718;\n    }\n    if (_4724)\n    {\n        float _4738 = dot(_501_fa_ct_fwd.xyz, fa_world_pos) + _501_fa_ct_fwd.w;\n        float4 _4746 = float4(fa_world_pos, 1.0f);\n        float _4752 = dot(_501_fa_ct_vpw, _4746);\n        if (_4752 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4771 = float2(dot(_501_fa_ct_vpx, _4746), dot(_501_fa_ct_vpy, _4746)) / _4752.xx;\n            float _4776 = (_4771.x * 0.5f) + 0.5f;\n            float _4780;\n            if (_501_fa_ct_a.y > 0.5f)\n            {\n                _4780 = (_4771.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4780 = 0.5f - (_4771.y * 0.5f);\n            }\n            bool _4796 = _4776 >= 0.0f;\n            bool _4802;\n            if (_4796)\n            {\n                _4802 = _4776 < 1.0f;\n            }\n            else\n            {\n                _4802 = _4796;\n            }\n            bool _4808;\n            if (_4802)\n            {\n                _4808 = _4780 >= 0.0f;\n            }\n            else\n            {\n                _4808 = _4802;\n            }\n            bool _4814;\n            if (_4808)\n            {\n                _4814 = _4780 < 1.0f;\n            }\n            else\n            {\n                _4814 = _4808;\n            }\n            if (_4814)\n            {\n                float4 _4839 = fa_screen_tex.Load(int3(clamp(int2(float2(_4776, _4780) * _501_fa_ct_a.zw), int2(0, 0), int2(_501_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _4842 = _4839.w > 0.5f;\n                bool _4858;\n                if (_4842)\n                {\n                    _4858 = abs(_4738 - _4839.x) <= (((0.00200000009499490261077880859375f * _4738) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4858 = _4842;\n                }\n                if (_4858)\n                {\n                    rt_hit = true;\n                    rt_vis = _4839.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _4865 = !rt_hit;\n    bool _4872;\n    if (!_4865)\n    {\n        _4872 = _501_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4872 = _4865;\n    }\n    if (_4872)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _4881 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4881;\n    }\n    if (rt_hit)\n    {\n        float _4888;\n        if (_501_fa_ct_b.z > 0.5f)\n        {\n            _4888 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4888 = rt_vis;\n        }\n        return _4888;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _5583 = _501_fa_ct_a.x < 0.5f;\n    bool _5590;\n    if (!_5583)\n    {\n        _5590 = _2307_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _5590 = _5583;\n    }\n    if (_5590)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2307_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _5603 = fa_light_texel(param);\n    float _5604 = _5603.y;\n    float len = _5604;\n    if (_5604 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _5614 = _501_fa_stereo_px.x > 0.0f;\n    bool _5622;\n    if (_5614)\n    {\n        _5622 = gl_FragCoord.x >= _501_fa_stereo_px.x;\n    }\n    else\n    {\n        _5622 = _5614;\n    }\n    float4 _5623;\n    if (_5622)\n    {\n        _5623 = _501_fa_camera_pos_r;\n    }\n    else\n    {\n        _5623 = _501_fa_camera_pos;\n    }\n    float _5634 = length(world - _5623.xyz);\n    float _5643 = 1.0f - smoothstep(0.5f * _501_fa_ct_b.x, _501_fa_ct_b.x, _5634);\n    if (_5643 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _5649 = len;\n    float _5652 = min(_5649, 0.89999997615814208984375f * dist);\n    len = _5652;\n    float _5658 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _5634);\n    float _5663 = _5658 + (0.5f * _5652);\n    float3 _5669 = world + (gn * _5658);\n    float _5671 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _5732;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5686 = (float(k) + _5671) * 0.083333335816860198974609375f;\n        float3 _5694 = _5669 + (l * (_5686 * len));\n        float4 _5700 = float4(_5694, 1.0f);\n        float _5705 = dot(_501_fa_ct_vpw, _5700);\n        if (_5705 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _5723 = float2(dot(_501_fa_ct_vpx, _5700), dot(_501_fa_ct_vpy, _5700)) / _5705.xx;\n        float _5727 = _5723.x * 0.5f;\n        float _5728 = _5727 + 0.5f;\n        if (_501_fa_ct_a.y > 0.5f)\n        {\n            _5732 = (_5723.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _5732 = 0.5f - (_5723.y * 0.5f);\n        }\n        bool _5748 = _5728 < 0.0f;\n        bool _5755;\n        if (!_5748)\n        {\n            _5755 = _5728 >= 1.0f;\n        }\n        else\n        {\n            _5755 = _5748;\n        }\n        bool _5762;\n        if (!_5755)\n        {\n            _5762 = _5732 < 0.0f;\n        }\n        else\n        {\n            _5762 = _5755;\n        }\n        bool _5769;\n        if (!_5762)\n        {\n            _5769 = _5732 >= 1.0f;\n        }\n        else\n        {\n            _5769 = _5762;\n        }\n        if (_5769)\n        {\n            break;\n        }\n        float4 _5793 = fa_screen_tex.Load(int3(clamp(int2(float2(_5728, _5732) * _501_fa_ct_a.zw), int2(0, 0), int2(_501_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_5793.w < 0.5f)\n        {\n            continue;\n        }\n        float _5811 = (dot(_501_fa_ct_fwd.xyz, _5694) + _501_fa_ct_fwd.w) - _5793.x;\n        if ((_5811 > _5658) && (_5811 < _5663))\n        {\n            occ = max(occ, (1.0f - (_5686 * _5686)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_5728, 0.5f - _5727), min(_5732, 1.0f - _5732))));\n        }\n    }\n    return 1.0f - (occ * _5643);\n}\n\nfloat fa_light_shadow(int n, SurfaceInput i)\n{\n    bool _5993 = n < 0;\n    bool _6000;\n    if (!_5993)\n    {\n        _6000 = n >= fa_light_count();\n    }\n    else\n    {\n        _6000 = _5993;\n    }\n    if (_6000)\n    {\n        return 1.0f;\n    }\n    int param = n;\n    int _6007 = fa_cl_light(param);\n    float dist = 1000000000.0f;\n    float sh = 1.0f;\n    float3 l;\n    if ((n == 0) && (fa_cl_ndir >= 1))\n    {\n        int param_1 = 0;\n        float3 _6022 = normalize(fa_light_texel(param_1).xyz);\n        l = _6022;\n        float3 param_2 = i.world_normal;\n        float3 param_3 = _6022;\n        float _6028 = fa_shadow_factor(param_2, param_3);\n        sh = _6028;\n    }\n    else\n    {\n        if (_6007 < fa_cl_ndir)\n        {\n            int param_4 = _6007;\n            int param_5 = fa_light_base(param_4);\n            l = normalize(fa_light_texel(param_5).xyz);\n        }\n        else\n        {\n            int param_6 = _6007;\n            int param_7 = fa_light_base(param_6);\n            float3 _6049 = fa_light_texel(param_7).xyz;\n            float3 _6054 = _6049 - i.world_pos;\n            float _6056 = length(_6054);\n            dist = _6056;\n            float3 _6061 = _6054 / max(_6056, 9.9999997473787516355514526367188e-05f).xxx;\n            l = _6061;\n            int param_8 = _6007;\n            float3 param_9 = _6049;\n            float3 param_10 = i.world_pos;\n            float3 param_11 = i.world_normal;\n            float3 param_12 = _6061;\n            float _6074 = fa_shadow_local_rt(param_8, param_9, param_10, param_11, param_12);\n            sh = _6074;\n        }\n    }\n    if (_501_fa_ct_a.x > 0.5f)\n    {\n        int param_13 = _6007;\n        float3 param_14 = i.world_pos;\n        float3 param_15 = i.world_normal;\n        float3 param_16 = l;\n        float param_17 = dist;\n        sh *= fa_contact_shadow(param_13, param_14, param_15, param_16, param_17);\n    }\n    return sh;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5376_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5376_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_501_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5368 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5368;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_501_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _5433 = (1.0f - _501_fa_rpa_tile.w) - _501_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _5438 = _501_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_5433 > 0.0005000000237487256526947021484375f)\n    {\n        if (_5438)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _501_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5433;\n            }\n        }\n        else\n        {\n            amb = _501_fa_ambient.xyz * _5433;\n        }\n    }\n    bool _5489 = _501_fa_rpa_tile.w > 0.0f;\n    if (_5489)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _501_fa_rpa_tile.xy;\n            float param_4 = _501_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _501_fa_rpa_tile.w);\n        }\n    }\n    bool _5520 = _501_fa_rpb_tile.w > 0.0f;\n    if (_5520)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _501_fa_rpb_tile.xy;\n            float param_7 = _501_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _501_fa_rpb_tile.w);\n        }\n    }\n    if ((_5438 || _5489) || _5520)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 lighting(SurfaceInput i, Surface s)\n{\n    float3 _6167 = normalize(s.normal);\n    float3 param = _6174_shadeColor.xyz;\n    float3 _6181 = toonShade;\n    float3 _6188 = (fa_param_color(param) * _6181) * lerp(1.0f.xxx, s.albedo, _6174_shadeFromBase.xxx);\n    float _6193 = clamp(_6174_shadingToony, 0.0f, 0.999000012874603271484375f);\n    float3 lit = 0.0f.xxx;\n    float3 direct = 0.0f.xxx;\n    int _6197 = fa_light_count();\n    float3 _6249;\n    for (int k = 0; k < _6197; k++)\n    {\n        int param_1 = k;\n        SurfaceInput param_2 = i;\n        LightSample _6212 = fa_light_unshadowed(param_1, param_2);\n        float _6228 = clamp((((dot(_6167, _6212.direction) + _6174_shadingShift) + 1.0f) - _6193) / (2.0f - (2.0f * _6193)), 0.0f, 1.0f);\n        float band = _6228;\n        if (_6228 > 0.0f)\n        {\n            int param_3 = k;\n            SurfaceInput param_4 = i;\n            float _6237 = fa_light_shadow(param_3, param_4);\n            band *= _6237;\n        }\n        direct += (_6212.color * band);\n        if (_6212.type == 0)\n        {\n            _6249 = lerp(_6188, s.albedo, band.xxx);\n        }\n        else\n        {\n            _6249 = s.albedo * band;\n        }\n        lit += (_6249 * _6212.color);\n    }\n    float3 param_5 = _6167;\n    float3 param_6 = float3(0.0f, 1.0f, 0.0f);\n    float3 param_7 = float3(0.0f, -1.0f, 0.0f);\n    float3 _6289 = lerp(fa_ambient_light(param_5), (fa_ambient_light(param_6) + fa_ambient_light(param_7)) * 0.5f, _6174_ambientFlat.xxx) * s.occlusion;\n    float3 param_8 = _6174_matcapColor.xyz;\n    float3 param_9 = _6174_rimColor.xyz;\n    return (lit + (_6289 * s.albedo)) + (((fa_param_color(param_8) * toonMatcap) + (fa_param_color(param_9) * pow(clamp((1.0f - dot(_6167, i.view_dir)) + _6174_rimLift, 0.0f, 1.0f), max(_6174_rimPower, 0.001000000047497451305389404296875f)))) * (toonRim * lerp(1.0f.xxx, direct + _6289, _6174_rimLighting.xxx)));\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2307_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2307_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4591 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4594;\n            if (_4591 == 0)\n            {\n                _4594 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4602;\n                if (_4591 == 1)\n                {\n                    _4602 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4610;\n                    if (_4591 == 2)\n                    {\n                        _4610 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4618;\n                        if (_4591 == 3)\n                        {\n                            _4618 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4627 = (_4591 == 4).xxx;\n                            _4618 = float3(_4627.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4627.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4627.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4610 = _4618;\n                    }\n                    _4602 = _4610;\n                }\n                _4594 = _4602;\n            }\n            paint = lerp(_4594, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4649 = int(_2307_fa_shadow_cfg.x + 0.5f);\n    float _4659 = dot(world - _2307_fa_shadow_eye.xyz, _2307_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4662 = _4649 > 0;\n    bool _4671;\n    if (_4662)\n    {\n        int param = _4649 - 1;\n        _4671 = _4659 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4671 = _4662;\n    }\n    if (_4671)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4675 = _4649 > 1;\n        bool _4682;\n        if (_4675)\n        {\n            _4682 = _4659 > _2307_fa_shadow_split.x;\n        }\n        else\n        {\n            _4682 = _4675;\n        }\n        if (_4682)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4686 = _4649 > 2;\n        bool _4693;\n        if (_4686)\n        {\n            _4693 = _4659 > _2307_fa_shadow_split.y;\n        }\n        else\n        {\n            _4693 = _4686;\n        }\n        if (_4693)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4697 = _4649 > 3;\n        bool _4704;\n        if (_4697)\n        {\n            _4704 = _4659 > _2307_fa_shadow_split.z;\n        }\n        else\n        {\n            _4704 = _4697;\n        }\n        if (_4704)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _6408 = int2(frag) & int2(3, 3);\n    int _6411 = _6408.x;\n    int _6414 = _6408.y;\n    int _6415 = _6414 & 1;\n    int _6428 = _6414 >> 1;\n    return (float((4 * ((2 * ((_6411 & 1) ^ _6415)) + _6415)) + ((2 * ((_6411 >> 1) ^ _6428)) + _6428)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _6450 = _501_fa_retro.z > 0.5f;\n    if (_6450)\n    {\n        float3 param = c;\n        float3 _6455 = fa_linear_to_srgb(param);\n        c = _6455;\n    }\n    float _6460 = exp2(_501_fa_retro.x) - 1.0f;\n    float _6465;\n    if (_501_fa_retro.y > 0.5f)\n    {\n        float _6475;\n        if (gl_FragCoord.x >= _501_fa_stereo_px.x)\n        {\n            _6475 = _501_fa_stereo_px.x;\n        }\n        else\n        {\n            _6475 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_6475, 0.0f);\n        _6465 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6465 = 0.5f;\n    }\n    c = floor((c * _6460) + _6465.xxx) / _6460.xxx;\n    if (_6450)\n    {\n        float3 param_2 = c;\n        float3 _6505 = fa_srgb_to_linear(param_2);\n        c = _6505;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _8058 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _8058 = -_8058;\n    }\n    float2 param = fa_uv;\n    float2 _7546 = fa_retro_uv(param);\n    float4 _8061 = fa_vertex_color;\n    bool _7554 = fa_vertex_color.w < (-0.5f);\n    if (_7554)\n    {\n        _8061 = 1.0f.xxxx;\n    }\n    bool _7562 = _501_fa_stereo_px.x > 0.0f;\n    bool _7570;\n    if (_7562)\n    {\n        _7570 = gl_FragCoord.x >= _501_fa_stereo_px.x;\n    }\n    else\n    {\n        _7570 = _7562;\n    }\n    float4 _7571;\n    if (_7570)\n    {\n        _7571 = _501_fa_camera_pos_r;\n    }\n    else\n    {\n        _7571 = _501_fa_camera_pos;\n    }\n    float3 _7583 = normalize(_7571.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _8071 = { fa_world_pos, _8058, fa_world_tangent, _7546, _8061, _7583, gl_FrontFacing };\n    SurfaceInput param_2 = _8071;\n    Surface _7591 = fa_standard_surface(param_2);\n    float3 _8089 = _7591.albedo;\n    float _8090 = _7591.alpha;\n    float3 _8091 = _7591.normal;\n    float _8092 = _7591.metallic;\n    float _8093 = _7591.roughness;\n    float _8094 = _7591.occlusion;\n    float3 _8095 = _7591.emission;\n    float _8096 = _7591.clearcoat;\n    float _8097 = _7591.clearcoat_roughness;\n    float3 _8098 = _7591.sheen_color;\n    float _8099 = _7591.sheen_roughness;\n    float _8100 = _7591.anisotropy;\n    float _8101 = _7591.anisotropy_rotation;\n    float _8102 = _7591.specular;\n    float _8103 = _7591.ior;\n    float3 _8104 = _7591.specular_color;\n    float _8105 = _7591.transmission;\n    float _8106 = _7591.thickness;\n    float3 _8107 = _7591.attenuation_color;\n    float _8108 = _7591.attenuation_distance;\n    float _8109 = _7591.hair;\n    float _8110 = _7591.hair_shift;\n    float _8111 = _7591.hair_secondary_shift;\n    float3 _8112 = _7591.hair_secondary_color;\n    float _8113 = _7591.hair_wrap;\n    float2 _8114 = _7591.hair_flow;\n    SurfaceInput _8079 = { fa_world_pos, _8058, fa_world_tangent, _7546, _8061, _7583, gl_FrontFacing };\n    SurfaceInput param_3 = _8079;\n    Surface param_4 = _7591;\n    surface(param_3, param_4);\n    _8089 = param_4.albedo;\n    _8090 = param_4.alpha;\n    _8091 = param_4.normal;\n    _8092 = param_4.metallic;\n    _8093 = param_4.roughness;\n    _8094 = param_4.occlusion;\n    _8095 = param_4.emission;\n    _8096 = param_4.clearcoat;\n    _8097 = param_4.clearcoat_roughness;\n    _8098 = param_4.sheen_color;\n    _8099 = param_4.sheen_roughness;\n    _8100 = param_4.anisotropy;\n    _8101 = param_4.anisotropy_rotation;\n    _8102 = param_4.specular;\n    _8103 = param_4.ior;\n    _8104 = param_4.specular_color;\n    _8105 = param_4.transmission;\n    _8106 = param_4.thickness;\n    _8107 = param_4.attenuation_color;\n    _8108 = param_4.attenuation_distance;\n    _8109 = param_4.hair;\n    _8110 = param_4.hair_shift;\n    _8111 = param_4.hair_secondary_shift;\n    _8112 = param_4.hair_secondary_color;\n    _8113 = param_4.hair_wrap;\n    _8114 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _8058;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _8089 = param_7;\n    _8091 = param_8;\n    if (_501_fa_emissive.w < 0.5f)\n    {\n        Surface _8220 = { _8089, _8090, _8091, _8092, _8093, _8094, _8095, _8096, _8097, _8098, _8099, _8100, _8101, _8102, _8103, _8104, _8105, _8106, _8107, _8108, _8109, _8110, _8111, _8112, _8113, _8114 };\n        Surface param_9 = _8220;\n        float3 param_10 = _8058;\n        fa_apply_weather(param_9, param_10);\n        _8089 = param_9.albedo;\n        _8090 = param_9.alpha;\n        _8091 = param_9.normal;\n        _8092 = param_9.metallic;\n        _8093 = param_9.roughness;\n        _8094 = param_9.occlusion;\n        _8095 = param_9.emission;\n        _8096 = param_9.clearcoat;\n        _8097 = param_9.clearcoat_roughness;\n        _8098 = param_9.sheen_color;\n        _8099 = param_9.sheen_roughness;\n        _8100 = param_9.anisotropy;\n        _8101 = param_9.anisotropy_rotation;\n        _8102 = param_9.specular;\n        _8103 = param_9.ior;\n        _8104 = param_9.specular_color;\n        _8105 = param_9.transmission;\n        _8106 = param_9.thickness;\n        _8107 = param_9.attenuation_color;\n        _8108 = param_9.attenuation_distance;\n        _8109 = param_9.hair;\n        _8110 = param_9.hair_shift;\n        _8111 = param_9.hair_secondary_shift;\n        _8112 = param_9.hair_secondary_color;\n        _8113 = param_9.hair_wrap;\n        _8114 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_7554)\n    {\n        float3 _7635;\n        if (_501_fa_retro.z > 0.5f)\n        {\n            float3 param_11 = fa_vertex_color.xyz;\n            float3 _7641 = fa_srgb_to_linear(param_11);\n            _7635 = _7641;\n        }\n        else\n        {\n            _7635 = fa_vertex_color.xyz;\n        }\n        result = _7635;\n    }\n    else\n    {\n        if (_501_fa_emissive.w > 0.5f)\n        {\n            result = _8089;\n        }\n        else\n        {\n            float3 _7660 = _8091;\n            float3 _7661 = normalize(_7660);\n            _8091 = _7661;\n            SurfaceInput _8087 = { fa_world_pos, _8058, fa_world_tangent, _7546, _8061, _7583, gl_FrontFacing };\n            SurfaceInput param_12 = _8087;\n            Surface _8273 = { _8089, _8090, _7661, _8092, _8093, _8094, _8095, _8096, _8097, _8098, _8099, _8100, _8101, _8102, _8103, _8104, _8105, _8106, _8107, _8108, _8109, _8110, _8111, _8112, _8113, _8114 };\n            Surface param_13 = _8273;\n            float3 _7672 = lighting(param_12, param_13);\n            result = _7672;\n        }\n    }\n    if (!_7554)\n    {\n        result += _8095;\n    }\n    float3 param_14 = result;\n    float3 param_15 = fa_world_pos;\n    result = fa_shadow_debug(param_14, param_15);\n    bool _7690 = _501_fa_fog.w > 0.0f;\n    bool _7697;\n    if (!_7690)\n    {\n        _7697 = _501_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _7697 = _7690;\n    }\n    if (_7697)\n    {\n        bool _7713;\n        if (_7562)\n        {\n            _7713 = gl_FragCoord.x >= _501_fa_stereo_px.x;\n        }\n        else\n        {\n            _7713 = _7562;\n        }\n        float4 _7714;\n        if (_7713)\n        {\n            _7714 = _501_fa_camera_pos_r;\n        }\n        else\n        {\n            _7714 = _501_fa_camera_pos;\n        }\n        float3 _7724 = fa_world_pos - _7714.xyz;\n        float _7730 = dot(_7724, _501_fa_fog_c.xyz);\n        bool _7734 = _501_fa_fog_c.w > 0.5f;\n        float _7735;\n        if (_7734)\n        {\n            _7735 = _7730;\n        }\n        else\n        {\n            _7735 = length(_7724);\n        }\n        float _7747 = _7735 - _501_fa_fog_b.x;\n        if (_7747 > 0.0f)\n        {\n            float _7756 = _501_fa_fog.w * _7747;\n            float tau = _7756 * _7756;\n            if (_501_fa_fog_b.y > 0.0f)\n            {\n                float _7772;\n                if (_7734)\n                {\n                    _7772 = fa_world_pos.y - (_501_fa_fog_c.y * _7730);\n                }\n                else\n                {\n                    bool _7792;\n                    if (_7562)\n                    {\n                        _7792 = gl_FragCoord.x >= _501_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _7792 = _7562;\n                    }\n                    float4 _7793;\n                    if (_7792)\n                    {\n                        _7793 = _501_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _7793 = _501_fa_camera_pos;\n                    }\n                    _7772 = _7793.y;\n                }\n                float _7812 = lerp(_7772, fa_world_pos.y, clamp(_501_fa_fog_b.x / _7735, 0.0f, 1.0f));\n                float _7816 = fa_world_pos.y - _7812;\n                float _7821 = _7812 - _501_fa_fog_b.z;\n                float _7826 = fa_world_pos.y - _501_fa_fog_b.z;\n                bool _7829 = _7821 <= 0.0f;\n                bool _7830 = !_7829;\n                bool _7836;\n                if (_7830)\n                {\n                    _7836 = _501_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _7836 = _7829;\n                }\n                float _7837;\n                if (_7836)\n                {\n                    _7837 = _501_fa_fog_b.y;\n                }\n                else\n                {\n                    _7837 = _501_fa_fog_b.y * exp(-min(_501_fa_fog_b.w * _7821, 80.0f));\n                }\n                bool _7864;\n                if (_7830)\n                {\n                    _7864 = _501_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _7864 = _7829;\n                }\n                float _7865;\n                if (_7864)\n                {\n                    _7865 = _501_fa_fog_b.y * _7821;\n                }\n                else\n                {\n                    _7865 = (_501_fa_fog_b.y * (1.0f - exp(-min(_501_fa_fog_b.w * _7821, 80.0f)))) / _501_fa_fog_b.w;\n                }\n                bool _7890 = _7826 <= 0.0f;\n                bool _7897;\n                if (!_7890)\n                {\n                    _7897 = _501_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _7897 = _7890;\n                }\n                float _7898;\n                if (_7897)\n                {\n                    _7898 = _501_fa_fog_b.y * _7826;\n                }\n                else\n                {\n                    _7898 = (_501_fa_fog_b.y * (1.0f - exp(-min(_501_fa_fog_b.w * _7826, 80.0f)))) / _501_fa_fog_b.w;\n                }\n                float _7925;\n                if (abs(_7816) < 0.001000000047497451305389404296875f)\n                {\n                    _7925 = _7837;\n                }\n                else\n                {\n                    _7925 = (_7898 - _7865) / _7816;\n                }\n                tau += (_7747 * max(_7925, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_501_fa_retro.w > 0.5f)\n            {\n                f = clamp((_7735 - _501_fa_retro_b.x) / max(_501_fa_retro_b.y - _501_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _501_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_501_fa_retro.x > 0.0f)\n    {\n        float3 param_16 = result;\n        float3 _7995 = fa_retro_depth(param_16);\n        result = _7995;\n    }\n    fa_frag_color = float4(result, _8090);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_501",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2307",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6174",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_501",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2307",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6174",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_501",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2307",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6174",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_501",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2307",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6174",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _88_fa_view_proj : packoffset(c0);\n    row_major float4x4 _88_fa_light_vp : packoffset(c4);\n    float4 _88_fa_uv_scale : packoffset(c8);\n    float4 _88_fa_time : packoffset(c9);\n    float4 _88_fa_lm_so : packoffset(c10);\n    float4 _88_fa_retro : packoffset(c11);\n    float4 _88_fa_weather : packoffset(c12);\n    float4 _88_fa_weather2 : packoffset(c13);\n    float4 _88_fa_wind_a : packoffset(c14);\n    float4 _88_fa_wind_b : packoffset(c15);\n    row_major float4x4 _88_fa_view_proj_r : packoffset(c16);\n    float4 _88_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _327_ambientFlat : packoffset(c0);\n    float _327_fa_pad0 : packoffset(c0.y);\n    float _327_fa_pad1 : packoffset(c0.z);\n    float _327_fa_pad2 : packoffset(c0.w);\n    float4 _327_matcapColor : packoffset(c1);\n    float4 _327_outlineColor : packoffset(c2);\n    float _327_outlineWidth : packoffset(c3);\n    float _327_fa_pad3 : packoffset(c3.y);\n    float _327_fa_pad4 : packoffset(c3.z);\n    float _327_fa_pad5 : packoffset(c3.w);\n    float4 _327_rimColor : packoffset(c4);\n    float _327_rimLift : packoffset(c5);\n    float _327_fa_pad6 : packoffset(c5.y);\n    float _327_fa_pad7 : packoffset(c5.z);\n    float _327_fa_pad8 : packoffset(c5.w);\n    float _327_rimLighting : packoffset(c6);\n    float _327_fa_pad9 : packoffset(c6.y);\n    float _327_fa_pad10 : packoffset(c6.z);\n    float _327_fa_pad11 : packoffset(c6.w);\n    float _327_rimPower : packoffset(c7);\n    float _327_fa_pad12 : packoffset(c7.y);\n    float _327_fa_pad13 : packoffset(c7.z);\n    float _327_fa_pad14 : packoffset(c7.w);\n    float4 _327_shadeColor : packoffset(c8);\n    float _327_shadeFromBase : packoffset(c9);\n    float _327_fa_pad15 : packoffset(c9.y);\n    float _327_fa_pad16 : packoffset(c9.z);\n    float _327_fa_pad17 : packoffset(c9.w);\n    float _327_shadingShift : packoffset(c10);\n    float _327_fa_pad18 : packoffset(c10.y);\n    float _327_fa_pad19 : packoffset(c10.z);\n    float _327_fa_pad20 : packoffset(c10.w);\n    float _327_shadingToony : packoffset(c11);\n    float _327_fa_pad21 : packoffset(c11.y);\n    float _327_fa_pad22 : packoffset(c11.z);\n    float _327_fa_pad23 : packoffset(c11.w);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _424_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _424_fa_vel_prev_vp : packoffset(c4);\n    float4 _424_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _196 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_196 >> 16) & 255), float((_196 >> 8) & 255), float(_196 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _88_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _250 = cross(model[1].xyz, model[2].xyz);\n    float _254 = (dot(model[0].xyz, _250) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _709 = { mul(float4(position, 1.0f), model).xyz, (((_250 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _254, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _254), texcoord0 * _88_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _709;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _97 = _88_fa_stereo.x > 0.5f;\n    bool _107;\n    if (_97)\n    {\n        _107 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _107 = _97;\n    }\n    float4x4 _109;\n    if (_107)\n    {\n        _109 = _88_fa_view_proj_r;\n    }\n    else\n    {\n        _109 = _88_fa_view_proj;\n    }\n    return _109;\n}\n\nfloat4 fa_outline_hull(VertexData v, float4 clip, inout float3 world)\n{\n    float _331 = max(_327_outlineWidth, 0.0f);\n    float _335 = length(v.world_normal);\n    if ((_331 <= 0.0f) || (_335 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / _335.xxx) * _331);\n    return mul(float4(world, 1.0f), fa_view_proj_eye());\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _125 = _88_fa_retro.x > 0.0f;\n    bool _132;\n    if (_125)\n    {\n        _132 = p.w > 0.0f;\n    }\n    else\n    {\n        _132 = _125;\n    }\n    if (_132)\n    {\n        float2 _145 = float2(_88_fa_retro.x * _88_fa_retro.y, _88_fa_retro.x) * 0.5f;\n        float4 _146 = p;\n        float _149 = p.w;\n        float _160 = p.w;\n        float2 _161 = (floor(((_146.xy / _149.xx) * _145) + 0.5f.xx) / _145) * _160;\n        p.x = _161.x;\n        p.y = _161.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _173;\n    if (_88_fa_retro.z > 0.5f)\n    {\n        _173 = uv * p.w;\n    }\n    else\n    {\n        _173 = uv;\n    }\n    return _173;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _428;\n    if (has_prev)\n    {\n        _428 = _424_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _428 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _443 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _716 = _443.world_pos;\n    float4 _453 = float4(_716, 1.0f);\n    fa_world_pos = _716;\n    fa_world_normal = _443.world_normal;\n    fa_world_tangent = _443.world_tangent;\n    fa_vertex_color = _443.color;\n    float4 clip = mul(_453, fa_view_proj_eye());\n    float3 seen = _716;\n    if (_88_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _443;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _487 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _487;\n        fa_vertex_color = 1.0f.xxxx;\n    }\n    float4 param_9 = clip;\n    float4 _492 = fa_retro_snap(param_9);\n    clip = _492;\n    float2 param_10 = _443.uv;\n    float4 param_11 = _492;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -mul(float4(seen, 1.0f), _88_fa_light_vp).z;\n    fa_pre_r0 = float3(_88_fa_light_vp[0].x, _88_fa_light_vp[1].x, _88_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_88_fa_light_vp[0].y, _88_fa_light_vp[1].y, _88_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_88_fa_light_vp[0].z, _88_fa_light_vp[1].z, _88_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_428)\n    {\n        float4 _556 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_453, _424_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_716 + mul(_556, fa_prev_model()).xyz) - mul(_556, model).xyz, 1.0f), _424_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
