{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "85060a6c96c3a326e6e51e6582d97816184e460b1b173c18940e76f5c56372ee",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "kind": "light",
  "programs": {
    "light_function": {
      "vs": "#version 430\n\nlayout(location = 0) in vec2 pos;\n\nvoid main()\n{\n    gl_Position = vec4(pos, 0.0, 1.0);\n}\n\n",
      "fs": "#version 430\n\nstruct LightInput\n{\n    vec2 uv;\n    vec3 direction;\n    float time;\n};\n\nstruct LightMask\n{\n    vec3 color;\n};\n\nuniform vec4 light_function_params[3];\nlayout(location = 0) out vec4 frag_color;\n\nvoid mask(LightInput i, inout LightMask m)\n{\n    m.color = vec3(0.5 + (0.5 * sin(i.time * 3.0)), fract(i.time), 0.25);\n}\n\nvoid main()\n{\n    vec2 _51 = gl_FragCoord.xy - light_function_params[0].xy;\n    int _60 = int(light_function_params[0].z + 0.5);\n    vec2 _277;\n    vec3 _278;\n    if (_60 == 2)\n    {\n        vec2 _83 = clamp(floor(_51 * vec2(0.00390625)), vec2(0.0), vec2(2.0, 1.0));\n        vec2 _93 = ((_51 - (_83 * 256.0)) - vec2(1.0)) * vec2(0.00393700785934925079345703125);\n        int _103 = int((_83.x + (3.0 * _83.y)) + 0.5);\n        vec3 fwd = vec3(1.0, 0.0, 0.0);\n        vec3 up = vec3(0.0, 1.0, 0.0);\n        if (_103 == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n        }\n        else\n        {\n            if (_103 == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (_103 == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (_103 == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (_103 == 5)\n                        {\n                            fwd = vec3(0.0, 0.0, -1.0);\n                        }\n                    }\n                }\n            }\n        }\n        vec3 _158 = normalize((fwd + (cross(fwd, up) * ((2.0 * _93.x) - 1.0))) + (up * (1.0 - (2.0 * _93.y))));\n        _278 = _158;\n        float _163 = _158.x;\n        float _166 = _158.z;\n        float _171;\n        if ((abs(_163) + abs(_166)) > 9.9999999747524270787835121154785e-07)\n        {\n            _171 = atan(_163, -_166);\n        }\n        else\n        {\n            _171 = 0.0;\n        }\n        _277 = vec2(0.5 + (_171 * 0.15915493667125701904296875), 0.5 - (asin(clamp(_158.y, -1.0, 1.0)) * 0.3183098733425140380859375));\n    }\n    else\n    {\n        vec2 p = (_51 - vec2(1.0)) * vec2(0.00393700785934925079345703125);\n        if (_60 == 1)\n        {\n            p = fract(p);\n            _278 = vec3(0.0, 0.0, -1.0);\n        }\n        else\n        {\n            vec2 _217 = (p - vec2(0.5)) * (2.0 * light_function_params[0].w);\n            _278 = normalize(vec3(_217.x, -_217.y, -1.0));\n        }\n        _277 = p;\n    }\n    LightInput param = LightInput(_277, _278, light_function_params[1].x);\n    LightMask param_1 = LightMask(vec3(1.0));\n    mask(param, param_1);\n    float _245;\n    if (param_1.color.x > 0.0)\n    {\n        _245 = min(param_1.color.x, 60000.0);\n    }\n    else\n    {\n        _245 = 0.0;\n    }\n    float _257;\n    if (param_1.color.y > 0.0)\n    {\n        _257 = min(param_1.color.y, 60000.0);\n    }\n    else\n    {\n        _257 = 0.0;\n    }\n    float _268;\n    if (param_1.color.z > 0.0)\n    {\n        _268 = min(param_1.color.z, 60000.0);\n    }\n    else\n    {\n        _268 = 0.0;\n    }\n    frag_color = vec4(_245, _257, _268, 1.0);\n}\n\n",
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
            "inst_name": "_46",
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
  },
  "animated": true
}
