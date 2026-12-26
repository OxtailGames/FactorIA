{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "95a9ea620c47b82a89fb897ff4f61a66a89e5d2d212e2cabd333881a0e470ab7",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "full": true,
  "shadow": "custom",
  "prepass": false,
  "passes": [
    {
      "name": "main",
      "cull": "back",
      "depthTest": true,
      "depthWrite": true,
      "blend": "none",
      "program": "mesh",
      "programSkin": "mesh_skin"
    }
  ],
  "buffers": [
    {
      "name": "points",
      "binding": 0,
      "stride": 32,
      "access": "read",
      "fields": [
        {
          "name": "pos",
          "type": "vec4",
          "offset": 0
        },
        {
          "name": "tint",
          "type": "vec4",
          "offset": 16
        }
      ]
    }
  ],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nlayout(binding = 0, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_inst_base[4];\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nvec3 fa_inst_tint;\nmat4 fa_model;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = vec3(1.0);\n}\n\nvec3 fa_world_position(vec3 p)\n{\n    return (fa_model * vec4(p, 1.0)).xyz;\n}\n\nvoid fa_user_main()\n{\n    int _57;\n    if (fa_mesh_vs_params[20].x > 0.5)\n    {\n        _57 = gl_InstanceID >> 1;\n    }\n    else\n    {\n        _57 = gl_InstanceID;\n    }\n    vec3 param = fa_position;\n    vec4 _87 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(fa_world_position(param) + fa_vs_points.data[_57].pos.xyz, 1.0);\n    bvec4 _102 = bvec4(fa_vs_points.data[_57].pos.w < 0.5);\n    gl_Position = vec4(_102.x ? vec4(2.0, 2.0, 2.0, 1.0).x : _87.x, _102.y ? vec4(2.0, 2.0, 2.0, 1.0).y : _87.y, _102.z ? vec4(2.0, 2.0, 2.0, 1.0).z : _87.z, _102.w ? vec4(2.0, 2.0, 2.0, 1.0).w : _87.w);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    fa_model = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]);\n    fa_user_main();\n}\n\n",
      "fs": "#version 430\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nlayout(binding = 1, std430) readonly buffer fa_points_buf\n{\n    points_item data[];\n} points;\n\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\n\nvoid fa_inst_load()\n{\n}\n\nvoid fa_user_main()\n{\n    fa_frag_color = vec4(points.data[0].tint.xyz, 1.0);\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_inst_load();\n    fa_user_main();\n}\n\n",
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
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_position"
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_normal"
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_texcoord0"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_tangent"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_color"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m0"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m1"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m2"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m3"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_46",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_109",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 4,
                "offset": 0,
                "glsl_name": "fa_inst_base"
              }
            ]
          }
        ],
        "views": [
          {
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "glsl_binding_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "glsl_binding_n": 1
            }
          }
        ]
      }
    },
    "mesh_skin": {
      "vs": "#version 430\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_skin[2];\nlayout(binding = 0, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_inst_base[4];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nvec3 fa_inst_tint;\nmat4 fa_model;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = vec3(1.0);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _75 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _75) & 65535u);\n    return float((weights[i >> 1] >> _75) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _127 = int(fa_skin[1].x);\n    if (_127 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _146 = uintBitsToFloat(weights[i]);\n            int _160 = base + ((int(joints[i]) + ((_146 < 0.0) ? 256 : 0)) * 3);\n            float _163 = abs(_146);\n            int param = _160;\n            r0 += (fa_pal_texel(param) * _163);\n            int param_1 = _160 + 1;\n            r1 += (fa_pal_texel(param_1) * _163);\n            int param_2 = _160 + 2;\n            r2 += (fa_pal_texel(param_2) * _163);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _127)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _216 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_216 == 0.0)\n            {\n                break;\n            }\n            int _227 = base + (param_6 * 3);\n            total += _216;\n            int param_7 = _227;\n            r0 += (fa_pal_texel(param_7) * _216);\n            int param_8 = _227 + 1;\n            r1 += (fa_pal_texel(param_8) * _216);\n            int param_9 = _227 + 2;\n            r2 += (fa_pal_texel(param_9) * _216);\n        }\n        if ((_127 < 8) && (total > 0.0))\n        {\n            vec4 _265 = vec4(total);\n            r0 /= _265;\n            r1 /= _265;\n            r2 /= _265;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_world_position(vec3 p)\n{\n    return (fa_model * vec4(p, 1.0)).xyz;\n}\n\nvoid fa_user_main()\n{\n    int _355;\n    if (fa_mesh_vs_params[20].x > 0.5)\n    {\n        _355 = gl_InstanceID >> 1;\n    }\n    else\n    {\n        _355 = gl_InstanceID;\n    }\n    vec3 param = fa_position;\n    vec4 _384 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(fa_world_position(param) + fa_vs_points.data[_355].pos.xyz, 1.0);\n    bvec4 _396 = bvec4(fa_vs_points.data[_355].pos.w < 0.5);\n    gl_Position = vec4(_396.x ? vec4(2.0, 2.0, 2.0, 1.0).x : _384.x, _396.y ? vec4(2.0, 2.0, 2.0, 1.0).y : _384.y, _396.z ? vec4(2.0, 2.0, 2.0, 1.0).z : _384.z, _396.w ? vec4(2.0, 2.0, 2.0, 1.0).w : _384.w);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_skin[0].w);\n    mat4 _417 = fa_skin_matrix(param, param_1, param_2);\n    fa_model = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]) * _417;\n    fa_user_main();\n}\n\n",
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
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_position"
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_normal"
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_texcoord0"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_tangent"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_color"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m0"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m1"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m2"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m3"
          },
          {
            "slot": 9,
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_joints"
          },
          {
            "slot": 10,
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_weights"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_111",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_349",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_403",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 4,
                "offset": 0,
                "glsl_name": "fa_inst_base"
              }
            ]
          }
        ],
        "views": [
          {
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "glsl_binding_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "glsl_binding_n": 1
            }
          },
          {
            "texture": {
              "slot": 30,
              "stage": "vertex",
              "name": "fa_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering"
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_pal_tex_fa_pal_smp",
            "view_name": "fa_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 30,
            "sampler_slot": 11,
            "glsl_name": "fa_pal_tex_fa_pal_smp"
          }
        ]
      },
      "fsFrom": "mesh"
    },
    "shadow": {
      "vs": "#version 430\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nlayout(binding = 0, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_inst_base[4];\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\nmat4 fa_model;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = vec3(1.0);\n}\n\nvec3 fa_world_position(vec3 p)\n{\n    return (fa_model * vec4(p, 1.0)).xyz;\n}\n\nvoid fa_user_main()\n{\n    int _57;\n    if (fa_mesh_vs_params[20].x > 0.5)\n    {\n        _57 = gl_InstanceID >> 1;\n    }\n    else\n    {\n        _57 = gl_InstanceID;\n    }\n    vec3 param = fa_position;\n    vec4 _87 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(fa_world_position(param) + fa_vs_points.data[_57].pos.xyz, 1.0);\n    bvec4 _102 = bvec4(fa_vs_points.data[_57].pos.w < 0.5);\n    gl_Position = vec4(_102.x ? vec4(2.0, 2.0, 2.0, 1.0).x : _87.x, _102.y ? vec4(2.0, 2.0, 2.0, 1.0).y : _87.y, _102.z ? vec4(2.0, 2.0, 2.0, 1.0).z : _87.z, _102.w ? vec4(2.0, 2.0, 2.0, 1.0).w : _87.w);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    fa_model = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]);\n    fa_user_main();\n}\n\n",
      "fs": "#version 430\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nlayout(binding = 1, std430) readonly buffer fa_points_buf\n{\n    points_item data[];\n} points;\n\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\n\nvoid fa_inst_load()\n{\n}\n\nvoid fa_user_main()\n{\n    fa_frag_color = vec4(points.data[0].tint.xyz, 1.0);\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_inst_load();\n    fa_user_main();\n    fa_frag_color = vec4(gl_FragCoord.z, 0.0, 0.0, 1.0);\n}\n\n",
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
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_position"
          },
          {
            "slot": 1,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m0"
          },
          {
            "slot": 2,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m1"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m2"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m3"
          },
          {
            "slot": 5,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_normal"
          },
          {
            "slot": 6,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_texcoord0"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_tangent"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_color"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_46",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_109",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 4,
                "offset": 0,
                "glsl_name": "fa_inst_base"
              }
            ]
          }
        ],
        "views": [
          {
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "glsl_binding_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "glsl_binding_n": 1
            }
          }
        ]
      }
    },
    "shadow_skin": {
      "vs": "#version 430\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_skin[2];\nlayout(binding = 0, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_inst_base[4];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\nmat4 fa_model;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = vec3(1.0);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _75 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _75) & 65535u);\n    return float((weights[i >> 1] >> _75) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _127 = int(fa_skin[1].x);\n    if (_127 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _146 = uintBitsToFloat(weights[i]);\n            int _160 = base + ((int(joints[i]) + ((_146 < 0.0) ? 256 : 0)) * 3);\n            float _163 = abs(_146);\n            int param = _160;\n            r0 += (fa_pal_texel(param) * _163);\n            int param_1 = _160 + 1;\n            r1 += (fa_pal_texel(param_1) * _163);\n            int param_2 = _160 + 2;\n            r2 += (fa_pal_texel(param_2) * _163);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _127)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _216 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_216 == 0.0)\n            {\n                break;\n            }\n            int _227 = base + (param_6 * 3);\n            total += _216;\n            int param_7 = _227;\n            r0 += (fa_pal_texel(param_7) * _216);\n            int param_8 = _227 + 1;\n            r1 += (fa_pal_texel(param_8) * _216);\n            int param_9 = _227 + 2;\n            r2 += (fa_pal_texel(param_9) * _216);\n        }\n        if ((_127 < 8) && (total > 0.0))\n        {\n            vec4 _265 = vec4(total);\n            r0 /= _265;\n            r1 /= _265;\n            r2 /= _265;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_world_position(vec3 p)\n{\n    return (fa_model * vec4(p, 1.0)).xyz;\n}\n\nvoid fa_user_main()\n{\n    int _355;\n    if (fa_mesh_vs_params[20].x > 0.5)\n    {\n        _355 = gl_InstanceID >> 1;\n    }\n    else\n    {\n        _355 = gl_InstanceID;\n    }\n    vec3 param = fa_position;\n    vec4 _384 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(fa_world_position(param) + fa_vs_points.data[_355].pos.xyz, 1.0);\n    bvec4 _396 = bvec4(fa_vs_points.data[_355].pos.w < 0.5);\n    gl_Position = vec4(_396.x ? vec4(2.0, 2.0, 2.0, 1.0).x : _384.x, _396.y ? vec4(2.0, 2.0, 2.0, 1.0).y : _384.y, _396.z ? vec4(2.0, 2.0, 2.0, 1.0).z : _384.z, _396.w ? vec4(2.0, 2.0, 2.0, 1.0).w : _384.w);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_skin[0].w);\n    mat4 _417 = fa_skin_matrix(param, param_1, param_2);\n    fa_model = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]) * _417;\n    fa_user_main();\n}\n\n",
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
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_position"
          },
          {
            "slot": 1,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m0"
          },
          {
            "slot": 2,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m1"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m2"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m3"
          },
          {
            "slot": 5,
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_joints"
          },
          {
            "slot": 6,
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_weights"
          },
          {
            "slot": 7,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_normal"
          },
          {
            "slot": 8,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_texcoord0"
          },
          {
            "slot": 9,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_tangent"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_color"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_111",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_349",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_403",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 4,
                "offset": 0,
                "glsl_name": "fa_inst_base"
              }
            ]
          }
        ],
        "views": [
          {
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "glsl_binding_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "glsl_binding_n": 1
            }
          },
          {
            "texture": {
              "slot": 30,
              "stage": "vertex",
              "name": "fa_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering"
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_pal_tex_fa_pal_smp",
            "view_name": "fa_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 30,
            "sampler_slot": 11,
            "glsl_name": "fa_pal_tex_fa_pal_smp"
          }
        ]
      },
      "fsFrom": "shadow"
    }
  }
}
