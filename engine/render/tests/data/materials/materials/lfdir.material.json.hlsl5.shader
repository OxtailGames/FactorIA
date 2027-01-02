{
  "format": "factoria.shader/1",
  "engine": "0.86.0",
  "template": "85060a6c96c3a326e6e51e6582d97816184e460b1b173c18940e76f5c56372ee",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "kind": "light",
  "programs": {
    "light_function": {
      "vs": "static float4 gl_Position;\nstatic float2 pos;\n\nstruct SPIRV_Cross_Input\n{\n    float2 pos : TEXCOORD0;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nvoid vert_main()\n{\n    gl_Position = float4(pos, 0.0f, 1.0f);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    pos = stage_input.pos;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
      "fs": "struct LightInput\n{\n    float2 uv;\n    float3 direction;\n    float time;\n};\n\nstruct LightMask\n{\n    float3 color;\n};\n\nstatic const LightMask _304 = { 1.0f.xxx };\n\ncbuffer light_function_params : register(b1)\n{\n    float4 _37_fa_tile : packoffset(c0);\n    float4 _37_fa_time : packoffset(c1);\n    float4 _37_fa_cspace : packoffset(c2);\n};\n\n\nstatic float4 gl_FragCoord;\nstatic float4 frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nvoid mask(LightInput i, inout LightMask m)\n{\n    m.color = step(0.0f.xxx, i.direction);\n}\n\nvoid frag_main()\n{\n    float2 _42 = gl_FragCoord.xy - _37_fa_tile.xy;\n    int _52 = int(_37_fa_tile.z + 0.5f);\n    float2 _270;\n    float3 _271;\n    if (_52 == 2)\n    {\n        float2 _75 = clamp(floor(_42 * 0.00390625f.xx), 0.0f.xx, float2(2.0f, 1.0f));\n        float2 _85 = ((_42 - (_75 * 256.0f)) - 1.0f.xx) * 0.00393700785934925079345703125f.xx;\n        int _96 = int((_75.x + (3.0f * _75.y)) + 0.5f);\n        float3 fwd = float3(1.0f, 0.0f, 0.0f);\n        float3 up = float3(0.0f, 1.0f, 0.0f);\n        if (_96 == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n        }\n        else\n        {\n            if (_96 == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (_96 == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (_96 == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (_96 == 5)\n                        {\n                            fwd = float3(0.0f, 0.0f, -1.0f);\n                        }\n                    }\n                }\n            }\n        }\n        float3 _151 = normalize((fwd + (cross(fwd, up) * ((2.0f * _85.x) - 1.0f))) + (up * (1.0f - (2.0f * _85.y))));\n        _271 = _151;\n        float _156 = _151.x;\n        float _159 = _151.z;\n        float _164;\n        if ((abs(_156) + abs(_159)) > 9.9999999747524270787835121154785e-07f)\n        {\n            _164 = atan2(_156, -_159);\n        }\n        else\n        {\n            _164 = 0.0f;\n        }\n        _270 = float2(0.5f + (_164 * 0.15915493667125701904296875f), 0.5f - (asin(clamp(_151.y, -1.0f, 1.0f)) * 0.3183098733425140380859375f));\n    }\n    else\n    {\n        float2 p = (_42 - 1.0f.xx) * 0.00393700785934925079345703125f.xx;\n        if (_52 == 1)\n        {\n            p = frac(p);\n            _271 = float3(0.0f, 0.0f, -1.0f);\n        }\n        else\n        {\n            float2 _210 = (p - 0.5f.xx) * (2.0f * _37_fa_tile.w);\n            _271 = normalize(float3(_210.x, -_210.y, -1.0f));\n        }\n        _270 = p;\n    }\n    LightInput _276 = { _270, _271, _37_fa_time.x };\n    LightInput param = _276;\n    LightMask param_1 = _304;\n    mask(param, param_1);\n    float _238;\n    if (param_1.color.x > 0.0f)\n    {\n        _238 = min(param_1.color.x, 60000.0f);\n    }\n    else\n    {\n        _238 = 0.0f;\n    }\n    float _250;\n    if (param_1.color.y > 0.0f)\n    {\n        _250 = min(param_1.color.y, 60000.0f);\n    }\n    else\n    {\n        _250 = 0.0f;\n    }\n    float _261;\n    if (param_1.color.z > 0.0f)\n    {\n        _261 = min(param_1.color.z, 60000.0f);\n    }\n    else\n    {\n        _261 = 0.0f;\n    }\n    frag_color = float4(_238, _250, _261, 1.0f);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_37",
            "hlsl_register_b_n": 1
          }
        ]
      }
    }
  }
}
