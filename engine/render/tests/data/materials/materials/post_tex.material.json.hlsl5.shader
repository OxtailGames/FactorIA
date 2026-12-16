{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "f53d4569a1446f2dea3ad4368f50b24be53df3ead8dae81bb9c4a54ccfaed5f3",
  "slang": "hlsl5",
  "params": [
    "amount"
  ],
  "textures": [
    "mask"
  ],
  "kind": "post",
  "programs": {
    "post": {
      "vs": "cbuffer fa_post_vs_params : register(b0)\n{\n    float4 _51_fa_flip : packoffset(c0);\n};\n\n\nstatic float4 gl_Position;\nstatic float2 pos;\nstatic float2 fa_uv;\n\nstruct SPIRV_Cross_Input\n{\n    float2 pos : TEXCOORD0;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float2 fa_uv : TEXCOORD0;\n    float4 gl_Position : SV_Position;\n};\n\nvoid vert_main()\n{\n    gl_Position = float4(pos, 0.0f, 1.0f);\n    float _33 = pos.y * 0.5f;\n    fa_uv = float2((pos.x * 0.5f) + 0.5f, lerp(0.5f - _33, 0.5f + _33, _51_fa_flip.x));\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    pos = stage_input.pos;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_uv = fa_uv;\n    return stage_output;\n}\n",
      "fs": "struct PostInput\n{\n    float2 uv;\n    float2 texel;\n    float2 size;\n    float time;\n};\n\nstruct PostSurface\n{\n    float4 color;\n};\n\ncbuffer fa_post_params : register(b1)\n{\n    float4 _45_fa_a : packoffset(c0);\n    float4 _45_fa_rc : packoffset(c1);\n    float4 _45_fa_size : packoffset(c2);\n    float4 _45_fa_time : packoffset(c3);\n    float4 _45_fa_weather : packoffset(c4);\n    float4 _45_fa_weather2 : packoffset(c5);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _132_amount : packoffset(c0);\n    float _132_fa_pad0 : packoffset(c0.y);\n    float _132_fa_pad1 : packoffset(c0.z);\n    float _132_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_scene : register(t0);\nSamplerState fa_scene_smp : register(s0);\nTexture2D<float4> mask : register(t1);\nSamplerState mask_smp : register(s2);\n\nstatic float2 fa_uv;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float2 fa_uv : TEXCOORD0;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nfloat2 fa_flip_uv(float2 s)\n{\n    return float2(s.x, lerp(s.y, 1.0f - s.y, _45_fa_a.x));\n}\n\nfloat4 fa_scene_color(float2 uv)\n{\n    float2 _62 = _45_fa_size.zw * 0.5f;\n    float2 param = (clamp(uv, _62, 1.0f.xx - _62) * _45_fa_rc.zw) + _45_fa_rc.xy;\n    return fa_scene.SampleLevel(fa_scene_smp, fa_flip_uv(param), 0.0f);\n}\n\nvoid post(PostInput i, inout PostSurface s)\n{\n    float2 param = i.uv;\n    float3 _136 = lerp(fa_scene_color(param).xyz, mask.Sample(mask_smp, 0.0500000007450580596923828125f.xx).xyz, _132_amount.xxx);\n    s.color.x = _136.x;\n    s.color.y = _136.y;\n    s.color.z = _136.z;\n}\n\nfloat fa_sane(float x)\n{\n    if (((asuint(x) >> 23u) & 255u) == 255u)\n    {\n        return 0.0f;\n    }\n    return clamp(x, 0.0f, 65504.0f);\n}\n\nvoid frag_main()\n{\n    float2 param = fa_uv;\n    float2 _149 = fa_flip_uv(param);\n    float2 param_1 = _149;\n    float4 _168 = fa_scene_color(param_1);\n    float4 _221 = _168;\n    PostInput _220 = { _149, _45_fa_size.zw, _45_fa_size.xy, _45_fa_time.x };\n    PostInput param_2 = _220;\n    PostSurface _223 = { _168 };\n    PostSurface param_3 = _223;\n    post(param_2, param_3);\n    _221 = param_3.color;\n    float _185;\n    if (((asuint(param_3.color.w) >> 23u) & 255u) == 255u)\n    {\n        _185 = 1.0f;\n    }\n    else\n    {\n        _185 = clamp(_221.w, 0.0f, 1.0f);\n    }\n    float param_4 = _221.x;\n    float param_5 = _221.y;\n    float param_6 = _221.z;\n    fa_frag_color = float4(fa_sane(param_4), fa_sane(param_5), fa_sane(param_6), _185);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_uv = stage_input.fa_uv;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "type": "vec2",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 0
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_post_vs_params",
            "inst_name": "_51",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 96,
            "struct_name": "fa_post_params",
            "inst_name": "_45",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_132",
            "hlsl_register_b_n": 5
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 0,
              "stage": "fragment",
              "name": "fa_scene",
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
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 1
            }
          }
        ],
        "samplers": [
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_scene_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 0
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_scene_fa_scene_smp",
            "view_name": "fa_scene",
            "sampler_name": "fa_scene_smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 2,
            "sampler_slot": 2
          }
        ]
      }
    }
  }
}
