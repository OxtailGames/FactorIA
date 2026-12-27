{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "99a5abcaf84ff015cb295f1d99c493177264df5a6e599849ac94531a9a5e55f2",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "full": true,
  "shadow": "none",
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
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 0) out vec3 v_pos;\nlayout(location = 1) out vec3 v_normal;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nmat4 fa_model;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _44 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_44 >> 16) & 255), float((_44 >> 8) & 255), float(_44 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec3 fa_world_position(vec3 p)\n{\n    return (fa_model * vec4(p, 1.0)).xyz;\n}\n\nvec3 fa_world_direction(vec3 n)\n{\n    vec3 _107 = cross(fa_model[1].xyz, fa_model[2].xyz);\n    return normalize((((_107 * n.x) + (cross(fa_model[2].xyz, fa_model[0].xyz) * n.y)) + (cross(fa_model[0].xyz, fa_model[1].xyz) * n.z)) * ((dot(fa_model[0].xyz, _107) < 0.0) ? (-1.0) : 1.0));\n}\n\nvoid fa_user_main()\n{\n    vec3 param = fa_position;\n    vec3 _146 = fa_world_position(param);\n    v_pos = _146;\n    vec3 param_1 = fa_normal;\n    v_normal = fa_world_direction(param_1);\n    gl_Position = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_146, 1.0);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    fa_model = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    fa_user_main();\n}\n\n",
      "fs": "#version 430\n\nuniform vec4 fa_mesh_fs_params[66];\nlayout(binding = 0) uniform sampler2D fa_probe_atlas_fa_env_smp;\n\nlayout(location = 1) in vec3 v_normal;\nlayout(location = 0) in vec3 v_pos;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _482 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _485 = _482.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_485 * _485, exp2((-9.27999973297119140625) * ndv)) * _485) + _482.y)) + _482.zw;\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _90 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _93 = _90.x;\n    float _95 = _90.z;\n    vec2 e = vec2(_93, _95);\n    if (_90.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_95)) * ((_93 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_93)) * ((_95 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _154;\n    if (lv == 0)\n    {\n        _154 = 0.0;\n    }\n    else\n    {\n        _154 = res + 2.0;\n    }\n    float _165;\n    if (lv == 0)\n    {\n        _165 = 0.0;\n    }\n    else\n    {\n        _165 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_154, _165)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _215;\n    if (res > 64.5)\n    {\n        _215 = 5.0;\n    }\n    else\n    {\n        _215 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _232 = clamp(rough, 0.0, 1.0) * (_215 - 1.0);\n    int _239 = int(min(floor(_232), _215 - 2.0));\n    float _244 = _232 - float(_239);\n    vec3 param = d;\n    vec2 _248 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _239;\n    vec2 param_4 = _248;\n    vec3 _258 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_244 < 0.00200000009499490261077880859375)\n    {\n        return _258;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _239 + 1;\n    vec2 param_8 = _248;\n    return mix(_258, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_244));\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _305 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _310 = _305 > 0.0005000000237487256526947021484375;\n    bool _317;\n    if (_310)\n    {\n        _317 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _317 = _310;\n    }\n    if (_317)\n    {\n        float _323 = rough * rough;\n        float _356 = 0.60000002384185791015625 * _323;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _323)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _356, 0.0500000007450580596923828125 + _356, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_323 * 0.60000002384185791015625)) * _305;\n    }\n    vec4 _426;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _305;\n        bool _415;\n        if (_310)\n        {\n            _415 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _415 = _310;\n        }\n        bool run = _415;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _426 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _426 = fa_mesh_fs_params[47];\n            }\n            origin = _426.xy;\n            res = _426.z;\n            wgt = _426.w;\n            run = _426.w > 0.0;\n        }\n        if (run)\n        {\n            vec2 param = origin;\n            float param_1 = res;\n            vec3 param_2 = d;\n            float param_3 = rough;\n            outc += (fa_probe_radiance(param, param_1, param_2, param_3) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_sky_reflection(vec3 n, vec3 v, vec3 f0, float roughness)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _525 = fa_env_brdf(param, param_1);\n    vec3 param_2 = reflect(-v, n);\n    float param_3 = roughness;\n    return fa_environment(param_2, param_3) * ((f0 * _525.x) + vec3(_525.y));\n}\n\nvoid fa_user_main()\n{\n    vec3 _546 = normalize(v_normal);\n    vec3 _554 = normalize(fa_mesh_fs_params[0].xyz - v_pos);\n    float param = 0.100000001490116119384765625;\n    float param_1 = max(dot(_546, _554), 9.9999997473787516355514526367188e-05);\n    vec2 _568 = fa_env_brdf(param, param_1);\n    vec3 param_2 = reflect(-_554, _546);\n    float param_3 = 0.100000001490116119384765625;\n    vec3 param_4 = _546;\n    vec3 param_5 = _554;\n    vec3 param_6 = vec3(1.0);\n    float param_7 = 0.100000001490116119384765625;\n    fa_frag_color = vec4(((fa_environment(param_2, param_3) * ((vec3(1.0) * _568.x) + vec3(_568.y))) * 0.5) + (fa_sky_reflection(param_4, param_5, param_6, param_7) * 0.5), 1.0);\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_inst_load();\n    fa_user_main();\n}\n\n",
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
            "inst_name": "_161",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_286",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 66,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 14,
              "stage": "fragment",
              "name": "fa_probe_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
            "sampler_type": "filtering"
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          }
        ]
      }
    },
    "mesh_skin": {
      "vs": "#version 430\n\nuniform vec4 fa_skin[2];\nuniform vec4 fa_mesh_vs_params[21];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 0) out vec3 v_pos;\nlayout(location = 1) out vec3 v_normal;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nmat4 fa_model;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _66 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_66 >> 16) & 255), float((_66 >> 8) & 255), float(_66 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _116 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _116) & 65535u);\n    return float((weights[i >> 1] >> _116) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _167 = int(fa_skin[1].x);\n    if (_167 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _185 = uintBitsToFloat(weights[i]);\n            int _199 = base + ((int(joints[i]) + ((_185 < 0.0) ? 256 : 0)) * 3);\n            float _202 = abs(_185);\n            int param = _199;\n            r0 += (fa_pal_texel(param) * _202);\n            int param_1 = _199 + 1;\n            r1 += (fa_pal_texel(param_1) * _202);\n            int param_2 = _199 + 2;\n            r2 += (fa_pal_texel(param_2) * _202);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _167)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _254 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_254 == 0.0)\n            {\n                break;\n            }\n            int _265 = base + (param_6 * 3);\n            total += _254;\n            int param_7 = _265;\n            r0 += (fa_pal_texel(param_7) * _254);\n            int param_8 = _265 + 1;\n            r1 += (fa_pal_texel(param_8) * _254);\n            int param_9 = _265 + 2;\n            r2 += (fa_pal_texel(param_9) * _254);\n        }\n        if ((_167 < 8) && (total > 0.0))\n        {\n            vec4 _303 = vec4(total);\n            r0 /= _303;\n            r1 /= _303;\n            r2 /= _303;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_world_position(vec3 p)\n{\n    return (fa_model * vec4(p, 1.0)).xyz;\n}\n\nvec3 fa_world_direction(vec3 n)\n{\n    vec3 _403 = cross(fa_model[1].xyz, fa_model[2].xyz);\n    return normalize((((_403 * n.x) + (cross(fa_model[2].xyz, fa_model[0].xyz) * n.y)) + (cross(fa_model[0].xyz, fa_model[1].xyz) * n.z)) * ((dot(fa_model[0].xyz, _403) < 0.0) ? (-1.0) : 1.0));\n}\n\nvoid fa_user_main()\n{\n    vec3 param = fa_position;\n    vec3 _438 = fa_world_position(param);\n    v_pos = _438;\n    vec3 param_1 = fa_normal;\n    v_normal = fa_world_direction(param_1);\n    gl_Position = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_438, 1.0);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _525 = fa_skin_matrix(param, param_1, param_2);\n    fa_model = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _525;\n    fa_user_main();\n}\n\n",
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
            "inst_name": "_151",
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
            "inst_name": "_453",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_286",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 66,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 14,
              "stage": "fragment",
              "name": "fa_probe_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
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
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
            "sampler_type": "filtering"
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
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          }
        ]
      },
      "fsFrom": "mesh"
    }
  }
}
