{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "d71f1ae80c0276a6206a65b9c4863f4878e88f14cc1dae96ca2d79dd8cd9187e",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "kind": "sky",
  "programs": {
    "sky": {
      "vs": "#version 430\n\nuniform vec4 sky_vs_params[5];\nlayout(location = 0) in vec2 pos;\nlayout(location = 0) out vec3 ray_dir;\n\nvoid main()\n{\n    vec4 _23 = vec4(pos, 1.0, 1.0);\n    gl_Position = _23;\n    vec4 _39 = mat4(sky_vs_params[0], sky_vs_params[1], sky_vs_params[2], sky_vs_params[3]) * _23;\n    ray_dir = (_39.xyz / vec3(_39.w)) - sky_vs_params[4].xyz;\n}\n\n",
      "fs": "#version 430\n\nstruct SkyInput\n{\n    vec3 dir;\n    vec3 sun_dir;\n    float time;\n};\n\nstruct SkySurface\n{\n    vec3 color;\n};\n\nuniform vec4 sky_fs_params[7];\nlayout(location = 0) in vec3 ray_dir;\nlayout(location = 0) out vec4 frag_color;\n\nvoid sky(SkyInput i, inout SkySurface s)\n{\n    s.color = vec3(0.100000001490116119384765625, 0.100000001490116119384765625, 0.20000000298023223876953125) + (vec3(1.0, 0.800000011920928955078125, 0.4000000059604644775390625) * pow(max(dot(i.dir, i.sun_dir), 0.0), 8.0));\n}\n\nvoid main()\n{\n    vec3 _44 = normalize(ray_dir);\n    SkyInput param = SkyInput(_44, sky_fs_params[2].xyz, sky_fs_params[3].x);\n    SkySurface param_1 = SkySurface(mix(sky_fs_params[1].xyz, sky_fs_params[0].xyz, vec3(pow(clamp(_44.y, 0.0, 1.0), 0.550000011920928955078125))));\n    sky(param, param_1);\n    frag_color = vec4(param_1.color * (1.0 + (3.0 * clamp(sky_fs_params[5].z, 0.0, 1.0))), 1.0);\n}\n\n",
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
            "slot": 0,
            "stage": "vertex",
            "size": 80,
            "struct_name": "sky_vs_params",
            "inst_name": "_31",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 5,
                "offset": 0,
                "glsl_name": "sky_vs_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 112,
            "struct_name": "sky_fs_params",
            "inst_name": "_62",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 7,
                "offset": 0,
                "glsl_name": "sky_fs_params"
              }
            ]
          }
        ]
      }
    }
  },
  "usesSun": true
}
