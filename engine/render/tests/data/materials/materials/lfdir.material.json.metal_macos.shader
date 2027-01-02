{
  "format": "factoria.shader/1",
  "engine": "0.86.0",
  "template": "85060a6c96c3a326e6e51e6582d97816184e460b1b173c18940e76f5c56372ee",
  "slang": "metal_macos",
  "params": [],
  "textures": [],
  "kind": "light",
  "programs": {
    "light_function": {
      "vs": "#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float2 pos [[attribute(0)]];\n};\n\nvertex main0_out main0(main0_in in [[stage_in]])\n{\n    main0_out out = {};\n    out.gl_Position = float4(in.pos, 0.0, 1.0);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct LightInput\n{\n    float2 uv;\n    float3 direction;\n    float time;\n};\n\nstruct LightMask\n{\n    float3 color;\n};\n\nstruct light_function_params\n{\n    float4 fa_tile;\n    float4 fa_time;\n    float4 fa_cspace;\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid mask(thread const LightInput& i, thread LightMask& m)\n{\n    m.color = step(float3(0.0), i.direction);\n}\n\nfragment main0_out main0(constant light_function_params& _37 [[buffer(1)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float2 _42 = gl_FragCoord.xy - _37.fa_tile.xy;\n    int _52 = int(_37.fa_tile.z + 0.5);\n    float2 _270;\n    float3 _271;\n    if (_52 == 2)\n    {\n        float2 _75 = fast::clamp(floor(_42 * float2(0.00390625)), float2(0.0), float2(2.0, 1.0));\n        float2 _85 = ((_42 - (_75 * 256.0)) - float2(1.0)) * float2(0.00393700785934925079345703125);\n        int _96 = int((_75.x + (3.0 * _75.y)) + 0.5);\n        float3 fwd = float3(1.0, 0.0, 0.0);\n        float3 up = float3(0.0, 1.0, 0.0);\n        if (_96 == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n        }\n        else\n        {\n            if (_96 == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (_96 == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (_96 == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (_96 == 5)\n                        {\n                            fwd = float3(0.0, 0.0, -1.0);\n                        }\n                    }\n                }\n            }\n        }\n        float3 _151 = fast::normalize((fwd + (cross(fwd, up) * ((2.0 * _85.x) - 1.0))) + (up * (1.0 - (2.0 * _85.y))));\n        _271 = _151;\n        float _156 = _151.x;\n        float _159 = _151.z;\n        float _164;\n        if ((abs(_156) + abs(_159)) > 9.9999999747524270787835121154785e-07)\n        {\n            _164 = precise::atan2(_156, -_159);\n        }\n        else\n        {\n            _164 = 0.0;\n        }\n        _270 = float2(0.5 + (_164 * 0.15915493667125701904296875), 0.5 - (asin(fast::clamp(_151.y, -1.0, 1.0)) * 0.3183098733425140380859375));\n    }\n    else\n    {\n        float2 p = (_42 - float2(1.0)) * float2(0.00393700785934925079345703125);\n        if (_52 == 1)\n        {\n            p = fract(p);\n            _271 = float3(0.0, 0.0, -1.0);\n        }\n        else\n        {\n            float2 _210 = (p - float2(0.5)) * (2.0 * _37.fa_tile.w);\n            _271 = fast::normalize(float3(_210.x, -_210.y, -1.0));\n        }\n        _270 = p;\n    }\n    LightInput param = LightInput{ _270, _271, _37.fa_time.x };\n    LightMask param_1 = LightMask{ float3(1.0) };\n    mask(param, param_1);\n    float _238;\n    if (param_1.color.x > 0.0)\n    {\n        _238 = fast::min(param_1.color.x, 60000.0);\n    }\n    else\n    {\n        _238 = 0.0;\n    }\n    float _250;\n    if (param_1.color.y > 0.0)\n    {\n        _250 = fast::min(param_1.color.y, 60000.0);\n    }\n    else\n    {\n        _250 = 0.0;\n    }\n    float _261;\n    if (param_1.color.z > 0.0)\n    {\n        _261 = fast::min(param_1.color.z, 60000.0);\n    }\n    else\n    {\n        _261 = 0.0;\n    }\n    out.frag_color = float4(_238, _250, _261, 1.0);\n    return out;\n}\n\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main0"
        },
        "fragment_func": {
          "entry_point": "main0"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec2",
            "base_type": "Float"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 1,
            "stage": "fragment",
            "size": 48,
            "struct_name": "light_function_params",
            "inst_name": "_37",
            "msl_buffer_n": 1
          }
        ]
      }
    }
  }
}
