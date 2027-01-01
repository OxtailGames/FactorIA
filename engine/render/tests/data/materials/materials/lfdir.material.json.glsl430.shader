{
  "format": "factoria.shader/1",
  "engine": "0.86.0",
  "template": "85060a6c96c3a326e6e51e6582d97816184e460b1b173c18940e76f5c56372ee",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "kind": "light",
  "programs": {
    "light_function": {
      "vs": "#version 430\n\nlayout(location = 0) in vec2 pos;\n\nvoid main()\n{\n    gl_Position = vec4(pos, 0.0, 1.0);\n}\n\n",
      "fs": "#version 430\n\nstruct LightInput\n{\n    vec2 uv;\n    vec3 direction;\n    float time;\n};\n\nstruct LightMask\n{\n    vec3 color;\n};\n\nuniform vec4 light_function_params[3];\nlayout(location = 0) out vec4 frag_color;\n\nvoid mask(LightInput i, inout LightMask m)\n{\n    m.color = step(vec3(0.0), i.direction);\n}\n\nvoid main()\n{\n    vec2 _42 = gl_FragCoord.xy - light_function_params[0].xy;\n    int _52 = int(light_function_params[0].z + 0.5);\n    vec2 _270;\n    vec3 _271;\n    if (_52 == 2)\n    {\n        vec2 _75 = clamp(floor(_42 * vec2(0.00390625)), vec2(0.0), vec2(2.0, 1.0));\n        vec2 _85 = ((_42 - (_75 * 256.0)) - vec2(1.0)) * vec2(0.00393700785934925079345703125);\n        int _96 = int((_75.x + (3.0 * _75.y)) + 0.5);\n        vec3 fwd = vec3(1.0, 0.0, 0.0);\n        vec3 up = vec3(0.0, 1.0, 0.0);\n        if (_96 == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n        }\n        else\n        {\n            if (_96 == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (_96 == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (_96 == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (_96 == 5)\n                        {\n                            fwd = vec3(0.0, 0.0, -1.0);\n                        }\n                    }\n                }\n            }\n        }\n        vec3 _151 = normalize((fwd + (cross(fwd, up) * ((2.0 * _85.x) - 1.0))) + (up * (1.0 - (2.0 * _85.y))));\n        _271 = _151;\n        float _156 = _151.x;\n        float _159 = _151.z;\n        float _164;\n        if ((abs(_156) + abs(_159)) > 9.9999999747524270787835121154785e-07)\n        {\n            _164 = atan(_156, -_159);\n        }\n        else\n        {\n            _164 = 0.0;\n        }\n        _270 = vec2(0.5 + (_164 * 0.15915493667125701904296875), 0.5 - (asin(clamp(_151.y, -1.0, 1.0)) * 0.3183098733425140380859375));\n    }\n    else\n    {\n        vec2 p = (_42 - vec2(1.0)) * vec2(0.00393700785934925079345703125);\n        if (_52 == 1)\n        {\n            p = fract(p);\n            _271 = vec3(0.0, 0.0, -1.0);\n        }\n        else\n        {\n            vec2 _210 = (p - vec2(0.5)) * (2.0 * light_function_params[0].w);\n            _271 = normalize(vec3(_210.x, -_210.y, -1.0));\n        }\n        _270 = p;\n    }\n    LightInput param = LightInput(_270, _271, light_function_params[1].x);\n    LightMask param_1 = LightMask(vec3(1.0));\n    mask(param, param_1);\n    float _238;\n    if (param_1.color.x > 0.0)\n    {\n        _238 = min(param_1.color.x, 60000.0);\n    }\n    else\n    {\n        _238 = 0.0;\n    }\n    float _250;\n    if (param_1.color.y > 0.0)\n    {\n        _250 = min(param_1.color.y, 60000.0);\n    }\n    else\n    {\n        _250 = 0.0;\n    }\n    float _261;\n    if (param_1.color.z > 0.0)\n    {\n        _261 = min(param_1.color.z, 60000.0);\n    }\n    else\n    {\n        _261 = 0.0;\n    }\n    frag_color = vec4(_238, _250, _261, 1.0);\n}\n\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main"
        },
        "fragment_func": {
          "entry_point": "main"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "pos"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 1,
            "stage": "fragment",
            "size": 48,
            "struct_name": "light_function_params",
            "inst_name": "_37",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 3,
                "offset": 0,
                "glsl_name": "light_function_params"
              }
            ]
          }
        ]
      }
    }
  }
}
