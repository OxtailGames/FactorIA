{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "85060a6c96c3a326e6e51e6582d97816184e460b1b173c18940e76f5c56372ee",
  "slang": "metal_macos",
  "params": [
    "tint"
  ],
  "textures": [],
  "kind": "light",
  "programs": {
    "light_function": {
      "vs": "#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float2 pos [[attribute(0)]];\n};\n\nvertex main0_out main0(main0_in in [[stage_in]])\n{\n    main0_out out = {};\n    out.gl_Position = float4(in.pos, 0.0, 1.0);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct LightInput\n{\n    float2 uv;\n    float3 direction;\n    float time;\n};\n\nstruct LightMask\n{\n    float3 color;\n};\n\nstruct fa_material\n{\n    float4 tint;\n};\n\nstruct light_function_params\n{\n    float4 fa_tile;\n    float4 fa_time;\n    float4 fa_cspace;\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid mask(thread const LightInput& i, thread LightMask& m, constant fa_material& _50)\n{\n    float3 c = select(float3(0.0500000007450580596923828125, 1.0, 0.0500000007450580596923828125), float3(1.0, 0.0500000007450580596923828125, 0.0500000007450580596923828125), bool3(i.uv.x < 0.5));\n    if (i.uv.y < 0.25)\n    {\n        float3 _319 = c;\n        _319.z = 1.0;\n        c = _319;\n    }\n    m.color = c * _50.tint.xyz;\n}\n\nfragment main0_out main0(constant light_function_params& _65 [[buffer(1)]], constant fa_material& _50 [[buffer(5)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float2 _69 = gl_FragCoord.xy - _65.fa_tile.xy;\n    int _76 = int(_65.fa_tile.z + 0.5);\n    float2 _291;\n    float3 _292;\n    if (_76 == 2)\n    {\n        float2 _97 = fast::clamp(floor(_69 * float2(0.00390625)), float2(0.0), float2(2.0, 1.0));\n        float2 _107 = ((_69 - (_97 * 256.0)) - float2(1.0)) * float2(0.00393700785934925079345703125);\n        int _117 = int((_97.x + (3.0 * _97.y)) + 0.5);\n        float3 fwd = float3(1.0, 0.0, 0.0);\n        float3 up = float3(0.0, 1.0, 0.0);\n        if (_117 == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n        }\n        else\n        {\n            if (_117 == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (_117 == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (_117 == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (_117 == 5)\n                        {\n                            fwd = float3(0.0, 0.0, -1.0);\n                        }\n                    }\n                }\n            }\n        }\n        float3 _172 = fast::normalize((fwd + (cross(fwd, up) * ((2.0 * _107.x) - 1.0))) + (up * (1.0 - (2.0 * _107.y))));\n        _292 = _172;\n        float _177 = _172.x;\n        float _180 = _172.z;\n        float _185;\n        if ((abs(_177) + abs(_180)) > 9.9999999747524270787835121154785e-07)\n        {\n            _185 = precise::atan2(_177, -_180);\n        }\n        else\n        {\n            _185 = 0.0;\n        }\n        _291 = float2(0.5 + (_185 * 0.15915493667125701904296875), 0.5 - (asin(fast::clamp(_172.y, -1.0, 1.0)) * 0.3183098733425140380859375));\n    }\n    else\n    {\n        float2 p = (_69 - float2(1.0)) * float2(0.00393700785934925079345703125);\n        if (_76 == 1)\n        {\n            p = fract(p);\n            _292 = float3(0.0, 0.0, -1.0);\n        }\n        else\n        {\n            float2 _231 = (p - float2(0.5)) * (2.0 * _65.fa_tile.w);\n            _292 = fast::normalize(float3(_231.x, -_231.y, -1.0));\n        }\n        _291 = p;\n    }\n    LightInput param = LightInput{ _291, _292, _65.fa_time.x };\n    LightMask param_1 = LightMask{ float3(1.0) };\n    mask(param, param_1, _50);\n    float _259;\n    if (param_1.color.x > 0.0)\n    {\n        _259 = fast::min(param_1.color.x, 60000.0);\n    }\n    else\n    {\n        _259 = 0.0;\n    }\n    float _271;\n    if (param_1.color.y > 0.0)\n    {\n        _271 = fast::min(param_1.color.y, 60000.0);\n    }\n    else\n    {\n        _271 = 0.0;\n    }\n    float _282;\n    if (param_1.color.z > 0.0)\n    {\n        _282 = fast::min(param_1.color.z, 60000.0);\n    }\n    else\n    {\n        _282 = 0.0;\n    }\n    out.frag_color = float4(_259, _271, _282, 1.0);\n    return out;\n}\n\n",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_50",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 48,
            "struct_name": "light_function_params",
            "inst_name": "_65",
            "msl_buffer_n": 1
          }
        ]
      }
    }
  }
}
