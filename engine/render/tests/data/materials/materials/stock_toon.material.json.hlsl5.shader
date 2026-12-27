{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "2d01da40cd2c9fc7f3dc66668b994ec1dac2aee589e74b3bc8c809f65e18e567",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstatic const LightSample _8676 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, 0 };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _497_fa_camera_pos : packoffset(c0);\n    float4 _497_fa_ambient : packoffset(c1);\n    float4 _497_fa_base_color : packoffset(c2);\n    float4 _497_fa_emissive : packoffset(c3);\n    float4 _497_fa_model_emissive : packoffset(c4);\n    float4 _497_fa_pbr : packoffset(c5);\n    float4 _497_fa_maps : packoffset(c6);\n    float4 _497_fa_fog : packoffset(c7);\n    float4 _497_fa_fog_b : packoffset(c8);\n    float4 _497_fa_fog_c : packoffset(c9);\n    float4 _497_fa_counts : packoffset(c10);\n    float4 _497_fa_env_sky : packoffset(c11);\n    float4 _497_fa_env_horizon : packoffset(c12);\n    float4 _497_fa_time : packoffset(c13);\n    float4 _497_fa_cl_vpx : packoffset(c14);\n    float4 _497_fa_cl_vpy : packoffset(c15);\n    float4 _497_fa_cl_vpw : packoffset(c16);\n    float4 _497_fa_cl_fwd : packoffset(c17);\n    float4 _497_fa_cl_grid : packoffset(c18);\n    float4 _497_fa_cl_info : packoffset(c19);\n    float4 _497_fa_layers_a : packoffset(c20);\n    float4 _497_fa_layers_b : packoffset(c21);\n    float4 _497_fa_layers_c : packoffset(c22);\n    float4 _497_fa_layers_d : packoffset(c23);\n    float4 _497_fa_ct_a : packoffset(c24);\n    float4 _497_fa_ct_b : packoffset(c25);\n    float4 _497_fa_ct_vpx : packoffset(c26);\n    float4 _497_fa_ct_vpy : packoffset(c27);\n    float4 _497_fa_ct_vpw : packoffset(c28);\n    float4 _497_fa_ct_fwd : packoffset(c29);\n    float4 _497_fa_tr_a : packoffset(c30);\n    float4 _497_fa_tr_b : packoffset(c31);\n    float4 _497_fa_probe_sh[9] : packoffset(c32);\n    float4 _497_fa_atlas : packoffset(c41);\n    float4 _497_fa_rpa_tile : packoffset(c42);\n    float4 _497_fa_rpa_pos : packoffset(c43);\n    float4 _497_fa_rpa_bx : packoffset(c44);\n    float4 _497_fa_rpa_by : packoffset(c45);\n    float4 _497_fa_rpa_bz : packoffset(c46);\n    float4 _497_fa_rpb_tile : packoffset(c47);\n    float4 _497_fa_rpb_pos : packoffset(c48);\n    float4 _497_fa_rpb_bx : packoffset(c49);\n    float4 _497_fa_rpb_by : packoffset(c50);\n    float4 _497_fa_rpb_bz : packoffset(c51);\n    float4 _497_fa_gi : packoffset(c52);\n    float4 _497_fa_gi_px : packoffset(c53);\n    float4 _497_fa_retro : packoffset(c54);\n    float4 _497_fa_retro_b : packoffset(c55);\n    float4 _497_fa_layers_e : packoffset(c56);\n    float4 _497_fa_layers_f : packoffset(c57);\n    float4 _497_fa_leaf_a : packoffset(c58);\n    float4 _497_fa_leaf_b : packoffset(c59);\n    float4 _497_fa_weather : packoffset(c60);\n    float4 _497_fa_weather2 : packoffset(c61);\n    float4 _497_fa_weather3 : packoffset(c62);\n    float4 _497_fa_weather4 : packoffset(c63);\n    float4 _497_fa_camera_pos_r : packoffset(c64);\n    float4 _497_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2293_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2293_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2293_fa_shadow_info[4] : packoffset(c20);\n    float4 _2293_fa_shadow_split : packoffset(c24);\n    float4 _2293_fa_shadow_cfg : packoffset(c25);\n    float4 _2293_fa_shadow_bias : packoffset(c26);\n    float4 _2293_fa_shadow_eye : packoffset(c27);\n    float4 _2293_fa_shadow_fwd : packoffset(c28);\n    float4 _2293_fa_shadow_lcfg : packoffset(c29);\n    float4 _2293_fa_vsm_win[12] : packoffset(c30);\n    float4 _2293_fa_vsm_ax : packoffset(c42);\n    float4 _2293_fa_vsm_ay : packoffset(c43);\n    float4 _2293_fa_vsm_az : packoffset(c44);\n    float4 _2293_fa_vsm_sel : packoffset(c45);\n    float4 _2293_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _6198_ambientFlat : packoffset(c0);\n    float _6198_fa_pad0 : packoffset(c0.y);\n    float _6198_fa_pad1 : packoffset(c0.z);\n    float _6198_fa_pad2 : packoffset(c0.w);\n    float4 _6198_matcapColor : packoffset(c1);\n    float4 _6198_outlineColor : packoffset(c2);\n    float _6198_outlineWidth : packoffset(c3);\n    float _6198_fa_pad3 : packoffset(c3.y);\n    float _6198_fa_pad4 : packoffset(c3.z);\n    float _6198_fa_pad5 : packoffset(c3.w);\n    float4 _6198_rimColor : packoffset(c4);\n    float _6198_rimLift : packoffset(c5);\n    float _6198_fa_pad6 : packoffset(c5.y);\n    float _6198_fa_pad7 : packoffset(c5.z);\n    float _6198_fa_pad8 : packoffset(c5.w);\n    float _6198_rimLighting : packoffset(c6);\n    float _6198_fa_pad9 : packoffset(c6.y);\n    float _6198_fa_pad10 : packoffset(c6.z);\n    float _6198_fa_pad11 : packoffset(c6.w);\n    float _6198_rimPower : packoffset(c7);\n    float _6198_fa_pad12 : packoffset(c7.y);\n    float _6198_fa_pad13 : packoffset(c7.z);\n    float _6198_fa_pad14 : packoffset(c7.w);\n    float4 _6198_shadeColor : packoffset(c8);\n    float _6198_shadeFromBase : packoffset(c9);\n    float _6198_fa_pad15 : packoffset(c9.y);\n    float _6198_fa_pad16 : packoffset(c9.z);\n    float _6198_fa_pad17 : packoffset(c9.w);\n    float _6198_shadingShift : packoffset(c10);\n    float _6198_fa_pad18 : packoffset(c10.y);\n    float _6198_fa_pad19 : packoffset(c10.z);\n    float _6198_fa_pad20 : packoffset(c10.w);\n    float _6198_shadingToony : packoffset(c11);\n    float _6198_fa_pad21 : packoffset(c11.y);\n    float _6198_fa_pad22 : packoffset(c11.z);\n    float _6198_fa_pad23 : packoffset(c11.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t10);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t11);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t12);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t13);\nTexture2D<float4> fa_probe_atlas : register(t9);\nTexture2D<float4> shadeTex : register(t8);\nSamplerState shadeTex_smp : register(s4);\nTexture2D<float4> matcapTex : register(t6);\nSamplerState matcapTex_smp : register(s2);\nTexture2D<float4> rimTex : register(t7);\nSamplerState rimTex_smp : register(s3);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _6416;\n    if (_497_fa_retro_b.z > 0.5f)\n    {\n        _6416 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6416 = uv;\n    }\n    return _6416;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1562 = _497_fa_cl_info.x < 0.0f;\n    bool _1569;\n    if (!_1562)\n    {\n        _1569 = _497_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1569 = _1562;\n    }\n    bool _1577;\n    if (!_1569)\n    {\n        _1577 = _497_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1577 = _1569;\n    }\n    bool _1584;\n    if (!_1577)\n    {\n        _1584 = _497_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1584 = _1577;\n    }\n    bool _1591;\n    if (!_1584)\n    {\n        _1591 = _497_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1591 = _1584;\n    }\n    if (_1591)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1601 = float4(world_pos, 1.0f);\n    float _1607 = dot(_497_fa_cl_vpw, _1601);\n    if (!(_1607 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1629 = float2(dot(_497_fa_cl_vpx, _1601), dot(_497_fa_cl_vpy, _1601)) / _1607.xx;\n    int _1633 = int(_497_fa_cl_grid.x);\n    int _1637 = int(_497_fa_cl_grid.y);\n    int param = (int(_497_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_497_fa_cl_fwd.xyz, world_pos) + _497_fa_cl_fwd.w, _497_fa_cl_grid.w) / _497_fa_cl_grid.w) * _497_fa_cl_grid.z)), 0, int(_497_fa_cl_info.y) - 1) * _1637) + clamp(int(floor(((_1629.y * 0.5f) + 0.5f) * _497_fa_cl_grid.y)), 0, _1637 - 1)) * _1633)) + clamp(int(floor(((_1629.x * 0.5f) + 0.5f) * _497_fa_cl_grid.x)), 0, _1633 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1713 = fa_cluster_texel(param);\n    return int2(int(_1713.x), int(_1713.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _5910 = dot(_497_fa_ct_fwd.xyz, world_pos) + _497_fa_ct_fwd.w;\n    float _5913 = fwidth(_5910);\n    bool _5916 = _497_fa_ct_b.y > 0.5f;\n    bool _5923;\n    if (!_5916)\n    {\n        _5923 = _497_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _5923 = _5916;\n    }\n    if (_5923)\n    {\n        fa_rt_slope = min(1.5f * _5913, 0.100000001490116119384765625f * _5910);\n    }\n    fa_cl_ndir = int(_497_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _5938 = fa_cluster_lookup(param);\n    fa_cl_slot = _5938.x;\n    fa_cl_local = _5938.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _6400 = fa_linear_to_srgb(param);\n        c = _6400;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _6408 = fa_srgb_to_linear(param_1);\n            c = _6408;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _406;\n    if (i.front_facing)\n    {\n        _406 = i.world_normal;\n    }\n    else\n    {\n        _406 = -i.world_normal;\n    }\n    float3 _430 = normalize(i.world_tangent.xyz - (_406 * dot(_406, i.world_tangent.xyz)));\n    float3 _457 = normalize(((_430 * m.x) + ((cross(_406, _430) * i.world_tangent.w) * m.y)) + (_406 * m.z));\n    float3 _460;\n    if (i.front_facing)\n    {\n        _460 = _457;\n    }\n    else\n    {\n        _460 = -_457;\n    }\n    return _460;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _497_fa_env_horizon.w);\n    float param = _497_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _6561 = fa_tex_fix(param_2, param_3);\n    float4 _8607 = base_t;\n    _8607.x = _6561.x;\n    _8607.y = _6561.y;\n    _8607.z = _6561.z;\n    base_t = _8607;\n    float4 _6575 = (_8607 * _497_fa_base_color) * i.vertex_color;\n    float3 _8352 = i.world_normal;\n    float2 _8375 = 0.0f.xx;\n    if (_497_fa_maps.z > 0.5f)\n    {\n        float param_4 = _497_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _497_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _6610 = fa_tex_fix(param_6, param_7);\n        float3 m = (_6610 * 2.0f) - 1.0f.xxx;\n        bool _6617 = _497_fa_layers_f.w > 0.5f;\n        bool _6624;\n        if (_6617)\n        {\n            _6624 = _497_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _6624 = _6617;\n        }\n        if (_6624)\n        {\n            _8375 = m.xy;\n        }\n        else\n        {\n            float3 _6633 = m;\n            float2 _6635 = _6633.xy * _497_fa_maps.x;\n            float3 _8615 = _6633;\n            _8615.x = _6635.x;\n            _8615.y = _6635.y;\n            m = _8615;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _8615;\n            _8352 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _497_fa_env_horizon.w);\n    float param_10 = _497_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _6665 = fa_tex_fix(param_12, param_13);\n    float4 _8618 = mrt;\n    _8618.x = _6665.x;\n    _8618.y = _6665.y;\n    _8618.z = _6665.z;\n    mrt = _8618;\n    float4 _6695 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _497_fa_env_horizon.w);\n    float param_14 = _497_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _6695.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _6706 = fa_tex_fix(param_16, param_17);\n    float param_18 = _497_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _497_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _6738 = fa_tex_fix(param_20, param_21);\n    float _8357 = _497_fa_layers_a.x;\n    float _8358 = _497_fa_layers_a.y;\n    float _8361 = _497_fa_layers_a.z;\n    float _8360 = _497_fa_layers_b.w;\n    float _8363 = _497_fa_layers_c.x;\n    if (_497_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_497_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _8357 *= _6706.y;\n            _8358 *= _6706.z;\n            _8360 *= _6695.w;\n        }\n        if (_497_fa_layers_c.z > 1.5f)\n        {\n            _8361 *= mrt.x;\n            _8363 *= mrt.w;\n        }\n    }\n    Surface _8402 = { _6575.xyz, _6575.w, _8352, clamp(_497_fa_pbr.x * _6665.z, 0.0f, 1.0f), clamp(_497_fa_pbr.y * _6665.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_497_fa_maps.y * (_6706.x - 1.0f)), _497_fa_emissive.xyz + (_497_fa_model_emissive.xyz * _6738), _8357, _8358, _497_fa_layers_b.xyz, _8360, _8361, _497_fa_layers_a.w, _8363, _497_fa_layers_c.y, _497_fa_layers_d.xyz, _497_fa_tr_a.x, _497_fa_tr_a.y, _497_fa_tr_b.xyz, _497_fa_tr_a.z, _497_fa_layers_e.x, _497_fa_layers_e.y, _497_fa_layers_e.z, _497_fa_layers_f.xyz, _497_fa_layers_e.w, _8375 };\n    return _8402;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n    float3 _6125 = normalize(s.normal);\n    float3 _6138 = normalize(float3(i.view_dir.z, 0.0f, -i.view_dir.x) + float3(9.9999997473787516355514526367188e-06f, 0.0f, 0.0f));\n    toonShade = shadeTex.SampleBias(shadeTex_smp, i.uv, _497_fa_env_horizon.w).xyz;\n    toonMatcap = matcapTex.SampleBias(matcapTex_smp, (float2(dot(_6138, _6125), -dot(cross(i.view_dir, _6138), _6125)) * 0.49500000476837158203125f) + 0.5f.xx, _497_fa_env_horizon.w).xyz;\n    toonRim = rimTex.SampleBias(rimTex_smp, i.uv, _497_fa_env_horizon.w).xyz;\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1786 = rect.zw - rect.xy;\n    float2 _1790 = _1786 * atlas;\n    float2 _1794 = ddx * _1790;\n    float2 _1798 = ddy * _1790;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1786), clamp(0.5f * log2(max(max(dot(_1794, _1794), dot(_1798, _1798)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1831 = _497_fa_counts.y < 0.5f;\n    bool _1838;\n    if (!_1831)\n    {\n        _1838 = _497_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1838 = _1831;\n    }\n    if (_1838)\n    {\n        return;\n    }\n    float3 _1844 = ddx(world_pos);\n    float3 _1847 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1851 = fa_cluster_texel(param);\n    int _1855 = int(_1851.w);\n    if (_1855 < 1)\n    {\n        return;\n    }\n    int _1865 = int(_497_fa_counts.y + 0.5f);\n    int param_1 = _1865;\n    float4 _1869 = fa_light_texel(param_1);\n    float2 _1872 = _1869.yz;\n    int _1876 = int(_1869.w);\n    int param_2 = _1865 + 1;\n    float4 _1881 = fa_light_texel(param_2);\n    float _1882 = _1881.x;\n    int _1888 = int(_497_fa_counts.w + 0.5f) - 1;\n    int _1892 = int(_1851.z);\n    float3 _2157;\n    for (int k = 0; k < _1855; k++)\n    {\n        int _1905 = _1892 + k;\n        int param_3 = _1876 + (_1905 >> 2);\n        int _1922 = (_1865 + 2) + (int(fa_light_texel(param_3)[_1905 & 3]) * 7);\n        int param_4 = _1922 + 6;\n        float4 _1927 = fa_light_texel(param_4);\n        if (((int(_1927.w + 0.5f) >> _1888) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1922;\n        float4 _1942 = fa_light_texel(param_5);\n        int param_6 = _1922 + 1;\n        float4 _1947 = fa_light_texel(param_6);\n        int param_7 = _1922 + 2;\n        float4 _1952 = fa_light_texel(param_7);\n        float3 _1955 = _1942.xyz;\n        float _1960 = dot(_1955, world_pos) + _1942.w;\n        float3 _1962 = _1947.xyz;\n        float _1967 = dot(_1962, world_pos) + _1947.w;\n        float3 _1969 = _1952.xyz;\n        float _1974 = dot(_1969, world_pos) + _1952.w;\n        bool _1979 = abs(_1960) > 0.5f;\n        bool _1987;\n        if (!_1979)\n        {\n            _1987 = abs(_1967) > 0.5f;\n        }\n        else\n        {\n            _1987 = _1979;\n        }\n        bool _1995;\n        if (!_1987)\n        {\n            _1995 = abs(_1974) > 0.5f;\n        }\n        else\n        {\n            _1995 = _1987;\n        }\n        if (_1995)\n        {\n            continue;\n        }\n        float _2010 = clamp(dot(geo_normal, normalize(_1969)) * _1927.z, 0.0f, 1.0f);\n        if (_2010 <= 0.0f)\n        {\n            continue;\n        }\n        float _2030 = (clamp((0.5f - abs(_1974)) * 10.0f, 0.0f, 1.0f) * _2010) * _1927.x;\n        float2 _2038 = float2(_1960 + 0.5f, 0.5f - _1967);\n        float2 _2048 = float2(dot(_1955, _1844), dot(_1962, _1844));\n        float2 _2058 = float2(dot(_1955, _1847), dot(_1962, _1847));\n        int param_8 = _1922 + 5;\n        float4 _2063 = fa_light_texel(param_8);\n        int param_9 = _1922 + 3;\n        float4 _2068 = fa_light_texel(param_9);\n        int param_10 = _1922 + 4;\n        float4 _2073 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2063.xyz;\n        bool _2083 = _2068.z > _2068.x;\n        if (_2083)\n        {\n            float4 param_11 = _2068;\n            float2 param_12 = _2038;\n            float2 param_13 = _1872;\n            float2 param_14 = _2048;\n            float2 param_15 = _2058;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1882 > 0.5f) && (_1882 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2109 = fa_dc_to_linear(param_16);\n                float4 _8453 = tx;\n                _8453.x = _2109.x;\n                _8453.y = _2109.y;\n                _8453.z = _2109.z;\n                tx = _8453;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2030 * tex_a) * _2063.w, 0.0f, 1.0f).xxx);\n        if (_2073.z > _2073.x)\n        {\n            float4 param_17 = _2073;\n            float2 param_18 = _2038;\n            float2 param_19 = _1872;\n            float2 param_20 = _2048;\n            float2 param_21 = _2058;\n            float4 _2153 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1882 > 1.5f)\n            {\n                float3 param_22 = _2153.xyz;\n                float3 _2163 = fa_dc_to_srgb(param_22);\n                _2157 = _2163;\n            }\n            else\n            {\n                _2157 = _2153.xyz;\n            }\n            float3 _2172 = (_2157 * 2.0f) - 1.0f.xxx;\n            float2 _2177 = _2172.xy * _1927.y;\n            float3 _2199 = (normalize(_1955) * _2177.x) + (normalize(_1962) * _2177.y);\n            float3 _2202 = normalize(normal);\n            normal = normalize(lerp(_2202, normalize((_2202 * max(_2172.z, 0.0500000007450580596923828125f)) + (_2199 - (_2202 * dot(_2202, _2199)))), clamp(_2030 * (_2083 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _7072 = ix < org.x;\n    bool _7081;\n    if (!_7072)\n    {\n        _7081 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _7081 = _7072;\n    }\n    bool _7089;\n    if (!_7081)\n    {\n        _7089 = iz < org.y;\n    }\n    else\n    {\n        _7089 = _7081;\n    }\n    bool _7098;\n    if (!_7089)\n    {\n        _7098 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _7098 = _7089;\n    }\n    if (_7098)\n    {\n        return 0.0f;\n    }\n    int _7108 = ((ix & 31) * 32) + (iz & 31);\n    int _7113 = base + (_7108 >> 2);\n    float4 _7124 = fa_light_tex.Load(int3(int2(_7113 & 1023, _7113 >> 10), 0));\n    int _7127 = _7108 & 3;\n    float _7131;\n    if (_7127 == 0)\n    {\n        _7131 = _7124.x;\n    }\n    else\n    {\n        float _7139;\n        if (_7127 == 1)\n        {\n            _7139 = _7124.y;\n        }\n        else\n        {\n            float _7147;\n            if (_7127 == 2)\n            {\n                _7147 = _7124.z;\n            }\n            else\n            {\n                _7147 = _7124.w;\n            }\n            _7139 = _7147;\n        }\n        _7131 = _7139;\n    }\n    return float(y < (_7131 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_497_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _7177 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _7182 = _7177.xz - 0.5f.xx;\n    float2 _7185 = floor(_7182);\n    float2 _7189 = _7182 - _7185;\n    int _7193 = int(_7185.x);\n    int _7197 = int(_7185.y);\n    int _7201 = int(_497_fa_weather3.x);\n    int2 _7209 = int2(int(_497_fa_weather3.y), int(_497_fa_weather3.z));\n    int param = _7193;\n    int param_1 = _7197;\n    float _7217 = _7177.y;\n    float param_2 = _7217;\n    int param_3 = _7201;\n    int2 param_4 = _7209;\n    int _7225 = _7193 + 1;\n    int param_5 = _7225;\n    int param_6 = _7197;\n    float param_7 = _7217;\n    int param_8 = _7201;\n    int2 param_9 = _7209;\n    int _7239 = _7197 + 1;\n    int param_10 = _7193;\n    int param_11 = _7239;\n    float param_12 = _7217;\n    int param_13 = _7201;\n    int2 param_14 = _7209;\n    int param_15 = _7225;\n    int param_16 = _7239;\n    float param_17 = _7217;\n    int param_18 = _7201;\n    int2 param_19 = _7209;\n    float _7269 = _7189.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _7269), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _7269), _7189.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _497_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _6859 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _6869 = _6859 + dot(_6859, _6859.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_6869.x + _6869.y) * _6869.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _6883 = floor(p);\n    float2 _6886 = frac(p);\n    float2 _6894 = (_6886 * _6886) * (3.0f.xx - (_6886 * 2.0f));\n    float2 _6899 = mod(_6883, period.xx);\n    float2 _6906 = mod(_6883 + 1.0f.xx, period.xx);\n    float2 param = _6899;\n    float2 param_1 = float2(_6906.x, _6899.y);\n    float _6918 = _6894.x;\n    float2 param_2 = float2(_6899.x, _6906.y);\n    float2 param_3 = _6906;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _6918), lerp(fa_hash21(param_2), fa_hash21(param_3), _6918), _6894.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _6961 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_6961 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _6969 = xz * 3.0f;\n    float2 _6975 = mod(floor(_6969), 3840.0f.xx);\n    float2 param = _6975 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _6993 = frac(_6969) - 0.5f.xx;\n    float2 param_1 = _6975 + 3.0f.xx;\n    float2 param_2 = _6975 + 29.0f.xx;\n    float2 _7011 = _6993 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _6975 + 17.0f.xx;\n    float _7023 = frac((_497_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _7026 = length(_7011);\n    float _7031 = _7026 - (_7023 * 0.3499999940395355224609375f);\n    return (_7011 / max(_7026, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_7031 * 70.0f) * (((1.0f - _7023) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_7031)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_6993.x), abs(_6993.y))))) * _6961);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _7285 = clamp(_497_fa_weather.x, 0.0f, 1.0f);\n    float wet = _7285;\n    float _7289 = clamp(_497_fa_weather.y, 0.0f, 1.0f);\n    float snow = _7289;\n    float _7293 = clamp(_497_fa_weather.w, 0.0f, 1.0f);\n    float pud = _7293;\n    if (((_7285 <= 0.0f) && (_7289 <= 0.0f)) && (_7293 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _7311 = 1.0f - fa_shelter(param);\n    float _7313 = wet;\n    float _7314 = _7313 * _7311;\n    wet = _7314;\n    float _7316 = snow;\n    float _7317 = _7316 * _7311;\n    snow = _7317;\n    float _7319 = pud;\n    float _7320 = _7319 * _7311;\n    pud = _7320;\n    if (((_7314 <= 0.0f) && (_7317 <= 0.0f)) && (_7320 <= 0.0f))\n    {\n        return;\n    }\n    float3 _7335 = s.normal;\n    float _7339 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_7335).y);\n    float _7342 = s.metallic;\n    float _7344 = 1.0f - clamp(_7342, 0.0f, 1.0f);\n    float _7348 = 1.0f - _7339;\n    float _7349 = wet * _7348;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _7349) * _7344));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _7349);\n    float _7372 = (0.300000011920928955078125f * _7349) * _7344;\n    if (_7372 > s.clearcoat)\n    {\n        s.clearcoat = _7372;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _7385;\n    if (pud > 0.0f)\n    {\n        _7385 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _7385 = 0.0f;\n    }\n    if (_7385 > 0.0f)\n    {\n        float2 _7403 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _7403 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_7403 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _7437 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _7385) * _7348;\n        if (_7437 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _7437.xxx);\n            float _7452 = clamp(_497_fa_weather2.x, 0.0f, 1.0f);\n            if (_7452 > 0.0f)\n            {\n                float2 param_5 = _7403;\n                float param_6 = _7452;\n                float param_7 = fa_footprint;\n                float2 _7464 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_7464.x, 0.0f, _7464.y) * _7437);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _7437));\n            s.metallic *= (1.0f - _7437);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _7437);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _7437);\n            s.clearcoat = max(s.clearcoat, _7437);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_497_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_7339 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _7348;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _7339);\n    s.clearcoat *= _7348;\n}\n\nfloat3 fa_param_color(float3 c)\n{\n    float3 _473 = max(c, 0.0f.xxx);\n    float3 _493 = lerp(pow((_473 + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), _473 * 0.077399380505084991455078125f.xxx, step(_473, 0.040449999272823333740234375f.xxx));\n    bool3 _507 = (_497_fa_retro.z > 0.5f).xxx;\n    return float3(_507.x ? _493.x : c.x, _507.y ? _493.y : c.y, _507.z ? _493.z : c.z);\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return _8676;\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_497_fa_cl_info.x) + int(_497_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_497_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5843;\n    if (fa_lm.z > 0.5f)\n    {\n        _5843 = 0.0f;\n    }\n    else\n    {\n        _5843 = 1.0f - clamp(_497_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _5856 = _497_fa_gi_px.y > 0.5f;\n    if ((_5843 >= 1.0f) && (!_5856))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _5871 = fa_light_texel(param_1);\n    bool _5886;\n    if (_5856)\n    {\n        _5886 = (int(_5871.y + 0.5f) & (int(_497_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _5886 = _5856;\n    }\n    if (_5886)\n    {\n        return 0.0f;\n    }\n    bool _5891 = _5843 < 1.0f;\n    bool _5897;\n    if (_5891)\n    {\n        _5897 = _5871.w > 0.5f;\n    }\n    else\n    {\n        _5897 = _5891;\n    }\n    return _5897 ? _5843 : 1.0f;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _791 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _804 = (c - (ru * hx)) - p;\n        float3 _810 = ru * (2.0f * hx);\n        float _816 = max(dot(_810, _810), 9.9999999392252902907785028219223e-09f);\n        float _820 = dot(_804, _810);\n        float t = clamp((-_820) / _816, 0.0f, 1.0f);\n        if (_791)\n        {\n            float _835 = dot(r, _810);\n            float _841 = _816 - (_835 * _835);\n            if (abs(_841) > (9.9999997473787516355514526367188e-06f * _816))\n            {\n                t = clamp(((dot(r, _804) * _835) - _820) / _841, 0.0f, 1.0f);\n            }\n        }\n        return (p + _804) + (_810 * t);\n    }\n    float3 q = p;\n    float _873 = dot(r, axis);\n    bool _881;\n    if (_791)\n    {\n        _881 = abs(_873) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _881 = _791;\n    }\n    if (_881)\n    {\n        float _891 = dot(c - p, axis) / _873;\n        if (_891 > 0.0f)\n        {\n            q = p + (r * _891);\n        }\n    }\n    float3 _904 = q - c;\n    float2 xy = float2(dot(_904, ru), dot(_904, uu));\n    if (shape > 0.5f)\n    {\n        float _919 = length(xy);\n        if (_919 > hx)\n        {\n            xy *= (hx / _919);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _673_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _673_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _711 = dot(d, right);\n    float _715 = dot(d, up);\n    float _726;\n    if (((_711 * _711) + (_715 * _715)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _726 = atan2(_715, _711) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _726 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_726 - floor(_726)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _513 = abs(d);\n    float _515 = _513.x;\n    float _517 = _513.y;\n    bool _518 = _515 >= _517;\n    bool _526;\n    if (_518)\n    {\n        _526 = _515 >= _513.z;\n    }\n    else\n    {\n        _526 = _518;\n    }\n    int _527;\n    if (_526)\n    {\n        _527 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _541;\n        if (_517 >= _513.z)\n        {\n            _541 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _541 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _527 = _541;\n    }\n    return _527;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _957 = fa_light_base(param);\n    bool _961 = _497_fa_ambient.w > 4.5f;\n    int param_1 = _957;\n    float4 _965 = fa_light_texel(param_1);\n    int param_2 = _957 + 1;\n    float4 _970 = fa_light_texel(param_2);\n    float _973 = _970.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _983 = _961 && (_973 > 2.5f);\n    fa_light_is_area = _983;\n    bool _985 = _973 < 0.5f;\n    float3 l;\n    if (_985)\n    {\n        l = normalize(_965.xyz);\n        if (_961)\n        {\n            int param_3 = _957 + 6;\n            float4 _999 = fa_light_texel(param_3);\n            if (_999.z > 0.5f)\n            {\n                int param_4 = _957 + 4;\n                float4 _1009 = fa_light_texel(param_4);\n                int param_5 = _957 + 5;\n                float4 _1014 = fa_light_texel(param_5);\n                float2 param_6 = _999.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1009.xyz) * _1009.w, (-dot(world_pos, _1014.xyz)) * _1014.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1044 = _965.xyz;\n        float3 _1046 = _1044 - world_pos;\n        float3 to_light = _1046;\n        float _1049 = length(_1046);\n        float reach = _1049;\n        bool front = true;\n        if (_983)\n        {\n            int param_8 = _957 + 7;\n            reach = max(_1049 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _957 + 4;\n            float4 _1073 = fa_light_texel(param_9);\n            int param_10 = _957 + 5;\n            float4 _1078 = fa_light_texel(param_10);\n            int param_11 = _957 + 6;\n            float4 _1083 = fa_light_texel(param_11);\n            float _1084 = _1083.w;\n            int param_12 = _957 + 2;\n            float3 _1091 = normalize(fa_light_texel(param_12).xyz);\n            bool _1093 = _1084 > 1.5f;\n            bool _1101;\n            if (!_1093)\n            {\n                _1101 = dot(_1091, to_light) < 0.0f;\n            }\n            else\n            {\n                _1101 = _1093;\n            }\n            front = _1101;\n            float3 r = 0.0f.xxx;\n            bool _1107 = _497_fa_stereo_px.x > 0.0f;\n            bool _1118;\n            if (_1107)\n            {\n                _1118 = gl_FragCoord.x >= _497_fa_stereo_px.x;\n            }\n            else\n            {\n                _1118 = _1107;\n            }\n            float4 _1119;\n            if (_1118)\n            {\n                _1119 = _497_fa_camera_pos_r;\n            }\n            else\n            {\n                _1119 = _497_fa_camera_pos;\n            }\n            float3 _1132 = _1119.xyz - world_pos;\n            bool _1136 = dot(n, n) > 0.5f;\n            bool _1144;\n            if (_1136)\n            {\n                _1144 = dot(_1132, _1132) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1144 = _1136;\n            }\n            if (_1144)\n            {\n                r = reflect(-normalize(_1132), normalize(n));\n            }\n            float3 param_13 = _1044;\n            float3 param_14 = _1091;\n            float3 param_15 = _1073.xyz;\n            float3 param_16 = _1078.xyz;\n            float param_17 = _1073.w;\n            float param_18 = _1078.w;\n            float param_19 = _1084;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1180 = length(to_light);\n        dist = _1180;\n        l = to_light / max(_1180, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1194 = reach / max(_965.w, 0.001000000047497451305389404296875f);\n        float _1200 = clamp(1.0f - (_1194 * _1194), 0.0f, 1.0f);\n        float _1202;\n        if (front)\n        {\n            _1202 = _1200 * _1200;\n        }\n        else\n        {\n            _1202 = 0.0f;\n        }\n        atten = _1202;\n        bool _1213 = _973 < 2.5f;\n        if ((_973 > 1.5f) && _1213)\n        {\n            int param_22 = _957 + 2;\n            float4 _1221 = fa_light_texel(param_22);\n            float _1231 = _1221.w;\n            int param_23 = _957 + 3;\n            float4 _1236 = fa_light_texel(param_23);\n            float _1237 = _1236.x;\n            float cos_inner = _1237;\n            if (_1237 > 1.5f)\n            {\n                cos_inner = lerp(_1231, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1231, cos_inner, dot(-l, normalize(_1221.xyz)));\n        }\n        if (_961 && (_973 < 1.5f))\n        {\n            int param_24 = _957 + 6;\n            float4 _1261 = fa_light_texel(param_24);\n            if (_1261.z > 0.5f)\n            {\n                float3 _1269 = -to_light;\n                int param_25 = _957 + 4;\n                int param_26 = _957 + 5;\n                float3 _1283 = fa_light_texel(param_25).xyz;\n                float3 _1287 = fa_light_texel(param_26).xyz;\n                float3 _1296 = float3(dot(_1269, _1283), dot(_1269, _1287), dot(_1269, cross(_1283, _1287)));\n                float3 param_27 = _1296;\n                int _1300 = fa_cube_face(param_27);\n                int param_28 = _1300;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1327 = float2(dot(_1296, cross(param_29, param_30)), dot(_1296, param_30)) / max(dot(_1296, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1331 = _1300 / 3;\n                float2 param_31 = _1261.xy + (float2(float(_1300 - (_1331 * 3)), float(_1331)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1327.x), 0.5f - (0.5f * _1327.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _957 + 7;\n            float4 _1361 = fa_light_texel(param_33);\n            if (_1361.z > 0.5f)\n            {\n                int param_34 = _957 + 2;\n                int param_35 = _957 + 4;\n                int param_36 = _957 + 5;\n                float2 param_37 = _1361.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_961 && _1213)\n            {\n                int param_42 = _957 + 6;\n                float4 _1408 = fa_light_texel(param_42);\n                int param_43 = _957 + 7;\n                float4 _1413 = fa_light_texel(param_43);\n                bool _1416 = _1408.z > 0.5f;\n                bool _1423;\n                if (!_1416)\n                {\n                    _1423 = _1413.z > 0.5f;\n                }\n                else\n                {\n                    _1423 = _1416;\n                }\n                if (_1423)\n                {\n                    int param_44 = _957 + 2;\n                    float4 _1430 = fa_light_texel(param_44);\n                    float3 _1434 = normalize(_1430.xyz);\n                    int param_45 = _957 + 4;\n                    float4 _1439 = fa_light_texel(param_45);\n                    int param_46 = _957 + 5;\n                    float4 _1444 = fa_light_texel(param_46);\n                    if (_1416)\n                    {\n                        float3 _1452 = -to_light;\n                        float _1459 = _1430.w;\n                        float _1475 = 0.5f / max(dot(_1452, _1434) * (sqrt(max(1.0f - (_1459 * _1459), 0.0f)) / max(_1459, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1408.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1452, _1439.xyz) * _1475), 0.5f - (dot(_1452, _1444.xyz) * _1475));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1413.z > 0.5f)\n                    {\n                        float2 param_49 = _1413.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1434;\n                        float3 param_52 = _1439.xyz;\n                        float3 param_53 = _1444.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _8299 = _970.xyz * atten;\n    if (_961)\n    {\n        _8299 *= fa_light_tint;\n    }\n    int _1544;\n    if (_985)\n    {\n        _1544 = 0;\n    }\n    else\n    {\n        _1544 = ((_973 > 1.5f) && (_973 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _8310 = { l, _8299, atten, 1.0f, dist, _1544 };\n    return _8310;\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _5967 = n < 0;\n    bool _5974;\n    if (!_5967)\n    {\n        _5974 = n >= fa_light_count();\n    }\n    else\n    {\n        _5974 = _5967;\n    }\n    if (_5974)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _5982 = fa_cl_light(param);\n    int param_1 = _5982;\n    float _5986 = fa_baked_keep(param_1);\n    if (_5986 <= 0.0f)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _5982;\n    float3 param_3 = i.world_pos;\n    float3 param_4 = i.world_normal;\n    LightSample _6002 = fa_light_sample_n(param_2, param_3, param_4);\n    LightSample _8342 = { _6002.direction, _6002.color * _5986, _6002.attenuation * _5986, _6002.shadow, _6002._distance, _6002.type };\n    return _8342;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _4897 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _4900 = _4897.w > 0.5f;\n    bool _4910;\n    if (_4900)\n    {\n        _4910 = abs(d - _4897.x) <= tol;\n    }\n    else\n    {\n        _4910 = _4900;\n    }\n    if (_4910)\n    {\n        best = min(best, mod(floor(_4897.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3128 = int(face.y + 0.5f);\n    int _3139 = 32 >> _3128;\n    int _3142 = 32 >> ((want < _3128) ? _3128 : want);\n    int n = _3142;\n    float2 _3154 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3166 = int2(clamp(floor(_3154 * float(_3142)), 0.0f.xx, float(_3142 - 1).xx));\n    int2 page = _3166;\n    int _3184 = (((((_3139 * _3139) - (_3142 * _3142)) * 4) / 3) + (_3166.y * _3142)) + _3166.x;\n    int param = int(face.x + 0.5f) + (_3184 >> 2);\n    float4 _3194 = fa_light_texel(param);\n    int _3197 = _3184 & 3;\n    float _3201;\n    if (_3197 == 0)\n    {\n        _3201 = _3194.x;\n    }\n    else\n    {\n        float _3209;\n        if (_3197 == 1)\n        {\n            _3209 = _3194.y;\n        }\n        else\n        {\n            float _3217;\n            if (_3197 == 2)\n            {\n                _3217 = _3194.z;\n            }\n            else\n            {\n                _3217 = _3194.w;\n            }\n            _3209 = _3217;\n        }\n        _3201 = _3209;\n    }\n    if (_3201 < 0.5f)\n    {\n        return -1;\n    }\n    int _3236 = int(_3201 + 0.5f);\n    int _3240 = (_3236 >> 14) & 15;\n    int _3242 = 32 >> _3240;\n    n = _3242;\n    float _3245 = float(_3242);\n    page = int2(clamp(floor(_3154 * _3245), 0.0f.xx, float(_3242 - 1).xx));\n    int _3257 = (_3236 & 16383) - 1;\n    int _3262 = int(_2293_fa_vsm_az.w + 0.5f);\n    float _3273 = ((2.0f * face.z) * q.z) / (_3245 * 128.0f);\n    float _3278;\n    if (biases.y > 0.0f)\n    {\n        _3278 = biases.y;\n    }\n    else\n    {\n        _3278 = 1.5f * _3273;\n    }\n    float3 _3292 = q + (dq * _3278);\n    float _3300 = _3292.z;\n    int _3320 = _3257 / _3262;\n    float2 _3330 = float2(float(_3257 - (_3320 * _3262)), float(_3320)) * 136.0f;\n    uv = ((_3330 + 4.0f.xx) + clamp(((((_3292.xy / ((2.0f * face.z) * max(_3300, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2293_fa_vsm_atlas.xy;\n    rect = float4((_3330 + 0.5f.xx) / _2293_fa_vsm_atlas.xy, (_3330 + 135.5f.xx) / _2293_fa_vsm_atlas.xy);\n    float _3360;\n    if (biases.x > 0.0f)\n    {\n        _3360 = biases.x;\n    }\n    else\n    {\n        _3360 = 1.5f * _3273;\n    }\n    z = float4(_3300 - (_3360 * (1.0f + (0.5f * biases.z))), _3273, (_3273 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3236 >> 18);\n    return _3240;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2340 = fa_shadow_depth(param, param_1);\n    float _2344;\n    if (conv.x < 0.5f)\n    {\n        _2344 = _2340;\n    }\n    else\n    {\n        _2344 = (conv.y * conv.z) / (conv.z - (_2340 * (conv.z - conv.y)));\n    }\n    return _2344;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2242;\n    if (gl_FragCoord.x >= _497_fa_stereo_px.x)\n    {\n        _2242 = _497_fa_stereo_px.x;\n    }\n    else\n    {\n        _2242 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2242, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2390 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2396 = float2(cos(_2390), sin(_2390));\n    float2 dir = _2396;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2405;\n        if (k < 0.0f)\n        {\n            _2405 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2405 = k;\n        }\n        float _2428 = clamp((_2405 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2446 = sqrt((float(i) + 0.5f) * 0.0625f) * _2428;\n            float2 param_3 = uv + (dir * (_2293_fa_shadow_bias.zw * _2446));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2460 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2460 < (zr - (_2446 * plane)))\n            {\n                sum += _2460;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2488 = sum / cnt;\n        float _2498;\n        if (k < 0.0f)\n        {\n            _2498 = (-k) / max(_2488, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2498 = k;\n        }\n        fa_shadow_want = ((max(zr - _2488, 0.0f) * unit) * _2498) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2396;\n    }\n    float lit = 0.0f;\n    int _2532 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2532; i_1++)\n    {\n        float _2551 = sqrt((float(i_1) + 0.5f) / float(_2532)) * radius;\n        float2 param_7 = uv + (dir * (_2293_fa_shadow_bias.zw * _2551));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2551 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2532);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3394 = _497_fa_pbr.z < 0.5f;\n    bool _3401;\n    if (!_3394)\n    {\n        _3401 = _2293_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3401 = _3394;\n    }\n    if (_3401)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2293_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3414 = fa_light_texel(param);\n    float _3415 = _3414.x;\n    if (_3415 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3424 = int(_3415 + 0.5f);\n    int param_1 = _3424;\n    float4 _3428 = fa_light_texel(param_1);\n    int param_2 = _3424 + 1;\n    float4 _3433 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3436 = _3428.y;\n    if (_3436 > 0.0f)\n    {\n        float _3453 = 1.0f - smoothstep(0.75f * _3436, _3436, length(world - _2293_fa_shadow_eye.xyz));\n        fade = _3453;\n        if (_3453 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3461 = _3428.x;\n    bool _3462 = _3461 > 2.5f;\n    int face = 0;\n    bool _3466 = _3461 > 3.5f;\n    bool _3478;\n    if (!_3466)\n    {\n        bool _3471 = !_3462;\n        bool _3477;\n        if (_3471)\n        {\n            _3477 = _3461 > 1.5f;\n        }\n        else\n        {\n            _3477 = _3471;\n        }\n        _3478 = _3477;\n    }\n    else\n    {\n        _3478 = _3466;\n    }\n    if (_3478)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3492 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3498 = sqrt(1.0f - (_3492 * _3492));\n    int _3503 = int(_3428.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3462)\n    {\n        int param_4 = _3424 + 2;\n        float4 _3522 = fa_light_texel(param_4);\n        int param_5 = (_3424 + 3) + face;\n        float4 _3529 = fa_light_texel(param_5);\n        if (_3529.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3540 = world - lpos;\n        float3 axis;\n        if (_3466)\n        {\n            int param_6 = face;\n            float3 param_7 = _3540;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3498;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3424 + 4;\n            float3 _3570 = fa_light_texel(param_12).xyz;\n            int param_13 = _3424 + 5;\n            float3 _3576 = fa_light_texel(param_13).xyz;\n            int param_14 = _3424 + 6;\n            float3 _3582 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3540, _3570), dot(_3540, _3576), dot(_3540, _3582));\n            float3 _3602 = float3(dot(n, _3570), dot(n, _3576), dot(n, _3582));\n            axis = _3602;\n            dq = _3602 * _3498;\n        }\n        planes = _3522.xy;\n        bool _3612 = q.z < _3522.x;\n        bool _3621;\n        if (!_3612)\n        {\n            _3621 = q.z > planes.y;\n        }\n        else\n        {\n            _3621 = _3612;\n        }\n        bool _3634;\n        if (!_3621)\n        {\n            _3634 = abs(q.x) > (_3522.w * q.z);\n        }\n        else\n        {\n            _3634 = _3621;\n        }\n        bool _3647;\n        if (!_3634)\n        {\n            _3647 = abs(q.y) > (_3522.w * q.z);\n        }\n        else\n        {\n            _3647 = _3634;\n        }\n        if (_3647)\n        {\n            return 1.0f;\n        }\n        float _3654 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3433.xy, min(sqrt(1.0f - (_3654 * _3654)) / max(abs(dot(n, _3540)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3529.xy, _3522.w, 0.0f);\n        int _3727 = clamp(int(floor(log2(max(max((_2293_fa_vsm_sel.x * dot(world - _2293_fa_shadow_eye.xyz, _2293_fa_shadow_fwd.xyz)) + _2293_fa_vsm_sel.y, 0.0f) / max(_3522.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3433.z)), int(_3529.z + 0.5f), 5);\n        own = _3727;\n        bool _3732 = (_3503 == 2) && (_3727 < 5);\n        wide = _3732;\n        tries = _3732 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3741 = (_3424 + 2) + (face * 6);\n        int param_15 = _3741;\n        int param_16 = _3741 + 1;\n        int param_17 = _3741 + 3;\n        float4 _3755 = fa_light_texel(param_17);\n        int param_18 = _3741 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3741 + 5;\n        float4 _3764 = fa_light_texel(param_19);\n        float _3776 = _3764.x * max(dot(_3755, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3793 = clamp(dot(n, _3755.xyz), -1.0f, 1.0f);\n        float _3812 = min(sqrt(1.0f - (_3793 * _3793)) / max(abs(dot(n, world - lpos)) / max(dot(_3755, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3815 = _3433.y;\n        float _3817;\n        if (_3815 > 0.0f)\n        {\n            _3817 = _3815;\n        }\n        else\n        {\n            _3817 = 1.5f * _3776;\n        }\n        float4 _3837 = float4(world + (n * (_3817 * _3498)), 1.0f);\n        float _3841 = dot(_3755, _3837);\n        if (_3841 < _3764.y)\n        {\n            return 1.0f;\n        }\n        float2 _3858 = float2(dot(fa_light_texel(param_15), _3837), dot(fa_light_texel(param_16), _3837)) / _3841.xx;\n        uv = _3858;\n        bool _3863 = _3858.x < rect.x;\n        bool _3872;\n        if (!_3863)\n        {\n            _3872 = uv.x > rect.z;\n        }\n        else\n        {\n            _3872 = _3863;\n        }\n        bool _3881;\n        if (!_3872)\n        {\n            _3881 = uv.y < rect.y;\n        }\n        else\n        {\n            _3881 = _3872;\n        }\n        bool _3890;\n        if (!_3881)\n        {\n            _3890 = uv.y > rect.w;\n        }\n        else\n        {\n            _3890 = _3881;\n        }\n        if (_3890)\n        {\n            return 1.0f;\n        }\n        float _3896 = _3433.x;\n        float _3898;\n        if (_3896 > 0.0f)\n        {\n            _3898 = _3896;\n        }\n        else\n        {\n            _3898 = 1.5f * _3776;\n        }\n        z = float4(_3841 - (_3898 * (1.0f + (0.5f * _3812))), _3776, (_3776 * min(_3812, 3.0f)) * 0.5f, 0.0f);\n        planes = _3764.yz;\n    }\n    float s = -1.0f;\n    int _3938;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _3970;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3462)\n        {\n            if (wide)\n            {\n                _3938 = min((own + 2), 5);\n            }\n            else\n            {\n                _3938 = own;\n            }\n            int param_20 = _3938;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _3959 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _3959;\n            if (_3959 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _3970 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _3970 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3503;\n        float param_37 = _3428.w;\n        float param_38 = _3970;\n        float _4013 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4013 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4013;\n        if (_3462)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4033;\n    if (s < 0.0f)\n    {\n        _4033 = 1.0f;\n    }\n    else\n    {\n        _4033 = lerp(1.0f, s, fade);\n    }\n    return _4033;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _4930 = _497_fa_ct_b.w > 0.5f;\n    bool _4936;\n    if (_4930)\n    {\n        _4936 = _497_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4936 = _4930;\n    }\n    bool _4942;\n    if (_4936)\n    {\n        _4942 = _2293_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _4942 = _4936;\n    }\n    if (_4942)\n    {\n        int param = (int(_2293_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _4954 = fa_light_texel(param);\n        float _4955 = _4954.z;\n        if (_4955 > 0.5f)\n        {\n            traced = true;\n            float _4968 = dot(_497_fa_ct_fwd.xyz, world) + _497_fa_ct_fwd.w;\n            float _4974 = ((0.00200000009499490261077880859375f * _4968) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _4980 = float4(world, 1.0f);\n            float _4985 = dot(_497_fa_ct_vpw, _4980);\n            if (_4985 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5002 = float2(dot(_497_fa_ct_vpx, _4980), dot(_497_fa_ct_vpy, _4980)) / _4985.xx;\n                float _5007 = (_5002.x * 0.5f) + 0.5f;\n                float _5011;\n                if (_497_fa_ct_a.y > 0.5f)\n                {\n                    _5011 = (_5002.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5011 = 0.5f - (_5002.y * 0.5f);\n                }\n                bool _5027 = _5007 >= 0.0f;\n                bool _5033;\n                if (_5027)\n                {\n                    _5033 = _5007 < 1.0f;\n                }\n                else\n                {\n                    _5033 = _5027;\n                }\n                bool _5039;\n                if (_5033)\n                {\n                    _5039 = _5011 >= 0.0f;\n                }\n                else\n                {\n                    _5039 = _5033;\n                }\n                bool _5045;\n                if (_5039)\n                {\n                    _5045 = _5011 < 1.0f;\n                }\n                else\n                {\n                    _5045 = _5039;\n                }\n                if (_5045)\n                {\n                    int2 _5052 = int2(_497_fa_ct_a.zw);\n                    int2 _5063 = clamp(int2(float2(_5007, _5011) * _497_fa_ct_a.zw), int2(0, 0), _5052 - int2(1, 1));\n                    float _5067;\n                    if (_4955 < 1.5f)\n                    {\n                        _5067 = 1.0f;\n                    }\n                    else\n                    {\n                        _5067 = (_4955 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5082 = fa_screen_tex.Load(int3(_5063, 0));\n                    bool _5085 = _5082.w > 0.5f;\n                    bool _5095;\n                    if (_5085)\n                    {\n                        _5095 = abs(_4968 - _5082.x) <= _4974;\n                    }\n                    else\n                    {\n                        _5095 = _5085;\n                    }\n                    if (_5095)\n                    {\n                        best = mod(floor(_5082.z / _5067), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5063 + int2(-1, -1);\n                        int2 param_2 = _5052;\n                        float param_3 = _4968;\n                        float param_4 = _4974;\n                        float param_5 = _5067;\n                        float param_6 = best;\n                        float _5120 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5120;\n                        int2 param_7 = _5063 + int2(0, -1);\n                        int2 param_8 = _5052;\n                        float param_9 = _4968;\n                        float param_10 = _4974;\n                        float param_11 = _5067;\n                        float param_12 = _5120;\n                        float _5135 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5135;\n                        int2 param_13 = _5063 + int2(1, -1);\n                        int2 param_14 = _5052;\n                        float param_15 = _4968;\n                        float param_16 = _4974;\n                        float param_17 = _5067;\n                        float param_18 = _5135;\n                        float _5150 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5150;\n                        int2 param_19 = _5063 + int2(-1, 0);\n                        int2 param_20 = _5052;\n                        float param_21 = _4968;\n                        float param_22 = _4974;\n                        float param_23 = _5067;\n                        float param_24 = _5150;\n                        float _5165 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5165;\n                        int2 param_25 = _5063 + int2(1, 0);\n                        int2 param_26 = _5052;\n                        float param_27 = _4968;\n                        float param_28 = _4974;\n                        float param_29 = _5067;\n                        float param_30 = _5165;\n                        float _5180 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5180;\n                        int2 param_31 = _5063 + int2(-1, 1);\n                        int2 param_32 = _5052;\n                        float param_33 = _4968;\n                        float param_34 = _4974;\n                        float param_35 = _5067;\n                        float param_36 = _5180;\n                        float _5195 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5195;\n                        int2 param_37 = _5063 + int2(0, 1);\n                        int2 param_38 = _5052;\n                        float param_39 = _4968;\n                        float param_40 = _4974;\n                        float param_41 = _5067;\n                        float param_42 = _5195;\n                        float _5210 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5210;\n                        int2 param_43 = _5063 + int2(1, 1);\n                        int2 param_44 = _5052;\n                        float param_45 = _4968;\n                        float param_46 = _4974;\n                        float param_47 = _5067;\n                        float param_48 = _5210;\n                        float _5225 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5225;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5228 = !traced;\n    bool _5235;\n    if (!_5228)\n    {\n        _5235 = _497_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5235 = _5228;\n    }\n    if (_5235)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5248 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5248;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2281;\n    if (i == 0)\n    {\n        _2281 = _2293_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2299;\n        if (i == 1)\n        {\n            _2299 = _2293_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2307;\n            if (i == 2)\n            {\n                _2307 = _2293_fa_shadow_split.z;\n            }\n            else\n            {\n                _2307 = _2293_fa_shadow_split.w;\n            }\n            _2299 = _2307;\n        }\n        _2281 = _2299;\n    }\n    return _2281;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2597 = max(_2293_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2602 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2608 = sqrt(1.0f - (_2602 * _2602));\n    float _2616 = min(_2608 / max(_2602, 0.20000000298023223876953125f), 4.0f);\n    float _2621;\n    if (_2293_fa_shadow_bias.y > 0.0f)\n    {\n        _2621 = _2293_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2621 = 1.5f * _2293_fa_shadow_info[ci].x;\n    }\n    float4 _2646 = mul(float4(world + (n * (_2621 * _2608)), 1.0f), _2293_fa_shadow_mat[ci]);\n    rect = _2293_fa_shadow_rect[ci];\n    uv = _2646.xy;\n    z = 0.0f.xxxx;\n    float _2654 = _2646.x;\n    bool _2657 = _2654 < rect.x;\n    bool _2666;\n    if (!_2657)\n    {\n        _2666 = _2654 > rect.z;\n    }\n    else\n    {\n        _2666 = _2657;\n    }\n    bool _2675;\n    if (!_2666)\n    {\n        _2675 = _2646.y < rect.y;\n    }\n    else\n    {\n        _2675 = _2666;\n    }\n    bool _2684;\n    if (!_2675)\n    {\n        _2684 = _2646.y > rect.w;\n    }\n    else\n    {\n        _2684 = _2675;\n    }\n    bool _2691;\n    if (!_2684)\n    {\n        _2691 = _2646.z > 1.0f;\n    }\n    else\n    {\n        _2691 = _2684;\n    }\n    if (_2691)\n    {\n        return false;\n    }\n    float _2700;\n    if (_2293_fa_shadow_bias.x > 0.0f)\n    {\n        _2700 = _2293_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2700 = 1.5f * _2293_fa_shadow_info[ci].x;\n    }\n    z = float4(_2646.z - ((_2700 * (1.0f + (0.5f * _2616))) / _2597), _2293_fa_shadow_info[ci].x, _2597, ((_2293_fa_shadow_info[ci].x * min(_2616, 3.0f)) * 0.5f) / _2597);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2293_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2750 = fa_vsm_texel(param);\n    int _2753 = entry & 3;\n    float _2756;\n    if (_2753 == 0)\n    {\n        _2756 = _2750.x;\n    }\n    else\n    {\n        float _2764;\n        if (_2753 == 1)\n        {\n            _2764 = _2750.y;\n        }\n        else\n        {\n            float _2772;\n            if (_2753 == 2)\n            {\n                _2772 = _2750.z;\n            }\n            else\n            {\n                _2772 = _2750.w;\n            }\n            _2764 = _2772;\n        }\n        _2756 = _2764;\n    }\n    return _2756;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2799 = 0.125f * exp2(float(level));\n    float _2805 = exp2(float(got - level));\n    float _2828 = _2799 * _2805;\n    return float4(_2293_fa_vsm_win[got].xy + (floor((page + floor(((_2293_fa_vsm_win[level].xy - _2293_fa_vsm_win[got].xy) / _2799.xx) + 0.5f.xx)) / _2805.xx) * _2828), _2828, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2847 = 0.125f * exp2(float(level));\n    float2 _2856 = floor((at - _2293_fa_vsm_win[level].xy) / _2847.xx);\n    float _2858 = _2856.x;\n    bool _2859 = _2858 < 0.0f;\n    bool _2866;\n    if (!_2859)\n    {\n        _2866 = _2856.y < 0.0f;\n    }\n    else\n    {\n        _2866 = _2859;\n    }\n    bool _2873;\n    if (!_2866)\n    {\n        _2873 = _2858 >= 64.0f;\n    }\n    else\n    {\n        _2873 = _2866;\n    }\n    bool _2880;\n    if (!_2873)\n    {\n        _2880 = _2856.y >= 64.0f;\n    }\n    else\n    {\n        _2880 = _2873;\n    }\n    if (_2880)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _2896 = (int2(_2293_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2856)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_2896.y * 64) + _2896.x;\n    float _2908 = fa_vsm_entry(param, param_1);\n    if (_2908 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _2920 = (int(_2908 + 0.5f) >> 14) & 15;\n    if (_2920 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2920;\n        float2 param_4 = _2856;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2908);\n    }\n    return float4(_2293_fa_vsm_win[level].xy + (_2856 * _2847), _2847, _2908);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _2957 = int(found.w + 0.5f);\n    int _2965 = (_2957 & 16383) - 1;\n    int _2971 = int(_2293_fa_vsm_az.w + 0.5f);\n    float _2975 = found.z * 0.0078125f;\n    float _2980;\n    if (_2293_fa_shadow_bias.y > 0.0f)\n    {\n        _2980 = _2293_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2980 = found.z * 0.01171875f;\n    }\n    float _2993 = _2980 * b.z;\n    int _3019 = _2965 / _2971;\n    float2 _3030 = float2(float(_2965 - (_3019 * _2971)), float(_3019)) * 136.0f;\n    uv = ((_3030 + 4.0f.xx) + clamp((((a.xy + (a.zw * _2993)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2293_fa_vsm_atlas.xy;\n    rect = float4((_3030 + 0.5f.xx) / _2293_fa_vsm_atlas.xy, (_3030 + 135.5f.xx) / _2293_fa_vsm_atlas.xy);\n    float _3064 = max(_2293_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3069;\n    if (_2293_fa_shadow_bias.x > 0.0f)\n    {\n        _3069 = _2293_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3069 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _2993)) - _2293_fa_vsm_ax.w) * _2293_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3069 * (1.0f + (0.5f * b.w))) / _3064), _2975, _3064, ((_2975 * min(b.w, 3.0f)) * 0.5f) / _3064);\n    fa_vsm_fresh = float(_2957 >> 18);\n    return (_2957 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_497_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4053 = int(_2293_fa_shadow_cfg.x + 0.5f);\n    if (_4053 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4062 = _2293_fa_shadow_lcfg.y > 0.5f;\n    float _4072 = dot(world - _2293_fa_shadow_eye.xyz, _2293_fa_shadow_fwd.xyz);\n    float _4075;\n    if (_4062)\n    {\n        _4075 = _2293_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4053 - 1;\n        _4075 = fa_shadow_split_at(param);\n    }\n    if (_4072 > _4075)\n    {\n        return 1.0f;\n    }\n    int _4097 = int(_2293_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4062)\n    {\n        int _4114 = int(_2293_fa_vsm_sel.w + 0.5f);\n        float _4129 = log2(max(((_2293_fa_vsm_sel.x * _4072) + _2293_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2293_fa_vsm_sel.z;\n        int _4134 = clamp(int(floor(_4129)), 0, _4114);\n        own = _4134;\n        if (((_2293_fa_shadow_cfg.y > 0.0f) && (_4129 > 0.0f)) && (_4134 < _4114))\n        {\n            t = clamp((frac(_4129) - (1.0f - _2293_fa_shadow_cfg.y)) / _2293_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4159 = (_4097 == 2) && (own < _4114);\n        wide = _4159;\n        int _4161;\n        if (_4159)\n        {\n            _4161 = min((own + 2), _4114);\n        }\n        else\n        {\n            _4161 = own;\n        }\n        m = _4161;\n        end = _4114 + 1;\n        tries = _4114 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4177 = _4053 > 1;\n        bool _4184;\n        if (_4177)\n        {\n            _4184 = _4072 > _2293_fa_shadow_split.x;\n        }\n        else\n        {\n            _4184 = _4177;\n        }\n        if (_4184)\n        {\n            m = 1;\n        }\n        bool _4188 = _4053 > 2;\n        bool _4195;\n        if (_4188)\n        {\n            _4195 = _4072 > _2293_fa_shadow_split.y;\n        }\n        else\n        {\n            _4195 = _4188;\n        }\n        if (_4195)\n        {\n            m = 2;\n        }\n        bool _4199 = _4053 > 3;\n        bool _4206;\n        if (_4199)\n        {\n            _4206 = _4072 > _2293_fa_shadow_split.z;\n        }\n        else\n        {\n            _4206 = _4199;\n        }\n        if (_4206)\n        {\n            m = 3;\n        }\n        int _4210 = min(_4053, 4);\n        end = _4210;\n        tries = _4210;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4062)\n    {\n        pa = float4(dot(world, _2293_fa_vsm_ax.xyz), dot(world, _2293_fa_vsm_ay.xyz), dot(n, _2293_fa_vsm_ax.xyz), dot(n, _2293_fa_vsm_ay.xyz));\n        float _4246 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4252 = sqrt(1.0f - (_4246 * _4246));\n        pb = float4(dot(world, _2293_fa_vsm_az.xyz), dot(n, _2293_fa_vsm_az.xyz), _4252, min(_4252 / max(_4246, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4345;\n    int _4416;\n    float _4444;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4062)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4299 = fa_vsm_page_at(param_1, param_2);\n            float _4301 = _4299.w;\n            bool _4302 = _4301 >= 0.0f;\n            has = _4302;\n            none = (_4301 > (-1.5f)) && (!_4302);\n            if (_4302)\n            {\n                float4 param_3 = _4299;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4322 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4322;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4338 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4338;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4345 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4345 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4097;\n            float param_25 = _2293_fa_shadow_cfg.w;\n            float param_26 = _4345;\n            float _4387 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4387;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4416 = end;\n            }\n            else\n            {\n                _4416 = m + 1;\n            }\n            m = _4416;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4062)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2293_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4444 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4444 = _2293_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4463 = _2293_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4444, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4072 - (fa_shadow_split_at(param_29) - _4463)) / _4463, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4062)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4062)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4512 = max(_2293_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2293_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4072 - (_2293_fa_shadow_split.x - _4512)) / _4512, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4533;\n        if ((found + 1) < _4053)\n        {\n            _4533 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4533 = 1.0f;\n        }\n        s = lerp(s, _4533, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4704 = _497_fa_ct_b.y > 0.5f;\n    bool _4710;\n    if (_4704)\n    {\n        _4710 = _497_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4710 = _4704;\n    }\n    if (_4710)\n    {\n        float _4724 = dot(_497_fa_ct_fwd.xyz, fa_world_pos) + _497_fa_ct_fwd.w;\n        float4 _4732 = float4(fa_world_pos, 1.0f);\n        float _4738 = dot(_497_fa_ct_vpw, _4732);\n        if (_4738 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4757 = float2(dot(_497_fa_ct_vpx, _4732), dot(_497_fa_ct_vpy, _4732)) / _4738.xx;\n            float _4762 = (_4757.x * 0.5f) + 0.5f;\n            float _4766;\n            if (_497_fa_ct_a.y > 0.5f)\n            {\n                _4766 = (_4757.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4766 = 0.5f - (_4757.y * 0.5f);\n            }\n            bool _4782 = _4762 >= 0.0f;\n            bool _4788;\n            if (_4782)\n            {\n                _4788 = _4762 < 1.0f;\n            }\n            else\n            {\n                _4788 = _4782;\n            }\n            bool _4794;\n            if (_4788)\n            {\n                _4794 = _4766 >= 0.0f;\n            }\n            else\n            {\n                _4794 = _4788;\n            }\n            bool _4800;\n            if (_4794)\n            {\n                _4800 = _4766 < 1.0f;\n            }\n            else\n            {\n                _4800 = _4794;\n            }\n            if (_4800)\n            {\n                float4 _4825 = fa_screen_tex.Load(int3(clamp(int2(float2(_4762, _4766) * _497_fa_ct_a.zw), int2(0, 0), int2(_497_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _4828 = _4825.w > 0.5f;\n                bool _4844;\n                if (_4828)\n                {\n                    _4844 = abs(_4724 - _4825.x) <= (((0.00200000009499490261077880859375f * _4724) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4844 = _4828;\n                }\n                if (_4844)\n                {\n                    rt_hit = true;\n                    rt_vis = _4825.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _4851 = !rt_hit;\n    bool _4858;\n    if (!_4851)\n    {\n        _4858 = _497_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4858 = _4851;\n    }\n    if (_4858)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _4867 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4867;\n    }\n    if (rt_hit)\n    {\n        float _4874;\n        if (_497_fa_ct_b.z > 0.5f)\n        {\n            _4874 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4874 = rt_vis;\n        }\n        return _4874;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _5569 = _497_fa_ct_a.x < 0.5f;\n    bool _5576;\n    if (!_5569)\n    {\n        _5576 = _2293_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _5576 = _5569;\n    }\n    if (_5576)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2293_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _5589 = fa_light_texel(param);\n    float _5590 = _5589.y;\n    float len = _5590;\n    if (_5590 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _5600 = _497_fa_stereo_px.x > 0.0f;\n    bool _5608;\n    if (_5600)\n    {\n        _5608 = gl_FragCoord.x >= _497_fa_stereo_px.x;\n    }\n    else\n    {\n        _5608 = _5600;\n    }\n    float4 _5609;\n    if (_5608)\n    {\n        _5609 = _497_fa_camera_pos_r;\n    }\n    else\n    {\n        _5609 = _497_fa_camera_pos;\n    }\n    float _5620 = length(world - _5609.xyz);\n    float _5629 = 1.0f - smoothstep(0.5f * _497_fa_ct_b.x, _497_fa_ct_b.x, _5620);\n    if (_5629 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _5635 = len;\n    float _5638 = min(_5635, 0.89999997615814208984375f * dist);\n    len = _5638;\n    float _5644 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _5620);\n    float _5649 = _5644 + (0.5f * _5638);\n    float3 _5655 = world + (gn * _5644);\n    float _5657 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _5718;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5672 = (float(k) + _5657) * 0.083333335816860198974609375f;\n        float3 _5680 = _5655 + (l * (_5672 * len));\n        float4 _5686 = float4(_5680, 1.0f);\n        float _5691 = dot(_497_fa_ct_vpw, _5686);\n        if (_5691 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _5709 = float2(dot(_497_fa_ct_vpx, _5686), dot(_497_fa_ct_vpy, _5686)) / _5691.xx;\n        float _5713 = _5709.x * 0.5f;\n        float _5714 = _5713 + 0.5f;\n        if (_497_fa_ct_a.y > 0.5f)\n        {\n            _5718 = (_5709.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _5718 = 0.5f - (_5709.y * 0.5f);\n        }\n        bool _5734 = _5714 < 0.0f;\n        bool _5741;\n        if (!_5734)\n        {\n            _5741 = _5714 >= 1.0f;\n        }\n        else\n        {\n            _5741 = _5734;\n        }\n        bool _5748;\n        if (!_5741)\n        {\n            _5748 = _5718 < 0.0f;\n        }\n        else\n        {\n            _5748 = _5741;\n        }\n        bool _5755;\n        if (!_5748)\n        {\n            _5755 = _5718 >= 1.0f;\n        }\n        else\n        {\n            _5755 = _5748;\n        }\n        if (_5755)\n        {\n            break;\n        }\n        float4 _5779 = fa_screen_tex.Load(int3(clamp(int2(float2(_5714, _5718) * _497_fa_ct_a.zw), int2(0, 0), int2(_497_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_5779.w < 0.5f)\n        {\n            continue;\n        }\n        float _5797 = (dot(_497_fa_ct_fwd.xyz, _5680) + _497_fa_ct_fwd.w) - _5779.x;\n        if ((_5797 > _5644) && (_5797 < _5649))\n        {\n            occ = max(occ, (1.0f - (_5672 * _5672)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_5714, 0.5f - _5713), min(_5718, 1.0f - _5718))));\n        }\n    }\n    return 1.0f - (occ * _5629);\n}\n\nfloat fa_light_shadow(int n, SurfaceInput i)\n{\n    bool _6017 = n < 0;\n    bool _6024;\n    if (!_6017)\n    {\n        _6024 = n >= fa_light_count();\n    }\n    else\n    {\n        _6024 = _6017;\n    }\n    if (_6024)\n    {\n        return 1.0f;\n    }\n    int param = n;\n    int _6031 = fa_cl_light(param);\n    float dist = 1000000000.0f;\n    float sh = 1.0f;\n    float3 l;\n    if ((n == 0) && (fa_cl_ndir >= 1))\n    {\n        int param_1 = 0;\n        float3 _6046 = normalize(fa_light_texel(param_1).xyz);\n        l = _6046;\n        float3 param_2 = i.world_normal;\n        float3 param_3 = _6046;\n        float _6052 = fa_shadow_factor(param_2, param_3);\n        sh = _6052;\n    }\n    else\n    {\n        if (_6031 < fa_cl_ndir)\n        {\n            int param_4 = _6031;\n            int param_5 = fa_light_base(param_4);\n            l = normalize(fa_light_texel(param_5).xyz);\n        }\n        else\n        {\n            int param_6 = _6031;\n            int param_7 = fa_light_base(param_6);\n            float3 _6073 = fa_light_texel(param_7).xyz;\n            float3 _6078 = _6073 - i.world_pos;\n            float _6080 = length(_6078);\n            dist = _6080;\n            float3 _6085 = _6078 / max(_6080, 9.9999997473787516355514526367188e-05f).xxx;\n            l = _6085;\n            int param_8 = _6031;\n            float3 param_9 = _6073;\n            float3 param_10 = i.world_pos;\n            float3 param_11 = i.world_normal;\n            float3 param_12 = _6085;\n            float _6098 = fa_shadow_local_rt(param_8, param_9, param_10, param_11, param_12);\n            sh = _6098;\n        }\n    }\n    if (_497_fa_ct_a.x > 0.5f)\n    {\n        int param_13 = _6031;\n        float3 param_14 = i.world_pos;\n        float3 param_15 = i.world_normal;\n        float3 param_16 = l;\n        float param_17 = dist;\n        sh *= fa_contact_shadow(param_13, param_14, param_15, param_16, param_17);\n    }\n    return sh;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5362_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5362_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_497_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5354 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5354;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_497_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _5419 = (1.0f - _497_fa_rpa_tile.w) - _497_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _5424 = _497_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_5419 > 0.0005000000237487256526947021484375f)\n    {\n        if (_5424)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _497_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5419;\n            }\n        }\n        else\n        {\n            amb = _497_fa_ambient.xyz * _5419;\n        }\n    }\n    bool _5475 = _497_fa_rpa_tile.w > 0.0f;\n    if (_5475)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _497_fa_rpa_tile.xy;\n            float param_4 = _497_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _497_fa_rpa_tile.w);\n        }\n    }\n    bool _5506 = _497_fa_rpb_tile.w > 0.0f;\n    if (_5506)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _497_fa_rpb_tile.xy;\n            float param_7 = _497_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _497_fa_rpb_tile.w);\n        }\n    }\n    if ((_5424 || _5475) || _5506)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 lighting(SurfaceInput i, Surface s)\n{\n    float3 _6191 = normalize(s.normal);\n    float3 param = _6198_shadeColor.xyz;\n    float3 _6205 = toonShade;\n    float3 _6212 = (fa_param_color(param) * _6205) * lerp(1.0f.xxx, s.albedo, _6198_shadeFromBase.xxx);\n    float _6217 = clamp(_6198_shadingToony, 0.0f, 0.999000012874603271484375f);\n    float3 lit = 0.0f.xxx;\n    float3 direct = 0.0f.xxx;\n    int _6221 = fa_light_count();\n    float3 _6273;\n    for (int k = 0; k < _6221; k++)\n    {\n        int param_1 = k;\n        SurfaceInput param_2 = i;\n        LightSample _6236 = fa_light_unshadowed(param_1, param_2);\n        float _6252 = clamp((((dot(_6191, _6236.direction) + _6198_shadingShift) + 1.0f) - _6217) / (2.0f - (2.0f * _6217)), 0.0f, 1.0f);\n        float band = _6252;\n        if (_6252 > 0.0f)\n        {\n            int param_3 = k;\n            SurfaceInput param_4 = i;\n            float _6261 = fa_light_shadow(param_3, param_4);\n            band *= _6261;\n        }\n        direct += (_6236.color * band);\n        if (_6236.type == 0)\n        {\n            _6273 = lerp(_6212, s.albedo, band.xxx);\n        }\n        else\n        {\n            _6273 = s.albedo * band;\n        }\n        lit += (_6273 * _6236.color);\n    }\n    float3 param_5 = _6191;\n    float3 param_6 = float3(0.0f, 1.0f, 0.0f);\n    float3 param_7 = float3(0.0f, -1.0f, 0.0f);\n    float3 _6313 = lerp(fa_ambient_light(param_5), (fa_ambient_light(param_6) + fa_ambient_light(param_7)) * 0.5f, _6198_ambientFlat.xxx) * s.occlusion;\n    float3 param_8 = _6198_matcapColor.xyz;\n    float3 param_9 = _6198_rimColor.xyz;\n    return (lit + (_6313 * s.albedo)) + (((fa_param_color(param_8) * toonMatcap) + (fa_param_color(param_9) * pow(clamp((1.0f - dot(_6191, i.view_dir)) + _6198_rimLift, 0.0f, 1.0f), max(_6198_rimPower, 0.001000000047497451305389404296875f)))) * (toonRim * lerp(1.0f.xxx, direct + _6313, _6198_rimLighting.xxx)));\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2293_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2293_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4577 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4580;\n            if (_4577 == 0)\n            {\n                _4580 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4588;\n                if (_4577 == 1)\n                {\n                    _4588 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4596;\n                    if (_4577 == 2)\n                    {\n                        _4596 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4604;\n                        if (_4577 == 3)\n                        {\n                            _4604 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4613 = (_4577 == 4).xxx;\n                            _4604 = float3(_4613.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4613.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4613.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4596 = _4604;\n                    }\n                    _4588 = _4596;\n                }\n                _4580 = _4588;\n            }\n            paint = lerp(_4580, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4635 = int(_2293_fa_shadow_cfg.x + 0.5f);\n    float _4645 = dot(world - _2293_fa_shadow_eye.xyz, _2293_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4648 = _4635 > 0;\n    bool _4657;\n    if (_4648)\n    {\n        int param = _4635 - 1;\n        _4657 = _4645 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4657 = _4648;\n    }\n    if (_4657)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4661 = _4635 > 1;\n        bool _4668;\n        if (_4661)\n        {\n            _4668 = _4645 > _2293_fa_shadow_split.x;\n        }\n        else\n        {\n            _4668 = _4661;\n        }\n        if (_4668)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4672 = _4635 > 2;\n        bool _4679;\n        if (_4672)\n        {\n            _4679 = _4645 > _2293_fa_shadow_split.y;\n        }\n        else\n        {\n            _4679 = _4672;\n        }\n        if (_4679)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4683 = _4635 > 3;\n        bool _4690;\n        if (_4683)\n        {\n            _4690 = _4645 > _2293_fa_shadow_split.z;\n        }\n        else\n        {\n            _4690 = _4683;\n        }\n        if (_4690)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _6432 = int2(frag) & int2(3, 3);\n    int _6435 = _6432.x;\n    int _6438 = _6432.y;\n    int _6439 = _6438 & 1;\n    int _6452 = _6438 >> 1;\n    return (float((4 * ((2 * ((_6435 & 1) ^ _6439)) + _6439)) + ((2 * ((_6435 >> 1) ^ _6452)) + _6452)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _6474 = _497_fa_retro.z > 0.5f;\n    if (_6474)\n    {\n        float3 param = c;\n        float3 _6479 = fa_linear_to_srgb(param);\n        c = _6479;\n    }\n    float _6484 = exp2(_497_fa_retro.x) - 1.0f;\n    float _6489;\n    if (_497_fa_retro.y > 0.5f)\n    {\n        float _6499;\n        if (gl_FragCoord.x >= _497_fa_stereo_px.x)\n        {\n            _6499 = _497_fa_stereo_px.x;\n        }\n        else\n        {\n            _6499 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_6499, 0.0f);\n        _6489 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6489 = 0.5f;\n    }\n    c = floor((c * _6484) + _6489.xxx) / _6484.xxx;\n    if (_6474)\n    {\n        float3 param_2 = c;\n        float3 _6529 = fa_srgb_to_linear(param_2);\n        c = _6529;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _8082 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _8082 = -_8082;\n    }\n    float2 param = fa_uv;\n    float2 _7570 = fa_retro_uv(param);\n    float4 _8085 = fa_vertex_color;\n    bool _7578 = fa_vertex_color.w < (-0.5f);\n    if (_7578)\n    {\n        _8085 = 1.0f.xxxx;\n    }\n    bool _7586 = _497_fa_stereo_px.x > 0.0f;\n    bool _7594;\n    if (_7586)\n    {\n        _7594 = gl_FragCoord.x >= _497_fa_stereo_px.x;\n    }\n    else\n    {\n        _7594 = _7586;\n    }\n    float4 _7595;\n    if (_7594)\n    {\n        _7595 = _497_fa_camera_pos_r;\n    }\n    else\n    {\n        _7595 = _497_fa_camera_pos;\n    }\n    float3 _7607 = normalize(_7595.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _8095 = { fa_world_pos, _8082, fa_world_tangent, _7570, _8085, _7607, gl_FrontFacing };\n    SurfaceInput param_2 = _8095;\n    Surface _7615 = fa_standard_surface(param_2);\n    float3 _8113 = _7615.albedo;\n    float _8114 = _7615.alpha;\n    float3 _8115 = _7615.normal;\n    float _8116 = _7615.metallic;\n    float _8117 = _7615.roughness;\n    float _8118 = _7615.occlusion;\n    float3 _8119 = _7615.emission;\n    float _8120 = _7615.clearcoat;\n    float _8121 = _7615.clearcoat_roughness;\n    float3 _8122 = _7615.sheen_color;\n    float _8123 = _7615.sheen_roughness;\n    float _8124 = _7615.anisotropy;\n    float _8125 = _7615.anisotropy_rotation;\n    float _8126 = _7615.specular;\n    float _8127 = _7615.ior;\n    float3 _8128 = _7615.specular_color;\n    float _8129 = _7615.transmission;\n    float _8130 = _7615.thickness;\n    float3 _8131 = _7615.attenuation_color;\n    float _8132 = _7615.attenuation_distance;\n    float _8133 = _7615.hair;\n    float _8134 = _7615.hair_shift;\n    float _8135 = _7615.hair_secondary_shift;\n    float3 _8136 = _7615.hair_secondary_color;\n    float _8137 = _7615.hair_wrap;\n    float2 _8138 = _7615.hair_flow;\n    SurfaceInput _8103 = { fa_world_pos, _8082, fa_world_tangent, _7570, _8085, _7607, gl_FrontFacing };\n    SurfaceInput param_3 = _8103;\n    Surface param_4 = _7615;\n    surface(param_3, param_4);\n    _8113 = param_4.albedo;\n    _8114 = param_4.alpha;\n    _8115 = param_4.normal;\n    _8116 = param_4.metallic;\n    _8117 = param_4.roughness;\n    _8118 = param_4.occlusion;\n    _8119 = param_4.emission;\n    _8120 = param_4.clearcoat;\n    _8121 = param_4.clearcoat_roughness;\n    _8122 = param_4.sheen_color;\n    _8123 = param_4.sheen_roughness;\n    _8124 = param_4.anisotropy;\n    _8125 = param_4.anisotropy_rotation;\n    _8126 = param_4.specular;\n    _8127 = param_4.ior;\n    _8128 = param_4.specular_color;\n    _8129 = param_4.transmission;\n    _8130 = param_4.thickness;\n    _8131 = param_4.attenuation_color;\n    _8132 = param_4.attenuation_distance;\n    _8133 = param_4.hair;\n    _8134 = param_4.hair_shift;\n    _8135 = param_4.hair_secondary_shift;\n    _8136 = param_4.hair_secondary_color;\n    _8137 = param_4.hair_wrap;\n    _8138 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _8082;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _8113 = param_7;\n    _8115 = param_8;\n    if (_497_fa_emissive.w < 0.5f)\n    {\n        Surface _8244 = { _8113, _8114, _8115, _8116, _8117, _8118, _8119, _8120, _8121, _8122, _8123, _8124, _8125, _8126, _8127, _8128, _8129, _8130, _8131, _8132, _8133, _8134, _8135, _8136, _8137, _8138 };\n        Surface param_9 = _8244;\n        float3 param_10 = _8082;\n        fa_apply_weather(param_9, param_10);\n        _8113 = param_9.albedo;\n        _8114 = param_9.alpha;\n        _8115 = param_9.normal;\n        _8116 = param_9.metallic;\n        _8117 = param_9.roughness;\n        _8118 = param_9.occlusion;\n        _8119 = param_9.emission;\n        _8120 = param_9.clearcoat;\n        _8121 = param_9.clearcoat_roughness;\n        _8122 = param_9.sheen_color;\n        _8123 = param_9.sheen_roughness;\n        _8124 = param_9.anisotropy;\n        _8125 = param_9.anisotropy_rotation;\n        _8126 = param_9.specular;\n        _8127 = param_9.ior;\n        _8128 = param_9.specular_color;\n        _8129 = param_9.transmission;\n        _8130 = param_9.thickness;\n        _8131 = param_9.attenuation_color;\n        _8132 = param_9.attenuation_distance;\n        _8133 = param_9.hair;\n        _8134 = param_9.hair_shift;\n        _8135 = param_9.hair_secondary_shift;\n        _8136 = param_9.hair_secondary_color;\n        _8137 = param_9.hair_wrap;\n        _8138 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_7578)\n    {\n        float3 _7659;\n        if (_497_fa_retro.z > 0.5f)\n        {\n            float3 param_11 = fa_vertex_color.xyz;\n            float3 _7665 = fa_srgb_to_linear(param_11);\n            _7659 = _7665;\n        }\n        else\n        {\n            _7659 = fa_vertex_color.xyz;\n        }\n        result = _7659;\n    }\n    else\n    {\n        if (_497_fa_emissive.w > 0.5f)\n        {\n            result = _8113;\n        }\n        else\n        {\n            float3 _7684 = _8115;\n            float3 _7685 = normalize(_7684);\n            _8115 = _7685;\n            SurfaceInput _8111 = { fa_world_pos, _8082, fa_world_tangent, _7570, _8085, _7607, gl_FrontFacing };\n            SurfaceInput param_12 = _8111;\n            Surface _8297 = { _8113, _8114, _7685, _8116, _8117, _8118, _8119, _8120, _8121, _8122, _8123, _8124, _8125, _8126, _8127, _8128, _8129, _8130, _8131, _8132, _8133, _8134, _8135, _8136, _8137, _8138 };\n            Surface param_13 = _8297;\n            float3 _7696 = lighting(param_12, param_13);\n            result = _7696;\n        }\n    }\n    if (!_7578)\n    {\n        result += _8119;\n    }\n    float3 param_14 = result;\n    float3 param_15 = fa_world_pos;\n    result = fa_shadow_debug(param_14, param_15);\n    bool _7714 = _497_fa_fog.w > 0.0f;\n    bool _7721;\n    if (!_7714)\n    {\n        _7721 = _497_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _7721 = _7714;\n    }\n    if (_7721)\n    {\n        bool _7737;\n        if (_7586)\n        {\n            _7737 = gl_FragCoord.x >= _497_fa_stereo_px.x;\n        }\n        else\n        {\n            _7737 = _7586;\n        }\n        float4 _7738;\n        if (_7737)\n        {\n            _7738 = _497_fa_camera_pos_r;\n        }\n        else\n        {\n            _7738 = _497_fa_camera_pos;\n        }\n        float3 _7748 = fa_world_pos - _7738.xyz;\n        float _7754 = dot(_7748, _497_fa_fog_c.xyz);\n        bool _7758 = _497_fa_fog_c.w > 0.5f;\n        float _7759;\n        if (_7758)\n        {\n            _7759 = _7754;\n        }\n        else\n        {\n            _7759 = length(_7748);\n        }\n        float _7771 = _7759 - _497_fa_fog_b.x;\n        if (_7771 > 0.0f)\n        {\n            float _7780 = _497_fa_fog.w * _7771;\n            float tau = _7780 * _7780;\n            if (_497_fa_fog_b.y > 0.0f)\n            {\n                float _7796;\n                if (_7758)\n                {\n                    _7796 = fa_world_pos.y - (_497_fa_fog_c.y * _7754);\n                }\n                else\n                {\n                    bool _7816;\n                    if (_7586)\n                    {\n                        _7816 = gl_FragCoord.x >= _497_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _7816 = _7586;\n                    }\n                    float4 _7817;\n                    if (_7816)\n                    {\n                        _7817 = _497_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _7817 = _497_fa_camera_pos;\n                    }\n                    _7796 = _7817.y;\n                }\n                float _7836 = lerp(_7796, fa_world_pos.y, clamp(_497_fa_fog_b.x / _7759, 0.0f, 1.0f));\n                float _7840 = fa_world_pos.y - _7836;\n                float _7845 = _7836 - _497_fa_fog_b.z;\n                float _7850 = fa_world_pos.y - _497_fa_fog_b.z;\n                bool _7853 = _7845 <= 0.0f;\n                bool _7854 = !_7853;\n                bool _7860;\n                if (_7854)\n                {\n                    _7860 = _497_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _7860 = _7853;\n                }\n                float _7861;\n                if (_7860)\n                {\n                    _7861 = _497_fa_fog_b.y;\n                }\n                else\n                {\n                    _7861 = _497_fa_fog_b.y * exp(-min(_497_fa_fog_b.w * _7845, 80.0f));\n                }\n                bool _7888;\n                if (_7854)\n                {\n                    _7888 = _497_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _7888 = _7853;\n                }\n                float _7889;\n                if (_7888)\n                {\n                    _7889 = _497_fa_fog_b.y * _7845;\n                }\n                else\n                {\n                    _7889 = (_497_fa_fog_b.y * (1.0f - exp(-min(_497_fa_fog_b.w * _7845, 80.0f)))) / _497_fa_fog_b.w;\n                }\n                bool _7914 = _7850 <= 0.0f;\n                bool _7921;\n                if (!_7914)\n                {\n                    _7921 = _497_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _7921 = _7914;\n                }\n                float _7922;\n                if (_7921)\n                {\n                    _7922 = _497_fa_fog_b.y * _7850;\n                }\n                else\n                {\n                    _7922 = (_497_fa_fog_b.y * (1.0f - exp(-min(_497_fa_fog_b.w * _7850, 80.0f)))) / _497_fa_fog_b.w;\n                }\n                float _7949;\n                if (abs(_7840) < 0.001000000047497451305389404296875f)\n                {\n                    _7949 = _7861;\n                }\n                else\n                {\n                    _7949 = (_7922 - _7889) / _7840;\n                }\n                tau += (_7771 * max(_7949, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_497_fa_retro.w > 0.5f)\n            {\n                f = clamp((_7759 - _497_fa_retro_b.x) / max(_497_fa_retro_b.y - _497_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _497_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_497_fa_retro.x > 0.0f)\n    {\n        float3 param_16 = result;\n        float3 _8019 = fa_retro_depth(param_16);\n        result = _8019;\n    }\n    fa_frag_color = float4(result, _8114);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_497",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2293",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6198",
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
            "inst_name": "_497",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2293",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6198",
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
            "inst_name": "_497",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2293",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6198",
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
            "inst_name": "_497",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2293",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6198",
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
