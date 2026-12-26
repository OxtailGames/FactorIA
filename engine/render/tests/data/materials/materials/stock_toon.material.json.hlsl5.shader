{
  "format": "factoria.shader/1",
  "engine": "0.79.0",
  "template": "b08eda4ce4e93a2ecd4b2179d3374bcce0a0ff7afcab0ef3c778db4304328105",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstatic const LightSample _7107 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, 0 };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _447_fa_camera_pos : packoffset(c0);\n    float4 _447_fa_ambient : packoffset(c1);\n    float4 _447_fa_base_color : packoffset(c2);\n    float4 _447_fa_emissive : packoffset(c3);\n    float4 _447_fa_model_emissive : packoffset(c4);\n    float4 _447_fa_pbr : packoffset(c5);\n    float4 _447_fa_maps : packoffset(c6);\n    float4 _447_fa_fog : packoffset(c7);\n    float4 _447_fa_fog_b : packoffset(c8);\n    float4 _447_fa_fog_c : packoffset(c9);\n    float4 _447_fa_counts : packoffset(c10);\n    float4 _447_fa_env_sky : packoffset(c11);\n    float4 _447_fa_env_horizon : packoffset(c12);\n    float4 _447_fa_time : packoffset(c13);\n    float4 _447_fa_cl_vpx : packoffset(c14);\n    float4 _447_fa_cl_vpy : packoffset(c15);\n    float4 _447_fa_cl_vpw : packoffset(c16);\n    float4 _447_fa_cl_fwd : packoffset(c17);\n    float4 _447_fa_cl_grid : packoffset(c18);\n    float4 _447_fa_cl_info : packoffset(c19);\n    float4 _447_fa_layers_a : packoffset(c20);\n    float4 _447_fa_layers_b : packoffset(c21);\n    float4 _447_fa_layers_c : packoffset(c22);\n    float4 _447_fa_layers_d : packoffset(c23);\n    float4 _447_fa_ct_a : packoffset(c24);\n    float4 _447_fa_ct_b : packoffset(c25);\n    float4 _447_fa_ct_vpx : packoffset(c26);\n    float4 _447_fa_ct_vpy : packoffset(c27);\n    float4 _447_fa_ct_vpw : packoffset(c28);\n    float4 _447_fa_ct_fwd : packoffset(c29);\n    float4 _447_fa_tr_a : packoffset(c30);\n    float4 _447_fa_tr_b : packoffset(c31);\n    float4 _447_fa_probe_sh[9] : packoffset(c32);\n    float4 _447_fa_atlas : packoffset(c41);\n    float4 _447_fa_rpa_tile : packoffset(c42);\n    float4 _447_fa_rpa_pos : packoffset(c43);\n    float4 _447_fa_rpa_bx : packoffset(c44);\n    float4 _447_fa_rpa_by : packoffset(c45);\n    float4 _447_fa_rpa_bz : packoffset(c46);\n    float4 _447_fa_rpb_tile : packoffset(c47);\n    float4 _447_fa_rpb_pos : packoffset(c48);\n    float4 _447_fa_rpb_bx : packoffset(c49);\n    float4 _447_fa_rpb_by : packoffset(c50);\n    float4 _447_fa_rpb_bz : packoffset(c51);\n    float4 _447_fa_gi : packoffset(c52);\n    float4 _447_fa_gi_px : packoffset(c53);\n    float4 _447_fa_retro : packoffset(c54);\n    float4 _447_fa_retro_b : packoffset(c55);\n    float4 _447_fa_layers_e : packoffset(c56);\n    float4 _447_fa_layers_f : packoffset(c57);\n    float4 _447_fa_leaf_a : packoffset(c58);\n    float4 _447_fa_leaf_b : packoffset(c59);\n    float4 _447_fa_weather : packoffset(c60);\n    float4 _447_fa_weather2 : packoffset(c61);\n    float4 _447_fa_weather3 : packoffset(c62);\n    float4 _447_fa_weather4 : packoffset(c63);\n    float4 _447_fa_camera_pos_r : packoffset(c64);\n    float4 _447_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2176_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2176_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2176_fa_shadow_info[4] : packoffset(c20);\n    float4 _2176_fa_shadow_split : packoffset(c24);\n    float4 _2176_fa_shadow_cfg : packoffset(c25);\n    float4 _2176_fa_shadow_bias : packoffset(c26);\n    float4 _2176_fa_shadow_eye : packoffset(c27);\n    float4 _2176_fa_shadow_fwd : packoffset(c28);\n    float4 _2176_fa_shadow_lcfg : packoffset(c29);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _4678_ambientFlat : packoffset(c0);\n    float _4678_fa_pad0 : packoffset(c0.y);\n    float _4678_fa_pad1 : packoffset(c0.z);\n    float _4678_fa_pad2 : packoffset(c0.w);\n    float4 _4678_matcapColor : packoffset(c1);\n    float4 _4678_outlineColor : packoffset(c2);\n    float _4678_outlineWidth : packoffset(c3);\n    float _4678_fa_pad3 : packoffset(c3.y);\n    float _4678_fa_pad4 : packoffset(c3.z);\n    float _4678_fa_pad5 : packoffset(c3.w);\n    float4 _4678_rimColor : packoffset(c4);\n    float _4678_rimLift : packoffset(c5);\n    float _4678_fa_pad6 : packoffset(c5.y);\n    float _4678_fa_pad7 : packoffset(c5.z);\n    float _4678_fa_pad8 : packoffset(c5.w);\n    float _4678_rimLighting : packoffset(c6);\n    float _4678_fa_pad9 : packoffset(c6.y);\n    float _4678_fa_pad10 : packoffset(c6.z);\n    float _4678_fa_pad11 : packoffset(c6.w);\n    float _4678_rimPower : packoffset(c7);\n    float _4678_fa_pad12 : packoffset(c7.y);\n    float _4678_fa_pad13 : packoffset(c7.z);\n    float _4678_fa_pad14 : packoffset(c7.w);\n    float4 _4678_shadeColor : packoffset(c8);\n    float _4678_shadeFromBase : packoffset(c9);\n    float _4678_fa_pad15 : packoffset(c9.y);\n    float _4678_fa_pad16 : packoffset(c9.z);\n    float _4678_fa_pad17 : packoffset(c9.w);\n    float _4678_shadingShift : packoffset(c10);\n    float _4678_fa_pad18 : packoffset(c10.y);\n    float _4678_fa_pad19 : packoffset(c10.z);\n    float _4678_fa_pad20 : packoffset(c10.w);\n    float _4678_shadingToony : packoffset(c11);\n    float _4678_fa_pad21 : packoffset(c11.y);\n    float _4678_fa_pad22 : packoffset(c11.z);\n    float _4678_fa_pad23 : packoffset(c11.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t10);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t11);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t12);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t13);\nTexture2D<float4> fa_probe_atlas : register(t9);\nTexture2D<float4> shadeTex : register(t8);\nSamplerState shadeTex_smp : register(s4);\nTexture2D<float4> matcapTex : register(t6);\nSamplerState matcapTex_smp : register(s2);\nTexture2D<float4> rimTex : register(t7);\nSamplerState rimTex_smp : register(s3);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_water_see;\nstatic float fa_rt_slope;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _4896;\n    if (_447_fa_retro_b.z > 0.5f)\n    {\n        _4896 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _4896 = uv;\n    }\n    return _4896;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1447 = _447_fa_cl_info.x < 0.0f;\n    bool _1454;\n    if (!_1447)\n    {\n        _1454 = _447_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1454 = _1447;\n    }\n    bool _1462;\n    if (!_1454)\n    {\n        _1462 = _447_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1462 = _1454;\n    }\n    bool _1469;\n    if (!_1462)\n    {\n        _1469 = _447_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1469 = _1462;\n    }\n    bool _1476;\n    if (!_1469)\n    {\n        _1476 = _447_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1476 = _1469;\n    }\n    if (_1476)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1486 = float4(world_pos, 1.0f);\n    float _1492 = dot(_447_fa_cl_vpw, _1486);\n    if (!(_1492 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1514 = float2(dot(_447_fa_cl_vpx, _1486), dot(_447_fa_cl_vpy, _1486)) / _1492.xx;\n    int _1518 = int(_447_fa_cl_grid.x);\n    int _1522 = int(_447_fa_cl_grid.y);\n    int param = (int(_447_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_447_fa_cl_fwd.xyz, world_pos) + _447_fa_cl_fwd.w, _447_fa_cl_grid.w) / _447_fa_cl_grid.w) * _447_fa_cl_grid.z)), 0, int(_447_fa_cl_info.y) - 1) * _1522) + clamp(int(floor(((_1514.y * 0.5f) + 0.5f) * _447_fa_cl_grid.y)), 0, _1522 - 1)) * _1518)) + clamp(int(floor(((_1514.x * 0.5f) + 0.5f) * _447_fa_cl_grid.x)), 0, _1518 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1598 = fa_cluster_texel(param);\n    return int2(int(_1598.x), int(_1598.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _4389 = dot(_447_fa_ct_fwd.xyz, world_pos) + _447_fa_ct_fwd.w;\n    float _4392 = fwidth(_4389);\n    bool _4395 = _447_fa_ct_b.y > 0.5f;\n    bool _4402;\n    if (!_4395)\n    {\n        _4402 = _447_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _4402 = _4395;\n    }\n    if (_4402)\n    {\n        fa_rt_slope = min(1.5f * _4392, 0.100000001490116119384765625f * _4389);\n    }\n    fa_cl_ndir = int(_447_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _4418 = fa_cluster_lookup(param);\n    fa_cl_slot = _4418.x;\n    fa_cl_local = _4418.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _4880 = fa_linear_to_srgb(param);\n        c = _4880;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _4888 = fa_srgb_to_linear(param_1);\n            c = _4888;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _356;\n    if (i.front_facing)\n    {\n        _356 = i.world_normal;\n    }\n    else\n    {\n        _356 = -i.world_normal;\n    }\n    float3 _380 = normalize(i.world_tangent.xyz - (_356 * dot(_356, i.world_tangent.xyz)));\n    float3 _407 = normalize(((_380 * m.x) + ((cross(_356, _380) * i.world_tangent.w) * m.y)) + (_356 * m.z));\n    float3 _410;\n    if (i.front_facing)\n    {\n        _410 = _407;\n    }\n    else\n    {\n        _410 = -_407;\n    }\n    return _410;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _447_fa_env_horizon.w);\n    float param = _447_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _5041 = fa_tex_fix(param_2, param_3);\n    float4 _7042 = base_t;\n    _7042.x = _5041.x;\n    _7042.y = _5041.y;\n    _7042.z = _5041.z;\n    base_t = _7042;\n    float4 _5055 = (_7042 * _447_fa_base_color) * i.vertex_color;\n    float3 _6842 = i.world_normal;\n    float2 _6865 = 0.0f.xx;\n    if (_447_fa_maps.z > 0.5f)\n    {\n        float param_4 = _447_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _447_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _5091 = fa_tex_fix(param_6, param_7);\n        float3 m = (_5091 * 2.0f) - 1.0f.xxx;\n        bool _5098 = _447_fa_layers_f.w > 0.5f;\n        bool _5105;\n        if (_5098)\n        {\n            _5105 = _447_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _5105 = _5098;\n        }\n        if (_5105)\n        {\n            _6865 = m.xy;\n        }\n        else\n        {\n            float3 _5114 = m;\n            float2 _5116 = _5114.xy * _447_fa_maps.x;\n            float3 _7050 = _5114;\n            _7050.x = _5116.x;\n            _7050.y = _5116.y;\n            m = _7050;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _7050;\n            _6842 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _447_fa_env_horizon.w);\n    float param_10 = _447_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _5146 = fa_tex_fix(param_12, param_13);\n    float4 _7053 = mrt;\n    _7053.x = _5146.x;\n    _7053.y = _5146.y;\n    _7053.z = _5146.z;\n    mrt = _7053;\n    float4 _5176 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _447_fa_env_horizon.w);\n    float param_14 = _447_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _5176.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _5187 = fa_tex_fix(param_16, param_17);\n    float param_18 = _447_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _447_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _5219 = fa_tex_fix(param_20, param_21);\n    float _6847 = _447_fa_layers_a.x;\n    float _6848 = _447_fa_layers_a.y;\n    float _6851 = _447_fa_layers_a.z;\n    float _6850 = _447_fa_layers_b.w;\n    float _6853 = _447_fa_layers_c.x;\n    if (_447_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_447_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _6847 *= _5187.y;\n            _6848 *= _5187.z;\n            _6850 *= _5176.w;\n        }\n        if (_447_fa_layers_c.z > 1.5f)\n        {\n            _6851 *= mrt.x;\n            _6853 *= mrt.w;\n        }\n    }\n    Surface _6892 = { _5055.xyz, _5055.w, _6842, clamp(_447_fa_pbr.x * _5146.z, 0.0f, 1.0f), clamp(_447_fa_pbr.y * _5146.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_447_fa_maps.y * (_5187.x - 1.0f)), _447_fa_emissive.xyz + (_447_fa_model_emissive.xyz * _5219), _6847, _6848, _447_fa_layers_b.xyz, _6850, _6851, _447_fa_layers_a.w, _6853, _447_fa_layers_c.y, _447_fa_layers_d.xyz, _447_fa_tr_a.x, _447_fa_tr_a.y, _447_fa_tr_b.xyz, _447_fa_tr_a.z, _447_fa_layers_e.x, _447_fa_layers_e.y, _447_fa_layers_e.z, _447_fa_layers_f.xyz, _447_fa_layers_e.w, _6865 };\n    return _6892;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n    float3 _4605 = normalize(s.normal);\n    float3 _4618 = normalize(float3(i.view_dir.z, 0.0f, -i.view_dir.x) + float3(9.9999997473787516355514526367188e-06f, 0.0f, 0.0f));\n    toonShade = shadeTex.SampleBias(shadeTex_smp, i.uv, _447_fa_env_horizon.w).xyz;\n    toonMatcap = matcapTex.SampleBias(matcapTex_smp, (float2(dot(_4618, _4605), -dot(cross(i.view_dir, _4618), _4605)) * 0.49500000476837158203125f) + 0.5f.xx, _447_fa_env_horizon.w).xyz;\n    toonRim = rimTex.SampleBias(rimTex_smp, i.uv, _447_fa_env_horizon.w).xyz;\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1671 = rect.zw - rect.xy;\n    float2 _1675 = _1671 * atlas;\n    float2 _1679 = ddx * _1675;\n    float2 _1683 = ddy * _1675;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1671), clamp(0.5f * log2(max(max(dot(_1679, _1679), dot(_1683, _1683)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1716 = _447_fa_counts.y < 0.5f;\n    bool _1723;\n    if (!_1716)\n    {\n        _1723 = _447_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1723 = _1716;\n    }\n    if (_1723)\n    {\n        return;\n    }\n    float3 _1729 = ddx(world_pos);\n    float3 _1732 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1736 = fa_cluster_texel(param);\n    int _1740 = int(_1736.w);\n    if (_1740 < 1)\n    {\n        return;\n    }\n    int _1750 = int(_447_fa_counts.y + 0.5f);\n    int param_1 = _1750;\n    float4 _1754 = fa_light_texel(param_1);\n    float2 _1757 = _1754.yz;\n    int _1761 = int(_1754.w);\n    int param_2 = _1750 + 1;\n    float4 _1766 = fa_light_texel(param_2);\n    float _1767 = _1766.x;\n    int _1773 = int(_447_fa_counts.w + 0.5f) - 1;\n    int _1777 = int(_1736.z);\n    float3 _2042;\n    for (int k = 0; k < _1740; k++)\n    {\n        int _1790 = _1777 + k;\n        int param_3 = _1761 + (_1790 >> 2);\n        int _1807 = (_1750 + 2) + (int(fa_light_texel(param_3)[_1790 & 3]) * 7);\n        int param_4 = _1807 + 6;\n        float4 _1812 = fa_light_texel(param_4);\n        if (((int(_1812.w + 0.5f) >> _1773) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1807;\n        float4 _1827 = fa_light_texel(param_5);\n        int param_6 = _1807 + 1;\n        float4 _1832 = fa_light_texel(param_6);\n        int param_7 = _1807 + 2;\n        float4 _1837 = fa_light_texel(param_7);\n        float3 _1840 = _1827.xyz;\n        float _1845 = dot(_1840, world_pos) + _1827.w;\n        float3 _1847 = _1832.xyz;\n        float _1852 = dot(_1847, world_pos) + _1832.w;\n        float3 _1854 = _1837.xyz;\n        float _1859 = dot(_1854, world_pos) + _1837.w;\n        bool _1864 = abs(_1845) > 0.5f;\n        bool _1872;\n        if (!_1864)\n        {\n            _1872 = abs(_1852) > 0.5f;\n        }\n        else\n        {\n            _1872 = _1864;\n        }\n        bool _1880;\n        if (!_1872)\n        {\n            _1880 = abs(_1859) > 0.5f;\n        }\n        else\n        {\n            _1880 = _1872;\n        }\n        if (_1880)\n        {\n            continue;\n        }\n        float _1895 = clamp(dot(geo_normal, normalize(_1854)) * _1812.z, 0.0f, 1.0f);\n        if (_1895 <= 0.0f)\n        {\n            continue;\n        }\n        float _1915 = (clamp((0.5f - abs(_1859)) * 10.0f, 0.0f, 1.0f) * _1895) * _1812.x;\n        float2 _1923 = float2(_1845 + 0.5f, 0.5f - _1852);\n        float2 _1933 = float2(dot(_1840, _1729), dot(_1847, _1729));\n        float2 _1943 = float2(dot(_1840, _1732), dot(_1847, _1732));\n        int param_8 = _1807 + 5;\n        float4 _1948 = fa_light_texel(param_8);\n        int param_9 = _1807 + 3;\n        float4 _1953 = fa_light_texel(param_9);\n        int param_10 = _1807 + 4;\n        float4 _1958 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _1948.xyz;\n        bool _1968 = _1953.z > _1953.x;\n        if (_1968)\n        {\n            float4 param_11 = _1953;\n            float2 param_12 = _1923;\n            float2 param_13 = _1757;\n            float2 param_14 = _1933;\n            float2 param_15 = _1943;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1767 > 0.5f) && (_1767 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _1994 = fa_dc_to_linear(param_16);\n                float4 _6943 = tx;\n                _6943.x = _1994.x;\n                _6943.y = _1994.y;\n                _6943.z = _1994.z;\n                tx = _6943;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_1915 * tex_a) * _1948.w, 0.0f, 1.0f).xxx);\n        if (_1958.z > _1958.x)\n        {\n            float4 param_17 = _1958;\n            float2 param_18 = _1923;\n            float2 param_19 = _1757;\n            float2 param_20 = _1933;\n            float2 param_21 = _1943;\n            float4 _2038 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1767 > 1.5f)\n            {\n                float3 param_22 = _2038.xyz;\n                float3 _2048 = fa_dc_to_srgb(param_22);\n                _2042 = _2048;\n            }\n            else\n            {\n                _2042 = _2038.xyz;\n            }\n            float3 _2057 = (_2042 * 2.0f) - 1.0f.xxx;\n            float2 _2062 = _2057.xy * _1812.y;\n            float3 _2084 = (normalize(_1840) * _2062.x) + (normalize(_1847) * _2062.y);\n            float3 _2087 = normalize(normal);\n            normal = normalize(lerp(_2087, normalize((_2087 * max(_2057.z, 0.0500000007450580596923828125f)) + (_2084 - (_2087 * dot(_2087, _2084)))), clamp(_1915 * (_1968 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _5555 = ix < org.x;\n    bool _5564;\n    if (!_5555)\n    {\n        _5564 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _5564 = _5555;\n    }\n    bool _5572;\n    if (!_5564)\n    {\n        _5572 = iz < org.y;\n    }\n    else\n    {\n        _5572 = _5564;\n    }\n    bool _5581;\n    if (!_5572)\n    {\n        _5581 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _5581 = _5572;\n    }\n    if (_5581)\n    {\n        return 0.0f;\n    }\n    int _5591 = ((ix & 31) * 32) + (iz & 31);\n    int _5596 = base + (_5591 >> 2);\n    float4 _5607 = fa_light_tex.Load(int3(int2(_5596 & 1023, _5596 >> 10), 0));\n    int _5610 = _5591 & 3;\n    float _5614;\n    if (_5610 == 0)\n    {\n        _5614 = _5607.x;\n    }\n    else\n    {\n        float _5622;\n        if (_5610 == 1)\n        {\n            _5622 = _5607.y;\n        }\n        else\n        {\n            float _5630;\n            if (_5610 == 2)\n            {\n                _5630 = _5607.z;\n            }\n            else\n            {\n                _5630 = _5607.w;\n            }\n            _5622 = _5630;\n        }\n        _5614 = _5622;\n    }\n    return float(y < (_5614 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_447_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _5660 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _5665 = _5660.xz - 0.5f.xx;\n    float2 _5668 = floor(_5665);\n    float2 _5672 = _5665 - _5668;\n    int _5676 = int(_5668.x);\n    int _5680 = int(_5668.y);\n    int _5684 = int(_447_fa_weather3.x);\n    int2 _5692 = int2(int(_447_fa_weather3.y), int(_447_fa_weather3.z));\n    int param = _5676;\n    int param_1 = _5680;\n    float _5700 = _5660.y;\n    float param_2 = _5700;\n    int param_3 = _5684;\n    int2 param_4 = _5692;\n    int _5708 = _5676 + 1;\n    int param_5 = _5708;\n    int param_6 = _5680;\n    float param_7 = _5700;\n    int param_8 = _5684;\n    int2 param_9 = _5692;\n    int _5722 = _5680 + 1;\n    int param_10 = _5676;\n    int param_11 = _5722;\n    float param_12 = _5700;\n    int param_13 = _5684;\n    int2 param_14 = _5692;\n    int param_15 = _5708;\n    int param_16 = _5722;\n    float param_17 = _5700;\n    int param_18 = _5684;\n    int2 param_19 = _5692;\n    float _5752 = _5672.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _5752), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _5752), _5672.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _447_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _5341 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _5351 = _5341 + dot(_5341, _5341.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_5351.x + _5351.y) * _5351.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _5365 = floor(p);\n    float2 _5368 = frac(p);\n    float2 _5376 = (_5368 * _5368) * (3.0f.xx - (_5368 * 2.0f));\n    float2 _5381 = mod(_5365, period.xx);\n    float2 _5388 = mod(_5365 + 1.0f.xx, period.xx);\n    float2 param = _5381;\n    float2 param_1 = float2(_5388.x, _5381.y);\n    float _5400 = _5376.x;\n    float2 param_2 = float2(_5381.x, _5388.y);\n    float2 param_3 = _5388;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _5400), lerp(fa_hash21(param_2), fa_hash21(param_3), _5400), _5376.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _5443 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_5443 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _5451 = xz * 3.0f;\n    float2 _5457 = mod(floor(_5451), 3840.0f.xx);\n    float2 param = _5457 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _5476 = frac(_5451) - 0.5f.xx;\n    float2 param_1 = _5457 + 3.0f.xx;\n    float2 param_2 = _5457 + 29.0f.xx;\n    float2 _5494 = _5476 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _5457 + 17.0f.xx;\n    float _5506 = frac((_447_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _5509 = length(_5494);\n    float _5514 = _5509 - (_5506 * 0.3499999940395355224609375f);\n    return (_5494 / max(_5509, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_5514 * 70.0f) * (((1.0f - _5506) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_5514)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_5476.x), abs(_5476.y))))) * _5443);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _5768 = clamp(_447_fa_weather.x, 0.0f, 1.0f);\n    float wet = _5768;\n    float _5772 = clamp(_447_fa_weather.y, 0.0f, 1.0f);\n    float snow = _5772;\n    float _5776 = clamp(_447_fa_weather.w, 0.0f, 1.0f);\n    float pud = _5776;\n    if (((_5768 <= 0.0f) && (_5772 <= 0.0f)) && (_5776 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _5794 = 1.0f - fa_shelter(param);\n    float _5796 = wet;\n    float _5797 = _5796 * _5794;\n    wet = _5797;\n    float _5799 = snow;\n    float _5800 = _5799 * _5794;\n    snow = _5800;\n    float _5802 = pud;\n    float _5803 = _5802 * _5794;\n    pud = _5803;\n    if (((_5797 <= 0.0f) && (_5800 <= 0.0f)) && (_5803 <= 0.0f))\n    {\n        return;\n    }\n    float3 _5818 = s.normal;\n    float _5822 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_5818).y);\n    float _5825 = s.metallic;\n    float _5827 = 1.0f - clamp(_5825, 0.0f, 1.0f);\n    float _5831 = 1.0f - _5822;\n    float _5832 = wet * _5831;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _5832) * _5827));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _5832);\n    float _5855 = (0.300000011920928955078125f * _5832) * _5827;\n    if (_5855 > s.clearcoat)\n    {\n        s.clearcoat = _5855;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _5868;\n    if (pud > 0.0f)\n    {\n        _5868 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _5868 = 0.0f;\n    }\n    if (_5868 > 0.0f)\n    {\n        float2 _5886 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _5886 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_5886 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _5920 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _5868) * _5831;\n        if (_5920 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _5920.xxx);\n            float _5935 = clamp(_447_fa_weather2.x, 0.0f, 1.0f);\n            if (_5935 > 0.0f)\n            {\n                float2 param_5 = _5886;\n                float param_6 = _5935;\n                float param_7 = fa_footprint;\n                float2 _5947 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_5947.x, 0.0f, _5947.y) * _5920);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _5920));\n            s.metallic *= (1.0f - _5920);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _5920);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _5920);\n            s.clearcoat = max(s.clearcoat, _5920);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_447_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_5822 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _5831;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _5822);\n    s.clearcoat *= _5831;\n}\n\nfloat3 fa_param_color(float3 c)\n{\n    float3 _423 = max(c, 0.0f.xxx);\n    float3 _443 = lerp(pow((_423 + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), _423 * 0.077399380505084991455078125f.xxx, step(_423, 0.040449999272823333740234375f.xxx));\n    bool3 _457 = (_447_fa_retro.z > 0.5f).xxx;\n    return float3(_457.x ? _443.x : c.x, _457.y ? _443.y : c.y, _457.z ? _443.z : c.z);\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return _7107;\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_447_fa_cl_info.x) + int(_447_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_447_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _4359;\n    if (fa_lm.z > 0.5f)\n    {\n        _4359 = 0.0f;\n    }\n    else\n    {\n        _4359 = 1.0f - clamp(_447_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _4370 = _4359 < 1.0f;\n    bool _4376;\n    if (_4370)\n    {\n        int param = li;\n        _4376 = fa_light_baked(param);\n    }\n    else\n    {\n        _4376 = _4370;\n    }\n    return _4376 ? _4359 : 1.0f;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _558_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _558_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _676 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _689 = (c - (ru * hx)) - p;\n        float3 _695 = ru * (2.0f * hx);\n        float _701 = max(dot(_695, _695), 9.9999999392252902907785028219223e-09f);\n        float _705 = dot(_689, _695);\n        float t = clamp((-_705) / _701, 0.0f, 1.0f);\n        if (_676)\n        {\n            float _720 = dot(r, _695);\n            float _726 = _701 - (_720 * _720);\n            if (abs(_726) > (9.9999997473787516355514526367188e-06f * _701))\n            {\n                t = clamp(((dot(r, _689) * _720) - _705) / _726, 0.0f, 1.0f);\n            }\n        }\n        return (p + _689) + (_695 * t);\n    }\n    float3 q = p;\n    float _758 = dot(r, axis);\n    bool _766;\n    if (_676)\n    {\n        _766 = abs(_758) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _766 = _676;\n    }\n    if (_766)\n    {\n        float _776 = dot(c - p, axis) / _758;\n        if (_776 > 0.0f)\n        {\n            q = p + (r * _776);\n        }\n    }\n    float3 _789 = q - c;\n    float2 xy = float2(dot(_789, ru), dot(_789, uu));\n    if (shape > 0.5f)\n    {\n        float _804 = length(xy);\n        if (_804 > hx)\n        {\n            xy *= (hx / _804);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _463 = abs(d);\n    float _465 = _463.x;\n    float _467 = _463.y;\n    bool _468 = _465 >= _467;\n    bool _476;\n    if (_468)\n    {\n        _476 = _465 >= _463.z;\n    }\n    else\n    {\n        _476 = _468;\n    }\n    int _477;\n    if (_476)\n    {\n        _477 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _491;\n        if (_467 >= _463.z)\n        {\n            _491 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _491 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _477 = _491;\n    }\n    return _477;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _596 = dot(d, right);\n    float _600 = dot(d, up);\n    float _611;\n    if (((_596 * _596) + (_600 * _600)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _611 = atan2(_600, _596) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _611 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_611 - floor(_611)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _842 = fa_light_base(param);\n    bool _846 = _447_fa_ambient.w > 4.5f;\n    int param_1 = _842;\n    float4 _850 = fa_light_texel(param_1);\n    int param_2 = _842 + 1;\n    float4 _855 = fa_light_texel(param_2);\n    float _858 = _855.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _868 = _846 && (_858 > 2.5f);\n    fa_light_is_area = _868;\n    bool _870 = _858 < 0.5f;\n    float3 l;\n    if (_870)\n    {\n        l = normalize(_850.xyz);\n        if (_846)\n        {\n            int param_3 = _842 + 6;\n            float4 _884 = fa_light_texel(param_3);\n            if (_884.z > 0.5f)\n            {\n                int param_4 = _842 + 4;\n                float4 _894 = fa_light_texel(param_4);\n                int param_5 = _842 + 5;\n                float4 _899 = fa_light_texel(param_5);\n                float2 param_6 = _884.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _894.xyz) * _894.w, (-dot(world_pos, _899.xyz)) * _899.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _929 = _850.xyz;\n        float3 _931 = _929 - world_pos;\n        float3 to_light = _931;\n        float _934 = length(_931);\n        float reach = _934;\n        bool front = true;\n        if (_868)\n        {\n            int param_8 = _842 + 7;\n            reach = max(_934 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _842 + 4;\n            float4 _958 = fa_light_texel(param_9);\n            int param_10 = _842 + 5;\n            float4 _963 = fa_light_texel(param_10);\n            int param_11 = _842 + 6;\n            float4 _968 = fa_light_texel(param_11);\n            float _969 = _968.w;\n            int param_12 = _842 + 2;\n            float3 _976 = normalize(fa_light_texel(param_12).xyz);\n            bool _978 = _969 > 1.5f;\n            bool _986;\n            if (!_978)\n            {\n                _986 = dot(_976, to_light) < 0.0f;\n            }\n            else\n            {\n                _986 = _978;\n            }\n            front = _986;\n            float3 r = 0.0f.xxx;\n            bool _992 = _447_fa_stereo_px.x > 0.0f;\n            bool _1003;\n            if (_992)\n            {\n                _1003 = gl_FragCoord.x >= _447_fa_stereo_px.x;\n            }\n            else\n            {\n                _1003 = _992;\n            }\n            float4 _1004;\n            if (_1003)\n            {\n                _1004 = _447_fa_camera_pos_r;\n            }\n            else\n            {\n                _1004 = _447_fa_camera_pos;\n            }\n            float3 _1017 = _1004.xyz - world_pos;\n            bool _1021 = dot(n, n) > 0.5f;\n            bool _1029;\n            if (_1021)\n            {\n                _1029 = dot(_1017, _1017) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1029 = _1021;\n            }\n            if (_1029)\n            {\n                r = reflect(-normalize(_1017), normalize(n));\n            }\n            float3 param_13 = _929;\n            float3 param_14 = _976;\n            float3 param_15 = _958.xyz;\n            float3 param_16 = _963.xyz;\n            float param_17 = _958.w;\n            float param_18 = _963.w;\n            float param_19 = _969;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1065 = length(to_light);\n        dist = _1065;\n        l = to_light / max(_1065, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1079 = reach / max(_850.w, 0.001000000047497451305389404296875f);\n        float _1085 = clamp(1.0f - (_1079 * _1079), 0.0f, 1.0f);\n        float _1087;\n        if (front)\n        {\n            _1087 = _1085 * _1085;\n        }\n        else\n        {\n            _1087 = 0.0f;\n        }\n        atten = _1087;\n        bool _1098 = _858 < 2.5f;\n        if ((_858 > 1.5f) && _1098)\n        {\n            int param_22 = _842 + 2;\n            float4 _1106 = fa_light_texel(param_22);\n            float _1116 = _1106.w;\n            int param_23 = _842 + 3;\n            float4 _1121 = fa_light_texel(param_23);\n            float _1122 = _1121.x;\n            float cos_inner = _1122;\n            if (_1122 > 1.5f)\n            {\n                cos_inner = lerp(_1116, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1116, cos_inner, dot(-l, normalize(_1106.xyz)));\n        }\n        if (_846 && (_858 < 1.5f))\n        {\n            int param_24 = _842 + 6;\n            float4 _1146 = fa_light_texel(param_24);\n            if (_1146.z > 0.5f)\n            {\n                float3 _1154 = -to_light;\n                int param_25 = _842 + 4;\n                int param_26 = _842 + 5;\n                float3 _1168 = fa_light_texel(param_25).xyz;\n                float3 _1172 = fa_light_texel(param_26).xyz;\n                float3 _1181 = float3(dot(_1154, _1168), dot(_1154, _1172), dot(_1154, cross(_1168, _1172)));\n                float3 param_27 = _1181;\n                int _1185 = fa_cube_face(param_27);\n                int param_28 = _1185;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1212 = float2(dot(_1181, cross(param_29, param_30)), dot(_1181, param_30)) / max(dot(_1181, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1216 = _1185 / 3;\n                float2 param_31 = _1146.xy + (float2(float(_1185 - (_1216 * 3)), float(_1216)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1212.x), 0.5f - (0.5f * _1212.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _842 + 7;\n            float4 _1246 = fa_light_texel(param_33);\n            if (_1246.z > 0.5f)\n            {\n                int param_34 = _842 + 2;\n                int param_35 = _842 + 4;\n                int param_36 = _842 + 5;\n                float2 param_37 = _1246.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_846 && _1098)\n            {\n                int param_42 = _842 + 6;\n                float4 _1293 = fa_light_texel(param_42);\n                int param_43 = _842 + 7;\n                float4 _1298 = fa_light_texel(param_43);\n                bool _1301 = _1293.z > 0.5f;\n                bool _1308;\n                if (!_1301)\n                {\n                    _1308 = _1298.z > 0.5f;\n                }\n                else\n                {\n                    _1308 = _1301;\n                }\n                if (_1308)\n                {\n                    int param_44 = _842 + 2;\n                    float4 _1315 = fa_light_texel(param_44);\n                    float3 _1319 = normalize(_1315.xyz);\n                    int param_45 = _842 + 4;\n                    float4 _1324 = fa_light_texel(param_45);\n                    int param_46 = _842 + 5;\n                    float4 _1329 = fa_light_texel(param_46);\n                    if (_1301)\n                    {\n                        float3 _1337 = -to_light;\n                        float _1344 = _1315.w;\n                        float _1360 = 0.5f / max(dot(_1337, _1319) * (sqrt(max(1.0f - (_1344 * _1344), 0.0f)) / max(_1344, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1293.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1337, _1324.xyz) * _1360), 0.5f - (dot(_1337, _1329.xyz) * _1360));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1298.z > 0.5f)\n                    {\n                        float2 param_49 = _1298.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1319;\n                        float3 param_52 = _1324.xyz;\n                        float3 param_53 = _1329.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _6789 = _855.xyz * atten;\n    if (_846)\n    {\n        _6789 *= fa_light_tint;\n    }\n    int _1429;\n    if (_870)\n    {\n        _1429 = 0;\n    }\n    else\n    {\n        _1429 = ((_858 > 1.5f) && (_858 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _6800 = { l, _6789, atten, 1.0f, dist, _1429 };\n    return _6800;\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _4447 = n < 0;\n    bool _4454;\n    if (!_4447)\n    {\n        _4454 = n >= fa_light_count();\n    }\n    else\n    {\n        _4454 = _4447;\n    }\n    if (_4454)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _4462 = fa_cl_light(param);\n    int param_1 = _4462;\n    float _4466 = fa_baked_keep(param_1);\n    if (_4466 <= 0.0f)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _4462;\n    float3 param_3 = i.world_pos;\n    float3 param_4 = i.world_normal;\n    LightSample _4482 = fa_light_sample_n(param_2, param_3, param_4);\n    LightSample _6832 = { _4482.direction, _4482.color * _4466, _4482.attenuation * _4466, _4482.shadow, _4482._distance, _4482.type };\n    return _6832;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2166;\n    if (i == 0)\n    {\n        _2166 = _2176_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2182;\n        if (i == 1)\n        {\n            _2182 = _2176_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2190;\n            if (i == 2)\n            {\n                _2190 = _2176_fa_shadow_split.z;\n            }\n            else\n            {\n                _2190 = _2176_fa_shadow_split.w;\n            }\n            _2182 = _2190;\n        }\n        _2166 = _2182;\n    }\n    return _2166;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2223 = fa_shadow_depth(param, param_1);\n    float _2227;\n    if (conv.x < 0.5f)\n    {\n        _2227 = _2223;\n    }\n    else\n    {\n        _2227 = (conv.y * conv.z) / (conv.z - (_2223 * (conv.z - conv.y)));\n    }\n    return _2227;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2127;\n    if (gl_FragCoord.x >= _447_fa_stereo_px.x)\n    {\n        _2127 = _447_fa_stereo_px.x;\n    }\n    else\n    {\n        _2127 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2127, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2273 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2279 = float2(cos(_2273), sin(_2273));\n    float2 dir = _2279;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2288;\n        if (k < 0.0f)\n        {\n            _2288 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2288 = k;\n        }\n        float _2307 = clamp((_2288 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2326 = sqrt((float(i) + 0.5f) * 0.0625f) * _2307;\n            float2 param_3 = uv + (dir * (_2176_fa_shadow_bias.zw * _2326));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2340 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2340 < (zr - (_2326 * plane)))\n            {\n                sum += _2340;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2368 = sum / cnt;\n        float _2378;\n        if (k < 0.0f)\n        {\n            _2378 = (-k) / max(_2368, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2378 = k;\n        }\n        radius = clamp(((max(zr - _2368, 0.0f) * unit) * _2378) / texel_m, 1.5f, 16.0f);\n        dir = _2279;\n    }\n    float lit = 0.0f;\n    int _2404 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2404; i_1++)\n    {\n        float _2423 = sqrt((float(i_1) + 0.5f) / float(_2404)) * radius;\n        float2 param_7 = uv + (dir * (_2176_fa_shadow_bias.zw * _2423));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2423 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2404);\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2469 = max(_2176_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2474 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2480 = sqrt(1.0f - (_2474 * _2474));\n    float _2488 = min(_2480 / max(_2474, 0.20000000298023223876953125f), 4.0f);\n    float _2493;\n    if (_2176_fa_shadow_bias.y > 0.0f)\n    {\n        _2493 = _2176_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2493 = 1.5f * _2176_fa_shadow_info[ci].x;\n    }\n    float4 _2518 = mul(float4(world + (n * (_2493 * _2480)), 1.0f), _2176_fa_shadow_mat[ci]);\n    float _2525 = _2518.x;\n    bool _2528 = _2525 < _2176_fa_shadow_rect[ci].x;\n    bool _2537;\n    if (!_2528)\n    {\n        _2537 = _2525 > _2176_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2537 = _2528;\n    }\n    bool _2546;\n    if (!_2537)\n    {\n        _2546 = _2518.y < _2176_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2546 = _2537;\n    }\n    bool _2555;\n    if (!_2546)\n    {\n        _2555 = _2518.y > _2176_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2555 = _2546;\n    }\n    bool _2562;\n    if (!_2555)\n    {\n        _2562 = _2518.z > 1.0f;\n    }\n    else\n    {\n        _2562 = _2555;\n    }\n    if (_2562)\n    {\n        return -1.0f;\n    }\n    float _2570;\n    if (_2176_fa_shadow_bias.x > 0.0f)\n    {\n        _2570 = _2176_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2570 = 1.5f * _2176_fa_shadow_info[ci].x;\n    }\n    float2 param = _2518.xy;\n    float4 param_1 = _2176_fa_shadow_rect[ci];\n    float param_2 = _2518.z - ((_2570 * (1.0f + (0.5f * _2488))) / _2469);\n    float param_3 = _2176_fa_shadow_info[ci].x;\n    float param_4 = _2469;\n    float param_5 = _2469 * 0.25f;\n    float param_6 = ((_2176_fa_shadow_info[ci].x * min(_2488, 3.0f)) * 0.5f) / _2469;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2176_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2176_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_447_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _2948 = int(_2176_fa_shadow_cfg.x + 0.5f);\n    if (_2948 < 1)\n    {\n        return 1.0f;\n    }\n    float _2963 = dot(world - _2176_fa_shadow_eye.xyz, _2176_fa_shadow_fwd.xyz);\n    int param = _2948 - 1;\n    if (_2963 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _2975 = _2948 > 1;\n    bool _2982;\n    if (_2975)\n    {\n        _2982 = _2963 > _2176_fa_shadow_split.x;\n    }\n    else\n    {\n        _2982 = _2975;\n    }\n    if (_2982)\n    {\n        ci = 1;\n    }\n    bool _2986 = _2948 > 2;\n    bool _2993;\n    if (_2986)\n    {\n        _2993 = _2963 > _2176_fa_shadow_split.y;\n    }\n    else\n    {\n        _2993 = _2986;\n    }\n    if (_2993)\n    {\n        ci = 2;\n    }\n    bool _2997 = _2948 > 3;\n    bool _3004;\n    if (_2997)\n    {\n        _3004 = _2963 > _2176_fa_shadow_split.z;\n    }\n    else\n    {\n        _3004 = _2997;\n    }\n    if (_3004)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3015 = min(_2948, 4);\n    float _3056;\n    for (int c = ci; c < _3015; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3035 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3035;\n            break;\n        }\n        if (_3035 < 0.0f)\n        {\n            continue;\n        }\n        s = _3035;\n        ci = c;\n        if (_2176_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3056 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3056 = _2176_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3075 = _2176_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3056, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_2963 - (fa_shadow_split_at(param_7) - _3075)) / _3075, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3107;\n        if ((ci + 1) < _2948)\n        {\n            _3107 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3107 = 1.0f;\n        }\n        s = lerp(s, _3107, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _3215 = _447_fa_ct_b.y > 0.5f;\n    bool _3221;\n    if (_3215)\n    {\n        _3221 = _447_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3221 = _3215;\n    }\n    if (_3221)\n    {\n        float _3235 = dot(_447_fa_ct_fwd.xyz, fa_world_pos) + _447_fa_ct_fwd.w;\n        float4 _3243 = float4(fa_world_pos, 1.0f);\n        float _3249 = dot(_447_fa_ct_vpw, _3243);\n        if (_3249 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3268 = float2(dot(_447_fa_ct_vpx, _3243), dot(_447_fa_ct_vpy, _3243)) / _3249.xx;\n            float _3273 = (_3268.x * 0.5f) + 0.5f;\n            float _3277;\n            if (_447_fa_ct_a.y > 0.5f)\n            {\n                _3277 = (_3268.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3277 = 0.5f - (_3268.y * 0.5f);\n            }\n            bool _3293 = _3273 >= 0.0f;\n            bool _3299;\n            if (_3293)\n            {\n                _3299 = _3273 < 1.0f;\n            }\n            else\n            {\n                _3299 = _3293;\n            }\n            bool _3305;\n            if (_3299)\n            {\n                _3305 = _3277 >= 0.0f;\n            }\n            else\n            {\n                _3305 = _3299;\n            }\n            bool _3311;\n            if (_3305)\n            {\n                _3311 = _3277 < 1.0f;\n            }\n            else\n            {\n                _3311 = _3305;\n            }\n            if (_3311)\n            {\n                float4 _3336 = fa_screen_tex.Load(int3(clamp(int2(float2(_3273, _3277) * _447_fa_ct_a.zw), int2(0, 0), int2(_447_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3339 = _3336.w > 0.5f;\n                bool _3355;\n                if (_3339)\n                {\n                    _3355 = abs(_3235 - _3336.x) <= (((0.00200000009499490261077880859375f * _3235) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3355 = _3339;\n                }\n                if (_3355)\n                {\n                    rt_hit = true;\n                    rt_vis = _3336.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3362 = !rt_hit;\n    bool _3369;\n    if (!_3362)\n    {\n        _3369 = _447_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3369 = _3362;\n    }\n    if (_3369)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3385;\n        if (_447_fa_ct_b.z > 0.5f)\n        {\n            _3385 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3385 = rt_vis;\n        }\n        return _3385;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _3408 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _3411 = _3408.w > 0.5f;\n    bool _3421;\n    if (_3411)\n    {\n        _3421 = abs(d - _3408.x) <= tol;\n    }\n    else\n    {\n        _3421 = _3411;\n    }\n    if (_3421)\n    {\n        best = min(best, mod(floor(_3408.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2628 = _447_fa_pbr.z < 0.5f;\n    bool _2635;\n    if (!_2628)\n    {\n        _2635 = _2176_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2635 = _2628;\n    }\n    if (_2635)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2176_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2648 = fa_light_texel(param);\n    float _2649 = _2648.x;\n    if (_2649 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2658 = int(_2649 + 0.5f);\n    int param_1 = _2658;\n    float4 _2662 = fa_light_texel(param_1);\n    int param_2 = _2658 + 1;\n    float4 _2667 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2670 = _2662.y;\n    if (_2670 > 0.0f)\n    {\n        float _2687 = 1.0f - smoothstep(0.75f * _2670, _2670, length(world - _2176_fa_shadow_eye.xyz));\n        fade = _2687;\n        if (_2687 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2662.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2711 = (_2658 + 2) + (face * 6);\n    int param_4 = _2711;\n    int param_5 = _2711 + 1;\n    int param_6 = _2711 + 3;\n    float4 _2725 = fa_light_texel(param_6);\n    int param_7 = _2711 + 4;\n    float4 _2730 = fa_light_texel(param_7);\n    int param_8 = _2711 + 5;\n    float4 _2735 = fa_light_texel(param_8);\n    float _2747 = _2735.x * max(dot(_2725, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2752 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2775 = clamp(dot(n, _2725.xyz), -1.0f, 1.0f);\n    float _2794 = min(sqrt(1.0f - (_2775 * _2775)) / max(abs(dot(n, world - lpos)) / max(dot(_2725, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _2797 = _2667.y;\n    float _2799;\n    if (_2797 > 0.0f)\n    {\n        _2799 = _2797;\n    }\n    else\n    {\n        _2799 = 1.5f * _2747;\n    }\n    float4 _2819 = float4(world + (n * (_2799 * sqrt(1.0f - (_2752 * _2752)))), 1.0f);\n    float _2823 = dot(_2725, _2819);\n    float _2826 = _2735.y;\n    if (_2823 < _2826)\n    {\n        return 1.0f;\n    }\n    float2 _2841 = float2(dot(fa_light_texel(param_4), _2819), dot(fa_light_texel(param_5), _2819)) / _2823.xx;\n    float _2843 = _2841.x;\n    bool _2846 = _2843 < _2730.x;\n    bool _2855;\n    if (!_2846)\n    {\n        _2855 = _2843 > _2730.z;\n    }\n    else\n    {\n        _2855 = _2846;\n    }\n    bool _2864;\n    if (!_2855)\n    {\n        _2864 = _2841.y < _2730.y;\n    }\n    else\n    {\n        _2864 = _2855;\n    }\n    bool _2873;\n    if (!_2864)\n    {\n        _2873 = _2841.y > _2730.w;\n    }\n    else\n    {\n        _2873 = _2864;\n    }\n    if (_2873)\n    {\n        return 1.0f;\n    }\n    float _2879 = _2667.x;\n    float _2881;\n    if (_2879 > 0.0f)\n    {\n        _2881 = _2879;\n    }\n    else\n    {\n        _2881 = 1.5f * _2747;\n    }\n    float2 param_9 = _2841;\n    float4 param_10 = _2730;\n    float param_11 = _2823 - (_2881 * (1.0f + (0.5f * _2794)));\n    float param_12 = _2747;\n    float param_13 = 1.0f;\n    float param_14 = _2735.z * 0.25f;\n    float param_15 = (_2747 * min(_2794, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _2826, _2735.z);\n    int param_17 = int(_2662.z + 0.5f);\n    float param_18 = _2662.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _3441 = _447_fa_ct_b.w > 0.5f;\n    bool _3447;\n    if (_3441)\n    {\n        _3447 = _447_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3447 = _3441;\n    }\n    bool _3453;\n    if (_3447)\n    {\n        _3453 = _2176_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3453 = _3447;\n    }\n    if (_3453)\n    {\n        int param = (int(_2176_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3465 = fa_light_texel(param);\n        float _3466 = _3465.z;\n        if (_3466 > 0.5f)\n        {\n            traced = true;\n            float _3479 = dot(_447_fa_ct_fwd.xyz, world) + _447_fa_ct_fwd.w;\n            float _3485 = ((0.00200000009499490261077880859375f * _3479) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _3491 = float4(world, 1.0f);\n            float _3496 = dot(_447_fa_ct_vpw, _3491);\n            if (_3496 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3513 = float2(dot(_447_fa_ct_vpx, _3491), dot(_447_fa_ct_vpy, _3491)) / _3496.xx;\n                float _3518 = (_3513.x * 0.5f) + 0.5f;\n                float _3522;\n                if (_447_fa_ct_a.y > 0.5f)\n                {\n                    _3522 = (_3513.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3522 = 0.5f - (_3513.y * 0.5f);\n                }\n                bool _3538 = _3518 >= 0.0f;\n                bool _3544;\n                if (_3538)\n                {\n                    _3544 = _3518 < 1.0f;\n                }\n                else\n                {\n                    _3544 = _3538;\n                }\n                bool _3550;\n                if (_3544)\n                {\n                    _3550 = _3522 >= 0.0f;\n                }\n                else\n                {\n                    _3550 = _3544;\n                }\n                bool _3556;\n                if (_3550)\n                {\n                    _3556 = _3522 < 1.0f;\n                }\n                else\n                {\n                    _3556 = _3550;\n                }\n                if (_3556)\n                {\n                    int2 _3563 = int2(_447_fa_ct_a.zw);\n                    int2 _3574 = clamp(int2(float2(_3518, _3522) * _447_fa_ct_a.zw), int2(0, 0), _3563 - int2(1, 1));\n                    float _3578;\n                    if (_3466 < 1.5f)\n                    {\n                        _3578 = 1.0f;\n                    }\n                    else\n                    {\n                        _3578 = (_3466 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3593 = fa_screen_tex.Load(int3(_3574, 0));\n                    bool _3596 = _3593.w > 0.5f;\n                    bool _3606;\n                    if (_3596)\n                    {\n                        _3606 = abs(_3479 - _3593.x) <= _3485;\n                    }\n                    else\n                    {\n                        _3606 = _3596;\n                    }\n                    if (_3606)\n                    {\n                        best = mod(floor(_3593.z / _3578), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3574 + int2(-1, -1);\n                        int2 param_2 = _3563;\n                        float param_3 = _3479;\n                        float param_4 = _3485;\n                        float param_5 = _3578;\n                        float param_6 = best;\n                        float _3632 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3632;\n                        int2 param_7 = _3574 + int2(0, -1);\n                        int2 param_8 = _3563;\n                        float param_9 = _3479;\n                        float param_10 = _3485;\n                        float param_11 = _3578;\n                        float param_12 = _3632;\n                        float _3647 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3647;\n                        int2 param_13 = _3574 + int2(1, -1);\n                        int2 param_14 = _3563;\n                        float param_15 = _3479;\n                        float param_16 = _3485;\n                        float param_17 = _3578;\n                        float param_18 = _3647;\n                        float _3662 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3662;\n                        int2 param_19 = _3574 + int2(-1, 0);\n                        int2 param_20 = _3563;\n                        float param_21 = _3479;\n                        float param_22 = _3485;\n                        float param_23 = _3578;\n                        float param_24 = _3662;\n                        float _3677 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3677;\n                        int2 param_25 = _3574 + int2(1, 0);\n                        int2 param_26 = _3563;\n                        float param_27 = _3479;\n                        float param_28 = _3485;\n                        float param_29 = _3578;\n                        float param_30 = _3677;\n                        float _3692 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3692;\n                        int2 param_31 = _3574 + int2(-1, 1);\n                        int2 param_32 = _3563;\n                        float param_33 = _3479;\n                        float param_34 = _3485;\n                        float param_35 = _3578;\n                        float param_36 = _3692;\n                        float _3707 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3707;\n                        int2 param_37 = _3574 + int2(0, 1);\n                        int2 param_38 = _3563;\n                        float param_39 = _3479;\n                        float param_40 = _3485;\n                        float param_41 = _3578;\n                        float param_42 = _3707;\n                        float _3722 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3722;\n                        int2 param_43 = _3574 + int2(1, 1);\n                        int2 param_44 = _3563;\n                        float param_45 = _3479;\n                        float param_46 = _3485;\n                        float param_47 = _3578;\n                        float param_48 = _3722;\n                        float _3737 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3737;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _3740 = !traced;\n    bool _3747;\n    if (!_3740)\n    {\n        _3747 = _447_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3747 = _3740;\n    }\n    if (_3747)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _4084 = _447_fa_ct_a.x < 0.5f;\n    bool _4091;\n    if (!_4084)\n    {\n        _4091 = _2176_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _4091 = _4084;\n    }\n    if (_4091)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2176_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _4104 = fa_light_texel(param);\n    float _4105 = _4104.y;\n    float len = _4105;\n    if (_4105 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _4115 = _447_fa_stereo_px.x > 0.0f;\n    bool _4123;\n    if (_4115)\n    {\n        _4123 = gl_FragCoord.x >= _447_fa_stereo_px.x;\n    }\n    else\n    {\n        _4123 = _4115;\n    }\n    float4 _4124;\n    if (_4123)\n    {\n        _4124 = _447_fa_camera_pos_r;\n    }\n    else\n    {\n        _4124 = _447_fa_camera_pos;\n    }\n    float _4135 = length(world - _4124.xyz);\n    float _4144 = 1.0f - smoothstep(0.5f * _447_fa_ct_b.x, _447_fa_ct_b.x, _4135);\n    if (_4144 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _4150 = len;\n    float _4153 = min(_4150, 0.89999997615814208984375f * dist);\n    len = _4153;\n    float _4159 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _4135);\n    float _4164 = _4159 + (0.5f * _4153);\n    float3 _4170 = world + (gn * _4159);\n    float _4172 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _4234;\n    for (int k = 0; k < 12; k++)\n    {\n        float _4188 = (float(k) + _4172) * 0.083333335816860198974609375f;\n        float3 _4196 = _4170 + (l * (_4188 * len));\n        float4 _4202 = float4(_4196, 1.0f);\n        float _4207 = dot(_447_fa_ct_vpw, _4202);\n        if (_4207 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _4225 = float2(dot(_447_fa_ct_vpx, _4202), dot(_447_fa_ct_vpy, _4202)) / _4207.xx;\n        float _4229 = _4225.x * 0.5f;\n        float _4230 = _4229 + 0.5f;\n        if (_447_fa_ct_a.y > 0.5f)\n        {\n            _4234 = (_4225.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _4234 = 0.5f - (_4225.y * 0.5f);\n        }\n        bool _4250 = _4230 < 0.0f;\n        bool _4257;\n        if (!_4250)\n        {\n            _4257 = _4230 >= 1.0f;\n        }\n        else\n        {\n            _4257 = _4250;\n        }\n        bool _4264;\n        if (!_4257)\n        {\n            _4264 = _4234 < 0.0f;\n        }\n        else\n        {\n            _4264 = _4257;\n        }\n        bool _4271;\n        if (!_4264)\n        {\n            _4271 = _4234 >= 1.0f;\n        }\n        else\n        {\n            _4271 = _4264;\n        }\n        if (_4271)\n        {\n            break;\n        }\n        float4 _4295 = fa_screen_tex.Load(int3(clamp(int2(float2(_4230, _4234) * _447_fa_ct_a.zw), int2(0, 0), int2(_447_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_4295.w < 0.5f)\n        {\n            continue;\n        }\n        float _4313 = (dot(_447_fa_ct_fwd.xyz, _4196) + _447_fa_ct_fwd.w) - _4295.x;\n        if ((_4313 > _4159) && (_4313 < _4164))\n        {\n            occ = max(occ, (1.0f - (_4188 * _4188)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_4230, 0.5f - _4229), min(_4234, 1.0f - _4234))));\n        }\n    }\n    return 1.0f - (occ * _4144);\n}\n\nfloat fa_light_shadow(int n, SurfaceInput i)\n{\n    bool _4497 = n < 0;\n    bool _4504;\n    if (!_4497)\n    {\n        _4504 = n >= fa_light_count();\n    }\n    else\n    {\n        _4504 = _4497;\n    }\n    if (_4504)\n    {\n        return 1.0f;\n    }\n    int param = n;\n    int _4511 = fa_cl_light(param);\n    float dist = 1000000000.0f;\n    float sh = 1.0f;\n    float3 l;\n    if ((n == 0) && (fa_cl_ndir >= 1))\n    {\n        int param_1 = 0;\n        float3 _4526 = normalize(fa_light_texel(param_1).xyz);\n        l = _4526;\n        float3 param_2 = i.world_normal;\n        float3 param_3 = _4526;\n        sh = fa_shadow_factor(param_2, param_3);\n    }\n    else\n    {\n        if (_4511 < fa_cl_ndir)\n        {\n            int param_4 = _4511;\n            int param_5 = fa_light_base(param_4);\n            l = normalize(fa_light_texel(param_5).xyz);\n        }\n        else\n        {\n            int param_6 = _4511;\n            int param_7 = fa_light_base(param_6);\n            float3 _4553 = fa_light_texel(param_7).xyz;\n            float3 _4558 = _4553 - i.world_pos;\n            float _4560 = length(_4558);\n            dist = _4560;\n            float3 _4565 = _4558 / max(_4560, 9.9999997473787516355514526367188e-05f).xxx;\n            l = _4565;\n            int param_8 = _4511;\n            float3 param_9 = _4553;\n            float3 param_10 = i.world_pos;\n            float3 param_11 = i.world_normal;\n            float3 param_12 = _4565;\n            sh = fa_shadow_local_rt(param_8, param_9, param_10, param_11, param_12);\n        }\n    }\n    if (_447_fa_ct_a.x > 0.5f)\n    {\n        int param_13 = _4511;\n        float3 param_14 = i.world_pos;\n        float3 param_15 = i.world_normal;\n        float3 param_16 = l;\n        float param_17 = dist;\n        sh *= fa_contact_shadow(param_13, param_14, param_15, param_16, param_17);\n    }\n    return sh;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _3874_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _3874_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_447_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _3866 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _3866;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_447_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _3932 = (1.0f - _447_fa_rpa_tile.w) - _447_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _3938 = _447_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_3932 > 0.0005000000237487256526947021484375f)\n    {\n        if (_3938)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _447_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _3932;\n            }\n        }\n        else\n        {\n            amb = _447_fa_ambient.xyz * _3932;\n        }\n    }\n    bool _3990 = _447_fa_rpa_tile.w > 0.0f;\n    if (_3990)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _447_fa_rpa_tile.xy;\n            float param_4 = _447_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _447_fa_rpa_tile.w);\n        }\n    }\n    bool _4021 = _447_fa_rpb_tile.w > 0.0f;\n    if (_4021)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _447_fa_rpb_tile.xy;\n            float param_7 = _447_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _447_fa_rpb_tile.w);\n        }\n    }\n    if ((_3938 || _3990) || _4021)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 lighting(SurfaceInput i, Surface s)\n{\n    float3 _4671 = normalize(s.normal);\n    float3 param = _4678_shadeColor.xyz;\n    float3 _4685 = toonShade;\n    float3 _4692 = (fa_param_color(param) * _4685) * lerp(1.0f.xxx, s.albedo, _4678_shadeFromBase.xxx);\n    float _4697 = clamp(_4678_shadingToony, 0.0f, 0.999000012874603271484375f);\n    float3 lit = 0.0f.xxx;\n    float3 direct = 0.0f.xxx;\n    int _4701 = fa_light_count();\n    float3 _4753;\n    for (int k = 0; k < _4701; k++)\n    {\n        int param_1 = k;\n        SurfaceInput param_2 = i;\n        LightSample _4716 = fa_light_unshadowed(param_1, param_2);\n        float _4732 = clamp((((dot(_4671, _4716.direction) + _4678_shadingShift) + 1.0f) - _4697) / (2.0f - (2.0f * _4697)), 0.0f, 1.0f);\n        float band = _4732;\n        if (_4732 > 0.0f)\n        {\n            int param_3 = k;\n            SurfaceInput param_4 = i;\n            band *= fa_light_shadow(param_3, param_4);\n        }\n        direct += (_4716.color * band);\n        if (_4716.type == 0)\n        {\n            _4753 = lerp(_4692, s.albedo, band.xxx);\n        }\n        else\n        {\n            _4753 = s.albedo * band;\n        }\n        lit += (_4753 * _4716.color);\n    }\n    float3 param_5 = _4671;\n    float3 param_6 = float3(0.0f, 1.0f, 0.0f);\n    float3 param_7 = float3(0.0f, -1.0f, 0.0f);\n    float3 _4793 = lerp(fa_ambient_light(param_5), (fa_ambient_light(param_6) + fa_ambient_light(param_7)) * 0.5f, _4678_ambientFlat.xxx) * s.occlusion;\n    float3 param_8 = _4678_matcapColor.xyz;\n    float3 param_9 = _4678_rimColor.xyz;\n    return (lit + (_4793 * s.albedo)) + (((fa_param_color(param_8) * toonMatcap) + (fa_param_color(param_9) * pow(clamp((1.0f - dot(_4671, i.view_dir)) + _4678_rimLift, 0.0f, 1.0f), max(_4678_rimPower, 0.001000000047497451305389404296875f)))) * (toonRim * lerp(1.0f.xxx, direct + _4793, _4678_rimLighting.xxx)));\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2176_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3135 = int(_2176_fa_shadow_cfg.x + 0.5f);\n    float _3145 = dot(world - _2176_fa_shadow_eye.xyz, _2176_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3150 = _3135 > 0;\n    bool _3159;\n    if (_3150)\n    {\n        int param = _3135 - 1;\n        _3159 = _3145 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3159 = _3150;\n    }\n    if (_3159)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3165 = _3135 > 1;\n        bool _3172;\n        if (_3165)\n        {\n            _3172 = _3145 > _2176_fa_shadow_split.x;\n        }\n        else\n        {\n            _3172 = _3165;\n        }\n        if (_3172)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3178 = _3135 > 2;\n        bool _3185;\n        if (_3178)\n        {\n            _3185 = _3145 > _2176_fa_shadow_split.y;\n        }\n        else\n        {\n            _3185 = _3178;\n        }\n        if (_3185)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3191 = _3135 > 3;\n        bool _3198;\n        if (_3191)\n        {\n            _3198 = _3145 > _2176_fa_shadow_split.z;\n        }\n        else\n        {\n            _3198 = _3191;\n        }\n        if (_3198)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _4912 = int2(frag) & int2(3, 3);\n    int _4915 = _4912.x;\n    int _4918 = _4912.y;\n    int _4919 = _4918 & 1;\n    int _4932 = _4918 >> 1;\n    return (float((4 * ((2 * ((_4915 & 1) ^ _4919)) + _4919)) + ((2 * ((_4915 >> 1) ^ _4932)) + _4932)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _4954 = _447_fa_retro.z > 0.5f;\n    if (_4954)\n    {\n        float3 param = c;\n        float3 _4959 = fa_linear_to_srgb(param);\n        c = _4959;\n    }\n    float _4964 = exp2(_447_fa_retro.x) - 1.0f;\n    float _4969;\n    if (_447_fa_retro.y > 0.5f)\n    {\n        float _4979;\n        if (gl_FragCoord.x >= _447_fa_stereo_px.x)\n        {\n            _4979 = _447_fa_stereo_px.x;\n        }\n        else\n        {\n            _4979 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_4979, 0.0f);\n        _4969 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _4969 = 0.5f;\n    }\n    c = floor((c * _4964) + _4969.xxx) / _4964.xxx;\n    if (_4954)\n    {\n        float3 param_2 = c;\n        float3 _5009 = fa_srgb_to_linear(param_2);\n        c = _5009;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_rt_slope = 0.0f;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _6572 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _6572 = -_6572;\n    }\n    float2 param = fa_uv;\n    float2 _6054 = fa_retro_uv(param);\n    float4 _6575 = fa_vertex_color;\n    bool _6063 = fa_vertex_color.w < (-0.5f);\n    if (_6063)\n    {\n        _6575 = 1.0f.xxxx;\n    }\n    bool _6071 = _447_fa_stereo_px.x > 0.0f;\n    bool _6079;\n    if (_6071)\n    {\n        _6079 = gl_FragCoord.x >= _447_fa_stereo_px.x;\n    }\n    else\n    {\n        _6079 = _6071;\n    }\n    float4 _6080;\n    if (_6079)\n    {\n        _6080 = _447_fa_camera_pos_r;\n    }\n    else\n    {\n        _6080 = _447_fa_camera_pos;\n    }\n    float3 _6092 = normalize(_6080.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _6585 = { fa_world_pos, _6572, fa_world_tangent, _6054, _6575, _6092, gl_FrontFacing };\n    SurfaceInput param_2 = _6585;\n    Surface _6100 = fa_standard_surface(param_2);\n    float3 _6603 = _6100.albedo;\n    float _6604 = _6100.alpha;\n    float3 _6605 = _6100.normal;\n    float _6606 = _6100.metallic;\n    float _6607 = _6100.roughness;\n    float _6608 = _6100.occlusion;\n    float3 _6609 = _6100.emission;\n    float _6610 = _6100.clearcoat;\n    float _6611 = _6100.clearcoat_roughness;\n    float3 _6612 = _6100.sheen_color;\n    float _6613 = _6100.sheen_roughness;\n    float _6614 = _6100.anisotropy;\n    float _6615 = _6100.anisotropy_rotation;\n    float _6616 = _6100.specular;\n    float _6617 = _6100.ior;\n    float3 _6618 = _6100.specular_color;\n    float _6619 = _6100.transmission;\n    float _6620 = _6100.thickness;\n    float3 _6621 = _6100.attenuation_color;\n    float _6622 = _6100.attenuation_distance;\n    float _6623 = _6100.hair;\n    float _6624 = _6100.hair_shift;\n    float _6625 = _6100.hair_secondary_shift;\n    float3 _6626 = _6100.hair_secondary_color;\n    float _6627 = _6100.hair_wrap;\n    float2 _6628 = _6100.hair_flow;\n    SurfaceInput _6593 = { fa_world_pos, _6572, fa_world_tangent, _6054, _6575, _6092, gl_FrontFacing };\n    SurfaceInput param_3 = _6593;\n    Surface param_4 = _6100;\n    surface(param_3, param_4);\n    _6603 = param_4.albedo;\n    _6604 = param_4.alpha;\n    _6605 = param_4.normal;\n    _6606 = param_4.metallic;\n    _6607 = param_4.roughness;\n    _6608 = param_4.occlusion;\n    _6609 = param_4.emission;\n    _6610 = param_4.clearcoat;\n    _6611 = param_4.clearcoat_roughness;\n    _6612 = param_4.sheen_color;\n    _6613 = param_4.sheen_roughness;\n    _6614 = param_4.anisotropy;\n    _6615 = param_4.anisotropy_rotation;\n    _6616 = param_4.specular;\n    _6617 = param_4.ior;\n    _6618 = param_4.specular_color;\n    _6619 = param_4.transmission;\n    _6620 = param_4.thickness;\n    _6621 = param_4.attenuation_color;\n    _6622 = param_4.attenuation_distance;\n    _6623 = param_4.hair;\n    _6624 = param_4.hair_shift;\n    _6625 = param_4.hair_secondary_shift;\n    _6626 = param_4.hair_secondary_color;\n    _6627 = param_4.hair_wrap;\n    _6628 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _6572;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _6603 = param_7;\n    _6605 = param_8;\n    if (_447_fa_emissive.w < 0.5f)\n    {\n        Surface _6734 = { _6603, _6604, _6605, _6606, _6607, _6608, _6609, _6610, _6611, _6612, _6613, _6614, _6615, _6616, _6617, _6618, _6619, _6620, _6621, _6622, _6623, _6624, _6625, _6626, _6627, _6628 };\n        Surface param_9 = _6734;\n        float3 param_10 = _6572;\n        fa_apply_weather(param_9, param_10);\n        _6603 = param_9.albedo;\n        _6604 = param_9.alpha;\n        _6605 = param_9.normal;\n        _6606 = param_9.metallic;\n        _6607 = param_9.roughness;\n        _6608 = param_9.occlusion;\n        _6609 = param_9.emission;\n        _6610 = param_9.clearcoat;\n        _6611 = param_9.clearcoat_roughness;\n        _6612 = param_9.sheen_color;\n        _6613 = param_9.sheen_roughness;\n        _6614 = param_9.anisotropy;\n        _6615 = param_9.anisotropy_rotation;\n        _6616 = param_9.specular;\n        _6617 = param_9.ior;\n        _6618 = param_9.specular_color;\n        _6619 = param_9.transmission;\n        _6620 = param_9.thickness;\n        _6621 = param_9.attenuation_color;\n        _6622 = param_9.attenuation_distance;\n        _6623 = param_9.hair;\n        _6624 = param_9.hair_shift;\n        _6625 = param_9.hair_secondary_shift;\n        _6626 = param_9.hair_secondary_color;\n        _6627 = param_9.hair_wrap;\n        _6628 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_6063)\n    {\n        float3 _6144;\n        if (_447_fa_retro.z > 0.5f)\n        {\n            float3 param_11 = fa_vertex_color.xyz;\n            float3 _6150 = fa_srgb_to_linear(param_11);\n            _6144 = _6150;\n        }\n        else\n        {\n            _6144 = fa_vertex_color.xyz;\n        }\n        result = _6144;\n    }\n    else\n    {\n        if (_447_fa_emissive.w > 0.5f)\n        {\n            result = _6603;\n        }\n        else\n        {\n            float3 _6169 = _6605;\n            float3 _6170 = normalize(_6169);\n            _6605 = _6170;\n            SurfaceInput _6601 = { fa_world_pos, _6572, fa_world_tangent, _6054, _6575, _6092, gl_FrontFacing };\n            SurfaceInput param_12 = _6601;\n            Surface _6787 = { _6603, _6604, _6170, _6606, _6607, _6608, _6609, _6610, _6611, _6612, _6613, _6614, _6615, _6616, _6617, _6618, _6619, _6620, _6621, _6622, _6623, _6624, _6625, _6626, _6627, _6628 };\n            Surface param_13 = _6787;\n            float3 _6181 = lighting(param_12, param_13);\n            result = _6181;\n        }\n    }\n    if (!_6063)\n    {\n        result += _6609;\n    }\n    float3 param_14 = result;\n    float3 param_15 = fa_world_pos;\n    result = fa_shadow_debug(param_14, param_15);\n    bool _6199 = _447_fa_fog.w > 0.0f;\n    bool _6206;\n    if (!_6199)\n    {\n        _6206 = _447_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _6206 = _6199;\n    }\n    if (_6206)\n    {\n        bool _6222;\n        if (_6071)\n        {\n            _6222 = gl_FragCoord.x >= _447_fa_stereo_px.x;\n        }\n        else\n        {\n            _6222 = _6071;\n        }\n        float4 _6223;\n        if (_6222)\n        {\n            _6223 = _447_fa_camera_pos_r;\n        }\n        else\n        {\n            _6223 = _447_fa_camera_pos;\n        }\n        float3 _6233 = fa_world_pos - _6223.xyz;\n        float _6239 = dot(_6233, _447_fa_fog_c.xyz);\n        bool _6243 = _447_fa_fog_c.w > 0.5f;\n        float _6244;\n        if (_6243)\n        {\n            _6244 = _6239;\n        }\n        else\n        {\n            _6244 = length(_6233);\n        }\n        float _6256 = _6244 - _447_fa_fog_b.x;\n        if (_6256 > 0.0f)\n        {\n            float _6265 = _447_fa_fog.w * _6256;\n            float tau = _6265 * _6265;\n            if (_447_fa_fog_b.y > 0.0f)\n            {\n                float _6281;\n                if (_6243)\n                {\n                    _6281 = fa_world_pos.y - (_447_fa_fog_c.y * _6239);\n                }\n                else\n                {\n                    bool _6301;\n                    if (_6071)\n                    {\n                        _6301 = gl_FragCoord.x >= _447_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _6301 = _6071;\n                    }\n                    float4 _6302;\n                    if (_6301)\n                    {\n                        _6302 = _447_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _6302 = _447_fa_camera_pos;\n                    }\n                    _6281 = _6302.y;\n                }\n                float _6321 = lerp(_6281, fa_world_pos.y, clamp(_447_fa_fog_b.x / _6244, 0.0f, 1.0f));\n                float _6325 = fa_world_pos.y - _6321;\n                float _6330 = _6321 - _447_fa_fog_b.z;\n                float _6335 = fa_world_pos.y - _447_fa_fog_b.z;\n                bool _6338 = _6330 <= 0.0f;\n                bool _6339 = !_6338;\n                bool _6345;\n                if (_6339)\n                {\n                    _6345 = _447_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _6345 = _6338;\n                }\n                float _6346;\n                if (_6345)\n                {\n                    _6346 = _447_fa_fog_b.y;\n                }\n                else\n                {\n                    _6346 = _447_fa_fog_b.y * exp(-min(_447_fa_fog_b.w * _6330, 80.0f));\n                }\n                bool _6373;\n                if (_6339)\n                {\n                    _6373 = _447_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _6373 = _6338;\n                }\n                float _6374;\n                if (_6373)\n                {\n                    _6374 = _447_fa_fog_b.y * _6330;\n                }\n                else\n                {\n                    _6374 = (_447_fa_fog_b.y * (1.0f - exp(-min(_447_fa_fog_b.w * _6330, 80.0f)))) / _447_fa_fog_b.w;\n                }\n                bool _6399 = _6335 <= 0.0f;\n                bool _6406;\n                if (!_6399)\n                {\n                    _6406 = _447_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _6406 = _6399;\n                }\n                float _6407;\n                if (_6406)\n                {\n                    _6407 = _447_fa_fog_b.y * _6335;\n                }\n                else\n                {\n                    _6407 = (_447_fa_fog_b.y * (1.0f - exp(-min(_447_fa_fog_b.w * _6335, 80.0f)))) / _447_fa_fog_b.w;\n                }\n                float _6434;\n                if (abs(_6325) < 0.001000000047497451305389404296875f)\n                {\n                    _6434 = _6346;\n                }\n                else\n                {\n                    _6434 = (_6407 - _6374) / _6325;\n                }\n                tau += (_6256 * max(_6434, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_447_fa_retro.w > 0.5f)\n            {\n                f = clamp((_6244 - _447_fa_retro_b.x) / max(_447_fa_retro_b.y - _447_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _447_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    float _6482 = fa_tr_blend;\n    float _6486 = max(_6482, min(fa_water_see, 0.980000019073486328125f));\n    fa_tr_blend = _6486;\n    if (_6486 > 0.0f)\n    {\n        float _6492 = 1.0f - fa_tr_blend;\n        result /= _6492.xxx;\n        _6604 *= _6492;\n    }\n    if (_447_fa_retro.x > 0.0f)\n    {\n        float3 param_16 = result;\n        float3 _6509 = fa_retro_depth(param_16);\n        result = _6509;\n    }\n    fa_frag_color = float4(result, _6604);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_447",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2176",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_4678",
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
            "inst_name": "_447",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2176",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_4678",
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
            "inst_name": "_447",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2176",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_4678",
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
            "inst_name": "_447",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2176",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_4678",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _194_fa_camera_pos : packoffset(c0);\n    float4 _194_fa_ambient : packoffset(c1);\n    float4 _194_fa_base_color : packoffset(c2);\n    float4 _194_fa_emissive : packoffset(c3);\n    float4 _194_fa_model_emissive : packoffset(c4);\n    float4 _194_fa_pbr : packoffset(c5);\n    float4 _194_fa_maps : packoffset(c6);\n    float4 _194_fa_fog : packoffset(c7);\n    float4 _194_fa_fog_b : packoffset(c8);\n    float4 _194_fa_fog_c : packoffset(c9);\n    float4 _194_fa_counts : packoffset(c10);\n    float4 _194_fa_env_sky : packoffset(c11);\n    float4 _194_fa_env_horizon : packoffset(c12);\n    float4 _194_fa_time : packoffset(c13);\n    float4 _194_fa_cl_vpx : packoffset(c14);\n    float4 _194_fa_cl_vpy : packoffset(c15);\n    float4 _194_fa_cl_vpw : packoffset(c16);\n    float4 _194_fa_cl_fwd : packoffset(c17);\n    float4 _194_fa_cl_grid : packoffset(c18);\n    float4 _194_fa_cl_info : packoffset(c19);\n    float4 _194_fa_layers_a : packoffset(c20);\n    float4 _194_fa_layers_b : packoffset(c21);\n    float4 _194_fa_layers_c : packoffset(c22);\n    float4 _194_fa_layers_d : packoffset(c23);\n    float4 _194_fa_ct_a : packoffset(c24);\n    float4 _194_fa_ct_b : packoffset(c25);\n    float4 _194_fa_ct_vpx : packoffset(c26);\n    float4 _194_fa_ct_vpy : packoffset(c27);\n    float4 _194_fa_ct_vpw : packoffset(c28);\n    float4 _194_fa_ct_fwd : packoffset(c29);\n    float4 _194_fa_tr_a : packoffset(c30);\n    float4 _194_fa_tr_b : packoffset(c31);\n    float4 _194_fa_probe_sh[9] : packoffset(c32);\n    float4 _194_fa_atlas : packoffset(c41);\n    float4 _194_fa_rpa_tile : packoffset(c42);\n    float4 _194_fa_rpa_pos : packoffset(c43);\n    float4 _194_fa_rpa_bx : packoffset(c44);\n    float4 _194_fa_rpa_by : packoffset(c45);\n    float4 _194_fa_rpa_bz : packoffset(c46);\n    float4 _194_fa_rpb_tile : packoffset(c47);\n    float4 _194_fa_rpb_pos : packoffset(c48);\n    float4 _194_fa_rpb_bx : packoffset(c49);\n    float4 _194_fa_rpb_by : packoffset(c50);\n    float4 _194_fa_rpb_bz : packoffset(c51);\n    float4 _194_fa_gi : packoffset(c52);\n    float4 _194_fa_gi_px : packoffset(c53);\n    float4 _194_fa_retro : packoffset(c54);\n    float4 _194_fa_retro_b : packoffset(c55);\n    float4 _194_fa_layers_e : packoffset(c56);\n    float4 _194_fa_layers_f : packoffset(c57);\n    float4 _194_fa_leaf_a : packoffset(c58);\n    float4 _194_fa_leaf_b : packoffset(c59);\n    float4 _194_fa_weather : packoffset(c60);\n    float4 _194_fa_weather2 : packoffset(c61);\n    float4 _194_fa_weather3 : packoffset(c62);\n    float4 _194_fa_weather4 : packoffset(c63);\n    float4 _194_fa_camera_pos_r : packoffset(c64);\n    float4 _194_fa_stereo_px : packoffset(c65);\n};\n\nTexture2D<float4> shadeTex : register(t7);\nSamplerState shadeTex_smp : register(s4);\nTexture2D<float4> matcapTex : register(t5);\nSamplerState matcapTex_smp : register(s2);\nTexture2D<float4> rimTex : register(t6);\nSamplerState rimTex_smp : register(s3);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_water_see;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _287;\n    if (_194_fa_retro_b.z > 0.5f)\n    {\n        _287 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _287 = uv;\n    }\n    return _287;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _271 = fa_linear_to_srgb(param);\n        c = _271;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _279 = fa_srgb_to_linear(param_1);\n            c = _279;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _74;\n    if (i.front_facing)\n    {\n        _74 = i.world_normal;\n    }\n    else\n    {\n        _74 = -i.world_normal;\n    }\n    float3 _99 = normalize(i.world_tangent.xyz - (_74 * dot(_74, i.world_tangent.xyz)));\n    float3 _127 = normalize(((_99 * m.x) + ((cross(_74, _99) * i.world_tangent.w) * m.y)) + (_74 * m.z));\n    float3 _130;\n    if (i.front_facing)\n    {\n        _130 = _127;\n    }\n    else\n    {\n        _130 = -_127;\n    }\n    return _130;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w);\n    float param = _194_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _332 = fa_tex_fix(param_2, param_3);\n    float4 _1097 = base_t;\n    _1097.x = _332.x;\n    _1097.y = _332.y;\n    _1097.z = _332.z;\n    base_t = _1097;\n    float4 _348 = (_1097 * _194_fa_base_color) * i.vertex_color;\n    float3 _1038 = i.world_normal;\n    float2 _1061 = 0.0f.xx;\n    if (_194_fa_maps.z > 0.5f)\n    {\n        float param_4 = _194_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _387 = fa_tex_fix(param_6, param_7);\n        float3 m = (_387 * 2.0f) - 1.0f.xxx;\n        bool _395 = _194_fa_layers_f.w > 0.5f;\n        bool _402;\n        if (_395)\n        {\n            _402 = _194_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _402 = _395;\n        }\n        if (_402)\n        {\n            _1061 = m.xy;\n        }\n        else\n        {\n            float3 _411 = m;\n            float2 _413 = _411.xy * _194_fa_maps.x;\n            float3 _1105 = _411;\n            _1105.x = _413.x;\n            _1105.y = _413.y;\n            m = _1105;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1105;\n            _1038 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w);\n    float param_10 = _194_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _444 = fa_tex_fix(param_12, param_13);\n    float4 _1108 = mrt;\n    _1108.x = _444.x;\n    _1108.y = _444.y;\n    _1108.z = _444.z;\n    mrt = _1108;\n    float4 _475 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w);\n    float param_14 = _194_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _475.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _487 = fa_tex_fix(param_16, param_17);\n    float param_18 = _194_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _519 = fa_tex_fix(param_20, param_21);\n    float _1043 = _194_fa_layers_a.x;\n    float _1044 = _194_fa_layers_a.y;\n    float _1047 = _194_fa_layers_a.z;\n    float _1046 = _194_fa_layers_b.w;\n    float _1049 = _194_fa_layers_c.x;\n    if (_194_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_194_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1043 *= _487.y;\n            _1044 *= _487.z;\n            _1046 *= _475.w;\n        }\n        if (_194_fa_layers_c.z > 1.5f)\n        {\n            _1047 *= mrt.x;\n            _1049 *= mrt.w;\n        }\n    }\n    Surface _1088 = { _348.xyz, _348.w, _1038, clamp(_194_fa_pbr.x * _444.z, 0.0f, 1.0f), clamp(_194_fa_pbr.y * _444.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_194_fa_maps.y * (_487.x - 1.0f)), _194_fa_emissive.xyz + (_194_fa_model_emissive.xyz * _519), _1043, _1044, _194_fa_layers_b.xyz, _1046, _1047, _194_fa_layers_a.w, _1049, _194_fa_layers_c.y, _194_fa_layers_d.xyz, _194_fa_tr_a.x, _194_fa_tr_a.y, _194_fa_tr_b.xyz, _194_fa_tr_a.z, _194_fa_layers_e.x, _194_fa_layers_e.y, _194_fa_layers_e.z, _194_fa_layers_f.xyz, _194_fa_layers_e.w, _1061 };\n    return _1088;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n    float3 _143 = normalize(s.normal);\n    float3 _158 = normalize(float3(i.view_dir.z, 0.0f, -i.view_dir.x) + float3(9.9999997473787516355514526367188e-06f, 0.0f, 0.0f));\n    toonShade = shadeTex.SampleBias(shadeTex_smp, i.uv, _194_fa_env_horizon.w).xyz;\n    toonMatcap = matcapTex.SampleBias(matcapTex_smp, (float2(dot(_158, _143), -dot(cross(i.view_dir, _158), _143)) * 0.49500000476837158203125f) + 0.5f.xx, _194_fa_env_horizon.w).xyz;\n    toonRim = rimTex.SampleBias(rimTex_smp, i.uv, _194_fa_env_horizon.w).xyz;\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _909 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _909 = -_909;\n    }\n    float2 param = fa_uv;\n    float2 _689 = fa_retro_uv(param);\n    bool _697 = _194_fa_stereo_px.x > 0.0f;\n    bool _705;\n    if (_697)\n    {\n        _705 = gl_FragCoord.x >= _194_fa_stereo_px.x;\n    }\n    else\n    {\n        _705 = _697;\n    }\n    float4 _706;\n    if (_705)\n    {\n        _706 = _194_fa_camera_pos_r;\n    }\n    else\n    {\n        _706 = _194_fa_camera_pos;\n    }\n    float3 _719 = normalize(_706.xyz - fa_world_pos);\n    SurfaceInput _922 = { fa_world_pos, _909, fa_world_tangent, _689, fa_vertex_color, _719, gl_FrontFacing };\n    SurfaceInput param_1 = _922;\n    SurfaceInput _930 = { fa_world_pos, _909, fa_world_tangent, _689, fa_vertex_color, _719, gl_FrontFacing };\n    SurfaceInput param_2 = _930;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _734 = normalize(param_3.normal);\n    float3 _749 = normalize(float3(dot(fa_pre_r0, _734), dot(fa_pre_r1, _734), dot(fa_pre_r2, _734)));\n    float _761 = _749.z;\n    float2 e = _749.xy / ((abs(_749.x) + abs(_749.y)) + abs(_761)).xx;\n    if (_761 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _803 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _810;\n    if (_803)\n    {\n        _810 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _810 = _803;\n    }\n    if (_810)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_194",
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
            "inst_name": "_194",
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
            "inst_name": "_194",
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
            "inst_name": "_194",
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
