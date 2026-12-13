{
  "format": "factoria.shader/1",
  "engine": "0.58.0",
  "template": "02ef42e12dcff9d8bf213041316b40141a4b99a3cbc15ae535ffd33d046b1507",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _57_fa_view_proj : packoffset(c0);\n    row_major float4x4 _57_fa_light_vp : packoffset(c4);\n    float4 _57_fa_uv_scale : packoffset(c8);\n    float4 _57_fa_time : packoffset(c9);\n    float4 _57_fa_lm_so : packoffset(c10);\n    float4 _57_fa_retro : packoffset(c11);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _340_fa_base_model : packoffset(c0);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _203 = cross(model[1].xyz, model[2].xyz);\n    float _206 = (dot(model[0].xyz, _203) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _381 = { mul(float4(position, 1.0f), model).xyz, (((_203 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _206, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _206), texcoord0 * _57_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _381;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _143 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _157;\n    if (!_143)\n    {\n        _157 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _157 = _143;\n    }\n    if (_157)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _66 = _57_fa_retro.x > 0.0f;\n    bool _74;\n    if (_66)\n    {\n        _74 = p.w > 0.0f;\n    }\n    else\n    {\n        _74 = _66;\n    }\n    if (_74)\n    {\n        float2 _88 = float2(_57_fa_retro.x * _57_fa_retro.y, _57_fa_retro.x) * 0.5f;\n        float4 _89 = p;\n        float _92 = p.w;\n        float _103 = p.w;\n        float2 _104 = (floor(((_89.xy / _92.xx) * _88) + 0.5f.xx) / _88) * _103;\n        p.x = _104.x;\n        p.y = _104.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _116;\n    if (_57_fa_retro.z > 0.5f)\n    {\n        _116 = uv * p.w;\n    }\n    else\n    {\n        _116 = uv;\n    }\n    return _116;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _289 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _385 = _289.uv;\n    VertexData param_6 = _289;\n    vertex(param_6);\n    _385 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(float4(param_6.world_pos, 1.0f), _57_fa_view_proj);\n    float4 _322 = fa_retro_snap(param_7);\n    float2 param_8 = _385;\n    float4 param_9 = _322;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _322;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = _340_fa_base_model;\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstatic const float _4930[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _670_fa_camera_pos : packoffset(c0);\n    float4 _670_fa_ambient : packoffset(c1);\n    float4 _670_fa_base_color : packoffset(c2);\n    float4 _670_fa_emissive : packoffset(c3);\n    float4 _670_fa_model_emissive : packoffset(c4);\n    float4 _670_fa_pbr : packoffset(c5);\n    float4 _670_fa_maps : packoffset(c6);\n    float4 _670_fa_fog : packoffset(c7);\n    float4 _670_fa_fog_b : packoffset(c8);\n    float4 _670_fa_fog_c : packoffset(c9);\n    float4 _670_fa_counts : packoffset(c10);\n    float4 _670_fa_env_sky : packoffset(c11);\n    float4 _670_fa_env_horizon : packoffset(c12);\n    float4 _670_fa_time : packoffset(c13);\n    float4 _670_fa_cl_vpx : packoffset(c14);\n    float4 _670_fa_cl_vpy : packoffset(c15);\n    float4 _670_fa_cl_vpw : packoffset(c16);\n    float4 _670_fa_cl_fwd : packoffset(c17);\n    float4 _670_fa_cl_grid : packoffset(c18);\n    float4 _670_fa_cl_info : packoffset(c19);\n    float4 _670_fa_layers_a : packoffset(c20);\n    float4 _670_fa_layers_b : packoffset(c21);\n    float4 _670_fa_layers_c : packoffset(c22);\n    float4 _670_fa_layers_d : packoffset(c23);\n    float4 _670_fa_ct_a : packoffset(c24);\n    float4 _670_fa_ct_b : packoffset(c25);\n    float4 _670_fa_ct_vpx : packoffset(c26);\n    float4 _670_fa_ct_vpy : packoffset(c27);\n    float4 _670_fa_ct_vpw : packoffset(c28);\n    float4 _670_fa_ct_fwd : packoffset(c29);\n    float4 _670_fa_tr_a : packoffset(c30);\n    float4 _670_fa_tr_b : packoffset(c31);\n    float4 _670_fa_probe_sh[9] : packoffset(c32);\n    float4 _670_fa_atlas : packoffset(c41);\n    float4 _670_fa_rpa_tile : packoffset(c42);\n    float4 _670_fa_rpa_pos : packoffset(c43);\n    float4 _670_fa_rpa_bx : packoffset(c44);\n    float4 _670_fa_rpa_by : packoffset(c45);\n    float4 _670_fa_rpa_bz : packoffset(c46);\n    float4 _670_fa_rpb_tile : packoffset(c47);\n    float4 _670_fa_rpb_pos : packoffset(c48);\n    float4 _670_fa_rpb_bx : packoffset(c49);\n    float4 _670_fa_rpb_by : packoffset(c50);\n    float4 _670_fa_rpb_bz : packoffset(c51);\n    float4 _670_fa_gi : packoffset(c52);\n    float4 _670_fa_gi_px : packoffset(c53);\n    float4 _670_fa_retro : packoffset(c54);\n    float4 _670_fa_retro_b : packoffset(c55);\n    float4 _670_fa_layers_e : packoffset(c56);\n    float4 _670_fa_layers_f : packoffset(c57);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2332_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2332_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2332_fa_shadow_info[4] : packoffset(c20);\n    float4 _2332_fa_shadow_split : packoffset(c24);\n    float4 _2332_fa_shadow_cfg : packoffset(c25);\n    float4 _2332_fa_shadow_bias : packoffset(c26);\n    float4 _2332_fa_shadow_eye : packoffset(c27);\n    float4 _2332_fa_shadow_fwd : packoffset(c28);\n    float4 _2332_fa_shadow_lcfg : packoffset(c29);\n};\n\nByteAddressBuffer points : register(t7);\nTexture2D<float4> fa_light_tex : register(t8);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t9);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t11);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t12);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t10);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8078;\n    if (_670_fa_retro_b.z > 0.5f)\n    {\n        _8078 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8078 = uv;\n    }\n    return _8078;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1608 = _670_fa_cl_info.x < 0.0f;\n    bool _1615;\n    if (!_1608)\n    {\n        _1615 = _670_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1615 = _1608;\n    }\n    bool _1623;\n    if (!_1615)\n    {\n        _1623 = _670_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1623 = _1615;\n    }\n    bool _1630;\n    if (!_1623)\n    {\n        _1630 = _670_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1630 = _1623;\n    }\n    bool _1637;\n    if (!_1630)\n    {\n        _1637 = _670_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1637 = _1630;\n    }\n    if (_1637)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1647 = float4(world_pos, 1.0f);\n    float _1653 = dot(_670_fa_cl_vpw, _1647);\n    if (!(_1653 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1675 = float2(dot(_670_fa_cl_vpx, _1647), dot(_670_fa_cl_vpy, _1647)) / _1653.xx;\n    int _1679 = int(_670_fa_cl_grid.x);\n    int _1683 = int(_670_fa_cl_grid.y);\n    int param = (int(_670_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_670_fa_cl_fwd.xyz, world_pos) + _670_fa_cl_fwd.w, _670_fa_cl_grid.w) / _670_fa_cl_grid.w) * _670_fa_cl_grid.z)), 0, int(_670_fa_cl_info.y) - 1) * _1683) + clamp(int(floor(((_1675.y * 0.5f) + 0.5f) * _670_fa_cl_grid.y)), 0, _1683 - 1)) * _1679)) + clamp(int(floor(((_1675.x * 0.5f) + 0.5f) * _670_fa_cl_grid.x)), 0, _1679 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1759 = fa_cluster_texel(param);\n    return int2(int(_1759.x), int(_1759.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _6859 = dot(_670_fa_ct_fwd.xyz, world_pos) + _670_fa_ct_fwd.w;\n    float _6862 = fwidth(_6859);\n    bool _6865 = _670_fa_ct_b.y > 0.5f;\n    bool _6872;\n    if (!_6865)\n    {\n        _6872 = _670_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _6872 = _6865;\n    }\n    if (_6872)\n    {\n        fa_rt_slope = min(1.5f * _6862, 0.100000001490116119384765625f * _6859);\n    }\n    fa_cl_ndir = int(_670_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6888 = fa_cluster_lookup(param);\n    fa_cl_slot = _6888.x;\n    fa_cl_local = _6888.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8062 = fa_linear_to_srgb(param);\n        c = _8062;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8070 = fa_srgb_to_linear(param_1);\n            c = _8070;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _553;\n    if (i.front_facing)\n    {\n        _553 = i.world_normal;\n    }\n    else\n    {\n        _553 = -i.world_normal;\n    }\n    float3 _577 = normalize(i.world_tangent.xyz - (_553 * dot(_553, i.world_tangent.xyz)));\n    float3 _604 = normalize(((_577 * m.x) + ((cross(_553, _577) * i.world_tangent.w) * m.y)) + (_553 * m.z));\n    float3 _607;\n    if (i.front_facing)\n    {\n        _607 = _604;\n    }\n    else\n    {\n        _607 = -_604;\n    }\n    return _607;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _670_fa_env_horizon.w);\n    float param = _670_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8210 = fa_tex_fix(param_2, param_3);\n    float4 _10733 = base_t;\n    _10733.x = _8210.x;\n    _10733.y = _8210.y;\n    _10733.z = _8210.z;\n    base_t = _10733;\n    float4 _8224 = (_10733 * _670_fa_base_color) * i.vertex_color;\n    float3 _10460 = i.world_normal;\n    float2 _10483 = 0.0f.xx;\n    if (_670_fa_maps.z > 0.5f)\n    {\n        float param_4 = _670_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _670_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8259 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8259 * 2.0f) - 1.0f.xxx;\n        bool _8266 = _670_fa_layers_f.w > 0.5f;\n        bool _8273;\n        if (_8266)\n        {\n            _8273 = _670_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8273 = _8266;\n        }\n        if (_8273)\n        {\n            _10483 = m.xy;\n        }\n        else\n        {\n            float3 _8282 = m;\n            float2 _8284 = _8282.xy * _670_fa_maps.x;\n            float3 _10741 = _8282;\n            _10741.x = _8284.x;\n            _10741.y = _8284.y;\n            m = _10741;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _10741;\n            _10460 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _670_fa_env_horizon.w);\n    float param_10 = _670_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8314 = fa_tex_fix(param_12, param_13);\n    float4 _10744 = mrt;\n    _10744.x = _8314.x;\n    _10744.y = _8314.y;\n    _10744.z = _8314.z;\n    mrt = _10744;\n    float4 _8344 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _670_fa_env_horizon.w);\n    float param_14 = _670_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _8344.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8355 = fa_tex_fix(param_16, param_17);\n    float param_18 = _670_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _670_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8387 = fa_tex_fix(param_20, param_21);\n    float _10465 = _670_fa_layers_a.x;\n    float _10466 = _670_fa_layers_a.y;\n    float _10469 = _670_fa_layers_a.z;\n    float _10468 = _670_fa_layers_b.w;\n    float _10471 = _670_fa_layers_c.x;\n    if (_670_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_670_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _10465 *= _8355.y;\n            _10466 *= _8355.z;\n            _10468 *= _8344.w;\n        }\n        if (_670_fa_layers_c.z > 1.5f)\n        {\n            _10469 *= mrt.x;\n            _10471 *= mrt.w;\n        }\n    }\n    Surface _10510 = { _8224.xyz, _8224.w, _10460, clamp(_670_fa_pbr.x * _8314.z, 0.0f, 1.0f), clamp(_670_fa_pbr.y * _8314.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_670_fa_maps.y * (_8355.x - 1.0f)), _670_fa_emissive.xyz + (_670_fa_model_emissive.xyz * _8387), _10465, _10466, _670_fa_layers_b.xyz, _10468, _10469, _670_fa_layers_a.w, _10471, _670_fa_layers_c.y, _670_fa_layers_d.xyz, _670_fa_tr_a.x, _670_fa_tr_a.y, _670_fa_tr_b.xyz, _670_fa_tr_a.z, _670_fa_layers_e.x, _670_fa_layers_e.y, _670_fa_layers_e.z, _670_fa_layers_f.xyz, _670_fa_layers_e.w, _10483 };\n    return _10510;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * asfloat(points.Load(28)));\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1839 = rect.zw - rect.xy;\n    float2 _1843 = _1839 * atlas;\n    float2 _1847 = ddx * _1843;\n    float2 _1851 = ddy * _1843;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1839), clamp(0.5f * log2(max(max(dot(_1847, _1847), dot(_1851, _1851)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1884 = _670_fa_counts.y < 0.5f;\n    bool _1891;\n    if (!_1884)\n    {\n        _1891 = _670_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1891 = _1884;\n    }\n    if (_1891)\n    {\n        return;\n    }\n    float3 _1897 = ddx(world_pos);\n    float3 _1900 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1904 = fa_cluster_texel(param);\n    int _1908 = int(_1904.w);\n    if (_1908 < 1)\n    {\n        return;\n    }\n    int _1918 = int(_670_fa_counts.y + 0.5f);\n    int param_1 = _1918;\n    float4 _1922 = fa_light_texel(param_1);\n    float2 _1925 = _1922.yz;\n    int _1929 = int(_1922.w);\n    int param_2 = _1918 + 1;\n    float4 _1934 = fa_light_texel(param_2);\n    float _1935 = _1934.x;\n    int _1941 = int(_670_fa_counts.w + 0.5f) - 1;\n    int _1945 = int(_1904.z);\n    float3 _2210;\n    for (int k = 0; k < _1908; k++)\n    {\n        int _1958 = _1945 + k;\n        int param_3 = _1929 + (_1958 >> 2);\n        int _1975 = (_1918 + 2) + (int(fa_light_texel(param_3)[_1958 & 3]) * 7);\n        int param_4 = _1975 + 6;\n        float4 _1980 = fa_light_texel(param_4);\n        if (((int(_1980.w + 0.5f) >> _1941) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1975;\n        float4 _1995 = fa_light_texel(param_5);\n        int param_6 = _1975 + 1;\n        float4 _2000 = fa_light_texel(param_6);\n        int param_7 = _1975 + 2;\n        float4 _2005 = fa_light_texel(param_7);\n        float3 _2008 = _1995.xyz;\n        float _2013 = dot(_2008, world_pos) + _1995.w;\n        float3 _2015 = _2000.xyz;\n        float _2020 = dot(_2015, world_pos) + _2000.w;\n        float3 _2022 = _2005.xyz;\n        float _2027 = dot(_2022, world_pos) + _2005.w;\n        bool _2032 = abs(_2013) > 0.5f;\n        bool _2040;\n        if (!_2032)\n        {\n            _2040 = abs(_2020) > 0.5f;\n        }\n        else\n        {\n            _2040 = _2032;\n        }\n        bool _2048;\n        if (!_2040)\n        {\n            _2048 = abs(_2027) > 0.5f;\n        }\n        else\n        {\n            _2048 = _2040;\n        }\n        if (_2048)\n        {\n            continue;\n        }\n        float _2063 = clamp(dot(geo_normal, normalize(_2022)) * _1980.z, 0.0f, 1.0f);\n        if (_2063 <= 0.0f)\n        {\n            continue;\n        }\n        float _2083 = (clamp((0.5f - abs(_2027)) * 10.0f, 0.0f, 1.0f) * _2063) * _1980.x;\n        float2 _2091 = float2(_2013 + 0.5f, 0.5f - _2020);\n        float2 _2101 = float2(dot(_2008, _1897), dot(_2015, _1897));\n        float2 _2111 = float2(dot(_2008, _1900), dot(_2015, _1900));\n        int param_8 = _1975 + 5;\n        float4 _2116 = fa_light_texel(param_8);\n        int param_9 = _1975 + 3;\n        float4 _2121 = fa_light_texel(param_9);\n        int param_10 = _1975 + 4;\n        float4 _2126 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2116.xyz;\n        bool _2136 = _2121.z > _2121.x;\n        if (_2136)\n        {\n            float4 param_11 = _2121;\n            float2 param_12 = _2091;\n            float2 param_13 = _1925;\n            float2 param_14 = _2101;\n            float2 param_15 = _2111;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1935 > 0.5f) && (_1935 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2162 = fa_dc_to_linear(param_16);\n                float4 _10560 = tx;\n                _10560.x = _2162.x;\n                _10560.y = _2162.y;\n                _10560.z = _2162.z;\n                tx = _10560;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2083 * tex_a) * _2116.w, 0.0f, 1.0f).xxx);\n        if (_2126.z > _2126.x)\n        {\n            float4 param_17 = _2126;\n            float2 param_18 = _2091;\n            float2 param_19 = _1925;\n            float2 param_20 = _2101;\n            float2 param_21 = _2111;\n            float4 _2206 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1935 > 1.5f)\n            {\n                float3 param_22 = _2206.xyz;\n                float3 _2216 = fa_dc_to_srgb(param_22);\n                _2210 = _2216;\n            }\n            else\n            {\n                _2210 = _2206.xyz;\n            }\n            float3 _2225 = (_2210 * 2.0f) - 1.0f.xxx;\n            float2 _2230 = _2225.xy * _1980.y;\n            float3 _2252 = (normalize(_2008) * _2230.x) + (normalize(_2015) * _2230.y);\n            float3 _2255 = normalize(normal);\n            normal = normalize(lerp(_2255, normalize((_2255 * max(_2225.z, 0.0500000007450580596923828125f)) + (_2252 - (_2255 * dot(_2255, _2252)))), clamp(_2083 * (_2136 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4855 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _4863 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _4866 = int(_4855);\n    int _4869 = int(_4863);\n    float _4879 = _4863 - float(_4869);\n    int _4934 = (_4866 * 9) + _4869;\n    int _4954 = ((_4866 + 1) * 9) + _4869;\n    return lerp(lerp(_4930[_4934], _4930[_4934 + 1], _4879), lerp(_4930[_4954], _4930[_4954 + 1], _4879), _4855 - float(_4866));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _10369 = false;\n    float _10370 = 1.0f;\n    float _10371 = 1.0f;\n    float _10372 = 1.0f;\n    float _10373 = 0.0f;\n    float _10374 = 0.0f;\n    float _10375 = 0.0f;\n    float _10376 = 0.0f;\n    float _10378 = 1.0f;\n    bool _10379 = false;\n    float3 _10380 = 0.0f.xxx;\n    float _10381 = 1.0f;\n    float _10382 = 1.0f;\n    float _10383 = 1.0f;\n    float _10384 = 0.0f;\n    float _10385 = 0.0f;\n    float3 _10386 = float3(1.0f, 0.0f, 0.0f);\n    float3 _10387 = float3(0.0f, 0.0f, 1.0f);\n    float _10388 = 1.0f;\n    float _10389 = 1.0f;\n    bool _10390 = false;\n    float _10391 = 0.0f;\n    float3 _10392 = float3(1.0f, 0.0f, 0.0f);\n    float _10393 = 0.0f;\n    float _10394 = 0.0f;\n    float3 _10395 = 1.0f.xxx;\n    float _10396 = 0.0f;\n    float _5014 = clamp(s.specular, 0.0f, 1.0f);\n    float _5018 = clamp(s.ior, 1.0f, 3.0f);\n    bool _5023 = (_5014 != 1.0f) || (_5018 != 1.5f);\n    bool _5032;\n    if (!_5023)\n    {\n        _5032 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _5032 = _5023;\n    }\n    if (_5032)\n    {\n        float _5040 = (_5018 - 1.0f) / (_5018 + 1.0f);\n        f0 = lerp(min((_5040 * _5040).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _5014, s.albedo, metallic.xxx);\n        _10370 = lerp(_5014, 1.0f, metallic);\n        _10369 = true;\n    }\n    float _5067 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_5067 > 0.0f)\n    {\n        float _5075 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _10373 = _5067;\n        _10374 = _5075;\n        float _5082 = _5075 * _5075;\n        _10375 = _5082;\n        _10376 = _5082 * _5082;\n        float _5094 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _10378 = _5094;\n        _10371 = 1.0f - (_5067 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5094, 0.0f, 1.0f), 5.0f))));\n        _10369 = true;\n    }\n    float3 _5113 = max(s.sheen_color, 0.0f.xxx);\n    float _5122 = max(_5113.x, max(_5113.y, _5113.z));\n    if (_5122 > 0.0f)\n    {\n        float _5130 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _10379 = true;\n        _10380 = _5113;\n        _10381 = _5130;\n        _10382 = _5130 * _5130;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _5130;\n        float _5147 = fa_sheen_albedo(param, param_1);\n        _10384 = _5147;\n        _10383 = 1.0f - min(_5122 * _5147, 1.0f);\n        _10369 = true;\n    }\n    _10372 = _10371 * _10383;\n    float _5166 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5166 != 0.0f)\n    {\n        float3 _5181 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5181;\n        if (dot(_5181, _5181) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5193 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5193.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5193.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5193.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5197 = t;\n        float3 _5198 = normalize(_5197);\n        t = _5198;\n        float3 _5223 = normalize((_5198 * cos(s.anisotropy_rotation)) + ((cross(n, _5198) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _10386 = _5223;\n        _10387 = cross(n, _5223);\n        float _5233 = roughness * roughness;\n        float _5239 = lerp(_5233, 1.0f, _5166 * _5166);\n        bool _5241 = _5166 > 0.0f;\n        _10388 = _5241 ? _5239 : _5233;\n        _10389 = _5241 ? _5233 : _5239;\n        _10385 = _5166;\n        _10369 = true;\n    }\n    float _5258 = clamp(s.hair, 0.0f, 1.0f);\n    if (_5258 > 0.0f)\n    {\n        float3 _5273 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5273;\n        if (dot(_5273, _5273) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5284 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_5284.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5284.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5284.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5288 = t_1;\n        float3 _5289 = normalize(_5288);\n        t_1 = _5289;\n        float3 _5298 = cross(n, _5289) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _10392 = normalize((t_1 * s.hair_flow.x) + (_5298 * s.hair_flow.y));\n        }\n        else\n        {\n            _10392 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5298 * sin(s.anisotropy_rotation)));\n        }\n        _10390 = true;\n        _10391 = _5258;\n        _10393 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _10394 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _10395 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _10396 = clamp(s.hair_wrap, 0.0f, 1.0f) * _5258;\n        _10369 = true;\n    }\n    FaLayers _10425 = { _10369, _10370, _10371, _10372, _10373, _10374, _10375, _10376, i.world_normal, _10378, _10379, _10380, _10381, _10382, _10383, _10384, _10385, _10386, _10387, _10388, _10389, _10390, _10391, _10392, _10393, _10394, _10395, _10396 };\n    return _10425;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4081_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4081_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_670_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4022 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4022;\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _4668 = (1.0f - _670_fa_rpa_tile.w) - _670_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _4673 = _670_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_4668 > 0.0005000000237487256526947021484375f)\n    {\n        if (_4673)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _670_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4668;\n            }\n        }\n        else\n        {\n            amb = _670_fa_ambient.xyz * _4668;\n        }\n    }\n    bool _4724 = _670_fa_rpa_tile.w > 0.0f;\n    if (_4724)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _670_fa_rpa_tile.xy;\n            float param_4 = _670_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _670_fa_rpa_tile.w);\n        }\n    }\n    bool _4755 = _670_fa_rpb_tile.w > 0.0f;\n    if (_4755)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _670_fa_rpb_tile.xy;\n            float param_7 = _670_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _670_fa_rpb_tile.w);\n        }\n    }\n    if ((_4673 || _4724) || _4755)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _4042 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _4045 = _4042.x;\n    float _4047 = _4042.z;\n    float2 e = float2(_4045, _4047);\n    if (_4042.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_4047)) * ((_4045 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_4045)) * ((_4047 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _8510 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _8515 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _8520 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _8525 = fa_light_texel(param_3);\n    bool _8528 = _8525.z < 0.5f;\n    bool _8536;\n    if (!_8528)\n    {\n        _8536 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _8536 = _8528;\n    }\n    if (_8536)\n    {\n        return 0.0f.xxx;\n    }\n    float _8543 = max(_8510.w, 9.9999997473787516355514526367188e-05f);\n    float3 _8546 = _8515.xyz;\n    float3 _8550 = _8510.xyz;\n    float3 _8554 = (fa_world_pos - _8550) / _8543.xxx;\n    float3 _8563 = min(_8554 + 0.5f.xxx, (_8546 - 0.5f.xxx) - _8554);\n    float _8572 = min(_8563.x, min(_8563.y, _8563.z));\n    if (!(_8572 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8587 = _8546 - 1.0f.xxx;\n    float3 _8588 = clamp(_8554, 0.0f.xxx, _8587);\n    float3 _8596 = min(floor(_8588), max(_8546 - 2.0f.xxx, 0.0f.xxx));\n    float3 _8600 = _8588 - _8596;\n    float3 _8611 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _8543));\n    int _8616 = int(_8520.y + 0.5f);\n    float _8621 = 0.3257350027561187744140625f * n.y;\n    float _8625 = 0.3257350027561187744140625f * n.z;\n    float _8629 = 0.3257350027561187744140625f * n.x;\n    float _8636 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _8643 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _8652 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _8659 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _8672 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _8679 = 8 + int(_8525.w);\n    float _8706;\n    float _8719;\n    float _8733;\n    for (int k = 0; k < _8679; k++)\n    {\n        float _8692 = float(k & 1);\n        float _8696 = float((k >> 1) & 1);\n        float _8700 = float((k >> 2) & 1);\n        if (_8692 > 0.5f)\n        {\n            _8706 = _8600.x;\n        }\n        else\n        {\n            _8706 = 1.0f - _8600.x;\n        }\n        if (_8696 > 0.5f)\n        {\n            _8719 = _8600.y;\n        }\n        else\n        {\n            _8719 = 1.0f - _8600.y;\n        }\n        if (_8700 > 0.5f)\n        {\n            _8733 = _8600.z;\n        }\n        else\n        {\n            _8733 = 1.0f - _8600.z;\n        }\n        float _8743 = (_8706 * _8719) * _8733;\n        if (!(_8743 > 0.0f))\n        {\n            continue;\n        }\n        float3 _8756 = min(_8596 + float3(_8692, _8696, _8700), _8587);\n        int _8776 = int(((_8520.x + _8756.x) + (_8515.x * (_8756.y + (_8515.y * _8756.z)))) + 0.5f);\n        float2 _8791 = float2(float(_8776 % _8616) * 10.0f, 1024.0f + (float(_8776 / _8616) * 11.0f));\n        float2 param_4 = _8791 + float2(9.5f, 10.5f);\n        float4 _8799 = fa_gi_fetch(param_4);\n        bool _8802 = _8799.y < 0.5f;\n        bool _8811;\n        if (!_8802)\n        {\n            _8811 = _8799.x > _8525.y;\n        }\n        else\n        {\n            _8811 = _8802;\n        }\n        if (_8811)\n        {\n            continue;\n        }\n        float3 _8823 = _8611 - (_8550 + (_8756 * _8543));\n        float _8826 = length(_8823);\n        float3 _8832 = _8823 / max(_8826, 9.9999997473787516355514526367188e-05f).xxx;\n        float _8842 = max(9.9999997473787516355514526367188e-05f, (dot(-_8832, n) + 1.0f) * 0.5f);\n        float w = _8743 * (_8842 * _8842);\n        float3 param_5 = _8832;\n        float2 param_6 = (_8791 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _8861 = fa_gi_fetch(param_6);\n        float _8868 = _8826 / max(_8520.z, 9.9999997473787516355514526367188e-05f);\n        float _8871 = _8861.x;\n        if (_8868 > _8871)\n        {\n            float _8884 = max(_8861.y - (_8871 * _8871), 0.0f);\n            float _8889 = _8868 - _8871;\n            float _8898 = _8884 / max(_8884 + (_8889 * _8889), 9.9999999600419720025001879548654e-13f);\n            w *= ((_8898 * _8898) * _8898);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _8791 + float2(0.5f, 10.5f);\n        float2 param_8 = _8791 + float2(1.5f, 10.5f);\n        float2 param_9 = _8791 + float2(2.5f, 10.5f);\n        float2 param_10 = _8791 + float2(3.5f, 10.5f);\n        float2 param_11 = _8791 + float2(4.5f, 10.5f);\n        float2 param_12 = _8791 + float2(5.5f, 10.5f);\n        float2 param_13 = _8791 + float2(6.5f, 10.5f);\n        float2 param_14 = _8791 + float2(7.5f, 10.5f);\n        float2 param_15 = _8791 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _8621)) + (fa_gi_fetch(param_9).xyz * _8625)) + (fa_gi_fetch(param_10).xyz * _8629)) + (fa_gi_fetch(param_11).xyz * _8636)) + (fa_gi_fetch(param_12).xyz * _8643)) + (fa_gi_fetch(param_13).xyz * _8652)) + (fa_gi_fetch(param_14).xyz * _8659)) + (fa_gi_fetch(param_15).xyz * _8672)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_8572 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _9023;\n    if (_670_fa_gi.z > 0.5f)\n    {\n        _9023 = _8525.x;\n    }\n    else\n    {\n        _9023 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_8520.w * _9023);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    float3 _9047 = normalize(_670_fa_camera_pos.xyz - fa_world_pos);\n    int _9052 = int(_670_fa_gi.x + 0.5f);\n    int _9057 = int(_670_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _9057) && (k < 8); k++)\n    {\n        int param = _9052 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9047;\n        float3 _9082 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9087 = param_3 * left;\n        acc += (_9082 * _9087);\n        left -= _9087;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_670_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _9116 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9116;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_670_fa_gi_px.x > 0.5f)\n    {\n        float4 _9158 = float4(fa_world_pos, 1.0f);\n        float2 _9177 = float2(dot(_670_fa_ct_vpx, _9158), dot(_670_fa_ct_vpy, _9158)) / max(dot(_670_fa_ct_vpw, _9158), 9.9999997473787516355514526367188e-05f).xx;\n        float _9186;\n        if (_670_fa_ct_a.y > 0.5f)\n        {\n            _9186 = (_9177.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _9186 = 0.5f - (_9177.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_9177.x * 0.5f) + 0.5f, _9186) * _670_fa_ct_a.zw), int2(0, 0), int2(_670_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_670_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _670_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_670_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_670_fa_cl_info.x) + int(_670_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_670_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6829;\n    if (fa_lm.z > 0.5f)\n    {\n        _6829 = 0.0f;\n    }\n    else\n    {\n        _6829 = 1.0f - clamp(_670_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _6840 = _6829 < 1.0f;\n    bool _6846;\n    if (_6840)\n    {\n        int param = li;\n        _6846 = fa_light_baked(param);\n    }\n    else\n    {\n        _6846 = _6840;\n    }\n    return _6846 ? _6829 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _738_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _738_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _857 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _870 = (c - (ru * hx)) - p;\n        float3 _876 = ru * (2.0f * hx);\n        float _882 = max(dot(_876, _876), 9.9999999392252902907785028219223e-09f);\n        float _886 = dot(_870, _876);\n        float t = clamp((-_886) / _882, 0.0f, 1.0f);\n        if (_857)\n        {\n            float _901 = dot(r, _876);\n            float _907 = _882 - (_901 * _901);\n            if (abs(_907) > (9.9999997473787516355514526367188e-06f * _882))\n            {\n                t = clamp(((dot(r, _870) * _901) - _886) / _907, 0.0f, 1.0f);\n            }\n        }\n        return (p + _870) + (_876 * t);\n    }\n    float3 q = p;\n    float _939 = dot(r, axis);\n    bool _947;\n    if (_857)\n    {\n        _947 = abs(_939) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _947 = _857;\n    }\n    if (_947)\n    {\n        float _957 = dot(c - p, axis) / _939;\n        if (_957 > 0.0f)\n        {\n            q = p + (r * _957);\n        }\n    }\n    float3 _970 = q - c;\n    float2 xy = float2(dot(_970, ru), dot(_970, uu));\n    if (shape > 0.5f)\n    {\n        float _985 = length(xy);\n        if (_985 > hx)\n        {\n            xy *= (hx / _985);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _619 = abs(d);\n    float _621 = _619.x;\n    float _623 = _619.y;\n    bool _624 = _621 >= _623;\n    bool _632;\n    if (_624)\n    {\n        _632 = _621 >= _619.z;\n    }\n    else\n    {\n        _632 = _624;\n    }\n    int _633;\n    if (_632)\n    {\n        _633 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _647;\n        if (_623 >= _619.z)\n        {\n            _647 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _647 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _633 = _647;\n    }\n    return _633;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _777 = dot(d, right);\n    float _781 = dot(d, up);\n    float _792;\n    if (((_777 * _777) + (_781 * _781)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _792 = atan2(_781, _777) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _792 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_792 - floor(_792)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1023 = fa_light_base(param);\n    bool _1027 = _670_fa_ambient.w > 4.5f;\n    int param_1 = _1023;\n    float4 _1031 = fa_light_texel(param_1);\n    int param_2 = _1023 + 1;\n    float4 _1036 = fa_light_texel(param_2);\n    float _1039 = _1036.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1051 = _1027 && (_1039 > 2.5f);\n    fa_light_is_area = _1051;\n    bool _1053 = _1039 < 0.5f;\n    float3 l;\n    if (_1053)\n    {\n        l = normalize(_1031.xyz);\n        if (_1027)\n        {\n            int param_3 = _1023 + 6;\n            float4 _1067 = fa_light_texel(param_3);\n            if (_1067.z > 0.5f)\n            {\n                int param_4 = _1023 + 4;\n                float4 _1077 = fa_light_texel(param_4);\n                int param_5 = _1023 + 5;\n                float4 _1082 = fa_light_texel(param_5);\n                float2 param_6 = _1067.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1077.xyz) * _1077.w, (-dot(world_pos, _1082.xyz)) * _1082.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1112 = _1031.xyz;\n        float3 _1114 = _1112 - world_pos;\n        float3 to_light = _1114;\n        float _1117 = length(_1114);\n        float reach = _1117;\n        bool front = true;\n        if (_1051)\n        {\n            int param_8 = _1023 + 7;\n            reach = max(_1117 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1023 + 4;\n            float4 _1141 = fa_light_texel(param_9);\n            int param_10 = _1023 + 5;\n            float4 _1146 = fa_light_texel(param_10);\n            int param_11 = _1023 + 6;\n            float4 _1151 = fa_light_texel(param_11);\n            float _1152 = _1151.w;\n            int param_12 = _1023 + 2;\n            float3 _1159 = normalize(fa_light_texel(param_12).xyz);\n            bool _1161 = _1152 > 1.5f;\n            bool _1169;\n            if (!_1161)\n            {\n                _1169 = dot(_1159, to_light) < 0.0f;\n            }\n            else\n            {\n                _1169 = _1161;\n            }\n            front = _1169;\n            float3 r = 0.0f.xxx;\n            float3 _1178 = _670_fa_camera_pos.xyz - world_pos;\n            bool _1182 = dot(n, n) > 0.5f;\n            bool _1190;\n            if (_1182)\n            {\n                _1190 = dot(_1178, _1178) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1190 = _1182;\n            }\n            if (_1190)\n            {\n                r = reflect(-normalize(_1178), normalize(n));\n            }\n            float3 param_13 = _1112;\n            float3 param_14 = _1159;\n            float3 param_15 = _1141.xyz;\n            float3 param_16 = _1146.xyz;\n            float param_17 = _1141.w;\n            float param_18 = _1146.w;\n            float param_19 = _1152;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1226 = length(to_light);\n        dist = _1226;\n        l = to_light / max(_1226, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1240 = reach / max(_1031.w, 0.001000000047497451305389404296875f);\n        float _1246 = clamp(1.0f - (_1240 * _1240), 0.0f, 1.0f);\n        float _1248;\n        if (front)\n        {\n            _1248 = _1246 * _1246;\n        }\n        else\n        {\n            _1248 = 0.0f;\n        }\n        atten = _1248;\n        bool _1259 = _1039 < 2.5f;\n        if ((_1039 > 1.5f) && _1259)\n        {\n            int param_22 = _1023 + 2;\n            float4 _1267 = fa_light_texel(param_22);\n            float _1277 = _1267.w;\n            int param_23 = _1023 + 3;\n            float4 _1282 = fa_light_texel(param_23);\n            float _1283 = _1282.x;\n            float cos_inner = _1283;\n            if (_1283 > 1.5f)\n            {\n                cos_inner = lerp(_1277, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1277, cos_inner, dot(-l, normalize(_1267.xyz)));\n        }\n        if (_1027 && (_1039 < 1.5f))\n        {\n            int param_24 = _1023 + 6;\n            float4 _1307 = fa_light_texel(param_24);\n            if (_1307.z > 0.5f)\n            {\n                float3 _1315 = -to_light;\n                int param_25 = _1023 + 4;\n                int param_26 = _1023 + 5;\n                float3 _1329 = fa_light_texel(param_25).xyz;\n                float3 _1333 = fa_light_texel(param_26).xyz;\n                float3 _1342 = float3(dot(_1315, _1329), dot(_1315, _1333), dot(_1315, cross(_1329, _1333)));\n                float3 param_27 = _1342;\n                int _1346 = fa_cube_face(param_27);\n                int param_28 = _1346;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1373 = float2(dot(_1342, cross(param_29, param_30)), dot(_1342, param_30)) / max(dot(_1342, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1377 = _1346 / 3;\n                float2 param_31 = _1307.xy + (float2(float(_1346 - (_1377 * 3)), float(_1377)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1373.x), 0.5f - (0.5f * _1373.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1023 + 7;\n            float4 _1407 = fa_light_texel(param_33);\n            if (_1407.z > 0.5f)\n            {\n                int param_34 = _1023 + 2;\n                int param_35 = _1023 + 4;\n                int param_36 = _1023 + 5;\n                float2 param_37 = _1407.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1027 && _1259)\n            {\n                int param_42 = _1023 + 6;\n                float4 _1454 = fa_light_texel(param_42);\n                int param_43 = _1023 + 7;\n                float4 _1459 = fa_light_texel(param_43);\n                bool _1462 = _1454.z > 0.5f;\n                bool _1469;\n                if (!_1462)\n                {\n                    _1469 = _1459.z > 0.5f;\n                }\n                else\n                {\n                    _1469 = _1462;\n                }\n                if (_1469)\n                {\n                    int param_44 = _1023 + 2;\n                    float4 _1476 = fa_light_texel(param_44);\n                    float3 _1480 = normalize(_1476.xyz);\n                    int param_45 = _1023 + 4;\n                    float4 _1485 = fa_light_texel(param_45);\n                    int param_46 = _1023 + 5;\n                    float4 _1490 = fa_light_texel(param_46);\n                    if (_1462)\n                    {\n                        float3 _1498 = -to_light;\n                        float _1505 = _1476.w;\n                        float _1521 = 0.5f / max(dot(_1498, _1480) * (sqrt(max(1.0f - (_1505 * _1505), 0.0f)) / max(_1505, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1454.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1498, _1485.xyz) * _1521), 0.5f - (dot(_1498, _1490.xyz) * _1521));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1459.z > 0.5f)\n                    {\n                        float2 param_49 = _1459.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1480;\n                        float3 param_52 = _1485.xyz;\n                        float3 param_53 = _1490.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _10357 = _1036.xyz * atten;\n    if (_1027)\n    {\n        _10357 *= fa_light_tint;\n    }\n    int _1590;\n    if (_1053)\n    {\n        _1590 = 0;\n    }\n    else\n    {\n        _1590 = ((_1039 > 1.5f) && (_1039 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _10368 = { l, _10357, atten, 1.0f, dist, _1590 };\n    return _10368;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2322;\n    if (i == 0)\n    {\n        _2322 = _2332_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2338;\n        if (i == 1)\n        {\n            _2338 = _2332_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2346;\n            if (i == 2)\n            {\n                _2346 = _2332_fa_shadow_split.z;\n            }\n            else\n            {\n                _2346 = _2332_fa_shadow_split.w;\n            }\n            _2338 = _2346;\n        }\n        _2322 = _2338;\n    }\n    return _2322;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2379 = fa_shadow_depth(param, param_1);\n    float _2383;\n    if (conv.x < 0.5f)\n    {\n        _2383 = _2379;\n    }\n    else\n    {\n        _2383 = (conv.y * conv.z) / (conv.z - (_2379 * (conv.z - conv.y)));\n    }\n    return _2383;\n}\n\nfloat fa_shadow_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2429 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2435 = float2(cos(_2429), sin(_2429));\n    float2 dir = _2435;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2444;\n        if (k < 0.0f)\n        {\n            _2444 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2444 = k;\n        }\n        float _2463 = clamp((_2444 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2482 = sqrt((float(i) + 0.5f) * 0.0625f) * _2463;\n            float2 param_3 = uv + (dir * (_2332_fa_shadow_bias.zw * _2482));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2496 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2496 < (zr - (_2482 * plane)))\n            {\n                sum += _2496;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2524 = sum / cnt;\n        float _2534;\n        if (k < 0.0f)\n        {\n            _2534 = (-k) / max(_2524, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2534 = k;\n        }\n        radius = clamp(((max(zr - _2524, 0.0f) * unit) * _2534) / texel_m, 1.5f, 16.0f);\n        dir = _2435;\n    }\n    float lit = 0.0f;\n    int _2560 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2560; i_1++)\n    {\n        float _2579 = sqrt((float(i_1) + 0.5f) / float(_2560)) * radius;\n        float2 param_7 = uv + (dir * (_2332_fa_shadow_bias.zw * _2579));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2579 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2560);\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2625 = max(_2332_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2630 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2636 = sqrt(1.0f - (_2630 * _2630));\n    float _2644 = min(_2636 / max(_2630, 0.20000000298023223876953125f), 4.0f);\n    float _2649;\n    if (_2332_fa_shadow_bias.y > 0.0f)\n    {\n        _2649 = _2332_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2649 = 1.5f * _2332_fa_shadow_info[ci].x;\n    }\n    float4 _2674 = mul(float4(world + (n * (_2649 * _2636)), 1.0f), _2332_fa_shadow_mat[ci]);\n    float _2681 = _2674.x;\n    bool _2684 = _2681 < _2332_fa_shadow_rect[ci].x;\n    bool _2693;\n    if (!_2684)\n    {\n        _2693 = _2681 > _2332_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2693 = _2684;\n    }\n    bool _2702;\n    if (!_2693)\n    {\n        _2702 = _2674.y < _2332_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2702 = _2693;\n    }\n    bool _2711;\n    if (!_2702)\n    {\n        _2711 = _2674.y > _2332_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2711 = _2702;\n    }\n    bool _2718;\n    if (!_2711)\n    {\n        _2718 = _2674.z > 1.0f;\n    }\n    else\n    {\n        _2718 = _2711;\n    }\n    if (_2718)\n    {\n        return -1.0f;\n    }\n    float _2726;\n    if (_2332_fa_shadow_bias.x > 0.0f)\n    {\n        _2726 = _2332_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2726 = 1.5f * _2332_fa_shadow_info[ci].x;\n    }\n    float2 param = _2674.xy;\n    float4 param_1 = _2332_fa_shadow_rect[ci];\n    float param_2 = _2674.z - ((_2726 * (1.0f + (0.5f * _2644))) / _2625);\n    float param_3 = _2332_fa_shadow_info[ci].x;\n    float param_4 = _2625;\n    float param_5 = _2625 * 0.25f;\n    float param_6 = ((_2332_fa_shadow_info[ci].x * min(_2644, 3.0f)) * 0.5f) / _2625;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2332_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2332_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_670_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3104 = int(_2332_fa_shadow_cfg.x + 0.5f);\n    if (_3104 < 1)\n    {\n        return 1.0f;\n    }\n    float _3119 = dot(world - _2332_fa_shadow_eye.xyz, _2332_fa_shadow_fwd.xyz);\n    int param = _3104 - 1;\n    if (_3119 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _3131 = _3104 > 1;\n    bool _3138;\n    if (_3131)\n    {\n        _3138 = _3119 > _2332_fa_shadow_split.x;\n    }\n    else\n    {\n        _3138 = _3131;\n    }\n    if (_3138)\n    {\n        ci = 1;\n    }\n    bool _3142 = _3104 > 2;\n    bool _3149;\n    if (_3142)\n    {\n        _3149 = _3119 > _2332_fa_shadow_split.y;\n    }\n    else\n    {\n        _3149 = _3142;\n    }\n    if (_3149)\n    {\n        ci = 2;\n    }\n    bool _3153 = _3104 > 3;\n    bool _3160;\n    if (_3153)\n    {\n        _3160 = _3119 > _2332_fa_shadow_split.z;\n    }\n    else\n    {\n        _3160 = _3153;\n    }\n    if (_3160)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3171 = min(_3104, 4);\n    float _3212;\n    for (int c = ci; c < _3171; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3191 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3191;\n            break;\n        }\n        if (_3191 < 0.0f)\n        {\n            continue;\n        }\n        s = _3191;\n        ci = c;\n        if (_2332_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3212 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3212 = _2332_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3231 = _2332_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3212, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_3119 - (fa_shadow_split_at(param_7) - _3231)) / _3231, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3263;\n        if ((ci + 1) < _3104)\n        {\n            _3263 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3263 = 1.0f;\n        }\n        s = lerp(s, _3263, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _3371 = _670_fa_ct_b.y > 0.5f;\n    bool _3377;\n    if (_3371)\n    {\n        _3377 = _670_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3377 = _3371;\n    }\n    if (_3377)\n    {\n        float _3391 = dot(_670_fa_ct_fwd.xyz, fa_world_pos) + _670_fa_ct_fwd.w;\n        float4 _3399 = float4(fa_world_pos, 1.0f);\n        float _3405 = dot(_670_fa_ct_vpw, _3399);\n        if (_3405 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3424 = float2(dot(_670_fa_ct_vpx, _3399), dot(_670_fa_ct_vpy, _3399)) / _3405.xx;\n            float _3429 = (_3424.x * 0.5f) + 0.5f;\n            float _3433;\n            if (_670_fa_ct_a.y > 0.5f)\n            {\n                _3433 = (_3424.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3433 = 0.5f - (_3424.y * 0.5f);\n            }\n            bool _3449 = _3429 >= 0.0f;\n            bool _3455;\n            if (_3449)\n            {\n                _3455 = _3429 < 1.0f;\n            }\n            else\n            {\n                _3455 = _3449;\n            }\n            bool _3461;\n            if (_3455)\n            {\n                _3461 = _3433 >= 0.0f;\n            }\n            else\n            {\n                _3461 = _3455;\n            }\n            bool _3467;\n            if (_3461)\n            {\n                _3467 = _3433 < 1.0f;\n            }\n            else\n            {\n                _3467 = _3461;\n            }\n            if (_3467)\n            {\n                float4 _3492 = fa_screen_tex.Load(int3(clamp(int2(float2(_3429, _3433) * _670_fa_ct_a.zw), int2(0, 0), int2(_670_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3495 = _3492.w > 0.5f;\n                bool _3511;\n                if (_3495)\n                {\n                    _3511 = abs(_3391 - _3492.x) <= (((0.00200000009499490261077880859375f * _3391) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3511 = _3495;\n                }\n                if (_3511)\n                {\n                    rt_hit = true;\n                    rt_vis = _3492.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3518 = !rt_hit;\n    bool _3525;\n    if (!_3518)\n    {\n        _3525 = _670_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3525 = _3518;\n    }\n    if (_3525)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3541;\n        if (_670_fa_ct_b.z > 0.5f)\n        {\n            _3541 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3541 = rt_vis;\n        }\n        return _3541;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _3564 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _3567 = _3564.w > 0.5f;\n    bool _3577;\n    if (_3567)\n    {\n        _3577 = abs(d - _3564.x) <= tol;\n    }\n    else\n    {\n        _3577 = _3567;\n    }\n    if (_3577)\n    {\n        best = min(best, mod(floor(_3564.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2784 = _670_fa_pbr.z < 0.5f;\n    bool _2791;\n    if (!_2784)\n    {\n        _2791 = _2332_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2791 = _2784;\n    }\n    if (_2791)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2332_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2804 = fa_light_texel(param);\n    float _2805 = _2804.x;\n    if (_2805 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2814 = int(_2805 + 0.5f);\n    int param_1 = _2814;\n    float4 _2818 = fa_light_texel(param_1);\n    int param_2 = _2814 + 1;\n    float4 _2823 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2826 = _2818.y;\n    if (_2826 > 0.0f)\n    {\n        float _2843 = 1.0f - smoothstep(0.75f * _2826, _2826, length(world - _2332_fa_shadow_eye.xyz));\n        fade = _2843;\n        if (_2843 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2818.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2867 = (_2814 + 2) + (face * 6);\n    int param_4 = _2867;\n    int param_5 = _2867 + 1;\n    int param_6 = _2867 + 3;\n    float4 _2881 = fa_light_texel(param_6);\n    int param_7 = _2867 + 4;\n    float4 _2886 = fa_light_texel(param_7);\n    int param_8 = _2867 + 5;\n    float4 _2891 = fa_light_texel(param_8);\n    float _2903 = _2891.x * max(dot(_2881, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2908 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2931 = clamp(dot(n, _2881.xyz), -1.0f, 1.0f);\n    float _2950 = min(sqrt(1.0f - (_2931 * _2931)) / max(abs(dot(n, world - lpos)) / max(dot(_2881, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _2953 = _2823.y;\n    float _2955;\n    if (_2953 > 0.0f)\n    {\n        _2955 = _2953;\n    }\n    else\n    {\n        _2955 = 1.5f * _2903;\n    }\n    float4 _2975 = float4(world + (n * (_2955 * sqrt(1.0f - (_2908 * _2908)))), 1.0f);\n    float _2979 = dot(_2881, _2975);\n    float _2982 = _2891.y;\n    if (_2979 < _2982)\n    {\n        return 1.0f;\n    }\n    float2 _2997 = float2(dot(fa_light_texel(param_4), _2975), dot(fa_light_texel(param_5), _2975)) / _2979.xx;\n    float _2999 = _2997.x;\n    bool _3002 = _2999 < _2886.x;\n    bool _3011;\n    if (!_3002)\n    {\n        _3011 = _2999 > _2886.z;\n    }\n    else\n    {\n        _3011 = _3002;\n    }\n    bool _3020;\n    if (!_3011)\n    {\n        _3020 = _2997.y < _2886.y;\n    }\n    else\n    {\n        _3020 = _3011;\n    }\n    bool _3029;\n    if (!_3020)\n    {\n        _3029 = _2997.y > _2886.w;\n    }\n    else\n    {\n        _3029 = _3020;\n    }\n    if (_3029)\n    {\n        return 1.0f;\n    }\n    float _3035 = _2823.x;\n    float _3037;\n    if (_3035 > 0.0f)\n    {\n        _3037 = _3035;\n    }\n    else\n    {\n        _3037 = 1.5f * _2903;\n    }\n    float2 param_9 = _2997;\n    float4 param_10 = _2886;\n    float param_11 = _2979 - (_3037 * (1.0f + (0.5f * _2950)));\n    float param_12 = _2903;\n    float param_13 = 1.0f;\n    float param_14 = _2891.z * 0.25f;\n    float param_15 = (_2903 * min(_2950, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _2982, _2891.z);\n    int param_17 = int(_2818.z + 0.5f);\n    float param_18 = _2818.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _3597 = _670_fa_ct_b.w > 0.5f;\n    bool _3603;\n    if (_3597)\n    {\n        _3603 = _670_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3603 = _3597;\n    }\n    bool _3609;\n    if (_3603)\n    {\n        _3609 = _2332_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3609 = _3603;\n    }\n    if (_3609)\n    {\n        int param = (int(_2332_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3621 = fa_light_texel(param);\n        float _3622 = _3621.z;\n        if (_3622 > 0.5f)\n        {\n            traced = true;\n            float _3635 = dot(_670_fa_ct_fwd.xyz, world) + _670_fa_ct_fwd.w;\n            float _3641 = ((0.00200000009499490261077880859375f * _3635) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _3647 = float4(world, 1.0f);\n            float _3652 = dot(_670_fa_ct_vpw, _3647);\n            if (_3652 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3669 = float2(dot(_670_fa_ct_vpx, _3647), dot(_670_fa_ct_vpy, _3647)) / _3652.xx;\n                float _3674 = (_3669.x * 0.5f) + 0.5f;\n                float _3678;\n                if (_670_fa_ct_a.y > 0.5f)\n                {\n                    _3678 = (_3669.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3678 = 0.5f - (_3669.y * 0.5f);\n                }\n                bool _3694 = _3674 >= 0.0f;\n                bool _3700;\n                if (_3694)\n                {\n                    _3700 = _3674 < 1.0f;\n                }\n                else\n                {\n                    _3700 = _3694;\n                }\n                bool _3706;\n                if (_3700)\n                {\n                    _3706 = _3678 >= 0.0f;\n                }\n                else\n                {\n                    _3706 = _3700;\n                }\n                bool _3712;\n                if (_3706)\n                {\n                    _3712 = _3678 < 1.0f;\n                }\n                else\n                {\n                    _3712 = _3706;\n                }\n                if (_3712)\n                {\n                    int2 _3719 = int2(_670_fa_ct_a.zw);\n                    int2 _3730 = clamp(int2(float2(_3674, _3678) * _670_fa_ct_a.zw), int2(0, 0), _3719 - int2(1, 1));\n                    float _3734;\n                    if (_3622 < 1.5f)\n                    {\n                        _3734 = 1.0f;\n                    }\n                    else\n                    {\n                        _3734 = (_3622 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3749 = fa_screen_tex.Load(int3(_3730, 0));\n                    bool _3752 = _3749.w > 0.5f;\n                    bool _3762;\n                    if (_3752)\n                    {\n                        _3762 = abs(_3635 - _3749.x) <= _3641;\n                    }\n                    else\n                    {\n                        _3762 = _3752;\n                    }\n                    if (_3762)\n                    {\n                        best = mod(floor(_3749.z / _3734), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3730 + int2(-1, -1);\n                        int2 param_2 = _3719;\n                        float param_3 = _3635;\n                        float param_4 = _3641;\n                        float param_5 = _3734;\n                        float param_6 = best;\n                        float _3788 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3788;\n                        int2 param_7 = _3730 + int2(0, -1);\n                        int2 param_8 = _3719;\n                        float param_9 = _3635;\n                        float param_10 = _3641;\n                        float param_11 = _3734;\n                        float param_12 = _3788;\n                        float _3803 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3803;\n                        int2 param_13 = _3730 + int2(1, -1);\n                        int2 param_14 = _3719;\n                        float param_15 = _3635;\n                        float param_16 = _3641;\n                        float param_17 = _3734;\n                        float param_18 = _3803;\n                        float _3818 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3818;\n                        int2 param_19 = _3730 + int2(-1, 0);\n                        int2 param_20 = _3719;\n                        float param_21 = _3635;\n                        float param_22 = _3641;\n                        float param_23 = _3734;\n                        float param_24 = _3818;\n                        float _3833 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3833;\n                        int2 param_25 = _3730 + int2(1, 0);\n                        int2 param_26 = _3719;\n                        float param_27 = _3635;\n                        float param_28 = _3641;\n                        float param_29 = _3734;\n                        float param_30 = _3833;\n                        float _3848 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3848;\n                        int2 param_31 = _3730 + int2(-1, 1);\n                        int2 param_32 = _3719;\n                        float param_33 = _3635;\n                        float param_34 = _3641;\n                        float param_35 = _3734;\n                        float param_36 = _3848;\n                        float _3863 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3863;\n                        int2 param_37 = _3730 + int2(0, 1);\n                        int2 param_38 = _3719;\n                        float param_39 = _3635;\n                        float param_40 = _3641;\n                        float param_41 = _3734;\n                        float param_42 = _3863;\n                        float _3878 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3878;\n                        int2 param_43 = _3730 + int2(1, 1);\n                        int2 param_44 = _3719;\n                        float param_45 = _3635;\n                        float param_46 = _3641;\n                        float param_47 = _3734;\n                        float param_48 = _3878;\n                        float _3893 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3893;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _3896 = !traced;\n    bool _3903;\n    if (!_3896)\n    {\n        _3903 = _670_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3903 = _3896;\n    }\n    if (_3903)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6043 = _670_fa_ct_a.x < 0.5f;\n    bool _6050;\n    if (!_6043)\n    {\n        _6050 = _2332_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6050 = _6043;\n    }\n    if (_6050)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2332_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6063 = fa_light_texel(param);\n    float _6064 = _6063.y;\n    float len = _6064;\n    if (_6064 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6076 = length(world - _670_fa_camera_pos.xyz);\n    float _6085 = 1.0f - smoothstep(0.5f * _670_fa_ct_b.x, _670_fa_ct_b.x, _6076);\n    if (_6085 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6091 = len;\n    float _6094 = min(_6091, 0.89999997615814208984375f * dist);\n    len = _6094;\n    float _6099 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6076);\n    float _6104 = _6099 + (0.5f * _6094);\n    float3 _6110 = world + (gn * _6099);\n    float _6112 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6173;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6127 = (float(k) + _6112) * 0.083333335816860198974609375f;\n        float3 _6135 = _6110 + (l * (_6127 * len));\n        float4 _6141 = float4(_6135, 1.0f);\n        float _6146 = dot(_670_fa_ct_vpw, _6141);\n        if (_6146 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6164 = float2(dot(_670_fa_ct_vpx, _6141), dot(_670_fa_ct_vpy, _6141)) / _6146.xx;\n        float _6168 = _6164.x * 0.5f;\n        float _6169 = _6168 + 0.5f;\n        if (_670_fa_ct_a.y > 0.5f)\n        {\n            _6173 = (_6164.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6173 = 0.5f - (_6164.y * 0.5f);\n        }\n        bool _6189 = _6169 < 0.0f;\n        bool _6196;\n        if (!_6189)\n        {\n            _6196 = _6169 >= 1.0f;\n        }\n        else\n        {\n            _6196 = _6189;\n        }\n        bool _6203;\n        if (!_6196)\n        {\n            _6203 = _6173 < 0.0f;\n        }\n        else\n        {\n            _6203 = _6196;\n        }\n        bool _6210;\n        if (!_6203)\n        {\n            _6210 = _6173 >= 1.0f;\n        }\n        else\n        {\n            _6210 = _6203;\n        }\n        if (_6210)\n        {\n            break;\n        }\n        float4 _6234 = fa_screen_tex.Load(int3(clamp(int2(float2(_6169, _6173) * _670_fa_ct_a.zw), int2(0, 0), int2(_670_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6234.w < 0.5f)\n        {\n            continue;\n        }\n        float _6252 = (dot(_670_fa_ct_fwd.xyz, _6135) + _670_fa_ct_fwd.w) - _6234.x;\n        if ((_6252 > _6099) && (_6252 < _6104))\n        {\n            occ = max(occ, (1.0f - (_6127 * _6127)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6169, 0.5f - _6168), min(_6173, 1.0f - _6173))));\n        }\n    }\n    return 1.0f - (occ * _6085);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _6914 = fa_baked_keep(param);\n    if (_6914 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _10438 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _10438;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6940 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _10440 = _6940.color;\n    float _10441 = _6940.attenuation;\n    float _10442 = _6940.shadow;\n    bool _6943 = _6940.type == 0;\n    if (_6943 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6940.direction;\n        float _6954 = fa_shadow_factor(param_5, param_6);\n        _10442 = _6954;\n        _10440 *= _6954;\n    }\n    else\n    {\n        bool _6965 = _6940.type != 0;\n        bool _6971;\n        if (_6965)\n        {\n            _6971 = _10441 > 0.0f;\n        }\n        else\n        {\n            _6971 = _6965;\n        }\n        if (_6971)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6940.direction;\n            float _6990 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10442 = _6990;\n            _10440 *= _6990;\n        }\n    }\n    bool _7000 = _670_fa_ct_a.x > 0.5f;\n    bool _7006;\n    if (_7000)\n    {\n        _7006 = _10441 > 0.0f;\n    }\n    else\n    {\n        _7006 = _7000;\n    }\n    if (_7006)\n    {\n        float _7013;\n        if (_6943)\n        {\n            _7013 = 1000000000.0f;\n        }\n        else\n        {\n            _7013 = _6940._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6940.direction;\n        float param_18 = _7013;\n        float _7031 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10442 *= _7031;\n        _10440 *= _7031;\n    }\n    float _7044 = _10441;\n    float _7045 = _7044 * _6914;\n    _10441 = _7045;\n    float3 _7049 = _10440;\n    float3 _7050 = _7049 * _6914;\n    _10440 = _7050;\n    LightSample _10457 = { _6940.direction, _7050, _7045, _10442, _6940._distance, _6940.type };\n    return _10457;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _7084 = v - (n * dot(v, n));\n    float3 t = _7084;\n    float _7088 = dot(_7084, _7084);\n    float l2 = _7088;\n    if (_7088 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _7098;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _7098 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _7098 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _7098;\n        l2 = dot(_7098, _7098);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _7485;\n    if ((j == 0) || (j == 7))\n    {\n        _7485 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7495;\n        if ((j == 3) || (j == 4))\n        {\n            _7495 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7495 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7485 = _7495;\n    }\n    float _7516;\n    if ((j == 1) || (j == 2))\n    {\n        _7516 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7525;\n        if ((j == 5) || (j == 6))\n        {\n            _7525 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7525 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7516 = _7525;\n    }\n    return (pc + (ex * _7485)) + (ey * _7516);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _7133 = dot(a, a);\n    float _7137 = dot(b, b);\n    if ((_7133 < 1.0000000195414813782625560981111e-24f) || (_7137 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7151 = a * rsqrt(_7133);\n    float3 _7156 = b * rsqrt(_7137);\n    float _7160 = dot(_7151, _7156);\n    float _7163 = abs(_7160);\n    float g = (((((((((((0.0416471660137176513671875f * _7163) - 0.1924748718738555908203125f) * _7163) + 0.4179156124591827392578125f) * _7163) - 0.616057217121124267578125f) * _7163) + 0.777722418308258056640625f) * _7163) - 0.999542415142059326171875f) * _7163) + 1.570791721343994140625f;\n    if (_7160 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_7160 * _7160), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_7151, _7156) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _7220 = a.z > 0.0f;\n    bool _7224 = b.z > 0.0f;\n    if (_7220 && _7224)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7220 != _7224)\n        {\n            float3 _7259 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7259.z = 0.0f;\n            if (_7220)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7259;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7259;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _7259;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7259;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _7308 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7334 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7360 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7386 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _7308;\n    float3 param_1 = _7334;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7334;\n    float3 param_7 = _7360;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7360;\n    float3 param_13 = _7386;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7386;\n    float3 param_19 = _7308;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _7554 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _7572;\n    for (int k = 0; k < (2 * _7554); k++)\n    {\n        bool _7569 = k >= _7554;\n        if (_7569)\n        {\n            _7572 = k - _7554;\n        }\n        else\n        {\n            _7572 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7554 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7618 = 2 * _7572;\n            int param_4 = _7618 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7618 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7618 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _7655 = _7569.xxxx;\n        float4 param_16 = float4(_7655.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _7655.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _7655.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _7655.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7666 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7569)\n        {\n            float2 _10710 = sum;\n            _10710.y = _10710.y + _7666;\n            sum = _10710;\n        }\n        else\n        {\n            float2 _10713 = sum;\n            _10713.x = _10713.x + _7666;\n            sum = _10713;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7690 = fa_light_base(param);\n    int param_1 = _7690;\n    int param_2 = _7690 + 1;\n    int param_3 = _7690 + 2;\n    int param_4 = _7690 + 4;\n    float4 _7712 = fa_light_texel(param_4);\n    int param_5 = _7690 + 5;\n    float4 _7717 = fa_light_texel(param_5);\n    int param_6 = _7690 + 6;\n    float4 _7722 = fa_light_texel(param_6);\n    float _7723 = _7722.w;\n    float3 _7728 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7730 = _7723 < 1.5f;\n    bool _7737;\n    if (_7730)\n    {\n        _7737 = dot(normalize(fa_light_texel(param_3).xyz), _7728) >= 0.0f;\n    }\n    else\n    {\n        _7737 = _7730;\n    }\n    if (_7737)\n    {\n        return 0.0f.xxx;\n    }\n    bool _7746 = (_7723 > 0.5f) && _7730;\n    float _7750 = _7746 ? 1.0539000034332275390625f : 1.0f;\n    float3 _7753 = _7712.xyz;\n    float _7755 = _7712.w;\n    float3 _7761 = _7717.xyz;\n    float _7763 = _7717.w;\n    float3 up = _7761 * (_7763 * _7750);\n    float _7769;\n    if (_7746)\n    {\n        _7769 = (3.1415927410125732421875f * _7755) * _7755;\n    }\n    else\n    {\n        _7769 = (4.0f * _7755) * _7763;\n    }\n    if (_7723 > 1.5f)\n    {\n        float3 _7795 = cross(_7753, -_7728);\n        float3 perp = _7795;\n        float _7799 = dot(_7795, _7795);\n        float3 _7802;\n        if (_7799 > 1.0000000133514319600180897396058e-10f)\n        {\n            _7802 = perp * rsqrt(_7799);\n        }\n        else\n        {\n            _7802 = _7761;\n        }\n        perp = _7802;\n        up = _7802 * _7763;\n    }\n    float _7823 = max(_7769, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _7833 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _7833;\n    float3 param_10 = n;\n    float3 param_11 = _7728;\n    float3 param_12 = _7833;\n    float3 param_13 = n;\n    float3 param_14 = _7753 * (_7755 * _7750);\n    float3 param_15 = _7833;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _7864 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _7864;\n    float2 param_21 = _7864 + float2(64.0f, 0.0f);\n    float4 _7874 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7723;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _7886 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7886.x) + (((f0 * _7874.x) + ((f90.xxx - f0) * _7874.y)) * _7886.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_7728, _7728)) + _7823) / _7823) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5654 = 1.0f / alpha;\n    return ((2.0f + _5654) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _5654)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _5689 = max(dot(L.nc, l), 0.0f);\n    float _5695 = max(dot(L.nc, h), 0.0f);\n    float _5704 = ((_5695 * _5695) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _5704) * _5704)) * (0.5f / max(lerp((2.0f * _5689) * L.coat_ndv, _5689 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _5689)) * _5689;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _7923;\n    if (L.sheen_on)\n    {\n        _7923 = L.sheen_scale;\n    }\n    else\n    {\n        _7923 = 1.0f;\n    }\n    float3 result = base * (L.keep * _7923);\n    float3 _7936 = normalize(l + v);\n    int param = li;\n    float3 _7947 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _7956 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7936), 0.0f);\n        float param_3 = _7956;\n        float param_4 = ndv;\n        result += ((L.sheen * _7947) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _7956)) * _7956) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _7936;\n        float param_8 = max(dot(v, _7936), 0.0f);\n        result += (_7947 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5557 = tdh / at;\n    float _5561 = bdh / ab;\n    float _5573 = ((_5557 * _5557) + (_5561 * _5561)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _5573) * _5573);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _5757 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _5761 = max(_5757 * 0.25f, 1.0f);\n    float _5783 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5787 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _5783) * pow(sqrt(max(1.0f - (_5783 * _5783), 0.0f)), _5757)) * (_5757 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _5787) * pow(sqrt(max(1.0f - (_5787 * _5787), 0.0f)), _5761)) * (_5761 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5834 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _5847 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5913 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _5913) * _5913);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_5847 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5834);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _5847;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_5847 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5834, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _5834));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _4819 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _4822 = _4819.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_4822 * _4822, exp2((-9.27999973297119140625f) * ndv)) * _4822) + _4819.y)) + _4819.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _4262 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4269 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4276 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4282 = dot(bx.xyz, d);\n    float _4286 = dot(by.xyz, d);\n    float _4290 = dot(bz.xyz, d);\n    float _4296;\n    if (_4282 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4296 = (1.0f - _4262) / _4282;\n    }\n    else\n    {\n        float _4310;\n        if (_4282 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4310 = ((-1.0f) - _4262) / _4282;\n        }\n        else\n        {\n            _4310 = 1000000015047466219876688855040.0f;\n        }\n        _4296 = _4310;\n    }\n    float tx = _4296;\n    float _4327;\n    if (_4286 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4327 = (1.0f - _4269) / _4286;\n    }\n    else\n    {\n        float _4340;\n        if (_4286 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4340 = ((-1.0f) - _4269) / _4286;\n        }\n        else\n        {\n            _4340 = 1000000015047466219876688855040.0f;\n        }\n        _4327 = _4340;\n    }\n    float ty = _4327;\n    float _4356;\n    if (_4290 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4356 = (1.0f - _4276) / _4290;\n    }\n    else\n    {\n        float _4369;\n        if (_4290 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4369 = ((-1.0f) - _4276) / _4290;\n        }\n        else\n        {\n            _4369 = 1000000015047466219876688855040.0f;\n        }\n        _4356 = _4369;\n    }\n    float _4381 = tx;\n    float _4384 = (_4381 > 0.0f) ? _4381 : 1000000015047466219876688855040.0f;\n    tx = _4384;\n    float _4385 = ty;\n    float _4388 = (_4385 > 0.0f) ? _4385 : 1000000015047466219876688855040.0f;\n    ty = _4388;\n    float _4398 = min(_4384, min(_4388, (_4356 > 0.0f) ? _4356 : 1000000015047466219876688855040.0f));\n    if (_4398 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _4414 = (fa_world_pos + (d * _4398)) - posw.xyz;\n    float3 _4419;\n    if (dot(_4414, _4414) > 1.0000000133514319600180897396058e-10f)\n    {\n        _4419 = normalize(_4414);\n    }\n    else\n    {\n        _4419 = d;\n    }\n    return _4419;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _4094;\n    if (lv == 0)\n    {\n        _4094 = 0.0f;\n    }\n    else\n    {\n        _4094 = res + 2.0f;\n    }\n    float _4104;\n    if (lv == 0)\n    {\n        _4104 = 0.0f;\n    }\n    else\n    {\n        _4104 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_4094, _4104)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _4150;\n    if (res > 64.5f)\n    {\n        _4150 = 5.0f;\n    }\n    else\n    {\n        _4150 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4165 = clamp(rough, 0.0f, 1.0f) * (_4150 - 1.0f);\n    int _4172 = int(min(floor(_4165), _4150 - 2.0f));\n    float _4177 = _4165 - float(_4172);\n    float3 param = d;\n    float2 _4181 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4172;\n    float2 param_4 = _4181;\n    float3 _4191 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4177 < 0.00200000009499490261077880859375f)\n    {\n        return _4191;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4172 + 1;\n    float2 param_8 = _4181;\n    return lerp(_4191, fa_probe_level(param_5, param_6, param_7, param_8), _4177.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _4437 = (1.0f - _670_fa_rpa_tile.w) - _670_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _4441 = _4437 > 0.0005000000237487256526947021484375f;\n    bool _4448;\n    if (_4441)\n    {\n        _4448 = _670_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _4448 = _4441;\n    }\n    if (_4448)\n    {\n        float _4454 = rough * rough;\n        float _4485 = 0.60000002384185791015625f * _4454;\n        outc = lerp(lerp(_670_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_670_fa_env_horizon.xyz, _670_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _4454)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _4485, 0.0500000007450580596923828125f + _4485, d.y).xxx), ((_670_fa_env_sky.xyz + _670_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_4454 * 0.60000002384185791015625f).xxx) * _4437;\n    }\n    float4 _4549;\n    float4 _4570;\n    float4 _4584;\n    float4 _4598;\n    float4 _4612;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _670_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _4437;\n        bool _4539;\n        if (_4441)\n        {\n            _4539 = _670_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _4539 = _4441;\n        }\n        bool run = _4539;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4549 = _670_fa_rpa_tile;\n            }\n            else\n            {\n                _4549 = _670_fa_rpb_tile;\n            }\n            origin = _4549.xy;\n            res = _4549.z;\n            wgt = _4549.w;\n            run = _4549.w > 0.0f;\n            if (t == 1)\n            {\n                _4570 = _670_fa_rpa_pos;\n            }\n            else\n            {\n                _4570 = _670_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4584 = _670_fa_rpa_bx;\n            }\n            else\n            {\n                _4584 = _670_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4598 = _670_fa_rpa_by;\n            }\n            else\n            {\n                _4598 = _670_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4612 = _670_fa_rpa_bz;\n            }\n            else\n            {\n                _4612 = _670_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4570;\n                float4 param_2 = _4584;\n                float4 param_3 = _4598;\n                float4 param_4 = _4612;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _5377 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5377, _5377) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_5377), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _5405;\n            if (L.aniso >= 0.0f)\n            {\n                _5405 = L.b;\n            }\n            else\n            {\n                _5405 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_5405, v), _5405), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _5436 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5436.x) + (L.f90.xxx * _5436.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5506 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _5506.x) + _5506.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_670_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_670_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _6356 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _6360 = fa_xm_origin(param_1);\n    float2 _6366 = (uv * _6356) - 0.5f.xx;\n    float2 _6369 = frac(_6366);\n    float2 _6372 = floor(_6366);\n    float2 param_2 = _6356;\n    float2 param_3 = _6360;\n    float2 param_4 = _6372;\n    float2 param_5 = _6356;\n    float2 param_6 = _6360;\n    float2 param_7 = _6372 + float2(1.0f, 0.0f);\n    float2 param_8 = _6356;\n    float2 param_9 = _6360;\n    float2 param_10 = _6372 + float2(0.0f, 1.0f);\n    float2 param_11 = _6356;\n    float2 param_12 = _6360;\n    float2 param_13 = _6372 + 1.0f.xx;\n    float3 _6414 = _6369.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6414), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6414), _6369.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _6433 = max(_670_fa_tr_b.w - 1.0f, 0.0f);\n    float _6437 = clamp(lod, 0.0f, _6433);\n    int _6441 = int(floor(_6437));\n    int param = _6441;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _6451 = float(_6441);\n    float _6452 = _6437 - _6451;\n    bool _6454 = _6452 > 0.001000000047497451305389404296875f;\n    bool _6461;\n    if (_6454)\n    {\n        _6461 = _6451 < _6433;\n    }\n    else\n    {\n        _6461 = _6454;\n    }\n    if (_6461)\n    {\n        int param_2 = _6441 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _6452.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6487 = fa_env_brdf(param, param_1);\n    float3 _6511 = ((1.0f.xxx - clamp((f0 * _6487.x) + (f90.xxx * _6487.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _6511;\n    float _6517 = max(s.thickness, 0.0f);\n    bool _6522 = _6517 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _6522)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _6517);\n    }\n    bool _6547 = _670_fa_tr_a.w > 1.5f;\n    bool _6553;\n    if (_6547)\n    {\n        _6553 = _670_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _6553 = _6547;\n    }\n    bool _6560;\n    if (!_6553)\n    {\n        _6560 = _670_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _6560 = _6553;\n    }\n    if (_6560)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _6575 = float4(fa_world_pos, 1.0f);\n    float _6580 = dot(_670_fa_ct_vpw, _6575);\n    float2 uv0 = 0.5f.xx;\n    if (_6580 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _6598 = float2(dot(_670_fa_ct_vpx, _6575), dot(_670_fa_ct_vpy, _6575)) / _6580.xx;\n        float _6606;\n        if (_670_fa_ct_a.y > 0.5f)\n        {\n            _6606 = (_6598.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6606 = 0.5f - (_6598.y * 0.5f);\n        }\n        uv0 = float2((_6598.x * 0.5f) + 0.5f, _6606);\n    }\n    if (_670_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _6627 = fa_xm_size(param_2);\n        float2 _6635 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _6627);\n        if (fa_screen_tex.Load(int3(int2(_6635), 0)).w > 0.5f)\n        {\n            int _6655 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6678 = abs(dx) > _6655;\n                    bool _6686;\n                    if (!_6678)\n                    {\n                        _6686 = abs(dy) > _6655;\n                    }\n                    else\n                    {\n                        _6686 = _6678;\n                    }\n                    if (_6686)\n                    {\n                        continue;\n                    }\n                    float4 _6707 = fa_screen_tex.Load(int3(int2(clamp(_6635 + float2(float(dx), float(dy)), 0.0f.xx, _6627 - 1.0f.xx)), 0));\n                    if (_6707.w > 0.5f)\n                    {\n                        acc += _6707.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _6511 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_6522)\n    {\n        float4 _6755 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _6517), 1.0f);\n        float _6760 = dot(_670_fa_ct_vpw, _6755);\n        uv = 0.5f.xx;\n        if (_6760 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _6777 = float2(dot(_670_fa_ct_vpx, _6755), dot(_670_fa_ct_vpy, _6755)) / _6760.xx;\n            float _6785;\n            if (_670_fa_ct_a.y > 0.5f)\n            {\n                _6785 = (_6777.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _6785 = 0.5f - (_6777.y * 0.5f);\n            }\n            uv = float2((_6777.x * 0.5f) + 0.5f, _6785);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_670_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2332_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3291 = int(_2332_fa_shadow_cfg.x + 0.5f);\n    float _3301 = dot(world - _2332_fa_shadow_eye.xyz, _2332_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3306 = _3291 > 0;\n    bool _3315;\n    if (_3306)\n    {\n        int param = _3291 - 1;\n        _3315 = _3301 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3315 = _3306;\n    }\n    if (_3315)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3321 = _3291 > 1;\n        bool _3328;\n        if (_3321)\n        {\n            _3328 = _3301 > _2332_fa_shadow_split.x;\n        }\n        else\n        {\n            _3328 = _3321;\n        }\n        if (_3328)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3334 = _3291 > 2;\n        bool _3341;\n        if (_3334)\n        {\n            _3341 = _3301 > _2332_fa_shadow_split.y;\n        }\n        else\n        {\n            _3341 = _3334;\n        }\n        if (_3341)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3347 = _3291 > 3;\n        bool _3354;\n        if (_3347)\n        {\n            _3354 = _3301 > _2332_fa_shadow_split.z;\n        }\n        else\n        {\n            _3354 = _3347;\n        }\n        if (_3354)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8094 = int2(frag) & int2(3, 3);\n    int _8097 = _8094.x;\n    int _8100 = _8094.y;\n    int _8101 = _8100 & 1;\n    int _8114 = _8100 >> 1;\n    return (float((4 * ((2 * ((_8097 & 1) ^ _8101)) + _8101)) + ((2 * ((_8097 >> 1) ^ _8114)) + _8114)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8137 = _670_fa_retro.z > 0.5f;\n    if (_8137)\n    {\n        float3 param = c;\n        float3 _8142 = fa_linear_to_srgb(param);\n        c = _8142;\n    }\n    float _8147 = exp2(_670_fa_retro.x) - 1.0f;\n    float _8152;\n    if (_670_fa_retro.y > 0.5f)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _8152 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8152 = 0.5f;\n    }\n    c = floor((c * _8147) + _8152.xxx) / _8147.xxx;\n    if (_8137)\n    {\n        float3 param_2 = c;\n        float3 _8178 = fa_srgb_to_linear(param_2);\n        c = _8178;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    fa_inst_load();\n    float3 _10014 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10014 = -_10014;\n    }\n    float2 param = fa_uv;\n    float2 _9291 = fa_retro_uv(param);\n    float3 _9301 = normalize(_670_fa_camera_pos.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _10027 = { fa_world_pos, _10014, fa_world_tangent, _9291, fa_vertex_color, _9301, gl_FrontFacing };\n    SurfaceInput param_2 = _10027;\n    Surface _9309 = fa_standard_surface(param_2);\n    float3 _10045 = _9309.albedo;\n    float _10046 = _9309.alpha;\n    float3 _10047 = _9309.normal;\n    float _10048 = _9309.metallic;\n    float _10049 = _9309.roughness;\n    float _10050 = _9309.occlusion;\n    float3 _10051 = _9309.emission;\n    float _10052 = _9309.clearcoat;\n    float _10053 = _9309.clearcoat_roughness;\n    float3 _10054 = _9309.sheen_color;\n    float _10055 = _9309.sheen_roughness;\n    float _10056 = _9309.anisotropy;\n    float _10057 = _9309.anisotropy_rotation;\n    float _10058 = _9309.specular;\n    float _10059 = _9309.ior;\n    float3 _10060 = _9309.specular_color;\n    float _10061 = _9309.transmission;\n    float _10062 = _9309.thickness;\n    float3 _10063 = _9309.attenuation_color;\n    float _10064 = _9309.attenuation_distance;\n    float _10065 = _9309.hair;\n    float _10066 = _9309.hair_shift;\n    float _10067 = _9309.hair_secondary_shift;\n    float3 _10068 = _9309.hair_secondary_color;\n    float _10069 = _9309.hair_wrap;\n    float2 _10070 = _9309.hair_flow;\n    SurfaceInput _10035 = { fa_world_pos, _10014, fa_world_tangent, _9291, fa_vertex_color, _9301, gl_FrontFacing };\n    SurfaceInput param_3 = _10035;\n    Surface param_4 = _9309;\n    surface(param_3, param_4);\n    _10045 = param_4.albedo;\n    _10046 = param_4.alpha;\n    _10047 = param_4.normal;\n    _10048 = param_4.metallic;\n    _10049 = param_4.roughness;\n    _10050 = param_4.occlusion;\n    _10051 = param_4.emission;\n    _10052 = param_4.clearcoat;\n    _10053 = param_4.clearcoat_roughness;\n    _10054 = param_4.sheen_color;\n    _10055 = param_4.sheen_roughness;\n    _10056 = param_4.anisotropy;\n    _10057 = param_4.anisotropy_rotation;\n    _10058 = param_4.specular;\n    _10059 = param_4.ior;\n    _10060 = param_4.specular_color;\n    _10061 = param_4.transmission;\n    _10062 = param_4.thickness;\n    _10063 = param_4.attenuation_color;\n    _10064 = param_4.attenuation_distance;\n    _10065 = param_4.hair;\n    _10066 = param_4.hair_shift;\n    _10067 = param_4.hair_secondary_shift;\n    _10068 = param_4.hair_secondary_color;\n    _10069 = param_4.hair_wrap;\n    _10070 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _10014;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10045 = param_7;\n    _10047 = param_8;\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_670_fa_emissive.w > 0.5f)\n    {\n        result = _10045;\n    }\n    else\n    {\n        float3 _9349 = normalize(_10047);\n        float _9356 = clamp(_10048, 0.0f, 1.0f);\n        float _9360 = clamp(_10049, 0.0500000007450580596923828125f, 1.0f);\n        float _9364 = _9360 * _9360;\n        float _9368 = _9364 * _9364;\n        float _9373 = max(dot(_9349, _9301), 9.9999997473787516355514526367188e-05f);\n        float _9379 = 1.0f - _9356;\n        float _9380 = clamp(_10061, 0.0f, 1.0f) * _9379;\n        float3 _9389 = (_10045 * _9379) * (1.0f - _9380);\n        float3 _9396 = lerp(0.039999999105930328369140625f.xxx, _10045, _9356.xxx);\n        float3 f0 = _9396;\n        SurfaceInput _10043 = { fa_world_pos, _10014, fa_world_tangent, _9291, fa_vertex_color, _9301, gl_FrontFacing };\n        SurfaceInput param_9 = _10043;\n        Surface _10176 = { _10045, _10046, _10047, _10048, _10049, _10050, _10051, _10052, _10053, _10054, _10055, _10056, _10057, _10058, _10059, _10060, _10061, _10062, _10063, _10064, _10065, _10066, _10067, _10068, _10069, _10070 };\n        Surface param_10 = _10176;\n        float3 param_11 = _9349;\n        float3 param_12 = _9301;\n        float param_13 = _9356;\n        float param_14 = _9360;\n        float3 param_15 = _9396;\n        FaLayers _9412 = fa_layers_setup(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n        f0 = param_15;\n        float3 param_16 = _9349;\n        float3 lit = (fa_indirect_diffuse(param_16) * _9389) * _10050;\n        if (_9412.on)\n        {\n            lit *= _9412.base_scale;\n        }\n        int _9434 = fa_cl_ndir + fa_cl_local;\n        float _9499;\n        for (int ln = 0; ln < _9434; ln++)\n        {\n            int param_17 = ln;\n            int _9447 = fa_cl_light(param_17);\n            int param_18 = _9447;\n            if (fa_baked_keep(param_18) <= 0.0f)\n            {\n                continue;\n            }\n            int param_19 = _9447;\n            float3 param_20 = fa_world_pos;\n            float3 param_21 = _10014;\n            LightSample _9463 = fa_light_shadowed(param_19, param_20, param_21);\n            float _9471 = max(dot(_9349, _9463.direction), 0.0f);\n            float _9477 = _9463.attenuation * _9463.shadow;\n            float3 _9482 = normalize(_9463.direction + _9301);\n            float _9487 = max(dot(_9349, _9482), 0.0f);\n            float _9492 = max(dot(_9301, _9482), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_9412.on)\n                {\n                    _9499 = _9412.f90;\n                }\n                else\n                {\n                    _9499 = 1.0f;\n                }\n                int param_22 = _9447;\n                float3 param_23 = fa_world_pos;\n                float3 param_24 = _9349;\n                float3 param_25 = _9301;\n                float3 param_26 = _9389;\n                float3 param_27 = f0;\n                float param_28 = _9499;\n                float param_29 = _9360;\n                float param_30 = _9373;\n                float param_31 = _9477;\n                float3 area = fa_area_shade(param_22, param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31);\n                if (_9412.on)\n                {\n                    FaLayers param_32 = _9412;\n                    float3 param_33 = area;\n                    int param_34 = _9447;\n                    float3 param_35 = _9349;\n                    float3 param_36 = _9301;\n                    float3 param_37 = _9463.direction;\n                    float param_38 = _9373;\n                    float param_39 = _9477;\n                    area = fa_area_layers(param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9412.on)\n                {\n                    FaLayers param_40 = _9412;\n                    float3 param_41 = _9389;\n                    float3 param_42 = f0;\n                    float3 param_43 = _9349;\n                    float3 param_44 = _9301;\n                    float3 param_45 = _9463.direction;\n                    float3 param_46 = _9482;\n                    float param_47 = _9471;\n                    float param_48 = _9373;\n                    float param_49 = _9487;\n                    float param_50 = _9492;\n                    float param_51 = _9364;\n                    float param_52 = _9368;\n                    int param_53 = _9447;\n                    lit += (fa_layers_light(param_40, param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52) * ((fa_light_rgb(param_53) * fa_light_tint) * _9477));\n                }\n                else\n                {\n                    float _9601 = ((_9487 * _9487) * (_9368 - 1.0f)) + 1.0f;\n                    int param_54 = _9447;\n                    lit += (((_9389 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _9492, 5.0f))) * (((_9368 / ((3.1415927410125732421875f * _9601) * _9601)) * (0.5f / max(lerp((2.0f * _9471) * _9373, _9471 + _9373, _9364), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _9471))) * (fa_light_rgb(param_54) * fa_light_tint)) * (_9471 * _9477));\n                }\n            }\n        }\n        FaLayers param_55 = _9412;\n        float3 param_56 = _9349;\n        float3 param_57 = _9301;\n        float3 param_58 = f0;\n        float param_59 = _9360;\n        float param_60 = _10050;\n        lit += fa_layers_ibl(param_55, param_56, param_57, param_58, param_59, param_60);\n        if (_9380 > 0.0f)\n        {\n            float _9680;\n            if (_9412.on)\n            {\n                _9680 = _9412.f90;\n            }\n            else\n            {\n                _9680 = 1.0f;\n            }\n            float _9688;\n            if (_9412.on)\n            {\n                _9688 = _9412.base_scale;\n            }\n            else\n            {\n                _9688 = 1.0f;\n            }\n            Surface _10203 = { _10045, _10046, _10047, _10048, _10049, _10050, _10051, _10052, _10053, _10054, _10055, _10056, _10057, _10058, _10059, _10060, _10061, _10062, _10063, _10064, _10065, _10066, _10067, _10068, _10069, _10070 };\n            Surface param_61 = _10203;\n            float3 param_62 = _9349;\n            float3 param_63 = _9301;\n            float param_64 = _9360;\n            float3 param_65 = f0;\n            float param_66 = _9680;\n            float param_67 = _9688;\n            float param_68 = _9380;\n            float param_69 = fa_tr_blend;\n            float3 _9712 = fa_transmitted(param_61, param_62, param_63, param_64, param_65, param_66, param_67, param_68, param_69);\n            fa_tr_blend = param_69;\n            lit += _9712;\n        }\n        result = lit;\n    }\n    float3 _9719 = result;\n    float3 _9720 = _9719 + _10051;\n    result = _9720;\n    float3 param_70 = _9720;\n    float3 param_71 = fa_world_pos;\n    result = fa_shadow_debug(param_70, param_71);\n    bool _9729 = _670_fa_fog.w > 0.0f;\n    bool _9736;\n    if (!_9729)\n    {\n        _9736 = _670_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _9736 = _9729;\n    }\n    if (_9736)\n    {\n        float3 _9745 = fa_world_pos - _670_fa_camera_pos.xyz;\n        float _9751 = dot(_9745, _670_fa_fog_c.xyz);\n        bool _9755 = _670_fa_fog_c.w > 0.5f;\n        float _9756;\n        if (_9755)\n        {\n            _9756 = _9751;\n        }\n        else\n        {\n            _9756 = length(_9745);\n        }\n        float _9768 = _9756 - _670_fa_fog_b.x;\n        if (_9768 > 0.0f)\n        {\n            float _9777 = _670_fa_fog.w * _9768;\n            float tau = _9777 * _9777;\n            if (_670_fa_fog_b.y > 0.0f)\n            {\n                float _9793;\n                if (_9755)\n                {\n                    _9793 = fa_world_pos.y - (_670_fa_fog_c.y * _9751);\n                }\n                else\n                {\n                    _9793 = _670_fa_camera_pos.y;\n                }\n                float _9814 = lerp(_9793, fa_world_pos.y, clamp(_670_fa_fog_b.x / _9756, 0.0f, 1.0f));\n                float _9818 = fa_world_pos.y - _9814;\n                float _9823 = _9814 - _670_fa_fog_b.z;\n                float _9828 = fa_world_pos.y - _670_fa_fog_b.z;\n                bool _9831 = _9823 <= 0.0f;\n                bool _9832 = !_9831;\n                bool _9838;\n                if (_9832)\n                {\n                    _9838 = _670_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9838 = _9831;\n                }\n                float _9839;\n                if (_9838)\n                {\n                    _9839 = _670_fa_fog_b.y;\n                }\n                else\n                {\n                    _9839 = _670_fa_fog_b.y * exp(-min(_670_fa_fog_b.w * _9823, 80.0f));\n                }\n                bool _9866;\n                if (_9832)\n                {\n                    _9866 = _670_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9866 = _9831;\n                }\n                float _9867;\n                if (_9866)\n                {\n                    _9867 = _670_fa_fog_b.y * _9823;\n                }\n                else\n                {\n                    _9867 = (_670_fa_fog_b.y * (1.0f - exp(-min(_670_fa_fog_b.w * _9823, 80.0f)))) / _670_fa_fog_b.w;\n                }\n                bool _9892 = _9828 <= 0.0f;\n                bool _9899;\n                if (!_9892)\n                {\n                    _9899 = _670_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9899 = _9892;\n                }\n                float _9900;\n                if (_9899)\n                {\n                    _9900 = _670_fa_fog_b.y * _9828;\n                }\n                else\n                {\n                    _9900 = (_670_fa_fog_b.y * (1.0f - exp(-min(_670_fa_fog_b.w * _9828, 80.0f)))) / _670_fa_fog_b.w;\n                }\n                float _9927;\n                if (abs(_9818) < 0.001000000047497451305389404296875f)\n                {\n                    _9927 = _9839;\n                }\n                else\n                {\n                    _9927 = (_9900 - _9867) / _9818;\n                }\n                tau += (_9768 * max(_9927, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_670_fa_retro.w > 0.5f)\n            {\n                f = clamp((_9756 - _670_fa_retro_b.x) / max(_670_fa_retro_b.y - _670_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _670_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _9980 = 1.0f - fa_tr_blend;\n        result /= _9980.xxx;\n        _10046 *= _9980;\n    }\n    if (_670_fa_retro.x > 0.0f)\n    {\n        float3 param_72 = result;\n        float3 _9997 = fa_retro_depth(param_72);\n        result = _9997;\n    }\n    fa_frag_color = float4(result, _10046);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 192,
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_670",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2332",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _82_fa_view_proj : packoffset(c0);\n    row_major float4x4 _82_fa_light_vp : packoffset(c4);\n    float4 _82_fa_uv_scale : packoffset(c8);\n    float4 _82_fa_time : packoffset(c9);\n    float4 _82_fa_lm_so : packoffset(c10);\n    float4 _82_fa_retro : packoffset(c11);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _340_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _601_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _343 = int(_340_fa_skin_info.y);\n    if (_343 < 0)\n    {\n        return;\n    }\n    int param = _343;\n    float4 _352 = fa_pal_texel(param);\n    int _358 = min(int(_352.x), 64);\n    int _362 = int(_352.y);\n    int _367 = max(int(_352.z), 1);\n    int _371 = int(_352.w);\n    int _374 = _371 & 1;\n    int _375 = 1 + _374;\n    int _379 = _375 + ((_371 >> 1) & 1);\n    if (gl_VertexIndex >= _362)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _418;\n    for (int i = 0; i < _358; i++)\n    {\n        int param_1 = (_343 + 1) + (i >> 1);\n        float4 _413 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _418 = _413.xy;\n        }\n        else\n        {\n            _418 = _413.zw;\n        }\n        int _436 = ((int(_418.x) * _362) + gl_VertexIndex) * _379;\n        int param_2 = _436;\n        int param_3 = _367;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _418.y);\n        if (shading)\n        {\n            if (_374 != 0)\n            {\n                int param_4 = _436 + 1;\n                int param_5 = _367;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _418.y);\n            }\n            if ((_371 & 2) != 0)\n            {\n                int param_6 = _436 + _375;\n                int param_7 = _367;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _418.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _495 = tangent;\n    float3 _497 = _495.xyz + dt;\n    tangent.x = _497.x;\n    tangent.y = _497.y;\n    tangent.z = _497.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _227 = cross(model[1].xyz, model[2].xyz);\n    float _230 = (dot(model[0].xyz, _227) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _636 = { mul(float4(position, 1.0f), model).xyz, (((_227 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _230, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _230), texcoord0 * _82_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _636;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _167 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _181;\n    if (!_167)\n    {\n        _181 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _181 = _167;\n    }\n    if (_181)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _90 = _82_fa_retro.x > 0.0f;\n    bool _98;\n    if (_90)\n    {\n        _98 = p.w > 0.0f;\n    }\n    else\n    {\n        _98 = _90;\n    }\n    if (_98)\n    {\n        float2 _112 = float2(_82_fa_retro.x * _82_fa_retro.y, _82_fa_retro.x) * 0.5f;\n        float4 _113 = p;\n        float _116 = p.w;\n        float _127 = p.w;\n        float2 _128 = (floor(((_113.xy / _116.xx) * _112) + 0.5f.xx) / _112) * _127;\n        p.x = _128.x;\n        p.y = _128.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _140;\n    if (_82_fa_retro.z > 0.5f)\n    {\n        _140 = uv * p.w;\n    }\n    else\n    {\n        _140 = uv;\n    }\n    return _140;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _529 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _640 = _529.uv;\n    VertexData param_6 = _529;\n    vertex(param_6);\n    _640 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(float4(param_6.world_pos, 1.0f), _82_fa_view_proj);\n    float4 _562 = fa_retro_snap(param_7);\n    float2 param_8 = _640;\n    float4 param_9 = _562;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _562;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = _601_fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 192,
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_670",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2332",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _69_fa_view_proj : packoffset(c0);\n    row_major float4x4 _69_fa_light_vp : packoffset(c4);\n    float4 _69_fa_uv_scale : packoffset(c8);\n    float4 _69_fa_time : packoffset(c9);\n    float4 _69_fa_lm_so : packoffset(c10);\n    float4 _69_fa_retro : packoffset(c11);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _321_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _496_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_321_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _351 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _351;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _351 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _351 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _214 = cross(model[1].xyz, model[2].xyz);\n    float _217 = (dot(model[0].xyz, _214) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _549 = { mul(float4(position, 1.0f), model).xyz, (((_214 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _217, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _217), texcoord0 * _69_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _549;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _154 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _168;\n    if (!_154)\n    {\n        _168 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _168 = _154;\n    }\n    if (_168)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _77 = _69_fa_retro.x > 0.0f;\n    bool _85;\n    if (_77)\n    {\n        _85 = p.w > 0.0f;\n    }\n    else\n    {\n        _85 = _77;\n    }\n    if (_85)\n    {\n        float2 _99 = float2(_69_fa_retro.x * _69_fa_retro.y, _69_fa_retro.x) * 0.5f;\n        float4 _100 = p;\n        float _103 = p.w;\n        float _114 = p.w;\n        float2 _115 = (floor(((_100.xy / _103.xx) * _99) + 0.5f.xx) / _99) * _114;\n        p.x = _115.x;\n        p.y = _115.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _127;\n    if (_69_fa_retro.z > 0.5f)\n    {\n        _127 = uv * p.w;\n    }\n    else\n    {\n        _127 = uv;\n    }\n    return _127;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _445 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _553 = _445.uv;\n    VertexData param_6 = _445;\n    vertex(param_6);\n    _553 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(float4(param_6.world_pos, 1.0f), _69_fa_view_proj);\n    float4 _478 = fa_retro_snap(param_7);\n    float2 param_8 = _553;\n    float4 param_9 = _478;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _478;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(_321_fa_skin_info.w);\n    float4x4 _510 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_510, _496_fa_base_model);\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 192,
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_670",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2332",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _88_fa_view_proj : packoffset(c0);\n    row_major float4x4 _88_fa_light_vp : packoffset(c4);\n    float4 _88_fa_uv_scale : packoffset(c8);\n    float4 _88_fa_time : packoffset(c9);\n    float4 _88_fa_lm_so : packoffset(c10);\n    float4 _88_fa_retro : packoffset(c11);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _340_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _727_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _469 = int(_340_fa_skin_info.y);\n    if (_469 < 0)\n    {\n        return;\n    }\n    int param = _469;\n    float4 _478 = fa_pal_texel(param);\n    int _484 = min(int(_478.x), 64);\n    int _488 = int(_478.y);\n    int _493 = max(int(_478.z), 1);\n    int _497 = int(_478.w);\n    int _500 = _497 & 1;\n    int _501 = 1 + _500;\n    int _505 = _501 + ((_497 >> 1) & 1);\n    if (gl_VertexIndex >= _488)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _544;\n    for (int i = 0; i < _484; i++)\n    {\n        int param_1 = (_469 + 1) + (i >> 1);\n        float4 _539 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _544 = _539.xy;\n        }\n        else\n        {\n            _544 = _539.zw;\n        }\n        int _562 = ((int(_544.x) * _488) + gl_VertexIndex) * _505;\n        int param_2 = _562;\n        int param_3 = _493;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _544.y);\n        if (shading)\n        {\n            if (_500 != 0)\n            {\n                int param_4 = _562 + 1;\n                int param_5 = _493;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _544.y);\n            }\n            if ((_497 & 2) != 0)\n            {\n                int param_6 = _562 + _501;\n                int param_7 = _493;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _544.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _621 = tangent;\n    float3 _623 = _621.xyz + dt;\n    tangent.x = _623.x;\n    tangent.y = _623.y;\n    tangent.z = _623.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_340_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _370 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _370;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _370 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _370 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _233 = cross(model[1].xyz, model[2].xyz);\n    float _236 = (dot(model[0].xyz, _233) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _774 = { mul(float4(position, 1.0f), model).xyz, (((_233 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _236, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _236), texcoord0 * _88_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _774;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _173 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _187;\n    if (!_173)\n    {\n        _187 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _187 = _173;\n    }\n    if (_187)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _96 = _88_fa_retro.x > 0.0f;\n    bool _104;\n    if (_96)\n    {\n        _104 = p.w > 0.0f;\n    }\n    else\n    {\n        _104 = _96;\n    }\n    if (_104)\n    {\n        float2 _118 = float2(_88_fa_retro.x * _88_fa_retro.y, _88_fa_retro.x) * 0.5f;\n        float4 _119 = p;\n        float _122 = p.w;\n        float _133 = p.w;\n        float2 _134 = (floor(((_119.xy / _122.xx) * _118) + 0.5f.xx) / _118) * _133;\n        p.x = _134.x;\n        p.y = _134.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _146;\n    if (_88_fa_retro.z > 0.5f)\n    {\n        _146 = uv * p.w;\n    }\n    else\n    {\n        _146 = uv;\n    }\n    return _146;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _655 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _778 = _655.uv;\n    VertexData param_6 = _655;\n    vertex(param_6);\n    _778 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(float4(param_6.world_pos, 1.0f), _88_fa_view_proj);\n    float4 _688 = fa_retro_snap(param_7);\n    float2 param_8 = _778;\n    float4 param_9 = _688;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _688;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(_340_fa_skin_info.w);\n    float4x4 _740 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_740, _727_fa_base_model);\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 192,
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_670",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2332",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _69_fa_view_proj : packoffset(c0);\n    row_major float4x4 _69_fa_light_vp : packoffset(c4);\n    float4 _69_fa_uv_scale : packoffset(c8);\n    float4 _69_fa_time : packoffset(c9);\n    float4 _69_fa_lm_so : packoffset(c10);\n    float4 _69_fa_retro : packoffset(c11);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _297_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _297_fa_vel_prev_vp : packoffset(c4);\n    float4 _297_fa_vel_on : packoffset(c8);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _470_fa_base_model : packoffset(c0);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_time_now()\n{\n    return _69_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _219 = cross(model[1].xyz, model[2].xyz);\n    float _222 = (dot(model[0].xyz, _219) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _511 = { mul(float4(position, 1.0f), model).xyz, (((_219 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _222, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _222), texcoord0 * _69_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _511;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _159 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _173;\n    if (!_159)\n    {\n        _173 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _173 = _159;\n    }\n    if (_173)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _77 = _69_fa_retro.x > 0.0f;\n    bool _85;\n    if (_77)\n    {\n        _85 = p.w > 0.0f;\n    }\n    else\n    {\n        _85 = _77;\n    }\n    if (_85)\n    {\n        float2 _99 = float2(_69_fa_retro.x * _69_fa_retro.y, _69_fa_retro.x) * 0.5f;\n        float4 _100 = p;\n        float _103 = p.w;\n        float _114 = p.w;\n        float2 _115 = (floor(((_100.xy / _103.xx) * _99) + 0.5f.xx) / _99) * _114;\n        p.x = _115.x;\n        p.y = _115.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _127;\n    if (_69_fa_retro.z > 0.5f)\n    {\n        _127 = uv * p.w;\n    }\n    else\n    {\n        _127 = uv;\n    }\n    return _127;\n}\n\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _301;\n    if (has_prev)\n    {\n        _301 = _297_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _301 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _316 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _515 = _316.uv;\n    VertexData param_6 = _316;\n    vertex(param_6);\n    _515 = param_6.uv;\n    float4 _331 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(_331, _69_fa_view_proj);\n    float4 _352 = fa_retro_snap(param_7);\n    float2 param_8 = _515;\n    float4 param_9 = _352;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(_331, _69_fa_light_vp).z;\n    fa_pre_r0 = float3(_69_fa_light_vp[0].x, _69_fa_light_vp[1].x, _69_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_69_fa_light_vp[0].y, _69_fa_light_vp[1].y, _69_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_69_fa_light_vp[0].z, _69_fa_light_vp[1].z, _69_fa_light_vp[2].z);\n    gl_Position = _352;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_301)\n    {\n        fa_vtime.x = _297_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_331, _297_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _297_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = _470_fa_base_model;\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = false;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer points : register(t5);\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _212_fa_camera_pos : packoffset(c0);\n    float4 _212_fa_ambient : packoffset(c1);\n    float4 _212_fa_base_color : packoffset(c2);\n    float4 _212_fa_emissive : packoffset(c3);\n    float4 _212_fa_model_emissive : packoffset(c4);\n    float4 _212_fa_pbr : packoffset(c5);\n    float4 _212_fa_maps : packoffset(c6);\n    float4 _212_fa_fog : packoffset(c7);\n    float4 _212_fa_fog_b : packoffset(c8);\n    float4 _212_fa_fog_c : packoffset(c9);\n    float4 _212_fa_counts : packoffset(c10);\n    float4 _212_fa_env_sky : packoffset(c11);\n    float4 _212_fa_env_horizon : packoffset(c12);\n    float4 _212_fa_time : packoffset(c13);\n    float4 _212_fa_cl_vpx : packoffset(c14);\n    float4 _212_fa_cl_vpy : packoffset(c15);\n    float4 _212_fa_cl_vpw : packoffset(c16);\n    float4 _212_fa_cl_fwd : packoffset(c17);\n    float4 _212_fa_cl_grid : packoffset(c18);\n    float4 _212_fa_cl_info : packoffset(c19);\n    float4 _212_fa_layers_a : packoffset(c20);\n    float4 _212_fa_layers_b : packoffset(c21);\n    float4 _212_fa_layers_c : packoffset(c22);\n    float4 _212_fa_layers_d : packoffset(c23);\n    float4 _212_fa_ct_a : packoffset(c24);\n    float4 _212_fa_ct_b : packoffset(c25);\n    float4 _212_fa_ct_vpx : packoffset(c26);\n    float4 _212_fa_ct_vpy : packoffset(c27);\n    float4 _212_fa_ct_vpw : packoffset(c28);\n    float4 _212_fa_ct_fwd : packoffset(c29);\n    float4 _212_fa_tr_a : packoffset(c30);\n    float4 _212_fa_tr_b : packoffset(c31);\n    float4 _212_fa_probe_sh[9] : packoffset(c32);\n    float4 _212_fa_atlas : packoffset(c41);\n    float4 _212_fa_rpa_tile : packoffset(c42);\n    float4 _212_fa_rpa_pos : packoffset(c43);\n    float4 _212_fa_rpa_bx : packoffset(c44);\n    float4 _212_fa_rpa_by : packoffset(c45);\n    float4 _212_fa_rpa_bz : packoffset(c46);\n    float4 _212_fa_rpb_tile : packoffset(c47);\n    float4 _212_fa_rpb_pos : packoffset(c48);\n    float4 _212_fa_rpb_bx : packoffset(c49);\n    float4 _212_fa_rpb_by : packoffset(c50);\n    float4 _212_fa_rpb_bz : packoffset(c51);\n    float4 _212_fa_gi : packoffset(c52);\n    float4 _212_fa_gi_px : packoffset(c53);\n    float4 _212_fa_retro : packoffset(c54);\n    float4 _212_fa_retro_b : packoffset(c55);\n    float4 _212_fa_layers_e : packoffset(c56);\n    float4 _212_fa_layers_f : packoffset(c57);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _217;\n    if (_212_fa_retro_b.z > 0.5f)\n    {\n        _217 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _217 = uv;\n    }\n    return _217;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _195 = fa_linear_to_srgb(param);\n        c = _195;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _204 = fa_srgb_to_linear(param_1);\n            c = _204;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    float3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    float3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    float3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _212_fa_env_horizon.w);\n    float param = _212_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _270 = fa_tex_fix(param_2, param_3);\n    float4 _955 = base_t;\n    _955.x = _270.x;\n    _955.y = _270.y;\n    _955.z = _270.z;\n    base_t = _955;\n    float4 _285 = (_955 * _212_fa_base_color) * i.vertex_color;\n    float3 _898 = i.world_normal;\n    float2 _921 = 0.0f.xx;\n    if (_212_fa_maps.z > 0.5f)\n    {\n        float param_4 = _212_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _212_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _323 = fa_tex_fix(param_6, param_7);\n        float3 m = (_323 * 2.0f) - 1.0f.xxx;\n        bool _331 = _212_fa_layers_f.w > 0.5f;\n        bool _338;\n        if (_331)\n        {\n            _338 = _212_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _338 = _331;\n        }\n        if (_338)\n        {\n            _921 = m.xy;\n        }\n        else\n        {\n            float3 _347 = m;\n            float2 _349 = _347.xy * _212_fa_maps.x;\n            float3 _963 = _347;\n            _963.x = _349.x;\n            _963.y = _349.y;\n            m = _963;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _963;\n            _898 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _212_fa_env_horizon.w);\n    float param_10 = _212_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _380 = fa_tex_fix(param_12, param_13);\n    float4 _966 = mrt;\n    _966.x = _380.x;\n    _966.y = _380.y;\n    _966.z = _380.z;\n    mrt = _966;\n    float4 _412 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _212_fa_env_horizon.w);\n    float param_14 = _212_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _412.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _424 = fa_tex_fix(param_16, param_17);\n    float param_18 = _212_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _212_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _456 = fa_tex_fix(param_20, param_21);\n    float _903 = _212_fa_layers_a.x;\n    float _904 = _212_fa_layers_a.y;\n    float _907 = _212_fa_layers_a.z;\n    float _906 = _212_fa_layers_b.w;\n    float _909 = _212_fa_layers_c.x;\n    if (_212_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_212_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _903 *= _424.y;\n            _904 *= _424.z;\n            _906 *= _412.w;\n        }\n        if (_212_fa_layers_c.z > 1.5f)\n        {\n            _907 *= mrt.x;\n            _909 *= mrt.w;\n        }\n    }\n    Surface _948 = { _285.xyz, _285.w, _898, clamp(_212_fa_pbr.x * _380.z, 0.0f, 1.0f), clamp(_212_fa_pbr.y * _380.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_212_fa_maps.y * (_424.x - 1.0f)), _212_fa_emissive.xyz + (_212_fa_model_emissive.xyz * _456), _903, _904, _212_fa_layers_b.xyz, _906, _907, _212_fa_layers_a.w, _909, _212_fa_layers_c.y, _212_fa_layers_d.xyz, _212_fa_tr_a.x, _212_fa_tr_a.y, _212_fa_tr_b.xyz, _212_fa_tr_a.z, _212_fa_layers_e.x, _212_fa_layers_e.y, _212_fa_layers_e.z, _212_fa_layers_f.xyz, _212_fa_layers_e.w, _921 };\n    return _948;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * asfloat(points.Load(28)));\n}\n\nvoid frag_main()\n{\n    fa_inst_load();\n    float3 _769 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _769 = -_769;\n    }\n    float2 param = fa_uv;\n    float2 _616 = fa_retro_uv(param);\n    float3 _626 = normalize(_212_fa_camera_pos.xyz - fa_world_pos);\n    SurfaceInput _782 = { fa_world_pos, _769, fa_world_tangent, _616, fa_vertex_color, _626, gl_FrontFacing };\n    SurfaceInput param_1 = _782;\n    SurfaceInput _790 = { fa_world_pos, _769, fa_world_tangent, _616, fa_vertex_color, _626, gl_FrontFacing };\n    SurfaceInput param_2 = _790;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _641 = normalize(param_3.normal);\n    float3 _656 = normalize(float3(dot(fa_pre_r0, _641), dot(fa_pre_r1, _641), dot(fa_pre_r2, _641)));\n    float _668 = _656.z;\n    float2 e = _656.xy / ((abs(_656.x) + abs(_656.y)) + abs(_668)).xx;\n    if (_668 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _711 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _718;\n    if (_711)\n    {\n        _718 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _718 = _711;\n    }\n    if (_718)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 192,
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
            "size": 928,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _93_fa_view_proj : packoffset(c0);\n    row_major float4x4 _93_fa_light_vp : packoffset(c4);\n    float4 _93_fa_uv_scale : packoffset(c8);\n    float4 _93_fa_time : packoffset(c9);\n    float4 _93_fa_lm_so : packoffset(c10);\n    float4 _93_fa_retro : packoffset(c11);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _354_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _536_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _536_fa_vel_prev_vp : packoffset(c4);\n    float4 _536_fa_vel_on : packoffset(c8);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _729_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _357 = int(_354_fa_skin_info.y);\n    if (_357 < 0)\n    {\n        return;\n    }\n    int param = _357;\n    float4 _366 = fa_pal_texel(param);\n    int _372 = min(int(_366.x), 64);\n    int _376 = int(_366.y);\n    int _381 = max(int(_366.z), 1);\n    int _385 = int(_366.w);\n    int _388 = _385 & 1;\n    int _389 = 1 + _388;\n    int _393 = _389 + ((_385 >> 1) & 1);\n    if (gl_VertexIndex >= _376)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _432;\n    for (int i = 0; i < _372; i++)\n    {\n        int param_1 = (_357 + 1) + (i >> 1);\n        float4 _427 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _432 = _427.xy;\n        }\n        else\n        {\n            _432 = _427.zw;\n        }\n        int _450 = ((int(_432.x) * _376) + gl_VertexIndex) * _393;\n        int param_2 = _450;\n        int param_3 = _381;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _432.y);\n        if (shading)\n        {\n            if (_388 != 0)\n            {\n                int param_4 = _450 + 1;\n                int param_5 = _381;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _432.y);\n            }\n            if ((_385 & 2) != 0)\n            {\n                int param_6 = _450 + _389;\n                int param_7 = _381;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _432.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _509 = tangent;\n    float3 _511 = _509.xyz + dt;\n    tangent.x = _511.x;\n    tangent.y = _511.y;\n    tangent.z = _511.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _93_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _242 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _242) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _765 = { mul(float4(position, 1.0f), model).xyz, (((_242 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _93_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _765;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _182 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _196;\n    if (!_182)\n    {\n        _196 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _196 = _182;\n    }\n    if (_196)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _93_fa_retro.x > 0.0f;\n    bool _108;\n    if (_100)\n    {\n        _108 = p.w > 0.0f;\n    }\n    else\n    {\n        _108 = _100;\n    }\n    if (_108)\n    {\n        float2 _122 = float2(_93_fa_retro.x * _93_fa_retro.y, _93_fa_retro.x) * 0.5f;\n        float4 _123 = p;\n        float _126 = p.w;\n        float _137 = p.w;\n        float2 _138 = (floor(((_123.xy / _126.xx) * _122) + 0.5f.xx) / _122) * _137;\n        p.x = _138.x;\n        p.y = _138.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _150;\n    if (_93_fa_retro.z > 0.5f)\n    {\n        _150 = uv * p.w;\n    }\n    else\n    {\n        _150 = uv;\n    }\n    return _150;\n}\n\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _540;\n    if (has_prev)\n    {\n        _540 = _536_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _540 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _555 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _769 = _555.uv;\n    VertexData param_6 = _555;\n    vertex(param_6);\n    _769 = param_6.uv;\n    float4 _570 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(_570, _93_fa_view_proj);\n    float4 _591 = fa_retro_snap(param_7);\n    float2 param_8 = _769;\n    float4 param_9 = _591;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(_570, _93_fa_light_vp).z;\n    fa_pre_r0 = float3(_93_fa_light_vp[0].x, _93_fa_light_vp[1].x, _93_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_93_fa_light_vp[0].y, _93_fa_light_vp[1].y, _93_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_93_fa_light_vp[0].z, _93_fa_light_vp[1].z, _93_fa_light_vp[2].z);\n    gl_Position = _591;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_540)\n    {\n        fa_vtime.x = _536_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_570, _536_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _536_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = _729_fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = false;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 192,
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
            "size": 928,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _81_fa_view_proj : packoffset(c0);\n    row_major float4x4 _81_fa_light_vp : packoffset(c4);\n    float4 _81_fa_uv_scale : packoffset(c8);\n    float4 _81_fa_time : packoffset(c9);\n    float4 _81_fa_lm_so : packoffset(c10);\n    float4 _81_fa_retro : packoffset(c11);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _336_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _452_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _452_fa_vel_prev_vp : packoffset(c4);\n    float4 _452_fa_vel_on : packoffset(c8);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _620_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_336_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _365 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _365;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _365 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _365 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _81_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _230 = cross(model[1].xyz, model[2].xyz);\n    float _233 = (dot(model[0].xyz, _230) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _674 = { mul(float4(position, 1.0f), model).xyz, (((_230 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _233, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _233), texcoord0 * _81_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _674;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _170 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _184;\n    if (!_170)\n    {\n        _184 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _184 = _170;\n    }\n    if (_184)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _88 = _81_fa_retro.x > 0.0f;\n    bool _96;\n    if (_88)\n    {\n        _96 = p.w > 0.0f;\n    }\n    else\n    {\n        _96 = _88;\n    }\n    if (_96)\n    {\n        float2 _110 = float2(_81_fa_retro.x * _81_fa_retro.y, _81_fa_retro.x) * 0.5f;\n        float4 _111 = p;\n        float _114 = p.w;\n        float _125 = p.w;\n        float2 _126 = (floor(((_111.xy / _114.xx) * _110) + 0.5f.xx) / _110) * _125;\n        p.x = _126.x;\n        p.y = _126.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _138;\n    if (_81_fa_retro.z > 0.5f)\n    {\n        _138 = uv * p.w;\n    }\n    else\n    {\n        _138 = uv;\n    }\n    return _138;\n}\n\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _456;\n    if (has_prev)\n    {\n        _456 = _452_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _456 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _471 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _678 = _471.uv;\n    VertexData param_6 = _471;\n    vertex(param_6);\n    _678 = param_6.uv;\n    float4 _486 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(_486, _81_fa_view_proj);\n    float4 _507 = fa_retro_snap(param_7);\n    float2 param_8 = _678;\n    float4 param_9 = _507;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(_486, _81_fa_light_vp).z;\n    fa_pre_r0 = float3(_81_fa_light_vp[0].x, _81_fa_light_vp[1].x, _81_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_81_fa_light_vp[0].y, _81_fa_light_vp[1].y, _81_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_81_fa_light_vp[0].z, _81_fa_light_vp[1].z, _81_fa_light_vp[2].z);\n    gl_Position = _507;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_456)\n    {\n        fa_vtime.x = _452_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_486, _452_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _452_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(_336_fa_skin_info.w);\n    float4x4 _634 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_634, _620_fa_base_model);\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = false;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 192,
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
            "size": 928,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _99_fa_view_proj : packoffset(c0);\n    row_major float4x4 _99_fa_light_vp : packoffset(c4);\n    float4 _99_fa_uv_scale : packoffset(c8);\n    float4 _99_fa_time : packoffset(c9);\n    float4 _99_fa_lm_so : packoffset(c10);\n    float4 _99_fa_retro : packoffset(c11);\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_skin : register(b3)\n{\n    float4 _354_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _661_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _661_fa_vel_prev_vp : packoffset(c4);\n    float4 _661_fa_vel_on : packoffset(c8);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _849_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _482 = int(_354_fa_skin_info.y);\n    if (_482 < 0)\n    {\n        return;\n    }\n    int param = _482;\n    float4 _491 = fa_pal_texel(param);\n    int _497 = min(int(_491.x), 64);\n    int _501 = int(_491.y);\n    int _506 = max(int(_491.z), 1);\n    int _510 = int(_491.w);\n    int _513 = _510 & 1;\n    int _514 = 1 + _513;\n    int _518 = _514 + ((_510 >> 1) & 1);\n    if (gl_VertexIndex >= _501)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _557;\n    for (int i = 0; i < _497; i++)\n    {\n        int param_1 = (_482 + 1) + (i >> 1);\n        float4 _552 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _557 = _552.xy;\n        }\n        else\n        {\n            _557 = _552.zw;\n        }\n        int _575 = ((int(_557.x) * _501) + gl_VertexIndex) * _518;\n        int param_2 = _575;\n        int param_3 = _506;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _557.y);\n        if (shading)\n        {\n            if (_513 != 0)\n            {\n                int param_4 = _575 + 1;\n                int param_5 = _506;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _557.y);\n            }\n            if ((_510 & 2) != 0)\n            {\n                int param_6 = _575 + _514;\n                int param_7 = _506;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _557.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _634 = tangent;\n    float3 _636 = _634.xyz + dt;\n    tangent.x = _636.x;\n    tangent.y = _636.y;\n    tangent.z = _636.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_354_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _383 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _383;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _383 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _383 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _99_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _248 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _248) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _898 = { mul(float4(position, 1.0f), model).xyz, (((_248 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * _99_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _898;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _188 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _202;\n    if (!_188)\n    {\n        _202 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _202 = _188;\n    }\n    if (_202)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _106 = _99_fa_retro.x > 0.0f;\n    bool _114;\n    if (_106)\n    {\n        _114 = p.w > 0.0f;\n    }\n    else\n    {\n        _114 = _106;\n    }\n    if (_114)\n    {\n        float2 _128 = float2(_99_fa_retro.x * _99_fa_retro.y, _99_fa_retro.x) * 0.5f;\n        float4 _129 = p;\n        float _132 = p.w;\n        float _143 = p.w;\n        float2 _144 = (floor(((_129.xy / _132.xx) * _128) + 0.5f.xx) / _128) * _143;\n        p.x = _144.x;\n        p.y = _144.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _156;\n    if (_99_fa_retro.z > 0.5f)\n    {\n        _156 = uv * p.w;\n    }\n    else\n    {\n        _156 = uv;\n    }\n    return _156;\n}\n\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _665;\n    if (has_prev)\n    {\n        _665 = _661_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _665 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _680 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _902 = _680.uv;\n    VertexData param_6 = _680;\n    vertex(param_6);\n    _902 = param_6.uv;\n    float4 _695 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(_695, _99_fa_view_proj);\n    float4 _716 = fa_retro_snap(param_7);\n    float2 param_8 = _902;\n    float4 param_9 = _716;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(_695, _99_fa_light_vp).z;\n    fa_pre_r0 = float3(_99_fa_light_vp[0].x, _99_fa_light_vp[1].x, _99_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_99_fa_light_vp[0].y, _99_fa_light_vp[1].y, _99_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_99_fa_light_vp[0].z, _99_fa_light_vp[1].z, _99_fa_light_vp[2].z);\n    gl_Position = _716;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_665)\n    {\n        fa_vtime.x = _661_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_695, _661_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _661_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(_354_fa_skin_info.w);\n    float4x4 _862 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_862, _849_fa_base_model);\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = false;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 192,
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
            "size": 928,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _176_fa_view_proj : packoffset(c0);\n    row_major float4x4 _176_fa_light_vp : packoffset(c4);\n    float4 _176_fa_uv_scale : packoffset(c8);\n    float4 _176_fa_time : packoffset(c9);\n    float4 _176_fa_lm_so : packoffset(c10);\n    float4 _176_fa_retro : packoffset(c11);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _202_fa_base_model : packoffset(c0);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _118 = cross(model[1].xyz, model[2].xyz);\n    float _122 = (dot(model[0].xyz, _118) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _289 = { mul(float4(position, 1.0f), model).xyz, (((_118 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _122, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _122), texcoord0 * _176_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _289;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _57 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _72;\n    if (!_57)\n    {\n        _72 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _72 = _57;\n    }\n    if (_72)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = _202_fa_base_model;\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mul(float4(param_6.world_pos, 1.0f), _176_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "size": 192,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _200_fa_view_proj : packoffset(c0);\n    row_major float4x4 _200_fa_light_vp : packoffset(c4);\n    float4 _200_fa_uv_scale : packoffset(c8);\n    float4 _200_fa_time : packoffset(c9);\n    float4 _200_fa_lm_so : packoffset(c10);\n    float4 _200_fa_retro : packoffset(c11);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _263_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _442_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _266 = int(_263_fa_skin_info.y);\n    if (_266 < 0)\n    {\n        return;\n    }\n    int param = _266;\n    float4 _275 = fa_pal_texel(param);\n    int _281 = min(int(_275.x), 64);\n    int _285 = int(_275.y);\n    int _290 = max(int(_275.z), 1);\n    int _294 = int(_275.w);\n    int _297 = _294 & 1;\n    int _298 = 1 + _297;\n    int _302 = _298 + ((_294 >> 1) & 1);\n    if (gl_VertexIndex >= _285)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _341;\n    for (int i = 0; i < _281; i++)\n    {\n        int param_1 = (_266 + 1) + (i >> 1);\n        float4 _336 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _341 = _336.xy;\n        }\n        else\n        {\n            _341 = _336.zw;\n        }\n        int _359 = ((int(_341.x) * _285) + gl_VertexIndex) * _302;\n        int param_2 = _359;\n        int param_3 = _290;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _341.y);\n        if (shading)\n        {\n            if (_297 != 0)\n            {\n                int param_4 = _359 + 1;\n                int param_5 = _290;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _341.y);\n            }\n            if ((_294 & 2) != 0)\n            {\n                int param_6 = _359 + _298;\n                int param_7 = _290;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _341.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _418 = tangent;\n    float3 _420 = _418.xyz + dt;\n    tangent.x = _420.x;\n    tangent.y = _420.y;\n    tangent.z = _420.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _142 = cross(model[1].xyz, model[2].xyz);\n    float _146 = (dot(model[0].xyz, _142) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _545 = { mul(float4(position, 1.0f), model).xyz, (((_142 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _146, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _146), texcoord0 * _200_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _545;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _81 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _96;\n    if (!_81)\n    {\n        _96 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _96 = _81;\n    }\n    if (_96)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param = p;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    float4x4 param_3 = _442_fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _200_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "size": 192,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _187_fa_view_proj : packoffset(c0);\n    row_major float4x4 _187_fa_light_vp : packoffset(c4);\n    float4 _187_fa_uv_scale : packoffset(c8);\n    float4 _187_fa_time : packoffset(c9);\n    float4 _187_fa_lm_so : packoffset(c10);\n    float4 _187_fa_retro : packoffset(c11);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _244_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _358_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float4 fa_joints : TEXCOORD5;\n    float4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_244_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _274 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _274;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _274 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _274 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _129 = cross(model[1].xyz, model[2].xyz);\n    float _133 = (dot(model[0].xyz, _129) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _457 = { mul(float4(position, 1.0f), model).xyz, (((_129 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _133, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _133), texcoord0 * _187_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _457;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _68 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _83;\n    if (!_68)\n    {\n        _83 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _83 = _68;\n    }\n    if (_83)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(_244_fa_skin_info.w);\n    float4x4 _373 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    float4x4 param_3 = mul(_373, _358_fa_base_model);\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _187_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "size": 192,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _206_fa_view_proj : packoffset(c0);\n    row_major float4x4 _206_fa_light_vp : packoffset(c4);\n    float4 _206_fa_uv_scale : packoffset(c8);\n    float4 _206_fa_time : packoffset(c9);\n    float4 _206_fa_lm_so : packoffset(c10);\n    float4 _206_fa_retro : packoffset(c11);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _263_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_inst_base : register(b6)\n{\n    row_major float4x4 _568_fa_base_model : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float4 fa_joints : TEXCOORD5;\n    float4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_263_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _293 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _293;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _293 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _293 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = 1.0f.xxx;\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _392 = int(_263_fa_skin_info.y);\n    if (_392 < 0)\n    {\n        return;\n    }\n    int param = _392;\n    float4 _401 = fa_pal_texel(param);\n    int _407 = min(int(_401.x), 64);\n    int _411 = int(_401.y);\n    int _416 = max(int(_401.z), 1);\n    int _420 = int(_401.w);\n    int _423 = _420 & 1;\n    int _424 = 1 + _423;\n    int _428 = _424 + ((_420 >> 1) & 1);\n    if (gl_VertexIndex >= _411)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _467;\n    for (int i = 0; i < _407; i++)\n    {\n        int param_1 = (_392 + 1) + (i >> 1);\n        float4 _462 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _467 = _462.xy;\n        }\n        else\n        {\n            _467 = _462.zw;\n        }\n        int _485 = ((int(_467.x) * _411) + gl_VertexIndex) * _428;\n        int param_2 = _485;\n        int param_3 = _416;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _467.y);\n        if (shading)\n        {\n            if (_423 != 0)\n            {\n                int param_4 = _485 + 1;\n                int param_5 = _416;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _467.y);\n            }\n            if ((_420 & 2) != 0)\n            {\n                int param_6 = _485 + _424;\n                int param_7 = _416;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _467.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _544 = tangent;\n    float3 _546 = _544.xyz + dt;\n    tangent.x = _546.x;\n    tangent.y = _546.y;\n    tangent.z = _546.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _148 = cross(model[1].xyz, model[2].xyz);\n    float _152 = (dot(model[0].xyz, _148) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _683 = { mul(float4(position, 1.0f), model).xyz, (((_148 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _152, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _152), texcoord0 * _206_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _683;\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _87 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w < 0.5f;\n    bool _102;\n    if (!_87)\n    {\n        _102 = asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f);\n    }\n    else\n    {\n        _102 = _87;\n    }\n    if (_102)\n    {\n        v.world_pos = 1000000000.0f.xxx;\n        return;\n    }\n    v.world_pos += asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xyz;\n    v.color = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 16));\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(_263_fa_skin_info.w);\n    float4x4 _583 = fa_skin_matrix(param, param_1, param_2);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param_3 = p;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    float4x4 param_6 = mul(_583, _568_fa_base_model);\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mul(float4(param_12.world_pos, 1.0f), _206_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "size": 192,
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
