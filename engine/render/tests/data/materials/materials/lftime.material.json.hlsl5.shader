{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "85060a6c96c3a326e6e51e6582d97816184e460b1b173c18940e76f5c56372ee",
  "slang": "hlsl5",
  "animated": true,
  "params": [],
  "textures": [],
  "kind": "light",
  "programs": {
    "light_function": {
      "vs": "static float4 gl_Position;\nstatic float2 pos;\n\nstruct SPIRV_Cross_Input\n{\n    float2 pos : TEXCOORD0;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nvoid vert_main()\n{\n    gl_Position = float4(pos, 0.0f, 1.0f);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    pos = stage_input.pos;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
      "fs": "struct LightInput\n{\n    float2 uv;\n    float3 direction;\n    float time;\n};\n\nstruct LightMask\n{\n    float3 color;\n};\n\nstatic const LightMask _311 = { 1.0f.xxx };\n\ncbuffer light_function_params : register(b1)\n{\n    float4 _46_fa_tile : packoffset(c0);\n    float4 _46_fa_time : packoffset(c1);\n    float4 _46_fa_cspace : packoffset(c2);\n};\n\n\nstatic float4 gl_FragCoord;\nstatic float4 frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nvoid mask(LightInput i, inout LightMask m)\n{\n    m.color = float3(0.5f + (0.5f * sin(i.time * 3.0f)), frac(i.time), 0.25f);\n}\n\nvoid frag_main()\n{\n    float2 _51 = gl_FragCoord.xy - _46_fa_tile.xy;\n    int _60 = int(_46_fa_tile.z + 0.5f);\n    float2 _277;\n    float3 _278;\n    if (_60 == 2)\n    {\n        float2 _83 = clamp(floor(_51 * 0.00390625f.xx), 0.0f.xx, float2(2.0f, 1.0f));\n        float2 _93 = ((_51 - (_83 * 256.0f)) - 1.0f.xx) * 0.00393700785934925079345703125f.xx;\n        int _103 = int((_83.x + (3.0f * _83.y)) + 0.5f);\n        float3 fwd = float3(1.0f, 0.0f, 0.0f);\n        float3 up = float3(0.0f, 1.0f, 0.0f);\n        if (_103 == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n        }\n        else\n        {\n            if (_103 == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (_103 == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (_103 == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (_103 == 5)\n                        {\n                            fwd = float3(0.0f, 0.0f, -1.0f);\n                        }\n                    }\n                }\n            }\n        }\n        float3 _158 = normalize((fwd + (cross(fwd, up) * ((2.0f * _93.x) - 1.0f))) + (up * (1.0f - (2.0f * _93.y))));\n        _278 = _158;\n        float _163 = _158.x;\n        float _166 = _158.z;\n        float _171;\n        if ((abs(_163) + abs(_166)) > 9.9999999747524270787835121154785e-07f)\n        {\n            _171 = atan2(_163, -_166);\n        }\n        else\n        {\n            _171 = 0.0f;\n        }\n        _277 = float2(0.5f + (_171 * 0.15915493667125701904296875f), 0.5f - (asin(clamp(_158.y, -1.0f, 1.0f)) * 0.3183098733425140380859375f));\n    }\n    else\n    {\n        float2 p = (_51 - 1.0f.xx) * 0.00393700785934925079345703125f.xx;\n        if (_60 == 1)\n        {\n            p = frac(p);\n            _278 = float3(0.0f, 0.0f, -1.0f);\n        }\n        else\n        {\n            float2 _217 = (p - 0.5f.xx) * (2.0f * _46_fa_tile.w);\n            _278 = normalize(float3(_217.x, -_217.y, -1.0f));\n        }\n        _277 = p;\n    }\n    LightInput _283 = { _277, _278, _46_fa_time.x };\n    LightInput param = _283;\n    LightMask param_1 = _311;\n    mask(param, param_1);\n    float _245;\n    if (param_1.color.x > 0.0f)\n    {\n        _245 = min(param_1.color.x, 60000.0f);\n    }\n    else\n    {\n        _245 = 0.0f;\n    }\n    float _257;\n    if (param_1.color.y > 0.0f)\n    {\n        _257 = min(param_1.color.y, 60000.0f);\n    }\n    else\n    {\n        _257 = 0.0f;\n    }\n    float _268;\n    if (param_1.color.z > 0.0f)\n    {\n        _268 = min(param_1.color.z, 60000.0f);\n    }\n    else\n    {\n        _268 = 0.0f;\n    }\n    frag_color = float4(_245, _257, _268, 1.0f);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "slot": 1,
            "stage": "fragment",
            "size": 48,
            "struct_name": "light_function_params",
            "inst_name": "_46",
            "hlsl_register_b_n": 1
          }
        ]
      }
    }
  }
}
