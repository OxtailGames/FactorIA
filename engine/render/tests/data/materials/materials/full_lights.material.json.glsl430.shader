{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "1ce227c59cecbcee0bdd843b990aaaf3a17d2df9d29da633736e1b2b48699910",
  "slang": "glsl430",
  "params": [
    "base"
  ],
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
      "vs": "#version 430\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 0) out vec3 v_pos;\nlayout(location = 1) out vec3 v_normal;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 2) out vec4 v_shadow;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nmat4 fa_model;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _49 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_49 >> 16) & 255), float((_49 >> 8) & 255), float(_49 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec3 fa_world_position(vec3 p)\n{\n    return (fa_model * vec4(p, 1.0)).xyz;\n}\n\nvec3 fa_world_direction(vec3 n)\n{\n    vec3 _111 = cross(fa_model[1].xyz, fa_model[2].xyz);\n    return normalize((((_111 * n.x) + (cross(fa_model[2].xyz, fa_model[0].xyz) * n.y)) + (cross(fa_model[0].xyz, fa_model[1].xyz) * n.z)) * ((dot(fa_model[0].xyz, _111) < 0.0) ? (-1.0) : 1.0));\n}\n\nvec4 fa_shadow_coord(vec3 world)\n{\n    return vec4(world, 1.0);\n}\n\nvoid fa_user_main()\n{\n    vec3 param = fa_position;\n    vec3 _157 = fa_world_position(param);\n    v_pos = _157;\n    vec3 param_1 = fa_normal;\n    v_normal = fa_world_direction(param_1);\n    vec3 param_2 = _157;\n    v_shadow = fa_shadow_coord(param_2);\n    gl_Position = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_157, 1.0);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    fa_model = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    fa_user_main();\n}\n\n",
      "fs": "#version 430\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_full_light_tex_fa_full_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_full_light_atlas_fa_env_smp;\nlayout(binding = 2) uniform sampler2D fa_full_shadow_tex_fa_full_shadow_smp;\n\nlayout(location = 1) in vec3 v_normal;\nlayout(location = 0) in vec3 v_pos;\nlayout(location = 2) in vec4 v_shadow;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nvec3 fa_light_tint;\nbool fa_light_is_area;\n\nvoid fa_inst_load()\n{\n}\n\nint fa_light_count()\n{\n    return min(int(fa_mesh_fs_params[10].x), 32);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_full_light_tex_fa_full_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_full_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_full_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _397 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _410 = (c - (ru * hx)) - p;\n        vec3 _416 = ru * (2.0 * hx);\n        float _422 = max(dot(_416, _416), 9.9999999392252902907785028219223e-09);\n        float _426 = dot(_410, _416);\n        float t = clamp((-_426) / _422, 0.0, 1.0);\n        if (_397)\n        {\n            float _441 = dot(r, _416);\n            float _447 = _422 - (_441 * _441);\n            if (abs(_447) > (9.9999997473787516355514526367188e-06 * _422))\n            {\n                t = clamp(((dot(r, _410) * _441) - _426) / _447, 0.0, 1.0);\n            }\n        }\n        return (p + _410) + (_416 * t);\n    }\n    vec3 q = p;\n    float _479 = dot(r, axis);\n    bool _487;\n    if (_397)\n    {\n        _487 = abs(_479) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _487 = _397;\n    }\n    if (_487)\n    {\n        float _497 = dot(c - p, axis) / _479;\n        if (_497 > 0.0)\n        {\n            q = p + (r * _497);\n        }\n    }\n    vec3 _510 = q - c;\n    vec2 xy = vec2(dot(_510, ru), dot(_510, uu));\n    if (shape > 0.5)\n    {\n        float _525 = length(xy);\n        if (_525 > hx)\n        {\n            xy *= (hx / _525);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _176 = abs(d);\n    float _181 = _176.x;\n    float _184 = _176.y;\n    bool _185 = _181 >= _184;\n    bool _194;\n    if (_185)\n    {\n        _194 = _181 >= _176.z;\n    }\n    else\n    {\n        _194 = _185;\n    }\n    int _195;\n    if (_194)\n    {\n        _195 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _210;\n        if (_184 >= _176.z)\n        {\n            _210 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _210 = (d.z > 0.0) ? 4 : 5;\n        }\n        _195 = _210;\n    }\n    return _195;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _315 = dot(d, right);\n    float _319 = dot(d, up);\n    float _330;\n    if (((_315 * _315) + (_319 * _319)) > 1.0000000133514319600180897396058e-10)\n    {\n        _330 = atan(_319, _315) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _330 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_330 - floor(_330)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _563 = fa_light_base(param);\n    bool _567 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _563;\n    vec4 _571 = fa_light_texel(param_1);\n    int param_2 = _563 + 1;\n    vec4 _576 = fa_light_texel(param_2);\n    float _579 = _576.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _591 = _567 && (_579 > 2.5);\n    fa_light_is_area = _591;\n    bool _593 = _579 < 0.5;\n    vec3 l;\n    if (_593)\n    {\n        l = normalize(_571.xyz);\n        if (_567)\n        {\n            int param_3 = _563 + 6;\n            vec4 _608 = fa_light_texel(param_3);\n            if (_608.z > 0.5)\n            {\n                int param_4 = _563 + 4;\n                vec4 _618 = fa_light_texel(param_4);\n                int param_5 = _563 + 5;\n                vec4 _623 = fa_light_texel(param_5);\n                vec2 param_6 = _608.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _618.xyz) * _618.w, (-dot(world_pos, _623.xyz)) * _623.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _653 = _571.xyz;\n        vec3 _655 = _653 - world_pos;\n        vec3 to_light = _655;\n        float _658 = length(_655);\n        float reach = _658;\n        bool front = true;\n        if (_591)\n        {\n            int param_8 = _563 + 7;\n            reach = max(_658 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _563 + 4;\n            vec4 _682 = fa_light_texel(param_9);\n            int param_10 = _563 + 5;\n            vec4 _687 = fa_light_texel(param_10);\n            int param_11 = _563 + 6;\n            vec4 _692 = fa_light_texel(param_11);\n            float _693 = _692.w;\n            int param_12 = _563 + 2;\n            vec3 _700 = normalize(fa_light_texel(param_12).xyz);\n            bool _702 = _693 > 1.5;\n            bool _710;\n            if (!_702)\n            {\n                _710 = dot(_700, to_light) < 0.0;\n            }\n            else\n            {\n                _710 = _702;\n            }\n            front = _710;\n            vec3 r = vec3(0.0);\n            vec3 _719 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _723 = dot(n, n) > 0.5;\n            bool _731;\n            if (_723)\n            {\n                _731 = dot(_719, _719) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _731 = _723;\n            }\n            if (_731)\n            {\n                r = reflect(-normalize(_719), normalize(n));\n            }\n            vec3 param_13 = _653;\n            vec3 param_14 = _700;\n            vec3 param_15 = _682.xyz;\n            vec3 param_16 = _687.xyz;\n            float param_17 = _682.w;\n            float param_18 = _687.w;\n            float param_19 = _693;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _767 = length(to_light);\n        dist = _767;\n        l = to_light / vec3(max(_767, 9.9999997473787516355514526367188e-05));\n        float _781 = reach / max(_571.w, 0.001000000047497451305389404296875);\n        float _787 = clamp(1.0 - (_781 * _781), 0.0, 1.0);\n        float _789;\n        if (front)\n        {\n            _789 = _787 * _787;\n        }\n        else\n        {\n            _789 = 0.0;\n        }\n        atten = _789;\n        bool _800 = _579 < 2.5;\n        if ((_579 > 1.5) && _800)\n        {\n            int param_22 = _563 + 2;\n            vec4 _808 = fa_light_texel(param_22);\n            float _818 = _808.w;\n            int param_23 = _563 + 3;\n            vec4 _823 = fa_light_texel(param_23);\n            float _824 = _823.x;\n            float cos_inner = _824;\n            if (_824 > 1.5)\n            {\n                cos_inner = mix(_818, 1.0, 0.25);\n            }\n            atten *= smoothstep(_818, cos_inner, dot(-l, normalize(_808.xyz)));\n        }\n        if (_567 && (_579 < 1.5))\n        {\n            int param_24 = _563 + 6;\n            vec4 _848 = fa_light_texel(param_24);\n            if (_848.z > 0.5)\n            {\n                vec3 _856 = -to_light;\n                int param_25 = _563 + 4;\n                int param_26 = _563 + 5;\n                vec3 _870 = fa_light_texel(param_25).xyz;\n                vec3 _874 = fa_light_texel(param_26).xyz;\n                vec3 _883 = vec3(dot(_856, _870), dot(_856, _874), dot(_856, cross(_870, _874)));\n                vec3 param_27 = _883;\n                int _887 = fa_cube_face(param_27);\n                int param_28 = _887;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _914 = vec2(dot(_883, cross(param_29, param_30)), dot(_883, param_30)) / vec2(max(dot(_883, param_29), 9.9999997473787516355514526367188e-05));\n                int _918 = _887 / 3;\n                vec2 param_31 = _848.xy + (vec2(float(_887 - (_918 * 3)), float(_918)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _914.x), 0.5 - (0.5 * _914.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _563 + 7;\n            vec4 _948 = fa_light_texel(param_33);\n            if (_948.z > 0.5)\n            {\n                int param_34 = _563 + 2;\n                int param_35 = _563 + 4;\n                int param_36 = _563 + 5;\n                vec2 param_37 = _948.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_567 && _800)\n            {\n                int param_42 = _563 + 6;\n                vec4 _995 = fa_light_texel(param_42);\n                int param_43 = _563 + 7;\n                vec4 _1000 = fa_light_texel(param_43);\n                bool _1003 = _995.z > 0.5;\n                bool _1010;\n                if (!_1003)\n                {\n                    _1010 = _1000.z > 0.5;\n                }\n                else\n                {\n                    _1010 = _1003;\n                }\n                if (_1010)\n                {\n                    int param_44 = _563 + 2;\n                    vec4 _1017 = fa_light_texel(param_44);\n                    vec3 _1021 = normalize(_1017.xyz);\n                    int param_45 = _563 + 4;\n                    vec4 _1026 = fa_light_texel(param_45);\n                    int param_46 = _563 + 5;\n                    vec4 _1031 = fa_light_texel(param_46);\n                    if (_1003)\n                    {\n                        vec3 _1039 = -to_light;\n                        float _1046 = _1017.w;\n                        float _1062 = 0.5 / max(dot(_1039, _1021) * (sqrt(max(1.0 - (_1046 * _1046), 0.0)) / max(_1046, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _995.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1039, _1026.xyz) * _1062), 0.5 - (dot(_1039, _1031.xyz) * _1062));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1000.z > 0.5)\n                    {\n                        vec2 param_49 = _1000.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1021;\n                        vec3 param_52 = _1026.xyz;\n                        vec3 param_53 = _1031.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _3151 = _576.xyz * atten;\n    if (_567)\n    {\n        _3151 *= fa_light_tint;\n    }\n    int _1131;\n    if (_593)\n    {\n        _1131 = 0;\n    }\n    else\n    {\n        _1131 = ((_579 > 1.5) && (_579 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _3151, atten, 1.0, dist, _1131);\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_full_shadow_tex_fa_full_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _1254 = fa_shadow_depth(param, param_1);\n    float _1258;\n    if (conv.x < 0.5)\n    {\n        _1258 = _1254;\n    }\n    else\n    {\n        _1258 = (conv.y * conv.z) / (conv.z - (_1254 * (conv.z - conv.y)));\n    }\n    return _1258;\n}\n\nfloat fa_shadow_noise()\n{\n    float _1158;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _1158 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _1158 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_1158, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _1304 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _1310 = vec2(cos(_1304), sin(_1304));\n    vec2 dir = _1310;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _1319;\n        if (k < 0.0)\n        {\n            _1319 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _1319 = k;\n        }\n        float _1343 = clamp((_1319 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _1362 = sqrt((float(i) + 0.5) * 0.0625) * _1343;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _1362));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _1376 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_1376 < (zr - (_1362 * plane)))\n            {\n                sum += _1376;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _1404 = sum / cnt;\n        float _1414;\n        if (k < 0.0)\n        {\n            _1414 = (-k) / max(_1404, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _1414 = k;\n        }\n        fa_shadow_want = ((max(zr - _1404, 0.0) * unit) * _1414) / texel_m;\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _1310;\n    }\n    float lit = 0.0;\n    int _1443 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _1443; i_1++)\n    {\n        float _1462 = sqrt((float(i_1) + 0.5) / float(_1443)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _1462));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_1462 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_1443);\n}\n\nfloat fa_vsm_sample(int level, vec3 world, vec3 n, vec3 l)\n{\n    int param = level;\n    vec4 _1679 = fa_vsm_texel(param);\n    int param_1 = 12;\n    vec4 _1683 = fa_vsm_texel(param_1);\n    int param_2 = 13;\n    vec4 _1687 = fa_vsm_texel(param_2);\n    int param_3 = 14;\n    vec4 _1691 = fa_vsm_texel(param_3);\n    float _1696 = exp2(float(level));\n    vec3 _1701 = _1683.xyz;\n    vec3 _1705 = _1687.xyz;\n    vec2 _1709 = _1679.xy;\n    vec2 _1712 = vec2(0.125 * _1696);\n    vec2 _1714 = floor((vec2(dot(world, _1701), dot(world, _1705)) - _1709) / _1712);\n    float _1716 = _1714.x;\n    bool _1717 = _1716 < 0.0;\n    bool _1724;\n    if (!_1717)\n    {\n        _1724 = _1714.y < 0.0;\n    }\n    else\n    {\n        _1724 = _1717;\n    }\n    bool _1731;\n    if (!_1724)\n    {\n        _1731 = _1716 >= 64.0;\n    }\n    else\n    {\n        _1731 = _1724;\n    }\n    bool _1738;\n    if (!_1731)\n    {\n        _1738 = _1714.y >= 64.0;\n    }\n    else\n    {\n        _1738 = _1731;\n    }\n    if (_1738)\n    {\n        return -1.0;\n    }\n    ivec2 _1753 = (ivec2(_1679.zw + vec2(0.5)) + ivec2(_1714)) & ivec2(63);\n    int _1761 = (_1753.y * 64) + _1753.x;\n    int param_4 = (1024 * (1 + level)) + (_1761 >> 2);\n    vec4 _1771 = fa_vsm_texel(param_4);\n    int _1774 = _1761 & 3;\n    float _1778;\n    if (_1774 == 0)\n    {\n        _1778 = _1771.x;\n    }\n    else\n    {\n        float _1786;\n        if (_1774 == 1)\n        {\n            _1786 = _1771.y;\n        }\n        else\n        {\n            float _1794;\n            if (_1774 == 2)\n            {\n                _1794 = _1771.z;\n            }\n            else\n            {\n                _1794 = _1771.w;\n            }\n            _1786 = _1794;\n        }\n        _1778 = _1786;\n    }\n    if (_1778 < 0.5)\n    {\n        return -1.0;\n    }\n    float _1814 = float(_1778 > 8191.5);\n    int _1823 = int((_1778 - (_1814 * 8192.0)) + 0.5) - 1;\n    int _1828 = int(_1691.w + 0.5);\n    int param_5 = 16;\n    vec4 _1831 = fa_vsm_texel(param_5);\n    float _1835 = _1696 * 0.0009765625;\n    float _1840 = clamp(dot(n, l), 0.0, 1.0);\n    float _1846 = sqrt(1.0 - (_1840 * _1840));\n    float _1852 = min(_1846 / max(_1840, 0.20000000298023223876953125), 4.0);\n    float _1857;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _1857 = fa_shadows[26].y;\n    }\n    else\n    {\n        _1857 = _1696 * 0.00146484375;\n    }\n    vec3 _1873 = world + (n * (_1857 * _1846));\n    int _1903 = _1823 / _1828;\n    vec2 _1919 = (vec2(float(_1823 - (_1903 * _1828)), float(_1903)) * 136.0) + vec2(4.0, 4.0 + _1831.w);\n    vec2 _1925 = _1831.xy;\n    float _1950 = max(_1831.z, 0.001000000047497451305389404296875);\n    float _1955;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _1955 = fa_shadows[26].x;\n    }\n    else\n    {\n        _1955 = _1696 * 0.00146484375;\n    }\n    fa_vsm_fresh = _1814;\n    vec2 param_6 = (_1919 + clamp((((vec2(dot(_1873, _1701), dot(_1873, _1705)) - _1709) / _1712) - _1714) * 128.0, vec2(-4.0), vec2(132.0))) / _1925;\n    vec4 param_7 = vec4((_1919 - vec2(3.5)) / _1925, (_1919 + vec2(131.5)) / _1925);\n    float param_8 = clamp((dot(_1873, _1691.xyz) - _1683.w) * _1687.w, 0.0, 1.0) - ((_1955 * (1.0 + (0.5 * _1852))) / _1950);\n    float param_9 = _1835;\n    float param_10 = _1950;\n    float param_11 = _1950 * 0.25;\n    float param_12 = ((_1835 * min(_1852, 3.0)) * 0.5) / _1950;\n    vec3 param_13 = vec3(0.0);\n    int param_14 = int(fa_shadows[25].z + 0.5);\n    float param_15 = fa_shadows[25].w;\n    float _2017 = fa_shadow_filter(param_6, param_7, param_8, param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n    return _2017;\n}\n\nfloat fa_vsm_sun(vec3 world, vec3 n, vec3 l)\n{\n    float _2029 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    if (_2029 > fa_shadows[24].x)\n    {\n        return 1.0;\n    }\n    int param = 15;\n    vec4 _2042 = fa_vsm_texel(param);\n    int _2047 = int(_2042.w + 0.5);\n    float _2063 = log2(max(((_2042.x * _2029) + _2042.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2042.z;\n    int _2069 = clamp(int(floor(_2063)), 0, _2047);\n    bool _2081 = _2069 < _2047;\n    float _2083;\n    if (((fa_shadows[25].y > 0.0) && (_2063 > 0.0)) && _2081)\n    {\n        _2083 = clamp((fract(_2063) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n    }\n    else\n    {\n        _2083 = 0.0;\n    }\n    bool _2105 = (int(fa_shadows[25].z + 0.5) == 2) && _2081;\n    bool wide = _2105;\n    int _2108;\n    if (_2105)\n    {\n        _2108 = min((_2069 + 2), _2047);\n    }\n    else\n    {\n        _2108 = _2069;\n    }\n    int level = _2108;\n    fa_shadow_rmax = 3.5;\n    float s = -1.0;\n    float s2 = -1.0;\n    int shown = -1;\n    float shown_fresh = 0.0;\n    int _2124 = _2047 + 3;\n    for (int i = 0; i < _2124; i++)\n    {\n        if (level > _2047)\n        {\n            break;\n        }\n        int param_1 = level;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _2149 = fa_vsm_sample(param_1, param_2, param_3, param_4);\n        if (wide)\n        {\n            wide = false;\n            bool _2159 = (_2149 >= 0.0) && (_2149 < 1.0);\n            bool _2170;\n            if (_2159)\n            {\n                _2170 = (fa_shadow_want * exp2(float(level - _2069))) > 3.5;\n            }\n            else\n            {\n                _2170 = _2159;\n            }\n            if (!_2170)\n            {\n                level = _2069;\n                continue;\n            }\n            s = _2149;\n            shown = level;\n            shown_fresh = fa_vsm_fresh;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = _2149;\n            break;\n        }\n        if (_2149 < 0.0)\n        {\n            level++;\n            continue;\n        }\n        s = _2149;\n        shown = level;\n        shown_fresh = fa_vsm_fresh;\n        if ((_2083 <= 0.0) || (level != _2069))\n        {\n            break;\n        }\n        level++;\n    }\n    fa_shadow_rmax = 16.0;\n    fa_vsm_level = shown;\n    fa_vsm_fresh = shown_fresh;\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (s2 >= 0.0)\n    {\n        s = mix(s, s2, _2083);\n    }\n    float _2230 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n    return mix(s, 1.0, clamp((_2029 - (fa_shadows[24].x - _2230)) / _2230, 0.0, 1.0));\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _1197;\n    if (i == 0)\n    {\n        _1197 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _1213;\n        if (i == 1)\n        {\n            _1213 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _1221;\n            if (i == 2)\n            {\n                _1221 = fa_shadows[24].z;\n            }\n            else\n            {\n                _1221 = fa_shadows[24].w;\n            }\n            _1213 = _1221;\n        }\n        _1197 = _1213;\n    }\n    return _1197;\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _1508 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _1513 = clamp(dot(n, l), 0.0, 1.0);\n    float _1519 = sqrt(1.0 - (_1513 * _1513));\n    float _1527 = min(_1519 / max(_1513, 0.20000000298023223876953125), 4.0);\n    float _1532;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _1532 = fa_shadows[26].y;\n    }\n    else\n    {\n        _1532 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _1557 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_1532 * _1519)), 1.0);\n    float _1564 = _1557.x;\n    bool _1567 = _1564 < fa_shadows[ci * 1 + 16].x;\n    bool _1576;\n    if (!_1567)\n    {\n        _1576 = _1564 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _1576 = _1567;\n    }\n    bool _1585;\n    if (!_1576)\n    {\n        _1585 = _1557.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _1585 = _1576;\n    }\n    bool _1594;\n    if (!_1585)\n    {\n        _1594 = _1557.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _1594 = _1585;\n    }\n    bool _1601;\n    if (!_1594)\n    {\n        _1601 = _1557.z > 1.0;\n    }\n    else\n    {\n        _1601 = _1594;\n    }\n    if (_1601)\n    {\n        return -1.0;\n    }\n    float _1609;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _1609 = fa_shadows[26].x;\n    }\n    else\n    {\n        _1609 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _1557.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _1557.z - ((_1609 * (1.0 + (0.5 * _1527))) / _1508);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _1508;\n    float param_5 = _1508 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_1527, 3.0)) * 0.5) / _1508;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    float _1662 = fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n    return _1662;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2565 = int(fa_shadows[25].x + 0.5);\n    if (_2565 < 1)\n    {\n        return 1.0;\n    }\n    if (fa_shadows[29].y > 0.5)\n    {\n        vec3 param = world;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _2582 = fa_vsm_sun(param, param_1, param_2);\n        return _2582;\n    }\n    float _2593 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param_3 = _2565 - 1;\n    if (_2593 > fa_shadow_split_at(param_3))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _2605 = _2565 > 1;\n    bool _2612;\n    if (_2605)\n    {\n        _2612 = _2593 > fa_shadows[24].x;\n    }\n    else\n    {\n        _2612 = _2605;\n    }\n    if (_2612)\n    {\n        ci = 1;\n    }\n    bool _2616 = _2565 > 2;\n    bool _2623;\n    if (_2616)\n    {\n        _2623 = _2593 > fa_shadows[24].y;\n    }\n    else\n    {\n        _2623 = _2616;\n    }\n    if (_2623)\n    {\n        ci = 2;\n    }\n    bool _2627 = _2565 > 3;\n    bool _2634;\n    if (_2627)\n    {\n        _2634 = _2593 > fa_shadows[24].z;\n    }\n    else\n    {\n        _2634 = _2627;\n    }\n    if (_2634)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _2645 = min(_2565, 4);\n    float _2686;\n    for (int c = ci; c < _2645; c++)\n    {\n        int param_4 = c;\n        vec3 param_5 = world;\n        vec3 param_6 = n;\n        vec3 param_7 = l;\n        float _2665 = fa_shadow_cascade(param_4, param_5, param_6, param_7);\n        if (s >= 0.0)\n        {\n            s2 = _2665;\n            break;\n        }\n        if (_2665 < 0.0)\n        {\n            continue;\n        }\n        s = _2665;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_8 = ci - 1;\n                _2686 = fa_shadow_split_at(param_8);\n            }\n            else\n            {\n                _2686 = fa_shadows[28].w;\n            }\n            int param_9 = ci;\n            float _2705 = fa_shadows[25].y * max(fa_shadow_split_at(param_9) - _2686, 9.9999997473787516355514526367188e-05);\n            int param_10 = ci;\n            t = clamp((_2593 - (fa_shadow_split_at(param_10) - _2705)) / _2705, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _2737;\n        if ((ci + 1) < _2565)\n        {\n            _2737 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _2737 = 1.0;\n        }\n        s = mix(s, _2737, t);\n    }\n    return s;\n}\n\nfloat fa_shadow(vec4 coord, vec3 n, vec3 l)\n{\n    vec3 param = coord.xyz / vec3(coord.w);\n    vec3 param_1 = n;\n    vec3 param_2 = l;\n    float _2765 = fa_shadow_sun(param, param_1, param_2);\n    return _2765;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2245 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2252;\n    if (!_2245)\n    {\n        _2252 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2252 = _2245;\n    }\n    if (_2252)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2265 = fa_light_texel(param);\n    float _2266 = _2265.x;\n    if (_2266 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2275 = int(_2266 + 0.5);\n    int param_1 = _2275;\n    vec4 _2279 = fa_light_texel(param_1);\n    int param_2 = _2275 + 1;\n    vec4 _2284 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2287 = _2279.y;\n    if (_2287 > 0.0)\n    {\n        float _2304 = 1.0 - smoothstep(0.75 * _2287, _2287, length(world - fa_shadows[27].xyz));\n        fade = _2304;\n        if (_2304 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2279.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2328 = (_2275 + 2) + (face * 6);\n    int param_4 = _2328;\n    int param_5 = _2328 + 1;\n    int param_6 = _2328 + 3;\n    vec4 _2342 = fa_light_texel(param_6);\n    int param_7 = _2328 + 4;\n    vec4 _2347 = fa_light_texel(param_7);\n    int param_8 = _2328 + 5;\n    vec4 _2352 = fa_light_texel(param_8);\n    float _2364 = _2352.x * max(dot(_2342, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2369 = clamp(dot(n, l), 0.0, 1.0);\n    float _2392 = clamp(dot(n, _2342.xyz), -1.0, 1.0);\n    float _2411 = min(sqrt(1.0 - (_2392 * _2392)) / max(abs(dot(n, world - lpos)) / max(dot(_2342, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2414 = _2284.y;\n    float _2416;\n    if (_2414 > 0.0)\n    {\n        _2416 = _2414;\n    }\n    else\n    {\n        _2416 = 1.5 * _2364;\n    }\n    vec4 _2436 = vec4(world + (n * (_2416 * sqrt(1.0 - (_2369 * _2369)))), 1.0);\n    float _2440 = dot(_2342, _2436);\n    float _2443 = _2352.y;\n    if (_2440 < _2443)\n    {\n        return 1.0;\n    }\n    vec2 _2458 = vec2(dot(fa_light_texel(param_4), _2436), dot(fa_light_texel(param_5), _2436)) / vec2(_2440);\n    float _2460 = _2458.x;\n    bool _2463 = _2460 < _2347.x;\n    bool _2472;\n    if (!_2463)\n    {\n        _2472 = _2460 > _2347.z;\n    }\n    else\n    {\n        _2472 = _2463;\n    }\n    bool _2481;\n    if (!_2472)\n    {\n        _2481 = _2458.y < _2347.y;\n    }\n    else\n    {\n        _2481 = _2472;\n    }\n    bool _2490;\n    if (!_2481)\n    {\n        _2490 = _2458.y > _2347.w;\n    }\n    else\n    {\n        _2490 = _2481;\n    }\n    if (_2490)\n    {\n        return 1.0;\n    }\n    float _2496 = _2284.x;\n    float _2498;\n    if (_2496 > 0.0)\n    {\n        _2498 = _2496;\n    }\n    else\n    {\n        _2498 = 1.5 * _2364;\n    }\n    vec2 param_9 = _2458;\n    vec4 param_10 = _2347;\n    float param_11 = _2440 - (_2498 * (1.0 + (0.5 * _2411)));\n    float param_12 = _2364;\n    float param_13 = 1.0;\n    float param_14 = _2352.z * 0.25;\n    float param_15 = (_2364 * min(_2411, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2443, _2352.z);\n    int param_17 = int(_2279.z + 0.5);\n    float param_18 = _2279.w;\n    float _2549 = fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n    return mix(1.0, _2549, fade);\n}\n\nLightSample fa_light(int li, vec3 world_pos, vec3 gn, vec4 coord)\n{\n    int param = li;\n    vec3 param_1 = world_pos;\n    vec3 param_2 = gn;\n    LightSample _2782 = fa_light_sample_n(param, param_1, param_2);\n    vec3 _3164 = _2782.color;\n    float _3166 = _2782.shadow;\n    if ((_2782.type == 0) && (li == 0))\n    {\n        vec4 param_3 = coord;\n        vec3 param_4 = gn;\n        vec3 param_5 = _2782.direction;\n        float _2798 = fa_shadow(param_3, param_4, param_5);\n        _3166 = _2798;\n        _3164 *= _2798;\n    }\n    else\n    {\n        bool _2809 = _2782.type != 0;\n        bool _2815;\n        if (_2809)\n        {\n            _2815 = _2782.attenuation > 0.0;\n        }\n        else\n        {\n            _2815 = _2809;\n        }\n        if (_2815)\n        {\n            int param_6 = li;\n            int param_7 = fa_light_base(param_6);\n            int param_8 = li;\n            vec3 param_9 = fa_light_texel(param_7).xyz;\n            vec3 param_10 = world_pos;\n            vec3 param_11 = gn;\n            vec3 param_12 = _2782.direction;\n            float _2834 = fa_shadow_local(param_8, param_9, param_10, param_11, param_12);\n            _3166 = _2834;\n            _3164 *= _2834;\n        }\n    }\n    return LightSample(_2782.direction, _3164, _2782.attenuation, _3166, _2782._distance, _2782.type);\n}\n\nvec3 fa_apply_fog(inout vec3 result, vec3 world_pos)\n{\n    bool _2847 = fa_mesh_fs_params[7].w > 0.0;\n    bool _2854;\n    if (!_2847)\n    {\n        _2854 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _2854 = _2847;\n    }\n    if (_2854)\n    {\n        vec3 _2862 = world_pos - fa_mesh_fs_params[0].xyz;\n        float _2869 = dot(_2862, fa_mesh_fs_params[9].xyz);\n        bool _2873 = fa_mesh_fs_params[9].w > 0.5;\n        float _2874;\n        if (_2873)\n        {\n            _2874 = _2869;\n        }\n        else\n        {\n            _2874 = length(_2862);\n        }\n        float _2886 = _2874 - fa_mesh_fs_params[8].x;\n        if (_2886 > 0.0)\n        {\n            float _2895 = fa_mesh_fs_params[7].w * _2886;\n            float tau = _2895 * _2895;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _2911;\n                if (_2873)\n                {\n                    _2911 = world_pos.y - (fa_mesh_fs_params[9].y * _2869);\n                }\n                else\n                {\n                    _2911 = fa_mesh_fs_params[0].y;\n                }\n                float _2932 = mix(_2911, world_pos.y, clamp(fa_mesh_fs_params[8].x / _2874, 0.0, 1.0));\n                float _2936 = world_pos.y - _2932;\n                float _2941 = _2932 - fa_mesh_fs_params[8].z;\n                float _2946 = world_pos.y - fa_mesh_fs_params[8].z;\n                bool _2949 = _2941 <= 0.0;\n                bool _2950 = !_2949;\n                bool _2956;\n                if (_2950)\n                {\n                    _2956 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _2956 = _2949;\n                }\n                float _2957;\n                if (_2956)\n                {\n                    _2957 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _2957 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _2941, 80.0));\n                }\n                bool _2984;\n                if (_2950)\n                {\n                    _2984 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _2984 = _2949;\n                }\n                float _2985;\n                if (_2984)\n                {\n                    _2985 = fa_mesh_fs_params[8].y * _2941;\n                }\n                else\n                {\n                    _2985 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _2941, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _3010 = _2946 <= 0.0;\n                bool _3017;\n                if (!_3010)\n                {\n                    _3017 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3017 = _3010;\n                }\n                float _3018;\n                if (_3017)\n                {\n                    _3018 = fa_mesh_fs_params[8].y * _2946;\n                }\n                else\n                {\n                    _3018 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _2946, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _3045;\n                if (abs(_2936) < 0.001000000047497451305389404296875)\n                {\n                    _3045 = _2957;\n                }\n                else\n                {\n                    _3045 = (_3018 - _2985) / _2936;\n                }\n                tau += (_2886 * max(_3045, 0.0));\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n        }\n    }\n    return result;\n}\n\nvoid fa_user_main()\n{\n    vec3 _3083 = normalize(v_normal);\n    vec3 lit = fa_mesh_fs_params[1].xyz * fa_material[0].xyz;\n    for (int i = 0; i < fa_light_count(); i++)\n    {\n        int param = i;\n        vec3 param_1 = v_pos;\n        vec3 param_2 = _3083;\n        vec4 param_3 = v_shadow;\n        LightSample _3115 = fa_light(param, param_1, param_2, param_3);\n        lit += ((fa_material[0].xyz * _3115.color) * max(dot(_3083, _3115.direction), 0.0));\n    }\n    vec3 param_4 = lit;\n    vec3 param_5 = v_pos;\n    vec3 _3138 = fa_apply_fog(param_4, param_5);\n    fa_frag_color = vec4(_3138, 1.0);\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_inst_load();\n    fa_user_main();\n}\n\n",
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
            "inst_name": "_177",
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
            "inst_name": "_235",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 66,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_1207",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 30,
                "offset": 0,
                "glsl_name": "fa_shadows"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_3090",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material"
              }
            ]
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 1,
              "stage": "fragment",
              "name": "fa_full_shadow_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_full_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 25,
              "stage": "fragment",
              "name": "fa_full_light_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_full_shadow_smp",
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
            "stage": "fragment",
            "name": "fa_full_light_tex_fa_full_shadow_smp",
            "view_name": "fa_full_light_tex",
            "sampler_name": "fa_full_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1,
            "glsl_name": "fa_full_light_tex_fa_full_shadow_smp"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_full_light_atlas_fa_env_smp",
            "view_name": "fa_full_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_full_light_atlas_fa_env_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_full_shadow_tex_fa_full_shadow_smp",
            "view_name": "fa_full_shadow_tex",
            "sampler_name": "fa_full_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1,
            "glsl_name": "fa_full_shadow_tex_fa_full_shadow_smp"
          }
        ]
      }
    },
    "mesh_skin": {
      "vs": "#version 430\n\nuniform vec4 fa_skin[2];\nuniform vec4 fa_mesh_vs_params[21];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 0) out vec3 v_pos;\nlayout(location = 1) out vec3 v_normal;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 2) out vec4 v_shadow;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nmat4 fa_model;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _70 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_70 >> 16) & 255), float((_70 >> 8) & 255), float(_70 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _120 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _120) & 65535u);\n    return float((weights[i >> 1] >> _120) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _171 = int(fa_skin[1].x);\n    if (_171 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _189 = uintBitsToFloat(weights[i]);\n            int _203 = base + ((int(joints[i]) + ((_189 < 0.0) ? 256 : 0)) * 3);\n            float _206 = abs(_189);\n            int param = _203;\n            r0 += (fa_pal_texel(param) * _206);\n            int param_1 = _203 + 1;\n            r1 += (fa_pal_texel(param_1) * _206);\n            int param_2 = _203 + 2;\n            r2 += (fa_pal_texel(param_2) * _206);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _171)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _258 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_258 == 0.0)\n            {\n                break;\n            }\n            int _269 = base + (param_6 * 3);\n            total += _258;\n            int param_7 = _269;\n            r0 += (fa_pal_texel(param_7) * _258);\n            int param_8 = _269 + 1;\n            r1 += (fa_pal_texel(param_8) * _258);\n            int param_9 = _269 + 2;\n            r2 += (fa_pal_texel(param_9) * _258);\n        }\n        if ((_171 < 8) && (total > 0.0))\n        {\n            vec4 _307 = vec4(total);\n            r0 /= _307;\n            r1 /= _307;\n            r2 /= _307;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_world_position(vec3 p)\n{\n    return (fa_model * vec4(p, 1.0)).xyz;\n}\n\nvec3 fa_world_direction(vec3 n)\n{\n    vec3 _407 = cross(fa_model[1].xyz, fa_model[2].xyz);\n    return normalize((((_407 * n.x) + (cross(fa_model[2].xyz, fa_model[0].xyz) * n.y)) + (cross(fa_model[0].xyz, fa_model[1].xyz) * n.z)) * ((dot(fa_model[0].xyz, _407) < 0.0) ? (-1.0) : 1.0));\n}\n\nvec4 fa_shadow_coord(vec3 world)\n{\n    return vec4(world, 1.0);\n}\n\nvoid fa_user_main()\n{\n    vec3 param = fa_position;\n    vec3 _449 = fa_world_position(param);\n    v_pos = _449;\n    vec3 param_1 = fa_normal;\n    v_normal = fa_world_direction(param_1);\n    vec3 param_2 = _449;\n    v_shadow = fa_shadow_coord(param_2);\n    gl_Position = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_449, 1.0);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _540 = fa_skin_matrix(param, param_1, param_2);\n    fa_model = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _540;\n    fa_user_main();\n}\n\n",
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
            "inst_name": "_155",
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
            "inst_name": "_469",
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
            "inst_name": "_235",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 66,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_1207",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 30,
                "offset": 0,
                "glsl_name": "fa_shadows"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_3090",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material"
              }
            ]
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 1,
              "stage": "fragment",
              "name": "fa_full_shadow_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_full_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 25,
              "stage": "fragment",
              "name": "fa_full_light_atlas",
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
            "slot": 1,
            "stage": "fragment",
            "name": "fa_full_shadow_smp",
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
            "name": "fa_full_light_tex_fa_full_shadow_smp",
            "view_name": "fa_full_light_tex",
            "sampler_name": "fa_full_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1,
            "glsl_name": "fa_full_light_tex_fa_full_shadow_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_full_light_atlas_fa_env_smp",
            "view_name": "fa_full_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_full_light_atlas_fa_env_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_full_shadow_tex_fa_full_shadow_smp",
            "view_name": "fa_full_shadow_tex",
            "sampler_name": "fa_full_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1,
            "glsl_name": "fa_full_shadow_tex_fa_full_shadow_smp"
          }
        ]
      },
      "fsFrom": "mesh"
    }
  }
}
