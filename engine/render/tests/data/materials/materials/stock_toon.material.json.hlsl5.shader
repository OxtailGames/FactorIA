{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "fff3c1a404939e4bd2f8a7eb979b0b865a7db7fc20790ec4b25e88771ec9579e",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstatic const LightSample _7908 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, 0 };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _484_fa_camera_pos : packoffset(c0);\n    float4 _484_fa_ambient : packoffset(c1);\n    float4 _484_fa_base_color : packoffset(c2);\n    float4 _484_fa_emissive : packoffset(c3);\n    float4 _484_fa_model_emissive : packoffset(c4);\n    float4 _484_fa_pbr : packoffset(c5);\n    float4 _484_fa_maps : packoffset(c6);\n    float4 _484_fa_fog : packoffset(c7);\n    float4 _484_fa_fog_b : packoffset(c8);\n    float4 _484_fa_fog_c : packoffset(c9);\n    float4 _484_fa_counts : packoffset(c10);\n    float4 _484_fa_env_sky : packoffset(c11);\n    float4 _484_fa_env_horizon : packoffset(c12);\n    float4 _484_fa_time : packoffset(c13);\n    float4 _484_fa_cl_vpx : packoffset(c14);\n    float4 _484_fa_cl_vpy : packoffset(c15);\n    float4 _484_fa_cl_vpw : packoffset(c16);\n    float4 _484_fa_cl_fwd : packoffset(c17);\n    float4 _484_fa_cl_grid : packoffset(c18);\n    float4 _484_fa_cl_info : packoffset(c19);\n    float4 _484_fa_layers_a : packoffset(c20);\n    float4 _484_fa_layers_b : packoffset(c21);\n    float4 _484_fa_layers_c : packoffset(c22);\n    float4 _484_fa_layers_d : packoffset(c23);\n    float4 _484_fa_ct_a : packoffset(c24);\n    float4 _484_fa_ct_b : packoffset(c25);\n    float4 _484_fa_ct_vpx : packoffset(c26);\n    float4 _484_fa_ct_vpy : packoffset(c27);\n    float4 _484_fa_ct_vpw : packoffset(c28);\n    float4 _484_fa_ct_fwd : packoffset(c29);\n    float4 _484_fa_tr_a : packoffset(c30);\n    float4 _484_fa_tr_b : packoffset(c31);\n    float4 _484_fa_probe_sh[9] : packoffset(c32);\n    float4 _484_fa_atlas : packoffset(c41);\n    float4 _484_fa_rpa_tile : packoffset(c42);\n    float4 _484_fa_rpa_pos : packoffset(c43);\n    float4 _484_fa_rpa_bx : packoffset(c44);\n    float4 _484_fa_rpa_by : packoffset(c45);\n    float4 _484_fa_rpa_bz : packoffset(c46);\n    float4 _484_fa_rpb_tile : packoffset(c47);\n    float4 _484_fa_rpb_pos : packoffset(c48);\n    float4 _484_fa_rpb_bx : packoffset(c49);\n    float4 _484_fa_rpb_by : packoffset(c50);\n    float4 _484_fa_rpb_bz : packoffset(c51);\n    float4 _484_fa_gi : packoffset(c52);\n    float4 _484_fa_gi_px : packoffset(c53);\n    float4 _484_fa_retro : packoffset(c54);\n    float4 _484_fa_retro_b : packoffset(c55);\n    float4 _484_fa_layers_e : packoffset(c56);\n    float4 _484_fa_layers_f : packoffset(c57);\n    float4 _484_fa_leaf_a : packoffset(c58);\n    float4 _484_fa_leaf_b : packoffset(c59);\n    float4 _484_fa_weather : packoffset(c60);\n    float4 _484_fa_weather2 : packoffset(c61);\n    float4 _484_fa_weather3 : packoffset(c62);\n    float4 _484_fa_weather4 : packoffset(c63);\n    float4 _484_fa_camera_pos_r : packoffset(c64);\n    float4 _484_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2215_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2215_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2215_fa_shadow_info[4] : packoffset(c20);\n    float4 _2215_fa_shadow_split : packoffset(c24);\n    float4 _2215_fa_shadow_cfg : packoffset(c25);\n    float4 _2215_fa_shadow_bias : packoffset(c26);\n    float4 _2215_fa_shadow_eye : packoffset(c27);\n    float4 _2215_fa_shadow_fwd : packoffset(c28);\n    float4 _2215_fa_shadow_lcfg : packoffset(c29);\n    float4 _2215_fa_vsm_win[12] : packoffset(c30);\n    float4 _2215_fa_vsm_ax : packoffset(c42);\n    float4 _2215_fa_vsm_ay : packoffset(c43);\n    float4 _2215_fa_vsm_az : packoffset(c44);\n    float4 _2215_fa_vsm_sel : packoffset(c45);\n    float4 _2215_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _5469_ambientFlat : packoffset(c0);\n    float _5469_fa_pad0 : packoffset(c0.y);\n    float _5469_fa_pad1 : packoffset(c0.z);\n    float _5469_fa_pad2 : packoffset(c0.w);\n    float4 _5469_matcapColor : packoffset(c1);\n    float4 _5469_outlineColor : packoffset(c2);\n    float _5469_outlineWidth : packoffset(c3);\n    float _5469_fa_pad3 : packoffset(c3.y);\n    float _5469_fa_pad4 : packoffset(c3.z);\n    float _5469_fa_pad5 : packoffset(c3.w);\n    float4 _5469_rimColor : packoffset(c4);\n    float _5469_rimLift : packoffset(c5);\n    float _5469_fa_pad6 : packoffset(c5.y);\n    float _5469_fa_pad7 : packoffset(c5.z);\n    float _5469_fa_pad8 : packoffset(c5.w);\n    float _5469_rimLighting : packoffset(c6);\n    float _5469_fa_pad9 : packoffset(c6.y);\n    float _5469_fa_pad10 : packoffset(c6.z);\n    float _5469_fa_pad11 : packoffset(c6.w);\n    float _5469_rimPower : packoffset(c7);\n    float _5469_fa_pad12 : packoffset(c7.y);\n    float _5469_fa_pad13 : packoffset(c7.z);\n    float _5469_fa_pad14 : packoffset(c7.w);\n    float4 _5469_shadeColor : packoffset(c8);\n    float _5469_shadeFromBase : packoffset(c9);\n    float _5469_fa_pad15 : packoffset(c9.y);\n    float _5469_fa_pad16 : packoffset(c9.z);\n    float _5469_fa_pad17 : packoffset(c9.w);\n    float _5469_shadingShift : packoffset(c10);\n    float _5469_fa_pad18 : packoffset(c10.y);\n    float _5469_fa_pad19 : packoffset(c10.z);\n    float _5469_fa_pad20 : packoffset(c10.w);\n    float _5469_shadingToony : packoffset(c11);\n    float _5469_fa_pad21 : packoffset(c11.y);\n    float _5469_fa_pad22 : packoffset(c11.z);\n    float _5469_fa_pad23 : packoffset(c11.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t10);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t11);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t12);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t13);\nTexture2D<float4> fa_probe_atlas : register(t9);\nTexture2D<float4> shadeTex : register(t8);\nSamplerState shadeTex_smp : register(s4);\nTexture2D<float4> matcapTex : register(t6);\nSamplerState matcapTex_smp : register(s2);\nTexture2D<float4> rimTex : register(t7);\nSamplerState rimTex_smp : register(s3);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _5687;\n    if (_484_fa_retro_b.z > 0.5f)\n    {\n        _5687 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _5687 = uv;\n    }\n    return _5687;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1484 = _484_fa_cl_info.x < 0.0f;\n    bool _1491;\n    if (!_1484)\n    {\n        _1491 = _484_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1491 = _1484;\n    }\n    bool _1499;\n    if (!_1491)\n    {\n        _1499 = _484_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1499 = _1491;\n    }\n    bool _1506;\n    if (!_1499)\n    {\n        _1506 = _484_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1506 = _1499;\n    }\n    bool _1513;\n    if (!_1506)\n    {\n        _1513 = _484_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1513 = _1506;\n    }\n    if (_1513)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1523 = float4(world_pos, 1.0f);\n    float _1529 = dot(_484_fa_cl_vpw, _1523);\n    if (!(_1529 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1551 = float2(dot(_484_fa_cl_vpx, _1523), dot(_484_fa_cl_vpy, _1523)) / _1529.xx;\n    int _1555 = int(_484_fa_cl_grid.x);\n    int _1559 = int(_484_fa_cl_grid.y);\n    int param = (int(_484_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_484_fa_cl_fwd.xyz, world_pos) + _484_fa_cl_fwd.w, _484_fa_cl_grid.w) / _484_fa_cl_grid.w) * _484_fa_cl_grid.z)), 0, int(_484_fa_cl_info.y) - 1) * _1559) + clamp(int(floor(((_1551.y * 0.5f) + 0.5f) * _484_fa_cl_grid.y)), 0, _1559 - 1)) * _1555)) + clamp(int(floor(((_1551.x * 0.5f) + 0.5f) * _484_fa_cl_grid.x)), 0, _1555 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1635 = fa_cluster_texel(param);\n    return int2(int(_1635.x), int(_1635.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _5181 = dot(_484_fa_ct_fwd.xyz, world_pos) + _484_fa_ct_fwd.w;\n    float _5184 = fwidth(_5181);\n    bool _5187 = _484_fa_ct_b.y > 0.5f;\n    bool _5194;\n    if (!_5187)\n    {\n        _5194 = _484_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _5194 = _5187;\n    }\n    if (_5194)\n    {\n        fa_rt_slope = min(1.5f * _5184, 0.100000001490116119384765625f * _5181);\n    }\n    fa_cl_ndir = int(_484_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _5209 = fa_cluster_lookup(param);\n    fa_cl_slot = _5209.x;\n    fa_cl_local = _5209.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _5671 = fa_linear_to_srgb(param);\n        c = _5671;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _5679 = fa_srgb_to_linear(param_1);\n            c = _5679;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _393;\n    if (i.front_facing)\n    {\n        _393 = i.world_normal;\n    }\n    else\n    {\n        _393 = -i.world_normal;\n    }\n    float3 _417 = normalize(i.world_tangent.xyz - (_393 * dot(_393, i.world_tangent.xyz)));\n    float3 _444 = normalize(((_417 * m.x) + ((cross(_393, _417) * i.world_tangent.w) * m.y)) + (_393 * m.z));\n    float3 _447;\n    if (i.front_facing)\n    {\n        _447 = _444;\n    }\n    else\n    {\n        _447 = -_444;\n    }\n    return _447;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _484_fa_env_horizon.w);\n    float param = _484_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _5832 = fa_tex_fix(param_2, param_3);\n    float4 _7841 = base_t;\n    _7841.x = _5832.x;\n    _7841.y = _5832.y;\n    _7841.z = _5832.z;\n    base_t = _7841;\n    float4 _5846 = (_7841 * _484_fa_base_color) * i.vertex_color;\n    float3 _7624 = i.world_normal;\n    float2 _7647 = 0.0f.xx;\n    if (_484_fa_maps.z > 0.5f)\n    {\n        float param_4 = _484_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _484_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _5881 = fa_tex_fix(param_6, param_7);\n        float3 m = (_5881 * 2.0f) - 1.0f.xxx;\n        bool _5888 = _484_fa_layers_f.w > 0.5f;\n        bool _5895;\n        if (_5888)\n        {\n            _5895 = _484_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _5895 = _5888;\n        }\n        if (_5895)\n        {\n            _7647 = m.xy;\n        }\n        else\n        {\n            float3 _5904 = m;\n            float2 _5906 = _5904.xy * _484_fa_maps.x;\n            float3 _7849 = _5904;\n            _7849.x = _5906.x;\n            _7849.y = _5906.y;\n            m = _7849;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _7849;\n            _7624 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _484_fa_env_horizon.w);\n    float param_10 = _484_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _5936 = fa_tex_fix(param_12, param_13);\n    float4 _7852 = mrt;\n    _7852.x = _5936.x;\n    _7852.y = _5936.y;\n    _7852.z = _5936.z;\n    mrt = _7852;\n    float4 _5966 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _484_fa_env_horizon.w);\n    float param_14 = _484_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _5966.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _5977 = fa_tex_fix(param_16, param_17);\n    float param_18 = _484_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _484_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _6009 = fa_tex_fix(param_20, param_21);\n    float _7629 = _484_fa_layers_a.x;\n    float _7630 = _484_fa_layers_a.y;\n    float _7633 = _484_fa_layers_a.z;\n    float _7632 = _484_fa_layers_b.w;\n    float _7635 = _484_fa_layers_c.x;\n    if (_484_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_484_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _7629 *= _5977.y;\n            _7630 *= _5977.z;\n            _7632 *= _5966.w;\n        }\n        if (_484_fa_layers_c.z > 1.5f)\n        {\n            _7633 *= mrt.x;\n            _7635 *= mrt.w;\n        }\n    }\n    Surface _7674 = { _5846.xyz, _5846.w, _7624, clamp(_484_fa_pbr.x * _5936.z, 0.0f, 1.0f), clamp(_484_fa_pbr.y * _5936.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_484_fa_maps.y * (_5977.x - 1.0f)), _484_fa_emissive.xyz + (_484_fa_model_emissive.xyz * _6009), _7629, _7630, _484_fa_layers_b.xyz, _7632, _7633, _484_fa_layers_a.w, _7635, _484_fa_layers_c.y, _484_fa_layers_d.xyz, _484_fa_tr_a.x, _484_fa_tr_a.y, _484_fa_tr_b.xyz, _484_fa_tr_a.z, _484_fa_layers_e.x, _484_fa_layers_e.y, _484_fa_layers_e.z, _484_fa_layers_f.xyz, _484_fa_layers_e.w, _7647 };\n    return _7674;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n    float3 _5396 = normalize(s.normal);\n    float3 _5409 = normalize(float3(i.view_dir.z, 0.0f, -i.view_dir.x) + float3(9.9999997473787516355514526367188e-06f, 0.0f, 0.0f));\n    toonShade = shadeTex.SampleBias(shadeTex_smp, i.uv, _484_fa_env_horizon.w).xyz;\n    toonMatcap = matcapTex.SampleBias(matcapTex_smp, (float2(dot(_5409, _5396), -dot(cross(i.view_dir, _5409), _5396)) * 0.49500000476837158203125f) + 0.5f.xx, _484_fa_env_horizon.w).xyz;\n    toonRim = rimTex.SampleBias(rimTex_smp, i.uv, _484_fa_env_horizon.w).xyz;\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1708 = rect.zw - rect.xy;\n    float2 _1712 = _1708 * atlas;\n    float2 _1716 = ddx * _1712;\n    float2 _1720 = ddy * _1712;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1708), clamp(0.5f * log2(max(max(dot(_1716, _1716), dot(_1720, _1720)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1753 = _484_fa_counts.y < 0.5f;\n    bool _1760;\n    if (!_1753)\n    {\n        _1760 = _484_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1760 = _1753;\n    }\n    if (_1760)\n    {\n        return;\n    }\n    float3 _1766 = ddx(world_pos);\n    float3 _1769 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1773 = fa_cluster_texel(param);\n    int _1777 = int(_1773.w);\n    if (_1777 < 1)\n    {\n        return;\n    }\n    int _1787 = int(_484_fa_counts.y + 0.5f);\n    int param_1 = _1787;\n    float4 _1791 = fa_light_texel(param_1);\n    float2 _1794 = _1791.yz;\n    int _1798 = int(_1791.w);\n    int param_2 = _1787 + 1;\n    float4 _1803 = fa_light_texel(param_2);\n    float _1804 = _1803.x;\n    int _1810 = int(_484_fa_counts.w + 0.5f) - 1;\n    int _1814 = int(_1773.z);\n    float3 _2079;\n    for (int k = 0; k < _1777; k++)\n    {\n        int _1827 = _1814 + k;\n        int param_3 = _1798 + (_1827 >> 2);\n        int _1844 = (_1787 + 2) + (int(fa_light_texel(param_3)[_1827 & 3]) * 7);\n        int param_4 = _1844 + 6;\n        float4 _1849 = fa_light_texel(param_4);\n        if (((int(_1849.w + 0.5f) >> _1810) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1844;\n        float4 _1864 = fa_light_texel(param_5);\n        int param_6 = _1844 + 1;\n        float4 _1869 = fa_light_texel(param_6);\n        int param_7 = _1844 + 2;\n        float4 _1874 = fa_light_texel(param_7);\n        float3 _1877 = _1864.xyz;\n        float _1882 = dot(_1877, world_pos) + _1864.w;\n        float3 _1884 = _1869.xyz;\n        float _1889 = dot(_1884, world_pos) + _1869.w;\n        float3 _1891 = _1874.xyz;\n        float _1896 = dot(_1891, world_pos) + _1874.w;\n        bool _1901 = abs(_1882) > 0.5f;\n        bool _1909;\n        if (!_1901)\n        {\n            _1909 = abs(_1889) > 0.5f;\n        }\n        else\n        {\n            _1909 = _1901;\n        }\n        bool _1917;\n        if (!_1909)\n        {\n            _1917 = abs(_1896) > 0.5f;\n        }\n        else\n        {\n            _1917 = _1909;\n        }\n        if (_1917)\n        {\n            continue;\n        }\n        float _1932 = clamp(dot(geo_normal, normalize(_1891)) * _1849.z, 0.0f, 1.0f);\n        if (_1932 <= 0.0f)\n        {\n            continue;\n        }\n        float _1952 = (clamp((0.5f - abs(_1896)) * 10.0f, 0.0f, 1.0f) * _1932) * _1849.x;\n        float2 _1960 = float2(_1882 + 0.5f, 0.5f - _1889);\n        float2 _1970 = float2(dot(_1877, _1766), dot(_1884, _1766));\n        float2 _1980 = float2(dot(_1877, _1769), dot(_1884, _1769));\n        int param_8 = _1844 + 5;\n        float4 _1985 = fa_light_texel(param_8);\n        int param_9 = _1844 + 3;\n        float4 _1990 = fa_light_texel(param_9);\n        int param_10 = _1844 + 4;\n        float4 _1995 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _1985.xyz;\n        bool _2005 = _1990.z > _1990.x;\n        if (_2005)\n        {\n            float4 param_11 = _1990;\n            float2 param_12 = _1960;\n            float2 param_13 = _1794;\n            float2 param_14 = _1970;\n            float2 param_15 = _1980;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1804 > 0.5f) && (_1804 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2031 = fa_dc_to_linear(param_16);\n                float4 _7725 = tx;\n                _7725.x = _2031.x;\n                _7725.y = _2031.y;\n                _7725.z = _2031.z;\n                tx = _7725;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_1952 * tex_a) * _1985.w, 0.0f, 1.0f).xxx);\n        if (_1995.z > _1995.x)\n        {\n            float4 param_17 = _1995;\n            float2 param_18 = _1960;\n            float2 param_19 = _1794;\n            float2 param_20 = _1970;\n            float2 param_21 = _1980;\n            float4 _2075 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1804 > 1.5f)\n            {\n                float3 param_22 = _2075.xyz;\n                float3 _2085 = fa_dc_to_srgb(param_22);\n                _2079 = _2085;\n            }\n            else\n            {\n                _2079 = _2075.xyz;\n            }\n            float3 _2094 = (_2079 * 2.0f) - 1.0f.xxx;\n            float2 _2099 = _2094.xy * _1849.y;\n            float3 _2121 = (normalize(_1877) * _2099.x) + (normalize(_1884) * _2099.y);\n            float3 _2124 = normalize(normal);\n            normal = normalize(lerp(_2124, normalize((_2124 * max(_2094.z, 0.0500000007450580596923828125f)) + (_2121 - (_2124 * dot(_2124, _2121)))), clamp(_1952 * (_2005 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _6343 = ix < org.x;\n    bool _6352;\n    if (!_6343)\n    {\n        _6352 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _6352 = _6343;\n    }\n    bool _6360;\n    if (!_6352)\n    {\n        _6360 = iz < org.y;\n    }\n    else\n    {\n        _6360 = _6352;\n    }\n    bool _6369;\n    if (!_6360)\n    {\n        _6369 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _6369 = _6360;\n    }\n    if (_6369)\n    {\n        return 0.0f;\n    }\n    int _6379 = ((ix & 31) * 32) + (iz & 31);\n    int _6384 = base + (_6379 >> 2);\n    float4 _6395 = fa_light_tex.Load(int3(int2(_6384 & 1023, _6384 >> 10), 0));\n    int _6398 = _6379 & 3;\n    float _6402;\n    if (_6398 == 0)\n    {\n        _6402 = _6395.x;\n    }\n    else\n    {\n        float _6410;\n        if (_6398 == 1)\n        {\n            _6410 = _6395.y;\n        }\n        else\n        {\n            float _6418;\n            if (_6398 == 2)\n            {\n                _6418 = _6395.z;\n            }\n            else\n            {\n                _6418 = _6395.w;\n            }\n            _6410 = _6418;\n        }\n        _6402 = _6410;\n    }\n    return float(y < (_6402 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_484_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _6448 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _6453 = _6448.xz - 0.5f.xx;\n    float2 _6456 = floor(_6453);\n    float2 _6460 = _6453 - _6456;\n    int _6464 = int(_6456.x);\n    int _6468 = int(_6456.y);\n    int _6472 = int(_484_fa_weather3.x);\n    int2 _6480 = int2(int(_484_fa_weather3.y), int(_484_fa_weather3.z));\n    int param = _6464;\n    int param_1 = _6468;\n    float _6488 = _6448.y;\n    float param_2 = _6488;\n    int param_3 = _6472;\n    int2 param_4 = _6480;\n    int _6496 = _6464 + 1;\n    int param_5 = _6496;\n    int param_6 = _6468;\n    float param_7 = _6488;\n    int param_8 = _6472;\n    int2 param_9 = _6480;\n    int _6510 = _6468 + 1;\n    int param_10 = _6464;\n    int param_11 = _6510;\n    float param_12 = _6488;\n    int param_13 = _6472;\n    int2 param_14 = _6480;\n    int param_15 = _6496;\n    int param_16 = _6510;\n    float param_17 = _6488;\n    int param_18 = _6472;\n    int2 param_19 = _6480;\n    float _6540 = _6460.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _6540), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _6540), _6460.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _484_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _6130 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _6140 = _6130 + dot(_6130, _6130.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_6140.x + _6140.y) * _6140.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _6154 = floor(p);\n    float2 _6157 = frac(p);\n    float2 _6165 = (_6157 * _6157) * (3.0f.xx - (_6157 * 2.0f));\n    float2 _6170 = mod(_6154, period.xx);\n    float2 _6177 = mod(_6154 + 1.0f.xx, period.xx);\n    float2 param = _6170;\n    float2 param_1 = float2(_6177.x, _6170.y);\n    float _6189 = _6165.x;\n    float2 param_2 = float2(_6170.x, _6177.y);\n    float2 param_3 = _6177;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _6189), lerp(fa_hash21(param_2), fa_hash21(param_3), _6189), _6165.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _6232 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_6232 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _6240 = xz * 3.0f;\n    float2 _6246 = mod(floor(_6240), 3840.0f.xx);\n    float2 param = _6246 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _6264 = frac(_6240) - 0.5f.xx;\n    float2 param_1 = _6246 + 3.0f.xx;\n    float2 param_2 = _6246 + 29.0f.xx;\n    float2 _6282 = _6264 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _6246 + 17.0f.xx;\n    float _6294 = frac((_484_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _6297 = length(_6282);\n    float _6302 = _6297 - (_6294 * 0.3499999940395355224609375f);\n    return (_6282 / max(_6297, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_6302 * 70.0f) * (((1.0f - _6294) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_6302)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_6264.x), abs(_6264.y))))) * _6232);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _6556 = clamp(_484_fa_weather.x, 0.0f, 1.0f);\n    float wet = _6556;\n    float _6560 = clamp(_484_fa_weather.y, 0.0f, 1.0f);\n    float snow = _6560;\n    float _6564 = clamp(_484_fa_weather.w, 0.0f, 1.0f);\n    float pud = _6564;\n    if (((_6556 <= 0.0f) && (_6560 <= 0.0f)) && (_6564 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _6582 = 1.0f - fa_shelter(param);\n    float _6584 = wet;\n    float _6585 = _6584 * _6582;\n    wet = _6585;\n    float _6587 = snow;\n    float _6588 = _6587 * _6582;\n    snow = _6588;\n    float _6590 = pud;\n    float _6591 = _6590 * _6582;\n    pud = _6591;\n    if (((_6585 <= 0.0f) && (_6588 <= 0.0f)) && (_6591 <= 0.0f))\n    {\n        return;\n    }\n    float3 _6606 = s.normal;\n    float _6610 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_6606).y);\n    float _6613 = s.metallic;\n    float _6615 = 1.0f - clamp(_6613, 0.0f, 1.0f);\n    float _6619 = 1.0f - _6610;\n    float _6620 = wet * _6619;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _6620) * _6615));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _6620);\n    float _6643 = (0.300000011920928955078125f * _6620) * _6615;\n    if (_6643 > s.clearcoat)\n    {\n        s.clearcoat = _6643;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _6656;\n    if (pud > 0.0f)\n    {\n        _6656 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _6656 = 0.0f;\n    }\n    if (_6656 > 0.0f)\n    {\n        float2 _6674 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _6674 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_6674 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _6708 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _6656) * _6619;\n        if (_6708 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _6708.xxx);\n            float _6723 = clamp(_484_fa_weather2.x, 0.0f, 1.0f);\n            if (_6723 > 0.0f)\n            {\n                float2 param_5 = _6674;\n                float param_6 = _6723;\n                float param_7 = fa_footprint;\n                float2 _6735 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_6735.x, 0.0f, _6735.y) * _6708);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _6708));\n            s.metallic *= (1.0f - _6708);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _6708);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _6708);\n            s.clearcoat = max(s.clearcoat, _6708);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_484_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_6610 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _6619;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _6610);\n    s.clearcoat *= _6619;\n}\n\nfloat3 fa_param_color(float3 c)\n{\n    float3 _460 = max(c, 0.0f.xxx);\n    float3 _480 = lerp(pow((_460 + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), _460 * 0.077399380505084991455078125f.xxx, step(_460, 0.040449999272823333740234375f.xxx));\n    bool3 _494 = (_484_fa_retro.z > 0.5f).xxx;\n    return float3(_494.x ? _480.x : c.x, _494.y ? _480.y : c.y, _494.z ? _480.z : c.z);\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return _7908;\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_484_fa_cl_info.x) + int(_484_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_484_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5151;\n    if (fa_lm.z > 0.5f)\n    {\n        _5151 = 0.0f;\n    }\n    else\n    {\n        _5151 = 1.0f - clamp(_484_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _5162 = _5151 < 1.0f;\n    bool _5168;\n    if (_5162)\n    {\n        int param = li;\n        _5168 = fa_light_baked(param);\n    }\n    else\n    {\n        _5168 = _5162;\n    }\n    return _5168 ? _5151 : 1.0f;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _713 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _726 = (c - (ru * hx)) - p;\n        float3 _732 = ru * (2.0f * hx);\n        float _738 = max(dot(_732, _732), 9.9999999392252902907785028219223e-09f);\n        float _742 = dot(_726, _732);\n        float t = clamp((-_742) / _738, 0.0f, 1.0f);\n        if (_713)\n        {\n            float _757 = dot(r, _732);\n            float _763 = _738 - (_757 * _757);\n            if (abs(_763) > (9.9999997473787516355514526367188e-06f * _738))\n            {\n                t = clamp(((dot(r, _726) * _757) - _742) / _763, 0.0f, 1.0f);\n            }\n        }\n        return (p + _726) + (_732 * t);\n    }\n    float3 q = p;\n    float _795 = dot(r, axis);\n    bool _803;\n    if (_713)\n    {\n        _803 = abs(_795) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _803 = _713;\n    }\n    if (_803)\n    {\n        float _813 = dot(c - p, axis) / _795;\n        if (_813 > 0.0f)\n        {\n            q = p + (r * _813);\n        }\n    }\n    float3 _826 = q - c;\n    float2 xy = float2(dot(_826, ru), dot(_826, uu));\n    if (shape > 0.5f)\n    {\n        float _841 = length(xy);\n        if (_841 > hx)\n        {\n            xy *= (hx / _841);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _595_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _595_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _633 = dot(d, right);\n    float _637 = dot(d, up);\n    float _648;\n    if (((_633 * _633) + (_637 * _637)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _648 = atan2(_637, _633) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _648 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_648 - floor(_648)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _500 = abs(d);\n    float _502 = _500.x;\n    float _504 = _500.y;\n    bool _505 = _502 >= _504;\n    bool _513;\n    if (_505)\n    {\n        _513 = _502 >= _500.z;\n    }\n    else\n    {\n        _513 = _505;\n    }\n    int _514;\n    if (_513)\n    {\n        _514 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _528;\n        if (_504 >= _500.z)\n        {\n            _528 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _528 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _514 = _528;\n    }\n    return _514;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _879 = fa_light_base(param);\n    bool _883 = _484_fa_ambient.w > 4.5f;\n    int param_1 = _879;\n    float4 _887 = fa_light_texel(param_1);\n    int param_2 = _879 + 1;\n    float4 _892 = fa_light_texel(param_2);\n    float _895 = _892.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _905 = _883 && (_895 > 2.5f);\n    fa_light_is_area = _905;\n    bool _907 = _895 < 0.5f;\n    float3 l;\n    if (_907)\n    {\n        l = normalize(_887.xyz);\n        if (_883)\n        {\n            int param_3 = _879 + 6;\n            float4 _921 = fa_light_texel(param_3);\n            if (_921.z > 0.5f)\n            {\n                int param_4 = _879 + 4;\n                float4 _931 = fa_light_texel(param_4);\n                int param_5 = _879 + 5;\n                float4 _936 = fa_light_texel(param_5);\n                float2 param_6 = _921.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _931.xyz) * _931.w, (-dot(world_pos, _936.xyz)) * _936.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _966 = _887.xyz;\n        float3 _968 = _966 - world_pos;\n        float3 to_light = _968;\n        float _971 = length(_968);\n        float reach = _971;\n        bool front = true;\n        if (_905)\n        {\n            int param_8 = _879 + 7;\n            reach = max(_971 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _879 + 4;\n            float4 _995 = fa_light_texel(param_9);\n            int param_10 = _879 + 5;\n            float4 _1000 = fa_light_texel(param_10);\n            int param_11 = _879 + 6;\n            float4 _1005 = fa_light_texel(param_11);\n            float _1006 = _1005.w;\n            int param_12 = _879 + 2;\n            float3 _1013 = normalize(fa_light_texel(param_12).xyz);\n            bool _1015 = _1006 > 1.5f;\n            bool _1023;\n            if (!_1015)\n            {\n                _1023 = dot(_1013, to_light) < 0.0f;\n            }\n            else\n            {\n                _1023 = _1015;\n            }\n            front = _1023;\n            float3 r = 0.0f.xxx;\n            bool _1029 = _484_fa_stereo_px.x > 0.0f;\n            bool _1040;\n            if (_1029)\n            {\n                _1040 = gl_FragCoord.x >= _484_fa_stereo_px.x;\n            }\n            else\n            {\n                _1040 = _1029;\n            }\n            float4 _1041;\n            if (_1040)\n            {\n                _1041 = _484_fa_camera_pos_r;\n            }\n            else\n            {\n                _1041 = _484_fa_camera_pos;\n            }\n            float3 _1054 = _1041.xyz - world_pos;\n            bool _1058 = dot(n, n) > 0.5f;\n            bool _1066;\n            if (_1058)\n            {\n                _1066 = dot(_1054, _1054) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1066 = _1058;\n            }\n            if (_1066)\n            {\n                r = reflect(-normalize(_1054), normalize(n));\n            }\n            float3 param_13 = _966;\n            float3 param_14 = _1013;\n            float3 param_15 = _995.xyz;\n            float3 param_16 = _1000.xyz;\n            float param_17 = _995.w;\n            float param_18 = _1000.w;\n            float param_19 = _1006;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1102 = length(to_light);\n        dist = _1102;\n        l = to_light / max(_1102, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1116 = reach / max(_887.w, 0.001000000047497451305389404296875f);\n        float _1122 = clamp(1.0f - (_1116 * _1116), 0.0f, 1.0f);\n        float _1124;\n        if (front)\n        {\n            _1124 = _1122 * _1122;\n        }\n        else\n        {\n            _1124 = 0.0f;\n        }\n        atten = _1124;\n        bool _1135 = _895 < 2.5f;\n        if ((_895 > 1.5f) && _1135)\n        {\n            int param_22 = _879 + 2;\n            float4 _1143 = fa_light_texel(param_22);\n            float _1153 = _1143.w;\n            int param_23 = _879 + 3;\n            float4 _1158 = fa_light_texel(param_23);\n            float _1159 = _1158.x;\n            float cos_inner = _1159;\n            if (_1159 > 1.5f)\n            {\n                cos_inner = lerp(_1153, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1153, cos_inner, dot(-l, normalize(_1143.xyz)));\n        }\n        if (_883 && (_895 < 1.5f))\n        {\n            int param_24 = _879 + 6;\n            float4 _1183 = fa_light_texel(param_24);\n            if (_1183.z > 0.5f)\n            {\n                float3 _1191 = -to_light;\n                int param_25 = _879 + 4;\n                int param_26 = _879 + 5;\n                float3 _1205 = fa_light_texel(param_25).xyz;\n                float3 _1209 = fa_light_texel(param_26).xyz;\n                float3 _1218 = float3(dot(_1191, _1205), dot(_1191, _1209), dot(_1191, cross(_1205, _1209)));\n                float3 param_27 = _1218;\n                int _1222 = fa_cube_face(param_27);\n                int param_28 = _1222;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1249 = float2(dot(_1218, cross(param_29, param_30)), dot(_1218, param_30)) / max(dot(_1218, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1253 = _1222 / 3;\n                float2 param_31 = _1183.xy + (float2(float(_1222 - (_1253 * 3)), float(_1253)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1249.x), 0.5f - (0.5f * _1249.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _879 + 7;\n            float4 _1283 = fa_light_texel(param_33);\n            if (_1283.z > 0.5f)\n            {\n                int param_34 = _879 + 2;\n                int param_35 = _879 + 4;\n                int param_36 = _879 + 5;\n                float2 param_37 = _1283.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_883 && _1135)\n            {\n                int param_42 = _879 + 6;\n                float4 _1330 = fa_light_texel(param_42);\n                int param_43 = _879 + 7;\n                float4 _1335 = fa_light_texel(param_43);\n                bool _1338 = _1330.z > 0.5f;\n                bool _1345;\n                if (!_1338)\n                {\n                    _1345 = _1335.z > 0.5f;\n                }\n                else\n                {\n                    _1345 = _1338;\n                }\n                if (_1345)\n                {\n                    int param_44 = _879 + 2;\n                    float4 _1352 = fa_light_texel(param_44);\n                    float3 _1356 = normalize(_1352.xyz);\n                    int param_45 = _879 + 4;\n                    float4 _1361 = fa_light_texel(param_45);\n                    int param_46 = _879 + 5;\n                    float4 _1366 = fa_light_texel(param_46);\n                    if (_1338)\n                    {\n                        float3 _1374 = -to_light;\n                        float _1381 = _1352.w;\n                        float _1397 = 0.5f / max(dot(_1374, _1356) * (sqrt(max(1.0f - (_1381 * _1381), 0.0f)) / max(_1381, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1330.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1374, _1361.xyz) * _1397), 0.5f - (dot(_1374, _1366.xyz) * _1397));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1335.z > 0.5f)\n                    {\n                        float2 param_49 = _1335.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1356;\n                        float3 param_52 = _1361.xyz;\n                        float3 param_53 = _1366.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _7571 = _892.xyz * atten;\n    if (_883)\n    {\n        _7571 *= fa_light_tint;\n    }\n    int _1466;\n    if (_907)\n    {\n        _1466 = 0;\n    }\n    else\n    {\n        _1466 = ((_895 > 1.5f) && (_895 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _7582 = { l, _7571, atten, 1.0f, dist, _1466 };\n    return _7582;\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _5238 = n < 0;\n    bool _5245;\n    if (!_5238)\n    {\n        _5245 = n >= fa_light_count();\n    }\n    else\n    {\n        _5245 = _5238;\n    }\n    if (_5245)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _5253 = fa_cl_light(param);\n    int param_1 = _5253;\n    float _5257 = fa_baked_keep(param_1);\n    if (_5257 <= 0.0f)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _5253;\n    float3 param_3 = i.world_pos;\n    float3 param_4 = i.world_normal;\n    LightSample _5273 = fa_light_sample_n(param_2, param_3, param_4);\n    LightSample _7614 = { _5273.direction, _5273.color * _5257, _5273.attenuation * _5257, _5273.shadow, _5273._distance, _5273.type };\n    return _7614;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _4205 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _4208 = _4205.w > 0.5f;\n    bool _4218;\n    if (_4208)\n    {\n        _4218 = abs(d - _4205.x) <= tol;\n    }\n    else\n    {\n        _4218 = _4208;\n    }\n    if (_4218)\n    {\n        best = min(best, mod(floor(_4205.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2262 = fa_shadow_depth(param, param_1);\n    float _2266;\n    if (conv.x < 0.5f)\n    {\n        _2266 = _2262;\n    }\n    else\n    {\n        _2266 = (conv.y * conv.z) / (conv.z - (_2262 * (conv.z - conv.y)));\n    }\n    return _2266;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2164;\n    if (gl_FragCoord.x >= _484_fa_stereo_px.x)\n    {\n        _2164 = _484_fa_stereo_px.x;\n    }\n    else\n    {\n        _2164 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2164, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2312 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2318 = float2(cos(_2312), sin(_2312));\n    float2 dir = _2318;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2327;\n        if (k < 0.0f)\n        {\n            _2327 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2327 = k;\n        }\n        float _2350 = clamp((_2327 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2368 = sqrt((float(i) + 0.5f) * 0.0625f) * _2350;\n            float2 param_3 = uv + (dir * (_2215_fa_shadow_bias.zw * _2368));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2382 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2382 < (zr - (_2368 * plane)))\n            {\n                sum += _2382;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2410 = sum / cnt;\n        float _2420;\n        if (k < 0.0f)\n        {\n            _2420 = (-k) / max(_2410, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2420 = k;\n        }\n        fa_shadow_want = ((max(zr - _2410, 0.0f) * unit) * _2420) / texel_m;\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2318;\n    }\n    float lit = 0.0f;\n    int _2448 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2448; i_1++)\n    {\n        float _2467 = sqrt((float(i_1) + 0.5f) / float(_2448)) * radius;\n        float2 param_7 = uv + (dir * (_2215_fa_shadow_bias.zw * _2467));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2467 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2448);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3044 = _484_fa_pbr.z < 0.5f;\n    bool _3051;\n    if (!_3044)\n    {\n        _3051 = _2215_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3051 = _3044;\n    }\n    if (_3051)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2215_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3064 = fa_light_texel(param);\n    float _3065 = _3064.x;\n    if (_3065 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3074 = int(_3065 + 0.5f);\n    int param_1 = _3074;\n    float4 _3078 = fa_light_texel(param_1);\n    int param_2 = _3074 + 1;\n    float4 _3083 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3086 = _3078.y;\n    if (_3086 > 0.0f)\n    {\n        float _3103 = 1.0f - smoothstep(0.75f * _3086, _3086, length(world - _2215_fa_shadow_eye.xyz));\n        fade = _3103;\n        if (_3103 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_3078.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _3127 = (_3074 + 2) + (face * 6);\n    int param_4 = _3127;\n    int param_5 = _3127 + 1;\n    int param_6 = _3127 + 3;\n    float4 _3141 = fa_light_texel(param_6);\n    int param_7 = _3127 + 4;\n    float4 _3146 = fa_light_texel(param_7);\n    int param_8 = _3127 + 5;\n    float4 _3151 = fa_light_texel(param_8);\n    float _3163 = _3151.x * max(dot(_3141, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _3168 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3191 = clamp(dot(n, _3141.xyz), -1.0f, 1.0f);\n    float _3210 = min(sqrt(1.0f - (_3191 * _3191)) / max(abs(dot(n, world - lpos)) / max(dot(_3141, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _3213 = _3083.y;\n    float _3215;\n    if (_3213 > 0.0f)\n    {\n        _3215 = _3213;\n    }\n    else\n    {\n        _3215 = 1.5f * _3163;\n    }\n    float4 _3235 = float4(world + (n * (_3215 * sqrt(1.0f - (_3168 * _3168)))), 1.0f);\n    float _3239 = dot(_3141, _3235);\n    float _3242 = _3151.y;\n    if (_3239 < _3242)\n    {\n        return 1.0f;\n    }\n    float2 _3257 = float2(dot(fa_light_texel(param_4), _3235), dot(fa_light_texel(param_5), _3235)) / _3239.xx;\n    float _3259 = _3257.x;\n    bool _3262 = _3259 < _3146.x;\n    bool _3271;\n    if (!_3262)\n    {\n        _3271 = _3259 > _3146.z;\n    }\n    else\n    {\n        _3271 = _3262;\n    }\n    bool _3280;\n    if (!_3271)\n    {\n        _3280 = _3257.y < _3146.y;\n    }\n    else\n    {\n        _3280 = _3271;\n    }\n    bool _3289;\n    if (!_3280)\n    {\n        _3289 = _3257.y > _3146.w;\n    }\n    else\n    {\n        _3289 = _3280;\n    }\n    if (_3289)\n    {\n        return 1.0f;\n    }\n    float _3295 = _3083.x;\n    float _3297;\n    if (_3295 > 0.0f)\n    {\n        _3297 = _3295;\n    }\n    else\n    {\n        _3297 = 1.5f * _3163;\n    }\n    float2 param_9 = _3257;\n    float4 param_10 = _3146;\n    float param_11 = _3239 - (_3297 * (1.0f + (0.5f * _3210)));\n    float param_12 = _3163;\n    float param_13 = 1.0f;\n    float param_14 = _3151.z * 0.25f;\n    float param_15 = (_3163 * min(_3210, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _3242, _3151.z);\n    int param_17 = int(_3078.z + 0.5f);\n    float param_18 = _3078.w;\n    float _3348 = fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n    return lerp(1.0f, _3348, fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _4238 = _484_fa_ct_b.w > 0.5f;\n    bool _4244;\n    if (_4238)\n    {\n        _4244 = _484_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4244 = _4238;\n    }\n    bool _4250;\n    if (_4244)\n    {\n        _4250 = _2215_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _4250 = _4244;\n    }\n    if (_4250)\n    {\n        int param = (int(_2215_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _4262 = fa_light_texel(param);\n        float _4263 = _4262.z;\n        if (_4263 > 0.5f)\n        {\n            traced = true;\n            float _4276 = dot(_484_fa_ct_fwd.xyz, world) + _484_fa_ct_fwd.w;\n            float _4282 = ((0.00200000009499490261077880859375f * _4276) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _4288 = float4(world, 1.0f);\n            float _4293 = dot(_484_fa_ct_vpw, _4288);\n            if (_4293 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _4310 = float2(dot(_484_fa_ct_vpx, _4288), dot(_484_fa_ct_vpy, _4288)) / _4293.xx;\n                float _4315 = (_4310.x * 0.5f) + 0.5f;\n                float _4319;\n                if (_484_fa_ct_a.y > 0.5f)\n                {\n                    _4319 = (_4310.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _4319 = 0.5f - (_4310.y * 0.5f);\n                }\n                bool _4335 = _4315 >= 0.0f;\n                bool _4341;\n                if (_4335)\n                {\n                    _4341 = _4315 < 1.0f;\n                }\n                else\n                {\n                    _4341 = _4335;\n                }\n                bool _4347;\n                if (_4341)\n                {\n                    _4347 = _4319 >= 0.0f;\n                }\n                else\n                {\n                    _4347 = _4341;\n                }\n                bool _4353;\n                if (_4347)\n                {\n                    _4353 = _4319 < 1.0f;\n                }\n                else\n                {\n                    _4353 = _4347;\n                }\n                if (_4353)\n                {\n                    int2 _4360 = int2(_484_fa_ct_a.zw);\n                    int2 _4371 = clamp(int2(float2(_4315, _4319) * _484_fa_ct_a.zw), int2(0, 0), _4360 - int2(1, 1));\n                    float _4375;\n                    if (_4263 < 1.5f)\n                    {\n                        _4375 = 1.0f;\n                    }\n                    else\n                    {\n                        _4375 = (_4263 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _4390 = fa_screen_tex.Load(int3(_4371, 0));\n                    bool _4393 = _4390.w > 0.5f;\n                    bool _4403;\n                    if (_4393)\n                    {\n                        _4403 = abs(_4276 - _4390.x) <= _4282;\n                    }\n                    else\n                    {\n                        _4403 = _4393;\n                    }\n                    if (_4403)\n                    {\n                        best = mod(floor(_4390.z / _4375), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _4371 + int2(-1, -1);\n                        int2 param_2 = _4360;\n                        float param_3 = _4276;\n                        float param_4 = _4282;\n                        float param_5 = _4375;\n                        float param_6 = best;\n                        float _4428 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _4428;\n                        int2 param_7 = _4371 + int2(0, -1);\n                        int2 param_8 = _4360;\n                        float param_9 = _4276;\n                        float param_10 = _4282;\n                        float param_11 = _4375;\n                        float param_12 = _4428;\n                        float _4443 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _4443;\n                        int2 param_13 = _4371 + int2(1, -1);\n                        int2 param_14 = _4360;\n                        float param_15 = _4276;\n                        float param_16 = _4282;\n                        float param_17 = _4375;\n                        float param_18 = _4443;\n                        float _4458 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _4458;\n                        int2 param_19 = _4371 + int2(-1, 0);\n                        int2 param_20 = _4360;\n                        float param_21 = _4276;\n                        float param_22 = _4282;\n                        float param_23 = _4375;\n                        float param_24 = _4458;\n                        float _4473 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _4473;\n                        int2 param_25 = _4371 + int2(1, 0);\n                        int2 param_26 = _4360;\n                        float param_27 = _4276;\n                        float param_28 = _4282;\n                        float param_29 = _4375;\n                        float param_30 = _4473;\n                        float _4488 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _4488;\n                        int2 param_31 = _4371 + int2(-1, 1);\n                        int2 param_32 = _4360;\n                        float param_33 = _4276;\n                        float param_34 = _4282;\n                        float param_35 = _4375;\n                        float param_36 = _4488;\n                        float _4503 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _4503;\n                        int2 param_37 = _4371 + int2(0, 1);\n                        int2 param_38 = _4360;\n                        float param_39 = _4276;\n                        float param_40 = _4282;\n                        float param_41 = _4375;\n                        float param_42 = _4503;\n                        float _4518 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _4518;\n                        int2 param_43 = _4371 + int2(1, 1);\n                        int2 param_44 = _4360;\n                        float param_45 = _4276;\n                        float param_46 = _4282;\n                        float param_47 = _4375;\n                        float param_48 = _4518;\n                        float _4533 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _4533;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _4536 = !traced;\n    bool _4543;\n    if (!_4536)\n    {\n        _4543 = _484_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4543 = _4536;\n    }\n    if (_4543)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _4556 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _4556;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2203;\n    if (i == 0)\n    {\n        _2203 = _2215_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2221;\n        if (i == 1)\n        {\n            _2221 = _2215_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2229;\n            if (i == 2)\n            {\n                _2229 = _2215_fa_shadow_split.z;\n            }\n            else\n            {\n                _2229 = _2215_fa_shadow_split.w;\n            }\n            _2221 = _2229;\n        }\n        _2203 = _2221;\n    }\n    return _2203;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2513 = max(_2215_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2518 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2524 = sqrt(1.0f - (_2518 * _2518));\n    float _2532 = min(_2524 / max(_2518, 0.20000000298023223876953125f), 4.0f);\n    float _2537;\n    if (_2215_fa_shadow_bias.y > 0.0f)\n    {\n        _2537 = _2215_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2537 = 1.5f * _2215_fa_shadow_info[ci].x;\n    }\n    float4 _2562 = mul(float4(world + (n * (_2537 * _2524)), 1.0f), _2215_fa_shadow_mat[ci]);\n    rect = _2215_fa_shadow_rect[ci];\n    uv = _2562.xy;\n    z = 0.0f.xxxx;\n    float _2570 = _2562.x;\n    bool _2573 = _2570 < rect.x;\n    bool _2582;\n    if (!_2573)\n    {\n        _2582 = _2570 > rect.z;\n    }\n    else\n    {\n        _2582 = _2573;\n    }\n    bool _2591;\n    if (!_2582)\n    {\n        _2591 = _2562.y < rect.y;\n    }\n    else\n    {\n        _2591 = _2582;\n    }\n    bool _2600;\n    if (!_2591)\n    {\n        _2600 = _2562.y > rect.w;\n    }\n    else\n    {\n        _2600 = _2591;\n    }\n    bool _2607;\n    if (!_2600)\n    {\n        _2607 = _2562.z > 1.0f;\n    }\n    else\n    {\n        _2607 = _2600;\n    }\n    if (_2607)\n    {\n        return false;\n    }\n    float _2616;\n    if (_2215_fa_shadow_bias.x > 0.0f)\n    {\n        _2616 = _2215_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2616 = 1.5f * _2215_fa_shadow_info[ci].x;\n    }\n    z = float4(_2562.z - ((_2616 * (1.0f + (0.5f * _2532))) / _2513), _2215_fa_shadow_info[ci].x, _2513, ((_2215_fa_shadow_info[ci].x * min(_2532, 3.0f)) * 0.5f) / _2513);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2215_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2666 = fa_vsm_texel(param);\n    int _2669 = entry & 3;\n    float _2672;\n    if (_2669 == 0)\n    {\n        _2672 = _2666.x;\n    }\n    else\n    {\n        float _2680;\n        if (_2669 == 1)\n        {\n            _2680 = _2666.y;\n        }\n        else\n        {\n            float _2688;\n            if (_2669 == 2)\n            {\n                _2688 = _2666.z;\n            }\n            else\n            {\n                _2688 = _2666.w;\n            }\n            _2680 = _2688;\n        }\n        _2672 = _2680;\n    }\n    return _2672;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2715 = 0.125f * exp2(float(level));\n    float _2721 = exp2(float(got - level));\n    float _2744 = _2715 * _2721;\n    return float4(_2215_fa_vsm_win[got].xy + (floor((page + floor(((_2215_fa_vsm_win[level].xy - _2215_fa_vsm_win[got].xy) / _2715.xx) + 0.5f.xx)) / _2721.xx) * _2744), _2744, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2763 = 0.125f * exp2(float(level));\n    float2 _2772 = floor((at - _2215_fa_vsm_win[level].xy) / _2763.xx);\n    float _2774 = _2772.x;\n    bool _2775 = _2774 < 0.0f;\n    bool _2782;\n    if (!_2775)\n    {\n        _2782 = _2772.y < 0.0f;\n    }\n    else\n    {\n        _2782 = _2775;\n    }\n    bool _2789;\n    if (!_2782)\n    {\n        _2789 = _2774 >= 64.0f;\n    }\n    else\n    {\n        _2789 = _2782;\n    }\n    bool _2796;\n    if (!_2789)\n    {\n        _2796 = _2772.y >= 64.0f;\n    }\n    else\n    {\n        _2796 = _2789;\n    }\n    if (_2796)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _2812 = (int2(_2215_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2772)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_2812.y * 64) + _2812.x;\n    float _2824 = fa_vsm_entry(param, param_1);\n    if (_2824 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _2836 = (int(_2824 + 0.5f) >> 14) & 15;\n    if (_2836 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2836;\n        float2 param_4 = _2772;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2824);\n    }\n    return float4(_2215_fa_vsm_win[level].xy + (_2772 * _2763), _2763, _2824);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _2873 = int(found.w + 0.5f);\n    int _2881 = (_2873 & 16383) - 1;\n    int _2887 = int(_2215_fa_vsm_az.w + 0.5f);\n    float _2891 = found.z * 0.0078125f;\n    float _2896;\n    if (_2215_fa_shadow_bias.y > 0.0f)\n    {\n        _2896 = _2215_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2896 = found.z * 0.01171875f;\n    }\n    float _2909 = _2896 * b.z;\n    int _2935 = _2881 / _2887;\n    float2 _2951 = (float2(float(_2881 - (_2935 * _2887)), float(_2935)) * 136.0f) + float2(4.0f, 4.0f + _2215_fa_vsm_atlas.w);\n    uv = (_2951 + clamp((((a.xy + (a.zw * _2909)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2215_fa_vsm_atlas.xy;\n    rect = float4((_2951 - 3.5f.xx) / _2215_fa_vsm_atlas.xy, (_2951 + 131.5f.xx) / _2215_fa_vsm_atlas.xy);\n    float _2983 = max(_2215_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _2988;\n    if (_2215_fa_shadow_bias.x > 0.0f)\n    {\n        _2988 = _2215_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2988 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _2909)) - _2215_fa_vsm_ax.w) * _2215_fa_vsm_ay.w, 0.0f, 1.0f) - ((_2988 * (1.0f + (0.5f * b.w))) / _2983), _2891, _2983, ((_2891 * min(b.w, 3.0f)) * 0.5f) / _2983);\n    fa_vsm_fresh = float(_2873 >> 18);\n    return (_2873 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_484_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3364 = int(_2215_fa_shadow_cfg.x + 0.5f);\n    if (_3364 < 1)\n    {\n        return 1.0f;\n    }\n    bool _3373 = _2215_fa_shadow_lcfg.y > 0.5f;\n    float _3383 = dot(world - _2215_fa_shadow_eye.xyz, _2215_fa_shadow_fwd.xyz);\n    float _3386;\n    if (_3373)\n    {\n        _3386 = _2215_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _3364 - 1;\n        _3386 = fa_shadow_split_at(param);\n    }\n    if (_3383 > _3386)\n    {\n        return 1.0f;\n    }\n    int _3408 = int(_2215_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_3373)\n    {\n        int _3426 = int(_2215_fa_vsm_sel.w + 0.5f);\n        float _3441 = log2(max(((_2215_fa_vsm_sel.x * _3383) + _2215_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2215_fa_vsm_sel.z;\n        int _3446 = clamp(int(floor(_3441)), 0, _3426);\n        own = _3446;\n        if (((_2215_fa_shadow_cfg.y > 0.0f) && (_3441 > 0.0f)) && (_3446 < _3426))\n        {\n            t = clamp((frac(_3441) - (1.0f - _2215_fa_shadow_cfg.y)) / _2215_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _3471 = (_3408 == 2) && (own < _3426);\n        wide = _3471;\n        int _3473;\n        if (_3471)\n        {\n            _3473 = min((own + 2), _3426);\n        }\n        else\n        {\n            _3473 = own;\n        }\n        m = _3473;\n        end = _3426 + 1;\n        tries = _3426 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _3489 = _3364 > 1;\n        bool _3496;\n        if (_3489)\n        {\n            _3496 = _3383 > _2215_fa_shadow_split.x;\n        }\n        else\n        {\n            _3496 = _3489;\n        }\n        if (_3496)\n        {\n            m = 1;\n        }\n        bool _3500 = _3364 > 2;\n        bool _3507;\n        if (_3500)\n        {\n            _3507 = _3383 > _2215_fa_shadow_split.y;\n        }\n        else\n        {\n            _3507 = _3500;\n        }\n        if (_3507)\n        {\n            m = 2;\n        }\n        bool _3511 = _3364 > 3;\n        bool _3518;\n        if (_3511)\n        {\n            _3518 = _3383 > _2215_fa_shadow_split.z;\n        }\n        else\n        {\n            _3518 = _3511;\n        }\n        if (_3518)\n        {\n            m = 3;\n        }\n        int _3522 = min(_3364, 4);\n        end = _3522;\n        tries = _3522;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_3373)\n    {\n        pa = float4(dot(world, _2215_fa_vsm_ax.xyz), dot(world, _2215_fa_vsm_ay.xyz), dot(n, _2215_fa_vsm_ax.xyz), dot(n, _2215_fa_vsm_ay.xyz));\n        float _3558 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _3564 = sqrt(1.0f - (_3558 * _3558));\n        pb = float4(dot(world, _2215_fa_vsm_az.xyz), dot(n, _2215_fa_vsm_az.xyz), _3564, min(_3564 / max(_3558, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    int _3727;\n    float _3755;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_3373)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _3612 = fa_vsm_page_at(param_1, param_2);\n            float _3614 = _3612.w;\n            bool _3615 = _3614 >= 0.0f;\n            has = _3615;\n            none = (_3614 > (-1.5f)) && (!_3615);\n            if (_3615)\n            {\n                float4 param_3 = _3612;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _3635 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _3635;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _3651 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _3651;\n        }\n        float v = -1.0f;\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _3408;\n            float param_25 = _2215_fa_shadow_cfg.w;\n            float _3685 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25);\n            v = _3685;\n        }\n        if (wide)\n        {\n            wide = false;\n            bool _3694 = (v >= 0.0f) && (v < 1.0f);\n            bool _3705;\n            if (_3694)\n            {\n                _3705 = (fa_shadow_want * exp2(float(m - own))) > 3.5f;\n            }\n            else\n            {\n                _3705 = _3694;\n            }\n            if (!_3705)\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _3727 = end;\n            }\n            else\n            {\n                _3727 = m + 1;\n            }\n            m = _3727;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_3373)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2215_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_26 = m - 1;\n                    _3755 = fa_shadow_split_at(param_26);\n                }\n                else\n                {\n                    _3755 = _2215_fa_shadow_fwd.w;\n                }\n                int param_27 = m;\n                float _3774 = _2215_fa_shadow_cfg.y * max(fa_shadow_split_at(param_27) - _3755, 9.9999997473787516355514526367188e-05f);\n                int param_28 = m;\n                t = clamp((_3383 - (fa_shadow_split_at(param_28) - _3774)) / _3774, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_3373)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_3373)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _3823 = max(_2215_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2215_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_3383 - (_2215_fa_shadow_split.x - _3823)) / _3823, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _3844;\n        if ((found + 1) < _3364)\n        {\n            _3844 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3844 = 1.0f;\n        }\n        s = lerp(s, _3844, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4012 = _484_fa_ct_b.y > 0.5f;\n    bool _4018;\n    if (_4012)\n    {\n        _4018 = _484_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4018 = _4012;\n    }\n    if (_4018)\n    {\n        float _4032 = dot(_484_fa_ct_fwd.xyz, fa_world_pos) + _484_fa_ct_fwd.w;\n        float4 _4040 = float4(fa_world_pos, 1.0f);\n        float _4046 = dot(_484_fa_ct_vpw, _4040);\n        if (_4046 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4065 = float2(dot(_484_fa_ct_vpx, _4040), dot(_484_fa_ct_vpy, _4040)) / _4046.xx;\n            float _4070 = (_4065.x * 0.5f) + 0.5f;\n            float _4074;\n            if (_484_fa_ct_a.y > 0.5f)\n            {\n                _4074 = (_4065.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4074 = 0.5f - (_4065.y * 0.5f);\n            }\n            bool _4090 = _4070 >= 0.0f;\n            bool _4096;\n            if (_4090)\n            {\n                _4096 = _4070 < 1.0f;\n            }\n            else\n            {\n                _4096 = _4090;\n            }\n            bool _4102;\n            if (_4096)\n            {\n                _4102 = _4074 >= 0.0f;\n            }\n            else\n            {\n                _4102 = _4096;\n            }\n            bool _4108;\n            if (_4102)\n            {\n                _4108 = _4074 < 1.0f;\n            }\n            else\n            {\n                _4108 = _4102;\n            }\n            if (_4108)\n            {\n                float4 _4133 = fa_screen_tex.Load(int3(clamp(int2(float2(_4070, _4074) * _484_fa_ct_a.zw), int2(0, 0), int2(_484_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _4136 = _4133.w > 0.5f;\n                bool _4152;\n                if (_4136)\n                {\n                    _4152 = abs(_4032 - _4133.x) <= (((0.00200000009499490261077880859375f * _4032) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4152 = _4136;\n                }\n                if (_4152)\n                {\n                    rt_hit = true;\n                    rt_vis = _4133.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _4159 = !rt_hit;\n    bool _4166;\n    if (!_4159)\n    {\n        _4166 = _484_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4166 = _4159;\n    }\n    if (_4166)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _4175 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4175;\n    }\n    if (rt_hit)\n    {\n        float _4182;\n        if (_484_fa_ct_b.z > 0.5f)\n        {\n            _4182 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4182 = rt_vis;\n        }\n        return _4182;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _4877 = _484_fa_ct_a.x < 0.5f;\n    bool _4884;\n    if (!_4877)\n    {\n        _4884 = _2215_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _4884 = _4877;\n    }\n    if (_4884)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2215_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _4897 = fa_light_texel(param);\n    float _4898 = _4897.y;\n    float len = _4898;\n    if (_4898 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _4908 = _484_fa_stereo_px.x > 0.0f;\n    bool _4916;\n    if (_4908)\n    {\n        _4916 = gl_FragCoord.x >= _484_fa_stereo_px.x;\n    }\n    else\n    {\n        _4916 = _4908;\n    }\n    float4 _4917;\n    if (_4916)\n    {\n        _4917 = _484_fa_camera_pos_r;\n    }\n    else\n    {\n        _4917 = _484_fa_camera_pos;\n    }\n    float _4928 = length(world - _4917.xyz);\n    float _4937 = 1.0f - smoothstep(0.5f * _484_fa_ct_b.x, _484_fa_ct_b.x, _4928);\n    if (_4937 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _4943 = len;\n    float _4946 = min(_4943, 0.89999997615814208984375f * dist);\n    len = _4946;\n    float _4952 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _4928);\n    float _4957 = _4952 + (0.5f * _4946);\n    float3 _4963 = world + (gn * _4952);\n    float _4965 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _5026;\n    for (int k = 0; k < 12; k++)\n    {\n        float _4980 = (float(k) + _4965) * 0.083333335816860198974609375f;\n        float3 _4988 = _4963 + (l * (_4980 * len));\n        float4 _4994 = float4(_4988, 1.0f);\n        float _4999 = dot(_484_fa_ct_vpw, _4994);\n        if (_4999 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _5017 = float2(dot(_484_fa_ct_vpx, _4994), dot(_484_fa_ct_vpy, _4994)) / _4999.xx;\n        float _5021 = _5017.x * 0.5f;\n        float _5022 = _5021 + 0.5f;\n        if (_484_fa_ct_a.y > 0.5f)\n        {\n            _5026 = (_5017.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _5026 = 0.5f - (_5017.y * 0.5f);\n        }\n        bool _5042 = _5022 < 0.0f;\n        bool _5049;\n        if (!_5042)\n        {\n            _5049 = _5022 >= 1.0f;\n        }\n        else\n        {\n            _5049 = _5042;\n        }\n        bool _5056;\n        if (!_5049)\n        {\n            _5056 = _5026 < 0.0f;\n        }\n        else\n        {\n            _5056 = _5049;\n        }\n        bool _5063;\n        if (!_5056)\n        {\n            _5063 = _5026 >= 1.0f;\n        }\n        else\n        {\n            _5063 = _5056;\n        }\n        if (_5063)\n        {\n            break;\n        }\n        float4 _5087 = fa_screen_tex.Load(int3(clamp(int2(float2(_5022, _5026) * _484_fa_ct_a.zw), int2(0, 0), int2(_484_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_5087.w < 0.5f)\n        {\n            continue;\n        }\n        float _5105 = (dot(_484_fa_ct_fwd.xyz, _4988) + _484_fa_ct_fwd.w) - _5087.x;\n        if ((_5105 > _4952) && (_5105 < _4957))\n        {\n            occ = max(occ, (1.0f - (_4980 * _4980)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_5022, 0.5f - _5021), min(_5026, 1.0f - _5026))));\n        }\n    }\n    return 1.0f - (occ * _4937);\n}\n\nfloat fa_light_shadow(int n, SurfaceInput i)\n{\n    bool _5288 = n < 0;\n    bool _5295;\n    if (!_5288)\n    {\n        _5295 = n >= fa_light_count();\n    }\n    else\n    {\n        _5295 = _5288;\n    }\n    if (_5295)\n    {\n        return 1.0f;\n    }\n    int param = n;\n    int _5302 = fa_cl_light(param);\n    float dist = 1000000000.0f;\n    float sh = 1.0f;\n    float3 l;\n    if ((n == 0) && (fa_cl_ndir >= 1))\n    {\n        int param_1 = 0;\n        float3 _5317 = normalize(fa_light_texel(param_1).xyz);\n        l = _5317;\n        float3 param_2 = i.world_normal;\n        float3 param_3 = _5317;\n        float _5323 = fa_shadow_factor(param_2, param_3);\n        sh = _5323;\n    }\n    else\n    {\n        if (_5302 < fa_cl_ndir)\n        {\n            int param_4 = _5302;\n            int param_5 = fa_light_base(param_4);\n            l = normalize(fa_light_texel(param_5).xyz);\n        }\n        else\n        {\n            int param_6 = _5302;\n            int param_7 = fa_light_base(param_6);\n            float3 _5344 = fa_light_texel(param_7).xyz;\n            float3 _5349 = _5344 - i.world_pos;\n            float _5351 = length(_5349);\n            dist = _5351;\n            float3 _5356 = _5349 / max(_5351, 9.9999997473787516355514526367188e-05f).xxx;\n            l = _5356;\n            int param_8 = _5302;\n            float3 param_9 = _5344;\n            float3 param_10 = i.world_pos;\n            float3 param_11 = i.world_normal;\n            float3 param_12 = _5356;\n            float _5369 = fa_shadow_local_rt(param_8, param_9, param_10, param_11, param_12);\n            sh = _5369;\n        }\n    }\n    if (_484_fa_ct_a.x > 0.5f)\n    {\n        int param_13 = _5302;\n        float3 param_14 = i.world_pos;\n        float3 param_15 = i.world_normal;\n        float3 param_16 = l;\n        float param_17 = dist;\n        sh *= fa_contact_shadow(param_13, param_14, param_15, param_16, param_17);\n    }\n    return sh;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4670_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4670_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_484_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4662 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4662;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_484_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _4727 = (1.0f - _484_fa_rpa_tile.w) - _484_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _4732 = _484_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_4727 > 0.0005000000237487256526947021484375f)\n    {\n        if (_4732)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _484_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4727;\n            }\n        }\n        else\n        {\n            amb = _484_fa_ambient.xyz * _4727;\n        }\n    }\n    bool _4783 = _484_fa_rpa_tile.w > 0.0f;\n    if (_4783)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _484_fa_rpa_tile.xy;\n            float param_4 = _484_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _484_fa_rpa_tile.w);\n        }\n    }\n    bool _4814 = _484_fa_rpb_tile.w > 0.0f;\n    if (_4814)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _484_fa_rpb_tile.xy;\n            float param_7 = _484_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _484_fa_rpb_tile.w);\n        }\n    }\n    if ((_4732 || _4783) || _4814)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 lighting(SurfaceInput i, Surface s)\n{\n    float3 _5462 = normalize(s.normal);\n    float3 param = _5469_shadeColor.xyz;\n    float3 _5476 = toonShade;\n    float3 _5483 = (fa_param_color(param) * _5476) * lerp(1.0f.xxx, s.albedo, _5469_shadeFromBase.xxx);\n    float _5488 = clamp(_5469_shadingToony, 0.0f, 0.999000012874603271484375f);\n    float3 lit = 0.0f.xxx;\n    float3 direct = 0.0f.xxx;\n    int _5492 = fa_light_count();\n    float3 _5544;\n    for (int k = 0; k < _5492; k++)\n    {\n        int param_1 = k;\n        SurfaceInput param_2 = i;\n        LightSample _5507 = fa_light_unshadowed(param_1, param_2);\n        float _5523 = clamp((((dot(_5462, _5507.direction) + _5469_shadingShift) + 1.0f) - _5488) / (2.0f - (2.0f * _5488)), 0.0f, 1.0f);\n        float band = _5523;\n        if (_5523 > 0.0f)\n        {\n            int param_3 = k;\n            SurfaceInput param_4 = i;\n            float _5532 = fa_light_shadow(param_3, param_4);\n            band *= _5532;\n        }\n        direct += (_5507.color * band);\n        if (_5507.type == 0)\n        {\n            _5544 = lerp(_5483, s.albedo, band.xxx);\n        }\n        else\n        {\n            _5544 = s.albedo * band;\n        }\n        lit += (_5544 * _5507.color);\n    }\n    float3 param_5 = _5462;\n    float3 param_6 = float3(0.0f, 1.0f, 0.0f);\n    float3 param_7 = float3(0.0f, -1.0f, 0.0f);\n    float3 _5584 = lerp(fa_ambient_light(param_5), (fa_ambient_light(param_6) + fa_ambient_light(param_7)) * 0.5f, _5469_ambientFlat.xxx) * s.occlusion;\n    float3 param_8 = _5469_matcapColor.xyz;\n    float3 param_9 = _5469_rimColor.xyz;\n    return (lit + (_5584 * s.albedo)) + (((fa_param_color(param_8) * toonMatcap) + (fa_param_color(param_9) * pow(clamp((1.0f - dot(_5462, i.view_dir)) + _5469_rimLift, 0.0f, 1.0f), max(_5469_rimPower, 0.001000000047497451305389404296875f)))) * (toonRim * lerp(1.0f.xxx, direct + _5584, _5469_rimLighting.xxx)));\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2215_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if (_2215_fa_shadow_lcfg.y > 0.5f)\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _3885 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _3888;\n            if (_3885 == 0)\n            {\n                _3888 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _3896;\n                if (_3885 == 1)\n                {\n                    _3896 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _3904;\n                    if (_3885 == 2)\n                    {\n                        _3904 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _3912;\n                        if (_3885 == 3)\n                        {\n                            _3912 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _3921 = (_3885 == 4).xxx;\n                            _3912 = float3(_3921.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _3921.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _3921.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _3904 = _3912;\n                    }\n                    _3896 = _3904;\n                }\n                _3888 = _3896;\n            }\n            paint = lerp(_3888, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _3943 = int(_2215_fa_shadow_cfg.x + 0.5f);\n    float _3953 = dot(world - _2215_fa_shadow_eye.xyz, _2215_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3956 = _3943 > 0;\n    bool _3965;\n    if (_3956)\n    {\n        int param = _3943 - 1;\n        _3965 = _3953 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3965 = _3956;\n    }\n    if (_3965)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3969 = _3943 > 1;\n        bool _3976;\n        if (_3969)\n        {\n            _3976 = _3953 > _2215_fa_shadow_split.x;\n        }\n        else\n        {\n            _3976 = _3969;\n        }\n        if (_3976)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3980 = _3943 > 2;\n        bool _3987;\n        if (_3980)\n        {\n            _3987 = _3953 > _2215_fa_shadow_split.y;\n        }\n        else\n        {\n            _3987 = _3980;\n        }\n        if (_3987)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3991 = _3943 > 3;\n        bool _3998;\n        if (_3991)\n        {\n            _3998 = _3953 > _2215_fa_shadow_split.z;\n        }\n        else\n        {\n            _3998 = _3991;\n        }\n        if (_3998)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _5703 = int2(frag) & int2(3, 3);\n    int _5706 = _5703.x;\n    int _5709 = _5703.y;\n    int _5710 = _5709 & 1;\n    int _5723 = _5709 >> 1;\n    return (float((4 * ((2 * ((_5706 & 1) ^ _5710)) + _5710)) + ((2 * ((_5706 >> 1) ^ _5723)) + _5723)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _5745 = _484_fa_retro.z > 0.5f;\n    if (_5745)\n    {\n        float3 param = c;\n        float3 _5750 = fa_linear_to_srgb(param);\n        c = _5750;\n    }\n    float _5755 = exp2(_484_fa_retro.x) - 1.0f;\n    float _5760;\n    if (_484_fa_retro.y > 0.5f)\n    {\n        float _5770;\n        if (gl_FragCoord.x >= _484_fa_stereo_px.x)\n        {\n            _5770 = _484_fa_stereo_px.x;\n        }\n        else\n        {\n            _5770 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_5770, 0.0f);\n        _5760 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _5760 = 0.5f;\n    }\n    c = floor((c * _5755) + _5760.xxx) / _5755.xxx;\n    if (_5745)\n    {\n        float3 param_2 = c;\n        float3 _5800 = fa_srgb_to_linear(param_2);\n        c = _5800;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _7354 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _7354 = -_7354;\n    }\n    float2 param = fa_uv;\n    float2 _6841 = fa_retro_uv(param);\n    float4 _7357 = fa_vertex_color;\n    bool _6850 = fa_vertex_color.w < (-0.5f);\n    if (_6850)\n    {\n        _7357 = 1.0f.xxxx;\n    }\n    bool _6858 = _484_fa_stereo_px.x > 0.0f;\n    bool _6866;\n    if (_6858)\n    {\n        _6866 = gl_FragCoord.x >= _484_fa_stereo_px.x;\n    }\n    else\n    {\n        _6866 = _6858;\n    }\n    float4 _6867;\n    if (_6866)\n    {\n        _6867 = _484_fa_camera_pos_r;\n    }\n    else\n    {\n        _6867 = _484_fa_camera_pos;\n    }\n    float3 _6879 = normalize(_6867.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _7367 = { fa_world_pos, _7354, fa_world_tangent, _6841, _7357, _6879, gl_FrontFacing };\n    SurfaceInput param_2 = _7367;\n    Surface _6887 = fa_standard_surface(param_2);\n    float3 _7385 = _6887.albedo;\n    float _7386 = _6887.alpha;\n    float3 _7387 = _6887.normal;\n    float _7388 = _6887.metallic;\n    float _7389 = _6887.roughness;\n    float _7390 = _6887.occlusion;\n    float3 _7391 = _6887.emission;\n    float _7392 = _6887.clearcoat;\n    float _7393 = _6887.clearcoat_roughness;\n    float3 _7394 = _6887.sheen_color;\n    float _7395 = _6887.sheen_roughness;\n    float _7396 = _6887.anisotropy;\n    float _7397 = _6887.anisotropy_rotation;\n    float _7398 = _6887.specular;\n    float _7399 = _6887.ior;\n    float3 _7400 = _6887.specular_color;\n    float _7401 = _6887.transmission;\n    float _7402 = _6887.thickness;\n    float3 _7403 = _6887.attenuation_color;\n    float _7404 = _6887.attenuation_distance;\n    float _7405 = _6887.hair;\n    float _7406 = _6887.hair_shift;\n    float _7407 = _6887.hair_secondary_shift;\n    float3 _7408 = _6887.hair_secondary_color;\n    float _7409 = _6887.hair_wrap;\n    float2 _7410 = _6887.hair_flow;\n    SurfaceInput _7375 = { fa_world_pos, _7354, fa_world_tangent, _6841, _7357, _6879, gl_FrontFacing };\n    SurfaceInput param_3 = _7375;\n    Surface param_4 = _6887;\n    surface(param_3, param_4);\n    _7385 = param_4.albedo;\n    _7386 = param_4.alpha;\n    _7387 = param_4.normal;\n    _7388 = param_4.metallic;\n    _7389 = param_4.roughness;\n    _7390 = param_4.occlusion;\n    _7391 = param_4.emission;\n    _7392 = param_4.clearcoat;\n    _7393 = param_4.clearcoat_roughness;\n    _7394 = param_4.sheen_color;\n    _7395 = param_4.sheen_roughness;\n    _7396 = param_4.anisotropy;\n    _7397 = param_4.anisotropy_rotation;\n    _7398 = param_4.specular;\n    _7399 = param_4.ior;\n    _7400 = param_4.specular_color;\n    _7401 = param_4.transmission;\n    _7402 = param_4.thickness;\n    _7403 = param_4.attenuation_color;\n    _7404 = param_4.attenuation_distance;\n    _7405 = param_4.hair;\n    _7406 = param_4.hair_shift;\n    _7407 = param_4.hair_secondary_shift;\n    _7408 = param_4.hair_secondary_color;\n    _7409 = param_4.hair_wrap;\n    _7410 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _7354;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _7385 = param_7;\n    _7387 = param_8;\n    if (_484_fa_emissive.w < 0.5f)\n    {\n        Surface _7516 = { _7385, _7386, _7387, _7388, _7389, _7390, _7391, _7392, _7393, _7394, _7395, _7396, _7397, _7398, _7399, _7400, _7401, _7402, _7403, _7404, _7405, _7406, _7407, _7408, _7409, _7410 };\n        Surface param_9 = _7516;\n        float3 param_10 = _7354;\n        fa_apply_weather(param_9, param_10);\n        _7385 = param_9.albedo;\n        _7386 = param_9.alpha;\n        _7387 = param_9.normal;\n        _7388 = param_9.metallic;\n        _7389 = param_9.roughness;\n        _7390 = param_9.occlusion;\n        _7391 = param_9.emission;\n        _7392 = param_9.clearcoat;\n        _7393 = param_9.clearcoat_roughness;\n        _7394 = param_9.sheen_color;\n        _7395 = param_9.sheen_roughness;\n        _7396 = param_9.anisotropy;\n        _7397 = param_9.anisotropy_rotation;\n        _7398 = param_9.specular;\n        _7399 = param_9.ior;\n        _7400 = param_9.specular_color;\n        _7401 = param_9.transmission;\n        _7402 = param_9.thickness;\n        _7403 = param_9.attenuation_color;\n        _7404 = param_9.attenuation_distance;\n        _7405 = param_9.hair;\n        _7406 = param_9.hair_shift;\n        _7407 = param_9.hair_secondary_shift;\n        _7408 = param_9.hair_secondary_color;\n        _7409 = param_9.hair_wrap;\n        _7410 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_6850)\n    {\n        float3 _6931;\n        if (_484_fa_retro.z > 0.5f)\n        {\n            float3 param_11 = fa_vertex_color.xyz;\n            float3 _6937 = fa_srgb_to_linear(param_11);\n            _6931 = _6937;\n        }\n        else\n        {\n            _6931 = fa_vertex_color.xyz;\n        }\n        result = _6931;\n    }\n    else\n    {\n        if (_484_fa_emissive.w > 0.5f)\n        {\n            result = _7385;\n        }\n        else\n        {\n            float3 _6956 = _7387;\n            float3 _6957 = normalize(_6956);\n            _7387 = _6957;\n            SurfaceInput _7383 = { fa_world_pos, _7354, fa_world_tangent, _6841, _7357, _6879, gl_FrontFacing };\n            SurfaceInput param_12 = _7383;\n            Surface _7569 = { _7385, _7386, _6957, _7388, _7389, _7390, _7391, _7392, _7393, _7394, _7395, _7396, _7397, _7398, _7399, _7400, _7401, _7402, _7403, _7404, _7405, _7406, _7407, _7408, _7409, _7410 };\n            Surface param_13 = _7569;\n            float3 _6968 = lighting(param_12, param_13);\n            result = _6968;\n        }\n    }\n    if (!_6850)\n    {\n        result += _7391;\n    }\n    float3 param_14 = result;\n    float3 param_15 = fa_world_pos;\n    result = fa_shadow_debug(param_14, param_15);\n    bool _6986 = _484_fa_fog.w > 0.0f;\n    bool _6993;\n    if (!_6986)\n    {\n        _6993 = _484_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _6993 = _6986;\n    }\n    if (_6993)\n    {\n        bool _7009;\n        if (_6858)\n        {\n            _7009 = gl_FragCoord.x >= _484_fa_stereo_px.x;\n        }\n        else\n        {\n            _7009 = _6858;\n        }\n        float4 _7010;\n        if (_7009)\n        {\n            _7010 = _484_fa_camera_pos_r;\n        }\n        else\n        {\n            _7010 = _484_fa_camera_pos;\n        }\n        float3 _7020 = fa_world_pos - _7010.xyz;\n        float _7026 = dot(_7020, _484_fa_fog_c.xyz);\n        bool _7030 = _484_fa_fog_c.w > 0.5f;\n        float _7031;\n        if (_7030)\n        {\n            _7031 = _7026;\n        }\n        else\n        {\n            _7031 = length(_7020);\n        }\n        float _7043 = _7031 - _484_fa_fog_b.x;\n        if (_7043 > 0.0f)\n        {\n            float _7052 = _484_fa_fog.w * _7043;\n            float tau = _7052 * _7052;\n            if (_484_fa_fog_b.y > 0.0f)\n            {\n                float _7068;\n                if (_7030)\n                {\n                    _7068 = fa_world_pos.y - (_484_fa_fog_c.y * _7026);\n                }\n                else\n                {\n                    bool _7088;\n                    if (_6858)\n                    {\n                        _7088 = gl_FragCoord.x >= _484_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _7088 = _6858;\n                    }\n                    float4 _7089;\n                    if (_7088)\n                    {\n                        _7089 = _484_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _7089 = _484_fa_camera_pos;\n                    }\n                    _7068 = _7089.y;\n                }\n                float _7108 = lerp(_7068, fa_world_pos.y, clamp(_484_fa_fog_b.x / _7031, 0.0f, 1.0f));\n                float _7112 = fa_world_pos.y - _7108;\n                float _7117 = _7108 - _484_fa_fog_b.z;\n                float _7122 = fa_world_pos.y - _484_fa_fog_b.z;\n                bool _7125 = _7117 <= 0.0f;\n                bool _7126 = !_7125;\n                bool _7132;\n                if (_7126)\n                {\n                    _7132 = _484_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _7132 = _7125;\n                }\n                float _7133;\n                if (_7132)\n                {\n                    _7133 = _484_fa_fog_b.y;\n                }\n                else\n                {\n                    _7133 = _484_fa_fog_b.y * exp(-min(_484_fa_fog_b.w * _7117, 80.0f));\n                }\n                bool _7160;\n                if (_7126)\n                {\n                    _7160 = _484_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _7160 = _7125;\n                }\n                float _7161;\n                if (_7160)\n                {\n                    _7161 = _484_fa_fog_b.y * _7117;\n                }\n                else\n                {\n                    _7161 = (_484_fa_fog_b.y * (1.0f - exp(-min(_484_fa_fog_b.w * _7117, 80.0f)))) / _484_fa_fog_b.w;\n                }\n                bool _7186 = _7122 <= 0.0f;\n                bool _7193;\n                if (!_7186)\n                {\n                    _7193 = _484_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _7193 = _7186;\n                }\n                float _7194;\n                if (_7193)\n                {\n                    _7194 = _484_fa_fog_b.y * _7122;\n                }\n                else\n                {\n                    _7194 = (_484_fa_fog_b.y * (1.0f - exp(-min(_484_fa_fog_b.w * _7122, 80.0f)))) / _484_fa_fog_b.w;\n                }\n                float _7221;\n                if (abs(_7112) < 0.001000000047497451305389404296875f)\n                {\n                    _7221 = _7133;\n                }\n                else\n                {\n                    _7221 = (_7194 - _7161) / _7112;\n                }\n                tau += (_7043 * max(_7221, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_484_fa_retro.w > 0.5f)\n            {\n                f = clamp((_7031 - _484_fa_retro_b.x) / max(_484_fa_retro_b.y - _484_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _484_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_484_fa_retro.x > 0.0f)\n    {\n        float3 param_16 = result;\n        float3 _7291 = fa_retro_depth(param_16);\n        result = _7291;\n    }\n    fa_frag_color = float4(result, _7386);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_484",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2215",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_5469",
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
            "inst_name": "_484",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2215",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_5469",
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
            "inst_name": "_484",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2215",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_5469",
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
            "inst_name": "_484",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2215",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_5469",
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
