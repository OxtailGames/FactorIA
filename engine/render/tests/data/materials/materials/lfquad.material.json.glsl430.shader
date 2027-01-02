{
  "format": "factoria.shader/1",
  "engine": "0.86.0",
  "template": "85060a6c96c3a326e6e51e6582d97816184e460b1b173c18940e76f5c56372ee",
  "slang": "glsl430",
  "params": [
    "tint"
  ],
  "textures": [],
  "kind": "light",
  "programs": {
    "light_function": {
      "vs": "#version 430\n\nlayout(location = 0) in vec2 pos;\n\nvoid main()\n{\n    gl_Position = vec4(pos, 0.0, 1.0);\n}\n\n",
      "fs": "#version 430\n\nstruct LightInput\n{\n    vec2 uv;\n    vec3 direction;\n    float time;\n};\n\nstruct LightMask\n{\n    vec3 color;\n};\n\nuniform vec4 fa_material[1];\nuniform vec4 light_function_params[3];\nlayout(location = 0) out vec4 frag_color;\n\nvoid mask(LightInput i, inout LightMask m)\n{\n    bvec3 _35 = bvec3(i.uv.x < 0.5);\n    vec3 c = vec3(_35.x ? vec3(1.0, 0.0500000007450580596923828125, 0.0500000007450580596923828125).x : vec3(0.0500000007450580596923828125, 1.0, 0.0500000007450580596923828125).x, _35.y ? vec3(1.0, 0.0500000007450580596923828125, 0.0500000007450580596923828125).y : vec3(0.0500000007450580596923828125, 1.0, 0.0500000007450580596923828125).y, _35.z ? vec3(1.0, 0.0500000007450580596923828125, 0.0500000007450580596923828125).z : vec3(0.0500000007450580596923828125, 1.0, 0.0500000007450580596923828125).z);\n    if (i.uv.y < 0.25)\n    {\n        vec3 _319 = c;\n        _319.z = 1.0;\n        c = _319;\n    }\n    m.color = c * fa_material[0].xyz;\n}\n\nvoid main()\n{\n    vec2 _69 = gl_FragCoord.xy - light_function_params[0].xy;\n    int _76 = int(light_function_params[0].z + 0.5);\n    vec2 _291;\n    vec3 _292;\n    if (_76 == 2)\n    {\n        vec2 _97 = clamp(floor(_69 * vec2(0.00390625)), vec2(0.0), vec2(2.0, 1.0));\n        vec2 _107 = ((_69 - (_97 * 256.0)) - vec2(1.0)) * vec2(0.00393700785934925079345703125);\n        int _117 = int((_97.x + (3.0 * _97.y)) + 0.5);\n        vec3 fwd = vec3(1.0, 0.0, 0.0);\n        vec3 up = vec3(0.0, 1.0, 0.0);\n        if (_117 == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n        }\n        else\n        {\n            if (_117 == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (_117 == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (_117 == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (_117 == 5)\n                        {\n                            fwd = vec3(0.0, 0.0, -1.0);\n                        }\n                    }\n                }\n            }\n        }\n        vec3 _172 = normalize((fwd + (cross(fwd, up) * ((2.0 * _107.x) - 1.0))) + (up * (1.0 - (2.0 * _107.y))));\n        _292 = _172;\n        float _177 = _172.x;\n        float _180 = _172.z;\n        float _185;\n        if ((abs(_177) + abs(_180)) > 9.9999999747524270787835121154785e-07)\n        {\n            _185 = atan(_177, -_180);\n        }\n        else\n        {\n            _185 = 0.0;\n        }\n        _291 = vec2(0.5 + (_185 * 0.15915493667125701904296875), 0.5 - (asin(clamp(_172.y, -1.0, 1.0)) * 0.3183098733425140380859375));\n    }\n    else\n    {\n        vec2 p = (_69 - vec2(1.0)) * vec2(0.00393700785934925079345703125);\n        if (_76 == 1)\n        {\n            p = fract(p);\n            _292 = vec3(0.0, 0.0, -1.0);\n        }\n        else\n        {\n            vec2 _231 = (p - vec2(0.5)) * (2.0 * light_function_params[0].w);\n            _292 = normalize(vec3(_231.x, -_231.y, -1.0));\n        }\n        _291 = p;\n    }\n    LightInput param = LightInput(_291, _292, light_function_params[1].x);\n    LightMask param_1 = LightMask(vec3(1.0));\n    mask(param, param_1);\n    float _259;\n    if (param_1.color.x > 0.0)\n    {\n        _259 = min(param_1.color.x, 60000.0);\n    }\n    else\n    {\n        _259 = 0.0;\n    }\n    float _271;\n    if (param_1.color.y > 0.0)\n    {\n        _271 = min(param_1.color.y, 60000.0);\n    }\n    else\n    {\n        _271 = 0.0;\n    }\n    float _282;\n    if (param_1.color.z > 0.0)\n    {\n        _282 = min(param_1.color.z, 60000.0);\n    }\n    else\n    {\n        _282 = 0.0;\n    }\n    frag_color = vec4(_259, _271, _282, 1.0);\n}\n\n",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_50",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 48,
            "struct_name": "light_function_params",
            "inst_name": "_65",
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
