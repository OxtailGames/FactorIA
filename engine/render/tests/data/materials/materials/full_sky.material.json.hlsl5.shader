{
  "format": "factoria.shader/1",
  "engine": "0.47.0",
  "template": "7b588a2c6b5a0ce8335e37cf16a2c8390091e6f8ba674d153445af32766d133c",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "full": true,
  "shadow": "none",
  "prepass": false,
  "passes": [
    {
      "name": "main",
      "cull": "back",
      "depthTest": true,
      "depthWrite": true,
      "blend": "none",
      "program": "mesh",
      "programSkin": "mesh_skin"
    }
  ],
  "programs": {
    "mesh": {
      "vs": "cbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _113_fa_view_proj : packoffset(c0);\n    row_major float4x4 _113_fa_light_vp : packoffset(c4);\n    float4 _113_fa_uv_scale : packoffset(c8);\n    float4 _113_fa_time : packoffset(c9);\n    float4 _113_fa_lm_so : packoffset(c10);\n    float4 _113_fa_retro : packoffset(c11);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 fa_position;\nstatic float3 v_pos;\nstatic float3 v_normal;\nstatic float3 fa_normal;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_tangent;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 v_pos : TEXCOORD0;\n    float3 v_normal : TEXCOORD1;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float4x4 fa_model;\n\nvoid fa_inst_begin()\n{\n}\n\nfloat3 fa_world_position(float3 p)\n{\n    return mul(float4(p, 1.0f), fa_model).xyz;\n}\n\nfloat3 fa_world_direction(float3 n)\n{\n    float3 _57 = cross(fa_model[1].xyz, fa_model[2].xyz);\n    return normalize((((_57 * n.x) + (cross(fa_model[2].xyz, fa_model[0].xyz) * n.y)) + (cross(fa_model[0].xyz, fa_model[1].xyz) * n.z)) * ((dot(fa_model[0].xyz, _57) < 0.0f) ? (-1.0f) : 1.0f));\n}\n\nvoid fa_user_main()\n{\n    float3 param = fa_position;\n    float3 _98 = fa_world_position(param);\n    v_pos = _98;\n    float3 param_1 = fa_normal;\n    v_normal = fa_world_direction(param_1);\n    gl_Position = mul(float4(_98, 1.0f), _113_fa_view_proj);\n}\n\nvoid vert_main()\n{\n    fa_inst_begin();\n    fa_model = float4x4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    fa_user_main();\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_tangent = stage_input.fa_tangent;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.v_pos = v_pos;\n    stage_output.v_normal = v_normal;\n    return stage_output;\n}\n",
      "fs": "cbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _276_fa_camera_pos : packoffset(c0);\n    float4 _276_fa_ambient : packoffset(c1);\n    float4 _276_fa_base_color : packoffset(c2);\n    float4 _276_fa_emissive : packoffset(c3);\n    float4 _276_fa_model_emissive : packoffset(c4);\n    float4 _276_fa_pbr : packoffset(c5);\n    float4 _276_fa_maps : packoffset(c6);\n    float4 _276_fa_fog : packoffset(c7);\n    float4 _276_fa_fog_b : packoffset(c8);\n    float4 _276_fa_fog_c : packoffset(c9);\n    float4 _276_fa_counts : packoffset(c10);\n    float4 _276_fa_env_sky : packoffset(c11);\n    float4 _276_fa_env_horizon : packoffset(c12);\n    float4 _276_fa_time : packoffset(c13);\n    float4 _276_fa_cl_vpx : packoffset(c14);\n    float4 _276_fa_cl_vpy : packoffset(c15);\n    float4 _276_fa_cl_vpw : packoffset(c16);\n    float4 _276_fa_cl_fwd : packoffset(c17);\n    float4 _276_fa_cl_grid : packoffset(c18);\n    float4 _276_fa_cl_info : packoffset(c19);\n    float4 _276_fa_layers_a : packoffset(c20);\n    float4 _276_fa_layers_b : packoffset(c21);\n    float4 _276_fa_layers_c : packoffset(c22);\n    float4 _276_fa_layers_d : packoffset(c23);\n    float4 _276_fa_ct_a : packoffset(c24);\n    float4 _276_fa_ct_b : packoffset(c25);\n    float4 _276_fa_ct_vpx : packoffset(c26);\n    float4 _276_fa_ct_vpy : packoffset(c27);\n    float4 _276_fa_ct_vpw : packoffset(c28);\n    float4 _276_fa_ct_fwd : packoffset(c29);\n    float4 _276_fa_tr_a : packoffset(c30);\n    float4 _276_fa_tr_b : packoffset(c31);\n    float4 _276_fa_probe_sh[9] : packoffset(c32);\n    float4 _276_fa_atlas : packoffset(c41);\n    float4 _276_fa_rpa_tile : packoffset(c42);\n    float4 _276_fa_rpa_pos : packoffset(c43);\n    float4 _276_fa_rpa_bx : packoffset(c44);\n    float4 _276_fa_rpa_by : packoffset(c45);\n    float4 _276_fa_rpa_bz : packoffset(c46);\n    float4 _276_fa_rpb_tile : packoffset(c47);\n    float4 _276_fa_rpb_pos : packoffset(c48);\n    float4 _276_fa_rpb_bx : packoffset(c49);\n    float4 _276_fa_rpb_by : packoffset(c50);\n    float4 _276_fa_rpb_bz : packoffset(c51);\n    float4 _276_fa_gi : packoffset(c52);\n    float4 _276_fa_gi_px : packoffset(c53);\n    float4 _276_fa_retro : packoffset(c54);\n    float4 _276_fa_retro_b : packoffset(c55);\n    float4 _276_fa_layers_e : packoffset(c56);\n    float4 _276_fa_layers_f : packoffset(c57);\n};\n\nTexture2D<float4> fa_probe_atlas : register(t0);\nSamplerState fa_env_smp : register(s10);\n\nstatic float3 v_normal;\nstatic float3 v_pos;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 v_pos : TEXCOORD0;\n    float3 v_normal : TEXCOORD1;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _461 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _464 = _461.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_464 * _464, exp2((-9.27999973297119140625f) * ndv)) * _464) + _461.y)) + _461.zw;\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _78 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _81 = _78.x;\n    float _83 = _78.z;\n    float2 e = float2(_81, _83);\n    if (_78.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_83)) * ((_81 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_81)) * ((_83 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _129_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _129_dummy_parameter)));\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _143;\n    if (lv == 0)\n    {\n        _143 = 0.0f;\n    }\n    else\n    {\n        _143 = res + 2.0f;\n    }\n    float _154;\n    if (lv == 0)\n    {\n        _154 = 0.0f;\n    }\n    else\n    {\n        _154 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_143, _154)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _204;\n    if (res > 64.5f)\n    {\n        _204 = 5.0f;\n    }\n    else\n    {\n        _204 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _221 = clamp(rough, 0.0f, 1.0f) * (_204 - 1.0f);\n    int _228 = int(min(floor(_221), _204 - 2.0f));\n    float _233 = _221 - float(_228);\n    float3 param = d;\n    float2 _237 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _228;\n    float2 param_4 = _237;\n    float3 _247 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_233 < 0.00200000009499490261077880859375f)\n    {\n        return _247;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _228 + 1;\n    float2 param_8 = _237;\n    return lerp(_247, fa_probe_level(param_5, param_6, param_7, param_8), _233.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _286 = (1.0f - _276_fa_rpa_tile.w) - _276_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _291 = _286 > 0.0005000000237487256526947021484375f;\n    bool _298;\n    if (_291)\n    {\n        _298 = _276_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _298 = _291;\n    }\n    if (_298)\n    {\n        float _304 = rough * rough;\n        float _337 = 0.60000002384185791015625f * _304;\n        outc = lerp(lerp(_276_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_276_fa_env_horizon.xyz, _276_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _304)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _337, 0.0500000007450580596923828125f + _337, d.y).xxx), ((_276_fa_env_sky.xyz + _276_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_304 * 0.60000002384185791015625f).xxx) * _286;\n    }\n    float4 _407;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _276_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _286;\n        bool _396;\n        if (_291)\n        {\n            _396 = _276_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _396 = _291;\n        }\n        bool run = _396;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _407 = _276_fa_rpa_tile;\n            }\n            else\n            {\n                _407 = _276_fa_rpb_tile;\n            }\n            origin = _407.xy;\n            res = _407.z;\n            wgt = _407.w;\n            run = _407.w > 0.0f;\n        }\n        if (run)\n        {\n            float2 param = origin;\n            float param_1 = res;\n            float3 param_2 = d;\n            float param_3 = rough;\n            outc += (fa_probe_radiance(param, param_1, param_2, param_3) * wgt);\n        }\n    }\n    return outc;\n}\n\nfloat3 fa_sky_reflection(float3 n, float3 v, float3 f0, float roughness)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _504 = fa_env_brdf(param, param_1);\n    float3 param_2 = reflect(-v, n);\n    float param_3 = roughness;\n    return fa_environment(param_2, param_3) * ((f0 * _504.x) + _504.y.xxx);\n}\n\nvoid fa_user_main()\n{\n    float3 _525 = normalize(v_normal);\n    float3 _533 = normalize(_276_fa_camera_pos.xyz - v_pos);\n    float param = 0.100000001490116119384765625f;\n    float param_1 = max(dot(_525, _533), 9.9999997473787516355514526367188e-05f);\n    float2 _547 = fa_env_brdf(param, param_1);\n    float3 param_2 = reflect(-_533, _525);\n    float param_3 = 0.100000001490116119384765625f;\n    float3 param_4 = _525;\n    float3 param_5 = _533;\n    float3 param_6 = 1.0f.xxx;\n    float param_7 = 0.100000001490116119384765625f;\n    fa_frag_color = float4(((fa_environment(param_2, param_3) * ((1.0f.xxx * _547.x) + _547.y.xxx)) * 0.5f) + (fa_sky_reflection(param_4, param_5, param_6, param_7) * 0.5f), 1.0f);\n}\n\nvoid frag_main()\n{\n    fa_inst_load();\n    fa_user_main();\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    v_normal = stage_input.v_normal;\n    v_pos = stage_input.v_pos;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_113",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_276",
            "hlsl_register_b_n": 1
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 14,
              "stage": "fragment",
              "name": "fa_probe_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 0
            }
          }
        ],
        "samplers": [
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 10
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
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
    "mesh_skin": {
      "vs": "cbuffer fa_skin : register(b3)\n{\n    float4 _60_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _273_fa_view_proj : packoffset(c0);\n    row_major float4x4 _273_fa_light_vp : packoffset(c4);\n    float4 _273_fa_uv_scale : packoffset(c8);\n    float4 _273_fa_time : packoffset(c9);\n    float4 _273_fa_lm_so : packoffset(c10);\n    float4 _273_fa_retro : packoffset(c11);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float3 fa_position;\nstatic float3 v_pos;\nstatic float3 v_normal;\nstatic float3 fa_normal;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_tangent;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 v_pos : TEXCOORD0;\n    float3 v_normal : TEXCOORD1;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float4x4 fa_model;\n\nvoid fa_inst_begin()\n{\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights)\n{\n    int _66 = int(_60_fa_skin_info.x);\n    if (_66 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _108 = _66 + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _108;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _108 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _108 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_world_position(float3 p)\n{\n    return mul(float4(p, 1.0f), fa_model).xyz;\n}\n\nfloat3 fa_world_direction(float3 n)\n{\n    float3 _223 = cross(fa_model[1].xyz, fa_model[2].xyz);\n    return normalize((((_223 * n.x) + (cross(fa_model[2].xyz, fa_model[0].xyz) * n.y)) + (cross(fa_model[0].xyz, fa_model[1].xyz) * n.z)) * ((dot(fa_model[0].xyz, _223) < 0.0f) ? (-1.0f) : 1.0f));\n}\n\nvoid fa_user_main()\n{\n    float3 param = fa_position;\n    float3 _258 = fa_world_position(param);\n    v_pos = _258;\n    float3 param_1 = fa_normal;\n    v_normal = fa_world_direction(param_1);\n    gl_Position = mul(float4(_258, 1.0f), _273_fa_view_proj);\n}\n\nvoid vert_main()\n{\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    fa_model = mul(fa_skin_matrix(param, param_1), float4x4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3));\n    fa_user_main();\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_tangent = stage_input.fa_tangent;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.v_pos = v_pos;\n    stage_output.v_normal = v_normal;\n    return stage_output;\n}\n",
      "fs": "cbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _276_fa_camera_pos : packoffset(c0);\n    float4 _276_fa_ambient : packoffset(c1);\n    float4 _276_fa_base_color : packoffset(c2);\n    float4 _276_fa_emissive : packoffset(c3);\n    float4 _276_fa_model_emissive : packoffset(c4);\n    float4 _276_fa_pbr : packoffset(c5);\n    float4 _276_fa_maps : packoffset(c6);\n    float4 _276_fa_fog : packoffset(c7);\n    float4 _276_fa_fog_b : packoffset(c8);\n    float4 _276_fa_fog_c : packoffset(c9);\n    float4 _276_fa_counts : packoffset(c10);\n    float4 _276_fa_env_sky : packoffset(c11);\n    float4 _276_fa_env_horizon : packoffset(c12);\n    float4 _276_fa_time : packoffset(c13);\n    float4 _276_fa_cl_vpx : packoffset(c14);\n    float4 _276_fa_cl_vpy : packoffset(c15);\n    float4 _276_fa_cl_vpw : packoffset(c16);\n    float4 _276_fa_cl_fwd : packoffset(c17);\n    float4 _276_fa_cl_grid : packoffset(c18);\n    float4 _276_fa_cl_info : packoffset(c19);\n    float4 _276_fa_layers_a : packoffset(c20);\n    float4 _276_fa_layers_b : packoffset(c21);\n    float4 _276_fa_layers_c : packoffset(c22);\n    float4 _276_fa_layers_d : packoffset(c23);\n    float4 _276_fa_ct_a : packoffset(c24);\n    float4 _276_fa_ct_b : packoffset(c25);\n    float4 _276_fa_ct_vpx : packoffset(c26);\n    float4 _276_fa_ct_vpy : packoffset(c27);\n    float4 _276_fa_ct_vpw : packoffset(c28);\n    float4 _276_fa_ct_fwd : packoffset(c29);\n    float4 _276_fa_tr_a : packoffset(c30);\n    float4 _276_fa_tr_b : packoffset(c31);\n    float4 _276_fa_probe_sh[9] : packoffset(c32);\n    float4 _276_fa_atlas : packoffset(c41);\n    float4 _276_fa_rpa_tile : packoffset(c42);\n    float4 _276_fa_rpa_pos : packoffset(c43);\n    float4 _276_fa_rpa_bx : packoffset(c44);\n    float4 _276_fa_rpa_by : packoffset(c45);\n    float4 _276_fa_rpa_bz : packoffset(c46);\n    float4 _276_fa_rpb_tile : packoffset(c47);\n    float4 _276_fa_rpb_pos : packoffset(c48);\n    float4 _276_fa_rpb_bx : packoffset(c49);\n    float4 _276_fa_rpb_by : packoffset(c50);\n    float4 _276_fa_rpb_bz : packoffset(c51);\n    float4 _276_fa_gi : packoffset(c52);\n    float4 _276_fa_gi_px : packoffset(c53);\n    float4 _276_fa_retro : packoffset(c54);\n    float4 _276_fa_retro_b : packoffset(c55);\n    float4 _276_fa_layers_e : packoffset(c56);\n    float4 _276_fa_layers_f : packoffset(c57);\n};\n\nTexture2D<float4> fa_probe_atlas : register(t0);\nSamplerState fa_env_smp : register(s10);\n\nstatic float3 v_normal;\nstatic float3 v_pos;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 v_pos : TEXCOORD0;\n    float3 v_normal : TEXCOORD1;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _461 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _464 = _461.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_464 * _464, exp2((-9.27999973297119140625f) * ndv)) * _464) + _461.y)) + _461.zw;\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _78 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _81 = _78.x;\n    float _83 = _78.z;\n    float2 e = float2(_81, _83);\n    if (_78.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_83)) * ((_81 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_81)) * ((_83 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _129_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _129_dummy_parameter)));\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _143;\n    if (lv == 0)\n    {\n        _143 = 0.0f;\n    }\n    else\n    {\n        _143 = res + 2.0f;\n    }\n    float _154;\n    if (lv == 0)\n    {\n        _154 = 0.0f;\n    }\n    else\n    {\n        _154 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_143, _154)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _204;\n    if (res > 64.5f)\n    {\n        _204 = 5.0f;\n    }\n    else\n    {\n        _204 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _221 = clamp(rough, 0.0f, 1.0f) * (_204 - 1.0f);\n    int _228 = int(min(floor(_221), _204 - 2.0f));\n    float _233 = _221 - float(_228);\n    float3 param = d;\n    float2 _237 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _228;\n    float2 param_4 = _237;\n    float3 _247 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_233 < 0.00200000009499490261077880859375f)\n    {\n        return _247;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _228 + 1;\n    float2 param_8 = _237;\n    return lerp(_247, fa_probe_level(param_5, param_6, param_7, param_8), _233.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _286 = (1.0f - _276_fa_rpa_tile.w) - _276_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _291 = _286 > 0.0005000000237487256526947021484375f;\n    bool _298;\n    if (_291)\n    {\n        _298 = _276_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _298 = _291;\n    }\n    if (_298)\n    {\n        float _304 = rough * rough;\n        float _337 = 0.60000002384185791015625f * _304;\n        outc = lerp(lerp(_276_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_276_fa_env_horizon.xyz, _276_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _304)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _337, 0.0500000007450580596923828125f + _337, d.y).xxx), ((_276_fa_env_sky.xyz + _276_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_304 * 0.60000002384185791015625f).xxx) * _286;\n    }\n    float4 _407;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _276_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _286;\n        bool _396;\n        if (_291)\n        {\n            _396 = _276_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _396 = _291;\n        }\n        bool run = _396;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _407 = _276_fa_rpa_tile;\n            }\n            else\n            {\n                _407 = _276_fa_rpb_tile;\n            }\n            origin = _407.xy;\n            res = _407.z;\n            wgt = _407.w;\n            run = _407.w > 0.0f;\n        }\n        if (run)\n        {\n            float2 param = origin;\n            float param_1 = res;\n            float3 param_2 = d;\n            float param_3 = rough;\n            outc += (fa_probe_radiance(param, param_1, param_2, param_3) * wgt);\n        }\n    }\n    return outc;\n}\n\nfloat3 fa_sky_reflection(float3 n, float3 v, float3 f0, float roughness)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _504 = fa_env_brdf(param, param_1);\n    float3 param_2 = reflect(-v, n);\n    float param_3 = roughness;\n    return fa_environment(param_2, param_3) * ((f0 * _504.x) + _504.y.xxx);\n}\n\nvoid fa_user_main()\n{\n    float3 _525 = normalize(v_normal);\n    float3 _533 = normalize(_276_fa_camera_pos.xyz - v_pos);\n    float param = 0.100000001490116119384765625f;\n    float param_1 = max(dot(_525, _533), 9.9999997473787516355514526367188e-05f);\n    float2 _547 = fa_env_brdf(param, param_1);\n    float3 param_2 = reflect(-_533, _525);\n    float param_3 = 0.100000001490116119384765625f;\n    float3 param_4 = _525;\n    float3 param_5 = _533;\n    float3 param_6 = 1.0f.xxx;\n    float param_7 = 0.100000001490116119384765625f;\n    fa_frag_color = float4(((fa_environment(param_2, param_3) * ((1.0f.xxx * _547.x) + _547.y.xxx)) * 0.5f) + (fa_sky_reflection(param_4, param_5, param_6, param_7) * 0.5f), 1.0f);\n}\n\nvoid frag_main()\n{\n    fa_inst_load();\n    fa_user_main();\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    v_normal = stage_input.v_normal;\n    v_pos = stage_input.v_pos;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_60",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_273",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_276",
            "hlsl_register_b_n": 1
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 14,
              "stage": "fragment",
              "name": "fa_probe_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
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
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 10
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          }
        ]
      }
    }
  }
}
