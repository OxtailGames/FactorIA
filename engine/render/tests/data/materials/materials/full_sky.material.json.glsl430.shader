{
  "format": "factoria.shader/1",
  "engine": "0.47.0",
  "template": "7b588a2c6b5a0ce8335e37cf16a2c8390091e6f8ba674d153445af32766d133c",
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
      "vs": "#version 430\n\nuniform vec4 fa_mesh_vs_params[12];\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 0) out vec3 v_pos;\nlayout(location = 1) out vec3 v_normal;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 4) in vec4 fa_color;\nmat4 fa_model;\n\nvoid fa_inst_begin()\n{\n}\n\nvec3 fa_world_position(vec3 p)\n{\n    return (fa_model * vec4(p, 1.0)).xyz;\n}\n\nvec3 fa_world_direction(vec3 n)\n{\n    vec3 _57 = cross(fa_model[1].xyz, fa_model[2].xyz);\n    return normalize((((_57 * n.x) + (cross(fa_model[2].xyz, fa_model[0].xyz) * n.y)) + (cross(fa_model[0].xyz, fa_model[1].xyz) * n.z)) * ((dot(fa_model[0].xyz, _57) < 0.0) ? (-1.0) : 1.0));\n}\n\nvoid fa_user_main()\n{\n    vec3 param = fa_position;\n    vec3 _98 = fa_world_position(param);\n    v_pos = _98;\n    vec3 param_1 = fa_normal;\n    v_normal = fa_world_direction(param_1);\n    gl_Position = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_98, 1.0);\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    fa_model = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    fa_user_main();\n}\n\n",
      "fs": "#version 430\n\nuniform vec4 fa_mesh_fs_params[58];\nlayout(binding = 0) uniform sampler2D fa_probe_atlas_fa_env_smp;\n\nlayout(location = 1) in vec3 v_normal;\nlayout(location = 0) in vec3 v_pos;\nlayout(location = 0) out vec4 fa_frag_color;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _461 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _464 = _461.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_464 * _464, exp2((-9.27999973297119140625) * ndv)) * _464) + _461.y)) + _461.zw;\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _78 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _81 = _78.x;\n    float _83 = _78.z;\n    vec2 e = vec2(_81, _83);\n    if (_78.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_83)) * ((_81 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_81)) * ((_83 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _143;\n    if (lv == 0)\n    {\n        _143 = 0.0;\n    }\n    else\n    {\n        _143 = res + 2.0;\n    }\n    float _154;\n    if (lv == 0)\n    {\n        _154 = 0.0;\n    }\n    else\n    {\n        _154 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_143, _154)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _204;\n    if (res > 64.5)\n    {\n        _204 = 5.0;\n    }\n    else\n    {\n        _204 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _221 = clamp(rough, 0.0, 1.0) * (_204 - 1.0);\n    int _228 = int(min(floor(_221), _204 - 2.0));\n    float _233 = _221 - float(_228);\n    vec3 param = d;\n    vec2 _237 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _228;\n    vec2 param_4 = _237;\n    vec3 _247 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_233 < 0.00200000009499490261077880859375)\n    {\n        return _247;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _228 + 1;\n    vec2 param_8 = _237;\n    return mix(_247, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_233));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _286 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _291 = _286 > 0.0005000000237487256526947021484375;\n    bool _298;\n    if (_291)\n    {\n        _298 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _298 = _291;\n    }\n    if (_298)\n    {\n        float _304 = rough * rough;\n        float _337 = 0.60000002384185791015625 * _304;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _304)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _337, 0.0500000007450580596923828125 + _337, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_304 * 0.60000002384185791015625)) * _286;\n    }\n    vec4 _407;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _286;\n        bool _396;\n        if (_291)\n        {\n            _396 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _396 = _291;\n        }\n        bool run = _396;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _407 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _407 = fa_mesh_fs_params[47];\n            }\n            origin = _407.xy;\n            res = _407.z;\n            wgt = _407.w;\n            run = _407.w > 0.0;\n        }\n        if (run)\n        {\n            vec2 param = origin;\n            float param_1 = res;\n            vec3 param_2 = d;\n            float param_3 = rough;\n            outc += (fa_probe_radiance(param, param_1, param_2, param_3) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_sky_reflection(vec3 n, vec3 v, vec3 f0, float roughness)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _504 = fa_env_brdf(param, param_1);\n    vec3 param_2 = reflect(-v, n);\n    float param_3 = roughness;\n    return fa_environment(param_2, param_3) * ((f0 * _504.x) + vec3(_504.y));\n}\n\nvoid fa_user_main()\n{\n    vec3 _525 = normalize(v_normal);\n    vec3 _533 = normalize(fa_mesh_fs_params[0].xyz - v_pos);\n    float param = 0.100000001490116119384765625;\n    float param_1 = max(dot(_525, _533), 9.9999997473787516355514526367188e-05);\n    vec2 _547 = fa_env_brdf(param, param_1);\n    vec3 param_2 = reflect(-_533, _525);\n    float param_3 = 0.100000001490116119384765625;\n    vec3 param_4 = _525;\n    vec3 param_5 = _533;\n    vec3 param_6 = vec3(1.0);\n    float param_7 = 0.100000001490116119384765625;\n    fa_frag_color = vec4(((fa_environment(param_2, param_3) * ((vec3(1.0) * _547.x) + vec3(_547.y))) * 0.5) + (fa_sky_reflection(param_4, param_5, param_6, param_7) * 0.5), 1.0);\n}\n\nvoid main()\n{\n    fa_inst_load();\n    fa_user_main();\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_113",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_276",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
      "vs": "#version 430\n\nuniform vec4 fa_skin[1];\nuniform vec4 fa_mesh_vs_params[12];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 0) out vec3 v_pos;\nlayout(location = 1) out vec3 v_normal;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 4) in vec4 fa_color;\nmat4 fa_model;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _66 = int(fa_skin[0].x);\n    if (_66 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _108 = _66 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _108;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _108 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _108 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_world_position(vec3 p)\n{\n    return (fa_model * vec4(p, 1.0)).xyz;\n}\n\nvec3 fa_world_direction(vec3 n)\n{\n    vec3 _223 = cross(fa_model[1].xyz, fa_model[2].xyz);\n    return normalize((((_223 * n.x) + (cross(fa_model[2].xyz, fa_model[0].xyz) * n.y)) + (cross(fa_model[0].xyz, fa_model[1].xyz) * n.z)) * ((dot(fa_model[0].xyz, _223) < 0.0) ? (-1.0) : 1.0));\n}\n\nvoid fa_user_main()\n{\n    vec3 param = fa_position;\n    vec3 _258 = fa_world_position(param);\n    v_pos = _258;\n    vec3 param_1 = fa_normal;\n    v_normal = fa_world_direction(param_1);\n    gl_Position = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_258, 1.0);\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    fa_model = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    fa_user_main();\n}\n\n",
      "fs": "#version 430\n\nuniform vec4 fa_mesh_fs_params[58];\nlayout(binding = 0) uniform sampler2D fa_probe_atlas_fa_env_smp;\n\nlayout(location = 1) in vec3 v_normal;\nlayout(location = 0) in vec3 v_pos;\nlayout(location = 0) out vec4 fa_frag_color;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _461 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _464 = _461.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_464 * _464, exp2((-9.27999973297119140625) * ndv)) * _464) + _461.y)) + _461.zw;\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _78 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _81 = _78.x;\n    float _83 = _78.z;\n    vec2 e = vec2(_81, _83);\n    if (_78.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_83)) * ((_81 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_81)) * ((_83 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _143;\n    if (lv == 0)\n    {\n        _143 = 0.0;\n    }\n    else\n    {\n        _143 = res + 2.0;\n    }\n    float _154;\n    if (lv == 0)\n    {\n        _154 = 0.0;\n    }\n    else\n    {\n        _154 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_143, _154)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _204;\n    if (res > 64.5)\n    {\n        _204 = 5.0;\n    }\n    else\n    {\n        _204 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _221 = clamp(rough, 0.0, 1.0) * (_204 - 1.0);\n    int _228 = int(min(floor(_221), _204 - 2.0));\n    float _233 = _221 - float(_228);\n    vec3 param = d;\n    vec2 _237 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _228;\n    vec2 param_4 = _237;\n    vec3 _247 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_233 < 0.00200000009499490261077880859375)\n    {\n        return _247;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _228 + 1;\n    vec2 param_8 = _237;\n    return mix(_247, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_233));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _286 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _291 = _286 > 0.0005000000237487256526947021484375;\n    bool _298;\n    if (_291)\n    {\n        _298 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _298 = _291;\n    }\n    if (_298)\n    {\n        float _304 = rough * rough;\n        float _337 = 0.60000002384185791015625 * _304;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _304)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _337, 0.0500000007450580596923828125 + _337, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_304 * 0.60000002384185791015625)) * _286;\n    }\n    vec4 _407;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _286;\n        bool _396;\n        if (_291)\n        {\n            _396 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _396 = _291;\n        }\n        bool run = _396;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _407 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _407 = fa_mesh_fs_params[47];\n            }\n            origin = _407.xy;\n            res = _407.z;\n            wgt = _407.w;\n            run = _407.w > 0.0;\n        }\n        if (run)\n        {\n            vec2 param = origin;\n            float param_1 = res;\n            vec3 param_2 = d;\n            float param_3 = rough;\n            outc += (fa_probe_radiance(param, param_1, param_2, param_3) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_sky_reflection(vec3 n, vec3 v, vec3 f0, float roughness)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _504 = fa_env_brdf(param, param_1);\n    vec3 param_2 = reflect(-v, n);\n    float param_3 = roughness;\n    return fa_environment(param_2, param_3) * ((f0 * _504.x) + vec3(_504.y));\n}\n\nvoid fa_user_main()\n{\n    vec3 _525 = normalize(v_normal);\n    vec3 _533 = normalize(fa_mesh_fs_params[0].xyz - v_pos);\n    float param = 0.100000001490116119384765625;\n    float param_1 = max(dot(_525, _533), 9.9999997473787516355514526367188e-05);\n    vec2 _547 = fa_env_brdf(param, param_1);\n    vec3 param_2 = reflect(-_533, _525);\n    float param_3 = 0.100000001490116119384765625;\n    vec3 param_4 = _525;\n    vec3 param_5 = _533;\n    vec3 param_6 = vec3(1.0);\n    float param_7 = 0.100000001490116119384765625;\n    fa_frag_color = vec4(((fa_environment(param_2, param_3) * ((vec3(1.0) * _547.x) + vec3(_547.y))) * 0.5) + (fa_sky_reflection(param_4, param_5, param_6, param_7) * 0.5), 1.0);\n}\n\nvoid main()\n{\n    fa_inst_load();\n    fa_user_main();\n}\n\n",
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
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_joints"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_weights"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_60",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_273",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_276",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
      }
    }
  }
}
