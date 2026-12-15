{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "4735049bb062cda108f407d64039113bcbd435494fd20e9ba698d3ddf76d1f42",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "buffers": [
    {
      "name": "extra",
      "binding": 0,
      "stride": 32,
      "access": "read",
      "fields": [
        {
          "name": "pos",
          "type": "vec4",
          "offset": 0
        },
        {
          "name": "tint",
          "type": "vec4",
          "offset": 16
        }
      ]
    },
    {
      "name": "points",
      "binding": 1,
      "stride": 32,
      "access": "read",
      "fields": [
        {
          "name": "pos",
          "type": "vec4",
          "offset": 0
        },
        {
          "name": "tint",
          "type": "vec4",
          "offset": 16
        }
      ]
    }
  ],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _57_fa_view_proj : packoffset(c0);\n    row_major float4x4 _57_fa_light_vp : packoffset(c4);\n    float4 _57_fa_uv_scale : packoffset(c8);\n    float4 _57_fa_time : packoffset(c9);\n    float4 _57_fa_lm_so : packoffset(c10);\n    float4 _57_fa_retro : packoffset(c11);\n    float4 _57_fa_weather : packoffset(c12);\n    float4 _57_fa_weather2 : packoffset(c13);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _340_fa_base_model : packoffset(c0);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _203 = cross(model[1].xyz, model[2].xyz);\n    float _206 = (dot(model[0].xyz, _203) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _381 = { mul(float4(position, 1.0f), model).xyz, (((_203 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _206, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _206), texcoord0 * _57_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _381;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _143 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _157;\n    if (!_143)\n    {\n        _157 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _157 = _143;\n    }\n    if (_157)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _66 = _57_fa_retro.x > 0.0f;\n    bool _74;\n    if (_66)\n    {\n        _74 = p.w > 0.0f;\n    }\n    else\n    {\n        _74 = _66;\n    }\n    if (_74)\n    {\n        float2 _88 = float2(_57_fa_retro.x * _57_fa_retro.y, _57_fa_retro.x) * 0.5f;\n        float4 _89 = p;\n        float _92 = p.w;\n        float _103 = p.w;\n        float2 _104 = (floor(((_89.xy / _92.xx) * _88) + 0.5f.xx) / _88) * _103;\n        p.x = _104.x;\n        p.y = _104.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _116;\n    if (_57_fa_retro.z > 0.5f)\n    {\n        _116 = uv * p.w;\n    }\n    else\n    {\n        _116 = uv;\n    }\n    return _116;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _289 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _385 = _289.uv;\n    VertexData param_6 = _289;\n    vertex(param_6);\n    _385 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(float4(param_6.world_pos, 1.0f), _57_fa_view_proj);\n    float4 _322 = fa_retro_snap(param_7);\n    float2 param_8 = _385;\n    float4 param_9 = _322;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _322;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = _340_fa_base_model;\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstatic const float _4980[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _708_fa_camera_pos : packoffset(c0);\n    float4 _708_fa_ambient : packoffset(c1);\n    float4 _708_fa_base_color : packoffset(c2);\n    float4 _708_fa_emissive : packoffset(c3);\n    float4 _708_fa_model_emissive : packoffset(c4);\n    float4 _708_fa_pbr : packoffset(c5);\n    float4 _708_fa_maps : packoffset(c6);\n    float4 _708_fa_fog : packoffset(c7);\n    float4 _708_fa_fog_b : packoffset(c8);\n    float4 _708_fa_fog_c : packoffset(c9);\n    float4 _708_fa_counts : packoffset(c10);\n    float4 _708_fa_env_sky : packoffset(c11);\n    float4 _708_fa_env_horizon : packoffset(c12);\n    float4 _708_fa_time : packoffset(c13);\n    float4 _708_fa_cl_vpx : packoffset(c14);\n    float4 _708_fa_cl_vpy : packoffset(c15);\n    float4 _708_fa_cl_vpw : packoffset(c16);\n    float4 _708_fa_cl_fwd : packoffset(c17);\n    float4 _708_fa_cl_grid : packoffset(c18);\n    float4 _708_fa_cl_info : packoffset(c19);\n    float4 _708_fa_layers_a : packoffset(c20);\n    float4 _708_fa_layers_b : packoffset(c21);\n    float4 _708_fa_layers_c : packoffset(c22);\n    float4 _708_fa_layers_d : packoffset(c23);\n    float4 _708_fa_ct_a : packoffset(c24);\n    float4 _708_fa_ct_b : packoffset(c25);\n    float4 _708_fa_ct_vpx : packoffset(c26);\n    float4 _708_fa_ct_vpy : packoffset(c27);\n    float4 _708_fa_ct_vpw : packoffset(c28);\n    float4 _708_fa_ct_fwd : packoffset(c29);\n    float4 _708_fa_tr_a : packoffset(c30);\n    float4 _708_fa_tr_b : packoffset(c31);\n    float4 _708_fa_probe_sh[9] : packoffset(c32);\n    float4 _708_fa_atlas : packoffset(c41);\n    float4 _708_fa_rpa_tile : packoffset(c42);\n    float4 _708_fa_rpa_pos : packoffset(c43);\n    float4 _708_fa_rpa_bx : packoffset(c44);\n    float4 _708_fa_rpa_by : packoffset(c45);\n    float4 _708_fa_rpa_bz : packoffset(c46);\n    float4 _708_fa_rpb_tile : packoffset(c47);\n    float4 _708_fa_rpb_pos : packoffset(c48);\n    float4 _708_fa_rpb_bx : packoffset(c49);\n    float4 _708_fa_rpb_by : packoffset(c50);\n    float4 _708_fa_rpb_bz : packoffset(c51);\n    float4 _708_fa_gi : packoffset(c52);\n    float4 _708_fa_gi_px : packoffset(c53);\n    float4 _708_fa_retro : packoffset(c54);\n    float4 _708_fa_retro_b : packoffset(c55);\n    float4 _708_fa_layers_e : packoffset(c56);\n    float4 _708_fa_layers_f : packoffset(c57);\n    float4 _708_fa_weather : packoffset(c58);\n    float4 _708_fa_weather2 : packoffset(c59);\n    float4 _708_fa_weather3 : packoffset(c60);\n    float4 _708_fa_weather4 : packoffset(c61);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2370_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2370_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2370_fa_shadow_info[4] : packoffset(c20);\n    float4 _2370_fa_shadow_split : packoffset(c24);\n    float4 _2370_fa_shadow_cfg : packoffset(c25);\n    float4 _2370_fa_shadow_bias : packoffset(c26);\n    float4 _2370_fa_shadow_eye : packoffset(c27);\n    float4 _2370_fa_shadow_fwd : packoffset(c28);\n    float4 _2370_fa_shadow_lcfg : packoffset(c29);\n};\n\nByteAddressBuffer points : register(t7);\nTexture2D<float4> fa_light_tex : register(t8);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t9);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t11);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t12);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t10);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8128;\n    if (_708_fa_retro_b.z > 0.5f)\n    {\n        _8128 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8128 = uv;\n    }\n    return _8128;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1646 = _708_fa_cl_info.x < 0.0f;\n    bool _1653;\n    if (!_1646)\n    {\n        _1653 = _708_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1653 = _1646;\n    }\n    bool _1661;\n    if (!_1653)\n    {\n        _1661 = _708_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1661 = _1653;\n    }\n    bool _1668;\n    if (!_1661)\n    {\n        _1668 = _708_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1668 = _1661;\n    }\n    bool _1675;\n    if (!_1668)\n    {\n        _1675 = _708_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1675 = _1668;\n    }\n    if (_1675)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1685 = float4(world_pos, 1.0f);\n    float _1691 = dot(_708_fa_cl_vpw, _1685);\n    if (!(_1691 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1713 = float2(dot(_708_fa_cl_vpx, _1685), dot(_708_fa_cl_vpy, _1685)) / _1691.xx;\n    int _1717 = int(_708_fa_cl_grid.x);\n    int _1721 = int(_708_fa_cl_grid.y);\n    int param = (int(_708_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_708_fa_cl_fwd.xyz, world_pos) + _708_fa_cl_fwd.w, _708_fa_cl_grid.w) / _708_fa_cl_grid.w) * _708_fa_cl_grid.z)), 0, int(_708_fa_cl_info.y) - 1) * _1721) + clamp(int(floor(((_1713.y * 0.5f) + 0.5f) * _708_fa_cl_grid.y)), 0, _1721 - 1)) * _1717)) + clamp(int(floor(((_1713.x * 0.5f) + 0.5f) * _708_fa_cl_grid.x)), 0, _1717 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1797 = fa_cluster_texel(param);\n    return int2(int(_1797.x), int(_1797.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _6909 = dot(_708_fa_ct_fwd.xyz, world_pos) + _708_fa_ct_fwd.w;\n    float _6912 = fwidth(_6909);\n    bool _6915 = _708_fa_ct_b.y > 0.5f;\n    bool _6922;\n    if (!_6915)\n    {\n        _6922 = _708_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _6922 = _6915;\n    }\n    if (_6922)\n    {\n        fa_rt_slope = min(1.5f * _6912, 0.100000001490116119384765625f * _6909);\n    }\n    fa_cl_ndir = int(_708_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6938 = fa_cluster_lookup(param);\n    fa_cl_slot = _6938.x;\n    fa_cl_local = _6938.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8112 = fa_linear_to_srgb(param);\n        c = _8112;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8120 = fa_srgb_to_linear(param_1);\n            c = _8120;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _591;\n    if (i.front_facing)\n    {\n        _591 = i.world_normal;\n    }\n    else\n    {\n        _591 = -i.world_normal;\n    }\n    float3 _615 = normalize(i.world_tangent.xyz - (_591 * dot(_591, i.world_tangent.xyz)));\n    float3 _642 = normalize(((_615 * m.x) + ((cross(_591, _615) * i.world_tangent.w) * m.y)) + (_591 * m.z));\n    float3 _645;\n    if (i.front_facing)\n    {\n        _645 = _642;\n    }\n    else\n    {\n        _645 = -_642;\n    }\n    return _645;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _708_fa_env_horizon.w);\n    float param = _708_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8260 = fa_tex_fix(param_2, param_3);\n    float4 _11534 = base_t;\n    _11534.x = _8260.x;\n    _11534.y = _8260.y;\n    _11534.z = _8260.z;\n    base_t = _11534;\n    float4 _8274 = (_11534 * _708_fa_base_color) * i.vertex_color;\n    float3 _11261 = i.world_normal;\n    float2 _11284 = 0.0f.xx;\n    if (_708_fa_maps.z > 0.5f)\n    {\n        float param_4 = _708_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _708_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8309 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8309 * 2.0f) - 1.0f.xxx;\n        bool _8316 = _708_fa_layers_f.w > 0.5f;\n        bool _8323;\n        if (_8316)\n        {\n            _8323 = _708_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8323 = _8316;\n        }\n        if (_8323)\n        {\n            _11284 = m.xy;\n        }\n        else\n        {\n            float3 _8332 = m;\n            float2 _8334 = _8332.xy * _708_fa_maps.x;\n            float3 _11542 = _8332;\n            _11542.x = _8334.x;\n            _11542.y = _8334.y;\n            m = _11542;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _11542;\n            _11261 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _708_fa_env_horizon.w);\n    float param_10 = _708_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8364 = fa_tex_fix(param_12, param_13);\n    float4 _11545 = mrt;\n    _11545.x = _8364.x;\n    _11545.y = _8364.y;\n    _11545.z = _8364.z;\n    mrt = _11545;\n    float4 _8394 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _708_fa_env_horizon.w);\n    float param_14 = _708_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _8394.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8405 = fa_tex_fix(param_16, param_17);\n    float param_18 = _708_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _708_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8437 = fa_tex_fix(param_20, param_21);\n    float _11266 = _708_fa_layers_a.x;\n    float _11267 = _708_fa_layers_a.y;\n    float _11270 = _708_fa_layers_a.z;\n    float _11269 = _708_fa_layers_b.w;\n    float _11272 = _708_fa_layers_c.x;\n    if (_708_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_708_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _11266 *= _8405.y;\n            _11267 *= _8405.z;\n            _11269 *= _8394.w;\n        }\n        if (_708_fa_layers_c.z > 1.5f)\n        {\n            _11270 *= mrt.x;\n            _11272 *= mrt.w;\n        }\n    }\n    Surface _11311 = { _8274.xyz, _8274.w, _11261, clamp(_708_fa_pbr.x * _8364.z, 0.0f, 1.0f), clamp(_708_fa_pbr.y * _8364.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_708_fa_maps.y * (_8405.x - 1.0f)), _708_fa_emissive.xyz + (_708_fa_model_emissive.xyz * _8437), _11266, _11267, _708_fa_layers_b.xyz, _11269, _11270, _708_fa_layers_a.w, _11272, _708_fa_layers_c.y, _708_fa_layers_d.xyz, _708_fa_tr_a.x, _708_fa_tr_a.y, _708_fa_tr_b.xyz, _708_fa_tr_a.z, _708_fa_layers_e.x, _708_fa_layers_e.y, _708_fa_layers_e.z, _708_fa_layers_f.xyz, _708_fa_layers_e.w, _11284 };\n    return _11311;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * asfloat(points.Load(28)));\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1877 = rect.zw - rect.xy;\n    float2 _1881 = _1877 * atlas;\n    float2 _1885 = ddx * _1881;\n    float2 _1889 = ddy * _1881;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1877), clamp(0.5f * log2(max(max(dot(_1885, _1885), dot(_1889, _1889)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1922 = _708_fa_counts.y < 0.5f;\n    bool _1929;\n    if (!_1922)\n    {\n        _1929 = _708_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1929 = _1922;\n    }\n    if (_1929)\n    {\n        return;\n    }\n    float3 _1935 = ddx(world_pos);\n    float3 _1938 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1942 = fa_cluster_texel(param);\n    int _1946 = int(_1942.w);\n    if (_1946 < 1)\n    {\n        return;\n    }\n    int _1956 = int(_708_fa_counts.y + 0.5f);\n    int param_1 = _1956;\n    float4 _1960 = fa_light_texel(param_1);\n    float2 _1963 = _1960.yz;\n    int _1967 = int(_1960.w);\n    int param_2 = _1956 + 1;\n    float4 _1972 = fa_light_texel(param_2);\n    float _1973 = _1972.x;\n    int _1979 = int(_708_fa_counts.w + 0.5f) - 1;\n    int _1983 = int(_1942.z);\n    float3 _2248;\n    for (int k = 0; k < _1946; k++)\n    {\n        int _1996 = _1983 + k;\n        int param_3 = _1967 + (_1996 >> 2);\n        int _2013 = (_1956 + 2) + (int(fa_light_texel(param_3)[_1996 & 3]) * 7);\n        int param_4 = _2013 + 6;\n        float4 _2018 = fa_light_texel(param_4);\n        if (((int(_2018.w + 0.5f) >> _1979) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2013;\n        float4 _2033 = fa_light_texel(param_5);\n        int param_6 = _2013 + 1;\n        float4 _2038 = fa_light_texel(param_6);\n        int param_7 = _2013 + 2;\n        float4 _2043 = fa_light_texel(param_7);\n        float3 _2046 = _2033.xyz;\n        float _2051 = dot(_2046, world_pos) + _2033.w;\n        float3 _2053 = _2038.xyz;\n        float _2058 = dot(_2053, world_pos) + _2038.w;\n        float3 _2060 = _2043.xyz;\n        float _2065 = dot(_2060, world_pos) + _2043.w;\n        bool _2070 = abs(_2051) > 0.5f;\n        bool _2078;\n        if (!_2070)\n        {\n            _2078 = abs(_2058) > 0.5f;\n        }\n        else\n        {\n            _2078 = _2070;\n        }\n        bool _2086;\n        if (!_2078)\n        {\n            _2086 = abs(_2065) > 0.5f;\n        }\n        else\n        {\n            _2086 = _2078;\n        }\n        if (_2086)\n        {\n            continue;\n        }\n        float _2101 = clamp(dot(geo_normal, normalize(_2060)) * _2018.z, 0.0f, 1.0f);\n        if (_2101 <= 0.0f)\n        {\n            continue;\n        }\n        float _2121 = (clamp((0.5f - abs(_2065)) * 10.0f, 0.0f, 1.0f) * _2101) * _2018.x;\n        float2 _2129 = float2(_2051 + 0.5f, 0.5f - _2058);\n        float2 _2139 = float2(dot(_2046, _1935), dot(_2053, _1935));\n        float2 _2149 = float2(dot(_2046, _1938), dot(_2053, _1938));\n        int param_8 = _2013 + 5;\n        float4 _2154 = fa_light_texel(param_8);\n        int param_9 = _2013 + 3;\n        float4 _2159 = fa_light_texel(param_9);\n        int param_10 = _2013 + 4;\n        float4 _2164 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2154.xyz;\n        bool _2174 = _2159.z > _2159.x;\n        if (_2174)\n        {\n            float4 param_11 = _2159;\n            float2 param_12 = _2129;\n            float2 param_13 = _1963;\n            float2 param_14 = _2139;\n            float2 param_15 = _2149;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1973 > 0.5f) && (_1973 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2200 = fa_dc_to_linear(param_16);\n                float4 _11361 = tx;\n                _11361.x = _2200.x;\n                _11361.y = _2200.y;\n                _11361.z = _2200.z;\n                tx = _11361;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2121 * tex_a) * _2154.w, 0.0f, 1.0f).xxx);\n        if (_2164.z > _2164.x)\n        {\n            float4 param_17 = _2164;\n            float2 param_18 = _2129;\n            float2 param_19 = _1963;\n            float2 param_20 = _2139;\n            float2 param_21 = _2149;\n            float4 _2244 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1973 > 1.5f)\n            {\n                float3 param_22 = _2244.xyz;\n                float3 _2254 = fa_dc_to_srgb(param_22);\n                _2248 = _2254;\n            }\n            else\n            {\n                _2248 = _2244.xyz;\n            }\n            float3 _2263 = (_2248 * 2.0f) - 1.0f.xxx;\n            float2 _2268 = _2263.xy * _2018.y;\n            float3 _2290 = (normalize(_2046) * _2268.x) + (normalize(_2053) * _2268.y);\n            float3 _2293 = normalize(normal);\n            normal = normalize(lerp(_2293, normalize((_2293 * max(_2263.z, 0.0500000007450580596923828125f)) + (_2290 - (_2293 * dot(_2293, _2290)))), clamp(_2121 * (_2174 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _8766 = ix < org.x;\n    bool _8775;\n    if (!_8766)\n    {\n        _8775 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8775 = _8766;\n    }\n    bool _8783;\n    if (!_8775)\n    {\n        _8783 = iz < org.y;\n    }\n    else\n    {\n        _8783 = _8775;\n    }\n    bool _8792;\n    if (!_8783)\n    {\n        _8792 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8792 = _8783;\n    }\n    if (_8792)\n    {\n        return 0.0f;\n    }\n    int _8802 = ((ix & 31) * 32) + (iz & 31);\n    int _8807 = base + (_8802 >> 2);\n    float4 _8818 = fa_light_tex.Load(int3(int2(_8807 & 1023, _8807 >> 10), 0));\n    int _8821 = _8802 & 3;\n    float _8825;\n    if (_8821 == 0)\n    {\n        _8825 = _8818.x;\n    }\n    else\n    {\n        float _8833;\n        if (_8821 == 1)\n        {\n            _8833 = _8818.y;\n        }\n        else\n        {\n            float _8841;\n            if (_8821 == 2)\n            {\n                _8841 = _8818.z;\n            }\n            else\n            {\n                _8841 = _8818.w;\n            }\n            _8833 = _8841;\n        }\n        _8825 = _8833;\n    }\n    return float(y < (_8825 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_708_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _8871 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _8876 = _8871.xz - 0.5f.xx;\n    float2 _8879 = floor(_8876);\n    float2 _8883 = _8876 - _8879;\n    int _8887 = int(_8879.x);\n    int _8891 = int(_8879.y);\n    int _8895 = int(_708_fa_weather3.x);\n    int2 _8903 = int2(int(_708_fa_weather3.y), int(_708_fa_weather3.z));\n    int param = _8887;\n    int param_1 = _8891;\n    float _8911 = _8871.y;\n    float param_2 = _8911;\n    int param_3 = _8895;\n    int2 param_4 = _8903;\n    int _8919 = _8887 + 1;\n    int param_5 = _8919;\n    int param_6 = _8891;\n    float param_7 = _8911;\n    int param_8 = _8895;\n    int2 param_9 = _8903;\n    int _8933 = _8891 + 1;\n    int param_10 = _8887;\n    int param_11 = _8933;\n    float param_12 = _8911;\n    int param_13 = _8895;\n    int2 param_14 = _8903;\n    int param_15 = _8919;\n    int param_16 = _8933;\n    float param_17 = _8911;\n    int param_18 = _8895;\n    int2 param_19 = _8903;\n    float _8963 = _8883.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8963), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8963), _8883.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _708_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _8553 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _8563 = _8553 + dot(_8553, _8553.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_8563.x + _8563.y) * _8563.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _8577 = floor(p);\n    float2 _8580 = frac(p);\n    float2 _8588 = (_8580 * _8580) * (3.0f.xx - (_8580 * 2.0f));\n    float2 _8593 = mod(_8577, period.xx);\n    float2 _8600 = mod(_8577 + 1.0f.xx, period.xx);\n    float2 param = _8593;\n    float2 param_1 = float2(_8600.x, _8593.y);\n    float _8612 = _8588.x;\n    float2 param_2 = float2(_8593.x, _8600.y);\n    float2 param_3 = _8600;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _8612), lerp(fa_hash21(param_2), fa_hash21(param_3), _8612), _8588.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _8655 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_8655 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _8663 = xz * 3.0f;\n    float2 _8669 = mod(floor(_8663), 3840.0f.xx);\n    float2 param = _8669 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _8687 = frac(_8663) - 0.5f.xx;\n    float2 param_1 = _8669 + 3.0f.xx;\n    float2 param_2 = _8669 + 29.0f.xx;\n    float2 _8705 = _8687 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _8669 + 17.0f.xx;\n    float _8717 = frac((_708_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _8720 = length(_8705);\n    float _8725 = _8720 - (_8717 * 0.3499999940395355224609375f);\n    return (_8705 / max(_8720, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_8725 * 70.0f) * (((1.0f - _8717) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_8725)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_8687.x), abs(_8687.y))))) * _8655);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _8979 = clamp(_708_fa_weather.x, 0.0f, 1.0f);\n    float wet = _8979;\n    float _8983 = clamp(_708_fa_weather.y, 0.0f, 1.0f);\n    float snow = _8983;\n    float _8987 = clamp(_708_fa_weather.w, 0.0f, 1.0f);\n    float pud = _8987;\n    if (((_8979 <= 0.0f) && (_8983 <= 0.0f)) && (_8987 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9005 = 1.0f - fa_shelter(param);\n    float _9007 = wet;\n    float _9008 = _9007 * _9005;\n    wet = _9008;\n    float _9010 = snow;\n    float _9011 = _9010 * _9005;\n    snow = _9011;\n    float _9013 = pud;\n    float _9014 = _9013 * _9005;\n    pud = _9014;\n    if (((_9008 <= 0.0f) && (_9011 <= 0.0f)) && (_9014 <= 0.0f))\n    {\n        return;\n    }\n    float3 _9029 = s.normal;\n    float _9033 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_9029).y);\n    float _9036 = s.metallic;\n    float _9038 = 1.0f - clamp(_9036, 0.0f, 1.0f);\n    float _9042 = 1.0f - _9033;\n    float _9043 = wet * _9042;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9043) * _9038));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9043);\n    float _9066 = (0.300000011920928955078125f * _9043) * _9038;\n    if (_9066 > s.clearcoat)\n    {\n        s.clearcoat = _9066;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9079;\n    if (pud > 0.0f)\n    {\n        _9079 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9079 = 0.0f;\n    }\n    if (_9079 > 0.0f)\n    {\n        float2 _9097 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _9097 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_9097 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _9130 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _9079) * _9042;\n        if (_9130 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _9130.xxx);\n            float _9145 = clamp(_708_fa_weather2.x, 0.0f, 1.0f);\n            if (_9145 > 0.0f)\n            {\n                float2 param_5 = _9097;\n                float param_6 = _9145;\n                float param_7 = fa_footprint;\n                float2 _9157 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_9157.x, 0.0f, _9157.y) * _9130);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _9130));\n            s.metallic *= (1.0f - _9130);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _9130);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _9130);\n            s.clearcoat = max(s.clearcoat, _9130);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_708_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_9033 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9042;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _9033);\n    s.clearcoat *= _9042;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4905 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _4913 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _4916 = int(_4905);\n    int _4919 = int(_4913);\n    float _4929 = _4913 - float(_4919);\n    int _4984 = (_4916 * 9) + _4919;\n    int _5004 = ((_4916 + 1) * 9) + _4919;\n    return lerp(lerp(_4980[_4984], _4980[_4984 + 1], _4929), lerp(_4980[_5004], _4980[_5004 + 1], _4929), _4905 - float(_4916));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _11170 = false;\n    float _11171 = 1.0f;\n    float _11172 = 1.0f;\n    float _11173 = 1.0f;\n    float _11174 = 0.0f;\n    float _11175 = 0.0f;\n    float _11176 = 0.0f;\n    float _11177 = 0.0f;\n    float _11179 = 1.0f;\n    bool _11180 = false;\n    float3 _11181 = 0.0f.xxx;\n    float _11182 = 1.0f;\n    float _11183 = 1.0f;\n    float _11184 = 1.0f;\n    float _11185 = 0.0f;\n    float _11186 = 0.0f;\n    float3 _11187 = float3(1.0f, 0.0f, 0.0f);\n    float3 _11188 = float3(0.0f, 0.0f, 1.0f);\n    float _11189 = 1.0f;\n    float _11190 = 1.0f;\n    bool _11191 = false;\n    float _11192 = 0.0f;\n    float3 _11193 = float3(1.0f, 0.0f, 0.0f);\n    float _11194 = 0.0f;\n    float _11195 = 0.0f;\n    float3 _11196 = 1.0f.xxx;\n    float _11197 = 0.0f;\n    float _5064 = clamp(s.specular, 0.0f, 1.0f);\n    float _5068 = clamp(s.ior, 1.0f, 3.0f);\n    bool _5073 = (_5064 != 1.0f) || (_5068 != 1.5f);\n    bool _5082;\n    if (!_5073)\n    {\n        _5082 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _5082 = _5073;\n    }\n    if (_5082)\n    {\n        float _5090 = (_5068 - 1.0f) / (_5068 + 1.0f);\n        f0 = lerp(min((_5090 * _5090).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _5064, s.albedo, metallic.xxx);\n        _11171 = lerp(_5064, 1.0f, metallic);\n        _11170 = true;\n    }\n    float _5117 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_5117 > 0.0f)\n    {\n        float _5125 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _11174 = _5117;\n        _11175 = _5125;\n        float _5132 = _5125 * _5125;\n        _11176 = _5132;\n        _11177 = _5132 * _5132;\n        float _5144 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _11179 = _5144;\n        _11172 = 1.0f - (_5117 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5144, 0.0f, 1.0f), 5.0f))));\n        _11170 = true;\n    }\n    float3 _5163 = max(s.sheen_color, 0.0f.xxx);\n    float _5172 = max(_5163.x, max(_5163.y, _5163.z));\n    if (_5172 > 0.0f)\n    {\n        float _5180 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _11180 = true;\n        _11181 = _5163;\n        _11182 = _5180;\n        _11183 = _5180 * _5180;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _5180;\n        float _5197 = fa_sheen_albedo(param, param_1);\n        _11185 = _5197;\n        _11184 = 1.0f - min(_5172 * _5197, 1.0f);\n        _11170 = true;\n    }\n    _11173 = _11172 * _11184;\n    float _5216 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5216 != 0.0f)\n    {\n        float3 _5231 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5231;\n        if (dot(_5231, _5231) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5243 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5243.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5243.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5243.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5247 = t;\n        float3 _5248 = normalize(_5247);\n        t = _5248;\n        float3 _5273 = normalize((_5248 * cos(s.anisotropy_rotation)) + ((cross(n, _5248) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _11187 = _5273;\n        _11188 = cross(n, _5273);\n        float _5283 = roughness * roughness;\n        float _5289 = lerp(_5283, 1.0f, _5216 * _5216);\n        bool _5291 = _5216 > 0.0f;\n        _11189 = _5291 ? _5289 : _5283;\n        _11190 = _5291 ? _5283 : _5289;\n        _11186 = _5216;\n        _11170 = true;\n    }\n    float _5308 = clamp(s.hair, 0.0f, 1.0f);\n    if (_5308 > 0.0f)\n    {\n        float3 _5323 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5323;\n        if (dot(_5323, _5323) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5334 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_5334.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5334.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5334.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5338 = t_1;\n        float3 _5339 = normalize(_5338);\n        t_1 = _5339;\n        float3 _5348 = cross(n, _5339) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _11193 = normalize((t_1 * s.hair_flow.x) + (_5348 * s.hair_flow.y));\n        }\n        else\n        {\n            _11193 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5348 * sin(s.anisotropy_rotation)));\n        }\n        _11191 = true;\n        _11192 = _5308;\n        _11194 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _11195 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _11196 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _11197 = clamp(s.hair_wrap, 0.0f, 1.0f) * _5308;\n        _11170 = true;\n    }\n    FaLayers _11226 = { _11170, _11171, _11172, _11173, _11174, _11175, _11176, _11177, i.world_normal, _11179, _11180, _11181, _11182, _11183, _11184, _11185, _11186, _11187, _11188, _11189, _11190, _11191, _11192, _11193, _11194, _11195, _11196, _11197 };\n    return _11226;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4119_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4119_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_708_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4060 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4060;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_708_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _4716 = (1.0f - _708_fa_rpa_tile.w) - _708_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _4721 = _708_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_4716 > 0.0005000000237487256526947021484375f)\n    {\n        if (_4721)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _708_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4716;\n            }\n        }\n        else\n        {\n            amb = _708_fa_ambient.xyz * _4716;\n        }\n    }\n    bool _4772 = _708_fa_rpa_tile.w > 0.0f;\n    if (_4772)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _708_fa_rpa_tile.xy;\n            float param_4 = _708_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _708_fa_rpa_tile.w);\n        }\n    }\n    bool _4803 = _708_fa_rpb_tile.w > 0.0f;\n    if (_4803)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _708_fa_rpb_tile.xy;\n            float param_7 = _708_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _708_fa_rpb_tile.w);\n        }\n    }\n    if ((_4721 || _4772) || _4803)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _4080 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _4083 = _4080.x;\n    float _4085 = _4080.z;\n    float2 e = float2(_4083, _4085);\n    if (_4080.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_4085)) * ((_4083 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_4083)) * ((_4085 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _9246 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _9251 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _9256 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _9261 = fa_light_texel(param_3);\n    bool _9264 = _9261.z < 0.5f;\n    bool _9272;\n    if (!_9264)\n    {\n        _9272 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _9272 = _9264;\n    }\n    if (_9272)\n    {\n        return 0.0f.xxx;\n    }\n    float _9279 = max(_9246.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9282 = _9251.xyz;\n    float3 _9286 = _9246.xyz;\n    float3 _9290 = (fa_world_pos - _9286) / _9279.xxx;\n    float3 _9299 = min(_9290 + 0.5f.xxx, (_9282 - 0.5f.xxx) - _9290);\n    float _9308 = min(_9299.x, min(_9299.y, _9299.z));\n    if (!(_9308 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9323 = _9282 - 1.0f.xxx;\n    float3 _9324 = clamp(_9290, 0.0f.xxx, _9323);\n    float3 _9332 = min(floor(_9324), max(_9282 - 2.0f.xxx, 0.0f.xxx));\n    float3 _9336 = _9324 - _9332;\n    float3 _9347 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _9279));\n    int _9352 = int(_9256.y + 0.5f);\n    float _9357 = 0.3257350027561187744140625f * n.y;\n    float _9361 = 0.3257350027561187744140625f * n.z;\n    float _9365 = 0.3257350027561187744140625f * n.x;\n    float _9372 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9379 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9388 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9395 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9408 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _9415 = 8 + int(_9261.w);\n    float _9442;\n    float _9455;\n    float _9469;\n    for (int k = 0; k < _9415; k++)\n    {\n        float _9428 = float(k & 1);\n        float _9432 = float((k >> 1) & 1);\n        float _9436 = float((k >> 2) & 1);\n        if (_9428 > 0.5f)\n        {\n            _9442 = _9336.x;\n        }\n        else\n        {\n            _9442 = 1.0f - _9336.x;\n        }\n        if (_9432 > 0.5f)\n        {\n            _9455 = _9336.y;\n        }\n        else\n        {\n            _9455 = 1.0f - _9336.y;\n        }\n        if (_9436 > 0.5f)\n        {\n            _9469 = _9336.z;\n        }\n        else\n        {\n            _9469 = 1.0f - _9336.z;\n        }\n        float _9479 = (_9442 * _9455) * _9469;\n        if (!(_9479 > 0.0f))\n        {\n            continue;\n        }\n        float3 _9492 = min(_9332 + float3(_9428, _9432, _9436), _9323);\n        int _9512 = int(((_9256.x + _9492.x) + (_9251.x * (_9492.y + (_9251.y * _9492.z)))) + 0.5f);\n        float2 _9527 = float2(float(_9512 % _9352) * 10.0f, 1024.0f + (float(_9512 / _9352) * 11.0f));\n        float2 param_4 = _9527 + float2(9.5f, 10.5f);\n        float4 _9535 = fa_gi_fetch(param_4);\n        bool _9538 = _9535.y < 0.5f;\n        bool _9547;\n        if (!_9538)\n        {\n            _9547 = _9535.x > _9261.y;\n        }\n        else\n        {\n            _9547 = _9538;\n        }\n        if (_9547)\n        {\n            continue;\n        }\n        float3 _9559 = _9347 - (_9286 + (_9492 * _9279));\n        float _9562 = length(_9559);\n        float3 _9568 = _9559 / max(_9562, 9.9999997473787516355514526367188e-05f).xxx;\n        float _9578 = max(9.9999997473787516355514526367188e-05f, (dot(-_9568, n) + 1.0f) * 0.5f);\n        float w = _9479 * (_9578 * _9578);\n        float3 param_5 = _9568;\n        float2 param_6 = (_9527 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _9597 = fa_gi_fetch(param_6);\n        float _9604 = _9562 / max(_9256.z, 9.9999997473787516355514526367188e-05f);\n        float _9607 = _9597.x;\n        if (_9604 > _9607)\n        {\n            float _9620 = max(_9597.y - (_9607 * _9607), 0.0f);\n            float _9625 = _9604 - _9607;\n            float _9634 = _9620 / max(_9620 + (_9625 * _9625), 9.9999999600419720025001879548654e-13f);\n            w *= ((_9634 * _9634) * _9634);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _9527 + float2(0.5f, 10.5f);\n        float2 param_8 = _9527 + float2(1.5f, 10.5f);\n        float2 param_9 = _9527 + float2(2.5f, 10.5f);\n        float2 param_10 = _9527 + float2(3.5f, 10.5f);\n        float2 param_11 = _9527 + float2(4.5f, 10.5f);\n        float2 param_12 = _9527 + float2(5.5f, 10.5f);\n        float2 param_13 = _9527 + float2(6.5f, 10.5f);\n        float2 param_14 = _9527 + float2(7.5f, 10.5f);\n        float2 param_15 = _9527 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _9357)) + (fa_gi_fetch(param_9).xyz * _9361)) + (fa_gi_fetch(param_10).xyz * _9365)) + (fa_gi_fetch(param_11).xyz * _9372)) + (fa_gi_fetch(param_12).xyz * _9379)) + (fa_gi_fetch(param_13).xyz * _9388)) + (fa_gi_fetch(param_14).xyz * _9395)) + (fa_gi_fetch(param_15).xyz * _9408)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_9308 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _9758;\n    if (_708_fa_gi.z > 0.5f)\n    {\n        _9758 = _9261.x;\n    }\n    else\n    {\n        _9758 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_9256.w * _9758);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    float3 _9782 = normalize(_708_fa_camera_pos.xyz - fa_world_pos);\n    int _9787 = int(_708_fa_gi.x + 0.5f);\n    int _9792 = int(_708_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _9792) && (k < 8); k++)\n    {\n        int param = _9787 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9782;\n        float3 _9817 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9822 = param_3 * left;\n        acc += (_9817 * _9822);\n        left -= _9822;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_708_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _9851 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9851;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_708_fa_gi_px.x > 0.5f)\n    {\n        float4 _9893 = float4(fa_world_pos, 1.0f);\n        float2 _9912 = float2(dot(_708_fa_ct_vpx, _9893), dot(_708_fa_ct_vpy, _9893)) / max(dot(_708_fa_ct_vpw, _9893), 9.9999997473787516355514526367188e-05f).xx;\n        float _9921;\n        if (_708_fa_ct_a.y > 0.5f)\n        {\n            _9921 = (_9912.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _9921 = 0.5f - (_9912.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_9912.x * 0.5f) + 0.5f, _9921) * _708_fa_ct_a.zw), int2(0, 0), int2(_708_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_708_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _708_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_708_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_708_fa_cl_info.x) + int(_708_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_708_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6879;\n    if (fa_lm.z > 0.5f)\n    {\n        _6879 = 0.0f;\n    }\n    else\n    {\n        _6879 = 1.0f - clamp(_708_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _6890 = _6879 < 1.0f;\n    bool _6896;\n    if (_6890)\n    {\n        int param = li;\n        _6896 = fa_light_baked(param);\n    }\n    else\n    {\n        _6896 = _6890;\n    }\n    return _6896 ? _6879 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _776_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _776_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _895 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _908 = (c - (ru * hx)) - p;\n        float3 _914 = ru * (2.0f * hx);\n        float _920 = max(dot(_914, _914), 9.9999999392252902907785028219223e-09f);\n        float _924 = dot(_908, _914);\n        float t = clamp((-_924) / _920, 0.0f, 1.0f);\n        if (_895)\n        {\n            float _939 = dot(r, _914);\n            float _945 = _920 - (_939 * _939);\n            if (abs(_945) > (9.9999997473787516355514526367188e-06f * _920))\n            {\n                t = clamp(((dot(r, _908) * _939) - _924) / _945, 0.0f, 1.0f);\n            }\n        }\n        return (p + _908) + (_914 * t);\n    }\n    float3 q = p;\n    float _977 = dot(r, axis);\n    bool _985;\n    if (_895)\n    {\n        _985 = abs(_977) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _985 = _895;\n    }\n    if (_985)\n    {\n        float _995 = dot(c - p, axis) / _977;\n        if (_995 > 0.0f)\n        {\n            q = p + (r * _995);\n        }\n    }\n    float3 _1008 = q - c;\n    float2 xy = float2(dot(_1008, ru), dot(_1008, uu));\n    if (shape > 0.5f)\n    {\n        float _1023 = length(xy);\n        if (_1023 > hx)\n        {\n            xy *= (hx / _1023);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _657 = abs(d);\n    float _659 = _657.x;\n    float _661 = _657.y;\n    bool _662 = _659 >= _661;\n    bool _670;\n    if (_662)\n    {\n        _670 = _659 >= _657.z;\n    }\n    else\n    {\n        _670 = _662;\n    }\n    int _671;\n    if (_670)\n    {\n        _671 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _685;\n        if (_661 >= _657.z)\n        {\n            _685 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _685 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _671 = _685;\n    }\n    return _671;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _815 = dot(d, right);\n    float _819 = dot(d, up);\n    float _830;\n    if (((_815 * _815) + (_819 * _819)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _830 = atan2(_819, _815) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _830 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_830 - floor(_830)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1061 = fa_light_base(param);\n    bool _1065 = _708_fa_ambient.w > 4.5f;\n    int param_1 = _1061;\n    float4 _1069 = fa_light_texel(param_1);\n    int param_2 = _1061 + 1;\n    float4 _1074 = fa_light_texel(param_2);\n    float _1077 = _1074.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1089 = _1065 && (_1077 > 2.5f);\n    fa_light_is_area = _1089;\n    bool _1091 = _1077 < 0.5f;\n    float3 l;\n    if (_1091)\n    {\n        l = normalize(_1069.xyz);\n        if (_1065)\n        {\n            int param_3 = _1061 + 6;\n            float4 _1105 = fa_light_texel(param_3);\n            if (_1105.z > 0.5f)\n            {\n                int param_4 = _1061 + 4;\n                float4 _1115 = fa_light_texel(param_4);\n                int param_5 = _1061 + 5;\n                float4 _1120 = fa_light_texel(param_5);\n                float2 param_6 = _1105.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1115.xyz) * _1115.w, (-dot(world_pos, _1120.xyz)) * _1120.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1150 = _1069.xyz;\n        float3 _1152 = _1150 - world_pos;\n        float3 to_light = _1152;\n        float _1155 = length(_1152);\n        float reach = _1155;\n        bool front = true;\n        if (_1089)\n        {\n            int param_8 = _1061 + 7;\n            reach = max(_1155 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1061 + 4;\n            float4 _1179 = fa_light_texel(param_9);\n            int param_10 = _1061 + 5;\n            float4 _1184 = fa_light_texel(param_10);\n            int param_11 = _1061 + 6;\n            float4 _1189 = fa_light_texel(param_11);\n            float _1190 = _1189.w;\n            int param_12 = _1061 + 2;\n            float3 _1197 = normalize(fa_light_texel(param_12).xyz);\n            bool _1199 = _1190 > 1.5f;\n            bool _1207;\n            if (!_1199)\n            {\n                _1207 = dot(_1197, to_light) < 0.0f;\n            }\n            else\n            {\n                _1207 = _1199;\n            }\n            front = _1207;\n            float3 r = 0.0f.xxx;\n            float3 _1216 = _708_fa_camera_pos.xyz - world_pos;\n            bool _1220 = dot(n, n) > 0.5f;\n            bool _1228;\n            if (_1220)\n            {\n                _1228 = dot(_1216, _1216) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1228 = _1220;\n            }\n            if (_1228)\n            {\n                r = reflect(-normalize(_1216), normalize(n));\n            }\n            float3 param_13 = _1150;\n            float3 param_14 = _1197;\n            float3 param_15 = _1179.xyz;\n            float3 param_16 = _1184.xyz;\n            float param_17 = _1179.w;\n            float param_18 = _1184.w;\n            float param_19 = _1190;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1264 = length(to_light);\n        dist = _1264;\n        l = to_light / max(_1264, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1278 = reach / max(_1069.w, 0.001000000047497451305389404296875f);\n        float _1284 = clamp(1.0f - (_1278 * _1278), 0.0f, 1.0f);\n        float _1286;\n        if (front)\n        {\n            _1286 = _1284 * _1284;\n        }\n        else\n        {\n            _1286 = 0.0f;\n        }\n        atten = _1286;\n        bool _1297 = _1077 < 2.5f;\n        if ((_1077 > 1.5f) && _1297)\n        {\n            int param_22 = _1061 + 2;\n            float4 _1305 = fa_light_texel(param_22);\n            float _1315 = _1305.w;\n            int param_23 = _1061 + 3;\n            float4 _1320 = fa_light_texel(param_23);\n            float _1321 = _1320.x;\n            float cos_inner = _1321;\n            if (_1321 > 1.5f)\n            {\n                cos_inner = lerp(_1315, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1315, cos_inner, dot(-l, normalize(_1305.xyz)));\n        }\n        if (_1065 && (_1077 < 1.5f))\n        {\n            int param_24 = _1061 + 6;\n            float4 _1345 = fa_light_texel(param_24);\n            if (_1345.z > 0.5f)\n            {\n                float3 _1353 = -to_light;\n                int param_25 = _1061 + 4;\n                int param_26 = _1061 + 5;\n                float3 _1367 = fa_light_texel(param_25).xyz;\n                float3 _1371 = fa_light_texel(param_26).xyz;\n                float3 _1380 = float3(dot(_1353, _1367), dot(_1353, _1371), dot(_1353, cross(_1367, _1371)));\n                float3 param_27 = _1380;\n                int _1384 = fa_cube_face(param_27);\n                int param_28 = _1384;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1411 = float2(dot(_1380, cross(param_29, param_30)), dot(_1380, param_30)) / max(dot(_1380, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1415 = _1384 / 3;\n                float2 param_31 = _1345.xy + (float2(float(_1384 - (_1415 * 3)), float(_1415)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1411.x), 0.5f - (0.5f * _1411.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1061 + 7;\n            float4 _1445 = fa_light_texel(param_33);\n            if (_1445.z > 0.5f)\n            {\n                int param_34 = _1061 + 2;\n                int param_35 = _1061 + 4;\n                int param_36 = _1061 + 5;\n                float2 param_37 = _1445.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1065 && _1297)\n            {\n                int param_42 = _1061 + 6;\n                float4 _1492 = fa_light_texel(param_42);\n                int param_43 = _1061 + 7;\n                float4 _1497 = fa_light_texel(param_43);\n                bool _1500 = _1492.z > 0.5f;\n                bool _1507;\n                if (!_1500)\n                {\n                    _1507 = _1497.z > 0.5f;\n                }\n                else\n                {\n                    _1507 = _1500;\n                }\n                if (_1507)\n                {\n                    int param_44 = _1061 + 2;\n                    float4 _1514 = fa_light_texel(param_44);\n                    float3 _1518 = normalize(_1514.xyz);\n                    int param_45 = _1061 + 4;\n                    float4 _1523 = fa_light_texel(param_45);\n                    int param_46 = _1061 + 5;\n                    float4 _1528 = fa_light_texel(param_46);\n                    if (_1500)\n                    {\n                        float3 _1536 = -to_light;\n                        float _1543 = _1514.w;\n                        float _1559 = 0.5f / max(dot(_1536, _1518) * (sqrt(max(1.0f - (_1543 * _1543), 0.0f)) / max(_1543, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1492.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1536, _1523.xyz) * _1559), 0.5f - (dot(_1536, _1528.xyz) * _1559));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1497.z > 0.5f)\n                    {\n                        float2 param_49 = _1497.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1518;\n                        float3 param_52 = _1523.xyz;\n                        float3 param_53 = _1528.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11158 = _1074.xyz * atten;\n    if (_1065)\n    {\n        _11158 *= fa_light_tint;\n    }\n    int _1628;\n    if (_1091)\n    {\n        _1628 = 0;\n    }\n    else\n    {\n        _1628 = ((_1077 > 1.5f) && (_1077 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _11169 = { l, _11158, atten, 1.0f, dist, _1628 };\n    return _11169;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2360;\n    if (i == 0)\n    {\n        _2360 = _2370_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2376;\n        if (i == 1)\n        {\n            _2376 = _2370_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2384;\n            if (i == 2)\n            {\n                _2384 = _2370_fa_shadow_split.z;\n            }\n            else\n            {\n                _2384 = _2370_fa_shadow_split.w;\n            }\n            _2376 = _2384;\n        }\n        _2360 = _2376;\n    }\n    return _2360;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2417 = fa_shadow_depth(param, param_1);\n    float _2421;\n    if (conv.x < 0.5f)\n    {\n        _2421 = _2417;\n    }\n    else\n    {\n        _2421 = (conv.y * conv.z) / (conv.z - (_2417 * (conv.z - conv.y)));\n    }\n    return _2421;\n}\n\nfloat fa_shadow_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2467 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2473 = float2(cos(_2467), sin(_2467));\n    float2 dir = _2473;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2482;\n        if (k < 0.0f)\n        {\n            _2482 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2482 = k;\n        }\n        float _2501 = clamp((_2482 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2520 = sqrt((float(i) + 0.5f) * 0.0625f) * _2501;\n            float2 param_3 = uv + (dir * (_2370_fa_shadow_bias.zw * _2520));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2534 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2534 < (zr - (_2520 * plane)))\n            {\n                sum += _2534;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2562 = sum / cnt;\n        float _2572;\n        if (k < 0.0f)\n        {\n            _2572 = (-k) / max(_2562, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2572 = k;\n        }\n        radius = clamp(((max(zr - _2562, 0.0f) * unit) * _2572) / texel_m, 1.5f, 16.0f);\n        dir = _2473;\n    }\n    float lit = 0.0f;\n    int _2598 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2598; i_1++)\n    {\n        float _2617 = sqrt((float(i_1) + 0.5f) / float(_2598)) * radius;\n        float2 param_7 = uv + (dir * (_2370_fa_shadow_bias.zw * _2617));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2617 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2598);\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2663 = max(_2370_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2668 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2674 = sqrt(1.0f - (_2668 * _2668));\n    float _2682 = min(_2674 / max(_2668, 0.20000000298023223876953125f), 4.0f);\n    float _2687;\n    if (_2370_fa_shadow_bias.y > 0.0f)\n    {\n        _2687 = _2370_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2687 = 1.5f * _2370_fa_shadow_info[ci].x;\n    }\n    float4 _2712 = mul(float4(world + (n * (_2687 * _2674)), 1.0f), _2370_fa_shadow_mat[ci]);\n    float _2719 = _2712.x;\n    bool _2722 = _2719 < _2370_fa_shadow_rect[ci].x;\n    bool _2731;\n    if (!_2722)\n    {\n        _2731 = _2719 > _2370_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2731 = _2722;\n    }\n    bool _2740;\n    if (!_2731)\n    {\n        _2740 = _2712.y < _2370_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2740 = _2731;\n    }\n    bool _2749;\n    if (!_2740)\n    {\n        _2749 = _2712.y > _2370_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2749 = _2740;\n    }\n    bool _2756;\n    if (!_2749)\n    {\n        _2756 = _2712.z > 1.0f;\n    }\n    else\n    {\n        _2756 = _2749;\n    }\n    if (_2756)\n    {\n        return -1.0f;\n    }\n    float _2764;\n    if (_2370_fa_shadow_bias.x > 0.0f)\n    {\n        _2764 = _2370_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2764 = 1.5f * _2370_fa_shadow_info[ci].x;\n    }\n    float2 param = _2712.xy;\n    float4 param_1 = _2370_fa_shadow_rect[ci];\n    float param_2 = _2712.z - ((_2764 * (1.0f + (0.5f * _2682))) / _2663);\n    float param_3 = _2370_fa_shadow_info[ci].x;\n    float param_4 = _2663;\n    float param_5 = _2663 * 0.25f;\n    float param_6 = ((_2370_fa_shadow_info[ci].x * min(_2682, 3.0f)) * 0.5f) / _2663;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2370_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2370_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_708_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3142 = int(_2370_fa_shadow_cfg.x + 0.5f);\n    if (_3142 < 1)\n    {\n        return 1.0f;\n    }\n    float _3157 = dot(world - _2370_fa_shadow_eye.xyz, _2370_fa_shadow_fwd.xyz);\n    int param = _3142 - 1;\n    if (_3157 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _3169 = _3142 > 1;\n    bool _3176;\n    if (_3169)\n    {\n        _3176 = _3157 > _2370_fa_shadow_split.x;\n    }\n    else\n    {\n        _3176 = _3169;\n    }\n    if (_3176)\n    {\n        ci = 1;\n    }\n    bool _3180 = _3142 > 2;\n    bool _3187;\n    if (_3180)\n    {\n        _3187 = _3157 > _2370_fa_shadow_split.y;\n    }\n    else\n    {\n        _3187 = _3180;\n    }\n    if (_3187)\n    {\n        ci = 2;\n    }\n    bool _3191 = _3142 > 3;\n    bool _3198;\n    if (_3191)\n    {\n        _3198 = _3157 > _2370_fa_shadow_split.z;\n    }\n    else\n    {\n        _3198 = _3191;\n    }\n    if (_3198)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3209 = min(_3142, 4);\n    float _3250;\n    for (int c = ci; c < _3209; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3229 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3229;\n            break;\n        }\n        if (_3229 < 0.0f)\n        {\n            continue;\n        }\n        s = _3229;\n        ci = c;\n        if (_2370_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3250 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3250 = _2370_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3269 = _2370_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3250, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_3157 - (fa_shadow_split_at(param_7) - _3269)) / _3269, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3301;\n        if ((ci + 1) < _3142)\n        {\n            _3301 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3301 = 1.0f;\n        }\n        s = lerp(s, _3301, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _3409 = _708_fa_ct_b.y > 0.5f;\n    bool _3415;\n    if (_3409)\n    {\n        _3415 = _708_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3415 = _3409;\n    }\n    if (_3415)\n    {\n        float _3429 = dot(_708_fa_ct_fwd.xyz, fa_world_pos) + _708_fa_ct_fwd.w;\n        float4 _3437 = float4(fa_world_pos, 1.0f);\n        float _3443 = dot(_708_fa_ct_vpw, _3437);\n        if (_3443 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3462 = float2(dot(_708_fa_ct_vpx, _3437), dot(_708_fa_ct_vpy, _3437)) / _3443.xx;\n            float _3467 = (_3462.x * 0.5f) + 0.5f;\n            float _3471;\n            if (_708_fa_ct_a.y > 0.5f)\n            {\n                _3471 = (_3462.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3471 = 0.5f - (_3462.y * 0.5f);\n            }\n            bool _3487 = _3467 >= 0.0f;\n            bool _3493;\n            if (_3487)\n            {\n                _3493 = _3467 < 1.0f;\n            }\n            else\n            {\n                _3493 = _3487;\n            }\n            bool _3499;\n            if (_3493)\n            {\n                _3499 = _3471 >= 0.0f;\n            }\n            else\n            {\n                _3499 = _3493;\n            }\n            bool _3505;\n            if (_3499)\n            {\n                _3505 = _3471 < 1.0f;\n            }\n            else\n            {\n                _3505 = _3499;\n            }\n            if (_3505)\n            {\n                float4 _3530 = fa_screen_tex.Load(int3(clamp(int2(float2(_3467, _3471) * _708_fa_ct_a.zw), int2(0, 0), int2(_708_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3533 = _3530.w > 0.5f;\n                bool _3549;\n                if (_3533)\n                {\n                    _3549 = abs(_3429 - _3530.x) <= (((0.00200000009499490261077880859375f * _3429) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3549 = _3533;\n                }\n                if (_3549)\n                {\n                    rt_hit = true;\n                    rt_vis = _3530.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3556 = !rt_hit;\n    bool _3563;\n    if (!_3556)\n    {\n        _3563 = _708_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3563 = _3556;\n    }\n    if (_3563)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3579;\n        if (_708_fa_ct_b.z > 0.5f)\n        {\n            _3579 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3579 = rt_vis;\n        }\n        return _3579;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _3602 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _3605 = _3602.w > 0.5f;\n    bool _3615;\n    if (_3605)\n    {\n        _3615 = abs(d - _3602.x) <= tol;\n    }\n    else\n    {\n        _3615 = _3605;\n    }\n    if (_3615)\n    {\n        best = min(best, mod(floor(_3602.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2822 = _708_fa_pbr.z < 0.5f;\n    bool _2829;\n    if (!_2822)\n    {\n        _2829 = _2370_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2829 = _2822;\n    }\n    if (_2829)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2370_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2842 = fa_light_texel(param);\n    float _2843 = _2842.x;\n    if (_2843 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2852 = int(_2843 + 0.5f);\n    int param_1 = _2852;\n    float4 _2856 = fa_light_texel(param_1);\n    int param_2 = _2852 + 1;\n    float4 _2861 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2864 = _2856.y;\n    if (_2864 > 0.0f)\n    {\n        float _2881 = 1.0f - smoothstep(0.75f * _2864, _2864, length(world - _2370_fa_shadow_eye.xyz));\n        fade = _2881;\n        if (_2881 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2856.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2905 = (_2852 + 2) + (face * 6);\n    int param_4 = _2905;\n    int param_5 = _2905 + 1;\n    int param_6 = _2905 + 3;\n    float4 _2919 = fa_light_texel(param_6);\n    int param_7 = _2905 + 4;\n    float4 _2924 = fa_light_texel(param_7);\n    int param_8 = _2905 + 5;\n    float4 _2929 = fa_light_texel(param_8);\n    float _2941 = _2929.x * max(dot(_2919, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2946 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2969 = clamp(dot(n, _2919.xyz), -1.0f, 1.0f);\n    float _2988 = min(sqrt(1.0f - (_2969 * _2969)) / max(abs(dot(n, world - lpos)) / max(dot(_2919, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _2991 = _2861.y;\n    float _2993;\n    if (_2991 > 0.0f)\n    {\n        _2993 = _2991;\n    }\n    else\n    {\n        _2993 = 1.5f * _2941;\n    }\n    float4 _3013 = float4(world + (n * (_2993 * sqrt(1.0f - (_2946 * _2946)))), 1.0f);\n    float _3017 = dot(_2919, _3013);\n    float _3020 = _2929.y;\n    if (_3017 < _3020)\n    {\n        return 1.0f;\n    }\n    float2 _3035 = float2(dot(fa_light_texel(param_4), _3013), dot(fa_light_texel(param_5), _3013)) / _3017.xx;\n    float _3037 = _3035.x;\n    bool _3040 = _3037 < _2924.x;\n    bool _3049;\n    if (!_3040)\n    {\n        _3049 = _3037 > _2924.z;\n    }\n    else\n    {\n        _3049 = _3040;\n    }\n    bool _3058;\n    if (!_3049)\n    {\n        _3058 = _3035.y < _2924.y;\n    }\n    else\n    {\n        _3058 = _3049;\n    }\n    bool _3067;\n    if (!_3058)\n    {\n        _3067 = _3035.y > _2924.w;\n    }\n    else\n    {\n        _3067 = _3058;\n    }\n    if (_3067)\n    {\n        return 1.0f;\n    }\n    float _3073 = _2861.x;\n    float _3075;\n    if (_3073 > 0.0f)\n    {\n        _3075 = _3073;\n    }\n    else\n    {\n        _3075 = 1.5f * _2941;\n    }\n    float2 param_9 = _3035;\n    float4 param_10 = _2924;\n    float param_11 = _3017 - (_3075 * (1.0f + (0.5f * _2988)));\n    float param_12 = _2941;\n    float param_13 = 1.0f;\n    float param_14 = _2929.z * 0.25f;\n    float param_15 = (_2941 * min(_2988, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _3020, _2929.z);\n    int param_17 = int(_2856.z + 0.5f);\n    float param_18 = _2856.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _3635 = _708_fa_ct_b.w > 0.5f;\n    bool _3641;\n    if (_3635)\n    {\n        _3641 = _708_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3641 = _3635;\n    }\n    bool _3647;\n    if (_3641)\n    {\n        _3647 = _2370_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3647 = _3641;\n    }\n    if (_3647)\n    {\n        int param = (int(_2370_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3659 = fa_light_texel(param);\n        float _3660 = _3659.z;\n        if (_3660 > 0.5f)\n        {\n            traced = true;\n            float _3673 = dot(_708_fa_ct_fwd.xyz, world) + _708_fa_ct_fwd.w;\n            float _3679 = ((0.00200000009499490261077880859375f * _3673) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _3685 = float4(world, 1.0f);\n            float _3690 = dot(_708_fa_ct_vpw, _3685);\n            if (_3690 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3707 = float2(dot(_708_fa_ct_vpx, _3685), dot(_708_fa_ct_vpy, _3685)) / _3690.xx;\n                float _3712 = (_3707.x * 0.5f) + 0.5f;\n                float _3716;\n                if (_708_fa_ct_a.y > 0.5f)\n                {\n                    _3716 = (_3707.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3716 = 0.5f - (_3707.y * 0.5f);\n                }\n                bool _3732 = _3712 >= 0.0f;\n                bool _3738;\n                if (_3732)\n                {\n                    _3738 = _3712 < 1.0f;\n                }\n                else\n                {\n                    _3738 = _3732;\n                }\n                bool _3744;\n                if (_3738)\n                {\n                    _3744 = _3716 >= 0.0f;\n                }\n                else\n                {\n                    _3744 = _3738;\n                }\n                bool _3750;\n                if (_3744)\n                {\n                    _3750 = _3716 < 1.0f;\n                }\n                else\n                {\n                    _3750 = _3744;\n                }\n                if (_3750)\n                {\n                    int2 _3757 = int2(_708_fa_ct_a.zw);\n                    int2 _3768 = clamp(int2(float2(_3712, _3716) * _708_fa_ct_a.zw), int2(0, 0), _3757 - int2(1, 1));\n                    float _3772;\n                    if (_3660 < 1.5f)\n                    {\n                        _3772 = 1.0f;\n                    }\n                    else\n                    {\n                        _3772 = (_3660 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3787 = fa_screen_tex.Load(int3(_3768, 0));\n                    bool _3790 = _3787.w > 0.5f;\n                    bool _3800;\n                    if (_3790)\n                    {\n                        _3800 = abs(_3673 - _3787.x) <= _3679;\n                    }\n                    else\n                    {\n                        _3800 = _3790;\n                    }\n                    if (_3800)\n                    {\n                        best = mod(floor(_3787.z / _3772), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3768 + int2(-1, -1);\n                        int2 param_2 = _3757;\n                        float param_3 = _3673;\n                        float param_4 = _3679;\n                        float param_5 = _3772;\n                        float param_6 = best;\n                        float _3826 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3826;\n                        int2 param_7 = _3768 + int2(0, -1);\n                        int2 param_8 = _3757;\n                        float param_9 = _3673;\n                        float param_10 = _3679;\n                        float param_11 = _3772;\n                        float param_12 = _3826;\n                        float _3841 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3841;\n                        int2 param_13 = _3768 + int2(1, -1);\n                        int2 param_14 = _3757;\n                        float param_15 = _3673;\n                        float param_16 = _3679;\n                        float param_17 = _3772;\n                        float param_18 = _3841;\n                        float _3856 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3856;\n                        int2 param_19 = _3768 + int2(-1, 0);\n                        int2 param_20 = _3757;\n                        float param_21 = _3673;\n                        float param_22 = _3679;\n                        float param_23 = _3772;\n                        float param_24 = _3856;\n                        float _3871 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3871;\n                        int2 param_25 = _3768 + int2(1, 0);\n                        int2 param_26 = _3757;\n                        float param_27 = _3673;\n                        float param_28 = _3679;\n                        float param_29 = _3772;\n                        float param_30 = _3871;\n                        float _3886 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3886;\n                        int2 param_31 = _3768 + int2(-1, 1);\n                        int2 param_32 = _3757;\n                        float param_33 = _3673;\n                        float param_34 = _3679;\n                        float param_35 = _3772;\n                        float param_36 = _3886;\n                        float _3901 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3901;\n                        int2 param_37 = _3768 + int2(0, 1);\n                        int2 param_38 = _3757;\n                        float param_39 = _3673;\n                        float param_40 = _3679;\n                        float param_41 = _3772;\n                        float param_42 = _3901;\n                        float _3916 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3916;\n                        int2 param_43 = _3768 + int2(1, 1);\n                        int2 param_44 = _3757;\n                        float param_45 = _3673;\n                        float param_46 = _3679;\n                        float param_47 = _3772;\n                        float param_48 = _3916;\n                        float _3931 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3931;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _3934 = !traced;\n    bool _3941;\n    if (!_3934)\n    {\n        _3941 = _708_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3941 = _3934;\n    }\n    if (_3941)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6093 = _708_fa_ct_a.x < 0.5f;\n    bool _6100;\n    if (!_6093)\n    {\n        _6100 = _2370_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6100 = _6093;\n    }\n    if (_6100)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2370_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6113 = fa_light_texel(param);\n    float _6114 = _6113.y;\n    float len = _6114;\n    if (_6114 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6126 = length(world - _708_fa_camera_pos.xyz);\n    float _6135 = 1.0f - smoothstep(0.5f * _708_fa_ct_b.x, _708_fa_ct_b.x, _6126);\n    if (_6135 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6141 = len;\n    float _6144 = min(_6141, 0.89999997615814208984375f * dist);\n    len = _6144;\n    float _6149 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6126);\n    float _6154 = _6149 + (0.5f * _6144);\n    float3 _6160 = world + (gn * _6149);\n    float _6162 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6223;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6177 = (float(k) + _6162) * 0.083333335816860198974609375f;\n        float3 _6185 = _6160 + (l * (_6177 * len));\n        float4 _6191 = float4(_6185, 1.0f);\n        float _6196 = dot(_708_fa_ct_vpw, _6191);\n        if (_6196 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6214 = float2(dot(_708_fa_ct_vpx, _6191), dot(_708_fa_ct_vpy, _6191)) / _6196.xx;\n        float _6218 = _6214.x * 0.5f;\n        float _6219 = _6218 + 0.5f;\n        if (_708_fa_ct_a.y > 0.5f)\n        {\n            _6223 = (_6214.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6223 = 0.5f - (_6214.y * 0.5f);\n        }\n        bool _6239 = _6219 < 0.0f;\n        bool _6246;\n        if (!_6239)\n        {\n            _6246 = _6219 >= 1.0f;\n        }\n        else\n        {\n            _6246 = _6239;\n        }\n        bool _6253;\n        if (!_6246)\n        {\n            _6253 = _6223 < 0.0f;\n        }\n        else\n        {\n            _6253 = _6246;\n        }\n        bool _6260;\n        if (!_6253)\n        {\n            _6260 = _6223 >= 1.0f;\n        }\n        else\n        {\n            _6260 = _6253;\n        }\n        if (_6260)\n        {\n            break;\n        }\n        float4 _6284 = fa_screen_tex.Load(int3(clamp(int2(float2(_6219, _6223) * _708_fa_ct_a.zw), int2(0, 0), int2(_708_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6284.w < 0.5f)\n        {\n            continue;\n        }\n        float _6302 = (dot(_708_fa_ct_fwd.xyz, _6185) + _708_fa_ct_fwd.w) - _6284.x;\n        if ((_6302 > _6149) && (_6302 < _6154))\n        {\n            occ = max(occ, (1.0f - (_6177 * _6177)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6219, 0.5f - _6218), min(_6223, 1.0f - _6223))));\n        }\n    }\n    return 1.0f - (occ * _6135);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _6964 = fa_baked_keep(param);\n    if (_6964 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _11239 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _11239;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6990 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _11241 = _6990.color;\n    float _11242 = _6990.attenuation;\n    float _11243 = _6990.shadow;\n    bool _6993 = _6990.type == 0;\n    if (_6993 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6990.direction;\n        float _7004 = fa_shadow_factor(param_5, param_6);\n        _11243 = _7004;\n        _11241 *= _7004;\n    }\n    else\n    {\n        bool _7015 = _6990.type != 0;\n        bool _7021;\n        if (_7015)\n        {\n            _7021 = _11242 > 0.0f;\n        }\n        else\n        {\n            _7021 = _7015;\n        }\n        if (_7021)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6990.direction;\n            float _7040 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11243 = _7040;\n            _11241 *= _7040;\n        }\n    }\n    bool _7050 = _708_fa_ct_a.x > 0.5f;\n    bool _7056;\n    if (_7050)\n    {\n        _7056 = _11242 > 0.0f;\n    }\n    else\n    {\n        _7056 = _7050;\n    }\n    if (_7056)\n    {\n        float _7063;\n        if (_6993)\n        {\n            _7063 = 1000000000.0f;\n        }\n        else\n        {\n            _7063 = _6990._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6990.direction;\n        float param_18 = _7063;\n        float _7081 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11243 *= _7081;\n        _11241 *= _7081;\n    }\n    float _7094 = _11242;\n    float _7095 = _7094 * _6964;\n    _11242 = _7095;\n    float3 _7099 = _11241;\n    float3 _7100 = _7099 * _6964;\n    _11241 = _7100;\n    LightSample _11258 = { _6990.direction, _7100, _7095, _11243, _6990._distance, _6990.type };\n    return _11258;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _7134 = v - (n * dot(v, n));\n    float3 t = _7134;\n    float _7138 = dot(_7134, _7134);\n    float l2 = _7138;\n    if (_7138 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _7148;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _7148 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _7148 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _7148;\n        l2 = dot(_7148, _7148);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _7535;\n    if ((j == 0) || (j == 7))\n    {\n        _7535 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7545;\n        if ((j == 3) || (j == 4))\n        {\n            _7545 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7545 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7535 = _7545;\n    }\n    float _7566;\n    if ((j == 1) || (j == 2))\n    {\n        _7566 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7575;\n        if ((j == 5) || (j == 6))\n        {\n            _7575 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7575 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7566 = _7575;\n    }\n    return (pc + (ex * _7535)) + (ey * _7566);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _7183 = dot(a, a);\n    float _7187 = dot(b, b);\n    if ((_7183 < 1.0000000195414813782625560981111e-24f) || (_7187 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7201 = a * rsqrt(_7183);\n    float3 _7206 = b * rsqrt(_7187);\n    float _7210 = dot(_7201, _7206);\n    float _7213 = abs(_7210);\n    float g = (((((((((((0.0416471660137176513671875f * _7213) - 0.1924748718738555908203125f) * _7213) + 0.4179156124591827392578125f) * _7213) - 0.616057217121124267578125f) * _7213) + 0.777722418308258056640625f) * _7213) - 0.999542415142059326171875f) * _7213) + 1.570791721343994140625f;\n    if (_7210 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_7210 * _7210), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_7201, _7206) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _7270 = a.z > 0.0f;\n    bool _7274 = b.z > 0.0f;\n    if (_7270 && _7274)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7270 != _7274)\n        {\n            float3 _7309 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7309.z = 0.0f;\n            if (_7270)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7309;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7309;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _7309;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7309;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _7358 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7384 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7410 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7436 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _7358;\n    float3 param_1 = _7384;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7384;\n    float3 param_7 = _7410;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7410;\n    float3 param_13 = _7436;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7436;\n    float3 param_19 = _7358;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _7604 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _7622;\n    for (int k = 0; k < (2 * _7604); k++)\n    {\n        bool _7619 = k >= _7604;\n        if (_7619)\n        {\n            _7622 = k - _7604;\n        }\n        else\n        {\n            _7622 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7604 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7668 = 2 * _7622;\n            int param_4 = _7668 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7668 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7668 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _7705 = _7619.xxxx;\n        float4 param_16 = float4(_7705.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _7705.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _7705.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _7705.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7716 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7619)\n        {\n            float2 _11511 = sum;\n            _11511.y = _11511.y + _7716;\n            sum = _11511;\n        }\n        else\n        {\n            float2 _11514 = sum;\n            _11514.x = _11514.x + _7716;\n            sum = _11514;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7740 = fa_light_base(param);\n    int param_1 = _7740;\n    int param_2 = _7740 + 1;\n    int param_3 = _7740 + 2;\n    int param_4 = _7740 + 4;\n    float4 _7762 = fa_light_texel(param_4);\n    int param_5 = _7740 + 5;\n    float4 _7767 = fa_light_texel(param_5);\n    int param_6 = _7740 + 6;\n    float4 _7772 = fa_light_texel(param_6);\n    float _7773 = _7772.w;\n    float3 _7778 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7780 = _7773 < 1.5f;\n    bool _7787;\n    if (_7780)\n    {\n        _7787 = dot(normalize(fa_light_texel(param_3).xyz), _7778) >= 0.0f;\n    }\n    else\n    {\n        _7787 = _7780;\n    }\n    if (_7787)\n    {\n        return 0.0f.xxx;\n    }\n    bool _7796 = (_7773 > 0.5f) && _7780;\n    float _7800 = _7796 ? 1.0539000034332275390625f : 1.0f;\n    float3 _7803 = _7762.xyz;\n    float _7805 = _7762.w;\n    float3 _7811 = _7767.xyz;\n    float _7813 = _7767.w;\n    float3 up = _7811 * (_7813 * _7800);\n    float _7819;\n    if (_7796)\n    {\n        _7819 = (3.1415927410125732421875f * _7805) * _7805;\n    }\n    else\n    {\n        _7819 = (4.0f * _7805) * _7813;\n    }\n    if (_7773 > 1.5f)\n    {\n        float3 _7845 = cross(_7803, -_7778);\n        float3 perp = _7845;\n        float _7849 = dot(_7845, _7845);\n        float3 _7852;\n        if (_7849 > 1.0000000133514319600180897396058e-10f)\n        {\n            _7852 = perp * rsqrt(_7849);\n        }\n        else\n        {\n            _7852 = _7811;\n        }\n        perp = _7852;\n        up = _7852 * _7813;\n    }\n    float _7873 = max(_7819, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _7883 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _7883;\n    float3 param_10 = n;\n    float3 param_11 = _7778;\n    float3 param_12 = _7883;\n    float3 param_13 = n;\n    float3 param_14 = _7803 * (_7805 * _7800);\n    float3 param_15 = _7883;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _7914 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _7914;\n    float2 param_21 = _7914 + float2(64.0f, 0.0f);\n    float4 _7924 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7773;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _7936 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7936.x) + (((f0 * _7924.x) + ((f90.xxx - f0) * _7924.y)) * _7936.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_7778, _7778)) + _7873) / _7873) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5704 = 1.0f / alpha;\n    return ((2.0f + _5704) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _5704)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _5739 = max(dot(L.nc, l), 0.0f);\n    float _5745 = max(dot(L.nc, h), 0.0f);\n    float _5754 = ((_5745 * _5745) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _5754) * _5754)) * (0.5f / max(lerp((2.0f * _5739) * L.coat_ndv, _5739 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _5739)) * _5739;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _7973;\n    if (L.sheen_on)\n    {\n        _7973 = L.sheen_scale;\n    }\n    else\n    {\n        _7973 = 1.0f;\n    }\n    float3 result = base * (L.keep * _7973);\n    float3 _7986 = normalize(l + v);\n    int param = li;\n    float3 _7997 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8006 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7986), 0.0f);\n        float param_3 = _8006;\n        float param_4 = ndv;\n        result += ((L.sheen * _7997) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _8006)) * _8006) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _7986;\n        float param_8 = max(dot(v, _7986), 0.0f);\n        result += (_7997 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5607 = tdh / at;\n    float _5611 = bdh / ab;\n    float _5623 = ((_5607 * _5607) + (_5611 * _5611)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _5623) * _5623);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _5807 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _5811 = max(_5807 * 0.25f, 1.0f);\n    float _5833 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5837 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _5833) * pow(sqrt(max(1.0f - (_5833 * _5833), 0.0f)), _5807)) * (_5807 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _5837) * pow(sqrt(max(1.0f - (_5837 * _5837), 0.0f)), _5811)) * (_5811 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5884 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _5897 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5963 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _5963) * _5963);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_5897 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5884);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _5897;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_5897 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5884, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _5884));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _4869 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _4872 = _4869.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_4872 * _4872, exp2((-9.27999973297119140625f) * ndv)) * _4872) + _4869.y)) + _4869.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _4300 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4307 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4314 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4320 = dot(bx.xyz, d);\n    float _4324 = dot(by.xyz, d);\n    float _4328 = dot(bz.xyz, d);\n    float _4334;\n    if (_4320 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4334 = (1.0f - _4300) / _4320;\n    }\n    else\n    {\n        float _4348;\n        if (_4320 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4348 = ((-1.0f) - _4300) / _4320;\n        }\n        else\n        {\n            _4348 = 1000000015047466219876688855040.0f;\n        }\n        _4334 = _4348;\n    }\n    float tx = _4334;\n    float _4365;\n    if (_4324 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4365 = (1.0f - _4307) / _4324;\n    }\n    else\n    {\n        float _4378;\n        if (_4324 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4378 = ((-1.0f) - _4307) / _4324;\n        }\n        else\n        {\n            _4378 = 1000000015047466219876688855040.0f;\n        }\n        _4365 = _4378;\n    }\n    float ty = _4365;\n    float _4394;\n    if (_4328 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4394 = (1.0f - _4314) / _4328;\n    }\n    else\n    {\n        float _4407;\n        if (_4328 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4407 = ((-1.0f) - _4314) / _4328;\n        }\n        else\n        {\n            _4407 = 1000000015047466219876688855040.0f;\n        }\n        _4394 = _4407;\n    }\n    float _4419 = tx;\n    float _4422 = (_4419 > 0.0f) ? _4419 : 1000000015047466219876688855040.0f;\n    tx = _4422;\n    float _4423 = ty;\n    float _4426 = (_4423 > 0.0f) ? _4423 : 1000000015047466219876688855040.0f;\n    ty = _4426;\n    float _4436 = min(_4422, min(_4426, (_4394 > 0.0f) ? _4394 : 1000000015047466219876688855040.0f));\n    if (_4436 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _4452 = (fa_world_pos + (d * _4436)) - posw.xyz;\n    float3 _4457;\n    if (dot(_4452, _4452) > 1.0000000133514319600180897396058e-10f)\n    {\n        _4457 = normalize(_4452);\n    }\n    else\n    {\n        _4457 = d;\n    }\n    return _4457;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _4132;\n    if (lv == 0)\n    {\n        _4132 = 0.0f;\n    }\n    else\n    {\n        _4132 = res + 2.0f;\n    }\n    float _4142;\n    if (lv == 0)\n    {\n        _4142 = 0.0f;\n    }\n    else\n    {\n        _4142 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_4132, _4142)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _4188;\n    if (res > 64.5f)\n    {\n        _4188 = 5.0f;\n    }\n    else\n    {\n        _4188 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4203 = clamp(rough, 0.0f, 1.0f) * (_4188 - 1.0f);\n    int _4210 = int(min(floor(_4203), _4188 - 2.0f));\n    float _4215 = _4203 - float(_4210);\n    float3 param = d;\n    float2 _4219 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4210;\n    float2 param_4 = _4219;\n    float3 _4229 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4215 < 0.00200000009499490261077880859375f)\n    {\n        return _4229;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4210 + 1;\n    float2 param_8 = _4219;\n    return lerp(_4229, fa_probe_level(param_5, param_6, param_7, param_8), _4215.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _4483 = (1.0f - _708_fa_rpa_tile.w) - _708_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _4487 = _4483 > 0.0005000000237487256526947021484375f;\n    bool _4494;\n    if (_4487)\n    {\n        _4494 = _708_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _4494 = _4487;\n    }\n    if (_4494)\n    {\n        float _4500 = rough * rough;\n        float _4531 = 0.60000002384185791015625f * _4500;\n        outc = lerp(lerp(_708_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_708_fa_env_horizon.xyz, _708_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _4500)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _4531, 0.0500000007450580596923828125f + _4531, d.y).xxx), ((_708_fa_env_sky.xyz + _708_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_4500 * 0.60000002384185791015625f).xxx) * _4483;\n    }\n    float4 _4595;\n    float4 _4616;\n    float4 _4630;\n    float4 _4644;\n    float4 _4658;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _708_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _4483;\n        bool _4585;\n        if (_4487)\n        {\n            _4585 = _708_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _4585 = _4487;\n        }\n        bool run = _4585;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4595 = _708_fa_rpa_tile;\n            }\n            else\n            {\n                _4595 = _708_fa_rpb_tile;\n            }\n            origin = _4595.xy;\n            res = _4595.z;\n            wgt = _4595.w;\n            run = _4595.w > 0.0f;\n            if (t == 1)\n            {\n                _4616 = _708_fa_rpa_pos;\n            }\n            else\n            {\n                _4616 = _708_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4630 = _708_fa_rpa_bx;\n            }\n            else\n            {\n                _4630 = _708_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4644 = _708_fa_rpa_by;\n            }\n            else\n            {\n                _4644 = _708_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4658 = _708_fa_rpa_bz;\n            }\n            else\n            {\n                _4658 = _708_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4616;\n                float4 param_2 = _4630;\n                float4 param_3 = _4644;\n                float4 param_4 = _4658;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _5427 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5427, _5427) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_5427), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _5455;\n            if (L.aniso >= 0.0f)\n            {\n                _5455 = L.b;\n            }\n            else\n            {\n                _5455 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_5455, v), _5455), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _5486 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5486.x) + (L.f90.xxx * _5486.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5556 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _5556.x) + _5556.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_708_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_708_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _6406 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _6410 = fa_xm_origin(param_1);\n    float2 _6416 = (uv * _6406) - 0.5f.xx;\n    float2 _6419 = frac(_6416);\n    float2 _6422 = floor(_6416);\n    float2 param_2 = _6406;\n    float2 param_3 = _6410;\n    float2 param_4 = _6422;\n    float2 param_5 = _6406;\n    float2 param_6 = _6410;\n    float2 param_7 = _6422 + float2(1.0f, 0.0f);\n    float2 param_8 = _6406;\n    float2 param_9 = _6410;\n    float2 param_10 = _6422 + float2(0.0f, 1.0f);\n    float2 param_11 = _6406;\n    float2 param_12 = _6410;\n    float2 param_13 = _6422 + 1.0f.xx;\n    float3 _6464 = _6419.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6464), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6464), _6419.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _6483 = max(_708_fa_tr_b.w - 1.0f, 0.0f);\n    float _6487 = clamp(lod, 0.0f, _6483);\n    int _6491 = int(floor(_6487));\n    int param = _6491;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _6501 = float(_6491);\n    float _6502 = _6487 - _6501;\n    bool _6504 = _6502 > 0.001000000047497451305389404296875f;\n    bool _6511;\n    if (_6504)\n    {\n        _6511 = _6501 < _6483;\n    }\n    else\n    {\n        _6511 = _6504;\n    }\n    if (_6511)\n    {\n        int param_2 = _6491 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _6502.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6537 = fa_env_brdf(param, param_1);\n    float3 _6561 = ((1.0f.xxx - clamp((f0 * _6537.x) + (f90.xxx * _6537.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _6561;\n    float _6567 = max(s.thickness, 0.0f);\n    bool _6572 = _6567 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _6572)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _6567);\n    }\n    bool _6597 = _708_fa_tr_a.w > 1.5f;\n    bool _6603;\n    if (_6597)\n    {\n        _6603 = _708_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _6603 = _6597;\n    }\n    bool _6610;\n    if (!_6603)\n    {\n        _6610 = _708_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _6610 = _6603;\n    }\n    if (_6610)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _6625 = float4(fa_world_pos, 1.0f);\n    float _6630 = dot(_708_fa_ct_vpw, _6625);\n    float2 uv0 = 0.5f.xx;\n    if (_6630 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _6648 = float2(dot(_708_fa_ct_vpx, _6625), dot(_708_fa_ct_vpy, _6625)) / _6630.xx;\n        float _6656;\n        if (_708_fa_ct_a.y > 0.5f)\n        {\n            _6656 = (_6648.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6656 = 0.5f - (_6648.y * 0.5f);\n        }\n        uv0 = float2((_6648.x * 0.5f) + 0.5f, _6656);\n    }\n    if (_708_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _6677 = fa_xm_size(param_2);\n        float2 _6685 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _6677);\n        if (fa_screen_tex.Load(int3(int2(_6685), 0)).w > 0.5f)\n        {\n            int _6705 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6728 = abs(dx) > _6705;\n                    bool _6736;\n                    if (!_6728)\n                    {\n                        _6736 = abs(dy) > _6705;\n                    }\n                    else\n                    {\n                        _6736 = _6728;\n                    }\n                    if (_6736)\n                    {\n                        continue;\n                    }\n                    float4 _6757 = fa_screen_tex.Load(int3(int2(clamp(_6685 + float2(float(dx), float(dy)), 0.0f.xx, _6677 - 1.0f.xx)), 0));\n                    if (_6757.w > 0.5f)\n                    {\n                        acc += _6757.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _6561 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_6572)\n    {\n        float4 _6805 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _6567), 1.0f);\n        float _6810 = dot(_708_fa_ct_vpw, _6805);\n        uv = 0.5f.xx;\n        if (_6810 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _6827 = float2(dot(_708_fa_ct_vpx, _6805), dot(_708_fa_ct_vpy, _6805)) / _6810.xx;\n            float _6835;\n            if (_708_fa_ct_a.y > 0.5f)\n            {\n                _6835 = (_6827.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _6835 = 0.5f - (_6827.y * 0.5f);\n            }\n            uv = float2((_6827.x * 0.5f) + 0.5f, _6835);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_708_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2370_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3329 = int(_2370_fa_shadow_cfg.x + 0.5f);\n    float _3339 = dot(world - _2370_fa_shadow_eye.xyz, _2370_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3344 = _3329 > 0;\n    bool _3353;\n    if (_3344)\n    {\n        int param = _3329 - 1;\n        _3353 = _3339 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3353 = _3344;\n    }\n    if (_3353)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3359 = _3329 > 1;\n        bool _3366;\n        if (_3359)\n        {\n            _3366 = _3339 > _2370_fa_shadow_split.x;\n        }\n        else\n        {\n            _3366 = _3359;\n        }\n        if (_3366)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3372 = _3329 > 2;\n        bool _3379;\n        if (_3372)\n        {\n            _3379 = _3339 > _2370_fa_shadow_split.y;\n        }\n        else\n        {\n            _3379 = _3372;\n        }\n        if (_3379)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3385 = _3329 > 3;\n        bool _3392;\n        if (_3385)\n        {\n            _3392 = _3339 > _2370_fa_shadow_split.z;\n        }\n        else\n        {\n            _3392 = _3385;\n        }\n        if (_3392)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8144 = int2(frag) & int2(3, 3);\n    int _8147 = _8144.x;\n    int _8150 = _8144.y;\n    int _8151 = _8150 & 1;\n    int _8164 = _8150 >> 1;\n    return (float((4 * ((2 * ((_8147 & 1) ^ _8151)) + _8151)) + ((2 * ((_8147 >> 1) ^ _8164)) + _8164)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8187 = _708_fa_retro.z > 0.5f;\n    if (_8187)\n    {\n        float3 param = c;\n        float3 _8192 = fa_linear_to_srgb(param);\n        c = _8192;\n    }\n    float _8197 = exp2(_708_fa_retro.x) - 1.0f;\n    float _8202;\n    if (_708_fa_retro.y > 0.5f)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _8202 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8202 = 0.5f;\n    }\n    c = floor((c * _8197) + _8202.xxx) / _8197.xxx;\n    if (_8187)\n    {\n        float3 param_2 = c;\n        float3 _8228 = fa_srgb_to_linear(param_2);\n        c = _8228;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _10762 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10762 = -_10762;\n    }\n    float2 param = fa_uv;\n    float2 _10027 = fa_retro_uv(param);\n    float3 _10037 = normalize(_708_fa_camera_pos.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _10775 = { fa_world_pos, _10762, fa_world_tangent, _10027, fa_vertex_color, _10037, gl_FrontFacing };\n    SurfaceInput param_2 = _10775;\n    Surface _10045 = fa_standard_surface(param_2);\n    float3 _10793 = _10045.albedo;\n    float _10794 = _10045.alpha;\n    float3 _10795 = _10045.normal;\n    float _10796 = _10045.metallic;\n    float _10797 = _10045.roughness;\n    float _10798 = _10045.occlusion;\n    float3 _10799 = _10045.emission;\n    float _10800 = _10045.clearcoat;\n    float _10801 = _10045.clearcoat_roughness;\n    float3 _10802 = _10045.sheen_color;\n    float _10803 = _10045.sheen_roughness;\n    float _10804 = _10045.anisotropy;\n    float _10805 = _10045.anisotropy_rotation;\n    float _10806 = _10045.specular;\n    float _10807 = _10045.ior;\n    float3 _10808 = _10045.specular_color;\n    float _10809 = _10045.transmission;\n    float _10810 = _10045.thickness;\n    float3 _10811 = _10045.attenuation_color;\n    float _10812 = _10045.attenuation_distance;\n    float _10813 = _10045.hair;\n    float _10814 = _10045.hair_shift;\n    float _10815 = _10045.hair_secondary_shift;\n    float3 _10816 = _10045.hair_secondary_color;\n    float _10817 = _10045.hair_wrap;\n    float2 _10818 = _10045.hair_flow;\n    SurfaceInput _10783 = { fa_world_pos, _10762, fa_world_tangent, _10027, fa_vertex_color, _10037, gl_FrontFacing };\n    SurfaceInput param_3 = _10783;\n    Surface param_4 = _10045;\n    surface(param_3, param_4);\n    _10793 = param_4.albedo;\n    _10794 = param_4.alpha;\n    _10795 = param_4.normal;\n    _10796 = param_4.metallic;\n    _10797 = param_4.roughness;\n    _10798 = param_4.occlusion;\n    _10799 = param_4.emission;\n    _10800 = param_4.clearcoat;\n    _10801 = param_4.clearcoat_roughness;\n    _10802 = param_4.sheen_color;\n    _10803 = param_4.sheen_roughness;\n    _10804 = param_4.anisotropy;\n    _10805 = param_4.anisotropy_rotation;\n    _10806 = param_4.specular;\n    _10807 = param_4.ior;\n    _10808 = param_4.specular_color;\n    _10809 = param_4.transmission;\n    _10810 = param_4.thickness;\n    _10811 = param_4.attenuation_color;\n    _10812 = param_4.attenuation_distance;\n    _10813 = param_4.hair;\n    _10814 = param_4.hair_shift;\n    _10815 = param_4.hair_secondary_shift;\n    _10816 = param_4.hair_secondary_color;\n    _10817 = param_4.hair_wrap;\n    _10818 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _10762;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10793 = param_7;\n    _10795 = param_8;\n    if (_708_fa_emissive.w < 0.5f)\n    {\n        Surface _10924 = { _10793, _10794, _10795, _10796, _10797, _10798, _10799, _10800, _10801, _10802, _10803, _10804, _10805, _10806, _10807, _10808, _10809, _10810, _10811, _10812, _10813, _10814, _10815, _10816, _10817, _10818 };\n        Surface param_9 = _10924;\n        float3 param_10 = _10762;\n        fa_apply_weather(param_9, param_10);\n        _10793 = param_9.albedo;\n        _10794 = param_9.alpha;\n        _10795 = param_9.normal;\n        _10796 = param_9.metallic;\n        _10797 = param_9.roughness;\n        _10798 = param_9.occlusion;\n        _10799 = param_9.emission;\n        _10800 = param_9.clearcoat;\n        _10801 = param_9.clearcoat_roughness;\n        _10802 = param_9.sheen_color;\n        _10803 = param_9.sheen_roughness;\n        _10804 = param_9.anisotropy;\n        _10805 = param_9.anisotropy_rotation;\n        _10806 = param_9.specular;\n        _10807 = param_9.ior;\n        _10808 = param_9.specular_color;\n        _10809 = param_9.transmission;\n        _10810 = param_9.thickness;\n        _10811 = param_9.attenuation_color;\n        _10812 = param_9.attenuation_distance;\n        _10813 = param_9.hair;\n        _10814 = param_9.hair_shift;\n        _10815 = param_9.hair_secondary_shift;\n        _10816 = param_9.hair_secondary_color;\n        _10817 = param_9.hair_wrap;\n        _10818 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_708_fa_emissive.w > 0.5f)\n    {\n        result = _10793;\n    }\n    else\n    {\n        float3 _10097 = normalize(_10795);\n        float _10104 = clamp(_10796, 0.0f, 1.0f);\n        float _10108 = clamp(_10797, 0.0500000007450580596923828125f, 1.0f);\n        float _10112 = _10108 * _10108;\n        float _10116 = _10112 * _10112;\n        float _10121 = max(dot(_10097, _10037), 9.9999997473787516355514526367188e-05f);\n        float _10127 = 1.0f - _10104;\n        float _10128 = clamp(_10809, 0.0f, 1.0f) * _10127;\n        float3 _10137 = (_10793 * _10127) * (1.0f - _10128);\n        float3 _10144 = lerp(0.039999999105930328369140625f.xxx, _10793, _10104.xxx);\n        float3 f0 = _10144;\n        SurfaceInput _10791 = { fa_world_pos, _10762, fa_world_tangent, _10027, fa_vertex_color, _10037, gl_FrontFacing };\n        SurfaceInput param_11 = _10791;\n        Surface _10977 = { _10793, _10794, _10795, _10796, _10797, _10798, _10799, _10800, _10801, _10802, _10803, _10804, _10805, _10806, _10807, _10808, _10809, _10810, _10811, _10812, _10813, _10814, _10815, _10816, _10817, _10818 };\n        Surface param_12 = _10977;\n        float3 param_13 = _10097;\n        float3 param_14 = _10037;\n        float param_15 = _10104;\n        float param_16 = _10108;\n        float3 param_17 = _10144;\n        FaLayers _10160 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _10097;\n        float3 lit = (fa_indirect_diffuse(param_18) * _10137) * _10798;\n        if (_10160.on)\n        {\n            lit *= _10160.base_scale;\n        }\n        int _10182 = fa_cl_ndir + fa_cl_local;\n        float _10247;\n        for (int ln = 0; ln < _10182; ln++)\n        {\n            int param_19 = ln;\n            int _10195 = fa_cl_light(param_19);\n            int param_20 = _10195;\n            if (fa_baked_keep(param_20) <= 0.0f)\n            {\n                continue;\n            }\n            int param_21 = _10195;\n            float3 param_22 = fa_world_pos;\n            float3 param_23 = _10762;\n            LightSample _10211 = fa_light_shadowed(param_21, param_22, param_23);\n            float _10219 = max(dot(_10097, _10211.direction), 0.0f);\n            float _10225 = _10211.attenuation * _10211.shadow;\n            float3 _10230 = normalize(_10211.direction + _10037);\n            float _10235 = max(dot(_10097, _10230), 0.0f);\n            float _10240 = max(dot(_10037, _10230), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_10160.on)\n                {\n                    _10247 = _10160.f90;\n                }\n                else\n                {\n                    _10247 = 1.0f;\n                }\n                int param_24 = _10195;\n                float3 param_25 = fa_world_pos;\n                float3 param_26 = _10097;\n                float3 param_27 = _10037;\n                float3 param_28 = _10137;\n                float3 param_29 = f0;\n                float param_30 = _10247;\n                float param_31 = _10108;\n                float param_32 = _10121;\n                float param_33 = _10225;\n                float3 area = fa_area_shade(param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31, param_32, param_33);\n                if (_10160.on)\n                {\n                    FaLayers param_34 = _10160;\n                    float3 param_35 = area;\n                    int param_36 = _10195;\n                    float3 param_37 = _10097;\n                    float3 param_38 = _10037;\n                    float3 param_39 = _10211.direction;\n                    float param_40 = _10121;\n                    float param_41 = _10225;\n                    area = fa_area_layers(param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10160.on)\n                {\n                    FaLayers param_42 = _10160;\n                    float3 param_43 = _10137;\n                    float3 param_44 = f0;\n                    float3 param_45 = _10097;\n                    float3 param_46 = _10037;\n                    float3 param_47 = _10211.direction;\n                    float3 param_48 = _10230;\n                    float param_49 = _10219;\n                    float param_50 = _10121;\n                    float param_51 = _10235;\n                    float param_52 = _10240;\n                    float param_53 = _10112;\n                    float param_54 = _10116;\n                    int param_55 = _10195;\n                    lit += (fa_layers_light(param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54) * ((fa_light_rgb(param_55) * fa_light_tint) * _10225));\n                }\n                else\n                {\n                    float _10349 = ((_10235 * _10235) * (_10116 - 1.0f)) + 1.0f;\n                    int param_56 = _10195;\n                    lit += (((_10137 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _10240, 5.0f))) * (((_10116 / ((3.1415927410125732421875f * _10349) * _10349)) * (0.5f / max(lerp((2.0f * _10219) * _10121, _10219 + _10121, _10112), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _10219))) * (fa_light_rgb(param_56) * fa_light_tint)) * (_10219 * _10225));\n                }\n            }\n        }\n        FaLayers param_57 = _10160;\n        float3 param_58 = _10097;\n        float3 param_59 = _10037;\n        float3 param_60 = f0;\n        float param_61 = _10108;\n        float param_62 = _10798;\n        lit += fa_layers_ibl(param_57, param_58, param_59, param_60, param_61, param_62);\n        if (_10128 > 0.0f)\n        {\n            float _10428;\n            if (_10160.on)\n            {\n                _10428 = _10160.f90;\n            }\n            else\n            {\n                _10428 = 1.0f;\n            }\n            float _10436;\n            if (_10160.on)\n            {\n                _10436 = _10160.base_scale;\n            }\n            else\n            {\n                _10436 = 1.0f;\n            }\n            Surface _11004 = { _10793, _10794, _10795, _10796, _10797, _10798, _10799, _10800, _10801, _10802, _10803, _10804, _10805, _10806, _10807, _10808, _10809, _10810, _10811, _10812, _10813, _10814, _10815, _10816, _10817, _10818 };\n            Surface param_63 = _11004;\n            float3 param_64 = _10097;\n            float3 param_65 = _10037;\n            float param_66 = _10108;\n            float3 param_67 = f0;\n            float param_68 = _10428;\n            float param_69 = _10436;\n            float param_70 = _10128;\n            float param_71 = fa_tr_blend;\n            float3 _10460 = fa_transmitted(param_63, param_64, param_65, param_66, param_67, param_68, param_69, param_70, param_71);\n            fa_tr_blend = param_71;\n            lit += _10460;\n        }\n        result = lit;\n    }\n    float3 _10467 = result;\n    float3 _10468 = _10467 + _10799;\n    result = _10468;\n    float3 param_72 = _10468;\n    float3 param_73 = fa_world_pos;\n    result = fa_shadow_debug(param_72, param_73);\n    bool _10477 = _708_fa_fog.w > 0.0f;\n    bool _10484;\n    if (!_10477)\n    {\n        _10484 = _708_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _10484 = _10477;\n    }\n    if (_10484)\n    {\n        float3 _10493 = fa_world_pos - _708_fa_camera_pos.xyz;\n        float _10499 = dot(_10493, _708_fa_fog_c.xyz);\n        bool _10503 = _708_fa_fog_c.w > 0.5f;\n        float _10504;\n        if (_10503)\n        {\n            _10504 = _10499;\n        }\n        else\n        {\n            _10504 = length(_10493);\n        }\n        float _10516 = _10504 - _708_fa_fog_b.x;\n        if (_10516 > 0.0f)\n        {\n            float _10525 = _708_fa_fog.w * _10516;\n            float tau = _10525 * _10525;\n            if (_708_fa_fog_b.y > 0.0f)\n            {\n                float _10541;\n                if (_10503)\n                {\n                    _10541 = fa_world_pos.y - (_708_fa_fog_c.y * _10499);\n                }\n                else\n                {\n                    _10541 = _708_fa_camera_pos.y;\n                }\n                float _10562 = lerp(_10541, fa_world_pos.y, clamp(_708_fa_fog_b.x / _10504, 0.0f, 1.0f));\n                float _10566 = fa_world_pos.y - _10562;\n                float _10571 = _10562 - _708_fa_fog_b.z;\n                float _10576 = fa_world_pos.y - _708_fa_fog_b.z;\n                bool _10579 = _10571 <= 0.0f;\n                bool _10580 = !_10579;\n                bool _10586;\n                if (_10580)\n                {\n                    _10586 = _708_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10586 = _10579;\n                }\n                float _10587;\n                if (_10586)\n                {\n                    _10587 = _708_fa_fog_b.y;\n                }\n                else\n                {\n                    _10587 = _708_fa_fog_b.y * exp(-min(_708_fa_fog_b.w * _10571, 80.0f));\n                }\n                bool _10614;\n                if (_10580)\n                {\n                    _10614 = _708_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10614 = _10579;\n                }\n                float _10615;\n                if (_10614)\n                {\n                    _10615 = _708_fa_fog_b.y * _10571;\n                }\n                else\n                {\n                    _10615 = (_708_fa_fog_b.y * (1.0f - exp(-min(_708_fa_fog_b.w * _10571, 80.0f)))) / _708_fa_fog_b.w;\n                }\n                bool _10640 = _10576 <= 0.0f;\n                bool _10647;\n                if (!_10640)\n                {\n                    _10647 = _708_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10647 = _10640;\n                }\n                float _10648;\n                if (_10647)\n                {\n                    _10648 = _708_fa_fog_b.y * _10576;\n                }\n                else\n                {\n                    _10648 = (_708_fa_fog_b.y * (1.0f - exp(-min(_708_fa_fog_b.w * _10576, 80.0f)))) / _708_fa_fog_b.w;\n                }\n                float _10675;\n                if (abs(_10566) < 0.001000000047497451305389404296875f)\n                {\n                    _10675 = _10587;\n                }\n                else\n                {\n                    _10675 = (_10648 - _10615) / _10566;\n                }\n                tau += (_10516 * max(_10675, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_708_fa_retro.w > 0.5f)\n            {\n                f = clamp((_10504 - _708_fa_retro_b.x) / max(_708_fa_retro_b.y - _708_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _708_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _10728 = 1.0f - fa_tr_blend;\n        result /= _10728.xxx;\n        _10794 *= _10728;\n    }\n    if (_708_fa_retro.x > 0.0f)\n    {\n        float3 param_74 = result;\n        float3 _10745 = fa_retro_depth(param_74);\n        result = _10745;\n    }\n    fa_frag_color = float4(result, _10794);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_57",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_340",
            "hlsl_register_b_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_708",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2370",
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
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 1
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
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
              "slot": 25,
              "stage": "fragment",
              "name": "fa_light_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 9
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
              "hlsl_register_t_n": 10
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
              "hlsl_register_t_n": 11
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
              "hlsl_register_t_n": 12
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
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 11,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _82_fa_view_proj : packoffset(c0);\n    row_major float4x4 _82_fa_light_vp : packoffset(c4);\n    float4 _82_fa_uv_scale : packoffset(c8);\n    float4 _82_fa_time : packoffset(c9);\n    float4 _82_fa_lm_so : packoffset(c10);\n    float4 _82_fa_retro : packoffset(c11);\n    float4 _82_fa_weather : packoffset(c12);\n    float4 _82_fa_weather2 : packoffset(c13);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _340_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _601_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _343 = int(_340_fa_skin_info.y);\n    if (_343 < 0)\n    {\n        return;\n    }\n    int param = _343;\n    float4 _352 = fa_pal_texel(param);\n    int _358 = min(int(_352.x), 64);\n    int _362 = int(_352.y);\n    int _367 = max(int(_352.z), 1);\n    int _371 = int(_352.w);\n    int _374 = _371 & 1;\n    int _375 = 1 + _374;\n    int _379 = _375 + ((_371 >> 1) & 1);\n    if (gl_VertexIndex >= _362)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _418;\n    for (int i = 0; i < _358; i++)\n    {\n        int param_1 = (_343 + 1) + (i >> 1);\n        float4 _413 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _418 = _413.xy;\n        }\n        else\n        {\n            _418 = _413.zw;\n        }\n        int _436 = ((int(_418.x) * _362) + gl_VertexIndex) * _379;\n        int param_2 = _436;\n        int param_3 = _367;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _418.y);\n        if (shading)\n        {\n            if (_374 != 0)\n            {\n                int param_4 = _436 + 1;\n                int param_5 = _367;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _418.y);\n            }\n            if ((_371 & 2) != 0)\n            {\n                int param_6 = _436 + _375;\n                int param_7 = _367;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _418.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _495 = tangent;\n    float3 _497 = _495.xyz + dt;\n    tangent.x = _497.x;\n    tangent.y = _497.y;\n    tangent.z = _497.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _227 = cross(model[1].xyz, model[2].xyz);\n    float _230 = (dot(model[0].xyz, _227) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _636 = { mul(float4(position, 1.0f), model).xyz, (((_227 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _230, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _230), texcoord0 * _82_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _636;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _167 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _181;\n    if (!_167)\n    {\n        _181 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _181 = _167;\n    }\n    if (_181)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _90 = _82_fa_retro.x > 0.0f;\n    bool _98;\n    if (_90)\n    {\n        _98 = p.w > 0.0f;\n    }\n    else\n    {\n        _98 = _90;\n    }\n    if (_98)\n    {\n        float2 _112 = float2(_82_fa_retro.x * _82_fa_retro.y, _82_fa_retro.x) * 0.5f;\n        float4 _113 = p;\n        float _116 = p.w;\n        float _127 = p.w;\n        float2 _128 = (floor(((_113.xy / _116.xx) * _112) + 0.5f.xx) / _112) * _127;\n        p.x = _128.x;\n        p.y = _128.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _140;\n    if (_82_fa_retro.z > 0.5f)\n    {\n        _140 = uv * p.w;\n    }\n    else\n    {\n        _140 = uv;\n    }\n    return _140;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _529 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _640 = _529.uv;\n    VertexData param_6 = _529;\n    vertex(param_6);\n    _640 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(float4(param_6.world_pos, 1.0f), _82_fa_view_proj);\n    float4 _562 = fa_retro_snap(param_7);\n    float2 param_8 = _640;\n    float4 param_9 = _562;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _562;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = _601_fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_82",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_340",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_601",
            "hlsl_register_b_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_708",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2370",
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
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 1
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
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
              "slot": 25,
              "stage": "fragment",
              "name": "fa_light_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 9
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
              "hlsl_register_t_n": 10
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
              "hlsl_register_t_n": 11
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
              "hlsl_register_t_n": 12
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
    "mesh_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _69_fa_view_proj : packoffset(c0);\n    row_major float4x4 _69_fa_light_vp : packoffset(c4);\n    float4 _69_fa_uv_scale : packoffset(c8);\n    float4 _69_fa_time : packoffset(c9);\n    float4 _69_fa_lm_so : packoffset(c10);\n    float4 _69_fa_retro : packoffset(c11);\n    float4 _69_fa_weather : packoffset(c12);\n    float4 _69_fa_weather2 : packoffset(c13);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _321_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _496_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_321_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _351 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _351;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _351 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _351 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _214 = cross(model[1].xyz, model[2].xyz);\n    float _217 = (dot(model[0].xyz, _214) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _549 = { mul(float4(position, 1.0f), model).xyz, (((_214 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _217, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _217), texcoord0 * _69_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _549;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _154 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _168;\n    if (!_154)\n    {\n        _168 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _168 = _154;\n    }\n    if (_168)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _77 = _69_fa_retro.x > 0.0f;\n    bool _85;\n    if (_77)\n    {\n        _85 = p.w > 0.0f;\n    }\n    else\n    {\n        _85 = _77;\n    }\n    if (_85)\n    {\n        float2 _99 = float2(_69_fa_retro.x * _69_fa_retro.y, _69_fa_retro.x) * 0.5f;\n        float4 _100 = p;\n        float _103 = p.w;\n        float _114 = p.w;\n        float2 _115 = (floor(((_100.xy / _103.xx) * _99) + 0.5f.xx) / _99) * _114;\n        p.x = _115.x;\n        p.y = _115.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _127;\n    if (_69_fa_retro.z > 0.5f)\n    {\n        _127 = uv * p.w;\n    }\n    else\n    {\n        _127 = uv;\n    }\n    return _127;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _445 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _553 = _445.uv;\n    VertexData param_6 = _445;\n    vertex(param_6);\n    _553 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(float4(param_6.world_pos, 1.0f), _69_fa_view_proj);\n    float4 _478 = fa_retro_snap(param_7);\n    float2 param_8 = _553;\n    float4 param_9 = _478;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _478;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(_321_fa_skin_info.w);\n    float4x4 _510 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_510, _496_fa_base_model);\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_69",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_321",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_496",
            "hlsl_register_b_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_708",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2370",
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
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 1
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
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
              "slot": 25,
              "stage": "fragment",
              "name": "fa_light_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 9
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
              "hlsl_register_t_n": 10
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
              "hlsl_register_t_n": 11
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
              "hlsl_register_t_n": 12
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
      },
      "fsFrom": "mesh"
    },
    "mesh_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _88_fa_view_proj : packoffset(c0);\n    row_major float4x4 _88_fa_light_vp : packoffset(c4);\n    float4 _88_fa_uv_scale : packoffset(c8);\n    float4 _88_fa_time : packoffset(c9);\n    float4 _88_fa_lm_so : packoffset(c10);\n    float4 _88_fa_retro : packoffset(c11);\n    float4 _88_fa_weather : packoffset(c12);\n    float4 _88_fa_weather2 : packoffset(c13);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _340_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _727_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _469 = int(_340_fa_skin_info.y);\n    if (_469 < 0)\n    {\n        return;\n    }\n    int param = _469;\n    float4 _478 = fa_pal_texel(param);\n    int _484 = min(int(_478.x), 64);\n    int _488 = int(_478.y);\n    int _493 = max(int(_478.z), 1);\n    int _497 = int(_478.w);\n    int _500 = _497 & 1;\n    int _501 = 1 + _500;\n    int _505 = _501 + ((_497 >> 1) & 1);\n    if (gl_VertexIndex >= _488)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _544;\n    for (int i = 0; i < _484; i++)\n    {\n        int param_1 = (_469 + 1) + (i >> 1);\n        float4 _539 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _544 = _539.xy;\n        }\n        else\n        {\n            _544 = _539.zw;\n        }\n        int _562 = ((int(_544.x) * _488) + gl_VertexIndex) * _505;\n        int param_2 = _562;\n        int param_3 = _493;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _544.y);\n        if (shading)\n        {\n            if (_500 != 0)\n            {\n                int param_4 = _562 + 1;\n                int param_5 = _493;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _544.y);\n            }\n            if ((_497 & 2) != 0)\n            {\n                int param_6 = _562 + _501;\n                int param_7 = _493;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _544.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _621 = tangent;\n    float3 _623 = _621.xyz + dt;\n    tangent.x = _623.x;\n    tangent.y = _623.y;\n    tangent.z = _623.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_340_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _370 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _370;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _370 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _370 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _233 = cross(model[1].xyz, model[2].xyz);\n    float _236 = (dot(model[0].xyz, _233) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _774 = { mul(float4(position, 1.0f), model).xyz, (((_233 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _236, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _236), texcoord0 * _88_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _774;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _173 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _187;\n    if (!_173)\n    {\n        _187 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _187 = _173;\n    }\n    if (_187)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _96 = _88_fa_retro.x > 0.0f;\n    bool _104;\n    if (_96)\n    {\n        _104 = p.w > 0.0f;\n    }\n    else\n    {\n        _104 = _96;\n    }\n    if (_104)\n    {\n        float2 _118 = float2(_88_fa_retro.x * _88_fa_retro.y, _88_fa_retro.x) * 0.5f;\n        float4 _119 = p;\n        float _122 = p.w;\n        float _133 = p.w;\n        float2 _134 = (floor(((_119.xy / _122.xx) * _118) + 0.5f.xx) / _118) * _133;\n        p.x = _134.x;\n        p.y = _134.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _146;\n    if (_88_fa_retro.z > 0.5f)\n    {\n        _146 = uv * p.w;\n    }\n    else\n    {\n        _146 = uv;\n    }\n    return _146;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _655 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _778 = _655.uv;\n    VertexData param_6 = _655;\n    vertex(param_6);\n    _778 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(float4(param_6.world_pos, 1.0f), _88_fa_view_proj);\n    float4 _688 = fa_retro_snap(param_7);\n    float2 param_8 = _778;\n    float4 param_9 = _688;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _688;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(_340_fa_skin_info.w);\n    float4x4 _740 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_740, _727_fa_base_model);\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_88",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_340",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_727",
            "hlsl_register_b_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_708",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2370",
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
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 1
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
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
              "slot": 25,
              "stage": "fragment",
              "name": "fa_light_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 9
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
              "hlsl_register_t_n": 10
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
              "hlsl_register_t_n": 11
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
              "hlsl_register_t_n": 12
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
    "prepass": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _69_fa_view_proj : packoffset(c0);\n    row_major float4x4 _69_fa_light_vp : packoffset(c4);\n    float4 _69_fa_uv_scale : packoffset(c8);\n    float4 _69_fa_time : packoffset(c9);\n    float4 _69_fa_lm_so : packoffset(c10);\n    float4 _69_fa_retro : packoffset(c11);\n    float4 _69_fa_weather : packoffset(c12);\n    float4 _69_fa_weather2 : packoffset(c13);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _297_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _297_fa_vel_prev_vp : packoffset(c4);\n    float4 _297_fa_vel_on : packoffset(c8);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _470_fa_base_model : packoffset(c0);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_time_now()\n{\n    return _69_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _219 = cross(model[1].xyz, model[2].xyz);\n    float _222 = (dot(model[0].xyz, _219) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _511 = { mul(float4(position, 1.0f), model).xyz, (((_219 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _222, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _222), texcoord0 * _69_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _511;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _159 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _173;\n    if (!_159)\n    {\n        _173 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _173 = _159;\n    }\n    if (_173)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _77 = _69_fa_retro.x > 0.0f;\n    bool _85;\n    if (_77)\n    {\n        _85 = p.w > 0.0f;\n    }\n    else\n    {\n        _85 = _77;\n    }\n    if (_85)\n    {\n        float2 _99 = float2(_69_fa_retro.x * _69_fa_retro.y, _69_fa_retro.x) * 0.5f;\n        float4 _100 = p;\n        float _103 = p.w;\n        float _114 = p.w;\n        float2 _115 = (floor(((_100.xy / _103.xx) * _99) + 0.5f.xx) / _99) * _114;\n        p.x = _115.x;\n        p.y = _115.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _127;\n    if (_69_fa_retro.z > 0.5f)\n    {\n        _127 = uv * p.w;\n    }\n    else\n    {\n        _127 = uv;\n    }\n    return _127;\n}\n\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _301;\n    if (has_prev)\n    {\n        _301 = _297_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _301 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _316 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _515 = _316.uv;\n    VertexData param_6 = _316;\n    vertex(param_6);\n    _515 = param_6.uv;\n    float4 _331 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(_331, _69_fa_view_proj);\n    float4 _352 = fa_retro_snap(param_7);\n    float2 param_8 = _515;\n    float4 param_9 = _352;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(_331, _69_fa_light_vp).z;\n    fa_pre_r0 = float3(_69_fa_light_vp[0].x, _69_fa_light_vp[1].x, _69_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_69_fa_light_vp[0].y, _69_fa_light_vp[1].y, _69_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_69_fa_light_vp[0].z, _69_fa_light_vp[1].z, _69_fa_light_vp[2].z);\n    gl_Position = _352;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_301)\n    {\n        fa_vtime.x = _297_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_331, _297_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _297_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = _470_fa_base_model;\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = false;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer points : register(t5);\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _217_fa_camera_pos : packoffset(c0);\n    float4 _217_fa_ambient : packoffset(c1);\n    float4 _217_fa_base_color : packoffset(c2);\n    float4 _217_fa_emissive : packoffset(c3);\n    float4 _217_fa_model_emissive : packoffset(c4);\n    float4 _217_fa_pbr : packoffset(c5);\n    float4 _217_fa_maps : packoffset(c6);\n    float4 _217_fa_fog : packoffset(c7);\n    float4 _217_fa_fog_b : packoffset(c8);\n    float4 _217_fa_fog_c : packoffset(c9);\n    float4 _217_fa_counts : packoffset(c10);\n    float4 _217_fa_env_sky : packoffset(c11);\n    float4 _217_fa_env_horizon : packoffset(c12);\n    float4 _217_fa_time : packoffset(c13);\n    float4 _217_fa_cl_vpx : packoffset(c14);\n    float4 _217_fa_cl_vpy : packoffset(c15);\n    float4 _217_fa_cl_vpw : packoffset(c16);\n    float4 _217_fa_cl_fwd : packoffset(c17);\n    float4 _217_fa_cl_grid : packoffset(c18);\n    float4 _217_fa_cl_info : packoffset(c19);\n    float4 _217_fa_layers_a : packoffset(c20);\n    float4 _217_fa_layers_b : packoffset(c21);\n    float4 _217_fa_layers_c : packoffset(c22);\n    float4 _217_fa_layers_d : packoffset(c23);\n    float4 _217_fa_ct_a : packoffset(c24);\n    float4 _217_fa_ct_b : packoffset(c25);\n    float4 _217_fa_ct_vpx : packoffset(c26);\n    float4 _217_fa_ct_vpy : packoffset(c27);\n    float4 _217_fa_ct_vpw : packoffset(c28);\n    float4 _217_fa_ct_fwd : packoffset(c29);\n    float4 _217_fa_tr_a : packoffset(c30);\n    float4 _217_fa_tr_b : packoffset(c31);\n    float4 _217_fa_probe_sh[9] : packoffset(c32);\n    float4 _217_fa_atlas : packoffset(c41);\n    float4 _217_fa_rpa_tile : packoffset(c42);\n    float4 _217_fa_rpa_pos : packoffset(c43);\n    float4 _217_fa_rpa_bx : packoffset(c44);\n    float4 _217_fa_rpa_by : packoffset(c45);\n    float4 _217_fa_rpa_bz : packoffset(c46);\n    float4 _217_fa_rpb_tile : packoffset(c47);\n    float4 _217_fa_rpb_pos : packoffset(c48);\n    float4 _217_fa_rpb_bx : packoffset(c49);\n    float4 _217_fa_rpb_by : packoffset(c50);\n    float4 _217_fa_rpb_bz : packoffset(c51);\n    float4 _217_fa_gi : packoffset(c52);\n    float4 _217_fa_gi_px : packoffset(c53);\n    float4 _217_fa_retro : packoffset(c54);\n    float4 _217_fa_retro_b : packoffset(c55);\n    float4 _217_fa_layers_e : packoffset(c56);\n    float4 _217_fa_layers_f : packoffset(c57);\n    float4 _217_fa_weather : packoffset(c58);\n    float4 _217_fa_weather2 : packoffset(c59);\n    float4 _217_fa_weather3 : packoffset(c60);\n    float4 _217_fa_weather4 : packoffset(c61);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _222;\n    if (_217_fa_retro_b.z > 0.5f)\n    {\n        _222 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _222 = uv;\n    }\n    return _222;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _200 = fa_linear_to_srgb(param);\n        c = _200;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _209 = fa_srgb_to_linear(param_1);\n            c = _209;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    float3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    float3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    float3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _217_fa_env_horizon.w);\n    float param = _217_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _275 = fa_tex_fix(param_2, param_3);\n    float4 _970 = base_t;\n    _970.x = _275.x;\n    _970.y = _275.y;\n    _970.z = _275.z;\n    base_t = _970;\n    float4 _290 = (_970 * _217_fa_base_color) * i.vertex_color;\n    float3 _913 = i.world_normal;\n    float2 _936 = 0.0f.xx;\n    if (_217_fa_maps.z > 0.5f)\n    {\n        float param_4 = _217_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _217_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _328 = fa_tex_fix(param_6, param_7);\n        float3 m = (_328 * 2.0f) - 1.0f.xxx;\n        bool _336 = _217_fa_layers_f.w > 0.5f;\n        bool _343;\n        if (_336)\n        {\n            _343 = _217_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _343 = _336;\n        }\n        if (_343)\n        {\n            _936 = m.xy;\n        }\n        else\n        {\n            float3 _352 = m;\n            float2 _354 = _352.xy * _217_fa_maps.x;\n            float3 _978 = _352;\n            _978.x = _354.x;\n            _978.y = _354.y;\n            m = _978;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _978;\n            _913 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _217_fa_env_horizon.w);\n    float param_10 = _217_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _385 = fa_tex_fix(param_12, param_13);\n    float4 _981 = mrt;\n    _981.x = _385.x;\n    _981.y = _385.y;\n    _981.z = _385.z;\n    mrt = _981;\n    float4 _417 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _217_fa_env_horizon.w);\n    float param_14 = _217_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _417.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _429 = fa_tex_fix(param_16, param_17);\n    float param_18 = _217_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _217_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _461 = fa_tex_fix(param_20, param_21);\n    float _918 = _217_fa_layers_a.x;\n    float _919 = _217_fa_layers_a.y;\n    float _922 = _217_fa_layers_a.z;\n    float _921 = _217_fa_layers_b.w;\n    float _924 = _217_fa_layers_c.x;\n    if (_217_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_217_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _918 *= _429.y;\n            _919 *= _429.z;\n            _921 *= _417.w;\n        }\n        if (_217_fa_layers_c.z > 1.5f)\n        {\n            _922 *= mrt.x;\n            _924 *= mrt.w;\n        }\n    }\n    Surface _963 = { _290.xyz, _290.w, _913, clamp(_217_fa_pbr.x * _385.z, 0.0f, 1.0f), clamp(_217_fa_pbr.y * _385.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_217_fa_maps.y * (_429.x - 1.0f)), _217_fa_emissive.xyz + (_217_fa_model_emissive.xyz * _461), _918, _919, _217_fa_layers_b.xyz, _921, _922, _217_fa_layers_a.w, _924, _217_fa_layers_c.y, _217_fa_layers_d.xyz, _217_fa_tr_a.x, _217_fa_tr_a.y, _217_fa_tr_b.xyz, _217_fa_tr_a.z, _217_fa_layers_e.x, _217_fa_layers_e.y, _217_fa_layers_e.z, _217_fa_layers_f.xyz, _217_fa_layers_e.w, _936 };\n    return _963;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * asfloat(points.Load(28)));\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _784 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _784 = -_784;\n    }\n    float2 param = fa_uv;\n    float2 _631 = fa_retro_uv(param);\n    float3 _641 = normalize(_217_fa_camera_pos.xyz - fa_world_pos);\n    SurfaceInput _797 = { fa_world_pos, _784, fa_world_tangent, _631, fa_vertex_color, _641, gl_FrontFacing };\n    SurfaceInput param_1 = _797;\n    SurfaceInput _805 = { fa_world_pos, _784, fa_world_tangent, _631, fa_vertex_color, _641, gl_FrontFacing };\n    SurfaceInput param_2 = _805;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _656 = normalize(param_3.normal);\n    float3 _671 = normalize(float3(dot(fa_pre_r0, _656), dot(fa_pre_r1, _656), dot(fa_pre_r2, _656)));\n    float _683 = _671.z;\n    float2 e = _671.xy / ((abs(_671.x) + abs(_671.y)) + abs(_683)).xx;\n    if (_683 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _726 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _733;\n    if (_726)\n    {\n        _733 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _733 = _726;\n    }\n    if (_733)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_69",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_297",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_470",
            "hlsl_register_b_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_217",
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
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 1
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 5
            }
          }
        ],
        "samplers": [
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
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _93_fa_view_proj : packoffset(c0);\n    row_major float4x4 _93_fa_light_vp : packoffset(c4);\n    float4 _93_fa_uv_scale : packoffset(c8);\n    float4 _93_fa_time : packoffset(c9);\n    float4 _93_fa_lm_so : packoffset(c10);\n    float4 _93_fa_retro : packoffset(c11);\n    float4 _93_fa_weather : packoffset(c12);\n    float4 _93_fa_weather2 : packoffset(c13);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _354_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _536_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _536_fa_vel_prev_vp : packoffset(c4);\n    float4 _536_fa_vel_on : packoffset(c8);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _729_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _357 = int(_354_fa_skin_info.y);\n    if (_357 < 0)\n    {\n        return;\n    }\n    int param = _357;\n    float4 _366 = fa_pal_texel(param);\n    int _372 = min(int(_366.x), 64);\n    int _376 = int(_366.y);\n    int _381 = max(int(_366.z), 1);\n    int _385 = int(_366.w);\n    int _388 = _385 & 1;\n    int _389 = 1 + _388;\n    int _393 = _389 + ((_385 >> 1) & 1);\n    if (gl_VertexIndex >= _376)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _432;\n    for (int i = 0; i < _372; i++)\n    {\n        int param_1 = (_357 + 1) + (i >> 1);\n        float4 _427 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _432 = _427.xy;\n        }\n        else\n        {\n            _432 = _427.zw;\n        }\n        int _450 = ((int(_432.x) * _376) + gl_VertexIndex) * _393;\n        int param_2 = _450;\n        int param_3 = _381;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _432.y);\n        if (shading)\n        {\n            if (_388 != 0)\n            {\n                int param_4 = _450 + 1;\n                int param_5 = _381;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _432.y);\n            }\n            if ((_385 & 2) != 0)\n            {\n                int param_6 = _450 + _389;\n                int param_7 = _381;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _432.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _509 = tangent;\n    float3 _511 = _509.xyz + dt;\n    tangent.x = _511.x;\n    tangent.y = _511.y;\n    tangent.z = _511.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _93_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _242 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _242) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _765 = { mul(float4(position, 1.0f), model).xyz, (((_242 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _93_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _765;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _182 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _196;\n    if (!_182)\n    {\n        _196 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _196 = _182;\n    }\n    if (_196)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _93_fa_retro.x > 0.0f;\n    bool _108;\n    if (_100)\n    {\n        _108 = p.w > 0.0f;\n    }\n    else\n    {\n        _108 = _100;\n    }\n    if (_108)\n    {\n        float2 _122 = float2(_93_fa_retro.x * _93_fa_retro.y, _93_fa_retro.x) * 0.5f;\n        float4 _123 = p;\n        float _126 = p.w;\n        float _137 = p.w;\n        float2 _138 = (floor(((_123.xy / _126.xx) * _122) + 0.5f.xx) / _122) * _137;\n        p.x = _138.x;\n        p.y = _138.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _150;\n    if (_93_fa_retro.z > 0.5f)\n    {\n        _150 = uv * p.w;\n    }\n    else\n    {\n        _150 = uv;\n    }\n    return _150;\n}\n\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _540;\n    if (has_prev)\n    {\n        _540 = _536_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _540 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _555 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _769 = _555.uv;\n    VertexData param_6 = _555;\n    vertex(param_6);\n    _769 = param_6.uv;\n    float4 _570 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(_570, _93_fa_view_proj);\n    float4 _591 = fa_retro_snap(param_7);\n    float2 param_8 = _769;\n    float4 param_9 = _591;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(_570, _93_fa_light_vp).z;\n    fa_pre_r0 = float3(_93_fa_light_vp[0].x, _93_fa_light_vp[1].x, _93_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_93_fa_light_vp[0].y, _93_fa_light_vp[1].y, _93_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_93_fa_light_vp[0].z, _93_fa_light_vp[1].z, _93_fa_light_vp[2].z);\n    gl_Position = _591;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_540)\n    {\n        fa_vtime.x = _536_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_570, _536_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _536_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = _729_fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = false;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_93",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_354",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_536",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_729",
            "hlsl_register_b_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_217",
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
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 1
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 5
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _81_fa_view_proj : packoffset(c0);\n    row_major float4x4 _81_fa_light_vp : packoffset(c4);\n    float4 _81_fa_uv_scale : packoffset(c8);\n    float4 _81_fa_time : packoffset(c9);\n    float4 _81_fa_lm_so : packoffset(c10);\n    float4 _81_fa_retro : packoffset(c11);\n    float4 _81_fa_weather : packoffset(c12);\n    float4 _81_fa_weather2 : packoffset(c13);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _336_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _452_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _452_fa_vel_prev_vp : packoffset(c4);\n    float4 _452_fa_vel_on : packoffset(c8);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _620_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_336_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _365 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _365;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _365 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _365 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _81_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _230 = cross(model[1].xyz, model[2].xyz);\n    float _233 = (dot(model[0].xyz, _230) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _674 = { mul(float4(position, 1.0f), model).xyz, (((_230 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _233, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _233), texcoord0 * _81_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _674;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _170 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _184;\n    if (!_170)\n    {\n        _184 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _184 = _170;\n    }\n    if (_184)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _88 = _81_fa_retro.x > 0.0f;\n    bool _96;\n    if (_88)\n    {\n        _96 = p.w > 0.0f;\n    }\n    else\n    {\n        _96 = _88;\n    }\n    if (_96)\n    {\n        float2 _110 = float2(_81_fa_retro.x * _81_fa_retro.y, _81_fa_retro.x) * 0.5f;\n        float4 _111 = p;\n        float _114 = p.w;\n        float _125 = p.w;\n        float2 _126 = (floor(((_111.xy / _114.xx) * _110) + 0.5f.xx) / _110) * _125;\n        p.x = _126.x;\n        p.y = _126.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _138;\n    if (_81_fa_retro.z > 0.5f)\n    {\n        _138 = uv * p.w;\n    }\n    else\n    {\n        _138 = uv;\n    }\n    return _138;\n}\n\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _456;\n    if (has_prev)\n    {\n        _456 = _452_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _456 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _471 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _678 = _471.uv;\n    VertexData param_6 = _471;\n    vertex(param_6);\n    _678 = param_6.uv;\n    float4 _486 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(_486, _81_fa_view_proj);\n    float4 _507 = fa_retro_snap(param_7);\n    float2 param_8 = _678;\n    float4 param_9 = _507;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(_486, _81_fa_light_vp).z;\n    fa_pre_r0 = float3(_81_fa_light_vp[0].x, _81_fa_light_vp[1].x, _81_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_81_fa_light_vp[0].y, _81_fa_light_vp[1].y, _81_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_81_fa_light_vp[0].z, _81_fa_light_vp[1].z, _81_fa_light_vp[2].z);\n    gl_Position = _507;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_456)\n    {\n        fa_vtime.x = _452_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_486, _452_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _452_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(_336_fa_skin_info.w);\n    float4x4 _634 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_634, _620_fa_base_model);\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = false;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_81",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_336",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_452",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_620",
            "hlsl_register_b_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_217",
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
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 1
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 5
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
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _99_fa_view_proj : packoffset(c0);\n    row_major float4x4 _99_fa_light_vp : packoffset(c4);\n    float4 _99_fa_uv_scale : packoffset(c8);\n    float4 _99_fa_time : packoffset(c9);\n    float4 _99_fa_lm_so : packoffset(c10);\n    float4 _99_fa_retro : packoffset(c11);\n    float4 _99_fa_weather : packoffset(c12);\n    float4 _99_fa_weather2 : packoffset(c13);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _354_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _661_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _661_fa_vel_prev_vp : packoffset(c4);\n    float4 _661_fa_vel_on : packoffset(c8);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _849_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _482 = int(_354_fa_skin_info.y);\n    if (_482 < 0)\n    {\n        return;\n    }\n    int param = _482;\n    float4 _491 = fa_pal_texel(param);\n    int _497 = min(int(_491.x), 64);\n    int _501 = int(_491.y);\n    int _506 = max(int(_491.z), 1);\n    int _510 = int(_491.w);\n    int _513 = _510 & 1;\n    int _514 = 1 + _513;\n    int _518 = _514 + ((_510 >> 1) & 1);\n    if (gl_VertexIndex >= _501)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _557;\n    for (int i = 0; i < _497; i++)\n    {\n        int param_1 = (_482 + 1) + (i >> 1);\n        float4 _552 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _557 = _552.xy;\n        }\n        else\n        {\n            _557 = _552.zw;\n        }\n        int _575 = ((int(_557.x) * _501) + gl_VertexIndex) * _518;\n        int param_2 = _575;\n        int param_3 = _506;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _557.y);\n        if (shading)\n        {\n            if (_513 != 0)\n            {\n                int param_4 = _575 + 1;\n                int param_5 = _506;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _557.y);\n            }\n            if ((_510 & 2) != 0)\n            {\n                int param_6 = _575 + _514;\n                int param_7 = _506;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _557.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _634 = tangent;\n    float3 _636 = _634.xyz + dt;\n    tangent.x = _636.x;\n    tangent.y = _636.y;\n    tangent.z = _636.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_354_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _383 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _383;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _383 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _383 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _99_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _248 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _248) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _898 = { mul(float4(position, 1.0f), model).xyz, (((_248 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * _99_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _898;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _188 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _202;\n    if (!_188)\n    {\n        _202 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _202 = _188;\n    }\n    if (_202)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _106 = _99_fa_retro.x > 0.0f;\n    bool _114;\n    if (_106)\n    {\n        _114 = p.w > 0.0f;\n    }\n    else\n    {\n        _114 = _106;\n    }\n    if (_114)\n    {\n        float2 _128 = float2(_99_fa_retro.x * _99_fa_retro.y, _99_fa_retro.x) * 0.5f;\n        float4 _129 = p;\n        float _132 = p.w;\n        float _143 = p.w;\n        float2 _144 = (floor(((_129.xy / _132.xx) * _128) + 0.5f.xx) / _128) * _143;\n        p.x = _144.x;\n        p.y = _144.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _156;\n    if (_99_fa_retro.z > 0.5f)\n    {\n        _156 = uv * p.w;\n    }\n    else\n    {\n        _156 = uv;\n    }\n    return _156;\n}\n\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _665;\n    if (has_prev)\n    {\n        _665 = _661_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _665 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _680 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _902 = _680.uv;\n    VertexData param_6 = _680;\n    vertex(param_6);\n    _902 = param_6.uv;\n    float4 _695 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(_695, _99_fa_view_proj);\n    float4 _716 = fa_retro_snap(param_7);\n    float2 param_8 = _902;\n    float4 param_9 = _716;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(_695, _99_fa_light_vp).z;\n    fa_pre_r0 = float3(_99_fa_light_vp[0].x, _99_fa_light_vp[1].x, _99_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_99_fa_light_vp[0].y, _99_fa_light_vp[1].y, _99_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_99_fa_light_vp[0].z, _99_fa_light_vp[1].z, _99_fa_light_vp[2].z);\n    gl_Position = _716;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_665)\n    {\n        fa_vtime.x = _661_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_695, _661_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _661_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(_354_fa_skin_info.w);\n    float4x4 _862 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_862, _849_fa_base_model);\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = false;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_99",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_354",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_661",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_849",
            "hlsl_register_b_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_217",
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
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 1
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 5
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "shadow": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _176_fa_view_proj : packoffset(c0);\n    row_major float4x4 _176_fa_light_vp : packoffset(c4);\n    float4 _176_fa_uv_scale : packoffset(c8);\n    float4 _176_fa_time : packoffset(c9);\n    float4 _176_fa_lm_so : packoffset(c10);\n    float4 _176_fa_retro : packoffset(c11);\n    float4 _176_fa_weather : packoffset(c12);\n    float4 _176_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _202_fa_base_model : packoffset(c0);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _118 = cross(model[1].xyz, model[2].xyz);\n    float _122 = (dot(model[0].xyz, _118) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _289 = { mul(float4(position, 1.0f), model).xyz, (((_118 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _122, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _122), texcoord0 * _176_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _289;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _57 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _72;\n    if (!_57)\n    {\n        _72 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _72 = _57;\n    }\n    if (_72)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = _202_fa_base_model;\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mul(float4(param_6.world_pos, 1.0f), _176_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
      "fs": "static float4 gl_FragCoord;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nvoid frag_main()\n{\n    fa_frag_color = float4(gl_FragCoord.z, 0.0f, 0.0f, 1.0f);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 1
          },
          {
            "slot": 2,
            "type": "vec4",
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
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 5
          },
          {
            "slot": 6,
            "type": "vec2",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_176",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_202",
            "hlsl_register_b_n": 6
          }
        ],
        "views": [
          {
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 1
            }
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _200_fa_view_proj : packoffset(c0);\n    row_major float4x4 _200_fa_light_vp : packoffset(c4);\n    float4 _200_fa_uv_scale : packoffset(c8);\n    float4 _200_fa_time : packoffset(c9);\n    float4 _200_fa_lm_so : packoffset(c10);\n    float4 _200_fa_retro : packoffset(c11);\n    float4 _200_fa_weather : packoffset(c12);\n    float4 _200_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _263_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _442_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _266 = int(_263_fa_skin_info.y);\n    if (_266 < 0)\n    {\n        return;\n    }\n    int param = _266;\n    float4 _275 = fa_pal_texel(param);\n    int _281 = min(int(_275.x), 64);\n    int _285 = int(_275.y);\n    int _290 = max(int(_275.z), 1);\n    int _294 = int(_275.w);\n    int _297 = _294 & 1;\n    int _298 = 1 + _297;\n    int _302 = _298 + ((_294 >> 1) & 1);\n    if (gl_VertexIndex >= _285)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _341;\n    for (int i = 0; i < _281; i++)\n    {\n        int param_1 = (_266 + 1) + (i >> 1);\n        float4 _336 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _341 = _336.xy;\n        }\n        else\n        {\n            _341 = _336.zw;\n        }\n        int _359 = ((int(_341.x) * _285) + gl_VertexIndex) * _302;\n        int param_2 = _359;\n        int param_3 = _290;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _341.y);\n        if (shading)\n        {\n            if (_297 != 0)\n            {\n                int param_4 = _359 + 1;\n                int param_5 = _290;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _341.y);\n            }\n            if ((_294 & 2) != 0)\n            {\n                int param_6 = _359 + _298;\n                int param_7 = _290;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _341.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _418 = tangent;\n    float3 _420 = _418.xyz + dt;\n    tangent.x = _420.x;\n    tangent.y = _420.y;\n    tangent.z = _420.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _142 = cross(model[1].xyz, model[2].xyz);\n    float _146 = (dot(model[0].xyz, _142) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _545 = { mul(float4(position, 1.0f), model).xyz, (((_142 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _146, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _146), texcoord0 * _200_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _545;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _81 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _96;\n    if (!_81)\n    {\n        _96 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _96 = _81;\n    }\n    if (_96)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param = p;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    float4x4 param_3 = _442_fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _200_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 1
          },
          {
            "slot": 2,
            "type": "vec4",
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
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 5
          },
          {
            "slot": 6,
            "type": "vec2",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_200",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_263",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_442",
            "hlsl_register_b_n": 6
          }
        ],
        "views": [
          {
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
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
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 11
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
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _187_fa_view_proj : packoffset(c0);\n    row_major float4x4 _187_fa_light_vp : packoffset(c4);\n    float4 _187_fa_uv_scale : packoffset(c8);\n    float4 _187_fa_time : packoffset(c9);\n    float4 _187_fa_lm_so : packoffset(c10);\n    float4 _187_fa_retro : packoffset(c11);\n    float4 _187_fa_weather : packoffset(c12);\n    float4 _187_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _244_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _358_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float4 fa_joints : TEXCOORD5;\n    float4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_244_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _274 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _274;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _274 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _274 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _129 = cross(model[1].xyz, model[2].xyz);\n    float _133 = (dot(model[0].xyz, _129) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _457 = { mul(float4(position, 1.0f), model).xyz, (((_129 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _133, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _133), texcoord0 * _187_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _457;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _68 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _83;\n    if (!_68)\n    {\n        _83 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _83 = _68;\n    }\n    if (_83)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(_244_fa_skin_info.w);\n    float4x4 _373 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    float4x4 param_3 = mul(_373, _358_fa_base_model);\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _187_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 1
          },
          {
            "slot": 2,
            "type": "vec4",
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
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 7
          },
          {
            "slot": 8,
            "type": "vec2",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_187",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_244",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_358",
            "hlsl_register_b_n": 6
          }
        ],
        "views": [
          {
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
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
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 11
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
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _206_fa_view_proj : packoffset(c0);\n    row_major float4x4 _206_fa_light_vp : packoffset(c4);\n    float4 _206_fa_uv_scale : packoffset(c8);\n    float4 _206_fa_time : packoffset(c9);\n    float4 _206_fa_lm_so : packoffset(c10);\n    float4 _206_fa_retro : packoffset(c11);\n    float4 _206_fa_weather : packoffset(c12);\n    float4 _206_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _263_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _568_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float4 fa_joints : TEXCOORD5;\n    float4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_263_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _293 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _293;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _293 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _293 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _392 = int(_263_fa_skin_info.y);\n    if (_392 < 0)\n    {\n        return;\n    }\n    int param = _392;\n    float4 _401 = fa_pal_texel(param);\n    int _407 = min(int(_401.x), 64);\n    int _411 = int(_401.y);\n    int _416 = max(int(_401.z), 1);\n    int _420 = int(_401.w);\n    int _423 = _420 & 1;\n    int _424 = 1 + _423;\n    int _428 = _424 + ((_420 >> 1) & 1);\n    if (gl_VertexIndex >= _411)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _467;\n    for (int i = 0; i < _407; i++)\n    {\n        int param_1 = (_392 + 1) + (i >> 1);\n        float4 _462 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _467 = _462.xy;\n        }\n        else\n        {\n            _467 = _462.zw;\n        }\n        int _485 = ((int(_467.x) * _411) + gl_VertexIndex) * _428;\n        int param_2 = _485;\n        int param_3 = _416;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _467.y);\n        if (shading)\n        {\n            if (_423 != 0)\n            {\n                int param_4 = _485 + 1;\n                int param_5 = _416;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _467.y);\n            }\n            if ((_420 & 2) != 0)\n            {\n                int param_6 = _485 + _424;\n                int param_7 = _416;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _467.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _544 = tangent;\n    float3 _546 = _544.xyz + dt;\n    tangent.x = _546.x;\n    tangent.y = _546.y;\n    tangent.z = _546.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _148 = cross(model[1].xyz, model[2].xyz);\n    float _152 = (dot(model[0].xyz, _148) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _683 = { mul(float4(position, 1.0f), model).xyz, (((_148 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _152, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _152), texcoord0 * _206_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _683;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _87 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _102;\n    if (!_87)\n    {\n        _102 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _102 = _87;\n    }\n    if (_102)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(_263_fa_skin_info.w);\n    float4x4 _583 = fa_skin_matrix(param, param_1, param_2);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param_3 = p;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    float4x4 param_6 = mul(_583, _568_fa_base_model);\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mul(float4(param_12.world_pos, 1.0f), _206_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 1
          },
          {
            "slot": 2,
            "type": "vec4",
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
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 7
          },
          {
            "slot": 8,
            "type": "vec2",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_206",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_263",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_568",
            "hlsl_register_b_n": 6
          }
        ],
        "views": [
          {
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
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
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 11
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
          }
        ]
      },
      "fsFrom": "shadow"
    }
  }
}
