{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "5b788fd37570a1af052bd06552059ff7f47ee1b3e6572d308c358f0e08a9c0a4",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _57_fa_view_proj : packoffset(c0);\n    row_major float4x4 _57_fa_light_vp : packoffset(c4);\n    float4 _57_fa_uv_scale : packoffset(c8);\n    float4 _57_fa_time : packoffset(c9);\n    float4 _57_fa_lm_so : packoffset(c10);\n    float4 _57_fa_retro : packoffset(c11);\n    float4 _57_fa_weather : packoffset(c12);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _340_fa_base_model : packoffset(c0);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _203 = cross(model[1].xyz, model[2].xyz);\n    float _206 = (dot(model[0].xyz, _203) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _381 = { mul(float4(position, 1.0f), model).xyz, (((_203 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _206, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _206), texcoord0 * _57_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _381;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _143 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _157;\n    if (!_143)\n    {\n        _157 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _157 = _143;\n    }\n    if (_157)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _66 = _57_fa_retro.x > 0.0f;\n    bool _74;\n    if (_66)\n    {\n        _74 = p.w > 0.0f;\n    }\n    else\n    {\n        _74 = _66;\n    }\n    if (_74)\n    {\n        float2 _88 = float2(_57_fa_retro.x * _57_fa_retro.y, _57_fa_retro.x) * 0.5f;\n        float4 _89 = p;\n        float _92 = p.w;\n        float _103 = p.w;\n        float2 _104 = (floor(((_89.xy / _92.xx) * _88) + 0.5f.xx) / _88) * _103;\n        p.x = _104.x;\n        p.y = _104.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _116;\n    if (_57_fa_retro.z > 0.5f)\n    {\n        _116 = uv * p.w;\n    }\n    else\n    {\n        _116 = uv;\n    }\n    return _116;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _289 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _385 = _289.uv;\n    VertexData param_6 = _289;\n    vertex(param_6);\n    _385 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(float4(param_6.world_pos, 1.0f), _57_fa_view_proj);\n    float4 _322 = fa_retro_snap(param_7);\n    float2 param_8 = _385;\n    float4 param_9 = _322;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _322;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = _340_fa_base_model;\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstatic const float _4948[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _676_fa_camera_pos : packoffset(c0);\n    float4 _676_fa_ambient : packoffset(c1);\n    float4 _676_fa_base_color : packoffset(c2);\n    float4 _676_fa_emissive : packoffset(c3);\n    float4 _676_fa_model_emissive : packoffset(c4);\n    float4 _676_fa_pbr : packoffset(c5);\n    float4 _676_fa_maps : packoffset(c6);\n    float4 _676_fa_fog : packoffset(c7);\n    float4 _676_fa_fog_b : packoffset(c8);\n    float4 _676_fa_fog_c : packoffset(c9);\n    float4 _676_fa_counts : packoffset(c10);\n    float4 _676_fa_env_sky : packoffset(c11);\n    float4 _676_fa_env_horizon : packoffset(c12);\n    float4 _676_fa_time : packoffset(c13);\n    float4 _676_fa_cl_vpx : packoffset(c14);\n    float4 _676_fa_cl_vpy : packoffset(c15);\n    float4 _676_fa_cl_vpw : packoffset(c16);\n    float4 _676_fa_cl_fwd : packoffset(c17);\n    float4 _676_fa_cl_grid : packoffset(c18);\n    float4 _676_fa_cl_info : packoffset(c19);\n    float4 _676_fa_layers_a : packoffset(c20);\n    float4 _676_fa_layers_b : packoffset(c21);\n    float4 _676_fa_layers_c : packoffset(c22);\n    float4 _676_fa_layers_d : packoffset(c23);\n    float4 _676_fa_ct_a : packoffset(c24);\n    float4 _676_fa_ct_b : packoffset(c25);\n    float4 _676_fa_ct_vpx : packoffset(c26);\n    float4 _676_fa_ct_vpy : packoffset(c27);\n    float4 _676_fa_ct_vpw : packoffset(c28);\n    float4 _676_fa_ct_fwd : packoffset(c29);\n    float4 _676_fa_tr_a : packoffset(c30);\n    float4 _676_fa_tr_b : packoffset(c31);\n    float4 _676_fa_probe_sh[9] : packoffset(c32);\n    float4 _676_fa_atlas : packoffset(c41);\n    float4 _676_fa_rpa_tile : packoffset(c42);\n    float4 _676_fa_rpa_pos : packoffset(c43);\n    float4 _676_fa_rpa_bx : packoffset(c44);\n    float4 _676_fa_rpa_by : packoffset(c45);\n    float4 _676_fa_rpa_bz : packoffset(c46);\n    float4 _676_fa_rpb_tile : packoffset(c47);\n    float4 _676_fa_rpb_pos : packoffset(c48);\n    float4 _676_fa_rpb_bx : packoffset(c49);\n    float4 _676_fa_rpb_by : packoffset(c50);\n    float4 _676_fa_rpb_bz : packoffset(c51);\n    float4 _676_fa_gi : packoffset(c52);\n    float4 _676_fa_gi_px : packoffset(c53);\n    float4 _676_fa_retro : packoffset(c54);\n    float4 _676_fa_retro_b : packoffset(c55);\n    float4 _676_fa_layers_e : packoffset(c56);\n    float4 _676_fa_layers_f : packoffset(c57);\n    float4 _676_fa_weather : packoffset(c58);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2338_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2338_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2338_fa_shadow_info[4] : packoffset(c20);\n    float4 _2338_fa_shadow_split : packoffset(c24);\n    float4 _2338_fa_shadow_cfg : packoffset(c25);\n    float4 _2338_fa_shadow_bias : packoffset(c26);\n    float4 _2338_fa_shadow_eye : packoffset(c27);\n    float4 _2338_fa_shadow_fwd : packoffset(c28);\n    float4 _2338_fa_shadow_lcfg : packoffset(c29);\n};\n\nByteAddressBuffer points : register(t7);\nTexture2D<float4> fa_light_tex : register(t8);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t9);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t11);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t12);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t10);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8096;\n    if (_676_fa_retro_b.z > 0.5f)\n    {\n        _8096 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8096 = uv;\n    }\n    return _8096;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1614 = _676_fa_cl_info.x < 0.0f;\n    bool _1621;\n    if (!_1614)\n    {\n        _1621 = _676_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1621 = _1614;\n    }\n    bool _1629;\n    if (!_1621)\n    {\n        _1629 = _676_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1629 = _1621;\n    }\n    bool _1636;\n    if (!_1629)\n    {\n        _1636 = _676_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1636 = _1629;\n    }\n    bool _1643;\n    if (!_1636)\n    {\n        _1643 = _676_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1643 = _1636;\n    }\n    if (_1643)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1653 = float4(world_pos, 1.0f);\n    float _1659 = dot(_676_fa_cl_vpw, _1653);\n    if (!(_1659 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1681 = float2(dot(_676_fa_cl_vpx, _1653), dot(_676_fa_cl_vpy, _1653)) / _1659.xx;\n    int _1685 = int(_676_fa_cl_grid.x);\n    int _1689 = int(_676_fa_cl_grid.y);\n    int param = (int(_676_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_676_fa_cl_fwd.xyz, world_pos) + _676_fa_cl_fwd.w, _676_fa_cl_grid.w) / _676_fa_cl_grid.w) * _676_fa_cl_grid.z)), 0, int(_676_fa_cl_info.y) - 1) * _1689) + clamp(int(floor(((_1681.y * 0.5f) + 0.5f) * _676_fa_cl_grid.y)), 0, _1689 - 1)) * _1685)) + clamp(int(floor(((_1681.x * 0.5f) + 0.5f) * _676_fa_cl_grid.x)), 0, _1685 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1765 = fa_cluster_texel(param);\n    return int2(int(_1765.x), int(_1765.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _6877 = dot(_676_fa_ct_fwd.xyz, world_pos) + _676_fa_ct_fwd.w;\n    float _6880 = fwidth(_6877);\n    bool _6883 = _676_fa_ct_b.y > 0.5f;\n    bool _6890;\n    if (!_6883)\n    {\n        _6890 = _676_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _6890 = _6883;\n    }\n    if (_6890)\n    {\n        fa_rt_slope = min(1.5f * _6880, 0.100000001490116119384765625f * _6877);\n    }\n    fa_cl_ndir = int(_676_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6906 = fa_cluster_lookup(param);\n    fa_cl_slot = _6906.x;\n    fa_cl_local = _6906.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8080 = fa_linear_to_srgb(param);\n        c = _8080;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8088 = fa_srgb_to_linear(param_1);\n            c = _8088;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _559;\n    if (i.front_facing)\n    {\n        _559 = i.world_normal;\n    }\n    else\n    {\n        _559 = -i.world_normal;\n    }\n    float3 _583 = normalize(i.world_tangent.xyz - (_559 * dot(_559, i.world_tangent.xyz)));\n    float3 _610 = normalize(((_583 * m.x) + ((cross(_559, _583) * i.world_tangent.w) * m.y)) + (_559 * m.z));\n    float3 _613;\n    if (i.front_facing)\n    {\n        _613 = _610;\n    }\n    else\n    {\n        _613 = -_610;\n    }\n    return _613;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _676_fa_env_horizon.w);\n    float param = _676_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8228 = fa_tex_fix(param_2, param_3);\n    float4 _10912 = base_t;\n    _10912.x = _8228.x;\n    _10912.y = _8228.y;\n    _10912.z = _8228.z;\n    base_t = _10912;\n    float4 _8242 = (_10912 * _676_fa_base_color) * i.vertex_color;\n    float3 _10639 = i.world_normal;\n    float2 _10662 = 0.0f.xx;\n    if (_676_fa_maps.z > 0.5f)\n    {\n        float param_4 = _676_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _676_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8277 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8277 * 2.0f) - 1.0f.xxx;\n        bool _8284 = _676_fa_layers_f.w > 0.5f;\n        bool _8291;\n        if (_8284)\n        {\n            _8291 = _676_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8291 = _8284;\n        }\n        if (_8291)\n        {\n            _10662 = m.xy;\n        }\n        else\n        {\n            float3 _8300 = m;\n            float2 _8302 = _8300.xy * _676_fa_maps.x;\n            float3 _10920 = _8300;\n            _10920.x = _8302.x;\n            _10920.y = _8302.y;\n            m = _10920;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _10920;\n            _10639 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _676_fa_env_horizon.w);\n    float param_10 = _676_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8332 = fa_tex_fix(param_12, param_13);\n    float4 _10923 = mrt;\n    _10923.x = _8332.x;\n    _10923.y = _8332.y;\n    _10923.z = _8332.z;\n    mrt = _10923;\n    float4 _8362 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _676_fa_env_horizon.w);\n    float param_14 = _676_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _8362.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8373 = fa_tex_fix(param_16, param_17);\n    float param_18 = _676_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _676_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8405 = fa_tex_fix(param_20, param_21);\n    float _10644 = _676_fa_layers_a.x;\n    float _10645 = _676_fa_layers_a.y;\n    float _10648 = _676_fa_layers_a.z;\n    float _10647 = _676_fa_layers_b.w;\n    float _10650 = _676_fa_layers_c.x;\n    if (_676_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_676_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _10644 *= _8373.y;\n            _10645 *= _8373.z;\n            _10647 *= _8362.w;\n        }\n        if (_676_fa_layers_c.z > 1.5f)\n        {\n            _10648 *= mrt.x;\n            _10650 *= mrt.w;\n        }\n    }\n    Surface _10689 = { _8242.xyz, _8242.w, _10639, clamp(_676_fa_pbr.x * _8332.z, 0.0f, 1.0f), clamp(_676_fa_pbr.y * _8332.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_676_fa_maps.y * (_8373.x - 1.0f)), _676_fa_emissive.xyz + (_676_fa_model_emissive.xyz * _8405), _10644, _10645, _676_fa_layers_b.xyz, _10647, _10648, _676_fa_layers_a.w, _10650, _676_fa_layers_c.y, _676_fa_layers_d.xyz, _676_fa_tr_a.x, _676_fa_tr_a.y, _676_fa_tr_b.xyz, _676_fa_tr_a.z, _676_fa_layers_e.x, _676_fa_layers_e.y, _676_fa_layers_e.z, _676_fa_layers_f.xyz, _676_fa_layers_e.w, _10662 };\n    return _10689;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * asfloat(points.Load(28)));\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1845 = rect.zw - rect.xy;\n    float2 _1849 = _1845 * atlas;\n    float2 _1853 = ddx * _1849;\n    float2 _1857 = ddy * _1849;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1845), clamp(0.5f * log2(max(max(dot(_1853, _1853), dot(_1857, _1857)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1890 = _676_fa_counts.y < 0.5f;\n    bool _1897;\n    if (!_1890)\n    {\n        _1897 = _676_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1897 = _1890;\n    }\n    if (_1897)\n    {\n        return;\n    }\n    float3 _1903 = ddx(world_pos);\n    float3 _1906 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1910 = fa_cluster_texel(param);\n    int _1914 = int(_1910.w);\n    if (_1914 < 1)\n    {\n        return;\n    }\n    int _1924 = int(_676_fa_counts.y + 0.5f);\n    int param_1 = _1924;\n    float4 _1928 = fa_light_texel(param_1);\n    float2 _1931 = _1928.yz;\n    int _1935 = int(_1928.w);\n    int param_2 = _1924 + 1;\n    float4 _1940 = fa_light_texel(param_2);\n    float _1941 = _1940.x;\n    int _1947 = int(_676_fa_counts.w + 0.5f) - 1;\n    int _1951 = int(_1910.z);\n    float3 _2216;\n    for (int k = 0; k < _1914; k++)\n    {\n        int _1964 = _1951 + k;\n        int param_3 = _1935 + (_1964 >> 2);\n        int _1981 = (_1924 + 2) + (int(fa_light_texel(param_3)[_1964 & 3]) * 7);\n        int param_4 = _1981 + 6;\n        float4 _1986 = fa_light_texel(param_4);\n        if (((int(_1986.w + 0.5f) >> _1947) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1981;\n        float4 _2001 = fa_light_texel(param_5);\n        int param_6 = _1981 + 1;\n        float4 _2006 = fa_light_texel(param_6);\n        int param_7 = _1981 + 2;\n        float4 _2011 = fa_light_texel(param_7);\n        float3 _2014 = _2001.xyz;\n        float _2019 = dot(_2014, world_pos) + _2001.w;\n        float3 _2021 = _2006.xyz;\n        float _2026 = dot(_2021, world_pos) + _2006.w;\n        float3 _2028 = _2011.xyz;\n        float _2033 = dot(_2028, world_pos) + _2011.w;\n        bool _2038 = abs(_2019) > 0.5f;\n        bool _2046;\n        if (!_2038)\n        {\n            _2046 = abs(_2026) > 0.5f;\n        }\n        else\n        {\n            _2046 = _2038;\n        }\n        bool _2054;\n        if (!_2046)\n        {\n            _2054 = abs(_2033) > 0.5f;\n        }\n        else\n        {\n            _2054 = _2046;\n        }\n        if (_2054)\n        {\n            continue;\n        }\n        float _2069 = clamp(dot(geo_normal, normalize(_2028)) * _1986.z, 0.0f, 1.0f);\n        if (_2069 <= 0.0f)\n        {\n            continue;\n        }\n        float _2089 = (clamp((0.5f - abs(_2033)) * 10.0f, 0.0f, 1.0f) * _2069) * _1986.x;\n        float2 _2097 = float2(_2019 + 0.5f, 0.5f - _2026);\n        float2 _2107 = float2(dot(_2014, _1903), dot(_2021, _1903));\n        float2 _2117 = float2(dot(_2014, _1906), dot(_2021, _1906));\n        int param_8 = _1981 + 5;\n        float4 _2122 = fa_light_texel(param_8);\n        int param_9 = _1981 + 3;\n        float4 _2127 = fa_light_texel(param_9);\n        int param_10 = _1981 + 4;\n        float4 _2132 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2122.xyz;\n        bool _2142 = _2127.z > _2127.x;\n        if (_2142)\n        {\n            float4 param_11 = _2127;\n            float2 param_12 = _2097;\n            float2 param_13 = _1931;\n            float2 param_14 = _2107;\n            float2 param_15 = _2117;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1941 > 0.5f) && (_1941 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2168 = fa_dc_to_linear(param_16);\n                float4 _10739 = tx;\n                _10739.x = _2168.x;\n                _10739.y = _2168.y;\n                _10739.z = _2168.z;\n                tx = _10739;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2089 * tex_a) * _2122.w, 0.0f, 1.0f).xxx);\n        if (_2132.z > _2132.x)\n        {\n            float4 param_17 = _2132;\n            float2 param_18 = _2097;\n            float2 param_19 = _1931;\n            float2 param_20 = _2107;\n            float2 param_21 = _2117;\n            float4 _2212 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1941 > 1.5f)\n            {\n                float3 param_22 = _2212.xyz;\n                float3 _2222 = fa_dc_to_srgb(param_22);\n                _2216 = _2222;\n            }\n            else\n            {\n                _2216 = _2212.xyz;\n            }\n            float3 _2231 = (_2216 * 2.0f) - 1.0f.xxx;\n            float2 _2236 = _2231.xy * _1986.y;\n            float3 _2258 = (normalize(_2014) * _2236.x) + (normalize(_2021) * _2236.y);\n            float3 _2261 = normalize(normal);\n            normal = normalize(lerp(_2261, normalize((_2261 * max(_2231.z, 0.0500000007450580596923828125f)) + (_2258 - (_2261 * dot(_2261, _2258)))), clamp(_2089 * (_2142 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nvoid fa_apply_weather(inout Surface s)\n{\n    float _8519 = clamp(_676_fa_weather.x, 0.0f, 1.0f);\n    float _8523 = clamp(_676_fa_weather.y, 0.0f, 1.0f);\n    if ((_8519 <= 0.0f) && (_8523 <= 0.0f))\n    {\n        return;\n    }\n    float3 _8535 = s.normal;\n    float _8539 = _8523 * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_8535).y);\n    float _8542 = s.metallic;\n    float _8544 = 1.0f - clamp(_8542, 0.0f, 1.0f);\n    float _8548 = 1.0f - _8539;\n    float _8549 = _8519 * _8548;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _8549) * _8544));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _8549);\n    float _8572 = (0.300000011920928955078125f * _8549) * _8544;\n    if (_8572 > s.clearcoat)\n    {\n        s.clearcoat = _8572;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    s.albedo = lerp(s.albedo, ((_676_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_8539 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _8548;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _8539);\n    s.clearcoat *= _8548;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4873 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _4881 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _4884 = int(_4873);\n    int _4887 = int(_4881);\n    float _4897 = _4881 - float(_4887);\n    int _4952 = (_4884 * 9) + _4887;\n    int _4972 = ((_4884 + 1) * 9) + _4887;\n    return lerp(lerp(_4948[_4952], _4948[_4952 + 1], _4897), lerp(_4948[_4972], _4948[_4972 + 1], _4897), _4873 - float(_4884));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _10548 = false;\n    float _10549 = 1.0f;\n    float _10550 = 1.0f;\n    float _10551 = 1.0f;\n    float _10552 = 0.0f;\n    float _10553 = 0.0f;\n    float _10554 = 0.0f;\n    float _10555 = 0.0f;\n    float _10557 = 1.0f;\n    bool _10558 = false;\n    float3 _10559 = 0.0f.xxx;\n    float _10560 = 1.0f;\n    float _10561 = 1.0f;\n    float _10562 = 1.0f;\n    float _10563 = 0.0f;\n    float _10564 = 0.0f;\n    float3 _10565 = float3(1.0f, 0.0f, 0.0f);\n    float3 _10566 = float3(0.0f, 0.0f, 1.0f);\n    float _10567 = 1.0f;\n    float _10568 = 1.0f;\n    bool _10569 = false;\n    float _10570 = 0.0f;\n    float3 _10571 = float3(1.0f, 0.0f, 0.0f);\n    float _10572 = 0.0f;\n    float _10573 = 0.0f;\n    float3 _10574 = 1.0f.xxx;\n    float _10575 = 0.0f;\n    float _5032 = clamp(s.specular, 0.0f, 1.0f);\n    float _5036 = clamp(s.ior, 1.0f, 3.0f);\n    bool _5041 = (_5032 != 1.0f) || (_5036 != 1.5f);\n    bool _5050;\n    if (!_5041)\n    {\n        _5050 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _5050 = _5041;\n    }\n    if (_5050)\n    {\n        float _5058 = (_5036 - 1.0f) / (_5036 + 1.0f);\n        f0 = lerp(min((_5058 * _5058).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _5032, s.albedo, metallic.xxx);\n        _10549 = lerp(_5032, 1.0f, metallic);\n        _10548 = true;\n    }\n    float _5085 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_5085 > 0.0f)\n    {\n        float _5093 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _10552 = _5085;\n        _10553 = _5093;\n        float _5100 = _5093 * _5093;\n        _10554 = _5100;\n        _10555 = _5100 * _5100;\n        float _5112 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _10557 = _5112;\n        _10550 = 1.0f - (_5085 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5112, 0.0f, 1.0f), 5.0f))));\n        _10548 = true;\n    }\n    float3 _5131 = max(s.sheen_color, 0.0f.xxx);\n    float _5140 = max(_5131.x, max(_5131.y, _5131.z));\n    if (_5140 > 0.0f)\n    {\n        float _5148 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _10558 = true;\n        _10559 = _5131;\n        _10560 = _5148;\n        _10561 = _5148 * _5148;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _5148;\n        float _5165 = fa_sheen_albedo(param, param_1);\n        _10563 = _5165;\n        _10562 = 1.0f - min(_5140 * _5165, 1.0f);\n        _10548 = true;\n    }\n    _10551 = _10550 * _10562;\n    float _5184 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5184 != 0.0f)\n    {\n        float3 _5199 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5199;\n        if (dot(_5199, _5199) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5211 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5211.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5211.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5211.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5215 = t;\n        float3 _5216 = normalize(_5215);\n        t = _5216;\n        float3 _5241 = normalize((_5216 * cos(s.anisotropy_rotation)) + ((cross(n, _5216) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _10565 = _5241;\n        _10566 = cross(n, _5241);\n        float _5251 = roughness * roughness;\n        float _5257 = lerp(_5251, 1.0f, _5184 * _5184);\n        bool _5259 = _5184 > 0.0f;\n        _10567 = _5259 ? _5257 : _5251;\n        _10568 = _5259 ? _5251 : _5257;\n        _10564 = _5184;\n        _10548 = true;\n    }\n    float _5276 = clamp(s.hair, 0.0f, 1.0f);\n    if (_5276 > 0.0f)\n    {\n        float3 _5291 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5291;\n        if (dot(_5291, _5291) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5302 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_5302.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5302.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5302.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5306 = t_1;\n        float3 _5307 = normalize(_5306);\n        t_1 = _5307;\n        float3 _5316 = cross(n, _5307) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _10571 = normalize((t_1 * s.hair_flow.x) + (_5316 * s.hair_flow.y));\n        }\n        else\n        {\n            _10571 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5316 * sin(s.anisotropy_rotation)));\n        }\n        _10569 = true;\n        _10570 = _5276;\n        _10572 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _10573 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _10574 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _10575 = clamp(s.hair_wrap, 0.0f, 1.0f) * _5276;\n        _10548 = true;\n    }\n    FaLayers _10604 = { _10548, _10549, _10550, _10551, _10552, _10553, _10554, _10555, i.world_normal, _10557, _10558, _10559, _10560, _10561, _10562, _10563, _10564, _10565, _10566, _10567, _10568, _10569, _10570, _10571, _10572, _10573, _10574, _10575 };\n    return _10604;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4087_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4087_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_676_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4028 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4028;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_676_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _4684 = (1.0f - _676_fa_rpa_tile.w) - _676_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _4689 = _676_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_4684 > 0.0005000000237487256526947021484375f)\n    {\n        if (_4689)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _676_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4684;\n            }\n        }\n        else\n        {\n            amb = _676_fa_ambient.xyz * _4684;\n        }\n    }\n    bool _4740 = _676_fa_rpa_tile.w > 0.0f;\n    if (_4740)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _676_fa_rpa_tile.xy;\n            float param_4 = _676_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _676_fa_rpa_tile.w);\n        }\n    }\n    bool _4771 = _676_fa_rpb_tile.w > 0.0f;\n    if (_4771)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _676_fa_rpb_tile.xy;\n            float param_7 = _676_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _676_fa_rpb_tile.w);\n        }\n    }\n    if ((_4689 || _4740) || _4771)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _4048 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _4051 = _4048.x;\n    float _4053 = _4048.z;\n    float2 e = float2(_4051, _4053);\n    if (_4048.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_4053)) * ((_4051 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_4051)) * ((_4053 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _8627 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _8632 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _8637 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _8642 = fa_light_texel(param_3);\n    bool _8645 = _8642.z < 0.5f;\n    bool _8653;\n    if (!_8645)\n    {\n        _8653 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _8653 = _8645;\n    }\n    if (_8653)\n    {\n        return 0.0f.xxx;\n    }\n    float _8660 = max(_8627.w, 9.9999997473787516355514526367188e-05f);\n    float3 _8663 = _8632.xyz;\n    float3 _8667 = _8627.xyz;\n    float3 _8671 = (fa_world_pos - _8667) / _8660.xxx;\n    float3 _8680 = min(_8671 + 0.5f.xxx, (_8663 - 0.5f.xxx) - _8671);\n    float _8689 = min(_8680.x, min(_8680.y, _8680.z));\n    if (!(_8689 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8704 = _8663 - 1.0f.xxx;\n    float3 _8705 = clamp(_8671, 0.0f.xxx, _8704);\n    float3 _8713 = min(floor(_8705), max(_8663 - 2.0f.xxx, 0.0f.xxx));\n    float3 _8717 = _8705 - _8713;\n    float3 _8728 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _8660));\n    int _8733 = int(_8637.y + 0.5f);\n    float _8738 = 0.3257350027561187744140625f * n.y;\n    float _8742 = 0.3257350027561187744140625f * n.z;\n    float _8746 = 0.3257350027561187744140625f * n.x;\n    float _8753 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _8760 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _8769 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _8776 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _8789 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _8796 = 8 + int(_8642.w);\n    float _8823;\n    float _8836;\n    float _8850;\n    for (int k = 0; k < _8796; k++)\n    {\n        float _8809 = float(k & 1);\n        float _8813 = float((k >> 1) & 1);\n        float _8817 = float((k >> 2) & 1);\n        if (_8809 > 0.5f)\n        {\n            _8823 = _8717.x;\n        }\n        else\n        {\n            _8823 = 1.0f - _8717.x;\n        }\n        if (_8813 > 0.5f)\n        {\n            _8836 = _8717.y;\n        }\n        else\n        {\n            _8836 = 1.0f - _8717.y;\n        }\n        if (_8817 > 0.5f)\n        {\n            _8850 = _8717.z;\n        }\n        else\n        {\n            _8850 = 1.0f - _8717.z;\n        }\n        float _8860 = (_8823 * _8836) * _8850;\n        if (!(_8860 > 0.0f))\n        {\n            continue;\n        }\n        float3 _8873 = min(_8713 + float3(_8809, _8813, _8817), _8704);\n        int _8893 = int(((_8637.x + _8873.x) + (_8632.x * (_8873.y + (_8632.y * _8873.z)))) + 0.5f);\n        float2 _8908 = float2(float(_8893 % _8733) * 10.0f, 1024.0f + (float(_8893 / _8733) * 11.0f));\n        float2 param_4 = _8908 + float2(9.5f, 10.5f);\n        float4 _8916 = fa_gi_fetch(param_4);\n        bool _8919 = _8916.y < 0.5f;\n        bool _8928;\n        if (!_8919)\n        {\n            _8928 = _8916.x > _8642.y;\n        }\n        else\n        {\n            _8928 = _8919;\n        }\n        if (_8928)\n        {\n            continue;\n        }\n        float3 _8940 = _8728 - (_8667 + (_8873 * _8660));\n        float _8943 = length(_8940);\n        float3 _8949 = _8940 / max(_8943, 9.9999997473787516355514526367188e-05f).xxx;\n        float _8959 = max(9.9999997473787516355514526367188e-05f, (dot(-_8949, n) + 1.0f) * 0.5f);\n        float w = _8860 * (_8959 * _8959);\n        float3 param_5 = _8949;\n        float2 param_6 = (_8908 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _8978 = fa_gi_fetch(param_6);\n        float _8985 = _8943 / max(_8637.z, 9.9999997473787516355514526367188e-05f);\n        float _8988 = _8978.x;\n        if (_8985 > _8988)\n        {\n            float _9001 = max(_8978.y - (_8988 * _8988), 0.0f);\n            float _9006 = _8985 - _8988;\n            float _9015 = _9001 / max(_9001 + (_9006 * _9006), 9.9999999600419720025001879548654e-13f);\n            w *= ((_9015 * _9015) * _9015);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _8908 + float2(0.5f, 10.5f);\n        float2 param_8 = _8908 + float2(1.5f, 10.5f);\n        float2 param_9 = _8908 + float2(2.5f, 10.5f);\n        float2 param_10 = _8908 + float2(3.5f, 10.5f);\n        float2 param_11 = _8908 + float2(4.5f, 10.5f);\n        float2 param_12 = _8908 + float2(5.5f, 10.5f);\n        float2 param_13 = _8908 + float2(6.5f, 10.5f);\n        float2 param_14 = _8908 + float2(7.5f, 10.5f);\n        float2 param_15 = _8908 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _8738)) + (fa_gi_fetch(param_9).xyz * _8742)) + (fa_gi_fetch(param_10).xyz * _8746)) + (fa_gi_fetch(param_11).xyz * _8753)) + (fa_gi_fetch(param_12).xyz * _8760)) + (fa_gi_fetch(param_13).xyz * _8769)) + (fa_gi_fetch(param_14).xyz * _8776)) + (fa_gi_fetch(param_15).xyz * _8789)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_8689 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _9140;\n    if (_676_fa_gi.z > 0.5f)\n    {\n        _9140 = _8642.x;\n    }\n    else\n    {\n        _9140 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_8637.w * _9140);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    float3 _9164 = normalize(_676_fa_camera_pos.xyz - fa_world_pos);\n    int _9169 = int(_676_fa_gi.x + 0.5f);\n    int _9174 = int(_676_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _9174) && (k < 8); k++)\n    {\n        int param = _9169 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9164;\n        float3 _9199 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9204 = param_3 * left;\n        acc += (_9199 * _9204);\n        left -= _9204;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_676_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _9233 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9233;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_676_fa_gi_px.x > 0.5f)\n    {\n        float4 _9275 = float4(fa_world_pos, 1.0f);\n        float2 _9294 = float2(dot(_676_fa_ct_vpx, _9275), dot(_676_fa_ct_vpy, _9275)) / max(dot(_676_fa_ct_vpw, _9275), 9.9999997473787516355514526367188e-05f).xx;\n        float _9303;\n        if (_676_fa_ct_a.y > 0.5f)\n        {\n            _9303 = (_9294.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _9303 = 0.5f - (_9294.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_9294.x * 0.5f) + 0.5f, _9303) * _676_fa_ct_a.zw), int2(0, 0), int2(_676_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_676_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _676_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_676_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_676_fa_cl_info.x) + int(_676_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_676_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6847;\n    if (fa_lm.z > 0.5f)\n    {\n        _6847 = 0.0f;\n    }\n    else\n    {\n        _6847 = 1.0f - clamp(_676_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _6858 = _6847 < 1.0f;\n    bool _6864;\n    if (_6858)\n    {\n        int param = li;\n        _6864 = fa_light_baked(param);\n    }\n    else\n    {\n        _6864 = _6858;\n    }\n    return _6864 ? _6847 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _744_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _744_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _863 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _876 = (c - (ru * hx)) - p;\n        float3 _882 = ru * (2.0f * hx);\n        float _888 = max(dot(_882, _882), 9.9999999392252902907785028219223e-09f);\n        float _892 = dot(_876, _882);\n        float t = clamp((-_892) / _888, 0.0f, 1.0f);\n        if (_863)\n        {\n            float _907 = dot(r, _882);\n            float _913 = _888 - (_907 * _907);\n            if (abs(_913) > (9.9999997473787516355514526367188e-06f * _888))\n            {\n                t = clamp(((dot(r, _876) * _907) - _892) / _913, 0.0f, 1.0f);\n            }\n        }\n        return (p + _876) + (_882 * t);\n    }\n    float3 q = p;\n    float _945 = dot(r, axis);\n    bool _953;\n    if (_863)\n    {\n        _953 = abs(_945) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _953 = _863;\n    }\n    if (_953)\n    {\n        float _963 = dot(c - p, axis) / _945;\n        if (_963 > 0.0f)\n        {\n            q = p + (r * _963);\n        }\n    }\n    float3 _976 = q - c;\n    float2 xy = float2(dot(_976, ru), dot(_976, uu));\n    if (shape > 0.5f)\n    {\n        float _991 = length(xy);\n        if (_991 > hx)\n        {\n            xy *= (hx / _991);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _625 = abs(d);\n    float _627 = _625.x;\n    float _629 = _625.y;\n    bool _630 = _627 >= _629;\n    bool _638;\n    if (_630)\n    {\n        _638 = _627 >= _625.z;\n    }\n    else\n    {\n        _638 = _630;\n    }\n    int _639;\n    if (_638)\n    {\n        _639 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _653;\n        if (_629 >= _625.z)\n        {\n            _653 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _653 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _639 = _653;\n    }\n    return _639;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _783 = dot(d, right);\n    float _787 = dot(d, up);\n    float _798;\n    if (((_783 * _783) + (_787 * _787)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _798 = atan2(_787, _783) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _798 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_798 - floor(_798)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1029 = fa_light_base(param);\n    bool _1033 = _676_fa_ambient.w > 4.5f;\n    int param_1 = _1029;\n    float4 _1037 = fa_light_texel(param_1);\n    int param_2 = _1029 + 1;\n    float4 _1042 = fa_light_texel(param_2);\n    float _1045 = _1042.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1057 = _1033 && (_1045 > 2.5f);\n    fa_light_is_area = _1057;\n    bool _1059 = _1045 < 0.5f;\n    float3 l;\n    if (_1059)\n    {\n        l = normalize(_1037.xyz);\n        if (_1033)\n        {\n            int param_3 = _1029 + 6;\n            float4 _1073 = fa_light_texel(param_3);\n            if (_1073.z > 0.5f)\n            {\n                int param_4 = _1029 + 4;\n                float4 _1083 = fa_light_texel(param_4);\n                int param_5 = _1029 + 5;\n                float4 _1088 = fa_light_texel(param_5);\n                float2 param_6 = _1073.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1083.xyz) * _1083.w, (-dot(world_pos, _1088.xyz)) * _1088.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1118 = _1037.xyz;\n        float3 _1120 = _1118 - world_pos;\n        float3 to_light = _1120;\n        float _1123 = length(_1120);\n        float reach = _1123;\n        bool front = true;\n        if (_1057)\n        {\n            int param_8 = _1029 + 7;\n            reach = max(_1123 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1029 + 4;\n            float4 _1147 = fa_light_texel(param_9);\n            int param_10 = _1029 + 5;\n            float4 _1152 = fa_light_texel(param_10);\n            int param_11 = _1029 + 6;\n            float4 _1157 = fa_light_texel(param_11);\n            float _1158 = _1157.w;\n            int param_12 = _1029 + 2;\n            float3 _1165 = normalize(fa_light_texel(param_12).xyz);\n            bool _1167 = _1158 > 1.5f;\n            bool _1175;\n            if (!_1167)\n            {\n                _1175 = dot(_1165, to_light) < 0.0f;\n            }\n            else\n            {\n                _1175 = _1167;\n            }\n            front = _1175;\n            float3 r = 0.0f.xxx;\n            float3 _1184 = _676_fa_camera_pos.xyz - world_pos;\n            bool _1188 = dot(n, n) > 0.5f;\n            bool _1196;\n            if (_1188)\n            {\n                _1196 = dot(_1184, _1184) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1196 = _1188;\n            }\n            if (_1196)\n            {\n                r = reflect(-normalize(_1184), normalize(n));\n            }\n            float3 param_13 = _1118;\n            float3 param_14 = _1165;\n            float3 param_15 = _1147.xyz;\n            float3 param_16 = _1152.xyz;\n            float param_17 = _1147.w;\n            float param_18 = _1152.w;\n            float param_19 = _1158;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1232 = length(to_light);\n        dist = _1232;\n        l = to_light / max(_1232, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1246 = reach / max(_1037.w, 0.001000000047497451305389404296875f);\n        float _1252 = clamp(1.0f - (_1246 * _1246), 0.0f, 1.0f);\n        float _1254;\n        if (front)\n        {\n            _1254 = _1252 * _1252;\n        }\n        else\n        {\n            _1254 = 0.0f;\n        }\n        atten = _1254;\n        bool _1265 = _1045 < 2.5f;\n        if ((_1045 > 1.5f) && _1265)\n        {\n            int param_22 = _1029 + 2;\n            float4 _1273 = fa_light_texel(param_22);\n            float _1283 = _1273.w;\n            int param_23 = _1029 + 3;\n            float4 _1288 = fa_light_texel(param_23);\n            float _1289 = _1288.x;\n            float cos_inner = _1289;\n            if (_1289 > 1.5f)\n            {\n                cos_inner = lerp(_1283, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1283, cos_inner, dot(-l, normalize(_1273.xyz)));\n        }\n        if (_1033 && (_1045 < 1.5f))\n        {\n            int param_24 = _1029 + 6;\n            float4 _1313 = fa_light_texel(param_24);\n            if (_1313.z > 0.5f)\n            {\n                float3 _1321 = -to_light;\n                int param_25 = _1029 + 4;\n                int param_26 = _1029 + 5;\n                float3 _1335 = fa_light_texel(param_25).xyz;\n                float3 _1339 = fa_light_texel(param_26).xyz;\n                float3 _1348 = float3(dot(_1321, _1335), dot(_1321, _1339), dot(_1321, cross(_1335, _1339)));\n                float3 param_27 = _1348;\n                int _1352 = fa_cube_face(param_27);\n                int param_28 = _1352;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1379 = float2(dot(_1348, cross(param_29, param_30)), dot(_1348, param_30)) / max(dot(_1348, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1383 = _1352 / 3;\n                float2 param_31 = _1313.xy + (float2(float(_1352 - (_1383 * 3)), float(_1383)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1379.x), 0.5f - (0.5f * _1379.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1029 + 7;\n            float4 _1413 = fa_light_texel(param_33);\n            if (_1413.z > 0.5f)\n            {\n                int param_34 = _1029 + 2;\n                int param_35 = _1029 + 4;\n                int param_36 = _1029 + 5;\n                float2 param_37 = _1413.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1033 && _1265)\n            {\n                int param_42 = _1029 + 6;\n                float4 _1460 = fa_light_texel(param_42);\n                int param_43 = _1029 + 7;\n                float4 _1465 = fa_light_texel(param_43);\n                bool _1468 = _1460.z > 0.5f;\n                bool _1475;\n                if (!_1468)\n                {\n                    _1475 = _1465.z > 0.5f;\n                }\n                else\n                {\n                    _1475 = _1468;\n                }\n                if (_1475)\n                {\n                    int param_44 = _1029 + 2;\n                    float4 _1482 = fa_light_texel(param_44);\n                    float3 _1486 = normalize(_1482.xyz);\n                    int param_45 = _1029 + 4;\n                    float4 _1491 = fa_light_texel(param_45);\n                    int param_46 = _1029 + 5;\n                    float4 _1496 = fa_light_texel(param_46);\n                    if (_1468)\n                    {\n                        float3 _1504 = -to_light;\n                        float _1511 = _1482.w;\n                        float _1527 = 0.5f / max(dot(_1504, _1486) * (sqrt(max(1.0f - (_1511 * _1511), 0.0f)) / max(_1511, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1460.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1504, _1491.xyz) * _1527), 0.5f - (dot(_1504, _1496.xyz) * _1527));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1465.z > 0.5f)\n                    {\n                        float2 param_49 = _1465.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1486;\n                        float3 param_52 = _1491.xyz;\n                        float3 param_53 = _1496.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _10536 = _1042.xyz * atten;\n    if (_1033)\n    {\n        _10536 *= fa_light_tint;\n    }\n    int _1596;\n    if (_1059)\n    {\n        _1596 = 0;\n    }\n    else\n    {\n        _1596 = ((_1045 > 1.5f) && (_1045 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _10547 = { l, _10536, atten, 1.0f, dist, _1596 };\n    return _10547;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2328;\n    if (i == 0)\n    {\n        _2328 = _2338_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2344;\n        if (i == 1)\n        {\n            _2344 = _2338_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2352;\n            if (i == 2)\n            {\n                _2352 = _2338_fa_shadow_split.z;\n            }\n            else\n            {\n                _2352 = _2338_fa_shadow_split.w;\n            }\n            _2344 = _2352;\n        }\n        _2328 = _2344;\n    }\n    return _2328;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2385 = fa_shadow_depth(param, param_1);\n    float _2389;\n    if (conv.x < 0.5f)\n    {\n        _2389 = _2385;\n    }\n    else\n    {\n        _2389 = (conv.y * conv.z) / (conv.z - (_2385 * (conv.z - conv.y)));\n    }\n    return _2389;\n}\n\nfloat fa_shadow_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2435 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2441 = float2(cos(_2435), sin(_2435));\n    float2 dir = _2441;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2450;\n        if (k < 0.0f)\n        {\n            _2450 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2450 = k;\n        }\n        float _2469 = clamp((_2450 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2488 = sqrt((float(i) + 0.5f) * 0.0625f) * _2469;\n            float2 param_3 = uv + (dir * (_2338_fa_shadow_bias.zw * _2488));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2502 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2502 < (zr - (_2488 * plane)))\n            {\n                sum += _2502;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2530 = sum / cnt;\n        float _2540;\n        if (k < 0.0f)\n        {\n            _2540 = (-k) / max(_2530, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2540 = k;\n        }\n        radius = clamp(((max(zr - _2530, 0.0f) * unit) * _2540) / texel_m, 1.5f, 16.0f);\n        dir = _2441;\n    }\n    float lit = 0.0f;\n    int _2566 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2566; i_1++)\n    {\n        float _2585 = sqrt((float(i_1) + 0.5f) / float(_2566)) * radius;\n        float2 param_7 = uv + (dir * (_2338_fa_shadow_bias.zw * _2585));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2585 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2566);\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2631 = max(_2338_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2636 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2642 = sqrt(1.0f - (_2636 * _2636));\n    float _2650 = min(_2642 / max(_2636, 0.20000000298023223876953125f), 4.0f);\n    float _2655;\n    if (_2338_fa_shadow_bias.y > 0.0f)\n    {\n        _2655 = _2338_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2655 = 1.5f * _2338_fa_shadow_info[ci].x;\n    }\n    float4 _2680 = mul(float4(world + (n * (_2655 * _2642)), 1.0f), _2338_fa_shadow_mat[ci]);\n    float _2687 = _2680.x;\n    bool _2690 = _2687 < _2338_fa_shadow_rect[ci].x;\n    bool _2699;\n    if (!_2690)\n    {\n        _2699 = _2687 > _2338_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2699 = _2690;\n    }\n    bool _2708;\n    if (!_2699)\n    {\n        _2708 = _2680.y < _2338_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2708 = _2699;\n    }\n    bool _2717;\n    if (!_2708)\n    {\n        _2717 = _2680.y > _2338_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2717 = _2708;\n    }\n    bool _2724;\n    if (!_2717)\n    {\n        _2724 = _2680.z > 1.0f;\n    }\n    else\n    {\n        _2724 = _2717;\n    }\n    if (_2724)\n    {\n        return -1.0f;\n    }\n    float _2732;\n    if (_2338_fa_shadow_bias.x > 0.0f)\n    {\n        _2732 = _2338_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2732 = 1.5f * _2338_fa_shadow_info[ci].x;\n    }\n    float2 param = _2680.xy;\n    float4 param_1 = _2338_fa_shadow_rect[ci];\n    float param_2 = _2680.z - ((_2732 * (1.0f + (0.5f * _2650))) / _2631);\n    float param_3 = _2338_fa_shadow_info[ci].x;\n    float param_4 = _2631;\n    float param_5 = _2631 * 0.25f;\n    float param_6 = ((_2338_fa_shadow_info[ci].x * min(_2650, 3.0f)) * 0.5f) / _2631;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2338_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2338_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_676_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3110 = int(_2338_fa_shadow_cfg.x + 0.5f);\n    if (_3110 < 1)\n    {\n        return 1.0f;\n    }\n    float _3125 = dot(world - _2338_fa_shadow_eye.xyz, _2338_fa_shadow_fwd.xyz);\n    int param = _3110 - 1;\n    if (_3125 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _3137 = _3110 > 1;\n    bool _3144;\n    if (_3137)\n    {\n        _3144 = _3125 > _2338_fa_shadow_split.x;\n    }\n    else\n    {\n        _3144 = _3137;\n    }\n    if (_3144)\n    {\n        ci = 1;\n    }\n    bool _3148 = _3110 > 2;\n    bool _3155;\n    if (_3148)\n    {\n        _3155 = _3125 > _2338_fa_shadow_split.y;\n    }\n    else\n    {\n        _3155 = _3148;\n    }\n    if (_3155)\n    {\n        ci = 2;\n    }\n    bool _3159 = _3110 > 3;\n    bool _3166;\n    if (_3159)\n    {\n        _3166 = _3125 > _2338_fa_shadow_split.z;\n    }\n    else\n    {\n        _3166 = _3159;\n    }\n    if (_3166)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3177 = min(_3110, 4);\n    float _3218;\n    for (int c = ci; c < _3177; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3197 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3197;\n            break;\n        }\n        if (_3197 < 0.0f)\n        {\n            continue;\n        }\n        s = _3197;\n        ci = c;\n        if (_2338_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3218 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3218 = _2338_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3237 = _2338_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3218, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_3125 - (fa_shadow_split_at(param_7) - _3237)) / _3237, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3269;\n        if ((ci + 1) < _3110)\n        {\n            _3269 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3269 = 1.0f;\n        }\n        s = lerp(s, _3269, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _3377 = _676_fa_ct_b.y > 0.5f;\n    bool _3383;\n    if (_3377)\n    {\n        _3383 = _676_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3383 = _3377;\n    }\n    if (_3383)\n    {\n        float _3397 = dot(_676_fa_ct_fwd.xyz, fa_world_pos) + _676_fa_ct_fwd.w;\n        float4 _3405 = float4(fa_world_pos, 1.0f);\n        float _3411 = dot(_676_fa_ct_vpw, _3405);\n        if (_3411 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3430 = float2(dot(_676_fa_ct_vpx, _3405), dot(_676_fa_ct_vpy, _3405)) / _3411.xx;\n            float _3435 = (_3430.x * 0.5f) + 0.5f;\n            float _3439;\n            if (_676_fa_ct_a.y > 0.5f)\n            {\n                _3439 = (_3430.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3439 = 0.5f - (_3430.y * 0.5f);\n            }\n            bool _3455 = _3435 >= 0.0f;\n            bool _3461;\n            if (_3455)\n            {\n                _3461 = _3435 < 1.0f;\n            }\n            else\n            {\n                _3461 = _3455;\n            }\n            bool _3467;\n            if (_3461)\n            {\n                _3467 = _3439 >= 0.0f;\n            }\n            else\n            {\n                _3467 = _3461;\n            }\n            bool _3473;\n            if (_3467)\n            {\n                _3473 = _3439 < 1.0f;\n            }\n            else\n            {\n                _3473 = _3467;\n            }\n            if (_3473)\n            {\n                float4 _3498 = fa_screen_tex.Load(int3(clamp(int2(float2(_3435, _3439) * _676_fa_ct_a.zw), int2(0, 0), int2(_676_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3501 = _3498.w > 0.5f;\n                bool _3517;\n                if (_3501)\n                {\n                    _3517 = abs(_3397 - _3498.x) <= (((0.00200000009499490261077880859375f * _3397) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3517 = _3501;\n                }\n                if (_3517)\n                {\n                    rt_hit = true;\n                    rt_vis = _3498.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3524 = !rt_hit;\n    bool _3531;\n    if (!_3524)\n    {\n        _3531 = _676_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3531 = _3524;\n    }\n    if (_3531)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3547;\n        if (_676_fa_ct_b.z > 0.5f)\n        {\n            _3547 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3547 = rt_vis;\n        }\n        return _3547;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _3570 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _3573 = _3570.w > 0.5f;\n    bool _3583;\n    if (_3573)\n    {\n        _3583 = abs(d - _3570.x) <= tol;\n    }\n    else\n    {\n        _3583 = _3573;\n    }\n    if (_3583)\n    {\n        best = min(best, mod(floor(_3570.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2790 = _676_fa_pbr.z < 0.5f;\n    bool _2797;\n    if (!_2790)\n    {\n        _2797 = _2338_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2797 = _2790;\n    }\n    if (_2797)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2338_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2810 = fa_light_texel(param);\n    float _2811 = _2810.x;\n    if (_2811 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2820 = int(_2811 + 0.5f);\n    int param_1 = _2820;\n    float4 _2824 = fa_light_texel(param_1);\n    int param_2 = _2820 + 1;\n    float4 _2829 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2832 = _2824.y;\n    if (_2832 > 0.0f)\n    {\n        float _2849 = 1.0f - smoothstep(0.75f * _2832, _2832, length(world - _2338_fa_shadow_eye.xyz));\n        fade = _2849;\n        if (_2849 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2824.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2873 = (_2820 + 2) + (face * 6);\n    int param_4 = _2873;\n    int param_5 = _2873 + 1;\n    int param_6 = _2873 + 3;\n    float4 _2887 = fa_light_texel(param_6);\n    int param_7 = _2873 + 4;\n    float4 _2892 = fa_light_texel(param_7);\n    int param_8 = _2873 + 5;\n    float4 _2897 = fa_light_texel(param_8);\n    float _2909 = _2897.x * max(dot(_2887, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2914 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2937 = clamp(dot(n, _2887.xyz), -1.0f, 1.0f);\n    float _2956 = min(sqrt(1.0f - (_2937 * _2937)) / max(abs(dot(n, world - lpos)) / max(dot(_2887, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _2959 = _2829.y;\n    float _2961;\n    if (_2959 > 0.0f)\n    {\n        _2961 = _2959;\n    }\n    else\n    {\n        _2961 = 1.5f * _2909;\n    }\n    float4 _2981 = float4(world + (n * (_2961 * sqrt(1.0f - (_2914 * _2914)))), 1.0f);\n    float _2985 = dot(_2887, _2981);\n    float _2988 = _2897.y;\n    if (_2985 < _2988)\n    {\n        return 1.0f;\n    }\n    float2 _3003 = float2(dot(fa_light_texel(param_4), _2981), dot(fa_light_texel(param_5), _2981)) / _2985.xx;\n    float _3005 = _3003.x;\n    bool _3008 = _3005 < _2892.x;\n    bool _3017;\n    if (!_3008)\n    {\n        _3017 = _3005 > _2892.z;\n    }\n    else\n    {\n        _3017 = _3008;\n    }\n    bool _3026;\n    if (!_3017)\n    {\n        _3026 = _3003.y < _2892.y;\n    }\n    else\n    {\n        _3026 = _3017;\n    }\n    bool _3035;\n    if (!_3026)\n    {\n        _3035 = _3003.y > _2892.w;\n    }\n    else\n    {\n        _3035 = _3026;\n    }\n    if (_3035)\n    {\n        return 1.0f;\n    }\n    float _3041 = _2829.x;\n    float _3043;\n    if (_3041 > 0.0f)\n    {\n        _3043 = _3041;\n    }\n    else\n    {\n        _3043 = 1.5f * _2909;\n    }\n    float2 param_9 = _3003;\n    float4 param_10 = _2892;\n    float param_11 = _2985 - (_3043 * (1.0f + (0.5f * _2956)));\n    float param_12 = _2909;\n    float param_13 = 1.0f;\n    float param_14 = _2897.z * 0.25f;\n    float param_15 = (_2909 * min(_2956, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _2988, _2897.z);\n    int param_17 = int(_2824.z + 0.5f);\n    float param_18 = _2824.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _3603 = _676_fa_ct_b.w > 0.5f;\n    bool _3609;\n    if (_3603)\n    {\n        _3609 = _676_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3609 = _3603;\n    }\n    bool _3615;\n    if (_3609)\n    {\n        _3615 = _2338_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3615 = _3609;\n    }\n    if (_3615)\n    {\n        int param = (int(_2338_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3627 = fa_light_texel(param);\n        float _3628 = _3627.z;\n        if (_3628 > 0.5f)\n        {\n            traced = true;\n            float _3641 = dot(_676_fa_ct_fwd.xyz, world) + _676_fa_ct_fwd.w;\n            float _3647 = ((0.00200000009499490261077880859375f * _3641) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _3653 = float4(world, 1.0f);\n            float _3658 = dot(_676_fa_ct_vpw, _3653);\n            if (_3658 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3675 = float2(dot(_676_fa_ct_vpx, _3653), dot(_676_fa_ct_vpy, _3653)) / _3658.xx;\n                float _3680 = (_3675.x * 0.5f) + 0.5f;\n                float _3684;\n                if (_676_fa_ct_a.y > 0.5f)\n                {\n                    _3684 = (_3675.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3684 = 0.5f - (_3675.y * 0.5f);\n                }\n                bool _3700 = _3680 >= 0.0f;\n                bool _3706;\n                if (_3700)\n                {\n                    _3706 = _3680 < 1.0f;\n                }\n                else\n                {\n                    _3706 = _3700;\n                }\n                bool _3712;\n                if (_3706)\n                {\n                    _3712 = _3684 >= 0.0f;\n                }\n                else\n                {\n                    _3712 = _3706;\n                }\n                bool _3718;\n                if (_3712)\n                {\n                    _3718 = _3684 < 1.0f;\n                }\n                else\n                {\n                    _3718 = _3712;\n                }\n                if (_3718)\n                {\n                    int2 _3725 = int2(_676_fa_ct_a.zw);\n                    int2 _3736 = clamp(int2(float2(_3680, _3684) * _676_fa_ct_a.zw), int2(0, 0), _3725 - int2(1, 1));\n                    float _3740;\n                    if (_3628 < 1.5f)\n                    {\n                        _3740 = 1.0f;\n                    }\n                    else\n                    {\n                        _3740 = (_3628 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3755 = fa_screen_tex.Load(int3(_3736, 0));\n                    bool _3758 = _3755.w > 0.5f;\n                    bool _3768;\n                    if (_3758)\n                    {\n                        _3768 = abs(_3641 - _3755.x) <= _3647;\n                    }\n                    else\n                    {\n                        _3768 = _3758;\n                    }\n                    if (_3768)\n                    {\n                        best = mod(floor(_3755.z / _3740), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3736 + int2(-1, -1);\n                        int2 param_2 = _3725;\n                        float param_3 = _3641;\n                        float param_4 = _3647;\n                        float param_5 = _3740;\n                        float param_6 = best;\n                        float _3794 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3794;\n                        int2 param_7 = _3736 + int2(0, -1);\n                        int2 param_8 = _3725;\n                        float param_9 = _3641;\n                        float param_10 = _3647;\n                        float param_11 = _3740;\n                        float param_12 = _3794;\n                        float _3809 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3809;\n                        int2 param_13 = _3736 + int2(1, -1);\n                        int2 param_14 = _3725;\n                        float param_15 = _3641;\n                        float param_16 = _3647;\n                        float param_17 = _3740;\n                        float param_18 = _3809;\n                        float _3824 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3824;\n                        int2 param_19 = _3736 + int2(-1, 0);\n                        int2 param_20 = _3725;\n                        float param_21 = _3641;\n                        float param_22 = _3647;\n                        float param_23 = _3740;\n                        float param_24 = _3824;\n                        float _3839 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3839;\n                        int2 param_25 = _3736 + int2(1, 0);\n                        int2 param_26 = _3725;\n                        float param_27 = _3641;\n                        float param_28 = _3647;\n                        float param_29 = _3740;\n                        float param_30 = _3839;\n                        float _3854 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3854;\n                        int2 param_31 = _3736 + int2(-1, 1);\n                        int2 param_32 = _3725;\n                        float param_33 = _3641;\n                        float param_34 = _3647;\n                        float param_35 = _3740;\n                        float param_36 = _3854;\n                        float _3869 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3869;\n                        int2 param_37 = _3736 + int2(0, 1);\n                        int2 param_38 = _3725;\n                        float param_39 = _3641;\n                        float param_40 = _3647;\n                        float param_41 = _3740;\n                        float param_42 = _3869;\n                        float _3884 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3884;\n                        int2 param_43 = _3736 + int2(1, 1);\n                        int2 param_44 = _3725;\n                        float param_45 = _3641;\n                        float param_46 = _3647;\n                        float param_47 = _3740;\n                        float param_48 = _3884;\n                        float _3899 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3899;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _3902 = !traced;\n    bool _3909;\n    if (!_3902)\n    {\n        _3909 = _676_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3909 = _3902;\n    }\n    if (_3909)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6061 = _676_fa_ct_a.x < 0.5f;\n    bool _6068;\n    if (!_6061)\n    {\n        _6068 = _2338_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6068 = _6061;\n    }\n    if (_6068)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2338_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6081 = fa_light_texel(param);\n    float _6082 = _6081.y;\n    float len = _6082;\n    if (_6082 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6094 = length(world - _676_fa_camera_pos.xyz);\n    float _6103 = 1.0f - smoothstep(0.5f * _676_fa_ct_b.x, _676_fa_ct_b.x, _6094);\n    if (_6103 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6109 = len;\n    float _6112 = min(_6109, 0.89999997615814208984375f * dist);\n    len = _6112;\n    float _6117 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6094);\n    float _6122 = _6117 + (0.5f * _6112);\n    float3 _6128 = world + (gn * _6117);\n    float _6130 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6191;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6145 = (float(k) + _6130) * 0.083333335816860198974609375f;\n        float3 _6153 = _6128 + (l * (_6145 * len));\n        float4 _6159 = float4(_6153, 1.0f);\n        float _6164 = dot(_676_fa_ct_vpw, _6159);\n        if (_6164 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6182 = float2(dot(_676_fa_ct_vpx, _6159), dot(_676_fa_ct_vpy, _6159)) / _6164.xx;\n        float _6186 = _6182.x * 0.5f;\n        float _6187 = _6186 + 0.5f;\n        if (_676_fa_ct_a.y > 0.5f)\n        {\n            _6191 = (_6182.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6191 = 0.5f - (_6182.y * 0.5f);\n        }\n        bool _6207 = _6187 < 0.0f;\n        bool _6214;\n        if (!_6207)\n        {\n            _6214 = _6187 >= 1.0f;\n        }\n        else\n        {\n            _6214 = _6207;\n        }\n        bool _6221;\n        if (!_6214)\n        {\n            _6221 = _6191 < 0.0f;\n        }\n        else\n        {\n            _6221 = _6214;\n        }\n        bool _6228;\n        if (!_6221)\n        {\n            _6228 = _6191 >= 1.0f;\n        }\n        else\n        {\n            _6228 = _6221;\n        }\n        if (_6228)\n        {\n            break;\n        }\n        float4 _6252 = fa_screen_tex.Load(int3(clamp(int2(float2(_6187, _6191) * _676_fa_ct_a.zw), int2(0, 0), int2(_676_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6252.w < 0.5f)\n        {\n            continue;\n        }\n        float _6270 = (dot(_676_fa_ct_fwd.xyz, _6153) + _676_fa_ct_fwd.w) - _6252.x;\n        if ((_6270 > _6117) && (_6270 < _6122))\n        {\n            occ = max(occ, (1.0f - (_6145 * _6145)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6187, 0.5f - _6186), min(_6191, 1.0f - _6191))));\n        }\n    }\n    return 1.0f - (occ * _6103);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _6932 = fa_baked_keep(param);\n    if (_6932 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _10617 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _10617;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6958 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _10619 = _6958.color;\n    float _10620 = _6958.attenuation;\n    float _10621 = _6958.shadow;\n    bool _6961 = _6958.type == 0;\n    if (_6961 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6958.direction;\n        float _6972 = fa_shadow_factor(param_5, param_6);\n        _10621 = _6972;\n        _10619 *= _6972;\n    }\n    else\n    {\n        bool _6983 = _6958.type != 0;\n        bool _6989;\n        if (_6983)\n        {\n            _6989 = _10620 > 0.0f;\n        }\n        else\n        {\n            _6989 = _6983;\n        }\n        if (_6989)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6958.direction;\n            float _7008 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10621 = _7008;\n            _10619 *= _7008;\n        }\n    }\n    bool _7018 = _676_fa_ct_a.x > 0.5f;\n    bool _7024;\n    if (_7018)\n    {\n        _7024 = _10620 > 0.0f;\n    }\n    else\n    {\n        _7024 = _7018;\n    }\n    if (_7024)\n    {\n        float _7031;\n        if (_6961)\n        {\n            _7031 = 1000000000.0f;\n        }\n        else\n        {\n            _7031 = _6958._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6958.direction;\n        float param_18 = _7031;\n        float _7049 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10621 *= _7049;\n        _10619 *= _7049;\n    }\n    float _7062 = _10620;\n    float _7063 = _7062 * _6932;\n    _10620 = _7063;\n    float3 _7067 = _10619;\n    float3 _7068 = _7067 * _6932;\n    _10619 = _7068;\n    LightSample _10636 = { _6958.direction, _7068, _7063, _10621, _6958._distance, _6958.type };\n    return _10636;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _7102 = v - (n * dot(v, n));\n    float3 t = _7102;\n    float _7106 = dot(_7102, _7102);\n    float l2 = _7106;\n    if (_7106 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _7116;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _7116 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _7116 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _7116;\n        l2 = dot(_7116, _7116);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _7503;\n    if ((j == 0) || (j == 7))\n    {\n        _7503 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7513;\n        if ((j == 3) || (j == 4))\n        {\n            _7513 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7513 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7503 = _7513;\n    }\n    float _7534;\n    if ((j == 1) || (j == 2))\n    {\n        _7534 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7543;\n        if ((j == 5) || (j == 6))\n        {\n            _7543 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7543 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7534 = _7543;\n    }\n    return (pc + (ex * _7503)) + (ey * _7534);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _7151 = dot(a, a);\n    float _7155 = dot(b, b);\n    if ((_7151 < 1.0000000195414813782625560981111e-24f) || (_7155 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7169 = a * rsqrt(_7151);\n    float3 _7174 = b * rsqrt(_7155);\n    float _7178 = dot(_7169, _7174);\n    float _7181 = abs(_7178);\n    float g = (((((((((((0.0416471660137176513671875f * _7181) - 0.1924748718738555908203125f) * _7181) + 0.4179156124591827392578125f) * _7181) - 0.616057217121124267578125f) * _7181) + 0.777722418308258056640625f) * _7181) - 0.999542415142059326171875f) * _7181) + 1.570791721343994140625f;\n    if (_7178 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_7178 * _7178), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_7169, _7174) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _7238 = a.z > 0.0f;\n    bool _7242 = b.z > 0.0f;\n    if (_7238 && _7242)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7238 != _7242)\n        {\n            float3 _7277 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7277.z = 0.0f;\n            if (_7238)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7277;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7277;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _7277;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7277;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _7326 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7352 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7378 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7404 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _7326;\n    float3 param_1 = _7352;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7352;\n    float3 param_7 = _7378;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7378;\n    float3 param_13 = _7404;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7404;\n    float3 param_19 = _7326;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _7572 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _7590;\n    for (int k = 0; k < (2 * _7572); k++)\n    {\n        bool _7587 = k >= _7572;\n        if (_7587)\n        {\n            _7590 = k - _7572;\n        }\n        else\n        {\n            _7590 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7572 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7636 = 2 * _7590;\n            int param_4 = _7636 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7636 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7636 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _7673 = _7587.xxxx;\n        float4 param_16 = float4(_7673.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _7673.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _7673.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _7673.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7684 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7587)\n        {\n            float2 _10889 = sum;\n            _10889.y = _10889.y + _7684;\n            sum = _10889;\n        }\n        else\n        {\n            float2 _10892 = sum;\n            _10892.x = _10892.x + _7684;\n            sum = _10892;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7708 = fa_light_base(param);\n    int param_1 = _7708;\n    int param_2 = _7708 + 1;\n    int param_3 = _7708 + 2;\n    int param_4 = _7708 + 4;\n    float4 _7730 = fa_light_texel(param_4);\n    int param_5 = _7708 + 5;\n    float4 _7735 = fa_light_texel(param_5);\n    int param_6 = _7708 + 6;\n    float4 _7740 = fa_light_texel(param_6);\n    float _7741 = _7740.w;\n    float3 _7746 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7748 = _7741 < 1.5f;\n    bool _7755;\n    if (_7748)\n    {\n        _7755 = dot(normalize(fa_light_texel(param_3).xyz), _7746) >= 0.0f;\n    }\n    else\n    {\n        _7755 = _7748;\n    }\n    if (_7755)\n    {\n        return 0.0f.xxx;\n    }\n    bool _7764 = (_7741 > 0.5f) && _7748;\n    float _7768 = _7764 ? 1.0539000034332275390625f : 1.0f;\n    float3 _7771 = _7730.xyz;\n    float _7773 = _7730.w;\n    float3 _7779 = _7735.xyz;\n    float _7781 = _7735.w;\n    float3 up = _7779 * (_7781 * _7768);\n    float _7787;\n    if (_7764)\n    {\n        _7787 = (3.1415927410125732421875f * _7773) * _7773;\n    }\n    else\n    {\n        _7787 = (4.0f * _7773) * _7781;\n    }\n    if (_7741 > 1.5f)\n    {\n        float3 _7813 = cross(_7771, -_7746);\n        float3 perp = _7813;\n        float _7817 = dot(_7813, _7813);\n        float3 _7820;\n        if (_7817 > 1.0000000133514319600180897396058e-10f)\n        {\n            _7820 = perp * rsqrt(_7817);\n        }\n        else\n        {\n            _7820 = _7779;\n        }\n        perp = _7820;\n        up = _7820 * _7781;\n    }\n    float _7841 = max(_7787, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _7851 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _7851;\n    float3 param_10 = n;\n    float3 param_11 = _7746;\n    float3 param_12 = _7851;\n    float3 param_13 = n;\n    float3 param_14 = _7771 * (_7773 * _7768);\n    float3 param_15 = _7851;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _7882 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _7882;\n    float2 param_21 = _7882 + float2(64.0f, 0.0f);\n    float4 _7892 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7741;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _7904 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7904.x) + (((f0 * _7892.x) + ((f90.xxx - f0) * _7892.y)) * _7904.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_7746, _7746)) + _7841) / _7841) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5672 = 1.0f / alpha;\n    return ((2.0f + _5672) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _5672)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _5707 = max(dot(L.nc, l), 0.0f);\n    float _5713 = max(dot(L.nc, h), 0.0f);\n    float _5722 = ((_5713 * _5713) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _5722) * _5722)) * (0.5f / max(lerp((2.0f * _5707) * L.coat_ndv, _5707 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _5707)) * _5707;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _7941;\n    if (L.sheen_on)\n    {\n        _7941 = L.sheen_scale;\n    }\n    else\n    {\n        _7941 = 1.0f;\n    }\n    float3 result = base * (L.keep * _7941);\n    float3 _7954 = normalize(l + v);\n    int param = li;\n    float3 _7965 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _7974 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7954), 0.0f);\n        float param_3 = _7974;\n        float param_4 = ndv;\n        result += ((L.sheen * _7965) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _7974)) * _7974) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _7954;\n        float param_8 = max(dot(v, _7954), 0.0f);\n        result += (_7965 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5575 = tdh / at;\n    float _5579 = bdh / ab;\n    float _5591 = ((_5575 * _5575) + (_5579 * _5579)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _5591) * _5591);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _5775 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _5779 = max(_5775 * 0.25f, 1.0f);\n    float _5801 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5805 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _5801) * pow(sqrt(max(1.0f - (_5801 * _5801), 0.0f)), _5775)) * (_5775 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _5805) * pow(sqrt(max(1.0f - (_5805 * _5805), 0.0f)), _5779)) * (_5779 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5852 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _5865 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5931 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _5931) * _5931);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_5865 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5852);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _5865;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_5865 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5852, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _5852));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _4837 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _4840 = _4837.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_4840 * _4840, exp2((-9.27999973297119140625f) * ndv)) * _4840) + _4837.y)) + _4837.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _4268 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4275 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4282 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4288 = dot(bx.xyz, d);\n    float _4292 = dot(by.xyz, d);\n    float _4296 = dot(bz.xyz, d);\n    float _4302;\n    if (_4288 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4302 = (1.0f - _4268) / _4288;\n    }\n    else\n    {\n        float _4316;\n        if (_4288 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4316 = ((-1.0f) - _4268) / _4288;\n        }\n        else\n        {\n            _4316 = 1000000015047466219876688855040.0f;\n        }\n        _4302 = _4316;\n    }\n    float tx = _4302;\n    float _4333;\n    if (_4292 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4333 = (1.0f - _4275) / _4292;\n    }\n    else\n    {\n        float _4346;\n        if (_4292 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4346 = ((-1.0f) - _4275) / _4292;\n        }\n        else\n        {\n            _4346 = 1000000015047466219876688855040.0f;\n        }\n        _4333 = _4346;\n    }\n    float ty = _4333;\n    float _4362;\n    if (_4296 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4362 = (1.0f - _4282) / _4296;\n    }\n    else\n    {\n        float _4375;\n        if (_4296 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4375 = ((-1.0f) - _4282) / _4296;\n        }\n        else\n        {\n            _4375 = 1000000015047466219876688855040.0f;\n        }\n        _4362 = _4375;\n    }\n    float _4387 = tx;\n    float _4390 = (_4387 > 0.0f) ? _4387 : 1000000015047466219876688855040.0f;\n    tx = _4390;\n    float _4391 = ty;\n    float _4394 = (_4391 > 0.0f) ? _4391 : 1000000015047466219876688855040.0f;\n    ty = _4394;\n    float _4404 = min(_4390, min(_4394, (_4362 > 0.0f) ? _4362 : 1000000015047466219876688855040.0f));\n    if (_4404 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _4420 = (fa_world_pos + (d * _4404)) - posw.xyz;\n    float3 _4425;\n    if (dot(_4420, _4420) > 1.0000000133514319600180897396058e-10f)\n    {\n        _4425 = normalize(_4420);\n    }\n    else\n    {\n        _4425 = d;\n    }\n    return _4425;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _4100;\n    if (lv == 0)\n    {\n        _4100 = 0.0f;\n    }\n    else\n    {\n        _4100 = res + 2.0f;\n    }\n    float _4110;\n    if (lv == 0)\n    {\n        _4110 = 0.0f;\n    }\n    else\n    {\n        _4110 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_4100, _4110)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _4156;\n    if (res > 64.5f)\n    {\n        _4156 = 5.0f;\n    }\n    else\n    {\n        _4156 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4171 = clamp(rough, 0.0f, 1.0f) * (_4156 - 1.0f);\n    int _4178 = int(min(floor(_4171), _4156 - 2.0f));\n    float _4183 = _4171 - float(_4178);\n    float3 param = d;\n    float2 _4187 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4178;\n    float2 param_4 = _4187;\n    float3 _4197 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4183 < 0.00200000009499490261077880859375f)\n    {\n        return _4197;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4178 + 1;\n    float2 param_8 = _4187;\n    return lerp(_4197, fa_probe_level(param_5, param_6, param_7, param_8), _4183.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _4451 = (1.0f - _676_fa_rpa_tile.w) - _676_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _4455 = _4451 > 0.0005000000237487256526947021484375f;\n    bool _4462;\n    if (_4455)\n    {\n        _4462 = _676_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _4462 = _4455;\n    }\n    if (_4462)\n    {\n        float _4468 = rough * rough;\n        float _4499 = 0.60000002384185791015625f * _4468;\n        outc = lerp(lerp(_676_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_676_fa_env_horizon.xyz, _676_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _4468)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _4499, 0.0500000007450580596923828125f + _4499, d.y).xxx), ((_676_fa_env_sky.xyz + _676_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_4468 * 0.60000002384185791015625f).xxx) * _4451;\n    }\n    float4 _4563;\n    float4 _4584;\n    float4 _4598;\n    float4 _4612;\n    float4 _4626;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _676_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _4451;\n        bool _4553;\n        if (_4455)\n        {\n            _4553 = _676_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _4553 = _4455;\n        }\n        bool run = _4553;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4563 = _676_fa_rpa_tile;\n            }\n            else\n            {\n                _4563 = _676_fa_rpb_tile;\n            }\n            origin = _4563.xy;\n            res = _4563.z;\n            wgt = _4563.w;\n            run = _4563.w > 0.0f;\n            if (t == 1)\n            {\n                _4584 = _676_fa_rpa_pos;\n            }\n            else\n            {\n                _4584 = _676_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4598 = _676_fa_rpa_bx;\n            }\n            else\n            {\n                _4598 = _676_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4612 = _676_fa_rpa_by;\n            }\n            else\n            {\n                _4612 = _676_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4626 = _676_fa_rpa_bz;\n            }\n            else\n            {\n                _4626 = _676_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4584;\n                float4 param_2 = _4598;\n                float4 param_3 = _4612;\n                float4 param_4 = _4626;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _5395 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5395, _5395) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_5395), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _5423;\n            if (L.aniso >= 0.0f)\n            {\n                _5423 = L.b;\n            }\n            else\n            {\n                _5423 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_5423, v), _5423), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _5454 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5454.x) + (L.f90.xxx * _5454.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5524 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _5524.x) + _5524.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_676_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_676_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _6374 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _6378 = fa_xm_origin(param_1);\n    float2 _6384 = (uv * _6374) - 0.5f.xx;\n    float2 _6387 = frac(_6384);\n    float2 _6390 = floor(_6384);\n    float2 param_2 = _6374;\n    float2 param_3 = _6378;\n    float2 param_4 = _6390;\n    float2 param_5 = _6374;\n    float2 param_6 = _6378;\n    float2 param_7 = _6390 + float2(1.0f, 0.0f);\n    float2 param_8 = _6374;\n    float2 param_9 = _6378;\n    float2 param_10 = _6390 + float2(0.0f, 1.0f);\n    float2 param_11 = _6374;\n    float2 param_12 = _6378;\n    float2 param_13 = _6390 + 1.0f.xx;\n    float3 _6432 = _6387.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6432), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6432), _6387.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _6451 = max(_676_fa_tr_b.w - 1.0f, 0.0f);\n    float _6455 = clamp(lod, 0.0f, _6451);\n    int _6459 = int(floor(_6455));\n    int param = _6459;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _6469 = float(_6459);\n    float _6470 = _6455 - _6469;\n    bool _6472 = _6470 > 0.001000000047497451305389404296875f;\n    bool _6479;\n    if (_6472)\n    {\n        _6479 = _6469 < _6451;\n    }\n    else\n    {\n        _6479 = _6472;\n    }\n    if (_6479)\n    {\n        int param_2 = _6459 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _6470.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6505 = fa_env_brdf(param, param_1);\n    float3 _6529 = ((1.0f.xxx - clamp((f0 * _6505.x) + (f90.xxx * _6505.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _6529;\n    float _6535 = max(s.thickness, 0.0f);\n    bool _6540 = _6535 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _6540)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _6535);\n    }\n    bool _6565 = _676_fa_tr_a.w > 1.5f;\n    bool _6571;\n    if (_6565)\n    {\n        _6571 = _676_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _6571 = _6565;\n    }\n    bool _6578;\n    if (!_6571)\n    {\n        _6578 = _676_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _6578 = _6571;\n    }\n    if (_6578)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _6593 = float4(fa_world_pos, 1.0f);\n    float _6598 = dot(_676_fa_ct_vpw, _6593);\n    float2 uv0 = 0.5f.xx;\n    if (_6598 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _6616 = float2(dot(_676_fa_ct_vpx, _6593), dot(_676_fa_ct_vpy, _6593)) / _6598.xx;\n        float _6624;\n        if (_676_fa_ct_a.y > 0.5f)\n        {\n            _6624 = (_6616.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6624 = 0.5f - (_6616.y * 0.5f);\n        }\n        uv0 = float2((_6616.x * 0.5f) + 0.5f, _6624);\n    }\n    if (_676_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _6645 = fa_xm_size(param_2);\n        float2 _6653 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _6645);\n        if (fa_screen_tex.Load(int3(int2(_6653), 0)).w > 0.5f)\n        {\n            int _6673 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6696 = abs(dx) > _6673;\n                    bool _6704;\n                    if (!_6696)\n                    {\n                        _6704 = abs(dy) > _6673;\n                    }\n                    else\n                    {\n                        _6704 = _6696;\n                    }\n                    if (_6704)\n                    {\n                        continue;\n                    }\n                    float4 _6725 = fa_screen_tex.Load(int3(int2(clamp(_6653 + float2(float(dx), float(dy)), 0.0f.xx, _6645 - 1.0f.xx)), 0));\n                    if (_6725.w > 0.5f)\n                    {\n                        acc += _6725.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _6529 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_6540)\n    {\n        float4 _6773 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _6535), 1.0f);\n        float _6778 = dot(_676_fa_ct_vpw, _6773);\n        uv = 0.5f.xx;\n        if (_6778 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _6795 = float2(dot(_676_fa_ct_vpx, _6773), dot(_676_fa_ct_vpy, _6773)) / _6778.xx;\n            float _6803;\n            if (_676_fa_ct_a.y > 0.5f)\n            {\n                _6803 = (_6795.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _6803 = 0.5f - (_6795.y * 0.5f);\n            }\n            uv = float2((_6795.x * 0.5f) + 0.5f, _6803);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_676_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2338_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3297 = int(_2338_fa_shadow_cfg.x + 0.5f);\n    float _3307 = dot(world - _2338_fa_shadow_eye.xyz, _2338_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3312 = _3297 > 0;\n    bool _3321;\n    if (_3312)\n    {\n        int param = _3297 - 1;\n        _3321 = _3307 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3321 = _3312;\n    }\n    if (_3321)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3327 = _3297 > 1;\n        bool _3334;\n        if (_3327)\n        {\n            _3334 = _3307 > _2338_fa_shadow_split.x;\n        }\n        else\n        {\n            _3334 = _3327;\n        }\n        if (_3334)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3340 = _3297 > 2;\n        bool _3347;\n        if (_3340)\n        {\n            _3347 = _3307 > _2338_fa_shadow_split.y;\n        }\n        else\n        {\n            _3347 = _3340;\n        }\n        if (_3347)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3353 = _3297 > 3;\n        bool _3360;\n        if (_3353)\n        {\n            _3360 = _3307 > _2338_fa_shadow_split.z;\n        }\n        else\n        {\n            _3360 = _3353;\n        }\n        if (_3360)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8112 = int2(frag) & int2(3, 3);\n    int _8115 = _8112.x;\n    int _8118 = _8112.y;\n    int _8119 = _8118 & 1;\n    int _8132 = _8118 >> 1;\n    return (float((4 * ((2 * ((_8115 & 1) ^ _8119)) + _8119)) + ((2 * ((_8115 >> 1) ^ _8132)) + _8132)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8155 = _676_fa_retro.z > 0.5f;\n    if (_8155)\n    {\n        float3 param = c;\n        float3 _8160 = fa_linear_to_srgb(param);\n        c = _8160;\n    }\n    float _8165 = exp2(_676_fa_retro.x) - 1.0f;\n    float _8170;\n    if (_676_fa_retro.y > 0.5f)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _8170 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8170 = 0.5f;\n    }\n    c = floor((c * _8165) + _8170.xxx) / _8165.xxx;\n    if (_8155)\n    {\n        float3 param_2 = c;\n        float3 _8196 = fa_srgb_to_linear(param_2);\n        c = _8196;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    fa_inst_load();\n    float3 _10140 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10140 = -_10140;\n    }\n    float2 param = fa_uv;\n    float2 _9408 = fa_retro_uv(param);\n    float3 _9418 = normalize(_676_fa_camera_pos.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _10153 = { fa_world_pos, _10140, fa_world_tangent, _9408, fa_vertex_color, _9418, gl_FrontFacing };\n    SurfaceInput param_2 = _10153;\n    Surface _9426 = fa_standard_surface(param_2);\n    float3 _10171 = _9426.albedo;\n    float _10172 = _9426.alpha;\n    float3 _10173 = _9426.normal;\n    float _10174 = _9426.metallic;\n    float _10175 = _9426.roughness;\n    float _10176 = _9426.occlusion;\n    float3 _10177 = _9426.emission;\n    float _10178 = _9426.clearcoat;\n    float _10179 = _9426.clearcoat_roughness;\n    float3 _10180 = _9426.sheen_color;\n    float _10181 = _9426.sheen_roughness;\n    float _10182 = _9426.anisotropy;\n    float _10183 = _9426.anisotropy_rotation;\n    float _10184 = _9426.specular;\n    float _10185 = _9426.ior;\n    float3 _10186 = _9426.specular_color;\n    float _10187 = _9426.transmission;\n    float _10188 = _9426.thickness;\n    float3 _10189 = _9426.attenuation_color;\n    float _10190 = _9426.attenuation_distance;\n    float _10191 = _9426.hair;\n    float _10192 = _9426.hair_shift;\n    float _10193 = _9426.hair_secondary_shift;\n    float3 _10194 = _9426.hair_secondary_color;\n    float _10195 = _9426.hair_wrap;\n    float2 _10196 = _9426.hair_flow;\n    SurfaceInput _10161 = { fa_world_pos, _10140, fa_world_tangent, _9408, fa_vertex_color, _9418, gl_FrontFacing };\n    SurfaceInput param_3 = _10161;\n    Surface param_4 = _9426;\n    surface(param_3, param_4);\n    _10171 = param_4.albedo;\n    _10172 = param_4.alpha;\n    _10173 = param_4.normal;\n    _10174 = param_4.metallic;\n    _10175 = param_4.roughness;\n    _10176 = param_4.occlusion;\n    _10177 = param_4.emission;\n    _10178 = param_4.clearcoat;\n    _10179 = param_4.clearcoat_roughness;\n    _10180 = param_4.sheen_color;\n    _10181 = param_4.sheen_roughness;\n    _10182 = param_4.anisotropy;\n    _10183 = param_4.anisotropy_rotation;\n    _10184 = param_4.specular;\n    _10185 = param_4.ior;\n    _10186 = param_4.specular_color;\n    _10187 = param_4.transmission;\n    _10188 = param_4.thickness;\n    _10189 = param_4.attenuation_color;\n    _10190 = param_4.attenuation_distance;\n    _10191 = param_4.hair;\n    _10192 = param_4.hair_shift;\n    _10193 = param_4.hair_secondary_shift;\n    _10194 = param_4.hair_secondary_color;\n    _10195 = param_4.hair_wrap;\n    _10196 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _10140;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10171 = param_7;\n    _10173 = param_8;\n    if (_676_fa_emissive.w < 0.5f)\n    {\n        Surface _10302 = { _10171, _10172, _10173, _10174, _10175, _10176, _10177, _10178, _10179, _10180, _10181, _10182, _10183, _10184, _10185, _10186, _10187, _10188, _10189, _10190, _10191, _10192, _10193, _10194, _10195, _10196 };\n        Surface param_9 = _10302;\n        fa_apply_weather(param_9);\n        _10171 = param_9.albedo;\n        _10172 = param_9.alpha;\n        _10173 = param_9.normal;\n        _10174 = param_9.metallic;\n        _10175 = param_9.roughness;\n        _10176 = param_9.occlusion;\n        _10177 = param_9.emission;\n        _10178 = param_9.clearcoat;\n        _10179 = param_9.clearcoat_roughness;\n        _10180 = param_9.sheen_color;\n        _10181 = param_9.sheen_roughness;\n        _10182 = param_9.anisotropy;\n        _10183 = param_9.anisotropy_rotation;\n        _10184 = param_9.specular;\n        _10185 = param_9.ior;\n        _10186 = param_9.specular_color;\n        _10187 = param_9.transmission;\n        _10188 = param_9.thickness;\n        _10189 = param_9.attenuation_color;\n        _10190 = param_9.attenuation_distance;\n        _10191 = param_9.hair;\n        _10192 = param_9.hair_shift;\n        _10193 = param_9.hair_secondary_shift;\n        _10194 = param_9.hair_secondary_color;\n        _10195 = param_9.hair_wrap;\n        _10196 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_676_fa_emissive.w > 0.5f)\n    {\n        result = _10171;\n    }\n    else\n    {\n        float3 _9475 = normalize(_10173);\n        float _9482 = clamp(_10174, 0.0f, 1.0f);\n        float _9486 = clamp(_10175, 0.0500000007450580596923828125f, 1.0f);\n        float _9490 = _9486 * _9486;\n        float _9494 = _9490 * _9490;\n        float _9499 = max(dot(_9475, _9418), 9.9999997473787516355514526367188e-05f);\n        float _9505 = 1.0f - _9482;\n        float _9506 = clamp(_10187, 0.0f, 1.0f) * _9505;\n        float3 _9515 = (_10171 * _9505) * (1.0f - _9506);\n        float3 _9522 = lerp(0.039999999105930328369140625f.xxx, _10171, _9482.xxx);\n        float3 f0 = _9522;\n        SurfaceInput _10169 = { fa_world_pos, _10140, fa_world_tangent, _9408, fa_vertex_color, _9418, gl_FrontFacing };\n        SurfaceInput param_10 = _10169;\n        Surface _10355 = { _10171, _10172, _10173, _10174, _10175, _10176, _10177, _10178, _10179, _10180, _10181, _10182, _10183, _10184, _10185, _10186, _10187, _10188, _10189, _10190, _10191, _10192, _10193, _10194, _10195, _10196 };\n        Surface param_11 = _10355;\n        float3 param_12 = _9475;\n        float3 param_13 = _9418;\n        float param_14 = _9482;\n        float param_15 = _9486;\n        float3 param_16 = _9522;\n        FaLayers _9538 = fa_layers_setup(param_10, param_11, param_12, param_13, param_14, param_15, param_16);\n        f0 = param_16;\n        float3 param_17 = _9475;\n        float3 lit = (fa_indirect_diffuse(param_17) * _9515) * _10176;\n        if (_9538.on)\n        {\n            lit *= _9538.base_scale;\n        }\n        int _9560 = fa_cl_ndir + fa_cl_local;\n        float _9625;\n        for (int ln = 0; ln < _9560; ln++)\n        {\n            int param_18 = ln;\n            int _9573 = fa_cl_light(param_18);\n            int param_19 = _9573;\n            if (fa_baked_keep(param_19) <= 0.0f)\n            {\n                continue;\n            }\n            int param_20 = _9573;\n            float3 param_21 = fa_world_pos;\n            float3 param_22 = _10140;\n            LightSample _9589 = fa_light_shadowed(param_20, param_21, param_22);\n            float _9597 = max(dot(_9475, _9589.direction), 0.0f);\n            float _9603 = _9589.attenuation * _9589.shadow;\n            float3 _9608 = normalize(_9589.direction + _9418);\n            float _9613 = max(dot(_9475, _9608), 0.0f);\n            float _9618 = max(dot(_9418, _9608), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_9538.on)\n                {\n                    _9625 = _9538.f90;\n                }\n                else\n                {\n                    _9625 = 1.0f;\n                }\n                int param_23 = _9573;\n                float3 param_24 = fa_world_pos;\n                float3 param_25 = _9475;\n                float3 param_26 = _9418;\n                float3 param_27 = _9515;\n                float3 param_28 = f0;\n                float param_29 = _9625;\n                float param_30 = _9486;\n                float param_31 = _9499;\n                float param_32 = _9603;\n                float3 area = fa_area_shade(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31, param_32);\n                if (_9538.on)\n                {\n                    FaLayers param_33 = _9538;\n                    float3 param_34 = area;\n                    int param_35 = _9573;\n                    float3 param_36 = _9475;\n                    float3 param_37 = _9418;\n                    float3 param_38 = _9589.direction;\n                    float param_39 = _9499;\n                    float param_40 = _9603;\n                    area = fa_area_layers(param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9538.on)\n                {\n                    FaLayers param_41 = _9538;\n                    float3 param_42 = _9515;\n                    float3 param_43 = f0;\n                    float3 param_44 = _9475;\n                    float3 param_45 = _9418;\n                    float3 param_46 = _9589.direction;\n                    float3 param_47 = _9608;\n                    float param_48 = _9597;\n                    float param_49 = _9499;\n                    float param_50 = _9613;\n                    float param_51 = _9618;\n                    float param_52 = _9490;\n                    float param_53 = _9494;\n                    int param_54 = _9573;\n                    lit += (fa_layers_light(param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53) * ((fa_light_rgb(param_54) * fa_light_tint) * _9603));\n                }\n                else\n                {\n                    float _9727 = ((_9613 * _9613) * (_9494 - 1.0f)) + 1.0f;\n                    int param_55 = _9573;\n                    lit += (((_9515 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _9618, 5.0f))) * (((_9494 / ((3.1415927410125732421875f * _9727) * _9727)) * (0.5f / max(lerp((2.0f * _9597) * _9499, _9597 + _9499, _9490), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _9597))) * (fa_light_rgb(param_55) * fa_light_tint)) * (_9597 * _9603));\n                }\n            }\n        }\n        FaLayers param_56 = _9538;\n        float3 param_57 = _9475;\n        float3 param_58 = _9418;\n        float3 param_59 = f0;\n        float param_60 = _9486;\n        float param_61 = _10176;\n        lit += fa_layers_ibl(param_56, param_57, param_58, param_59, param_60, param_61);\n        if (_9506 > 0.0f)\n        {\n            float _9806;\n            if (_9538.on)\n            {\n                _9806 = _9538.f90;\n            }\n            else\n            {\n                _9806 = 1.0f;\n            }\n            float _9814;\n            if (_9538.on)\n            {\n                _9814 = _9538.base_scale;\n            }\n            else\n            {\n                _9814 = 1.0f;\n            }\n            Surface _10382 = { _10171, _10172, _10173, _10174, _10175, _10176, _10177, _10178, _10179, _10180, _10181, _10182, _10183, _10184, _10185, _10186, _10187, _10188, _10189, _10190, _10191, _10192, _10193, _10194, _10195, _10196 };\n            Surface param_62 = _10382;\n            float3 param_63 = _9475;\n            float3 param_64 = _9418;\n            float param_65 = _9486;\n            float3 param_66 = f0;\n            float param_67 = _9806;\n            float param_68 = _9814;\n            float param_69 = _9506;\n            float param_70 = fa_tr_blend;\n            float3 _9838 = fa_transmitted(param_62, param_63, param_64, param_65, param_66, param_67, param_68, param_69, param_70);\n            fa_tr_blend = param_70;\n            lit += _9838;\n        }\n        result = lit;\n    }\n    float3 _9845 = result;\n    float3 _9846 = _9845 + _10177;\n    result = _9846;\n    float3 param_71 = _9846;\n    float3 param_72 = fa_world_pos;\n    result = fa_shadow_debug(param_71, param_72);\n    bool _9855 = _676_fa_fog.w > 0.0f;\n    bool _9862;\n    if (!_9855)\n    {\n        _9862 = _676_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _9862 = _9855;\n    }\n    if (_9862)\n    {\n        float3 _9871 = fa_world_pos - _676_fa_camera_pos.xyz;\n        float _9877 = dot(_9871, _676_fa_fog_c.xyz);\n        bool _9881 = _676_fa_fog_c.w > 0.5f;\n        float _9882;\n        if (_9881)\n        {\n            _9882 = _9877;\n        }\n        else\n        {\n            _9882 = length(_9871);\n        }\n        float _9894 = _9882 - _676_fa_fog_b.x;\n        if (_9894 > 0.0f)\n        {\n            float _9903 = _676_fa_fog.w * _9894;\n            float tau = _9903 * _9903;\n            if (_676_fa_fog_b.y > 0.0f)\n            {\n                float _9919;\n                if (_9881)\n                {\n                    _9919 = fa_world_pos.y - (_676_fa_fog_c.y * _9877);\n                }\n                else\n                {\n                    _9919 = _676_fa_camera_pos.y;\n                }\n                float _9940 = lerp(_9919, fa_world_pos.y, clamp(_676_fa_fog_b.x / _9882, 0.0f, 1.0f));\n                float _9944 = fa_world_pos.y - _9940;\n                float _9949 = _9940 - _676_fa_fog_b.z;\n                float _9954 = fa_world_pos.y - _676_fa_fog_b.z;\n                bool _9957 = _9949 <= 0.0f;\n                bool _9958 = !_9957;\n                bool _9964;\n                if (_9958)\n                {\n                    _9964 = _676_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9964 = _9957;\n                }\n                float _9965;\n                if (_9964)\n                {\n                    _9965 = _676_fa_fog_b.y;\n                }\n                else\n                {\n                    _9965 = _676_fa_fog_b.y * exp(-min(_676_fa_fog_b.w * _9949, 80.0f));\n                }\n                bool _9992;\n                if (_9958)\n                {\n                    _9992 = _676_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9992 = _9957;\n                }\n                float _9993;\n                if (_9992)\n                {\n                    _9993 = _676_fa_fog_b.y * _9949;\n                }\n                else\n                {\n                    _9993 = (_676_fa_fog_b.y * (1.0f - exp(-min(_676_fa_fog_b.w * _9949, 80.0f)))) / _676_fa_fog_b.w;\n                }\n                bool _10018 = _9954 <= 0.0f;\n                bool _10025;\n                if (!_10018)\n                {\n                    _10025 = _676_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10025 = _10018;\n                }\n                float _10026;\n                if (_10025)\n                {\n                    _10026 = _676_fa_fog_b.y * _9954;\n                }\n                else\n                {\n                    _10026 = (_676_fa_fog_b.y * (1.0f - exp(-min(_676_fa_fog_b.w * _9954, 80.0f)))) / _676_fa_fog_b.w;\n                }\n                float _10053;\n                if (abs(_9944) < 0.001000000047497451305389404296875f)\n                {\n                    _10053 = _9965;\n                }\n                else\n                {\n                    _10053 = (_10026 - _9993) / _9944;\n                }\n                tau += (_9894 * max(_10053, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_676_fa_retro.w > 0.5f)\n            {\n                f = clamp((_9882 - _676_fa_retro_b.x) / max(_676_fa_retro_b.y - _676_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _676_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _10106 = 1.0f - fa_tr_blend;\n        result /= _10106.xxx;\n        _10172 *= _10106;\n    }\n    if (_676_fa_retro.x > 0.0f)\n    {\n        float3 param_73 = result;\n        float3 _10123 = fa_retro_depth(param_73);\n        result = _10123;\n    }\n    fa_frag_color = float4(result, _10172);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 208,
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_676",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2338",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _82_fa_view_proj : packoffset(c0);\n    row_major float4x4 _82_fa_light_vp : packoffset(c4);\n    float4 _82_fa_uv_scale : packoffset(c8);\n    float4 _82_fa_time : packoffset(c9);\n    float4 _82_fa_lm_so : packoffset(c10);\n    float4 _82_fa_retro : packoffset(c11);\n    float4 _82_fa_weather : packoffset(c12);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _340_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _601_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _343 = int(_340_fa_skin_info.y);\n    if (_343 < 0)\n    {\n        return;\n    }\n    int param = _343;\n    float4 _352 = fa_pal_texel(param);\n    int _358 = min(int(_352.x), 64);\n    int _362 = int(_352.y);\n    int _367 = max(int(_352.z), 1);\n    int _371 = int(_352.w);\n    int _374 = _371 & 1;\n    int _375 = 1 + _374;\n    int _379 = _375 + ((_371 >> 1) & 1);\n    if (gl_VertexIndex >= _362)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _418;\n    for (int i = 0; i < _358; i++)\n    {\n        int param_1 = (_343 + 1) + (i >> 1);\n        float4 _413 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _418 = _413.xy;\n        }\n        else\n        {\n            _418 = _413.zw;\n        }\n        int _436 = ((int(_418.x) * _362) + gl_VertexIndex) * _379;\n        int param_2 = _436;\n        int param_3 = _367;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _418.y);\n        if (shading)\n        {\n            if (_374 != 0)\n            {\n                int param_4 = _436 + 1;\n                int param_5 = _367;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _418.y);\n            }\n            if ((_371 & 2) != 0)\n            {\n                int param_6 = _436 + _375;\n                int param_7 = _367;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _418.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _495 = tangent;\n    float3 _497 = _495.xyz + dt;\n    tangent.x = _497.x;\n    tangent.y = _497.y;\n    tangent.z = _497.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _227 = cross(model[1].xyz, model[2].xyz);\n    float _230 = (dot(model[0].xyz, _227) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _636 = { mul(float4(position, 1.0f), model).xyz, (((_227 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _230, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _230), texcoord0 * _82_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _636;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _167 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _181;\n    if (!_167)\n    {\n        _181 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _181 = _167;\n    }\n    if (_181)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _90 = _82_fa_retro.x > 0.0f;\n    bool _98;\n    if (_90)\n    {\n        _98 = p.w > 0.0f;\n    }\n    else\n    {\n        _98 = _90;\n    }\n    if (_98)\n    {\n        float2 _112 = float2(_82_fa_retro.x * _82_fa_retro.y, _82_fa_retro.x) * 0.5f;\n        float4 _113 = p;\n        float _116 = p.w;\n        float _127 = p.w;\n        float2 _128 = (floor(((_113.xy / _116.xx) * _112) + 0.5f.xx) / _112) * _127;\n        p.x = _128.x;\n        p.y = _128.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _140;\n    if (_82_fa_retro.z > 0.5f)\n    {\n        _140 = uv * p.w;\n    }\n    else\n    {\n        _140 = uv;\n    }\n    return _140;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _529 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _640 = _529.uv;\n    VertexData param_6 = _529;\n    vertex(param_6);\n    _640 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(float4(param_6.world_pos, 1.0f), _82_fa_view_proj);\n    float4 _562 = fa_retro_snap(param_7);\n    float2 param_8 = _640;\n    float4 param_9 = _562;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _562;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = _601_fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 208,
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_676",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2338",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _69_fa_view_proj : packoffset(c0);\n    row_major float4x4 _69_fa_light_vp : packoffset(c4);\n    float4 _69_fa_uv_scale : packoffset(c8);\n    float4 _69_fa_time : packoffset(c9);\n    float4 _69_fa_lm_so : packoffset(c10);\n    float4 _69_fa_retro : packoffset(c11);\n    float4 _69_fa_weather : packoffset(c12);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _321_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _496_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_321_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _351 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _351;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _351 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _351 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _214 = cross(model[1].xyz, model[2].xyz);\n    float _217 = (dot(model[0].xyz, _214) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _549 = { mul(float4(position, 1.0f), model).xyz, (((_214 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _217, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _217), texcoord0 * _69_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _549;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _154 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _168;\n    if (!_154)\n    {\n        _168 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _168 = _154;\n    }\n    if (_168)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _77 = _69_fa_retro.x > 0.0f;\n    bool _85;\n    if (_77)\n    {\n        _85 = p.w > 0.0f;\n    }\n    else\n    {\n        _85 = _77;\n    }\n    if (_85)\n    {\n        float2 _99 = float2(_69_fa_retro.x * _69_fa_retro.y, _69_fa_retro.x) * 0.5f;\n        float4 _100 = p;\n        float _103 = p.w;\n        float _114 = p.w;\n        float2 _115 = (floor(((_100.xy / _103.xx) * _99) + 0.5f.xx) / _99) * _114;\n        p.x = _115.x;\n        p.y = _115.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _127;\n    if (_69_fa_retro.z > 0.5f)\n    {\n        _127 = uv * p.w;\n    }\n    else\n    {\n        _127 = uv;\n    }\n    return _127;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _445 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _553 = _445.uv;\n    VertexData param_6 = _445;\n    vertex(param_6);\n    _553 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(float4(param_6.world_pos, 1.0f), _69_fa_view_proj);\n    float4 _478 = fa_retro_snap(param_7);\n    float2 param_8 = _553;\n    float4 param_9 = _478;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _478;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(_321_fa_skin_info.w);\n    float4x4 _510 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_510, _496_fa_base_model);\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 208,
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_676",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2338",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _88_fa_view_proj : packoffset(c0);\n    row_major float4x4 _88_fa_light_vp : packoffset(c4);\n    float4 _88_fa_uv_scale : packoffset(c8);\n    float4 _88_fa_time : packoffset(c9);\n    float4 _88_fa_lm_so : packoffset(c10);\n    float4 _88_fa_retro : packoffset(c11);\n    float4 _88_fa_weather : packoffset(c12);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _340_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _727_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _469 = int(_340_fa_skin_info.y);\n    if (_469 < 0)\n    {\n        return;\n    }\n    int param = _469;\n    float4 _478 = fa_pal_texel(param);\n    int _484 = min(int(_478.x), 64);\n    int _488 = int(_478.y);\n    int _493 = max(int(_478.z), 1);\n    int _497 = int(_478.w);\n    int _500 = _497 & 1;\n    int _501 = 1 + _500;\n    int _505 = _501 + ((_497 >> 1) & 1);\n    if (gl_VertexIndex >= _488)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _544;\n    for (int i = 0; i < _484; i++)\n    {\n        int param_1 = (_469 + 1) + (i >> 1);\n        float4 _539 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _544 = _539.xy;\n        }\n        else\n        {\n            _544 = _539.zw;\n        }\n        int _562 = ((int(_544.x) * _488) + gl_VertexIndex) * _505;\n        int param_2 = _562;\n        int param_3 = _493;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _544.y);\n        if (shading)\n        {\n            if (_500 != 0)\n            {\n                int param_4 = _562 + 1;\n                int param_5 = _493;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _544.y);\n            }\n            if ((_497 & 2) != 0)\n            {\n                int param_6 = _562 + _501;\n                int param_7 = _493;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _544.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _621 = tangent;\n    float3 _623 = _621.xyz + dt;\n    tangent.x = _623.x;\n    tangent.y = _623.y;\n    tangent.z = _623.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_340_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _370 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _370;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _370 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _370 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _233 = cross(model[1].xyz, model[2].xyz);\n    float _236 = (dot(model[0].xyz, _233) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _774 = { mul(float4(position, 1.0f), model).xyz, (((_233 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _236, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _236), texcoord0 * _88_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _774;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _173 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _187;\n    if (!_173)\n    {\n        _187 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _187 = _173;\n    }\n    if (_187)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _96 = _88_fa_retro.x > 0.0f;\n    bool _104;\n    if (_96)\n    {\n        _104 = p.w > 0.0f;\n    }\n    else\n    {\n        _104 = _96;\n    }\n    if (_104)\n    {\n        float2 _118 = float2(_88_fa_retro.x * _88_fa_retro.y, _88_fa_retro.x) * 0.5f;\n        float4 _119 = p;\n        float _122 = p.w;\n        float _133 = p.w;\n        float2 _134 = (floor(((_119.xy / _122.xx) * _118) + 0.5f.xx) / _118) * _133;\n        p.x = _134.x;\n        p.y = _134.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _146;\n    if (_88_fa_retro.z > 0.5f)\n    {\n        _146 = uv * p.w;\n    }\n    else\n    {\n        _146 = uv;\n    }\n    return _146;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _655 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _778 = _655.uv;\n    VertexData param_6 = _655;\n    vertex(param_6);\n    _778 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(float4(param_6.world_pos, 1.0f), _88_fa_view_proj);\n    float4 _688 = fa_retro_snap(param_7);\n    float2 param_8 = _778;\n    float4 param_9 = _688;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _688;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(_340_fa_skin_info.w);\n    float4x4 _740 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_740, _727_fa_base_model);\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 208,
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_676",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2338",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _69_fa_view_proj : packoffset(c0);\n    row_major float4x4 _69_fa_light_vp : packoffset(c4);\n    float4 _69_fa_uv_scale : packoffset(c8);\n    float4 _69_fa_time : packoffset(c9);\n    float4 _69_fa_lm_so : packoffset(c10);\n    float4 _69_fa_retro : packoffset(c11);\n    float4 _69_fa_weather : packoffset(c12);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _297_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _297_fa_vel_prev_vp : packoffset(c4);\n    float4 _297_fa_vel_on : packoffset(c8);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _470_fa_base_model : packoffset(c0);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_time_now()\n{\n    return _69_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _219 = cross(model[1].xyz, model[2].xyz);\n    float _222 = (dot(model[0].xyz, _219) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _511 = { mul(float4(position, 1.0f), model).xyz, (((_219 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _222, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _222), texcoord0 * _69_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _511;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _159 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _173;\n    if (!_159)\n    {\n        _173 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _173 = _159;\n    }\n    if (_173)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _77 = _69_fa_retro.x > 0.0f;\n    bool _85;\n    if (_77)\n    {\n        _85 = p.w > 0.0f;\n    }\n    else\n    {\n        _85 = _77;\n    }\n    if (_85)\n    {\n        float2 _99 = float2(_69_fa_retro.x * _69_fa_retro.y, _69_fa_retro.x) * 0.5f;\n        float4 _100 = p;\n        float _103 = p.w;\n        float _114 = p.w;\n        float2 _115 = (floor(((_100.xy / _103.xx) * _99) + 0.5f.xx) / _99) * _114;\n        p.x = _115.x;\n        p.y = _115.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _127;\n    if (_69_fa_retro.z > 0.5f)\n    {\n        _127 = uv * p.w;\n    }\n    else\n    {\n        _127 = uv;\n    }\n    return _127;\n}\n\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _301;\n    if (has_prev)\n    {\n        _301 = _297_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _301 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _316 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _515 = _316.uv;\n    VertexData param_6 = _316;\n    vertex(param_6);\n    _515 = param_6.uv;\n    float4 _331 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(_331, _69_fa_view_proj);\n    float4 _352 = fa_retro_snap(param_7);\n    float2 param_8 = _515;\n    float4 param_9 = _352;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(_331, _69_fa_light_vp).z;\n    fa_pre_r0 = float3(_69_fa_light_vp[0].x, _69_fa_light_vp[1].x, _69_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_69_fa_light_vp[0].y, _69_fa_light_vp[1].y, _69_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_69_fa_light_vp[0].z, _69_fa_light_vp[1].z, _69_fa_light_vp[2].z);\n    gl_Position = _352;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_301)\n    {\n        fa_vtime.x = _297_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_331, _297_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _297_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = _470_fa_base_model;\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = false;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer points : register(t5);\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _212_fa_camera_pos : packoffset(c0);\n    float4 _212_fa_ambient : packoffset(c1);\n    float4 _212_fa_base_color : packoffset(c2);\n    float4 _212_fa_emissive : packoffset(c3);\n    float4 _212_fa_model_emissive : packoffset(c4);\n    float4 _212_fa_pbr : packoffset(c5);\n    float4 _212_fa_maps : packoffset(c6);\n    float4 _212_fa_fog : packoffset(c7);\n    float4 _212_fa_fog_b : packoffset(c8);\n    float4 _212_fa_fog_c : packoffset(c9);\n    float4 _212_fa_counts : packoffset(c10);\n    float4 _212_fa_env_sky : packoffset(c11);\n    float4 _212_fa_env_horizon : packoffset(c12);\n    float4 _212_fa_time : packoffset(c13);\n    float4 _212_fa_cl_vpx : packoffset(c14);\n    float4 _212_fa_cl_vpy : packoffset(c15);\n    float4 _212_fa_cl_vpw : packoffset(c16);\n    float4 _212_fa_cl_fwd : packoffset(c17);\n    float4 _212_fa_cl_grid : packoffset(c18);\n    float4 _212_fa_cl_info : packoffset(c19);\n    float4 _212_fa_layers_a : packoffset(c20);\n    float4 _212_fa_layers_b : packoffset(c21);\n    float4 _212_fa_layers_c : packoffset(c22);\n    float4 _212_fa_layers_d : packoffset(c23);\n    float4 _212_fa_ct_a : packoffset(c24);\n    float4 _212_fa_ct_b : packoffset(c25);\n    float4 _212_fa_ct_vpx : packoffset(c26);\n    float4 _212_fa_ct_vpy : packoffset(c27);\n    float4 _212_fa_ct_vpw : packoffset(c28);\n    float4 _212_fa_ct_fwd : packoffset(c29);\n    float4 _212_fa_tr_a : packoffset(c30);\n    float4 _212_fa_tr_b : packoffset(c31);\n    float4 _212_fa_probe_sh[9] : packoffset(c32);\n    float4 _212_fa_atlas : packoffset(c41);\n    float4 _212_fa_rpa_tile : packoffset(c42);\n    float4 _212_fa_rpa_pos : packoffset(c43);\n    float4 _212_fa_rpa_bx : packoffset(c44);\n    float4 _212_fa_rpa_by : packoffset(c45);\n    float4 _212_fa_rpa_bz : packoffset(c46);\n    float4 _212_fa_rpb_tile : packoffset(c47);\n    float4 _212_fa_rpb_pos : packoffset(c48);\n    float4 _212_fa_rpb_bx : packoffset(c49);\n    float4 _212_fa_rpb_by : packoffset(c50);\n    float4 _212_fa_rpb_bz : packoffset(c51);\n    float4 _212_fa_gi : packoffset(c52);\n    float4 _212_fa_gi_px : packoffset(c53);\n    float4 _212_fa_retro : packoffset(c54);\n    float4 _212_fa_retro_b : packoffset(c55);\n    float4 _212_fa_layers_e : packoffset(c56);\n    float4 _212_fa_layers_f : packoffset(c57);\n    float4 _212_fa_weather : packoffset(c58);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _217;\n    if (_212_fa_retro_b.z > 0.5f)\n    {\n        _217 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _217 = uv;\n    }\n    return _217;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _195 = fa_linear_to_srgb(param);\n        c = _195;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _204 = fa_srgb_to_linear(param_1);\n            c = _204;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    float3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    float3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    float3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _212_fa_env_horizon.w);\n    float param = _212_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _270 = fa_tex_fix(param_2, param_3);\n    float4 _955 = base_t;\n    _955.x = _270.x;\n    _955.y = _270.y;\n    _955.z = _270.z;\n    base_t = _955;\n    float4 _285 = (_955 * _212_fa_base_color) * i.vertex_color;\n    float3 _898 = i.world_normal;\n    float2 _921 = 0.0f.xx;\n    if (_212_fa_maps.z > 0.5f)\n    {\n        float param_4 = _212_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _212_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _323 = fa_tex_fix(param_6, param_7);\n        float3 m = (_323 * 2.0f) - 1.0f.xxx;\n        bool _331 = _212_fa_layers_f.w > 0.5f;\n        bool _338;\n        if (_331)\n        {\n            _338 = _212_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _338 = _331;\n        }\n        if (_338)\n        {\n            _921 = m.xy;\n        }\n        else\n        {\n            float3 _347 = m;\n            float2 _349 = _347.xy * _212_fa_maps.x;\n            float3 _963 = _347;\n            _963.x = _349.x;\n            _963.y = _349.y;\n            m = _963;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _963;\n            _898 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _212_fa_env_horizon.w);\n    float param_10 = _212_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _380 = fa_tex_fix(param_12, param_13);\n    float4 _966 = mrt;\n    _966.x = _380.x;\n    _966.y = _380.y;\n    _966.z = _380.z;\n    mrt = _966;\n    float4 _412 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _212_fa_env_horizon.w);\n    float param_14 = _212_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _412.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _424 = fa_tex_fix(param_16, param_17);\n    float param_18 = _212_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _212_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _456 = fa_tex_fix(param_20, param_21);\n    float _903 = _212_fa_layers_a.x;\n    float _904 = _212_fa_layers_a.y;\n    float _907 = _212_fa_layers_a.z;\n    float _906 = _212_fa_layers_b.w;\n    float _909 = _212_fa_layers_c.x;\n    if (_212_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_212_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _903 *= _424.y;\n            _904 *= _424.z;\n            _906 *= _412.w;\n        }\n        if (_212_fa_layers_c.z > 1.5f)\n        {\n            _907 *= mrt.x;\n            _909 *= mrt.w;\n        }\n    }\n    Surface _948 = { _285.xyz, _285.w, _898, clamp(_212_fa_pbr.x * _380.z, 0.0f, 1.0f), clamp(_212_fa_pbr.y * _380.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_212_fa_maps.y * (_424.x - 1.0f)), _212_fa_emissive.xyz + (_212_fa_model_emissive.xyz * _456), _903, _904, _212_fa_layers_b.xyz, _906, _907, _212_fa_layers_a.w, _909, _212_fa_layers_c.y, _212_fa_layers_d.xyz, _212_fa_tr_a.x, _212_fa_tr_a.y, _212_fa_tr_b.xyz, _212_fa_tr_a.z, _212_fa_layers_e.x, _212_fa_layers_e.y, _212_fa_layers_e.z, _212_fa_layers_f.xyz, _212_fa_layers_e.w, _921 };\n    return _948;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * asfloat(points.Load(28)));\n}\n\nvoid frag_main()\n{\n    fa_inst_load();\n    float3 _769 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _769 = -_769;\n    }\n    float2 param = fa_uv;\n    float2 _616 = fa_retro_uv(param);\n    float3 _626 = normalize(_212_fa_camera_pos.xyz - fa_world_pos);\n    SurfaceInput _782 = { fa_world_pos, _769, fa_world_tangent, _616, fa_vertex_color, _626, gl_FrontFacing };\n    SurfaceInput param_1 = _782;\n    SurfaceInput _790 = { fa_world_pos, _769, fa_world_tangent, _616, fa_vertex_color, _626, gl_FrontFacing };\n    SurfaceInput param_2 = _790;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _641 = normalize(param_3.normal);\n    float3 _656 = normalize(float3(dot(fa_pre_r0, _641), dot(fa_pre_r1, _641), dot(fa_pre_r2, _641)));\n    float _668 = _656.z;\n    float2 e = _656.xy / ((abs(_656.x) + abs(_656.y)) + abs(_668)).xx;\n    if (_668 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _711 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _718;\n    if (_711)\n    {\n        _718 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _718 = _711;\n    }\n    if (_718)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 208,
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_212",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _93_fa_view_proj : packoffset(c0);\n    row_major float4x4 _93_fa_light_vp : packoffset(c4);\n    float4 _93_fa_uv_scale : packoffset(c8);\n    float4 _93_fa_time : packoffset(c9);\n    float4 _93_fa_lm_so : packoffset(c10);\n    float4 _93_fa_retro : packoffset(c11);\n    float4 _93_fa_weather : packoffset(c12);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _354_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _536_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _536_fa_vel_prev_vp : packoffset(c4);\n    float4 _536_fa_vel_on : packoffset(c8);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _729_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _357 = int(_354_fa_skin_info.y);\n    if (_357 < 0)\n    {\n        return;\n    }\n    int param = _357;\n    float4 _366 = fa_pal_texel(param);\n    int _372 = min(int(_366.x), 64);\n    int _376 = int(_366.y);\n    int _381 = max(int(_366.z), 1);\n    int _385 = int(_366.w);\n    int _388 = _385 & 1;\n    int _389 = 1 + _388;\n    int _393 = _389 + ((_385 >> 1) & 1);\n    if (gl_VertexIndex >= _376)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _432;\n    for (int i = 0; i < _372; i++)\n    {\n        int param_1 = (_357 + 1) + (i >> 1);\n        float4 _427 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _432 = _427.xy;\n        }\n        else\n        {\n            _432 = _427.zw;\n        }\n        int _450 = ((int(_432.x) * _376) + gl_VertexIndex) * _393;\n        int param_2 = _450;\n        int param_3 = _381;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _432.y);\n        if (shading)\n        {\n            if (_388 != 0)\n            {\n                int param_4 = _450 + 1;\n                int param_5 = _381;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _432.y);\n            }\n            if ((_385 & 2) != 0)\n            {\n                int param_6 = _450 + _389;\n                int param_7 = _381;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _432.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _509 = tangent;\n    float3 _511 = _509.xyz + dt;\n    tangent.x = _511.x;\n    tangent.y = _511.y;\n    tangent.z = _511.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _93_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _242 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _242) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _765 = { mul(float4(position, 1.0f), model).xyz, (((_242 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _93_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _765;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _182 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _196;\n    if (!_182)\n    {\n        _196 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _196 = _182;\n    }\n    if (_196)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _93_fa_retro.x > 0.0f;\n    bool _108;\n    if (_100)\n    {\n        _108 = p.w > 0.0f;\n    }\n    else\n    {\n        _108 = _100;\n    }\n    if (_108)\n    {\n        float2 _122 = float2(_93_fa_retro.x * _93_fa_retro.y, _93_fa_retro.x) * 0.5f;\n        float4 _123 = p;\n        float _126 = p.w;\n        float _137 = p.w;\n        float2 _138 = (floor(((_123.xy / _126.xx) * _122) + 0.5f.xx) / _122) * _137;\n        p.x = _138.x;\n        p.y = _138.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _150;\n    if (_93_fa_retro.z > 0.5f)\n    {\n        _150 = uv * p.w;\n    }\n    else\n    {\n        _150 = uv;\n    }\n    return _150;\n}\n\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _540;\n    if (has_prev)\n    {\n        _540 = _536_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _540 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _555 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _769 = _555.uv;\n    VertexData param_6 = _555;\n    vertex(param_6);\n    _769 = param_6.uv;\n    float4 _570 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(_570, _93_fa_view_proj);\n    float4 _591 = fa_retro_snap(param_7);\n    float2 param_8 = _769;\n    float4 param_9 = _591;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(_570, _93_fa_light_vp).z;\n    fa_pre_r0 = float3(_93_fa_light_vp[0].x, _93_fa_light_vp[1].x, _93_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_93_fa_light_vp[0].y, _93_fa_light_vp[1].y, _93_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_93_fa_light_vp[0].z, _93_fa_light_vp[1].z, _93_fa_light_vp[2].z);\n    gl_Position = _591;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_540)\n    {\n        fa_vtime.x = _536_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_570, _536_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _536_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = _729_fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = false;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 208,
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_212",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _81_fa_view_proj : packoffset(c0);\n    row_major float4x4 _81_fa_light_vp : packoffset(c4);\n    float4 _81_fa_uv_scale : packoffset(c8);\n    float4 _81_fa_time : packoffset(c9);\n    float4 _81_fa_lm_so : packoffset(c10);\n    float4 _81_fa_retro : packoffset(c11);\n    float4 _81_fa_weather : packoffset(c12);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _336_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _452_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _452_fa_vel_prev_vp : packoffset(c4);\n    float4 _452_fa_vel_on : packoffset(c8);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _620_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_336_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _365 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _365;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _365 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _365 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _81_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _230 = cross(model[1].xyz, model[2].xyz);\n    float _233 = (dot(model[0].xyz, _230) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _674 = { mul(float4(position, 1.0f), model).xyz, (((_230 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _233, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _233), texcoord0 * _81_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _674;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _170 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _184;\n    if (!_170)\n    {\n        _184 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _184 = _170;\n    }\n    if (_184)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _88 = _81_fa_retro.x > 0.0f;\n    bool _96;\n    if (_88)\n    {\n        _96 = p.w > 0.0f;\n    }\n    else\n    {\n        _96 = _88;\n    }\n    if (_96)\n    {\n        float2 _110 = float2(_81_fa_retro.x * _81_fa_retro.y, _81_fa_retro.x) * 0.5f;\n        float4 _111 = p;\n        float _114 = p.w;\n        float _125 = p.w;\n        float2 _126 = (floor(((_111.xy / _114.xx) * _110) + 0.5f.xx) / _110) * _125;\n        p.x = _126.x;\n        p.y = _126.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _138;\n    if (_81_fa_retro.z > 0.5f)\n    {\n        _138 = uv * p.w;\n    }\n    else\n    {\n        _138 = uv;\n    }\n    return _138;\n}\n\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _456;\n    if (has_prev)\n    {\n        _456 = _452_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _456 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _471 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _678 = _471.uv;\n    VertexData param_6 = _471;\n    vertex(param_6);\n    _678 = param_6.uv;\n    float4 _486 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(_486, _81_fa_view_proj);\n    float4 _507 = fa_retro_snap(param_7);\n    float2 param_8 = _678;\n    float4 param_9 = _507;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(_486, _81_fa_light_vp).z;\n    fa_pre_r0 = float3(_81_fa_light_vp[0].x, _81_fa_light_vp[1].x, _81_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_81_fa_light_vp[0].y, _81_fa_light_vp[1].y, _81_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_81_fa_light_vp[0].z, _81_fa_light_vp[1].z, _81_fa_light_vp[2].z);\n    gl_Position = _507;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_456)\n    {\n        fa_vtime.x = _452_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_486, _452_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _452_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(_336_fa_skin_info.w);\n    float4x4 _634 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_634, _620_fa_base_model);\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = false;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 208,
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_212",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _99_fa_view_proj : packoffset(c0);\n    row_major float4x4 _99_fa_light_vp : packoffset(c4);\n    float4 _99_fa_uv_scale : packoffset(c8);\n    float4 _99_fa_time : packoffset(c9);\n    float4 _99_fa_lm_so : packoffset(c10);\n    float4 _99_fa_retro : packoffset(c11);\n    float4 _99_fa_weather : packoffset(c12);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _354_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _661_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _661_fa_vel_prev_vp : packoffset(c4);\n    float4 _661_fa_vel_on : packoffset(c8);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _849_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _482 = int(_354_fa_skin_info.y);\n    if (_482 < 0)\n    {\n        return;\n    }\n    int param = _482;\n    float4 _491 = fa_pal_texel(param);\n    int _497 = min(int(_491.x), 64);\n    int _501 = int(_491.y);\n    int _506 = max(int(_491.z), 1);\n    int _510 = int(_491.w);\n    int _513 = _510 & 1;\n    int _514 = 1 + _513;\n    int _518 = _514 + ((_510 >> 1) & 1);\n    if (gl_VertexIndex >= _501)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _557;\n    for (int i = 0; i < _497; i++)\n    {\n        int param_1 = (_482 + 1) + (i >> 1);\n        float4 _552 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _557 = _552.xy;\n        }\n        else\n        {\n            _557 = _552.zw;\n        }\n        int _575 = ((int(_557.x) * _501) + gl_VertexIndex) * _518;\n        int param_2 = _575;\n        int param_3 = _506;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _557.y);\n        if (shading)\n        {\n            if (_513 != 0)\n            {\n                int param_4 = _575 + 1;\n                int param_5 = _506;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _557.y);\n            }\n            if ((_510 & 2) != 0)\n            {\n                int param_6 = _575 + _514;\n                int param_7 = _506;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _557.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _634 = tangent;\n    float3 _636 = _634.xyz + dt;\n    tangent.x = _636.x;\n    tangent.y = _636.y;\n    tangent.z = _636.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_354_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _383 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _383;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _383 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _383 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _99_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _248 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _248) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _898 = { mul(float4(position, 1.0f), model).xyz, (((_248 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * _99_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _898;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _188 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _202;\n    if (!_188)\n    {\n        _202 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _202 = _188;\n    }\n    if (_202)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _106 = _99_fa_retro.x > 0.0f;\n    bool _114;\n    if (_106)\n    {\n        _114 = p.w > 0.0f;\n    }\n    else\n    {\n        _114 = _106;\n    }\n    if (_114)\n    {\n        float2 _128 = float2(_99_fa_retro.x * _99_fa_retro.y, _99_fa_retro.x) * 0.5f;\n        float4 _129 = p;\n        float _132 = p.w;\n        float _143 = p.w;\n        float2 _144 = (floor(((_129.xy / _132.xx) * _128) + 0.5f.xx) / _128) * _143;\n        p.x = _144.x;\n        p.y = _144.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _156;\n    if (_99_fa_retro.z > 0.5f)\n    {\n        _156 = uv * p.w;\n    }\n    else\n    {\n        _156 = uv;\n    }\n    return _156;\n}\n\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _665;\n    if (has_prev)\n    {\n        _665 = _661_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _665 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _680 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _902 = _680.uv;\n    VertexData param_6 = _680;\n    vertex(param_6);\n    _902 = param_6.uv;\n    float4 _695 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(_695, _99_fa_view_proj);\n    float4 _716 = fa_retro_snap(param_7);\n    float2 param_8 = _902;\n    float4 param_9 = _716;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(_695, _99_fa_light_vp).z;\n    fa_pre_r0 = float3(_99_fa_light_vp[0].x, _99_fa_light_vp[1].x, _99_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_99_fa_light_vp[0].y, _99_fa_light_vp[1].y, _99_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_99_fa_light_vp[0].z, _99_fa_light_vp[1].z, _99_fa_light_vp[2].z);\n    gl_Position = _716;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_665)\n    {\n        fa_vtime.x = _661_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_695, _661_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _661_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(_354_fa_skin_info.w);\n    float4x4 _862 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_862, _849_fa_base_model);\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = false;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 208,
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_212",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _176_fa_view_proj : packoffset(c0);\n    row_major float4x4 _176_fa_light_vp : packoffset(c4);\n    float4 _176_fa_uv_scale : packoffset(c8);\n    float4 _176_fa_time : packoffset(c9);\n    float4 _176_fa_lm_so : packoffset(c10);\n    float4 _176_fa_retro : packoffset(c11);\n    float4 _176_fa_weather : packoffset(c12);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _202_fa_base_model : packoffset(c0);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _118 = cross(model[1].xyz, model[2].xyz);\n    float _122 = (dot(model[0].xyz, _118) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _289 = { mul(float4(position, 1.0f), model).xyz, (((_118 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _122, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _122), texcoord0 * _176_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _289;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _57 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _72;\n    if (!_57)\n    {\n        _72 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _72 = _57;\n    }\n    if (_72)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = _202_fa_base_model;\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mul(float4(param_6.world_pos, 1.0f), _176_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "size": 208,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _200_fa_view_proj : packoffset(c0);\n    row_major float4x4 _200_fa_light_vp : packoffset(c4);\n    float4 _200_fa_uv_scale : packoffset(c8);\n    float4 _200_fa_time : packoffset(c9);\n    float4 _200_fa_lm_so : packoffset(c10);\n    float4 _200_fa_retro : packoffset(c11);\n    float4 _200_fa_weather : packoffset(c12);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _263_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _442_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _266 = int(_263_fa_skin_info.y);\n    if (_266 < 0)\n    {\n        return;\n    }\n    int param = _266;\n    float4 _275 = fa_pal_texel(param);\n    int _281 = min(int(_275.x), 64);\n    int _285 = int(_275.y);\n    int _290 = max(int(_275.z), 1);\n    int _294 = int(_275.w);\n    int _297 = _294 & 1;\n    int _298 = 1 + _297;\n    int _302 = _298 + ((_294 >> 1) & 1);\n    if (gl_VertexIndex >= _285)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _341;\n    for (int i = 0; i < _281; i++)\n    {\n        int param_1 = (_266 + 1) + (i >> 1);\n        float4 _336 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _341 = _336.xy;\n        }\n        else\n        {\n            _341 = _336.zw;\n        }\n        int _359 = ((int(_341.x) * _285) + gl_VertexIndex) * _302;\n        int param_2 = _359;\n        int param_3 = _290;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _341.y);\n        if (shading)\n        {\n            if (_297 != 0)\n            {\n                int param_4 = _359 + 1;\n                int param_5 = _290;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _341.y);\n            }\n            if ((_294 & 2) != 0)\n            {\n                int param_6 = _359 + _298;\n                int param_7 = _290;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _341.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _418 = tangent;\n    float3 _420 = _418.xyz + dt;\n    tangent.x = _420.x;\n    tangent.y = _420.y;\n    tangent.z = _420.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _142 = cross(model[1].xyz, model[2].xyz);\n    float _146 = (dot(model[0].xyz, _142) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _545 = { mul(float4(position, 1.0f), model).xyz, (((_142 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _146, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _146), texcoord0 * _200_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _545;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _81 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _96;\n    if (!_81)\n    {\n        _96 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _96 = _81;\n    }\n    if (_96)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param = p;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    float4x4 param_3 = _442_fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _200_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "size": 208,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _187_fa_view_proj : packoffset(c0);\n    row_major float4x4 _187_fa_light_vp : packoffset(c4);\n    float4 _187_fa_uv_scale : packoffset(c8);\n    float4 _187_fa_time : packoffset(c9);\n    float4 _187_fa_lm_so : packoffset(c10);\n    float4 _187_fa_retro : packoffset(c11);\n    float4 _187_fa_weather : packoffset(c12);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _244_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _358_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float4 fa_joints : TEXCOORD5;\n    float4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_244_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _274 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _274;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _274 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _274 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _129 = cross(model[1].xyz, model[2].xyz);\n    float _133 = (dot(model[0].xyz, _129) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _457 = { mul(float4(position, 1.0f), model).xyz, (((_129 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _133, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _133), texcoord0 * _187_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _457;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _68 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _83;\n    if (!_68)\n    {\n        _83 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _83 = _68;\n    }\n    if (_83)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(_244_fa_skin_info.w);\n    float4x4 _373 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    float4x4 param_3 = mul(_373, _358_fa_base_model);\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _187_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "size": 208,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _206_fa_view_proj : packoffset(c0);\n    row_major float4x4 _206_fa_light_vp : packoffset(c4);\n    float4 _206_fa_uv_scale : packoffset(c8);\n    float4 _206_fa_time : packoffset(c9);\n    float4 _206_fa_lm_so : packoffset(c10);\n    float4 _206_fa_retro : packoffset(c11);\n    float4 _206_fa_weather : packoffset(c12);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _263_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _568_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float4 fa_joints : TEXCOORD5;\n    float4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_263_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _293 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _293;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _293 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _293 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _392 = int(_263_fa_skin_info.y);\n    if (_392 < 0)\n    {\n        return;\n    }\n    int param = _392;\n    float4 _401 = fa_pal_texel(param);\n    int _407 = min(int(_401.x), 64);\n    int _411 = int(_401.y);\n    int _416 = max(int(_401.z), 1);\n    int _420 = int(_401.w);\n    int _423 = _420 & 1;\n    int _424 = 1 + _423;\n    int _428 = _424 + ((_420 >> 1) & 1);\n    if (gl_VertexIndex >= _411)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _467;\n    for (int i = 0; i < _407; i++)\n    {\n        int param_1 = (_392 + 1) + (i >> 1);\n        float4 _462 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _467 = _462.xy;\n        }\n        else\n        {\n            _467 = _462.zw;\n        }\n        int _485 = ((int(_467.x) * _411) + gl_VertexIndex) * _428;\n        int param_2 = _485;\n        int param_3 = _416;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _467.y);\n        if (shading)\n        {\n            if (_423 != 0)\n            {\n                int param_4 = _485 + 1;\n                int param_5 = _416;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _467.y);\n            }\n            if ((_420 & 2) != 0)\n            {\n                int param_6 = _485 + _424;\n                int param_7 = _416;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _467.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _544 = tangent;\n    float3 _546 = _544.xyz + dt;\n    tangent.x = _546.x;\n    tangent.y = _546.y;\n    tangent.z = _546.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _148 = cross(model[1].xyz, model[2].xyz);\n    float _152 = (dot(model[0].xyz, _148) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _683 = { mul(float4(position, 1.0f), model).xyz, (((_148 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _152, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _152), texcoord0 * _206_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _683;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _87 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _102;\n    if (!_87)\n    {\n        _102 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _102 = _87;\n    }\n    if (_102)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(_263_fa_skin_info.w);\n    float4x4 _583 = fa_skin_matrix(param, param_1, param_2);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param_3 = p;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    float4x4 param_6 = mul(_583, _568_fa_base_model);\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mul(float4(param_12.world_pos, 1.0f), _206_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "size": 208,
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
