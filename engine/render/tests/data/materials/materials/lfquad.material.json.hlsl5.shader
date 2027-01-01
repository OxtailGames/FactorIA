{
  "format": "factoria.shader/1",
  "engine": "0.86.0",
  "template": "85060a6c96c3a326e6e51e6582d97816184e460b1b173c18940e76f5c56372ee",
  "slang": "hlsl5",
  "params": [
    "tint"
  ],
  "textures": [],
  "kind": "light",
  "programs": {
    "light_function": {
      "vs": "static float4 gl_Position;\nstatic float2 pos;\n\nstruct SPIRV_Cross_Input\n{\n    float2 pos : TEXCOORD0;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nvoid vert_main()\n{\n    gl_Position = float4(pos, 0.0f, 1.0f);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    pos = stage_input.pos;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
      "fs": "struct LightInput\n{\n    float2 uv;\n    float3 direction;\n    float time;\n};\n\nstruct LightMask\n{\n    float3 color;\n};\n\nstatic const LightMask _327 = { 1.0f.xxx };\n\ncbuffer fa_material : register(b5)\n{\n    float4 _50_tint : packoffset(c0);\n};\n\ncbuffer light_function_params : register(b1)\n{\n    float4 _65_fa_tile : packoffset(c0);\n    float4 _65_fa_time : packoffset(c1);\n    float4 _65_fa_cspace : packoffset(c2);\n};\n\n\nstatic float4 gl_FragCoord;\nstatic float4 frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nvoid mask(LightInput i, inout LightMask m)\n{\n    bool3 _35 = (i.uv.x < 0.5f).xxx;\n    float3 c = float3(_35.x ? float3(1.0f, 0.0500000007450580596923828125f, 0.0500000007450580596923828125f).x : float3(0.0500000007450580596923828125f, 1.0f, 0.0500000007450580596923828125f).x, _35.y ? float3(1.0f, 0.0500000007450580596923828125f, 0.0500000007450580596923828125f).y : float3(0.0500000007450580596923828125f, 1.0f, 0.0500000007450580596923828125f).y, _35.z ? float3(1.0f, 0.0500000007450580596923828125f, 0.0500000007450580596923828125f).z : float3(0.0500000007450580596923828125f, 1.0f, 0.0500000007450580596923828125f).z);\n    if (i.uv.y < 0.25f)\n    {\n        float3 _319 = c;\n        _319.z = 1.0f;\n        c = _319;\n    }\n    m.color = c * _50_tint.xyz;\n}\n\nvoid frag_main()\n{\n    float2 _69 = gl_FragCoord.xy - _65_fa_tile.xy;\n    int _76 = int(_65_fa_tile.z + 0.5f);\n    float2 _291;\n    float3 _292;\n    if (_76 == 2)\n    {\n        float2 _97 = clamp(floor(_69 * 0.00390625f.xx), 0.0f.xx, float2(2.0f, 1.0f));\n        float2 _107 = ((_69 - (_97 * 256.0f)) - 1.0f.xx) * 0.00393700785934925079345703125f.xx;\n        int _117 = int((_97.x + (3.0f * _97.y)) + 0.5f);\n        float3 fwd = float3(1.0f, 0.0f, 0.0f);\n        float3 up = float3(0.0f, 1.0f, 0.0f);\n        if (_117 == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n        }\n        else\n        {\n            if (_117 == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (_117 == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (_117 == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (_117 == 5)\n                        {\n                            fwd = float3(0.0f, 0.0f, -1.0f);\n                        }\n                    }\n                }\n            }\n        }\n        float3 _172 = normalize((fwd + (cross(fwd, up) * ((2.0f * _107.x) - 1.0f))) + (up * (1.0f - (2.0f * _107.y))));\n        _292 = _172;\n        float _177 = _172.x;\n        float _180 = _172.z;\n        float _185;\n        if ((abs(_177) + abs(_180)) > 9.9999999747524270787835121154785e-07f)\n        {\n            _185 = atan2(_177, -_180);\n        }\n        else\n        {\n            _185 = 0.0f;\n        }\n        _291 = float2(0.5f + (_185 * 0.15915493667125701904296875f), 0.5f - (asin(clamp(_172.y, -1.0f, 1.0f)) * 0.3183098733425140380859375f));\n    }\n    else\n    {\n        float2 p = (_69 - 1.0f.xx) * 0.00393700785934925079345703125f.xx;\n        if (_76 == 1)\n        {\n            p = frac(p);\n            _292 = float3(0.0f, 0.0f, -1.0f);\n        }\n        else\n        {\n            float2 _231 = (p - 0.5f.xx) * (2.0f * _65_fa_tile.w);\n            _292 = normalize(float3(_231.x, -_231.y, -1.0f));\n        }\n        _291 = p;\n    }\n    LightInput _297 = { _291, _292, _65_fa_time.x };\n    LightInput param = _297;\n    LightMask param_1 = _327;\n    mask(param, param_1);\n    float _259;\n    if (param_1.color.x > 0.0f)\n    {\n        _259 = min(param_1.color.x, 60000.0f);\n    }\n    else\n    {\n        _259 = 0.0f;\n    }\n    float _271;\n    if (param_1.color.y > 0.0f)\n    {\n        _271 = min(param_1.color.y, 60000.0f);\n    }\n    else\n    {\n        _271 = 0.0f;\n    }\n    float _282;\n    if (param_1.color.z > 0.0f)\n    {\n        _282 = min(param_1.color.z, 60000.0f);\n    }\n    else\n    {\n        _282 = 0.0f;\n    }\n    frag_color = float4(_259, _271, _282, 1.0f);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_50",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 48,
            "struct_name": "light_function_params",
            "inst_name": "_65",
            "hlsl_register_b_n": 1
          }
        ]
      }
    }
  }
}
