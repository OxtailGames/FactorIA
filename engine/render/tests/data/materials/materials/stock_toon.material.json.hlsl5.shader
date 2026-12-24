{
  "format": "factoria.shader/1",
  "engine": "0.74.0",
  "template": "2296aa5d66b287d845de1a76cda01973759855897a2d3fd9f243df1a0b72dc1f",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _67_fa_view_proj : packoffset(c0);\n    row_major float4x4 _67_fa_light_vp : packoffset(c4);\n    float4 _67_fa_uv_scale : packoffset(c8);\n    float4 _67_fa_time : packoffset(c9);\n    float4 _67_fa_lm_so : packoffset(c10);\n    float4 _67_fa_retro : packoffset(c11);\n    float4 _67_fa_weather : packoffset(c12);\n    float4 _67_fa_weather2 : packoffset(c13);\n    float4 _67_fa_wind_a : packoffset(c14);\n    float4 _67_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _277_ambientFlat : packoffset(c0);\n    float _277_fa_pad0 : packoffset(c0.y);\n    float _277_fa_pad1 : packoffset(c0.z);\n    float _277_fa_pad2 : packoffset(c0.w);\n    float4 _277_matcapColor : packoffset(c1);\n    float4 _277_outlineColor : packoffset(c2);\n    float _277_outlineWidth : packoffset(c3);\n    float _277_fa_pad3 : packoffset(c3.y);\n    float _277_fa_pad4 : packoffset(c3.z);\n    float _277_fa_pad5 : packoffset(c3.w);\n    float4 _277_rimColor : packoffset(c4);\n    float _277_rimLift : packoffset(c5);\n    float _277_fa_pad6 : packoffset(c5.y);\n    float _277_fa_pad7 : packoffset(c5.z);\n    float _277_fa_pad8 : packoffset(c5.w);\n    float _277_rimLighting : packoffset(c6);\n    float _277_fa_pad9 : packoffset(c6.y);\n    float _277_fa_pad10 : packoffset(c6.z);\n    float _277_fa_pad11 : packoffset(c6.w);\n    float _277_rimPower : packoffset(c7);\n    float _277_fa_pad12 : packoffset(c7.y);\n    float _277_fa_pad13 : packoffset(c7.z);\n    float _277_fa_pad14 : packoffset(c7.w);\n    float4 _277_shadeColor : packoffset(c8);\n    float _277_shadeFromBase : packoffset(c9);\n    float _277_fa_pad15 : packoffset(c9.y);\n    float _277_fa_pad16 : packoffset(c9.z);\n    float _277_fa_pad17 : packoffset(c9.w);\n    float _277_shadingShift : packoffset(c10);\n    float _277_fa_pad18 : packoffset(c10.y);\n    float _277_fa_pad19 : packoffset(c10.z);\n    float _277_fa_pad20 : packoffset(c10.w);\n    float _277_shadingToony : packoffset(c11);\n    float _277_fa_pad21 : packoffset(c11.y);\n    float _277_fa_pad22 : packoffset(c11.z);\n    float _277_fa_pad23 : packoffset(c11.w);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _149 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_149 >> 16) & 255), float((_149 >> 8) & 255), float(_149 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _198 = cross(model[1].xyz, model[2].xyz);\n    float _202 = (dot(model[0].xyz, _198) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _499 = { mul(float4(position, 1.0f), model).xyz, (((_198 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _202, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _202), texcoord0 * _67_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _499;\n}\n\nfloat4 fa_outline_hull(VertexData v, float4 clip, inout float3 world)\n{\n    float _281 = max(_277_outlineWidth, 0.0f);\n    float _285 = length(v.world_normal);\n    if ((_281 <= 0.0f) || (_285 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / _285.xxx) * _281);\n    return mul(float4(world, 1.0f), _67_fa_view_proj);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _76 = _67_fa_retro.x > 0.0f;\n    bool _83;\n    if (_76)\n    {\n        _83 = p.w > 0.0f;\n    }\n    else\n    {\n        _83 = _76;\n    }\n    if (_83)\n    {\n        float2 _97 = float2(_67_fa_retro.x * _67_fa_retro.y, _67_fa_retro.x) * 0.5f;\n        float4 _98 = p;\n        float _101 = p.w;\n        float _112 = p.w;\n        float2 _113 = (floor(((_98.xy / _101.xx) * _97) + 0.5f.xx) / _97) * _112;\n        p.x = _113.x;\n        p.y = _113.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _125;\n    if (_67_fa_retro.z > 0.5f)\n    {\n        _125 = uv * p.w;\n    }\n    else\n    {\n        _125 = uv;\n    }\n    return _125;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _332 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _506 = _332.world_pos;\n    fa_world_pos = _506;\n    fa_world_normal = _332.world_normal;\n    fa_world_tangent = _332.world_tangent;\n    fa_vertex_color = _332.color;\n    float4 clip = mul(float4(_506, 1.0f), _67_fa_view_proj);\n    if (_67_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _332;\n        float4 param_7 = clip;\n        float3 param_8 = _506;\n        float4 _374 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _374;\n        fa_vertex_color = float4(_277_outlineColor.xyz, -1.0f);\n    }\n    float4 param_9 = clip;\n    float4 _385 = fa_retro_snap(param_9);\n    clip = _385;\n    float2 param_10 = _332.uv;\n    float4 param_11 = _385;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstatic const LightSample _6979 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, 0 };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _446_fa_camera_pos : packoffset(c0);\n    float4 _446_fa_ambient : packoffset(c1);\n    float4 _446_fa_base_color : packoffset(c2);\n    float4 _446_fa_emissive : packoffset(c3);\n    float4 _446_fa_model_emissive : packoffset(c4);\n    float4 _446_fa_pbr : packoffset(c5);\n    float4 _446_fa_maps : packoffset(c6);\n    float4 _446_fa_fog : packoffset(c7);\n    float4 _446_fa_fog_b : packoffset(c8);\n    float4 _446_fa_fog_c : packoffset(c9);\n    float4 _446_fa_counts : packoffset(c10);\n    float4 _446_fa_env_sky : packoffset(c11);\n    float4 _446_fa_env_horizon : packoffset(c12);\n    float4 _446_fa_time : packoffset(c13);\n    float4 _446_fa_cl_vpx : packoffset(c14);\n    float4 _446_fa_cl_vpy : packoffset(c15);\n    float4 _446_fa_cl_vpw : packoffset(c16);\n    float4 _446_fa_cl_fwd : packoffset(c17);\n    float4 _446_fa_cl_grid : packoffset(c18);\n    float4 _446_fa_cl_info : packoffset(c19);\n    float4 _446_fa_layers_a : packoffset(c20);\n    float4 _446_fa_layers_b : packoffset(c21);\n    float4 _446_fa_layers_c : packoffset(c22);\n    float4 _446_fa_layers_d : packoffset(c23);\n    float4 _446_fa_ct_a : packoffset(c24);\n    float4 _446_fa_ct_b : packoffset(c25);\n    float4 _446_fa_ct_vpx : packoffset(c26);\n    float4 _446_fa_ct_vpy : packoffset(c27);\n    float4 _446_fa_ct_vpw : packoffset(c28);\n    float4 _446_fa_ct_fwd : packoffset(c29);\n    float4 _446_fa_tr_a : packoffset(c30);\n    float4 _446_fa_tr_b : packoffset(c31);\n    float4 _446_fa_probe_sh[9] : packoffset(c32);\n    float4 _446_fa_atlas : packoffset(c41);\n    float4 _446_fa_rpa_tile : packoffset(c42);\n    float4 _446_fa_rpa_pos : packoffset(c43);\n    float4 _446_fa_rpa_bx : packoffset(c44);\n    float4 _446_fa_rpa_by : packoffset(c45);\n    float4 _446_fa_rpa_bz : packoffset(c46);\n    float4 _446_fa_rpb_tile : packoffset(c47);\n    float4 _446_fa_rpb_pos : packoffset(c48);\n    float4 _446_fa_rpb_bx : packoffset(c49);\n    float4 _446_fa_rpb_by : packoffset(c50);\n    float4 _446_fa_rpb_bz : packoffset(c51);\n    float4 _446_fa_gi : packoffset(c52);\n    float4 _446_fa_gi_px : packoffset(c53);\n    float4 _446_fa_retro : packoffset(c54);\n    float4 _446_fa_retro_b : packoffset(c55);\n    float4 _446_fa_layers_e : packoffset(c56);\n    float4 _446_fa_layers_f : packoffset(c57);\n    float4 _446_fa_leaf_a : packoffset(c58);\n    float4 _446_fa_leaf_b : packoffset(c59);\n    float4 _446_fa_weather : packoffset(c60);\n    float4 _446_fa_weather2 : packoffset(c61);\n    float4 _446_fa_weather3 : packoffset(c62);\n    float4 _446_fa_weather4 : packoffset(c63);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2140_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2140_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2140_fa_shadow_info[4] : packoffset(c20);\n    float4 _2140_fa_shadow_split : packoffset(c24);\n    float4 _2140_fa_shadow_cfg : packoffset(c25);\n    float4 _2140_fa_shadow_bias : packoffset(c26);\n    float4 _2140_fa_shadow_eye : packoffset(c27);\n    float4 _2140_fa_shadow_fwd : packoffset(c28);\n    float4 _2140_fa_shadow_lcfg : packoffset(c29);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _4625_ambientFlat : packoffset(c0);\n    float _4625_fa_pad0 : packoffset(c0.y);\n    float _4625_fa_pad1 : packoffset(c0.z);\n    float _4625_fa_pad2 : packoffset(c0.w);\n    float4 _4625_matcapColor : packoffset(c1);\n    float4 _4625_outlineColor : packoffset(c2);\n    float _4625_outlineWidth : packoffset(c3);\n    float _4625_fa_pad3 : packoffset(c3.y);\n    float _4625_fa_pad4 : packoffset(c3.z);\n    float _4625_fa_pad5 : packoffset(c3.w);\n    float4 _4625_rimColor : packoffset(c4);\n    float _4625_rimLift : packoffset(c5);\n    float _4625_fa_pad6 : packoffset(c5.y);\n    float _4625_fa_pad7 : packoffset(c5.z);\n    float _4625_fa_pad8 : packoffset(c5.w);\n    float _4625_rimLighting : packoffset(c6);\n    float _4625_fa_pad9 : packoffset(c6.y);\n    float _4625_fa_pad10 : packoffset(c6.z);\n    float _4625_fa_pad11 : packoffset(c6.w);\n    float _4625_rimPower : packoffset(c7);\n    float _4625_fa_pad12 : packoffset(c7.y);\n    float _4625_fa_pad13 : packoffset(c7.z);\n    float _4625_fa_pad14 : packoffset(c7.w);\n    float4 _4625_shadeColor : packoffset(c8);\n    float _4625_shadeFromBase : packoffset(c9);\n    float _4625_fa_pad15 : packoffset(c9.y);\n    float _4625_fa_pad16 : packoffset(c9.z);\n    float _4625_fa_pad17 : packoffset(c9.w);\n    float _4625_shadingShift : packoffset(c10);\n    float _4625_fa_pad18 : packoffset(c10.y);\n    float _4625_fa_pad19 : packoffset(c10.z);\n    float _4625_fa_pad20 : packoffset(c10.w);\n    float _4625_shadingToony : packoffset(c11);\n    float _4625_fa_pad21 : packoffset(c11.y);\n    float _4625_fa_pad22 : packoffset(c11.z);\n    float _4625_fa_pad23 : packoffset(c11.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t10);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t11);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t12);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t13);\nTexture2D<float4> fa_probe_atlas : register(t9);\nTexture2D<float4> shadeTex : register(t8);\nSamplerState shadeTex_smp : register(s4);\nTexture2D<float4> matcapTex : register(t6);\nSamplerState matcapTex_smp : register(s2);\nTexture2D<float4> rimTex : register(t7);\nSamplerState rimTex_smp : register(s3);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _4843;\n    if (_446_fa_retro_b.z > 0.5f)\n    {\n        _4843 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _4843 = uv;\n    }\n    return _4843;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1423 = _446_fa_cl_info.x < 0.0f;\n    bool _1430;\n    if (!_1423)\n    {\n        _1430 = _446_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1430 = _1423;\n    }\n    bool _1438;\n    if (!_1430)\n    {\n        _1438 = _446_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1438 = _1430;\n    }\n    bool _1445;\n    if (!_1438)\n    {\n        _1445 = _446_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1445 = _1438;\n    }\n    bool _1452;\n    if (!_1445)\n    {\n        _1452 = _446_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1452 = _1445;\n    }\n    if (_1452)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1462 = float4(world_pos, 1.0f);\n    float _1468 = dot(_446_fa_cl_vpw, _1462);\n    if (!(_1468 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1490 = float2(dot(_446_fa_cl_vpx, _1462), dot(_446_fa_cl_vpy, _1462)) / _1468.xx;\n    int _1494 = int(_446_fa_cl_grid.x);\n    int _1498 = int(_446_fa_cl_grid.y);\n    int param = (int(_446_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_446_fa_cl_fwd.xyz, world_pos) + _446_fa_cl_fwd.w, _446_fa_cl_grid.w) / _446_fa_cl_grid.w) * _446_fa_cl_grid.z)), 0, int(_446_fa_cl_info.y) - 1) * _1498) + clamp(int(floor(((_1490.y * 0.5f) + 0.5f) * _446_fa_cl_grid.y)), 0, _1498 - 1)) * _1494)) + clamp(int(floor(((_1490.x * 0.5f) + 0.5f) * _446_fa_cl_grid.x)), 0, _1494 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1574 = fa_cluster_texel(param);\n    return int2(int(_1574.x), int(_1574.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _4336 = dot(_446_fa_ct_fwd.xyz, world_pos) + _446_fa_ct_fwd.w;\n    float _4339 = fwidth(_4336);\n    bool _4342 = _446_fa_ct_b.y > 0.5f;\n    bool _4349;\n    if (!_4342)\n    {\n        _4349 = _446_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _4349 = _4342;\n    }\n    if (_4349)\n    {\n        fa_rt_slope = min(1.5f * _4339, 0.100000001490116119384765625f * _4336);\n    }\n    fa_cl_ndir = int(_446_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _4365 = fa_cluster_lookup(param);\n    fa_cl_slot = _4365.x;\n    fa_cl_local = _4365.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _4827 = fa_linear_to_srgb(param);\n        c = _4827;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _4835 = fa_srgb_to_linear(param_1);\n            c = _4835;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _355;\n    if (i.front_facing)\n    {\n        _355 = i.world_normal;\n    }\n    else\n    {\n        _355 = -i.world_normal;\n    }\n    float3 _379 = normalize(i.world_tangent.xyz - (_355 * dot(_355, i.world_tangent.xyz)));\n    float3 _406 = normalize(((_379 * m.x) + ((cross(_355, _379) * i.world_tangent.w) * m.y)) + (_355 * m.z));\n    float3 _409;\n    if (i.front_facing)\n    {\n        _409 = _406;\n    }\n    else\n    {\n        _409 = -_406;\n    }\n    return _409;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _446_fa_env_horizon.w);\n    float param = _446_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _4974 = fa_tex_fix(param_2, param_3);\n    float4 _6914 = base_t;\n    _6914.x = _4974.x;\n    _6914.y = _4974.y;\n    _6914.z = _4974.z;\n    base_t = _6914;\n    float4 _4988 = (_6914 * _446_fa_base_color) * i.vertex_color;\n    float3 _6715 = i.world_normal;\n    float2 _6738 = 0.0f.xx;\n    if (_446_fa_maps.z > 0.5f)\n    {\n        float param_4 = _446_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _446_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _5024 = fa_tex_fix(param_6, param_7);\n        float3 m = (_5024 * 2.0f) - 1.0f.xxx;\n        bool _5031 = _446_fa_layers_f.w > 0.5f;\n        bool _5038;\n        if (_5031)\n        {\n            _5038 = _446_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _5038 = _5031;\n        }\n        if (_5038)\n        {\n            _6738 = m.xy;\n        }\n        else\n        {\n            float3 _5047 = m;\n            float2 _5049 = _5047.xy * _446_fa_maps.x;\n            float3 _6922 = _5047;\n            _6922.x = _5049.x;\n            _6922.y = _5049.y;\n            m = _6922;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _6922;\n            _6715 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _446_fa_env_horizon.w);\n    float param_10 = _446_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _5079 = fa_tex_fix(param_12, param_13);\n    float4 _6925 = mrt;\n    _6925.x = _5079.x;\n    _6925.y = _5079.y;\n    _6925.z = _5079.z;\n    mrt = _6925;\n    float4 _5109 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _446_fa_env_horizon.w);\n    float param_14 = _446_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _5109.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _5120 = fa_tex_fix(param_16, param_17);\n    float param_18 = _446_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _446_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _5152 = fa_tex_fix(param_20, param_21);\n    float _6720 = _446_fa_layers_a.x;\n    float _6721 = _446_fa_layers_a.y;\n    float _6724 = _446_fa_layers_a.z;\n    float _6723 = _446_fa_layers_b.w;\n    float _6726 = _446_fa_layers_c.x;\n    if (_446_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_446_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _6720 *= _5120.y;\n            _6721 *= _5120.z;\n            _6723 *= _5109.w;\n        }\n        if (_446_fa_layers_c.z > 1.5f)\n        {\n            _6724 *= mrt.x;\n            _6726 *= mrt.w;\n        }\n    }\n    Surface _6765 = { _4988.xyz, _4988.w, _6715, clamp(_446_fa_pbr.x * _5079.z, 0.0f, 1.0f), clamp(_446_fa_pbr.y * _5079.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_446_fa_maps.y * (_5120.x - 1.0f)), _446_fa_emissive.xyz + (_446_fa_model_emissive.xyz * _5152), _6720, _6721, _446_fa_layers_b.xyz, _6723, _6724, _446_fa_layers_a.w, _6726, _446_fa_layers_c.y, _446_fa_layers_d.xyz, _446_fa_tr_a.x, _446_fa_tr_a.y, _446_fa_tr_b.xyz, _446_fa_tr_a.z, _446_fa_layers_e.x, _446_fa_layers_e.y, _446_fa_layers_e.z, _446_fa_layers_f.xyz, _446_fa_layers_e.w, _6738 };\n    return _6765;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n    float3 _4552 = normalize(s.normal);\n    float3 _4565 = normalize(float3(i.view_dir.z, 0.0f, -i.view_dir.x) + float3(9.9999997473787516355514526367188e-06f, 0.0f, 0.0f));\n    toonShade = shadeTex.SampleBias(shadeTex_smp, i.uv, _446_fa_env_horizon.w).xyz;\n    toonMatcap = matcapTex.SampleBias(matcapTex_smp, (float2(dot(_4565, _4552), -dot(cross(i.view_dir, _4565), _4552)) * 0.49500000476837158203125f) + 0.5f.xx, _446_fa_env_horizon.w).xyz;\n    toonRim = rimTex.SampleBias(rimTex_smp, i.uv, _446_fa_env_horizon.w).xyz;\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1647 = rect.zw - rect.xy;\n    float2 _1651 = _1647 * atlas;\n    float2 _1655 = ddx * _1651;\n    float2 _1659 = ddy * _1651;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1647), clamp(0.5f * log2(max(max(dot(_1655, _1655), dot(_1659, _1659)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1692 = _446_fa_counts.y < 0.5f;\n    bool _1699;\n    if (!_1692)\n    {\n        _1699 = _446_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1699 = _1692;\n    }\n    if (_1699)\n    {\n        return;\n    }\n    float3 _1705 = ddx(world_pos);\n    float3 _1708 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1712 = fa_cluster_texel(param);\n    int _1716 = int(_1712.w);\n    if (_1716 < 1)\n    {\n        return;\n    }\n    int _1726 = int(_446_fa_counts.y + 0.5f);\n    int param_1 = _1726;\n    float4 _1730 = fa_light_texel(param_1);\n    float2 _1733 = _1730.yz;\n    int _1737 = int(_1730.w);\n    int param_2 = _1726 + 1;\n    float4 _1742 = fa_light_texel(param_2);\n    float _1743 = _1742.x;\n    int _1749 = int(_446_fa_counts.w + 0.5f) - 1;\n    int _1753 = int(_1712.z);\n    float3 _2018;\n    for (int k = 0; k < _1716; k++)\n    {\n        int _1766 = _1753 + k;\n        int param_3 = _1737 + (_1766 >> 2);\n        int _1783 = (_1726 + 2) + (int(fa_light_texel(param_3)[_1766 & 3]) * 7);\n        int param_4 = _1783 + 6;\n        float4 _1788 = fa_light_texel(param_4);\n        if (((int(_1788.w + 0.5f) >> _1749) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1783;\n        float4 _1803 = fa_light_texel(param_5);\n        int param_6 = _1783 + 1;\n        float4 _1808 = fa_light_texel(param_6);\n        int param_7 = _1783 + 2;\n        float4 _1813 = fa_light_texel(param_7);\n        float3 _1816 = _1803.xyz;\n        float _1821 = dot(_1816, world_pos) + _1803.w;\n        float3 _1823 = _1808.xyz;\n        float _1828 = dot(_1823, world_pos) + _1808.w;\n        float3 _1830 = _1813.xyz;\n        float _1835 = dot(_1830, world_pos) + _1813.w;\n        bool _1840 = abs(_1821) > 0.5f;\n        bool _1848;\n        if (!_1840)\n        {\n            _1848 = abs(_1828) > 0.5f;\n        }\n        else\n        {\n            _1848 = _1840;\n        }\n        bool _1856;\n        if (!_1848)\n        {\n            _1856 = abs(_1835) > 0.5f;\n        }\n        else\n        {\n            _1856 = _1848;\n        }\n        if (_1856)\n        {\n            continue;\n        }\n        float _1871 = clamp(dot(geo_normal, normalize(_1830)) * _1788.z, 0.0f, 1.0f);\n        if (_1871 <= 0.0f)\n        {\n            continue;\n        }\n        float _1891 = (clamp((0.5f - abs(_1835)) * 10.0f, 0.0f, 1.0f) * _1871) * _1788.x;\n        float2 _1899 = float2(_1821 + 0.5f, 0.5f - _1828);\n        float2 _1909 = float2(dot(_1816, _1705), dot(_1823, _1705));\n        float2 _1919 = float2(dot(_1816, _1708), dot(_1823, _1708));\n        int param_8 = _1783 + 5;\n        float4 _1924 = fa_light_texel(param_8);\n        int param_9 = _1783 + 3;\n        float4 _1929 = fa_light_texel(param_9);\n        int param_10 = _1783 + 4;\n        float4 _1934 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _1924.xyz;\n        bool _1944 = _1929.z > _1929.x;\n        if (_1944)\n        {\n            float4 param_11 = _1929;\n            float2 param_12 = _1899;\n            float2 param_13 = _1733;\n            float2 param_14 = _1909;\n            float2 param_15 = _1919;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1743 > 0.5f) && (_1743 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _1970 = fa_dc_to_linear(param_16);\n                float4 _6815 = tx;\n                _6815.x = _1970.x;\n                _6815.y = _1970.y;\n                _6815.z = _1970.z;\n                tx = _6815;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_1891 * tex_a) * _1924.w, 0.0f, 1.0f).xxx);\n        if (_1934.z > _1934.x)\n        {\n            float4 param_17 = _1934;\n            float2 param_18 = _1899;\n            float2 param_19 = _1733;\n            float2 param_20 = _1909;\n            float2 param_21 = _1919;\n            float4 _2014 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1743 > 1.5f)\n            {\n                float3 param_22 = _2014.xyz;\n                float3 _2024 = fa_dc_to_srgb(param_22);\n                _2018 = _2024;\n            }\n            else\n            {\n                _2018 = _2014.xyz;\n            }\n            float3 _2033 = (_2018 * 2.0f) - 1.0f.xxx;\n            float2 _2038 = _2033.xy * _1788.y;\n            float3 _2060 = (normalize(_1816) * _2038.x) + (normalize(_1823) * _2038.y);\n            float3 _2063 = normalize(normal);\n            normal = normalize(lerp(_2063, normalize((_2063 * max(_2033.z, 0.0500000007450580596923828125f)) + (_2060 - (_2063 * dot(_2063, _2060)))), clamp(_1891 * (_1944 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _5488 = ix < org.x;\n    bool _5497;\n    if (!_5488)\n    {\n        _5497 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _5497 = _5488;\n    }\n    bool _5505;\n    if (!_5497)\n    {\n        _5505 = iz < org.y;\n    }\n    else\n    {\n        _5505 = _5497;\n    }\n    bool _5514;\n    if (!_5505)\n    {\n        _5514 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _5514 = _5505;\n    }\n    if (_5514)\n    {\n        return 0.0f;\n    }\n    int _5524 = ((ix & 31) * 32) + (iz & 31);\n    int _5529 = base + (_5524 >> 2);\n    float4 _5540 = fa_light_tex.Load(int3(int2(_5529 & 1023, _5529 >> 10), 0));\n    int _5543 = _5524 & 3;\n    float _5547;\n    if (_5543 == 0)\n    {\n        _5547 = _5540.x;\n    }\n    else\n    {\n        float _5555;\n        if (_5543 == 1)\n        {\n            _5555 = _5540.y;\n        }\n        else\n        {\n            float _5563;\n            if (_5543 == 2)\n            {\n                _5563 = _5540.z;\n            }\n            else\n            {\n                _5563 = _5540.w;\n            }\n            _5555 = _5563;\n        }\n        _5547 = _5555;\n    }\n    return float(y < (_5547 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_446_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _5593 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _5598 = _5593.xz - 0.5f.xx;\n    float2 _5601 = floor(_5598);\n    float2 _5605 = _5598 - _5601;\n    int _5609 = int(_5601.x);\n    int _5613 = int(_5601.y);\n    int _5617 = int(_446_fa_weather3.x);\n    int2 _5625 = int2(int(_446_fa_weather3.y), int(_446_fa_weather3.z));\n    int param = _5609;\n    int param_1 = _5613;\n    float _5633 = _5593.y;\n    float param_2 = _5633;\n    int param_3 = _5617;\n    int2 param_4 = _5625;\n    int _5641 = _5609 + 1;\n    int param_5 = _5641;\n    int param_6 = _5613;\n    float param_7 = _5633;\n    int param_8 = _5617;\n    int2 param_9 = _5625;\n    int _5655 = _5613 + 1;\n    int param_10 = _5609;\n    int param_11 = _5655;\n    float param_12 = _5633;\n    int param_13 = _5617;\n    int2 param_14 = _5625;\n    int param_15 = _5641;\n    int param_16 = _5655;\n    float param_17 = _5633;\n    int param_18 = _5617;\n    int2 param_19 = _5625;\n    float _5685 = _5605.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _5685), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _5685), _5605.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _446_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _5274 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _5284 = _5274 + dot(_5274, _5274.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_5284.x + _5284.y) * _5284.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _5298 = floor(p);\n    float2 _5301 = frac(p);\n    float2 _5309 = (_5301 * _5301) * (3.0f.xx - (_5301 * 2.0f));\n    float2 _5314 = mod(_5298, period.xx);\n    float2 _5321 = mod(_5298 + 1.0f.xx, period.xx);\n    float2 param = _5314;\n    float2 param_1 = float2(_5321.x, _5314.y);\n    float _5333 = _5309.x;\n    float2 param_2 = float2(_5314.x, _5321.y);\n    float2 param_3 = _5321;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _5333), lerp(fa_hash21(param_2), fa_hash21(param_3), _5333), _5309.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _5376 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_5376 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _5384 = xz * 3.0f;\n    float2 _5390 = mod(floor(_5384), 3840.0f.xx);\n    float2 param = _5390 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _5409 = frac(_5384) - 0.5f.xx;\n    float2 param_1 = _5390 + 3.0f.xx;\n    float2 param_2 = _5390 + 29.0f.xx;\n    float2 _5427 = _5409 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _5390 + 17.0f.xx;\n    float _5439 = frac((_446_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _5442 = length(_5427);\n    float _5447 = _5442 - (_5439 * 0.3499999940395355224609375f);\n    return (_5427 / max(_5442, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_5447 * 70.0f) * (((1.0f - _5439) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_5447)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_5409.x), abs(_5409.y))))) * _5376);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _5701 = clamp(_446_fa_weather.x, 0.0f, 1.0f);\n    float wet = _5701;\n    float _5705 = clamp(_446_fa_weather.y, 0.0f, 1.0f);\n    float snow = _5705;\n    float _5709 = clamp(_446_fa_weather.w, 0.0f, 1.0f);\n    float pud = _5709;\n    if (((_5701 <= 0.0f) && (_5705 <= 0.0f)) && (_5709 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _5727 = 1.0f - fa_shelter(param);\n    float _5729 = wet;\n    float _5730 = _5729 * _5727;\n    wet = _5730;\n    float _5732 = snow;\n    float _5733 = _5732 * _5727;\n    snow = _5733;\n    float _5735 = pud;\n    float _5736 = _5735 * _5727;\n    pud = _5736;\n    if (((_5730 <= 0.0f) && (_5733 <= 0.0f)) && (_5736 <= 0.0f))\n    {\n        return;\n    }\n    float3 _5751 = s.normal;\n    float _5755 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_5751).y);\n    float _5758 = s.metallic;\n    float _5760 = 1.0f - clamp(_5758, 0.0f, 1.0f);\n    float _5764 = 1.0f - _5755;\n    float _5765 = wet * _5764;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _5765) * _5760));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _5765);\n    float _5788 = (0.300000011920928955078125f * _5765) * _5760;\n    if (_5788 > s.clearcoat)\n    {\n        s.clearcoat = _5788;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _5801;\n    if (pud > 0.0f)\n    {\n        _5801 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _5801 = 0.0f;\n    }\n    if (_5801 > 0.0f)\n    {\n        float2 _5819 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _5819 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_5819 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _5853 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _5801) * _5764;\n        if (_5853 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _5853.xxx);\n            float _5868 = clamp(_446_fa_weather2.x, 0.0f, 1.0f);\n            if (_5868 > 0.0f)\n            {\n                float2 param_5 = _5819;\n                float param_6 = _5868;\n                float param_7 = fa_footprint;\n                float2 _5880 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_5880.x, 0.0f, _5880.y) * _5853);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _5853));\n            s.metallic *= (1.0f - _5853);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _5853);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _5853);\n            s.clearcoat = max(s.clearcoat, _5853);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_446_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_5755 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _5764;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _5755);\n    s.clearcoat *= _5764;\n}\n\nfloat3 fa_param_color(float3 c)\n{\n    float3 _422 = max(c, 0.0f.xxx);\n    float3 _442 = lerp(pow((_422 + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), _422 * 0.077399380505084991455078125f.xxx, step(_422, 0.040449999272823333740234375f.xxx));\n    bool3 _456 = (_446_fa_retro.z > 0.5f).xxx;\n    return float3(_456.x ? _442.x : c.x, _456.y ? _442.y : c.y, _456.z ? _442.z : c.z);\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return _6979;\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_446_fa_cl_info.x) + int(_446_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_446_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _4306;\n    if (fa_lm.z > 0.5f)\n    {\n        _4306 = 0.0f;\n    }\n    else\n    {\n        _4306 = 1.0f - clamp(_446_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _4317 = _4306 < 1.0f;\n    bool _4323;\n    if (_4317)\n    {\n        int param = li;\n        _4323 = fa_light_baked(param);\n    }\n    else\n    {\n        _4323 = _4317;\n    }\n    return _4323 ? _4306 : 1.0f;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _675 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _688 = (c - (ru * hx)) - p;\n        float3 _694 = ru * (2.0f * hx);\n        float _700 = max(dot(_694, _694), 9.9999999392252902907785028219223e-09f);\n        float _704 = dot(_688, _694);\n        float t = clamp((-_704) / _700, 0.0f, 1.0f);\n        if (_675)\n        {\n            float _719 = dot(r, _694);\n            float _725 = _700 - (_719 * _719);\n            if (abs(_725) > (9.9999997473787516355514526367188e-06f * _700))\n            {\n                t = clamp(((dot(r, _688) * _719) - _704) / _725, 0.0f, 1.0f);\n            }\n        }\n        return (p + _688) + (_694 * t);\n    }\n    float3 q = p;\n    float _757 = dot(r, axis);\n    bool _765;\n    if (_675)\n    {\n        _765 = abs(_757) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _765 = _675;\n    }\n    if (_765)\n    {\n        float _775 = dot(c - p, axis) / _757;\n        if (_775 > 0.0f)\n        {\n            q = p + (r * _775);\n        }\n    }\n    float3 _788 = q - c;\n    float2 xy = float2(dot(_788, ru), dot(_788, uu));\n    if (shape > 0.5f)\n    {\n        float _803 = length(xy);\n        if (_803 > hx)\n        {\n            xy *= (hx / _803);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _557_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _557_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _595 = dot(d, right);\n    float _599 = dot(d, up);\n    float _610;\n    if (((_595 * _595) + (_599 * _599)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _610 = atan2(_599, _595) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _610 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_610 - floor(_610)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _462 = abs(d);\n    float _464 = _462.x;\n    float _466 = _462.y;\n    bool _467 = _464 >= _466;\n    bool _475;\n    if (_467)\n    {\n        _475 = _464 >= _462.z;\n    }\n    else\n    {\n        _475 = _467;\n    }\n    int _476;\n    if (_475)\n    {\n        _476 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _490;\n        if (_466 >= _462.z)\n        {\n            _490 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _490 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _476 = _490;\n    }\n    return _476;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _841 = fa_light_base(param);\n    bool _845 = _446_fa_ambient.w > 4.5f;\n    int param_1 = _841;\n    float4 _849 = fa_light_texel(param_1);\n    int param_2 = _841 + 1;\n    float4 _854 = fa_light_texel(param_2);\n    float _857 = _854.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _867 = _845 && (_857 > 2.5f);\n    fa_light_is_area = _867;\n    bool _869 = _857 < 0.5f;\n    float3 l;\n    if (_869)\n    {\n        l = normalize(_849.xyz);\n        if (_845)\n        {\n            int param_3 = _841 + 6;\n            float4 _883 = fa_light_texel(param_3);\n            if (_883.z > 0.5f)\n            {\n                int param_4 = _841 + 4;\n                float4 _893 = fa_light_texel(param_4);\n                int param_5 = _841 + 5;\n                float4 _898 = fa_light_texel(param_5);\n                float2 param_6 = _883.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _893.xyz) * _893.w, (-dot(world_pos, _898.xyz)) * _898.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _928 = _849.xyz;\n        float3 _930 = _928 - world_pos;\n        float3 to_light = _930;\n        float _933 = length(_930);\n        float reach = _933;\n        bool front = true;\n        if (_867)\n        {\n            int param_8 = _841 + 7;\n            reach = max(_933 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _841 + 4;\n            float4 _957 = fa_light_texel(param_9);\n            int param_10 = _841 + 5;\n            float4 _962 = fa_light_texel(param_10);\n            int param_11 = _841 + 6;\n            float4 _967 = fa_light_texel(param_11);\n            float _968 = _967.w;\n            int param_12 = _841 + 2;\n            float3 _975 = normalize(fa_light_texel(param_12).xyz);\n            bool _977 = _968 > 1.5f;\n            bool _985;\n            if (!_977)\n            {\n                _985 = dot(_975, to_light) < 0.0f;\n            }\n            else\n            {\n                _985 = _977;\n            }\n            front = _985;\n            float3 r = 0.0f.xxx;\n            float3 _993 = _446_fa_camera_pos.xyz - world_pos;\n            bool _997 = dot(n, n) > 0.5f;\n            bool _1005;\n            if (_997)\n            {\n                _1005 = dot(_993, _993) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1005 = _997;\n            }\n            if (_1005)\n            {\n                r = reflect(-normalize(_993), normalize(n));\n            }\n            float3 param_13 = _928;\n            float3 param_14 = _975;\n            float3 param_15 = _957.xyz;\n            float3 param_16 = _962.xyz;\n            float param_17 = _957.w;\n            float param_18 = _962.w;\n            float param_19 = _968;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1041 = length(to_light);\n        dist = _1041;\n        l = to_light / max(_1041, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1055 = reach / max(_849.w, 0.001000000047497451305389404296875f);\n        float _1061 = clamp(1.0f - (_1055 * _1055), 0.0f, 1.0f);\n        float _1063;\n        if (front)\n        {\n            _1063 = _1061 * _1061;\n        }\n        else\n        {\n            _1063 = 0.0f;\n        }\n        atten = _1063;\n        bool _1074 = _857 < 2.5f;\n        if ((_857 > 1.5f) && _1074)\n        {\n            int param_22 = _841 + 2;\n            float4 _1082 = fa_light_texel(param_22);\n            float _1092 = _1082.w;\n            int param_23 = _841 + 3;\n            float4 _1097 = fa_light_texel(param_23);\n            float _1098 = _1097.x;\n            float cos_inner = _1098;\n            if (_1098 > 1.5f)\n            {\n                cos_inner = lerp(_1092, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1092, cos_inner, dot(-l, normalize(_1082.xyz)));\n        }\n        if (_845 && (_857 < 1.5f))\n        {\n            int param_24 = _841 + 6;\n            float4 _1122 = fa_light_texel(param_24);\n            if (_1122.z > 0.5f)\n            {\n                float3 _1130 = -to_light;\n                int param_25 = _841 + 4;\n                int param_26 = _841 + 5;\n                float3 _1144 = fa_light_texel(param_25).xyz;\n                float3 _1148 = fa_light_texel(param_26).xyz;\n                float3 _1157 = float3(dot(_1130, _1144), dot(_1130, _1148), dot(_1130, cross(_1144, _1148)));\n                float3 param_27 = _1157;\n                int _1161 = fa_cube_face(param_27);\n                int param_28 = _1161;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1188 = float2(dot(_1157, cross(param_29, param_30)), dot(_1157, param_30)) / max(dot(_1157, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1192 = _1161 / 3;\n                float2 param_31 = _1122.xy + (float2(float(_1161 - (_1192 * 3)), float(_1192)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1188.x), 0.5f - (0.5f * _1188.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _841 + 7;\n            float4 _1222 = fa_light_texel(param_33);\n            if (_1222.z > 0.5f)\n            {\n                int param_34 = _841 + 2;\n                int param_35 = _841 + 4;\n                int param_36 = _841 + 5;\n                float2 param_37 = _1222.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_845 && _1074)\n            {\n                int param_42 = _841 + 6;\n                float4 _1269 = fa_light_texel(param_42);\n                int param_43 = _841 + 7;\n                float4 _1274 = fa_light_texel(param_43);\n                bool _1277 = _1269.z > 0.5f;\n                bool _1284;\n                if (!_1277)\n                {\n                    _1284 = _1274.z > 0.5f;\n                }\n                else\n                {\n                    _1284 = _1277;\n                }\n                if (_1284)\n                {\n                    int param_44 = _841 + 2;\n                    float4 _1291 = fa_light_texel(param_44);\n                    float3 _1295 = normalize(_1291.xyz);\n                    int param_45 = _841 + 4;\n                    float4 _1300 = fa_light_texel(param_45);\n                    int param_46 = _841 + 5;\n                    float4 _1305 = fa_light_texel(param_46);\n                    if (_1277)\n                    {\n                        float3 _1313 = -to_light;\n                        float _1320 = _1291.w;\n                        float _1336 = 0.5f / max(dot(_1313, _1295) * (sqrt(max(1.0f - (_1320 * _1320), 0.0f)) / max(_1320, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1269.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1313, _1300.xyz) * _1336), 0.5f - (dot(_1313, _1305.xyz) * _1336));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1274.z > 0.5f)\n                    {\n                        float2 param_49 = _1274.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1295;\n                        float3 param_52 = _1300.xyz;\n                        float3 param_53 = _1305.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _6662 = _854.xyz * atten;\n    if (_845)\n    {\n        _6662 *= fa_light_tint;\n    }\n    int _1405;\n    if (_869)\n    {\n        _1405 = 0;\n    }\n    else\n    {\n        _1405 = ((_857 > 1.5f) && (_857 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _6673 = { l, _6662, atten, 1.0f, dist, _1405 };\n    return _6673;\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _4394 = n < 0;\n    bool _4401;\n    if (!_4394)\n    {\n        _4401 = n >= fa_light_count();\n    }\n    else\n    {\n        _4401 = _4394;\n    }\n    if (_4401)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _4409 = fa_cl_light(param);\n    int param_1 = _4409;\n    float _4413 = fa_baked_keep(param_1);\n    if (_4413 <= 0.0f)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _4409;\n    float3 param_3 = i.world_pos;\n    float3 param_4 = i.world_normal;\n    LightSample _4429 = fa_light_sample_n(param_2, param_3, param_4);\n    LightSample _6705 = { _4429.direction, _4429.color * _4413, _4429.attenuation * _4413, _4429.shadow, _4429._distance, _4429.type };\n    return _6705;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _3372 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _3375 = _3372.w > 0.5f;\n    bool _3385;\n    if (_3375)\n    {\n        _3385 = abs(d - _3372.x) <= tol;\n    }\n    else\n    {\n        _3385 = _3375;\n    }\n    if (_3385)\n    {\n        best = min(best, mod(floor(_3372.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2187 = fa_shadow_depth(param, param_1);\n    float _2191;\n    if (conv.x < 0.5f)\n    {\n        _2191 = _2187;\n    }\n    else\n    {\n        _2191 = (conv.y * conv.z) / (conv.z - (_2187 * (conv.z - conv.y)));\n    }\n    return _2191;\n}\n\nfloat fa_shadow_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2237 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2243 = float2(cos(_2237), sin(_2237));\n    float2 dir = _2243;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2252;\n        if (k < 0.0f)\n        {\n            _2252 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2252 = k;\n        }\n        float _2271 = clamp((_2252 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2290 = sqrt((float(i) + 0.5f) * 0.0625f) * _2271;\n            float2 param_3 = uv + (dir * (_2140_fa_shadow_bias.zw * _2290));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2304 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2304 < (zr - (_2290 * plane)))\n            {\n                sum += _2304;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2332 = sum / cnt;\n        float _2342;\n        if (k < 0.0f)\n        {\n            _2342 = (-k) / max(_2332, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2342 = k;\n        }\n        radius = clamp(((max(zr - _2332, 0.0f) * unit) * _2342) / texel_m, 1.5f, 16.0f);\n        dir = _2243;\n    }\n    float lit = 0.0f;\n    int _2368 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2368; i_1++)\n    {\n        float _2387 = sqrt((float(i_1) + 0.5f) / float(_2368)) * radius;\n        float2 param_7 = uv + (dir * (_2140_fa_shadow_bias.zw * _2387));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2387 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2368);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2592 = _446_fa_pbr.z < 0.5f;\n    bool _2599;\n    if (!_2592)\n    {\n        _2599 = _2140_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2599 = _2592;\n    }\n    if (_2599)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2140_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2612 = fa_light_texel(param);\n    float _2613 = _2612.x;\n    if (_2613 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2622 = int(_2613 + 0.5f);\n    int param_1 = _2622;\n    float4 _2626 = fa_light_texel(param_1);\n    int param_2 = _2622 + 1;\n    float4 _2631 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2634 = _2626.y;\n    if (_2634 > 0.0f)\n    {\n        float _2651 = 1.0f - smoothstep(0.75f * _2634, _2634, length(world - _2140_fa_shadow_eye.xyz));\n        fade = _2651;\n        if (_2651 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2626.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2675 = (_2622 + 2) + (face * 6);\n    int param_4 = _2675;\n    int param_5 = _2675 + 1;\n    int param_6 = _2675 + 3;\n    float4 _2689 = fa_light_texel(param_6);\n    int param_7 = _2675 + 4;\n    float4 _2694 = fa_light_texel(param_7);\n    int param_8 = _2675 + 5;\n    float4 _2699 = fa_light_texel(param_8);\n    float _2711 = _2699.x * max(dot(_2689, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2716 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2739 = clamp(dot(n, _2689.xyz), -1.0f, 1.0f);\n    float _2758 = min(sqrt(1.0f - (_2739 * _2739)) / max(abs(dot(n, world - lpos)) / max(dot(_2689, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _2761 = _2631.y;\n    float _2763;\n    if (_2761 > 0.0f)\n    {\n        _2763 = _2761;\n    }\n    else\n    {\n        _2763 = 1.5f * _2711;\n    }\n    float4 _2783 = float4(world + (n * (_2763 * sqrt(1.0f - (_2716 * _2716)))), 1.0f);\n    float _2787 = dot(_2689, _2783);\n    float _2790 = _2699.y;\n    if (_2787 < _2790)\n    {\n        return 1.0f;\n    }\n    float2 _2805 = float2(dot(fa_light_texel(param_4), _2783), dot(fa_light_texel(param_5), _2783)) / _2787.xx;\n    float _2807 = _2805.x;\n    bool _2810 = _2807 < _2694.x;\n    bool _2819;\n    if (!_2810)\n    {\n        _2819 = _2807 > _2694.z;\n    }\n    else\n    {\n        _2819 = _2810;\n    }\n    bool _2828;\n    if (!_2819)\n    {\n        _2828 = _2805.y < _2694.y;\n    }\n    else\n    {\n        _2828 = _2819;\n    }\n    bool _2837;\n    if (!_2828)\n    {\n        _2837 = _2805.y > _2694.w;\n    }\n    else\n    {\n        _2837 = _2828;\n    }\n    if (_2837)\n    {\n        return 1.0f;\n    }\n    float _2843 = _2631.x;\n    float _2845;\n    if (_2843 > 0.0f)\n    {\n        _2845 = _2843;\n    }\n    else\n    {\n        _2845 = 1.5f * _2711;\n    }\n    float2 param_9 = _2805;\n    float4 param_10 = _2694;\n    float param_11 = _2787 - (_2845 * (1.0f + (0.5f * _2758)));\n    float param_12 = _2711;\n    float param_13 = 1.0f;\n    float param_14 = _2699.z * 0.25f;\n    float param_15 = (_2711 * min(_2758, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _2790, _2699.z);\n    int param_17 = int(_2626.z + 0.5f);\n    float param_18 = _2626.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _3405 = _446_fa_ct_b.w > 0.5f;\n    bool _3411;\n    if (_3405)\n    {\n        _3411 = _446_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3411 = _3405;\n    }\n    bool _3417;\n    if (_3411)\n    {\n        _3417 = _2140_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3417 = _3411;\n    }\n    if (_3417)\n    {\n        int param = (int(_2140_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3429 = fa_light_texel(param);\n        float _3430 = _3429.z;\n        if (_3430 > 0.5f)\n        {\n            traced = true;\n            float _3443 = dot(_446_fa_ct_fwd.xyz, world) + _446_fa_ct_fwd.w;\n            float _3449 = ((0.00200000009499490261077880859375f * _3443) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _3455 = float4(world, 1.0f);\n            float _3460 = dot(_446_fa_ct_vpw, _3455);\n            if (_3460 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3477 = float2(dot(_446_fa_ct_vpx, _3455), dot(_446_fa_ct_vpy, _3455)) / _3460.xx;\n                float _3482 = (_3477.x * 0.5f) + 0.5f;\n                float _3486;\n                if (_446_fa_ct_a.y > 0.5f)\n                {\n                    _3486 = (_3477.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3486 = 0.5f - (_3477.y * 0.5f);\n                }\n                bool _3502 = _3482 >= 0.0f;\n                bool _3508;\n                if (_3502)\n                {\n                    _3508 = _3482 < 1.0f;\n                }\n                else\n                {\n                    _3508 = _3502;\n                }\n                bool _3514;\n                if (_3508)\n                {\n                    _3514 = _3486 >= 0.0f;\n                }\n                else\n                {\n                    _3514 = _3508;\n                }\n                bool _3520;\n                if (_3514)\n                {\n                    _3520 = _3486 < 1.0f;\n                }\n                else\n                {\n                    _3520 = _3514;\n                }\n                if (_3520)\n                {\n                    int2 _3527 = int2(_446_fa_ct_a.zw);\n                    int2 _3538 = clamp(int2(float2(_3482, _3486) * _446_fa_ct_a.zw), int2(0, 0), _3527 - int2(1, 1));\n                    float _3542;\n                    if (_3430 < 1.5f)\n                    {\n                        _3542 = 1.0f;\n                    }\n                    else\n                    {\n                        _3542 = (_3430 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3557 = fa_screen_tex.Load(int3(_3538, 0));\n                    bool _3560 = _3557.w > 0.5f;\n                    bool _3570;\n                    if (_3560)\n                    {\n                        _3570 = abs(_3443 - _3557.x) <= _3449;\n                    }\n                    else\n                    {\n                        _3570 = _3560;\n                    }\n                    if (_3570)\n                    {\n                        best = mod(floor(_3557.z / _3542), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3538 + int2(-1, -1);\n                        int2 param_2 = _3527;\n                        float param_3 = _3443;\n                        float param_4 = _3449;\n                        float param_5 = _3542;\n                        float param_6 = best;\n                        float _3596 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3596;\n                        int2 param_7 = _3538 + int2(0, -1);\n                        int2 param_8 = _3527;\n                        float param_9 = _3443;\n                        float param_10 = _3449;\n                        float param_11 = _3542;\n                        float param_12 = _3596;\n                        float _3611 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3611;\n                        int2 param_13 = _3538 + int2(1, -1);\n                        int2 param_14 = _3527;\n                        float param_15 = _3443;\n                        float param_16 = _3449;\n                        float param_17 = _3542;\n                        float param_18 = _3611;\n                        float _3626 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3626;\n                        int2 param_19 = _3538 + int2(-1, 0);\n                        int2 param_20 = _3527;\n                        float param_21 = _3443;\n                        float param_22 = _3449;\n                        float param_23 = _3542;\n                        float param_24 = _3626;\n                        float _3641 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3641;\n                        int2 param_25 = _3538 + int2(1, 0);\n                        int2 param_26 = _3527;\n                        float param_27 = _3443;\n                        float param_28 = _3449;\n                        float param_29 = _3542;\n                        float param_30 = _3641;\n                        float _3656 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3656;\n                        int2 param_31 = _3538 + int2(-1, 1);\n                        int2 param_32 = _3527;\n                        float param_33 = _3443;\n                        float param_34 = _3449;\n                        float param_35 = _3542;\n                        float param_36 = _3656;\n                        float _3671 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3671;\n                        int2 param_37 = _3538 + int2(0, 1);\n                        int2 param_38 = _3527;\n                        float param_39 = _3443;\n                        float param_40 = _3449;\n                        float param_41 = _3542;\n                        float param_42 = _3671;\n                        float _3686 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3686;\n                        int2 param_43 = _3538 + int2(1, 1);\n                        int2 param_44 = _3527;\n                        float param_45 = _3443;\n                        float param_46 = _3449;\n                        float param_47 = _3542;\n                        float param_48 = _3686;\n                        float _3701 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3701;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _3704 = !traced;\n    bool _3711;\n    if (!_3704)\n    {\n        _3711 = _446_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3711 = _3704;\n    }\n    if (_3711)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2130;\n    if (i == 0)\n    {\n        _2130 = _2140_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2146;\n        if (i == 1)\n        {\n            _2146 = _2140_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2154;\n            if (i == 2)\n            {\n                _2154 = _2140_fa_shadow_split.z;\n            }\n            else\n            {\n                _2154 = _2140_fa_shadow_split.w;\n            }\n            _2146 = _2154;\n        }\n        _2130 = _2146;\n    }\n    return _2130;\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2433 = max(_2140_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2438 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2444 = sqrt(1.0f - (_2438 * _2438));\n    float _2452 = min(_2444 / max(_2438, 0.20000000298023223876953125f), 4.0f);\n    float _2457;\n    if (_2140_fa_shadow_bias.y > 0.0f)\n    {\n        _2457 = _2140_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2457 = 1.5f * _2140_fa_shadow_info[ci].x;\n    }\n    float4 _2482 = mul(float4(world + (n * (_2457 * _2444)), 1.0f), _2140_fa_shadow_mat[ci]);\n    float _2489 = _2482.x;\n    bool _2492 = _2489 < _2140_fa_shadow_rect[ci].x;\n    bool _2501;\n    if (!_2492)\n    {\n        _2501 = _2489 > _2140_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2501 = _2492;\n    }\n    bool _2510;\n    if (!_2501)\n    {\n        _2510 = _2482.y < _2140_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2510 = _2501;\n    }\n    bool _2519;\n    if (!_2510)\n    {\n        _2519 = _2482.y > _2140_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2519 = _2510;\n    }\n    bool _2526;\n    if (!_2519)\n    {\n        _2526 = _2482.z > 1.0f;\n    }\n    else\n    {\n        _2526 = _2519;\n    }\n    if (_2526)\n    {\n        return -1.0f;\n    }\n    float _2534;\n    if (_2140_fa_shadow_bias.x > 0.0f)\n    {\n        _2534 = _2140_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2534 = 1.5f * _2140_fa_shadow_info[ci].x;\n    }\n    float2 param = _2482.xy;\n    float4 param_1 = _2140_fa_shadow_rect[ci];\n    float param_2 = _2482.z - ((_2534 * (1.0f + (0.5f * _2452))) / _2433);\n    float param_3 = _2140_fa_shadow_info[ci].x;\n    float param_4 = _2433;\n    float param_5 = _2433 * 0.25f;\n    float param_6 = ((_2140_fa_shadow_info[ci].x * min(_2452, 3.0f)) * 0.5f) / _2433;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2140_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2140_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_446_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _2912 = int(_2140_fa_shadow_cfg.x + 0.5f);\n    if (_2912 < 1)\n    {\n        return 1.0f;\n    }\n    float _2927 = dot(world - _2140_fa_shadow_eye.xyz, _2140_fa_shadow_fwd.xyz);\n    int param = _2912 - 1;\n    if (_2927 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _2939 = _2912 > 1;\n    bool _2946;\n    if (_2939)\n    {\n        _2946 = _2927 > _2140_fa_shadow_split.x;\n    }\n    else\n    {\n        _2946 = _2939;\n    }\n    if (_2946)\n    {\n        ci = 1;\n    }\n    bool _2950 = _2912 > 2;\n    bool _2957;\n    if (_2950)\n    {\n        _2957 = _2927 > _2140_fa_shadow_split.y;\n    }\n    else\n    {\n        _2957 = _2950;\n    }\n    if (_2957)\n    {\n        ci = 2;\n    }\n    bool _2961 = _2912 > 3;\n    bool _2968;\n    if (_2961)\n    {\n        _2968 = _2927 > _2140_fa_shadow_split.z;\n    }\n    else\n    {\n        _2968 = _2961;\n    }\n    if (_2968)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _2979 = min(_2912, 4);\n    float _3020;\n    for (int c = ci; c < _2979; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _2999 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _2999;\n            break;\n        }\n        if (_2999 < 0.0f)\n        {\n            continue;\n        }\n        s = _2999;\n        ci = c;\n        if (_2140_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3020 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3020 = _2140_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3039 = _2140_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3020, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_2927 - (fa_shadow_split_at(param_7) - _3039)) / _3039, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3071;\n        if ((ci + 1) < _2912)\n        {\n            _3071 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3071 = 1.0f;\n        }\n        s = lerp(s, _3071, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _3179 = _446_fa_ct_b.y > 0.5f;\n    bool _3185;\n    if (_3179)\n    {\n        _3185 = _446_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3185 = _3179;\n    }\n    if (_3185)\n    {\n        float _3199 = dot(_446_fa_ct_fwd.xyz, fa_world_pos) + _446_fa_ct_fwd.w;\n        float4 _3207 = float4(fa_world_pos, 1.0f);\n        float _3213 = dot(_446_fa_ct_vpw, _3207);\n        if (_3213 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3232 = float2(dot(_446_fa_ct_vpx, _3207), dot(_446_fa_ct_vpy, _3207)) / _3213.xx;\n            float _3237 = (_3232.x * 0.5f) + 0.5f;\n            float _3241;\n            if (_446_fa_ct_a.y > 0.5f)\n            {\n                _3241 = (_3232.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3241 = 0.5f - (_3232.y * 0.5f);\n            }\n            bool _3257 = _3237 >= 0.0f;\n            bool _3263;\n            if (_3257)\n            {\n                _3263 = _3237 < 1.0f;\n            }\n            else\n            {\n                _3263 = _3257;\n            }\n            bool _3269;\n            if (_3263)\n            {\n                _3269 = _3241 >= 0.0f;\n            }\n            else\n            {\n                _3269 = _3263;\n            }\n            bool _3275;\n            if (_3269)\n            {\n                _3275 = _3241 < 1.0f;\n            }\n            else\n            {\n                _3275 = _3269;\n            }\n            if (_3275)\n            {\n                float4 _3300 = fa_screen_tex.Load(int3(clamp(int2(float2(_3237, _3241) * _446_fa_ct_a.zw), int2(0, 0), int2(_446_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3303 = _3300.w > 0.5f;\n                bool _3319;\n                if (_3303)\n                {\n                    _3319 = abs(_3199 - _3300.x) <= (((0.00200000009499490261077880859375f * _3199) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3319 = _3303;\n                }\n                if (_3319)\n                {\n                    rt_hit = true;\n                    rt_vis = _3300.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3326 = !rt_hit;\n    bool _3333;\n    if (!_3326)\n    {\n        _3333 = _446_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3333 = _3326;\n    }\n    if (_3333)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3349;\n        if (_446_fa_ct_b.z > 0.5f)\n        {\n            _3349 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3349 = rt_vis;\n        }\n        return _3349;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _4048 = _446_fa_ct_a.x < 0.5f;\n    bool _4055;\n    if (!_4048)\n    {\n        _4055 = _2140_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _4055 = _4048;\n    }\n    if (_4055)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2140_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _4068 = fa_light_texel(param);\n    float _4069 = _4068.y;\n    float len = _4069;\n    if (_4069 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _4081 = length(world - _446_fa_camera_pos.xyz);\n    float _4090 = 1.0f - smoothstep(0.5f * _446_fa_ct_b.x, _446_fa_ct_b.x, _4081);\n    if (_4090 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _4096 = len;\n    float _4099 = min(_4096, 0.89999997615814208984375f * dist);\n    len = _4099;\n    float _4105 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _4081);\n    float _4110 = _4105 + (0.5f * _4099);\n    float3 _4116 = world + (gn * _4105);\n    float _4118 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _4180;\n    for (int k = 0; k < 12; k++)\n    {\n        float _4134 = (float(k) + _4118) * 0.083333335816860198974609375f;\n        float3 _4142 = _4116 + (l * (_4134 * len));\n        float4 _4148 = float4(_4142, 1.0f);\n        float _4153 = dot(_446_fa_ct_vpw, _4148);\n        if (_4153 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _4171 = float2(dot(_446_fa_ct_vpx, _4148), dot(_446_fa_ct_vpy, _4148)) / _4153.xx;\n        float _4175 = _4171.x * 0.5f;\n        float _4176 = _4175 + 0.5f;\n        if (_446_fa_ct_a.y > 0.5f)\n        {\n            _4180 = (_4171.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _4180 = 0.5f - (_4171.y * 0.5f);\n        }\n        bool _4196 = _4176 < 0.0f;\n        bool _4203;\n        if (!_4196)\n        {\n            _4203 = _4176 >= 1.0f;\n        }\n        else\n        {\n            _4203 = _4196;\n        }\n        bool _4210;\n        if (!_4203)\n        {\n            _4210 = _4180 < 0.0f;\n        }\n        else\n        {\n            _4210 = _4203;\n        }\n        bool _4217;\n        if (!_4210)\n        {\n            _4217 = _4180 >= 1.0f;\n        }\n        else\n        {\n            _4217 = _4210;\n        }\n        if (_4217)\n        {\n            break;\n        }\n        float4 _4241 = fa_screen_tex.Load(int3(clamp(int2(float2(_4176, _4180) * _446_fa_ct_a.zw), int2(0, 0), int2(_446_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_4241.w < 0.5f)\n        {\n            continue;\n        }\n        float _4259 = (dot(_446_fa_ct_fwd.xyz, _4142) + _446_fa_ct_fwd.w) - _4241.x;\n        if ((_4259 > _4105) && (_4259 < _4110))\n        {\n            occ = max(occ, (1.0f - (_4134 * _4134)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_4176, 0.5f - _4175), min(_4180, 1.0f - _4180))));\n        }\n    }\n    return 1.0f - (occ * _4090);\n}\n\nfloat fa_light_shadow(int n, SurfaceInput i)\n{\n    bool _4444 = n < 0;\n    bool _4451;\n    if (!_4444)\n    {\n        _4451 = n >= fa_light_count();\n    }\n    else\n    {\n        _4451 = _4444;\n    }\n    if (_4451)\n    {\n        return 1.0f;\n    }\n    int param = n;\n    int _4458 = fa_cl_light(param);\n    float dist = 1000000000.0f;\n    float sh = 1.0f;\n    float3 l;\n    if ((n == 0) && (fa_cl_ndir >= 1))\n    {\n        int param_1 = 0;\n        float3 _4473 = normalize(fa_light_texel(param_1).xyz);\n        l = _4473;\n        float3 param_2 = i.world_normal;\n        float3 param_3 = _4473;\n        sh = fa_shadow_factor(param_2, param_3);\n    }\n    else\n    {\n        if (_4458 < fa_cl_ndir)\n        {\n            int param_4 = _4458;\n            int param_5 = fa_light_base(param_4);\n            l = normalize(fa_light_texel(param_5).xyz);\n        }\n        else\n        {\n            int param_6 = _4458;\n            int param_7 = fa_light_base(param_6);\n            float3 _4500 = fa_light_texel(param_7).xyz;\n            float3 _4505 = _4500 - i.world_pos;\n            float _4507 = length(_4505);\n            dist = _4507;\n            float3 _4512 = _4505 / max(_4507, 9.9999997473787516355514526367188e-05f).xxx;\n            l = _4512;\n            int param_8 = _4458;\n            float3 param_9 = _4500;\n            float3 param_10 = i.world_pos;\n            float3 param_11 = i.world_normal;\n            float3 param_12 = _4512;\n            sh = fa_shadow_local_rt(param_8, param_9, param_10, param_11, param_12);\n        }\n    }\n    if (_446_fa_ct_a.x > 0.5f)\n    {\n        int param_13 = _4458;\n        float3 param_14 = i.world_pos;\n        float3 param_15 = i.world_normal;\n        float3 param_16 = l;\n        float param_17 = dist;\n        sh *= fa_contact_shadow(param_13, param_14, param_15, param_16, param_17);\n    }\n    return sh;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _3838_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _3838_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_446_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _3830 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _3830;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_446_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _3896 = (1.0f - _446_fa_rpa_tile.w) - _446_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _3902 = _446_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_3896 > 0.0005000000237487256526947021484375f)\n    {\n        if (_3902)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _446_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _3896;\n            }\n        }\n        else\n        {\n            amb = _446_fa_ambient.xyz * _3896;\n        }\n    }\n    bool _3954 = _446_fa_rpa_tile.w > 0.0f;\n    if (_3954)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _446_fa_rpa_tile.xy;\n            float param_4 = _446_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _446_fa_rpa_tile.w);\n        }\n    }\n    bool _3985 = _446_fa_rpb_tile.w > 0.0f;\n    if (_3985)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _446_fa_rpb_tile.xy;\n            float param_7 = _446_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _446_fa_rpb_tile.w);\n        }\n    }\n    if ((_3902 || _3954) || _3985)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 lighting(SurfaceInput i, Surface s)\n{\n    float3 _4618 = normalize(s.normal);\n    float3 param = _4625_shadeColor.xyz;\n    float3 _4632 = toonShade;\n    float3 _4639 = (fa_param_color(param) * _4632) * lerp(1.0f.xxx, s.albedo, _4625_shadeFromBase.xxx);\n    float _4644 = clamp(_4625_shadingToony, 0.0f, 0.999000012874603271484375f);\n    float3 lit = 0.0f.xxx;\n    float3 direct = 0.0f.xxx;\n    int _4648 = fa_light_count();\n    float3 _4700;\n    for (int k = 0; k < _4648; k++)\n    {\n        int param_1 = k;\n        SurfaceInput param_2 = i;\n        LightSample _4663 = fa_light_unshadowed(param_1, param_2);\n        float _4679 = clamp((((dot(_4618, _4663.direction) + _4625_shadingShift) + 1.0f) - _4644) / (2.0f - (2.0f * _4644)), 0.0f, 1.0f);\n        float band = _4679;\n        if (_4679 > 0.0f)\n        {\n            int param_3 = k;\n            SurfaceInput param_4 = i;\n            band *= fa_light_shadow(param_3, param_4);\n        }\n        direct += (_4663.color * band);\n        if (_4663.type == 0)\n        {\n            _4700 = lerp(_4639, s.albedo, band.xxx);\n        }\n        else\n        {\n            _4700 = s.albedo * band;\n        }\n        lit += (_4700 * _4663.color);\n    }\n    float3 param_5 = _4618;\n    float3 param_6 = float3(0.0f, 1.0f, 0.0f);\n    float3 param_7 = float3(0.0f, -1.0f, 0.0f);\n    float3 _4740 = lerp(fa_ambient_light(param_5), (fa_ambient_light(param_6) + fa_ambient_light(param_7)) * 0.5f, _4625_ambientFlat.xxx) * s.occlusion;\n    float3 param_8 = _4625_matcapColor.xyz;\n    float3 param_9 = _4625_rimColor.xyz;\n    return (lit + (_4740 * s.albedo)) + (((fa_param_color(param_8) * toonMatcap) + (fa_param_color(param_9) * pow(clamp((1.0f - dot(_4618, i.view_dir)) + _4625_rimLift, 0.0f, 1.0f), max(_4625_rimPower, 0.001000000047497451305389404296875f)))) * (toonRim * lerp(1.0f.xxx, direct + _4740, _4625_rimLighting.xxx)));\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2140_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3099 = int(_2140_fa_shadow_cfg.x + 0.5f);\n    float _3109 = dot(world - _2140_fa_shadow_eye.xyz, _2140_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3114 = _3099 > 0;\n    bool _3123;\n    if (_3114)\n    {\n        int param = _3099 - 1;\n        _3123 = _3109 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3123 = _3114;\n    }\n    if (_3123)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3129 = _3099 > 1;\n        bool _3136;\n        if (_3129)\n        {\n            _3136 = _3109 > _2140_fa_shadow_split.x;\n        }\n        else\n        {\n            _3136 = _3129;\n        }\n        if (_3136)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3142 = _3099 > 2;\n        bool _3149;\n        if (_3142)\n        {\n            _3149 = _3109 > _2140_fa_shadow_split.y;\n        }\n        else\n        {\n            _3149 = _3142;\n        }\n        if (_3149)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3155 = _3099 > 3;\n        bool _3162;\n        if (_3155)\n        {\n            _3162 = _3109 > _2140_fa_shadow_split.z;\n        }\n        else\n        {\n            _3162 = _3155;\n        }\n        if (_3162)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _4859 = int2(frag) & int2(3, 3);\n    int _4862 = _4859.x;\n    int _4865 = _4859.y;\n    int _4866 = _4865 & 1;\n    int _4879 = _4865 >> 1;\n    return (float((4 * ((2 * ((_4862 & 1) ^ _4866)) + _4866)) + ((2 * ((_4862 >> 1) ^ _4879)) + _4879)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _4901 = _446_fa_retro.z > 0.5f;\n    if (_4901)\n    {\n        float3 param = c;\n        float3 _4906 = fa_linear_to_srgb(param);\n        c = _4906;\n    }\n    float _4911 = exp2(_446_fa_retro.x) - 1.0f;\n    float _4916;\n    if (_446_fa_retro.y > 0.5f)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _4916 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _4916 = 0.5f;\n    }\n    c = floor((c * _4911) + _4916.xxx) / _4911.xxx;\n    if (_4901)\n    {\n        float3 param_2 = c;\n        float3 _4942 = fa_srgb_to_linear(param_2);\n        c = _4942;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _6445 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _6445 = -_6445;\n    }\n    float2 param = fa_uv;\n    float2 _5987 = fa_retro_uv(param);\n    float4 _6448 = fa_vertex_color;\n    bool _5996 = fa_vertex_color.w < (-0.5f);\n    if (_5996)\n    {\n        _6448 = 1.0f.xxxx;\n    }\n    float3 _6007 = normalize(_446_fa_camera_pos.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _6458 = { fa_world_pos, _6445, fa_world_tangent, _5987, _6448, _6007, gl_FrontFacing };\n    SurfaceInput param_2 = _6458;\n    Surface _6015 = fa_standard_surface(param_2);\n    float3 _6476 = _6015.albedo;\n    float _6477 = _6015.alpha;\n    float3 _6478 = _6015.normal;\n    float _6479 = _6015.metallic;\n    float _6480 = _6015.roughness;\n    float _6481 = _6015.occlusion;\n    float3 _6482 = _6015.emission;\n    float _6483 = _6015.clearcoat;\n    float _6484 = _6015.clearcoat_roughness;\n    float3 _6485 = _6015.sheen_color;\n    float _6486 = _6015.sheen_roughness;\n    float _6487 = _6015.anisotropy;\n    float _6488 = _6015.anisotropy_rotation;\n    float _6489 = _6015.specular;\n    float _6490 = _6015.ior;\n    float3 _6491 = _6015.specular_color;\n    float _6492 = _6015.transmission;\n    float _6493 = _6015.thickness;\n    float3 _6494 = _6015.attenuation_color;\n    float _6495 = _6015.attenuation_distance;\n    float _6496 = _6015.hair;\n    float _6497 = _6015.hair_shift;\n    float _6498 = _6015.hair_secondary_shift;\n    float3 _6499 = _6015.hair_secondary_color;\n    float _6500 = _6015.hair_wrap;\n    float2 _6501 = _6015.hair_flow;\n    SurfaceInput _6466 = { fa_world_pos, _6445, fa_world_tangent, _5987, _6448, _6007, gl_FrontFacing };\n    SurfaceInput param_3 = _6466;\n    Surface param_4 = _6015;\n    surface(param_3, param_4);\n    _6476 = param_4.albedo;\n    _6477 = param_4.alpha;\n    _6478 = param_4.normal;\n    _6479 = param_4.metallic;\n    _6480 = param_4.roughness;\n    _6481 = param_4.occlusion;\n    _6482 = param_4.emission;\n    _6483 = param_4.clearcoat;\n    _6484 = param_4.clearcoat_roughness;\n    _6485 = param_4.sheen_color;\n    _6486 = param_4.sheen_roughness;\n    _6487 = param_4.anisotropy;\n    _6488 = param_4.anisotropy_rotation;\n    _6489 = param_4.specular;\n    _6490 = param_4.ior;\n    _6491 = param_4.specular_color;\n    _6492 = param_4.transmission;\n    _6493 = param_4.thickness;\n    _6494 = param_4.attenuation_color;\n    _6495 = param_4.attenuation_distance;\n    _6496 = param_4.hair;\n    _6497 = param_4.hair_shift;\n    _6498 = param_4.hair_secondary_shift;\n    _6499 = param_4.hair_secondary_color;\n    _6500 = param_4.hair_wrap;\n    _6501 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _6445;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _6476 = param_7;\n    _6478 = param_8;\n    if (_446_fa_emissive.w < 0.5f)\n    {\n        Surface _6607 = { _6476, _6477, _6478, _6479, _6480, _6481, _6482, _6483, _6484, _6485, _6486, _6487, _6488, _6489, _6490, _6491, _6492, _6493, _6494, _6495, _6496, _6497, _6498, _6499, _6500, _6501 };\n        Surface param_9 = _6607;\n        float3 param_10 = _6445;\n        fa_apply_weather(param_9, param_10);\n        _6476 = param_9.albedo;\n        _6477 = param_9.alpha;\n        _6478 = param_9.normal;\n        _6479 = param_9.metallic;\n        _6480 = param_9.roughness;\n        _6481 = param_9.occlusion;\n        _6482 = param_9.emission;\n        _6483 = param_9.clearcoat;\n        _6484 = param_9.clearcoat_roughness;\n        _6485 = param_9.sheen_color;\n        _6486 = param_9.sheen_roughness;\n        _6487 = param_9.anisotropy;\n        _6488 = param_9.anisotropy_rotation;\n        _6489 = param_9.specular;\n        _6490 = param_9.ior;\n        _6491 = param_9.specular_color;\n        _6492 = param_9.transmission;\n        _6493 = param_9.thickness;\n        _6494 = param_9.attenuation_color;\n        _6495 = param_9.attenuation_distance;\n        _6496 = param_9.hair;\n        _6497 = param_9.hair_shift;\n        _6498 = param_9.hair_secondary_shift;\n        _6499 = param_9.hair_secondary_color;\n        _6500 = param_9.hair_wrap;\n        _6501 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_5996)\n    {\n        float3 _6059;\n        if (_446_fa_retro.z > 0.5f)\n        {\n            float3 param_11 = fa_vertex_color.xyz;\n            float3 _6065 = fa_srgb_to_linear(param_11);\n            _6059 = _6065;\n        }\n        else\n        {\n            _6059 = fa_vertex_color.xyz;\n        }\n        result = _6059;\n    }\n    else\n    {\n        if (_446_fa_emissive.w > 0.5f)\n        {\n            result = _6476;\n        }\n        else\n        {\n            float3 _6084 = _6478;\n            float3 _6085 = normalize(_6084);\n            _6478 = _6085;\n            SurfaceInput _6474 = { fa_world_pos, _6445, fa_world_tangent, _5987, _6448, _6007, gl_FrontFacing };\n            SurfaceInput param_12 = _6474;\n            Surface _6660 = { _6476, _6477, _6085, _6479, _6480, _6481, _6482, _6483, _6484, _6485, _6486, _6487, _6488, _6489, _6490, _6491, _6492, _6493, _6494, _6495, _6496, _6497, _6498, _6499, _6500, _6501 };\n            Surface param_13 = _6660;\n            float3 _6096 = lighting(param_12, param_13);\n            result = _6096;\n        }\n    }\n    if (!_5996)\n    {\n        result += _6482;\n    }\n    float3 param_14 = result;\n    float3 param_15 = fa_world_pos;\n    result = fa_shadow_debug(param_14, param_15);\n    bool _6114 = _446_fa_fog.w > 0.0f;\n    bool _6121;\n    if (!_6114)\n    {\n        _6121 = _446_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _6121 = _6114;\n    }\n    if (_6121)\n    {\n        float3 _6130 = fa_world_pos - _446_fa_camera_pos.xyz;\n        float _6136 = dot(_6130, _446_fa_fog_c.xyz);\n        bool _6140 = _446_fa_fog_c.w > 0.5f;\n        float _6141;\n        if (_6140)\n        {\n            _6141 = _6136;\n        }\n        else\n        {\n            _6141 = length(_6130);\n        }\n        float _6153 = _6141 - _446_fa_fog_b.x;\n        if (_6153 > 0.0f)\n        {\n            float _6162 = _446_fa_fog.w * _6153;\n            float tau = _6162 * _6162;\n            if (_446_fa_fog_b.y > 0.0f)\n            {\n                float _6178;\n                if (_6140)\n                {\n                    _6178 = fa_world_pos.y - (_446_fa_fog_c.y * _6136);\n                }\n                else\n                {\n                    _6178 = _446_fa_camera_pos.y;\n                }\n                float _6199 = lerp(_6178, fa_world_pos.y, clamp(_446_fa_fog_b.x / _6141, 0.0f, 1.0f));\n                float _6203 = fa_world_pos.y - _6199;\n                float _6208 = _6199 - _446_fa_fog_b.z;\n                float _6213 = fa_world_pos.y - _446_fa_fog_b.z;\n                bool _6216 = _6208 <= 0.0f;\n                bool _6217 = !_6216;\n                bool _6223;\n                if (_6217)\n                {\n                    _6223 = _446_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _6223 = _6216;\n                }\n                float _6224;\n                if (_6223)\n                {\n                    _6224 = _446_fa_fog_b.y;\n                }\n                else\n                {\n                    _6224 = _446_fa_fog_b.y * exp(-min(_446_fa_fog_b.w * _6208, 80.0f));\n                }\n                bool _6251;\n                if (_6217)\n                {\n                    _6251 = _446_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _6251 = _6216;\n                }\n                float _6252;\n                if (_6251)\n                {\n                    _6252 = _446_fa_fog_b.y * _6208;\n                }\n                else\n                {\n                    _6252 = (_446_fa_fog_b.y * (1.0f - exp(-min(_446_fa_fog_b.w * _6208, 80.0f)))) / _446_fa_fog_b.w;\n                }\n                bool _6277 = _6213 <= 0.0f;\n                bool _6284;\n                if (!_6277)\n                {\n                    _6284 = _446_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _6284 = _6277;\n                }\n                float _6285;\n                if (_6284)\n                {\n                    _6285 = _446_fa_fog_b.y * _6213;\n                }\n                else\n                {\n                    _6285 = (_446_fa_fog_b.y * (1.0f - exp(-min(_446_fa_fog_b.w * _6213, 80.0f)))) / _446_fa_fog_b.w;\n                }\n                float _6312;\n                if (abs(_6203) < 0.001000000047497451305389404296875f)\n                {\n                    _6312 = _6224;\n                }\n                else\n                {\n                    _6312 = (_6285 - _6252) / _6203;\n                }\n                tau += (_6153 * max(_6312, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_446_fa_retro.w > 0.5f)\n            {\n                f = clamp((_6141 - _446_fa_retro_b.x) / max(_446_fa_retro_b.y - _446_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _446_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_446_fa_retro.x > 0.0f)\n    {\n        float3 param_16 = result;\n        float3 _6382 = fa_retro_depth(param_16);\n        result = _6382;\n    }\n    fa_frag_color = float4(result, _6477);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 256,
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
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_446",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2140",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_4625",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _99_fa_view_proj : packoffset(c0);\n    row_major float4x4 _99_fa_light_vp : packoffset(c4);\n    float4 _99_fa_uv_scale : packoffset(c8);\n    float4 _99_fa_time : packoffset(c9);\n    float4 _99_fa_lm_so : packoffset(c10);\n    float4 _99_fa_retro : packoffset(c11);\n    float4 _99_fa_weather : packoffset(c12);\n    float4 _99_fa_weather2 : packoffset(c13);\n    float4 _99_fa_wind_a : packoffset(c14);\n    float4 _99_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _307_ambientFlat : packoffset(c0);\n    float _307_fa_pad0 : packoffset(c0.y);\n    float _307_fa_pad1 : packoffset(c0.z);\n    float _307_fa_pad2 : packoffset(c0.w);\n    float4 _307_matcapColor : packoffset(c1);\n    float4 _307_outlineColor : packoffset(c2);\n    float _307_outlineWidth : packoffset(c3);\n    float _307_fa_pad3 : packoffset(c3.y);\n    float _307_fa_pad4 : packoffset(c3.z);\n    float _307_fa_pad5 : packoffset(c3.w);\n    float4 _307_rimColor : packoffset(c4);\n    float _307_rimLift : packoffset(c5);\n    float _307_fa_pad6 : packoffset(c5.y);\n    float _307_fa_pad7 : packoffset(c5.z);\n    float _307_fa_pad8 : packoffset(c5.w);\n    float _307_rimLighting : packoffset(c6);\n    float _307_fa_pad9 : packoffset(c6.y);\n    float _307_fa_pad10 : packoffset(c6.z);\n    float _307_fa_pad11 : packoffset(c6.w);\n    float _307_rimPower : packoffset(c7);\n    float _307_fa_pad12 : packoffset(c7.y);\n    float _307_fa_pad13 : packoffset(c7.z);\n    float _307_fa_pad14 : packoffset(c7.w);\n    float4 _307_shadeColor : packoffset(c8);\n    float _307_shadeFromBase : packoffset(c9);\n    float _307_fa_pad15 : packoffset(c9.y);\n    float _307_fa_pad16 : packoffset(c9.z);\n    float _307_fa_pad17 : packoffset(c9.w);\n    float _307_shadingShift : packoffset(c10);\n    float _307_fa_pad18 : packoffset(c10.y);\n    float _307_fa_pad19 : packoffset(c10.z);\n    float _307_fa_pad20 : packoffset(c10.w);\n    float _307_shadingToony : packoffset(c11);\n    float _307_fa_pad21 : packoffset(c11.y);\n    float _307_fa_pad22 : packoffset(c11.z);\n    float _307_fa_pad23 : packoffset(c11.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _389_fa_skin_info : packoffset(c0);\n    float4 _389_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _179 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_179 >> 16) & 255), float((_179 >> 8) & 255), float(_179 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _392 = int(_389_fa_skin_info.y);\n    return (_392 == (-2)) ? fa_anim_header : _392;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _402 = fa_morph_header();\n    if (_402 < 0)\n    {\n        return;\n    }\n    int param = _402;\n    float4 _411 = fa_pal_texel(param);\n    int _417 = min(int(_411.x), 64);\n    int _421 = int(_411.y);\n    int _426 = max(int(_411.z), 1);\n    int _430 = int(_411.w);\n    int _433 = _430 & 1;\n    int _434 = 1 + _433;\n    int _438 = _434 + ((_430 >> 1) & 1);\n    if (gl_VertexIndex >= _421)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _478;\n    for (int i = 0; i < _417; i++)\n    {\n        int param_1 = (_402 + 1) + (i >> 1);\n        float4 _473 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _478 = _473.xy;\n        }\n        else\n        {\n            _478 = _473.zw;\n        }\n        int _496 = ((int(_478.x) * _421) + gl_VertexIndex) * _438;\n        int param_2 = _496;\n        int param_3 = _426;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _478.y);\n        if (shading)\n        {\n            if (_433 != 0)\n            {\n                int param_4 = _496 + 1;\n                int param_5 = _426;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _478.y);\n            }\n            if ((_430 & 2) != 0)\n            {\n                int param_6 = _496 + _434;\n                int param_7 = _426;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _478.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _555 = tangent;\n    float3 _557 = _555.xyz + dt;\n    tangent.x = _557.x;\n    tangent.y = _557.y;\n    tangent.z = _557.z;\n    bool _571;\n    if (shading)\n    {\n        _571 = int(_389_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _571 = shading;\n    }\n    if (_571)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_430 & 2) != 0)\n        {\n            float4 _587 = tangent;\n            float4 _589 = tangent;\n            float4 _594 = tangent;\n            float3 _596 = _594.xyz * rsqrt(max(dot(_587.xyz, _589.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _596.x;\n            tangent.y = _596.y;\n            tangent.z = _596.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _228 = cross(model[1].xyz, model[2].xyz);\n    float _232 = (dot(model[0].xyz, _228) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _809 = { mul(float4(position, 1.0f), model).xyz, (((_228 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _232, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _232), texcoord0 * _99_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _809;\n}\n\nfloat4 fa_outline_hull(VertexData v, float4 clip, inout float3 world)\n{\n    float _311 = max(_307_outlineWidth, 0.0f);\n    float _315 = length(v.world_normal);\n    if ((_311 <= 0.0f) || (_315 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / _315.xxx) * _311);\n    return mul(float4(world, 1.0f), _99_fa_view_proj);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _107 = _99_fa_retro.x > 0.0f;\n    bool _114;\n    if (_107)\n    {\n        _114 = p.w > 0.0f;\n    }\n    else\n    {\n        _114 = _107;\n    }\n    if (_114)\n    {\n        float2 _128 = float2(_99_fa_retro.x * _99_fa_retro.y, _99_fa_retro.x) * 0.5f;\n        float4 _129 = p;\n        float _132 = p.w;\n        float _143 = p.w;\n        float2 _144 = (floor(((_129.xy / _132.xx) * _128) + 0.5f.xx) / _128) * _143;\n        p.x = _144.x;\n        p.y = _144.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _156;\n    if (_99_fa_retro.z > 0.5f)\n    {\n        _156 = uv * p.w;\n    }\n    else\n    {\n        _156 = uv;\n    }\n    return _156;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _628 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _816 = _628.world_pos;\n    fa_world_pos = _816;\n    fa_world_normal = _628.world_normal;\n    fa_world_tangent = _628.world_tangent;\n    fa_vertex_color = _628.color;\n    float4 clip = mul(float4(_816, 1.0f), _99_fa_view_proj);\n    if (_99_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _628;\n        float4 param_7 = clip;\n        float3 param_8 = _816;\n        float4 _670 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _670;\n        fa_vertex_color = float4(_307_outlineColor.xyz, -1.0f);\n    }\n    float4 param_9 = clip;\n    float4 _681 = fa_retro_snap(param_9);\n    clip = _681;\n    float2 param_10 = _628.uv;\n    float4 param_11 = _681;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 256,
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
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_446",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2140",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_4625",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _89_fa_view_proj : packoffset(c0);\n    row_major float4x4 _89_fa_light_vp : packoffset(c4);\n    float4 _89_fa_uv_scale : packoffset(c8);\n    float4 _89_fa_time : packoffset(c9);\n    float4 _89_fa_lm_so : packoffset(c10);\n    float4 _89_fa_retro : packoffset(c11);\n    float4 _89_fa_weather : packoffset(c12);\n    float4 _89_fa_weather2 : packoffset(c13);\n    float4 _89_fa_wind_a : packoffset(c14);\n    float4 _89_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _296_ambientFlat : packoffset(c0);\n    float _296_fa_pad0 : packoffset(c0.y);\n    float _296_fa_pad1 : packoffset(c0.z);\n    float _296_fa_pad2 : packoffset(c0.w);\n    float4 _296_matcapColor : packoffset(c1);\n    float4 _296_outlineColor : packoffset(c2);\n    float _296_outlineWidth : packoffset(c3);\n    float _296_fa_pad3 : packoffset(c3.y);\n    float _296_fa_pad4 : packoffset(c3.z);\n    float _296_fa_pad5 : packoffset(c3.w);\n    float4 _296_rimColor : packoffset(c4);\n    float _296_rimLift : packoffset(c5);\n    float _296_fa_pad6 : packoffset(c5.y);\n    float _296_fa_pad7 : packoffset(c5.z);\n    float _296_fa_pad8 : packoffset(c5.w);\n    float _296_rimLighting : packoffset(c6);\n    float _296_fa_pad9 : packoffset(c6.y);\n    float _296_fa_pad10 : packoffset(c6.z);\n    float _296_fa_pad11 : packoffset(c6.w);\n    float _296_rimPower : packoffset(c7);\n    float _296_fa_pad12 : packoffset(c7.y);\n    float _296_fa_pad13 : packoffset(c7.z);\n    float _296_fa_pad14 : packoffset(c7.w);\n    float4 _296_shadeColor : packoffset(c8);\n    float _296_shadeFromBase : packoffset(c9);\n    float _296_fa_pad15 : packoffset(c9.y);\n    float _296_fa_pad16 : packoffset(c9.z);\n    float _296_fa_pad17 : packoffset(c9.w);\n    float _296_shadingShift : packoffset(c10);\n    float _296_fa_pad18 : packoffset(c10.y);\n    float _296_fa_pad19 : packoffset(c10.z);\n    float _296_fa_pad20 : packoffset(c10.w);\n    float _296_shadingToony : packoffset(c11);\n    float _296_fa_pad21 : packoffset(c11.y);\n    float _296_fa_pad22 : packoffset(c11.z);\n    float _296_fa_pad23 : packoffset(c11.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _400_fa_skin_info : packoffset(c0);\n    float4 _400_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _168 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_168 >> 16) & 255), float((_168 >> 8) & 255), float(_168 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _366 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _366) & 65535u);\n    return float((weights[i >> 1] >> _366) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_400_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _413 = int(_400_fa_skin_layout.x);\n    if (_413 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _430 = asfloat(weights[i]);\n            int _443 = base + ((int(joints[i]) + ((_430 < 0.0f) ? 256 : 0)) * 3);\n            float _446 = abs(_430);\n            int param = _443;\n            r0 += (fa_pal_texel(param) * _446);\n            int param_1 = _443 + 1;\n            r1 += (fa_pal_texel(param_1) * _446);\n            int param_2 = _443 + 2;\n            r2 += (fa_pal_texel(param_2) * _446);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _413)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _497 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_497 == 0.0f)\n            {\n                break;\n            }\n            int _508 = base + (param_6 * 3);\n            total += _497;\n            int param_7 = _508;\n            r0 += (fa_pal_texel(param_7) * _497);\n            int param_8 = _508 + 1;\n            r1 += (fa_pal_texel(param_8) * _497);\n            int param_9 = _508 + 2;\n            r2 += (fa_pal_texel(param_9) * _497);\n        }\n        if ((_413 < 8) && (total > 0.0f))\n        {\n            float4 _546 = total.xxxx;\n            r0 /= _546;\n            r1 /= _546;\n            r2 /= _546;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _217 = cross(model[1].xyz, model[2].xyz);\n    float _221 = (dot(model[0].xyz, _217) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _796 = { mul(float4(position, 1.0f), model).xyz, (((_217 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _221, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _221), texcoord0 * _89_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _796;\n}\n\nfloat4 fa_outline_hull(VertexData v, float4 clip, inout float3 world)\n{\n    float _300 = max(_296_outlineWidth, 0.0f);\n    float _304 = length(v.world_normal);\n    if ((_300 <= 0.0f) || (_304 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / _304.xxx) * _300);\n    return mul(float4(world, 1.0f), _89_fa_view_proj);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _96 = _89_fa_retro.x > 0.0f;\n    bool _103;\n    if (_96)\n    {\n        _103 = p.w > 0.0f;\n    }\n    else\n    {\n        _103 = _96;\n    }\n    if (_103)\n    {\n        float2 _117 = float2(_89_fa_retro.x * _89_fa_retro.y, _89_fa_retro.x) * 0.5f;\n        float4 _118 = p;\n        float _121 = p.w;\n        float _132 = p.w;\n        float2 _133 = (floor(((_118.xy / _121.xx) * _117) + 0.5f.xx) / _117) * _132;\n        p.x = _133.x;\n        p.y = _133.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _145;\n    if (_89_fa_retro.z > 0.5f)\n    {\n        _145 = uv * p.w;\n    }\n    else\n    {\n        _145 = uv;\n    }\n    return _145;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _620 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _803 = _620.world_pos;\n    fa_world_pos = _803;\n    fa_world_normal = _620.world_normal;\n    fa_world_tangent = _620.world_tangent;\n    fa_vertex_color = _620.color;\n    float4 clip = mul(float4(_803, 1.0f), _89_fa_view_proj);\n    if (_89_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _620;\n        float4 param_7 = clip;\n        float3 param_8 = _803;\n        float4 _662 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _662;\n        fa_vertex_color = float4(_296_outlineColor.xyz, -1.0f);\n    }\n    float4 param_9 = clip;\n    float4 _673 = fa_retro_snap(param_9);\n    clip = _673;\n    float2 param_10 = _620.uv;\n    float4 param_11 = _673;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _755 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_755, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 256,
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
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_446",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2140",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_4625",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _115_fa_view_proj : packoffset(c0);\n    row_major float4x4 _115_fa_light_vp : packoffset(c4);\n    float4 _115_fa_uv_scale : packoffset(c8);\n    float4 _115_fa_time : packoffset(c9);\n    float4 _115_fa_lm_so : packoffset(c10);\n    float4 _115_fa_retro : packoffset(c11);\n    float4 _115_fa_weather : packoffset(c12);\n    float4 _115_fa_weather2 : packoffset(c13);\n    float4 _115_fa_wind_a : packoffset(c14);\n    float4 _115_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _322_ambientFlat : packoffset(c0);\n    float _322_fa_pad0 : packoffset(c0.y);\n    float _322_fa_pad1 : packoffset(c0.z);\n    float _322_fa_pad2 : packoffset(c0.w);\n    float4 _322_matcapColor : packoffset(c1);\n    float4 _322_outlineColor : packoffset(c2);\n    float _322_outlineWidth : packoffset(c3);\n    float _322_fa_pad3 : packoffset(c3.y);\n    float _322_fa_pad4 : packoffset(c3.z);\n    float _322_fa_pad5 : packoffset(c3.w);\n    float4 _322_rimColor : packoffset(c4);\n    float _322_rimLift : packoffset(c5);\n    float _322_fa_pad6 : packoffset(c5.y);\n    float _322_fa_pad7 : packoffset(c5.z);\n    float _322_fa_pad8 : packoffset(c5.w);\n    float _322_rimLighting : packoffset(c6);\n    float _322_fa_pad9 : packoffset(c6.y);\n    float _322_fa_pad10 : packoffset(c6.z);\n    float _322_fa_pad11 : packoffset(c6.w);\n    float _322_rimPower : packoffset(c7);\n    float _322_fa_pad12 : packoffset(c7.y);\n    float _322_fa_pad13 : packoffset(c7.z);\n    float _322_fa_pad14 : packoffset(c7.w);\n    float4 _322_shadeColor : packoffset(c8);\n    float _322_shadeFromBase : packoffset(c9);\n    float _322_fa_pad15 : packoffset(c9.y);\n    float _322_fa_pad16 : packoffset(c9.z);\n    float _322_fa_pad17 : packoffset(c9.w);\n    float _322_shadingShift : packoffset(c10);\n    float _322_fa_pad18 : packoffset(c10.y);\n    float _322_fa_pad19 : packoffset(c10.z);\n    float _322_fa_pad20 : packoffset(c10.w);\n    float _322_shadingToony : packoffset(c11);\n    float _322_fa_pad21 : packoffset(c11.y);\n    float _322_fa_pad22 : packoffset(c11.z);\n    float _322_fa_pad23 : packoffset(c11.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _426_fa_skin_info : packoffset(c0);\n    float4 _426_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _194 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_194 >> 16) & 255), float((_194 >> 8) & 255), float(_194 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _651 = int(_426_fa_skin_info.y);\n    return (_651 == (-2)) ? fa_anim_header : _651;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _661 = fa_morph_header();\n    if (_661 < 0)\n    {\n        return;\n    }\n    int param = _661;\n    float4 _670 = fa_pal_texel(param);\n    int _676 = min(int(_670.x), 64);\n    int _680 = int(_670.y);\n    int _685 = max(int(_670.z), 1);\n    int _689 = int(_670.w);\n    int _692 = _689 & 1;\n    int _693 = 1 + _692;\n    int _697 = _693 + ((_689 >> 1) & 1);\n    if (gl_VertexIndex >= _680)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _737;\n    for (int i = 0; i < _676; i++)\n    {\n        int param_1 = (_661 + 1) + (i >> 1);\n        float4 _732 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _737 = _732.xy;\n        }\n        else\n        {\n            _737 = _732.zw;\n        }\n        int _755 = ((int(_737.x) * _680) + gl_VertexIndex) * _697;\n        int param_2 = _755;\n        int param_3 = _685;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _737.y);\n        if (shading)\n        {\n            if (_692 != 0)\n            {\n                int param_4 = _755 + 1;\n                int param_5 = _685;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _737.y);\n            }\n            if ((_689 & 2) != 0)\n            {\n                int param_6 = _755 + _693;\n                int param_7 = _685;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _737.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _814 = tangent;\n    float3 _816 = _814.xyz + dt;\n    tangent.x = _816.x;\n    tangent.y = _816.y;\n    tangent.z = _816.z;\n    bool _830;\n    if (shading)\n    {\n        _830 = int(_426_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _830 = shading;\n    }\n    if (_830)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_689 & 2) != 0)\n        {\n            float4 _846 = tangent;\n            float4 _848 = tangent;\n            float4 _853 = tangent;\n            float3 _855 = _853.xyz * rsqrt(max(dot(_846.xyz, _848.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _855.x;\n            tangent.y = _855.y;\n            tangent.z = _855.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _392 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _392) & 65535u);\n    return float((weights[i >> 1] >> _392) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_426_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _439 = int(_426_fa_skin_layout.x);\n    if (_439 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _456 = asfloat(weights[i]);\n            int _469 = base + ((int(joints[i]) + ((_456 < 0.0f) ? 256 : 0)) * 3);\n            float _472 = abs(_456);\n            int param = _469;\n            r0 += (fa_pal_texel(param) * _472);\n            int param_1 = _469 + 1;\n            r1 += (fa_pal_texel(param_1) * _472);\n            int param_2 = _469 + 2;\n            r2 += (fa_pal_texel(param_2) * _472);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _439)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _523 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_523 == 0.0f)\n            {\n                break;\n            }\n            int _534 = base + (param_6 * 3);\n            total += _523;\n            int param_7 = _534;\n            r0 += (fa_pal_texel(param_7) * _523);\n            int param_8 = _534 + 1;\n            r1 += (fa_pal_texel(param_8) * _523);\n            int param_9 = _534 + 2;\n            r2 += (fa_pal_texel(param_9) * _523);\n        }\n        if ((_439 < 8) && (total > 0.0f))\n        {\n            float4 _572 = total.xxxx;\n            r0 /= _572;\n            r1 /= _572;\n            r2 /= _572;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _243 = cross(model[1].xyz, model[2].xyz);\n    float _247 = (dot(model[0].xyz, _243) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1078 = { mul(float4(position, 1.0f), model).xyz, (((_243 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _247, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _247), texcoord0 * _115_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1078;\n}\n\nfloat4 fa_outline_hull(VertexData v, float4 clip, inout float3 world)\n{\n    float _326 = max(_322_outlineWidth, 0.0f);\n    float _330 = length(v.world_normal);\n    if ((_326 <= 0.0f) || (_330 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / _330.xxx) * _326);\n    return mul(float4(world, 1.0f), _115_fa_view_proj);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _122 = _115_fa_retro.x > 0.0f;\n    bool _129;\n    if (_122)\n    {\n        _129 = p.w > 0.0f;\n    }\n    else\n    {\n        _129 = _122;\n    }\n    if (_129)\n    {\n        float2 _143 = float2(_115_fa_retro.x * _115_fa_retro.y, _115_fa_retro.x) * 0.5f;\n        float4 _144 = p;\n        float _147 = p.w;\n        float _158 = p.w;\n        float2 _159 = (floor(((_144.xy / _147.xx) * _143) + 0.5f.xx) / _143) * _158;\n        p.x = _159.x;\n        p.y = _159.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _171;\n    if (_115_fa_retro.z > 0.5f)\n    {\n        _171 = uv * p.w;\n    }\n    else\n    {\n        _171 = uv;\n    }\n    return _171;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _887 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1085 = _887.world_pos;\n    fa_world_pos = _1085;\n    fa_world_normal = _887.world_normal;\n    fa_world_tangent = _887.world_tangent;\n    fa_vertex_color = _887.color;\n    float4 clip = mul(float4(_1085, 1.0f), _115_fa_view_proj);\n    if (_115_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _887;\n        float4 param_7 = clip;\n        float3 param_8 = _1085;\n        float4 _929 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _929;\n        fa_vertex_color = float4(_322_outlineColor.xyz, -1.0f);\n    }\n    float4 param_9 = clip;\n    float4 _940 = fa_retro_snap(param_9);\n    clip = _940;\n    float2 param_10 = _887.uv;\n    float4 param_11 = _940;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1042 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1042, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 256,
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
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_446",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2140",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_4625",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _85_fa_view_proj : packoffset(c0);\n    row_major float4x4 _85_fa_light_vp : packoffset(c4);\n    float4 _85_fa_uv_scale : packoffset(c8);\n    float4 _85_fa_time : packoffset(c9);\n    float4 _85_fa_lm_so : packoffset(c10);\n    float4 _85_fa_retro : packoffset(c11);\n    float4 _85_fa_weather : packoffset(c12);\n    float4 _85_fa_weather2 : packoffset(c13);\n    float4 _85_fa_wind_a : packoffset(c14);\n    float4 _85_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _298_ambientFlat : packoffset(c0);\n    float _298_fa_pad0 : packoffset(c0.y);\n    float _298_fa_pad1 : packoffset(c0.z);\n    float _298_fa_pad2 : packoffset(c0.w);\n    float4 _298_matcapColor : packoffset(c1);\n    float4 _298_outlineColor : packoffset(c2);\n    float _298_outlineWidth : packoffset(c3);\n    float _298_fa_pad3 : packoffset(c3.y);\n    float _298_fa_pad4 : packoffset(c3.z);\n    float _298_fa_pad5 : packoffset(c3.w);\n    float4 _298_rimColor : packoffset(c4);\n    float _298_rimLift : packoffset(c5);\n    float _298_fa_pad6 : packoffset(c5.y);\n    float _298_fa_pad7 : packoffset(c5.z);\n    float _298_fa_pad8 : packoffset(c5.w);\n    float _298_rimLighting : packoffset(c6);\n    float _298_fa_pad9 : packoffset(c6.y);\n    float _298_fa_pad10 : packoffset(c6.z);\n    float _298_fa_pad11 : packoffset(c6.w);\n    float _298_rimPower : packoffset(c7);\n    float _298_fa_pad12 : packoffset(c7.y);\n    float _298_fa_pad13 : packoffset(c7.z);\n    float _298_fa_pad14 : packoffset(c7.w);\n    float4 _298_shadeColor : packoffset(c8);\n    float _298_shadeFromBase : packoffset(c9);\n    float _298_fa_pad15 : packoffset(c9.y);\n    float _298_fa_pad16 : packoffset(c9.z);\n    float _298_fa_pad17 : packoffset(c9.w);\n    float _298_shadingShift : packoffset(c10);\n    float _298_fa_pad18 : packoffset(c10.y);\n    float _298_fa_pad19 : packoffset(c10.z);\n    float _298_fa_pad20 : packoffset(c10.w);\n    float _298_shadingToony : packoffset(c11);\n    float _298_fa_pad21 : packoffset(c11.y);\n    float _298_fa_pad22 : packoffset(c11.z);\n    float _298_fa_pad23 : packoffset(c11.w);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _397_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _397_fa_vel_prev_vp : packoffset(c4);\n    float4 _397_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _166 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_166 >> 16) & 255), float((_166 >> 8) & 255), float(_166 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _85_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _221 = cross(model[1].xyz, model[2].xyz);\n    float _225 = (dot(model[0].xyz, _221) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _683 = { mul(float4(position, 1.0f), model).xyz, (((_221 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _225, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _225), texcoord0 * _85_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _683;\n}\n\nfloat4 fa_outline_hull(VertexData v, float4 clip, inout float3 world)\n{\n    float _302 = max(_298_outlineWidth, 0.0f);\n    float _306 = length(v.world_normal);\n    if ((_302 <= 0.0f) || (_306 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / _306.xxx) * _302);\n    return mul(float4(world, 1.0f), _85_fa_view_proj);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _93 = _85_fa_retro.x > 0.0f;\n    bool _100;\n    if (_93)\n    {\n        _100 = p.w > 0.0f;\n    }\n    else\n    {\n        _100 = _93;\n    }\n    if (_100)\n    {\n        float2 _114 = float2(_85_fa_retro.x * _85_fa_retro.y, _85_fa_retro.x) * 0.5f;\n        float4 _115 = p;\n        float _118 = p.w;\n        float _129 = p.w;\n        float2 _130 = (floor(((_115.xy / _118.xx) * _114) + 0.5f.xx) / _114) * _129;\n        p.x = _130.x;\n        p.y = _130.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _142;\n    if (_85_fa_retro.z > 0.5f)\n    {\n        _142 = uv * p.w;\n    }\n    else\n    {\n        _142 = uv;\n    }\n    return _142;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _401;\n    if (has_prev)\n    {\n        _401 = _397_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _401 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _416 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _690 = _416.world_pos;\n    float4 _426 = float4(_690, 1.0f);\n    fa_world_pos = _690;\n    fa_world_normal = _416.world_normal;\n    fa_world_tangent = _416.world_tangent;\n    fa_vertex_color = _416.color;\n    float4 clip = mul(_426, _85_fa_view_proj);\n    float3 seen = _690;\n    if (_85_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _416;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _461 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _461;\n        fa_vertex_color = 1.0f.xxxx;\n    }\n    float4 param_9 = clip;\n    float4 _466 = fa_retro_snap(param_9);\n    clip = _466;\n    float2 param_10 = _416.uv;\n    float4 param_11 = _466;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -mul(float4(seen, 1.0f), _85_fa_light_vp).z;\n    fa_pre_r0 = float3(_85_fa_light_vp[0].x, _85_fa_light_vp[1].x, _85_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_85_fa_light_vp[0].y, _85_fa_light_vp[1].y, _85_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_85_fa_light_vp[0].z, _85_fa_light_vp[1].z, _85_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_401)\n    {\n        float4 _530 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_426, _397_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_690 + mul(_530, fa_prev_model()).xyz) - mul(_530, model).xyz, 1.0f), _397_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _193_fa_camera_pos : packoffset(c0);\n    float4 _193_fa_ambient : packoffset(c1);\n    float4 _193_fa_base_color : packoffset(c2);\n    float4 _193_fa_emissive : packoffset(c3);\n    float4 _193_fa_model_emissive : packoffset(c4);\n    float4 _193_fa_pbr : packoffset(c5);\n    float4 _193_fa_maps : packoffset(c6);\n    float4 _193_fa_fog : packoffset(c7);\n    float4 _193_fa_fog_b : packoffset(c8);\n    float4 _193_fa_fog_c : packoffset(c9);\n    float4 _193_fa_counts : packoffset(c10);\n    float4 _193_fa_env_sky : packoffset(c11);\n    float4 _193_fa_env_horizon : packoffset(c12);\n    float4 _193_fa_time : packoffset(c13);\n    float4 _193_fa_cl_vpx : packoffset(c14);\n    float4 _193_fa_cl_vpy : packoffset(c15);\n    float4 _193_fa_cl_vpw : packoffset(c16);\n    float4 _193_fa_cl_fwd : packoffset(c17);\n    float4 _193_fa_cl_grid : packoffset(c18);\n    float4 _193_fa_cl_info : packoffset(c19);\n    float4 _193_fa_layers_a : packoffset(c20);\n    float4 _193_fa_layers_b : packoffset(c21);\n    float4 _193_fa_layers_c : packoffset(c22);\n    float4 _193_fa_layers_d : packoffset(c23);\n    float4 _193_fa_ct_a : packoffset(c24);\n    float4 _193_fa_ct_b : packoffset(c25);\n    float4 _193_fa_ct_vpx : packoffset(c26);\n    float4 _193_fa_ct_vpy : packoffset(c27);\n    float4 _193_fa_ct_vpw : packoffset(c28);\n    float4 _193_fa_ct_fwd : packoffset(c29);\n    float4 _193_fa_tr_a : packoffset(c30);\n    float4 _193_fa_tr_b : packoffset(c31);\n    float4 _193_fa_probe_sh[9] : packoffset(c32);\n    float4 _193_fa_atlas : packoffset(c41);\n    float4 _193_fa_rpa_tile : packoffset(c42);\n    float4 _193_fa_rpa_pos : packoffset(c43);\n    float4 _193_fa_rpa_bx : packoffset(c44);\n    float4 _193_fa_rpa_by : packoffset(c45);\n    float4 _193_fa_rpa_bz : packoffset(c46);\n    float4 _193_fa_rpb_tile : packoffset(c47);\n    float4 _193_fa_rpb_pos : packoffset(c48);\n    float4 _193_fa_rpb_bx : packoffset(c49);\n    float4 _193_fa_rpb_by : packoffset(c50);\n    float4 _193_fa_rpb_bz : packoffset(c51);\n    float4 _193_fa_gi : packoffset(c52);\n    float4 _193_fa_gi_px : packoffset(c53);\n    float4 _193_fa_retro : packoffset(c54);\n    float4 _193_fa_retro_b : packoffset(c55);\n    float4 _193_fa_layers_e : packoffset(c56);\n    float4 _193_fa_layers_f : packoffset(c57);\n    float4 _193_fa_leaf_a : packoffset(c58);\n    float4 _193_fa_leaf_b : packoffset(c59);\n    float4 _193_fa_weather : packoffset(c60);\n    float4 _193_fa_weather2 : packoffset(c61);\n    float4 _193_fa_weather3 : packoffset(c62);\n    float4 _193_fa_weather4 : packoffset(c63);\n};\n\nTexture2D<float4> shadeTex : register(t7);\nSamplerState shadeTex_smp : register(s4);\nTexture2D<float4> matcapTex : register(t5);\nSamplerState matcapTex_smp : register(s2);\nTexture2D<float4> rimTex : register(t6);\nSamplerState rimTex_smp : register(s3);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _286;\n    if (_193_fa_retro_b.z > 0.5f)\n    {\n        _286 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _286 = uv;\n    }\n    return _286;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _270 = fa_linear_to_srgb(param);\n        c = _270;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _278 = fa_srgb_to_linear(param_1);\n            c = _278;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _73;\n    if (i.front_facing)\n    {\n        _73 = i.world_normal;\n    }\n    else\n    {\n        _73 = -i.world_normal;\n    }\n    float3 _98 = normalize(i.world_tangent.xyz - (_73 * dot(_73, i.world_tangent.xyz)));\n    float3 _126 = normalize(((_98 * m.x) + ((cross(_73, _98) * i.world_tangent.w) * m.y)) + (_73 * m.z));\n    float3 _129;\n    if (i.front_facing)\n    {\n        _129 = _126;\n    }\n    else\n    {\n        _129 = -_126;\n    }\n    return _129;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _193_fa_env_horizon.w);\n    float param = _193_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _331 = fa_tex_fix(param_2, param_3);\n    float4 _1076 = base_t;\n    _1076.x = _331.x;\n    _1076.y = _331.y;\n    _1076.z = _331.z;\n    base_t = _1076;\n    float4 _347 = (_1076 * _193_fa_base_color) * i.vertex_color;\n    float3 _1017 = i.world_normal;\n    float2 _1040 = 0.0f.xx;\n    if (_193_fa_maps.z > 0.5f)\n    {\n        float param_4 = _193_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _193_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _386 = fa_tex_fix(param_6, param_7);\n        float3 m = (_386 * 2.0f) - 1.0f.xxx;\n        bool _394 = _193_fa_layers_f.w > 0.5f;\n        bool _401;\n        if (_394)\n        {\n            _401 = _193_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _401 = _394;\n        }\n        if (_401)\n        {\n            _1040 = m.xy;\n        }\n        else\n        {\n            float3 _410 = m;\n            float2 _412 = _410.xy * _193_fa_maps.x;\n            float3 _1084 = _410;\n            _1084.x = _412.x;\n            _1084.y = _412.y;\n            m = _1084;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1084;\n            _1017 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _193_fa_env_horizon.w);\n    float param_10 = _193_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _443 = fa_tex_fix(param_12, param_13);\n    float4 _1087 = mrt;\n    _1087.x = _443.x;\n    _1087.y = _443.y;\n    _1087.z = _443.z;\n    mrt = _1087;\n    float4 _474 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _193_fa_env_horizon.w);\n    float param_14 = _193_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _474.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _486 = fa_tex_fix(param_16, param_17);\n    float param_18 = _193_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _193_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _518 = fa_tex_fix(param_20, param_21);\n    float _1022 = _193_fa_layers_a.x;\n    float _1023 = _193_fa_layers_a.y;\n    float _1026 = _193_fa_layers_a.z;\n    float _1025 = _193_fa_layers_b.w;\n    float _1028 = _193_fa_layers_c.x;\n    if (_193_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_193_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1022 *= _486.y;\n            _1023 *= _486.z;\n            _1025 *= _474.w;\n        }\n        if (_193_fa_layers_c.z > 1.5f)\n        {\n            _1026 *= mrt.x;\n            _1028 *= mrt.w;\n        }\n    }\n    Surface _1067 = { _347.xyz, _347.w, _1017, clamp(_193_fa_pbr.x * _443.z, 0.0f, 1.0f), clamp(_193_fa_pbr.y * _443.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_193_fa_maps.y * (_486.x - 1.0f)), _193_fa_emissive.xyz + (_193_fa_model_emissive.xyz * _518), _1022, _1023, _193_fa_layers_b.xyz, _1025, _1026, _193_fa_layers_a.w, _1028, _193_fa_layers_c.y, _193_fa_layers_d.xyz, _193_fa_tr_a.x, _193_fa_tr_a.y, _193_fa_tr_b.xyz, _193_fa_tr_a.z, _193_fa_layers_e.x, _193_fa_layers_e.y, _193_fa_layers_e.z, _193_fa_layers_f.xyz, _193_fa_layers_e.w, _1040 };\n    return _1067;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n    float3 _142 = normalize(s.normal);\n    float3 _157 = normalize(float3(i.view_dir.z, 0.0f, -i.view_dir.x) + float3(9.9999997473787516355514526367188e-06f, 0.0f, 0.0f));\n    toonShade = shadeTex.SampleBias(shadeTex_smp, i.uv, _193_fa_env_horizon.w).xyz;\n    toonMatcap = matcapTex.SampleBias(matcapTex_smp, (float2(dot(_157, _142), -dot(cross(i.view_dir, _157), _142)) * 0.49500000476837158203125f) + 0.5f.xx, _193_fa_env_horizon.w).xyz;\n    toonRim = rimTex.SampleBias(rimTex_smp, i.uv, _193_fa_env_horizon.w).xyz;\n}\n\nvoid frag_main()\n{\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _888 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _888 = -_888;\n    }\n    float2 param = fa_uv;\n    float2 _688 = fa_retro_uv(param);\n    float3 _698 = normalize(_193_fa_camera_pos.xyz - fa_world_pos);\n    SurfaceInput _901 = { fa_world_pos, _888, fa_world_tangent, _688, fa_vertex_color, _698, gl_FrontFacing };\n    SurfaceInput param_1 = _901;\n    SurfaceInput _909 = { fa_world_pos, _888, fa_world_tangent, _688, fa_vertex_color, _698, gl_FrontFacing };\n    SurfaceInput param_2 = _909;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _713 = normalize(param_3.normal);\n    float3 _728 = normalize(float3(dot(fa_pre_r0, _713), dot(fa_pre_r1, _713), dot(fa_pre_r2, _713)));\n    float _740 = _728.z;\n    float2 e = _728.xy / ((abs(_728.x) + abs(_728.y)) + abs(_740)).xx;\n    if (_740 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _782 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _789;\n    if (_782)\n    {\n        _789 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _789 = _782;\n    }\n    if (_789)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 256,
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
            "size": 1024,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _122_fa_view_proj : packoffset(c0);\n    row_major float4x4 _122_fa_light_vp : packoffset(c4);\n    float4 _122_fa_uv_scale : packoffset(c8);\n    float4 _122_fa_time : packoffset(c9);\n    float4 _122_fa_lm_so : packoffset(c10);\n    float4 _122_fa_retro : packoffset(c11);\n    float4 _122_fa_weather : packoffset(c12);\n    float4 _122_fa_weather2 : packoffset(c13);\n    float4 _122_fa_wind_a : packoffset(c14);\n    float4 _122_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _333_ambientFlat : packoffset(c0);\n    float _333_fa_pad0 : packoffset(c0.y);\n    float _333_fa_pad1 : packoffset(c0.z);\n    float _333_fa_pad2 : packoffset(c0.w);\n    float4 _333_matcapColor : packoffset(c1);\n    float4 _333_outlineColor : packoffset(c2);\n    float _333_outlineWidth : packoffset(c3);\n    float _333_fa_pad3 : packoffset(c3.y);\n    float _333_fa_pad4 : packoffset(c3.z);\n    float _333_fa_pad5 : packoffset(c3.w);\n    float4 _333_rimColor : packoffset(c4);\n    float _333_rimLift : packoffset(c5);\n    float _333_fa_pad6 : packoffset(c5.y);\n    float _333_fa_pad7 : packoffset(c5.z);\n    float _333_fa_pad8 : packoffset(c5.w);\n    float _333_rimLighting : packoffset(c6);\n    float _333_fa_pad9 : packoffset(c6.y);\n    float _333_fa_pad10 : packoffset(c6.z);\n    float _333_fa_pad11 : packoffset(c6.w);\n    float _333_rimPower : packoffset(c7);\n    float _333_fa_pad12 : packoffset(c7.y);\n    float _333_fa_pad13 : packoffset(c7.z);\n    float _333_fa_pad14 : packoffset(c7.w);\n    float4 _333_shadeColor : packoffset(c8);\n    float _333_shadeFromBase : packoffset(c9);\n    float _333_fa_pad15 : packoffset(c9.y);\n    float _333_fa_pad16 : packoffset(c9.z);\n    float _333_fa_pad17 : packoffset(c9.w);\n    float _333_shadingShift : packoffset(c10);\n    float _333_fa_pad18 : packoffset(c10.y);\n    float _333_fa_pad19 : packoffset(c10.z);\n    float _333_fa_pad20 : packoffset(c10.w);\n    float _333_shadingToony : packoffset(c11);\n    float _333_fa_pad21 : packoffset(c11.y);\n    float _333_fa_pad22 : packoffset(c11.z);\n    float _333_fa_pad23 : packoffset(c11.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _415_fa_skin_info : packoffset(c0);\n    float4 _415_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _851_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _851_fa_vel_prev_vp : packoffset(c4);\n    float4 _851_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _201 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_201 >> 16) & 255), float((_201 >> 8) & 255), float(_201 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _418 = int(_415_fa_skin_info.y);\n    return (_418 == (-2)) ? fa_anim_header : _418;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _428 = fa_morph_header();\n    if (_428 < 0)\n    {\n        return;\n    }\n    int param = _428;\n    float4 _437 = fa_pal_texel(param);\n    int _443 = min(int(_437.x), 64);\n    int _447 = int(_437.y);\n    int _452 = max(int(_437.z), 1);\n    int _456 = int(_437.w);\n    int _459 = _456 & 1;\n    int _460 = 1 + _459;\n    int _464 = _460 + ((_456 >> 1) & 1);\n    if (gl_VertexIndex >= _447)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _504;\n    for (int i = 0; i < _443; i++)\n    {\n        int param_1 = (_428 + 1) + (i >> 1);\n        float4 _499 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _504 = _499.xy;\n        }\n        else\n        {\n            _504 = _499.zw;\n        }\n        int _522 = ((int(_504.x) * _447) + gl_VertexIndex) * _464;\n        int param_2 = _522;\n        int param_3 = _452;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _504.y);\n        if (shading)\n        {\n            if (_459 != 0)\n            {\n                int param_4 = _522 + 1;\n                int param_5 = _452;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _504.y);\n            }\n            if ((_456 & 2) != 0)\n            {\n                int param_6 = _522 + _460;\n                int param_7 = _452;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _504.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _581 = tangent;\n    float3 _583 = _581.xyz + dt;\n    tangent.x = _583.x;\n    tangent.y = _583.y;\n    tangent.z = _583.z;\n    bool _597;\n    if (shading)\n    {\n        _597 = int(_415_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _597 = shading;\n    }\n    if (_597)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_456 & 2) != 0)\n        {\n            float4 _613 = tangent;\n            float4 _615 = tangent;\n            float4 _620 = tangent;\n            float3 _622 = _620.xyz * rsqrt(max(dot(_613.xyz, _615.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _622.x;\n            tangent.y = _622.y;\n            tangent.z = _622.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _122_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _256 = cross(model[1].xyz, model[2].xyz);\n    float _260 = (dot(model[0].xyz, _256) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1155 = { mul(float4(position, 1.0f), model).xyz, (((_256 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _260, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _260), texcoord0 * _122_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1155;\n}\n\nfloat4 fa_outline_hull(VertexData v, float4 clip, inout float3 world)\n{\n    float _337 = max(_333_outlineWidth, 0.0f);\n    float _341 = length(v.world_normal);\n    if ((_337 <= 0.0f) || (_341 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / _341.xxx) * _337);\n    return mul(float4(world, 1.0f), _122_fa_view_proj);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _129 = _122_fa_retro.x > 0.0f;\n    bool _136;\n    if (_129)\n    {\n        _136 = p.w > 0.0f;\n    }\n    else\n    {\n        _136 = _129;\n    }\n    if (_136)\n    {\n        float2 _150 = float2(_122_fa_retro.x * _122_fa_retro.y, _122_fa_retro.x) * 0.5f;\n        float4 _151 = p;\n        float _154 = p.w;\n        float _165 = p.w;\n        float2 _166 = (floor(((_151.xy / _154.xx) * _150) + 0.5f.xx) / _150) * _165;\n        p.x = _166.x;\n        p.y = _166.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _178;\n    if (_122_fa_retro.z > 0.5f)\n    {\n        _178 = uv * p.w;\n    }\n    else\n    {\n        _178 = uv;\n    }\n    return _178;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _649 = fa_pal_texel(param);\n    int _654 = min(int(_649.x), 64);\n    int _658 = int(_649.y);\n    int _663 = max(int(_649.z), 1);\n    int _667 = int(_649.w);\n    int _675 = (1 + (_667 & 1)) + ((_667 >> 1) & 1);\n    if (gl_VertexIndex >= _658)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _706;\n    for (int i = 0; i < _654; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _701 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _706 = _701.xy;\n        }\n        else\n        {\n            _706 = _701.zw;\n        }\n        int param_2 = ((int(_706.x) * _658) + gl_VertexIndex) * _675;\n        int param_3 = _663;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _706.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _742 = int(_415_fa_skin_info.z);\n    int hp = _742;\n    if (_742 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _855;\n    if (has_prev)\n    {\n        _855 = _851_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _855 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _870 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1162 = _870.world_pos;\n    float4 _880 = float4(_1162, 1.0f);\n    fa_world_pos = _1162;\n    fa_world_normal = _870.world_normal;\n    fa_world_tangent = _870.world_tangent;\n    fa_vertex_color = _870.color;\n    float4 clip = mul(_880, _122_fa_view_proj);\n    float3 seen = _1162;\n    if (_122_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _870;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _915 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _915;\n        fa_vertex_color = 1.0f.xxxx;\n    }\n    float4 param_9 = clip;\n    float4 _920 = fa_retro_snap(param_9);\n    clip = _920;\n    float2 param_10 = _870.uv;\n    float4 param_11 = _920;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -mul(float4(seen, 1.0f), _122_fa_light_vp).z;\n    fa_pre_r0 = float3(_122_fa_light_vp[0].x, _122_fa_light_vp[1].x, _122_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_122_fa_light_vp[0].y, _122_fa_light_vp[1].y, _122_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_122_fa_light_vp[0].z, _122_fa_light_vp[1].z, _122_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_855)\n    {\n        float4 _983 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_880, _851_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1162 + mul(_983, fa_prev_model()).xyz) - mul(_983, model).xyz, 1.0f), _851_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 256,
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
            "size": 1024,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _115_fa_view_proj : packoffset(c0);\n    row_major float4x4 _115_fa_light_vp : packoffset(c4);\n    float4 _115_fa_uv_scale : packoffset(c8);\n    float4 _115_fa_time : packoffset(c9);\n    float4 _115_fa_lm_so : packoffset(c10);\n    float4 _115_fa_retro : packoffset(c11);\n    float4 _115_fa_weather : packoffset(c12);\n    float4 _115_fa_weather2 : packoffset(c13);\n    float4 _115_fa_wind_a : packoffset(c14);\n    float4 _115_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _325_ambientFlat : packoffset(c0);\n    float _325_fa_pad0 : packoffset(c0.y);\n    float _325_fa_pad1 : packoffset(c0.z);\n    float _325_fa_pad2 : packoffset(c0.w);\n    float4 _325_matcapColor : packoffset(c1);\n    float4 _325_outlineColor : packoffset(c2);\n    float _325_outlineWidth : packoffset(c3);\n    float _325_fa_pad3 : packoffset(c3.y);\n    float _325_fa_pad4 : packoffset(c3.z);\n    float _325_fa_pad5 : packoffset(c3.w);\n    float4 _325_rimColor : packoffset(c4);\n    float _325_rimLift : packoffset(c5);\n    float _325_fa_pad6 : packoffset(c5.y);\n    float _325_fa_pad7 : packoffset(c5.z);\n    float _325_fa_pad8 : packoffset(c5.w);\n    float _325_rimLighting : packoffset(c6);\n    float _325_fa_pad9 : packoffset(c6.y);\n    float _325_fa_pad10 : packoffset(c6.z);\n    float _325_fa_pad11 : packoffset(c6.w);\n    float _325_rimPower : packoffset(c7);\n    float _325_fa_pad12 : packoffset(c7.y);\n    float _325_fa_pad13 : packoffset(c7.z);\n    float _325_fa_pad14 : packoffset(c7.w);\n    float4 _325_shadeColor : packoffset(c8);\n    float _325_shadeFromBase : packoffset(c9);\n    float _325_fa_pad15 : packoffset(c9.y);\n    float _325_fa_pad16 : packoffset(c9.z);\n    float _325_fa_pad17 : packoffset(c9.w);\n    float _325_shadingShift : packoffset(c10);\n    float _325_fa_pad18 : packoffset(c10.y);\n    float _325_fa_pad19 : packoffset(c10.z);\n    float _325_fa_pad20 : packoffset(c10.w);\n    float _325_shadingToony : packoffset(c11);\n    float _325_fa_pad21 : packoffset(c11.y);\n    float _325_fa_pad22 : packoffset(c11.z);\n    float _325_fa_pad23 : packoffset(c11.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _429_fa_skin_info : packoffset(c0);\n    float4 _429_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _909_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _909_fa_vel_prev_vp : packoffset(c4);\n    float4 _909_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _193 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_193 >> 16) & 255), float((_193 >> 8) & 255), float(_193 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _395 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _395) & 65535u);\n    return float((weights[i >> 1] >> _395) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_429_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _441 = int(_429_fa_skin_layout.x);\n    if (_441 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _458 = asfloat(weights[i]);\n            int _471 = base + ((int(joints[i]) + ((_458 < 0.0f) ? 256 : 0)) * 3);\n            float _474 = abs(_458);\n            int param = _471;\n            r0 += (fa_pal_texel(param) * _474);\n            int param_1 = _471 + 1;\n            r1 += (fa_pal_texel(param_1) * _474);\n            int param_2 = _471 + 2;\n            r2 += (fa_pal_texel(param_2) * _474);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _441)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _525 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_525 == 0.0f)\n            {\n                break;\n            }\n            int _536 = base + (param_6 * 3);\n            total += _525;\n            int param_7 = _536;\n            r0 += (fa_pal_texel(param_7) * _525);\n            int param_8 = _536 + 1;\n            r1 += (fa_pal_texel(param_8) * _525);\n            int param_9 = _536 + 2;\n            r2 += (fa_pal_texel(param_9) * _525);\n        }\n        if ((_441 < 8) && (total > 0.0f))\n        {\n            float4 _574 = total.xxxx;\n            r0 /= _574;\n            r1 /= _574;\n            r2 /= _574;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _115_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _248 = cross(model[1].xyz, model[2].xyz);\n    float _252 = (dot(model[0].xyz, _248) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1217 = { mul(float4(position, 1.0f), model).xyz, (((_248 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _252, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _252), texcoord0 * _115_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1217;\n}\n\nfloat4 fa_outline_hull(VertexData v, float4 clip, inout float3 world)\n{\n    float _329 = max(_325_outlineWidth, 0.0f);\n    float _333 = length(v.world_normal);\n    if ((_329 <= 0.0f) || (_333 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / _333.xxx) * _329);\n    return mul(float4(world, 1.0f), _115_fa_view_proj);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _121 = _115_fa_retro.x > 0.0f;\n    bool _128;\n    if (_121)\n    {\n        _128 = p.w > 0.0f;\n    }\n    else\n    {\n        _128 = _121;\n    }\n    if (_128)\n    {\n        float2 _142 = float2(_115_fa_retro.x * _115_fa_retro.y, _115_fa_retro.x) * 0.5f;\n        float4 _143 = p;\n        float _146 = p.w;\n        float _157 = p.w;\n        float2 _158 = (floor(((_143.xy / _146.xx) * _142) + 0.5f.xx) / _142) * _157;\n        p.x = _158.x;\n        p.y = _158.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _170;\n    if (_115_fa_retro.z > 0.5f)\n    {\n        _170 = uv * p.w;\n    }\n    else\n    {\n        _170 = uv;\n    }\n    return _170;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_429_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _659 = int(_429_fa_skin_layout.x);\n    if (_659 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _676 = asfloat(weights[i]);\n            int _688 = base + ((int(joints[i]) + ((_676 < 0.0f) ? 256 : 0)) * 3);\n            float _691 = abs(_676);\n            int param = _688;\n            r0 += (fa_prev_pal_texel(param) * _691);\n            int param_1 = _688 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _691);\n            int param_2 = _688 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _691);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _659)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _742 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_742 == 0.0f)\n            {\n                break;\n            }\n            int _753 = base + (param_6 * 3);\n            total += _742;\n            int param_7 = _753;\n            r0 += (fa_prev_pal_texel(param_7) * _742);\n            int param_8 = _753 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _742);\n            int param_9 = _753 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _742);\n        }\n        if ((_659 < 8) && (total > 0.0f))\n        {\n            float4 _791 = total.xxxx;\n            r0 /= _791;\n            r1 /= _791;\n            r2 /= _791;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1113 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(_1113, fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _913;\n    if (has_prev)\n    {\n        _913 = _909_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _913 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _928 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1224 = _928.world_pos;\n    float4 _938 = float4(_1224, 1.0f);\n    fa_world_pos = _1224;\n    fa_world_normal = _928.world_normal;\n    fa_world_tangent = _928.world_tangent;\n    fa_vertex_color = _928.color;\n    float4 clip = mul(_938, _115_fa_view_proj);\n    float3 seen = _1224;\n    if (_115_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _928;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _973 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _973;\n        fa_vertex_color = 1.0f.xxxx;\n    }\n    float4 param_9 = clip;\n    float4 _978 = fa_retro_snap(param_9);\n    clip = _978;\n    float2 param_10 = _928.uv;\n    float4 param_11 = _978;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -mul(float4(seen, 1.0f), _115_fa_light_vp).z;\n    fa_pre_r0 = float3(_115_fa_light_vp[0].x, _115_fa_light_vp[1].x, _115_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_115_fa_light_vp[0].y, _115_fa_light_vp[1].y, _115_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_115_fa_light_vp[0].z, _115_fa_light_vp[1].z, _115_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_913)\n    {\n        float4 _1042 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_938, _909_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1224 + mul(_1042, fa_prev_model()).xyz) - mul(_1042, model).xyz, 1.0f), _909_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _1173 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_1173, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 256,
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
            "size": 1024,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _146_fa_view_proj : packoffset(c0);\n    row_major float4x4 _146_fa_light_vp : packoffset(c4);\n    float4 _146_fa_uv_scale : packoffset(c8);\n    float4 _146_fa_time : packoffset(c9);\n    float4 _146_fa_lm_so : packoffset(c10);\n    float4 _146_fa_retro : packoffset(c11);\n    float4 _146_fa_weather : packoffset(c12);\n    float4 _146_fa_weather2 : packoffset(c13);\n    float4 _146_fa_wind_a : packoffset(c14);\n    float4 _146_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _356_ambientFlat : packoffset(c0);\n    float _356_fa_pad0 : packoffset(c0.y);\n    float _356_fa_pad1 : packoffset(c0.z);\n    float _356_fa_pad2 : packoffset(c0.w);\n    float4 _356_matcapColor : packoffset(c1);\n    float4 _356_outlineColor : packoffset(c2);\n    float _356_outlineWidth : packoffset(c3);\n    float _356_fa_pad3 : packoffset(c3.y);\n    float _356_fa_pad4 : packoffset(c3.z);\n    float _356_fa_pad5 : packoffset(c3.w);\n    float4 _356_rimColor : packoffset(c4);\n    float _356_rimLift : packoffset(c5);\n    float _356_fa_pad6 : packoffset(c5.y);\n    float _356_fa_pad7 : packoffset(c5.z);\n    float _356_fa_pad8 : packoffset(c5.w);\n    float _356_rimLighting : packoffset(c6);\n    float _356_fa_pad9 : packoffset(c6.y);\n    float _356_fa_pad10 : packoffset(c6.z);\n    float _356_fa_pad11 : packoffset(c6.w);\n    float _356_rimPower : packoffset(c7);\n    float _356_fa_pad12 : packoffset(c7.y);\n    float _356_fa_pad13 : packoffset(c7.z);\n    float _356_fa_pad14 : packoffset(c7.w);\n    float4 _356_shadeColor : packoffset(c8);\n    float _356_shadeFromBase : packoffset(c9);\n    float _356_fa_pad15 : packoffset(c9.y);\n    float _356_fa_pad16 : packoffset(c9.z);\n    float _356_fa_pad17 : packoffset(c9.w);\n    float _356_shadingShift : packoffset(c10);\n    float _356_fa_pad18 : packoffset(c10.y);\n    float _356_fa_pad19 : packoffset(c10.z);\n    float _356_fa_pad20 : packoffset(c10.w);\n    float _356_shadingToony : packoffset(c11);\n    float _356_fa_pad21 : packoffset(c11.y);\n    float _356_fa_pad22 : packoffset(c11.z);\n    float _356_fa_pad23 : packoffset(c11.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _460_fa_skin_info : packoffset(c0);\n    float4 _460_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1329_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1329_fa_vel_prev_vp : packoffset(c4);\n    float4 _1329_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic float3 toonShade;\nstatic float3 toonMatcap;\nstatic float3 toonRim;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _224 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_224 >> 16) & 255), float((_224 >> 8) & 255), float(_224 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _901 = int(_460_fa_skin_info.y);\n    return (_901 == (-2)) ? fa_anim_header : _901;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _911 = fa_morph_header();\n    if (_911 < 0)\n    {\n        return;\n    }\n    int param = _911;\n    float4 _920 = fa_pal_texel(param);\n    int _926 = min(int(_920.x), 64);\n    int _930 = int(_920.y);\n    int _935 = max(int(_920.z), 1);\n    int _939 = int(_920.w);\n    int _942 = _939 & 1;\n    int _943 = 1 + _942;\n    int _947 = _943 + ((_939 >> 1) & 1);\n    if (gl_VertexIndex >= _930)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _987;\n    for (int i = 0; i < _926; i++)\n    {\n        int param_1 = (_911 + 1) + (i >> 1);\n        float4 _982 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _987 = _982.xy;\n        }\n        else\n        {\n            _987 = _982.zw;\n        }\n        int _1005 = ((int(_987.x) * _930) + gl_VertexIndex) * _947;\n        int param_2 = _1005;\n        int param_3 = _935;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _987.y);\n        if (shading)\n        {\n            if (_942 != 0)\n            {\n                int param_4 = _1005 + 1;\n                int param_5 = _935;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _987.y);\n            }\n            if ((_939 & 2) != 0)\n            {\n                int param_6 = _1005 + _943;\n                int param_7 = _935;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _987.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1064 = tangent;\n    float3 _1066 = _1064.xyz + dt;\n    tangent.x = _1066.x;\n    tangent.y = _1066.y;\n    tangent.z = _1066.z;\n    bool _1080;\n    if (shading)\n    {\n        _1080 = int(_460_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1080 = shading;\n    }\n    if (_1080)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_939 & 2) != 0)\n        {\n            float4 _1096 = tangent;\n            float4 _1098 = tangent;\n            float4 _1103 = tangent;\n            float3 _1105 = _1103.xyz * rsqrt(max(dot(_1096.xyz, _1098.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _1105.x;\n            tangent.y = _1105.y;\n            tangent.z = _1105.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _426 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _426) & 65535u);\n    return float((weights[i >> 1] >> _426) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_460_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _472 = int(_460_fa_skin_layout.x);\n    if (_472 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _489 = asfloat(weights[i]);\n            int _502 = base + ((int(joints[i]) + ((_489 < 0.0f) ? 256 : 0)) * 3);\n            float _505 = abs(_489);\n            int param = _502;\n            r0 += (fa_pal_texel(param) * _505);\n            int param_1 = _502 + 1;\n            r1 += (fa_pal_texel(param_1) * _505);\n            int param_2 = _502 + 2;\n            r2 += (fa_pal_texel(param_2) * _505);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _472)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _556 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_556 == 0.0f)\n            {\n                break;\n            }\n            int _567 = base + (param_6 * 3);\n            total += _556;\n            int param_7 = _567;\n            r0 += (fa_pal_texel(param_7) * _556);\n            int param_8 = _567 + 1;\n            r1 += (fa_pal_texel(param_8) * _556);\n            int param_9 = _567 + 2;\n            r2 += (fa_pal_texel(param_9) * _556);\n        }\n        if ((_472 < 8) && (total > 0.0f))\n        {\n            float4 _605 = total.xxxx;\n            r0 /= _605;\n            r1 /= _605;\n            r2 /= _605;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _146_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _279 = cross(model[1].xyz, model[2].xyz);\n    float _283 = (dot(model[0].xyz, _279) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1654 = { mul(float4(position, 1.0f), model).xyz, (((_279 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _283, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _283), texcoord0 * _146_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1654;\n}\n\nfloat4 fa_outline_hull(VertexData v, float4 clip, inout float3 world)\n{\n    float _360 = max(_356_outlineWidth, 0.0f);\n    float _364 = length(v.world_normal);\n    if ((_360 <= 0.0f) || (_364 < 9.9999999747524270787835121154785e-07f))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / _364.xxx) * _360);\n    return mul(float4(world, 1.0f), _146_fa_view_proj);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _152 = _146_fa_retro.x > 0.0f;\n    bool _159;\n    if (_152)\n    {\n        _159 = p.w > 0.0f;\n    }\n    else\n    {\n        _159 = _152;\n    }\n    if (_159)\n    {\n        float2 _173 = float2(_146_fa_retro.x * _146_fa_retro.y, _146_fa_retro.x) * 0.5f;\n        float4 _174 = p;\n        float _177 = p.w;\n        float _188 = p.w;\n        float2 _189 = (floor(((_174.xy / _177.xx) * _173) + 0.5f.xx) / _173) * _188;\n        p.x = _189.x;\n        p.y = _189.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _201;\n    if (_146_fa_retro.z > 0.5f)\n    {\n        _201 = uv * p.w;\n    }\n    else\n    {\n        _201 = uv;\n    }\n    return _201;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_460_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _690 = int(_460_fa_skin_layout.x);\n    if (_690 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _707 = asfloat(weights[i]);\n            int _719 = base + ((int(joints[i]) + ((_707 < 0.0f) ? 256 : 0)) * 3);\n            float _722 = abs(_707);\n            int param = _719;\n            r0 += (fa_prev_pal_texel(param) * _722);\n            int param_1 = _719 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _722);\n            int param_2 = _719 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _722);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _690)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _773 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_773 == 0.0f)\n            {\n                break;\n            }\n            int _784 = base + (param_6 * 3);\n            total += _773;\n            int param_7 = _784;\n            r0 += (fa_prev_pal_texel(param_7) * _773);\n            int param_8 = _784 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _773);\n            int param_9 = _784 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _773);\n        }\n        if ((_690 < 8) && (total > 0.0f))\n        {\n            float4 _822 = total.xxxx;\n            r0 /= _822;\n            r1 /= _822;\n            r2 /= _822;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _1132 = fa_pal_texel(param);\n    int _1137 = min(int(_1132.x), 64);\n    int _1141 = int(_1132.y);\n    int _1146 = max(int(_1132.z), 1);\n    int _1150 = int(_1132.w);\n    int _1158 = (1 + (_1150 & 1)) + ((_1150 >> 1) & 1);\n    if (gl_VertexIndex >= _1141)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _1189;\n    for (int i = 0; i < _1137; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1184 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1189 = _1184.xy;\n        }\n        else\n        {\n            _1189 = _1184.zw;\n        }\n        int param_2 = ((int(_1189.x) * _1141) + gl_VertexIndex) * _1158;\n        int param_3 = _1146;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1189.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _1225 = int(_460_fa_skin_info.z);\n    int hp = _1225;\n    if (_1225 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1532 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1532, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1333;\n    if (has_prev)\n    {\n        _1333 = _1329_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1333 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1348 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1661 = _1348.world_pos;\n    float4 _1358 = float4(_1661, 1.0f);\n    fa_world_pos = _1661;\n    fa_world_normal = _1348.world_normal;\n    fa_world_tangent = _1348.world_tangent;\n    fa_vertex_color = _1348.color;\n    float4 clip = mul(_1358, _146_fa_view_proj);\n    float3 seen = _1661;\n    if (_146_fa_wind_b.z > 0.5f)\n    {\n        VertexData param_6 = _1348;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _1393 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _1393;\n        fa_vertex_color = 1.0f.xxxx;\n    }\n    float4 param_9 = clip;\n    float4 _1398 = fa_retro_snap(param_9);\n    clip = _1398;\n    float2 param_10 = _1348.uv;\n    float4 param_11 = _1398;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -mul(float4(seen, 1.0f), _146_fa_light_vp).z;\n    fa_pre_r0 = float3(_146_fa_light_vp[0].x, _146_fa_light_vp[1].x, _146_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_146_fa_light_vp[0].y, _146_fa_light_vp[1].y, _146_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_146_fa_light_vp[0].z, _146_fa_light_vp[1].z, _146_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1333)\n    {\n        float4 _1461 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_1358, _1329_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1661 + mul(_1461, fa_prev_model()).xyz) - mul(_1461, model).xyz, 1.0f), _1329_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    toonShade = 1.0f.xxx;\n    toonMatcap = 1.0f.xxx;\n    toonRim = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1614 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1614, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 256,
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
            "size": 1024,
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
